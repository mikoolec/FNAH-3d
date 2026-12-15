# ItemSlot.gd
extends Area3D # Możesz też użyć StaticBody3D, jeśli wolisz

# Typy slotów do wyboru w edytorze

@export var slot_type: ItemDB.SlotType = ItemDB.SlotType.SINGLE
@export var default_item: String = ItemDB.NONE # Jaki przedmiot tu leży na starcie?

var printer_saved_name: String = ""
var current_item: String = ItemDB.NONE
var trash_capacity: int = 0
var is_sheet_printed = false
var paczkomat_origin: int = 6

var laminate_in: bool = false
var laminator_usage: int = 0
var laminator_broken: bool = false

@onready var drukarka: StaticBody3D = get_node_or_null("../Drukarka")


func _ready() -> void:
	current_item = default_item
	_update_visuals()
	add_to_group("slots")
	if slot_type == ItemDB.SlotType.PARCEL:
		print("urodziłem się w paczkomacie")

func _update_visuals() -> void:
	# Usuwamy stary model, który aktualnie wyświetlał slot
	for child in get_children():
		# Usuwamy tylko instancje modeli, zostawiamy CollisionShape3D!
		if child != $CollisionShape3D: 
			child.queue_free()
	
	# Jeśli w slocie coś leży, tworzymy tego model
	if ( current_item != ItemDB.NONE ) && ( slot_type != ItemDB.SlotType.TRASH ):
		var scene = ItemDB.get_item_scene(current_item)
		if scene:
			var item_instance = scene.instantiate()
			item_instance.position = Vector3.ZERO
			item_instance.rotation = Vector3.ZERO # Zeruje rotację pod spawner
			item_instance.scale = Vector3.ONE
			if scene == ItemDB.get_item_scene(ItemDB.FILLEDSHEET):
				item_instance.find_child("Zawartość").text = printer_saved_name
			add_child(item_instance)
			
			# Wyłączamy kolizję samego przedmiotu, bo to SLOT ma swoją własną kolizję do klikania
			if item_instance.has_node("CollisionShape3D"):
				item_instance.get_node("CollisionShape3D").disabled = true
	elif slot_type == ItemDB.SlotType.TRASH:
		var filler = $"../TrashFiller"
		filler.scale.y = (float(trash_capacity)/10)
# Główna funkcja interakcji wywoływana przez gracz_process
func interact(player) -> void:
	match slot_type:
		ItemDB.SlotType.SPAWNER:
			# Gracz ma wolną rękę i spawner coś oferuje
			if player.holding_item == ItemDB.NONE and current_item != ItemDB.NONE:
				player.collect_item(current_item)
				
		ItemDB.SlotType.SINGLE:
			# Opcja A: Slot ma przedmiot, gracz ma wolną rękę -> Podnosimy
			if current_item != ItemDB.NONE and player.holding_item == ItemDB.NONE:
				player.collect_item(current_item)
				current_item = ItemDB.NONE
				_update_visuals()
				
			# Opcja B: Slot jest pusty, gracz trzyma przedmiot -> Odkładamy
			elif current_item == ItemDB.NONE and player.holding_item == default_item:
				current_item = player.drop_item()
				_update_visuals()

		ItemDB.SlotType.TRASH:
			# Jeśli gracz coś trzyma, śmietnik to zabiera i bezpowrotnie niszczy
			if ( player.holding_item != ItemDB.NONE ) && ( player.holding_item != ItemDB.TRASHBAG ) :
				if trash_capacity <= 10:
					var destroyed_item = player.drop_item()
					_handle_failsafe(destroyed_item)
					if trash_capacity == 10:
						player.collect_item(current_item)
						trash_capacity = 0
					else:
						trash_capacity += 1
						print("wyrzucono cos, aktualne zapelnienie to ", trash_capacity)
			elif ( trash_capacity > 0 ):
				player.collect_item(current_item)
				print("podniesiono smieci - oprozniono smietnik")
				trash_capacity = 0
			_update_visuals()
		
		ItemDB.SlotType.BIGTRASH:
			if ( player.holding_item != ItemDB.NONE ):
				var destroyed_item = player.drop_item()
				_handle_failsafe(destroyed_item)
				var bigtrash = $"..".get_child(4)
				bigtrash.play("Throw")
				
			
		ItemDB.SlotType.PRINTER:
			if ( player.holding_item == ItemDB.NONE and is_sheet_printed ):
				player.collect_item(current_item)
				if( current_item==ItemDB.FILLEDSHEET ):
					player.helditeminfo = find_child("kartkazapis").find_child("Zawartość").text
				current_item = ItemDB.NONE
				_update_visuals()
			if ( player.holding_item == ItemDB.SHEET ) :
				if ( !drukarka.kartkaIn ):
					var destroyed_item = player.drop_item()
					_handle_failsafe(destroyed_item)
					print("Drukarka kartka in")
					drukarka.kartkaIn = true
			if ( !drukarka.pouring ):
				if ( player.holding_item == ItemDB.TUSZC ) :
					if ( drukarka.tusze_level(drukarka.kolory.CYAN) < 100 ):
						var destroyed_item = player.drop_item()
						_handle_failsafe(destroyed_item)
						drukarka.fill_tusz(drukarka.kolory.CYAN)
				if ( player.holding_item == ItemDB.TUSZM ) :
					if ( drukarka.tusze_level(drukarka.kolory.MAGENTA) < 100 ):
						var destroyed_item = player.drop_item()
						_handle_failsafe(destroyed_item)
						drukarka.fill_tusz(drukarka.kolory.MAGENTA)
				if ( player.holding_item == ItemDB.TUSZY ) :
					if ( drukarka.tusze_level(drukarka.kolory.YELLOW) < 100 ):
						var destroyed_item = player.drop_item()
						_handle_failsafe(destroyed_item)
						drukarka.fill_tusz(drukarka.kolory.YELLOW)
				if ( player.holding_item == ItemDB.TUSZK ) :
					if ( drukarka.tusze_level(drukarka.kolory.KEY) < 100 ):
						var destroyed_item = player.drop_item()
						_handle_failsafe(destroyed_item)
						drukarka.fill_tusz(drukarka.kolory.KEY)
			
			
			_update_visuals()
		
		ItemDB.SlotType.PARCEL:
			if ( player.holding_item == ItemDB.NONE ):
				player.collect_item(current_item)
				if( current_item==ItemDB.FILLEDSHEET ):
					player.helditeminfo = find_child("kartkazapis").find_child("Zawartość").text
				current_item = ItemDB.NONE
				if ( paczkomat_origin != GameplayNumbers.paczko_firmy.NONE ):
					GameplayNumbers.close_paczkomat(paczkomat_origin)
				call_deferred("queue_free")
		
		ItemDB.SlotType.LAMINATOR:
			if ( player.holding_item == ItemDB.KNIFE and laminator_broken ):
				laminator_broken = false
			if ( player.holding_item == ItemDB.LAMINATE and !laminator_broken and !laminate_in ):
				laminate_in = true
				$"../LaminarkaModel/AnimationPlayer".play("LoadLaminate")
				var destroyed_item = player.drop_item()
				_handle_failsafe(destroyed_item)
			if ( player.holding_item == ItemDB.FILLEDSHEET ):
				printer_saved_name = player.helditeminfo
				laminate_in = false
				laminator_usage += 1
				if laminator_usage > DiffData.RequiredMaterials.laminator_breaks:
					laminator_broken = true
				var destroyed_item = player.drop_item()
				_handle_failsafe(destroyed_item)

# Failsafe: szuka w całej grze slotu typu SINGLE, który zgubił ten przedmiot i go respi
func _handle_failsafe(item_id: String) -> void:
	# Przeszukujemy całe drzewo gry w poszukiwaniu innych slotów
	print("--- FAILSAFE START dla: [", item_id, "] ---")
	var all_slots = get_tree().get_nodes_in_group("slots")
	for slot in all_slots:
		if slot.slot_type == ItemDB.SlotType.SINGLE and slot.default_item == item_id:
			if slot.current_item == ItemDB.NONE: # Respi się tylko jeśli nie wrócił na miejsce
				print(">>> SUKCES! Resp w: ", slot.get_path())
				slot.current_item = item_id
				slot._update_visuals()
				break

func print_sheet( file_name : String):
	if slot_type == ItemDB.SlotType.PRINTER:
		if( file_name == "blank" ):
			current_item = ItemDB.SHEET
		else:
			current_item = ItemDB.FILLEDSHEET
			printer_saved_name = file_name
			
		is_sheet_printed = true
		_update_visuals()
