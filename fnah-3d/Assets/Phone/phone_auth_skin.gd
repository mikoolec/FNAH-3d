extends Node
class_name PhoneAuthSkin
## ETAP 3: wygląd aplikacji Authenticator.
## authentcator_app.gd sam podmienia kolor paska "fill" - tu go tylko zaokrąglamy.

func _ready() -> void:
	var app := get_parent() as PanelContainer
	PhoneTheme.style_app_root(app)

	var head := app.get_node_or_null("PanelContainer") as PanelContainer
	if head:
		head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		head.custom_minimum_size = Vector2(0, 56)
		head.add_theme_stylebox_override("panel", PhoneTheme.card(16, 10))
		var logo := head.get_node_or_null("TextureRect") as TextureRect
		if logo:
			logo.custom_minimum_size = Vector2(36, 36)
			logo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			logo.material = PhoneTheme.round_material(0.22)
		var t := head.get_node_or_null("Label") as Label
		if t:
			t.text = "Authenticator"
			t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			t.add_theme_font_size_override("font_size", 24)
			t.add_theme_color_override("font_color", PhoneTheme.COL_TEXT)

	var v := app.get_node_or_null("VBoxContainer") as VBoxContainer
	if v == null:
		return
	v.add_theme_constant_override("separation", 18)

	var cap := UiStyle.label("Kod weryfikacyjny", 18, PhoneTheme.COL_DIM)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(cap)
	v.move_child(cap, 0)

	var code := v.get_node_or_null("CodeLabel") as Label
	if code:
		code.add_theme_font_size_override("font_size", 64)
		code.add_theme_color_override("font_color", PhoneTheme.COL_TEXT)
		code.add_theme_stylebox_override("normal", PhoneTheme.card(22, 22))

	var bar := v.get_node_or_null("ProgressBar") as ProgressBar
	if bar:
		bar.custom_minimum_size = Vector2(320, 8)
		PhoneTheme.style_progress(bar)

	var note := UiStyle.label("Kod odświeża się co 10 sekund", 14, PhoneTheme.COL_DIM)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(note)
