extends RefCounted
class_name PhoneTheme
## Wspólne kolory i style telefonu (ciemny motyw). Używają go wszystkie skiny aplikacji.

const SCREEN := Vector2(416, 740)
const STATUS_H := 44.0      # wysokość paska stanu (zegar, zasięg, bateria) - treść aplikacji zaczyna się niżej
const NAV_H := 50.0         # wysokość dolnego paska z przyciskiem Home

const COL_BG := Color(0.05, 0.07, 0.13)
const COL_BG2 := Color(0.09, 0.12, 0.22)
const COL_CARD := Color(1, 1, 1, 0.08)
const COL_CARD_HOVER := Color(1, 1, 1, 0.14)
const COL_BORDER := Color(1, 1, 1, 0.12)
const COL_TEXT := Color(1, 1, 1)
const COL_DIM := Color(0.68, 0.72, 0.82)
const COL_ACCENT := Color(0.30, 0.55, 1.0)
const COL_OK := Color(0.30, 0.85, 0.55)
const COL_WARN := Color(1.0, 0.72, 0.30)
const COL_ERR := Color(1.0, 0.40, 0.40)


# Półprzezroczysta karta (używana w następnych etapach w aplikacjach)
static func card(radius: int = 18, margin: int = 14) -> StyleBoxFlat:
	var s := UiStyle.box(COL_CARD, radius, COL_BORDER, 1)
	s.set_content_margin_all(margin)
	return s


# Tło aplikacji: pionowy gradient COL_BG2 -> COL_BG
static func background() -> GradientTexture2D:
	var g := Gradient.new()
	g.colors = PackedColorArray([COL_BG2, COL_BG])
	g.offsets = PackedFloat32Array([0.0, 1.0])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0, 0)
	t.fill_to = Vector2(0, 1)
	t.width = 8
	t.height = 128
	return t


# =========================================================================
# POMOCNIKI DLA SKINÓW APLIKACJI (etap 2+)
# =========================================================================

static var _round_cache: Dictionary = {}


# Materiał z zaokrąglonymi rogami dla TextureRect / TextureButton (radius 0..0.5 względem rozmiaru)
static func round_material(radius: float = 0.24) -> ShaderMaterial:
	var key := str(radius)
	if _round_cache.has(key):
		return _round_cache[key]
	var sh := Shader.new()
	sh.code = "shader_type canvas_item; uniform float radius = %f; void fragment() { vec2 q = abs(UV - 0.5) - (0.5 - radius); float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius; COLOR.a *= 1.0 - smoothstep(-0.01, 0.01, d); }" % radius
	var m := ShaderMaterial.new()
	m.shader = sh
	_round_cache[key] = m
	return m


# Tło aplikacji (gradient) + marginesy: góra = pasek stanu, dół = pasek Home.
# Gradient siedzi w stylu panelu, więc margines nie odsuwa tła, tylko treść.
static func style_app_root(app: PanelContainer) -> void:
	var sb := StyleBoxTexture.new()
	sb.texture = background()
	sb.content_margin_left = 16.0
	sb.content_margin_right = 16.0
	sb.content_margin_top = STATUS_H
	sb.content_margin_bottom = NAV_H
	app.add_theme_stylebox_override("panel", sb)
	var cr := app.get_node_or_null("ColorRect") as ColorRect
	if cr:
		cr.visible = false   # stare, jednolite tło


static func style_button(b: Button, primary: bool = false, font_size: int = 20) -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", font_size)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, COL_TEXT)
	var n := COL_ACCENT if primary else COL_CARD
	var h := COL_ACCENT.lightened(0.15) if primary else COL_CARD_HOVER
	var p := COL_ACCENT.darkened(0.15) if primary else Color(1, 1, 1, 0.20)
	var styles := {"normal": n, "hover": h, "pressed": p, "hover_pressed": p}
	for k in styles:
		var s := UiStyle.box(styles[k], 12, COL_BORDER, 1)
		s.content_margin_left = 16.0
		s.content_margin_right = 16.0
		s.content_margin_top = 8.0
		s.content_margin_bottom = 8.0
		b.add_theme_stylebox_override(k, s)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


# Pasek postępu. Jeśli skrypt aplikacji sam podmienia kolor "fill" (BLIK, Authenticator),
# zostawiamy jego styl i tylko zaokrąglamy; inaczej tworzymy własny.
static func style_progress(bar: ProgressBar, fill: Color = COL_ACCENT, height: float = 8.0) -> void:
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(bar.custom_minimum_size.x, height)
	bar.add_theme_stylebox_override("background", UiStyle.box(Color(1, 1, 1, 0.12), 4))
	var cur := bar.get_theme_stylebox("fill")
	if bar.has_theme_stylebox_override("fill") and cur is StyleBoxFlat:
		(cur as StyleBoxFlat).set_corner_radius_all(4)
	else:
		bar.add_theme_stylebox_override("fill", UiStyle.box(fill, 4))


static func style_edit(e: LineEdit, font_size: int = 26) -> void:
	e.add_theme_font_size_override("font_size", font_size)
	e.add_theme_color_override("font_color", COL_TEXT)
	e.add_theme_color_override("font_placeholder_color", Color(1, 1, 1, 0.4))
	e.add_theme_color_override("caret_color", COL_TEXT)
	var n := UiStyle.box(Color(1, 1, 1, 0.10), 12, COL_BORDER, 1)
	var f := UiStyle.box(Color(1, 1, 1, 0.14), 12, COL_ACCENT, 2)
	for s in [n, f]:
		s.content_margin_left = 14.0
		s.content_margin_right = 14.0
		s.content_margin_top = 10.0
		s.content_margin_bottom = 10.0
	e.add_theme_stylebox_override("normal", n)
	e.add_theme_stylebox_override("focus", f)


static func hover_scale(c: Control, amount: float = 1.05) -> void:
	c.pivot_offset = c.size / 2.0
	c.resized.connect(func(): c.pivot_offset = c.size / 2.0)
	c.mouse_entered.connect(func():
		c.create_tween().tween_property(c, "scale", Vector2(amount, amount), 0.08))
	c.mouse_exited.connect(func():
		c.create_tween().tween_property(c, "scale", Vector2.ONE, 0.08))
