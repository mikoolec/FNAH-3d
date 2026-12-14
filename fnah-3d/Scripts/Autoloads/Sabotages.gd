# GLOBAL

extends Node

# Wszystko co się może zepsućs
var firsttimekorki: bool = true

var HarcWifiBroken: bool = false
var KorkiBroken: bool = false
var KorkiKableBroken: bool = false

var lights:Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func break_korki() -> void:
	if !KorkiKableBroken and !KorkiBroken:
		_set_lights_energy(0.05)
	var sources = get_tree().get_nodes_in_group("SabotageSources")
	
	for korki in sources:
		# Upewniamy się, że obiekt ma tę funkcję i ją wywołujemy
		if korki.has_method("break_breakers"):
			
			if !KorkiKableBroken:
				print("Sabotage - zepsuto korki")
			
				var good_break: bool = randi_range(0, 2)
				if !good_break:
					KorkiKableBroken = true
					print("Sabotage - zepsuto kable")
			KorkiBroken = true
			korki.break_breakers()

func off_korki() -> void:
	if not KorkiBroken:
		_set_lights_energy(0.05)
	KorkiBroken = true
	#print("Sabotage - zgaszono korki")

	
func fix_korki_kable() -> void:
	KorkiKableBroken = false
	print("Sabotage - naprawiono kable")

func break_wifi() -> void:
	var sources = get_tree().get_nodes_in_group("SabotageSources")
	
	for router in sources:
		# Upewniamy się, że obiekt ma tę funkcję i ją wywołujemy
		if router.has_method("break_school_wifi"):
			router.break_school_wifi()
			HarcWifiBroken = true
			print("Sabotage - zepsuto wifi")

func does_wifi_work() -> bool:
	var sources = get_tree().get_nodes_in_group("SabotageSources")
	
	for router in sources:
		# Upewniamy się, że obiekt ma tę funkcję i ją wywołujemy
		if router.has_method("does_school_wifi_work"):
			if router.does_school_wifi_work() and !HarcWifiBroken:
				return true
			else:
				return false
	return false

func do_korki_work() -> bool:
	if KorkiBroken || KorkiKableBroken:
		return false
	return true

func fix_wifi() -> void:
	EnemyManager.Wifi_return_tick = EnemyManager.actual_tick
	HarcWifiBroken = false
	print("Sabotage - naprawiono wifi")
	

func force_wifi_fix() -> void:
	var sources = get_tree().get_nodes_in_group("SabotageSources")
	
	for router in sources:
		# Upewniamy się, że obiekt ma tę funkcję i ją wywołujemy
		if router.has_method("force_fix"):
			router.force_fix()
			print("Sabotage - wymuszono naprawę wifi")


func force_korki_kable_fix() -> void:
	KorkiKableBroken = false
	KorkiBroken = false
	print("Sabotage - wymuszono naprawę korków")

func off_wifi() -> void:
	HarcWifiBroken = true
	print("Sabotage - zgaszono wifi")

func fix_korki() -> void:
	if !KorkiKableBroken and KorkiBroken:
		EnemyManager.Korki_return_tick = EnemyManager.actual_tick
		KorkiBroken = false
		print("Sabotage - naprawiono korki")
		
		_set_lights_energy(0.796)
	else:
		break_korki()


func set_paths():
	lights = $"../model_harcowka/MainL"


var _light_tween: Tween

func _set_lights_energy(new_energy: float) -> void:
	# Jeśli lights nie jest jeszcze przypisane (lub scena była przeładowana), pobierz je teraz!
	if not is_instance_valid(lights):
		set_paths()
		if not is_instance_valid(lights):
			return # Zabezpieczenie, gdyby scena nie była jeszcze załadowana

	if !firsttimekorki:
		if _light_tween and _light_tween.is_valid():
			_light_tween.kill()
		
		var start_energy: float = 0.0
		for child in lights.get_children():
			if child is OmniLight3D:
				start_energy = child.light_energy
				break
		
		_light_tween = create_tween()
		_light_tween.tween_method(_apply_energy_to_all, start_energy, 0.0, 1.0)
		_light_tween.tween_method(_apply_energy_to_all, 0.0, new_energy, 2.0)
	else:
		firsttimekorki = false

func _apply_energy_to_all(val: float) -> void:
	for child in lights.get_children():
		if child is OmniLight3D:
			child.light_energy = val
