extends Node3D

@onready var anim_player = $"AnimationPlayer"
@export var player: CharacterBody3D
@export var view_point: Node3D
@export var key_point: Node3D
@export var key_return: Node3D

@export var col1: CollisionShape3D
@export var col2: CollisionShape3D

@export var key_skele: Skeleton3D
var key_bone_idx: int = -1
var is_dragging_key: bool = false
@export var key_area: Area3D
@export var keyhole: Node3D

var is_key_inserted: bool = false
var current_key_angle: float = 0.0
var base_key_rotation: Quaternion
var prev_mouse_angle: float = 0.0

# --- DRUGI SKELETON (ZAMEK / WKŁADKA) ---
@export var lock_skele: Skeleton3D
@export var lock_bone_outside: String = "NazwaKosciOutside"
@export var lock_bone_inside: String = "NazwaKosciInside"
@export var lock_area_outside: Area3D
@export var lock_area_inside: Area3D

var lock_bone_idx: int = -1
var is_dragging_lock: bool = false
var current_lock_angle: float = 0.0
var base_lock_rotation: Quaternion
var base_lock_rot_outside: Quaternion
var base_lock_rot_inside: Quaternion
var prev_lock_mouse_angle: float = 0.0
# ----------------------------------------

const SNAP_DISTANCE: float = 0.15

var locked: bool = false
var lock_stage: int = 0
var is_unlocking: bool = false

var main_area_collision = null
var is_player_focused: bool = false:
	set(value):
		var was_focused = is_player_focused
		is_player_focused = value
		if was_focused and not is_player_focused:
			_on_player_exited()
var is_cover_open: bool = false
var looking: String
var open: bool = false

func _ready() -> void:
	if anim_player:
		anim_player.play("Close")
	if key_skele:
		key_bone_idx = key_skele.find_bone("Key")
	if key_area:
		key_area.input_event.connect(_on_key_area_input)
	if lock_skele:
		var idx_out = lock_skele.find_bone(lock_bone_outside)
		if idx_out != -1:
			base_lock_rot_outside = lock_skele.get_bone_pose_rotation(idx_out)
		var idx_in = lock_skele.find_bone(lock_bone_inside)
		if idx_in != -1:
			base_lock_rot_inside = lock_skele.get_bone_pose_rotation(idx_in)
	if lock_area_outside:
		lock_area_outside.input_event.connect(_on_lock_area_input.bind("outside"))
	if lock_area_inside:
		lock_area_inside.input_event.connect(_on_lock_area_input.bind("inside"))

func toggle_doors() -> void:
	if player.holding_item == ItemDB.KEY:
		if !open:
			if player.global_position.z > global_position.z:
				looking = "outside"
			else:
				looking = "inside"
			col1.disabled = true
			col2.disabled = true
			view_point.global_transform = find_child(String("view_point_" + looking)).global_transform
			key_point.global_transform = find_child(String("key_point_" + looking)).global_transform
			keyhole.global_transform = find_child(String("keyhole_" + looking)).global_transform
			
			# Wybór i reset kości drugiego szkieletu na 0 przy wejściu w panel
			if lock_skele:
				var bone_name = lock_bone_outside if looking == "outside" else lock_bone_inside
				lock_bone_idx = lock_skele.find_bone(bone_name)
				if lock_bone_idx != -1:
					current_lock_angle = 0.0
					base_lock_rotation = base_lock_rot_outside if looking == "outside" else base_lock_rot_inside
					lock_skele.set_bone_pose_rotation(lock_bone_idx, base_lock_rotation)
			
			is_unlocking = locked
			lock_stage = 1
			is_player_focused = true
			ustaw_kosc_na_punkt()
			player.enter_panel(self)
	
	if anim_player and !locked:
		if !anim_player.is_playing():
			if !open and player.holding_item != ItemDB.KEY:
				anim_player.play("Open")
				open = !open
			elif open:
				anim_player.play("Close")
				open = !open

func _input(event: InputEvent) -> void:
	if !is_player_focused:
		return
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if is_dragging_key:
			is_dragging_key = false
			if not is_key_inserted:
				_try_snap_to_keyhole()
		if is_dragging_lock:
			is_dragging_lock = false

	# 1. Przesuwanie / obracanie klucza
	if is_dragging_key and event is InputEventMouseMotion and key_bone_idx != -1:
		var cam = get_viewport().get_camera_3d()
		var mouse_pos = get_viewport().get_mouse_position()
		var bone_world_pos = key_skele.to_global(key_skele.get_bone_global_pose(key_bone_idx).origin)
		
		if not is_key_inserted:
			var drag_plane = Plane(Vector3.FORWARD, bone_world_pos)
			var hit_pos = drag_plane.intersects_ray(cam.project_ray_origin(mouse_pos), cam.project_ray_normal(mouse_pos))
			
			if hit_pos:
				var local_pos = key_skele.to_local(hit_pos)
				key_skele.set_bone_pose_position(key_bone_idx, local_pos)
		else:
			var center_2d = cam.unproject_position(bone_world_pos)
			var new_mouse_angle = (mouse_pos - center_2d).angle()
			var delta_angle = angle_difference(prev_mouse_angle, new_mouse_angle)
			prev_mouse_angle = new_mouse_angle
			
			current_key_angle -= delta_angle
			_apply_key_limits()
			_update_lock_sequence()

	# 2. Obracanie wybranej kości drugiego szkieletu
	if is_dragging_lock and event is InputEventMouseMotion and lock_bone_idx != -1:
		var cam = get_viewport().get_camera_3d()
		var mouse_pos = get_viewport().get_mouse_position()
		var bone_world_pos = lock_skele.to_global(lock_skele.get_bone_global_pose(lock_bone_idx).origin)
		
		var center_2d = cam.unproject_position(bone_world_pos)
		var new_mouse_angle = (mouse_pos - center_2d).angle()
		var delta_angle = angle_difference(prev_lock_mouse_angle, new_mouse_angle)
		prev_lock_mouse_angle = new_mouse_angle
		
		current_lock_angle -= delta_angle
		_apply_handle_limits()
		_update_lock_sequence()

func _apply_key_limits() -> void:
	if key_bone_idx == -1:
		return
		
	if not is_unlocking:
		# Zakluczanie: + to obrót w lewo, - to obrót w prawo
		if lock_stage <= 2:
			current_key_angle = clamp(current_key_angle, 0.0, deg_to_rad(180.0))
		else:
			current_key_angle = clamp(current_key_angle, 0.0, deg_to_rad(360.0))
	else:
		# Odkluczanie: 0 w lewo, 360 w prawo
		current_key_angle = clamp(current_key_angle, -deg_to_rad(360.0), 0.0)
		
	var turn_rot = Quaternion(Vector3.LEFT, current_key_angle)
	key_skele.set_bone_pose_rotation(key_bone_idx, base_key_rotation * turn_rot)

func _apply_handle_limits() -> void:
	if not lock_skele or lock_bone_idx == -1:
		return
		
	if not is_unlocking:
		if lock_stage == 1:
			# Start zakluczania: 10 w lewo (+), 75 w prawo (-)
			current_lock_angle = clamp(current_lock_angle, -deg_to_rad(75.0), deg_to_rad(10.0))
		elif lock_stage == 2 or lock_stage == 3:
			# Po przekręceniu klucza na 170+: 60 w lewo (+), 75 w prawo (-)
			current_lock_angle = clamp(current_lock_angle, -deg_to_rad(75.0), deg_to_rad(60.0))
		elif lock_stage == 4:
			# Końcowy etap zakluczania: 60 w lewo (+), 10 w prawo (-)
			current_lock_angle = clamp(current_lock_angle, -deg_to_rad(10.0), deg_to_rad(60.0))
	else:
		# Odkluczanie: cały czas 10 w lewo (+), 75 w prawo (-)
		current_lock_angle = clamp(current_lock_angle, -deg_to_rad(75.0), deg_to_rad(10.0))
		
	var dir = 1.0 if looking == "inside" else -1.0
	var turn_rot = Quaternion(Vector3.LEFT, current_lock_angle * dir)
	lock_skele.set_bone_pose_rotation(lock_bone_idx, base_lock_rotation * turn_rot)

func _update_lock_sequence() -> void:
	if not is_unlocking:
		# === ZAKLUCZANIE ===
		if lock_stage == 1:
			# Klucz 170+ w lewo -> odblokowujemy klamkę do 60 w lewo i 75 w prawo
			if current_key_angle >= deg_to_rad(170.0):
				lock_stage = 2
				
		elif lock_stage == 2:
			if current_key_angle < deg_to_rad(160.0):
				lock_stage = 1
				_apply_handle_limits()
			# Klucz 170+ w lewo i klamka 55+ w lewo -> odblokowujemy klucz do 360 w lewo
			elif current_key_angle >= deg_to_rad(170.0) and current_lock_angle >= deg_to_rad(55.0):
				lock_stage = 3
				
		elif lock_stage == 3:
			# Klucz < 160 w lewo -> powrót do początku
			if current_key_angle < deg_to_rad(160.0):
				lock_stage = 1
				_apply_key_limits()
				_apply_handle_limits()
			# Klucz 350+ w lewo -> przejście do końcowego etapu
			elif current_key_angle >= deg_to_rad(350.0):
				lock_stage = 4
				_apply_handle_limits()
				if current_lock_angle < 0.0:
					locked = true
					_finish_focus()
					
		elif lock_stage == 4:
			# Klamka > 0 w prawo -> zakluczamy i wychodzimy z focusu
			if current_lock_angle < 0.0:
				locked = true
				_finish_focus()
	else:
		# === ODKLUCZANIE ===
		if lock_stage == 1:
			# Klucz 350+ w prawo
			if current_key_angle <= -deg_to_rad(350.0):
				lock_stage = 2
				if current_lock_angle <= -deg_to_rad(65.0):
					locked = false
					_finish_focus()
					
		elif lock_stage == 2:
			# Klamka 65+ w prawo -> odkluczamy i wychodzimy z focusu
			if current_lock_angle <= -deg_to_rad(65.0):
				locked = false
				_finish_focus()

func _finish_focus() -> void:
	player.exit_panel()
	is_player_focused = false

func _try_snap_to_keyhole() -> void:
	if key_bone_idx == -1 or not keyhole:
		return
		
	var bone_world_pos = key_skele.to_global(key_skele.get_bone_global_pose(key_bone_idx).origin)
	
	if bone_world_pos.distance_to(keyhole.global_position) <= SNAP_DISTANCE:
		is_key_inserted = true
		current_key_angle = 0.0
		
		var local_pos = key_skele.to_local(keyhole.global_position)
		key_skele.set_bone_pose_position(key_bone_idx, local_pos)
		
		var local_basis = key_skele.global_transform.basis.inverse() * keyhole.global_transform.basis
		base_key_rotation = local_basis.get_rotation_quaternion()
		key_skele.set_bone_pose_rotation(key_bone_idx, base_key_rotation)

func ustaw_kosc_na_punkt() -> void:
	if key_bone_idx != -1 and key_point:
		var local_pos = key_skele.to_local(key_point.global_position)
		key_skele.set_bone_pose_position(key_bone_idx, local_pos)
		
		var local_basis = key_skele.global_transform.basis.inverse() * key_point.global_transform.basis
		key_skele.set_bone_pose_rotation(key_bone_idx, local_basis.get_rotation_quaternion())

func _on_key_area_input(_cam: Node, event: InputEvent, _pos: Vector3, _normal: Vector3, _idx: int) -> void:
	if not is_player_focused:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		is_dragging_key = true
		if is_key_inserted and key_bone_idx != -1:
			var cam = get_viewport().get_camera_3d()
			var bone_world_pos = key_skele.to_global(key_skele.get_bone_global_pose(key_bone_idx).origin)
			var center_2d = cam.unproject_position(bone_world_pos)
			prev_mouse_angle = (get_viewport().get_mouse_position() - center_2d).angle()

func _on_lock_area_input(_cam: Node, event: InputEvent, _pos: Vector3, _normal: Vector3, _idx: int, side: String) -> void:
	if not is_player_focused or looking != side:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		is_dragging_lock = true
		if lock_bone_idx != -1:
			var cam = get_viewport().get_camera_3d()
			var bone_world_pos = lock_skele.to_global(lock_skele.get_bone_global_pose(lock_bone_idx).origin)
			var center_2d = cam.unproject_position(bone_world_pos)
			prev_lock_mouse_angle = (get_viewport().get_mouse_position() - center_2d).angle()

func _on_player_exited() -> void:
	is_dragging_key = false
	is_key_inserted = false
	current_key_angle = 0.0
	is_dragging_lock = false
	current_lock_angle = 0.0
	lock_stage = 0
	col1.disabled = false
	col2.disabled = false
	
	if key_bone_idx != -1 and key_return:
		var local_pos = key_skele.to_local(key_return.global_position)
		key_skele.set_bone_pose_position(key_bone_idx, local_pos)
		
		var local_basis = key_skele.global_transform.basis.inverse() * key_return.global_transform.basis
		key_skele.set_bone_pose_rotation(key_bone_idx, local_basis.get_rotation_quaternion())
		
	if lock_skele and lock_bone_idx != -1:
		lock_skele.set_bone_pose_rotation(lock_bone_idx, base_lock_rotation)
