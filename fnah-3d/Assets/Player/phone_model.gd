extends Node3D

@export var screen_mesh: MeshInstance3D
var phone_viewport: SubViewport

func setup_screen(phone_interface_node: Control) -> void:
	phone_viewport = phone_interface_node.find_child("ScreenViewport", true, false) as SubViewport

	var material = StandardMaterial3D.new()
	material.albedo_texture = phone_viewport.get_texture()
	material.emission_enabled = true
	material.emission_texture = phone_viewport.get_texture()
	screen_mesh.material_override = material


# Kliknięcia w ekran telefonu liczone matematycznie - kolizje świata nie mają wpływu
func push_mouse_event(event: InputEvent, cam: Camera3D) -> void:
	if phone_viewport == null or not (event is InputEventMouse):
		return

	var mouse_pos: Vector2 = cam.get_viewport().get_mouse_position()
	var origin: Vector3 = cam.project_ray_origin(mouse_pos)
	var dir: Vector3 = cam.project_ray_normal(mouse_pos)

	# Promień do lokalnej przestrzeni ekranu (uwzględnia skalę 0.4 x 0.6)
	var inv: Transform3D = screen_mesh.global_transform.affine_inverse()
	var o: Vector3 = inv * origin
	var d: Vector3 = inv.basis * dir

	if absf(d.z) < 0.00001:
		return
	var t: float = -o.z / d.z          # przecięcie z płaszczyzną z = 0
	if t < 0.0:
		return
	var hit: Vector3 = o + d * t

	var mesh_size: Vector2 = screen_mesh.mesh.size
	var uv := Vector2(hit.x / mesh_size.x + 0.5, 0.5 - hit.y / mesh_size.y)
	if uv.x < 0.0 or uv.x > 1.0 or uv.y < 0.0 or uv.y > 1.0:
		return

	var vp_pos: Vector2 = uv * Vector2(phone_viewport.size)
	var e: InputEventMouse = event.duplicate()
	e.position = vp_pos
	e.global_position = vp_pos
	phone_viewport.push_input(e)
