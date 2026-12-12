extends Node
class_name PhoneMessagesSkin
## ETAP 4: wygląd aplikacji Wiadomości (lista czatów, widok rozmowy, dymki).
## Dymki powstają w czasie działania (messages_app.gd), więc stylizujemy je po wejściu do drzewa.

var _app: PanelContainer


func _ready() -> void:
	_app = get_parent() as PanelContainer
	PhoneTheme.style_app_root(_app)

	var vb := _app.get_node_or_null("VBoxContainer") as VBoxContainer
	if vb == null:
		return
	vb.add_theme_constant_override("separation", 12)

	var title := vb.get_node_or_null("TitleLabel") as Label
	if title:
		title.add_theme_font_size_override("font_size", 30)
		title.add_theme_color_override("font_color", PhoneTheme.COL_TEXT)

	_style_list(vb.get_node_or_null("ChatList") as ItemList)
	_style_chat(vb.get_node_or_null("ChatView") as VBoxContainer)


func _style_list(list: ItemList) -> void:
	if list == null:
		return
	list.custom_minimum_size = Vector2(0, 560)
	list.add_theme_font_size_override("font_size", 24)
	for c in ["font_color", "font_hovered_color", "font_selected_color"]:
		list.add_theme_color_override(c, PhoneTheme.COL_TEXT)
	var pad := StyleBoxEmpty.new()
	pad.content_margin_left = 4.0
	pad.content_margin_right = 4.0
	list.add_theme_stylebox_override("panel", pad)
	list.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	list.add_theme_stylebox_override("hovered", UiStyle.box(PhoneTheme.COL_CARD, 14, PhoneTheme.COL_BORDER, 1))
	var sel := UiStyle.box(PhoneTheme.COL_CARD_HOVER, 14, PhoneTheme.COL_ACCENT, 1)
	list.add_theme_stylebox_override("selected", sel)
	list.add_theme_stylebox_override("selected_focus", sel)
	list.add_theme_constant_override("v_separation", 14)
	list.add_theme_constant_override("h_separation", 12)


func _style_chat(cv: VBoxContainer) -> void:
	if cv == null:
		return
	cv.add_theme_constant_override("separation", 10)

	var head := cv.get_node_or_null("PanelContainer") as PanelContainer
	if head:
		head.custom_minimum_size = Vector2(0, 56)
		head.add_theme_stylebox_override("panel", PhoneTheme.card(16, 8))
		var back := head.get_node_or_null("BackButton") as Button
		if back:
			PhoneTheme.style_button(back, false, 26)
			back.custom_minimum_size = Vector2(44, 40)
			back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var name_l := head.get_node_or_null("ContactNameLabel") as Label
		if name_l:
			name_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			name_l.add_theme_font_size_override("font_size", 24)
			name_l.add_theme_color_override("font_color", PhoneTheme.COL_TEXT)

	var sc := cv.get_node_or_null("ScrollContainer") as ScrollContainer
	if sc:
		sc.custom_minimum_size = Vector2(0, 530)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		var mc := sc.get_node_or_null("MessagesContainer") as VBoxContainer
		if mc:
			mc.add_theme_constant_override("separation", 8)
			mc.child_entered_tree.connect(_style_bubble)


# Przychodzące: półprzezroczysty dymek po lewej; wychodzące (size_flags END): akcent po prawej
func _style_bubble(node: Node) -> void:
	var p := node as PanelContainer
	if p == null:
		return
	var outgoing := p.size_flags_horizontal == Control.SIZE_SHRINK_END
	var s := UiStyle.box(PhoneTheme.COL_ACCENT if outgoing else Color(1, 1, 1, 0.12), 18)
	if outgoing:
		s.corner_radius_bottom_right = 4
	else:
		s.corner_radius_bottom_left = 4
	s.content_margin_left = 12.0
	s.content_margin_right = 12.0
	s.content_margin_top = 9.0
	s.content_margin_bottom = 9.0
	p.add_theme_stylebox_override("panel", s)
	var l := p.get_node_or_null("MarginContainer/Label") as Label
	if l:
		l.add_theme_font_size_override("font_size", 20)
		l.add_theme_color_override("font_color", PhoneTheme.COL_TEXT)
