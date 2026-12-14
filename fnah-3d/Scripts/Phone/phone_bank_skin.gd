extends Node
class_name PhoneBankSkin
## ETAP 2: wygląd aplikacji mBank (dodawany jako dziecko BankApp przez PhoneSkin).
## Ścieżki węzłów zostają, więc bank_app.gd działa bez zmian.

var _app: PanelContainer


func _ready() -> void:
	_app = get_parent() as PanelContainer
	PhoneTheme.style_app_root(_app)
	(_app.get_node("VBoxContainer") as VBoxContainer).add_theme_constant_override("separation", 18)
	_style_header()
	_style_main()
	_style_blik()
	_style_wireless()


func _style_header() -> void:
	var head := _app.get_node_or_null("VBoxContainer/PanelContainer") as PanelContainer
	if head == null:
		return
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.custom_minimum_size = Vector2(0, 56)
	head.add_theme_stylebox_override("panel", PhoneTheme.card(16, 10))

	var logo := head.get_node_or_null("TextureRect") as TextureRect
	if logo:
		logo.custom_minimum_size = Vector2(36, 36)
		logo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		logo.material = PhoneTheme.round_material(0.22)

	var t := head.get_node_or_null("Label") as Label
	if t:
		t.text = "mBank"
		t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		t.add_theme_font_size_override("font_size", 24)
		t.add_theme_color_override("font_color", PhoneTheme.COL_TEXT)


func _style_main() -> void:
	var main := _app.get_node_or_null("VBoxContainer/MainBankView") as VBoxContainer
	if main == null:
		return
	main.add_theme_constant_override("separation", 14)

	var cap := UiStyle.label("Dostępne środki", 16, PhoneTheme.COL_DIM)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main.add_child(cap)
	main.move_child(cap, 0)

	var bal := main.get_node_or_null("BalanceLabel") as Label
	if bal:
		bal.add_theme_font_size_override("font_size", 52)
		bal.add_theme_color_override("font_color", PhoneTheme.COL_TEXT)
		bal.add_theme_stylebox_override("normal", PhoneTheme.card(22, 22))

	var row := main.get_node_or_null("HBoxContainer") as HBoxContainer
	if row == null:
		return
	row.add_theme_constant_override("separation", 24)
	row.custom_minimum_size = Vector2(0, 205)
	for d in [["OpenBlikButton", "BLIK"], ["WirelessPay", "Płatność zbliżeniowa"]]:
		var b := row.get_node_or_null(d[0]) as TextureButton
		if b == null:
			continue
		b.custom_minimum_size = Vector2(160, 160)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		b.material = PhoneTheme.round_material(0.18)
		PhoneTheme.hover_scale(b, 1.05)
		var l := UiStyle.label(d[1], 15, PhoneTheme.COL_TEXT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_child(l)
		l.position = Vector2(-10, 168)
		l.size = Vector2(180, 22)


func _style_blik() -> void:
	var v := _app.get_node_or_null("VBoxContainer/BlikView") as VBoxContainer
	if v == null:
		return
	v.add_theme_constant_override("separation", 18)

	var title := v.get_node_or_null("TitleLabel") as Label
	if title:
		title.text = "Kod BLIK"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 22)
		title.add_theme_color_override("font_color", PhoneTheme.COL_DIM)

	var code := v.get_node_or_null("BlikCodeLabel") as Label
	if code:
		code.add_theme_font_size_override("font_size", 60)
		code.add_theme_color_override("font_color", PhoneTheme.COL_TEXT)
		code.add_theme_stylebox_override("normal", PhoneTheme.card(22, 22))

	var bar := v.get_node_or_null("TimeProgressBar") as ProgressBar
	if bar:
		bar.custom_minimum_size = Vector2(300, 8)
		PhoneTheme.style_progress(bar)

	var back := v.get_node_or_null("BackButton") as Button
	if back:
		PhoneTheme.style_button(back, false, 22)


func _style_wireless() -> void:
	var v := _app.get_node_or_null("VBoxContainer/WirelessView") as VBoxContainer
	if v == null:
		return
	v.add_theme_constant_override("separation", 18)

	var title := v.get_node_or_null("TitleLabel") as Label
	if title:
		title.text = "Płatność zbliżeniowa"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 22)
		title.add_theme_color_override("font_color", PhoneTheme.COL_DIM)

	var amount := v.get_node_or_null("Amount") as LineEdit
	if amount:
		PhoneTheme.style_edit(amount, 28)

	var bar := v.get_node_or_null("TimeProgressBar") as ProgressBar
	if bar:
		bar.custom_minimum_size = Vector2(300, 8)
		PhoneTheme.style_progress(bar, PhoneTheme.COL_OK)

	var back := v.get_node_or_null("BackButton") as Button
	if back:
		PhoneTheme.style_button(back, false, 22)
