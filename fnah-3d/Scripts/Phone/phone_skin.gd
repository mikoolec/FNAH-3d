extends Node
class_name PhoneSkin
## ETAP 1: wygląd ekranu głównego telefonu (tapeta, pasek stanu, ikony, dolny pasek).
## Dokłada dekoracje i przestylowuje istniejące węzły PhoneContol - nazwy i ścieżki zostają,
## więc skrypty ikon (authenticator_icon.gd itd.) i aplikacje działają jak dotąd.

const GRID_ORIGIN := Vector2(16, 70)
const CELL := Vector2(96, 112)
const COLS := 4
const TILE := 80.0

# [nazwa węzła ikony, podpis]
const APPS := [
	["AuthenticatorIcon", "Authenticator"],
	["BankIcon", "mBank"],
	["SmsIcon", "SMS"],
]

const ROUND_SHADER := """
shader_type canvas_item;
uniform float radius = 0.24;
void fragment() {
	vec2 q = abs(UV - 0.5) - (0.5 - radius);
	float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
	COLOR.a *= 1.0 - smoothstep(-0.01, 0.01, d);
}
"""

var _phone: Control


class StatusIcons extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(100, 28)

	func _draw() -> void:
		var c := Color.WHITE
		for i in 4:   # zasięg
			var h := 5.0 + i * 3.0
			draw_rect(Rect2(2 + i * 6, 20 - h, 4, h), c)
		var wc := Vector2(48, 20)   # wifi
		for r in [4.0, 8.0, 12.0]:
			draw_arc(wc, r, deg_to_rad(225), deg_to_rad(315), 12, c, 2.0, true)
		draw_circle(wc, 1.8, c)
		draw_rect(Rect2(64, 8, 26, 13), c, false, 2.0)   # bateria
		draw_rect(Rect2(66, 10, 18, 9), c)
		draw_rect(Rect2(91, 12, 3, 5), c)


func _ready() -> void:
	_phone = get_parent() as Control
	_style_wallpaper()
	_style_clock()
	_build_status_icons()
	_style_icons()
	_style_nav()
	_attach_app_skins()
	_attach_notifier()


func _style_wallpaper() -> void:
	var bg := _phone.get_node_or_null("BG") as TextureRect
	if bg == null:
		return
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# przyciemnienie u góry i na dole, żeby zegar i podpisy były czytelne
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.02, 0.03, 0.08, 0.70), Color(0.02, 0.03, 0.08, 0.25), Color(0.02, 0.03, 0.08, 0.75)])
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	tex.width = 8
	tex.height = 128
	var dim := TextureRect.new()
	dim.texture = tex
	dim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dim.stretch_mode = TextureRect.STRETCH_SCALE
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_phone.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_phone.move_child(dim, bg.get_index() + 1)


func _style_clock() -> void:
	var z := _phone.get_node_or_null("Zegar") as Label
	if z == null:
		return
	z.custom_minimum_size = Vector2.ZERO
	z.position = Vector2(22, 8)
	z.size = Vector2(90, 30)
	z.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	z.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	z.add_theme_font_size_override("font_size", 22)
	z.add_theme_color_override("font_color", Color.WHITE)
	z.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.5))
	z.add_theme_constant_override("outline_size", 3)
	z.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _build_status_icons() -> void:
	var s := StatusIcons.new()
	s.name = "StatusIcons"
	_phone.add_child(s)   # na końcu = nad aplikacjami
	s.position = Vector2(PhoneTheme.SCREEN.x - 100.0 - 16.0, 8)
	s.size = Vector2(100, 28)


func _style_icons() -> void:
	var sh := Shader.new()
	sh.code = ROUND_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh

	for i in APPS.size():
		var icon := _phone.get_node_or_null(APPS[i][0]) as TextureButton
		if icon == null:
			continue
		var cell := GRID_ORIGIN + Vector2(i % COLS, floori(float(i) / COLS)) * CELL
		var tile_pos := cell + Vector2((CELL.x - TILE) / 2.0, 0)

		# podkład z cieniem pod ikoną
		var tile := Panel.new()
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var st := UiStyle.box(Color(0.10, 0.12, 0.20), 19, Color(1, 1, 1, 0.18), 1)
		st.shadow_size = 10
		st.shadow_color = Color(0, 0, 0, 0.40)
		st.shadow_offset = Vector2(0, 4)
		tile.add_theme_stylebox_override("panel", st)
		_phone.add_child(tile)
		_phone.move_child(tile, icon.get_index())
		tile.position = tile_pos
		tile.size = Vector2(TILE, TILE)
		tile.pivot_offset = Vector2(TILE, TILE) / 2.0

		# ikona: zaokrąglone rogi, wypełnia cały kafelek
		icon.material = mat
		icon.position = tile_pos
		icon.size = Vector2(TILE, TILE)
		icon.pivot_offset = Vector2(TILE, TILE) / 2.0

		var lbl := icon.get_node_or_null("Label") as Label
		if lbl:
			lbl.text = APPS[i][1]
			lbl.set_anchors_preset(Control.PRESET_TOP_LEFT)
			lbl.offset_left = -8.0
			lbl.offset_top = TILE + 6.0
			lbl.offset_right = TILE + 8.0
			lbl.offset_bottom = TILE + 28.0
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
			lbl.clip_text = true
			lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			lbl.add_theme_font_size_override("font_size", 15)
			lbl.add_theme_color_override("font_color", Color.WHITE)
			lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
			lbl.add_theme_constant_override("outline_size", 3)
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE

		icon.mouse_entered.connect(_animate.bind(tile, icon, 1.06))
		icon.mouse_exited.connect(_animate.bind(tile, icon, 1.0))
		icon.button_down.connect(_animate.bind(tile, icon, 0.94))
		icon.button_up.connect(_animate.bind(tile, icon, 1.0))


func _animate(tile: Control, icon: Control, s: float) -> void:
	var t := create_tween().set_parallel(true)
	t.tween_property(tile, "scale", Vector2(s, s), 0.08).set_trans(Tween.TRANS_SINE)
	t.tween_property(icon, "scale", Vector2(s, s), 0.08).set_trans(Tween.TRANS_SINE)


func _style_nav() -> void:
	var bar := _phone.get_node_or_null("ControlBar") as PanelContainer
	if bar == null:
		return
	var st := UiStyle.box(Color(0, 0, 0, 0.45))
	st.border_color = Color(1, 1, 1, 0.10)
	st.set_border_width(SIDE_TOP, 1)
	bar.add_theme_stylebox_override("panel", st)

	var home := bar.get_node_or_null("HomeButton") as TextureButton
	if home:
		home.custom_minimum_size = Vector2(34, 34)
		home.pivot_offset = Vector2(17, 17)
		home.modulate = Color(1, 1, 1, 0.85)
		home.mouse_entered.connect(func():
			create_tween().tween_property(home, "modulate", Color.WHITE, 0.08))
		home.mouse_exited.connect(func():
			create_tween().tween_property(home, "modulate", Color(1, 1, 1, 0.85), 0.08))


# Skiny aplikacji: każdy jest dzieckiem swojej aplikacji i stylizuje jej węzły
func _attach_app_skins() -> void:
	_attach("BankApp", PhoneBankSkin)
	_attach("AuthentcatorApp", PhoneAuthSkin)
	_attach("MessagesApp", PhoneMessagesSkin)


func _attach(app_name: String, skin_class: GDScript) -> void:
	var app := _phone.get_node_or_null(app_name)
	if app == null:
		return
	var skin: Node = skin_class.new()
	skin.name = app_name + "Skin"
	app.add_child(skin)


# Powiadomienia (baner u góry) - dodawane na końcu, żeby ich węzły były nad wszystkim
func _attach_notifier() -> void:
	var n := PhoneNotifier.new()
	n.name = "PhoneNotifier"
	_phone.add_child(n)
