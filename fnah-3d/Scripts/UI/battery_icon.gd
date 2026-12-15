extends Control
class_name BatteryIcon
## Ikona baterii rysowana kodem (jak WinIcon). level 0..1, charging = błyskawica.

@export_range(0.0, 1.0) var level: float = 1.0:
	set(v):
		level = clampf(v, 0.0, 1.0)
		queue_redraw()

@export var charging: bool = false:
	set(v):
		charging = v
		queue_redraw()

@export var color: Color = Color.WHITE


func _init() -> void:
	custom_minimum_size = Vector2(56, 50)
	mouse_filter = Control.MOUSE_FILTER_PASS   # żeby działał tooltip


func _draw() -> void:
	var c := size / 2.0
	var body := Rect2(c - Vector2(36, 18) / 2.0 - Vector2(2, 0), Vector2(36, 18))
	draw_rect(body, color, false, 2.0)
	draw_rect(Rect2(body.end.x + 1.0, c.y - 4.0, 3.0, 8.0), color)   # "czubek"

	var inner := body.grow(-4.0)
	if level > 0.0:
		var fill := Color(0.30, 0.85, 0.45)
		if level <= 0.2:
			fill = Color(0.95, 0.30, 0.30)
		elif level <= 0.5:
			fill = Color(1.0, 0.72, 0.30)
		draw_rect(Rect2(inner.position, Vector2(inner.size.x * level, inner.size.y)), fill)

	if charging:
		var bc := body.get_center()
		var bolt := PackedVector2Array([
			bc + Vector2(2, -8), bc + Vector2(-5, 2), bc + Vector2(-1, 2),
			bc + Vector2(-2, 8), bc + Vector2(5, -2), bc + Vector2(1, -2),
		])
		draw_colored_polygon(bolt, Color.WHITE)
		draw_polyline(bolt + PackedVector2Array([bolt[0]]), Color(0, 0, 0, 0.6), 1.0, true)
