extends Node
class_name PhoneNotifier
## ETAP 5: powiadomienia telefonu - baner wysuwany od góry jak w Androidzie.
## Dodawany jako dziecko PhoneContol przez PhoneSkin. Sam reaguje na SMSManager.sms_received.
##
## Z innych miejsc w grze (np. bank, authenticator):
##   get_tree().get_first_node_in_group("phone_notifier").notify(&"bank", "mBank", "Stan konta: 1500 zł")
## Trzeci argument to treść, czwarty (opcjonalny) to dane dla aplikacji, np. {"chat": "Krystian"}.

# --- USTAWIENIA (do edycji) ---
const SOUND_PATH := "res://Assets/Sounds/notification.wav"
const SOUND_DB := -2.0              # głośność dźwięku (dB); telefon "w kieszeni" = zawsze słyszalny
const STAY_TIME := 4.0              # ile sekund baner wisi na ekranie
const SHOW_TIME := 0.45             # czas wysuwania (s)
const HIDE_TIME := 0.35             # czas chowania (s)
const SNAP_TIME := 0.2              # czas powrotu banera po niedokończonym przeciągnięciu (s)
const MOVE_TRANS := Tween.TRANS_CUBIC   # rodzaj krzywej ruchu
const MOVE_EASE := Tween.EASE_OUT       # EASE_OUT = zwalnianie przed celem

const MARGIN_X := 12.0              # odstęp banera od boków ekranu
const REST_Y := 10.0                # pozycja banera, gdy jest wysunięty
const HEIGHT := 76.0
const DISMISS_X := 90.0             # tyle px w bok chowa baner po puszczeniu
const DISMISS_Y := 20.0             # tyle px w górę chowa baner po puszczeniu
const CLICK_SLOP := 8.0             # ruch mniejszy niż to = zwykłe kliknięcie

enum State { HIDDEN, SHOWING, VISIBLE, HIDING }

const APPS := {
	&"sms": {"name": "Wiadomości", "icon_node": "SmsIcon"},
	&"bank": {"name": "mBank", "icon_node": "BankIcon"},
	&"auth": {"name": "Authenticator", "icon_node": "AuthenticatorIcon"},
}

var _phone: Control
var _banner: PanelContainer
var _icon: TextureRect
var _app_lbl: Label
var _title: Label
var _text: Label
var _timer: Timer
var _player: AudioStreamPlayer
var _tween: Tween
var _state: State = State.HIDDEN
var _current: Dictionary = {}

var _pressed: bool = false
var _grab: Vector2 = Vector2.ZERO
var _drag_total: float = 0.0


func _ready() -> void:
	_phone = get_parent() as Control
	add_to_group("phone_notifier")
	_build_banner()
	_build_audio()
	SMSManager.sms_received.connect(_on_sms_received)


# =========================================================================
# API
# =========================================================================

func notify(app: StringName, title: String, text: String, data: Dictionary = {}) -> void:
	_current = {"app": app, "data": data}
	_fill(app, title, text)
	_play_sound()
	_pressed = false
	_timer.stop()
	if _state == State.HIDING and absf(_banner.position.x - MARGIN_X) > 4.0:
		_banner.position = _hidden_pos()   # chowany w bok - nowy baner wjeżdża od góry
	_show()


func _on_sms_received(sender: String, message: String) -> void:
	# rozmowa z tym nadawcą jest właśnie otwarta - sam dźwięk, bez banera
	var m := _phone.get_node_or_null("MessagesApp")
	if m and m.visible and m.get("current_active_chat") == sender:
		_play_sound()
		return
	notify(&"sms", sender, message, {"chat": sender})


# =========================================================================
# BUDOWA
# =========================================================================

func _build_banner() -> void:
	var size := Vector2(PhoneTheme.SCREEN.x - MARGIN_X * 2.0, HEIGHT)
	_banner = PanelContainer.new()
	_banner.name = "NotificationBanner"
	_banner.visible = false
	_banner.mouse_filter = Control.MOUSE_FILTER_STOP
	_banner.custom_minimum_size = size
	_banner.size = size
	_banner.position = _hidden_pos()

	var st := UiStyle.box(Color(0.11, 0.13, 0.21, 0.97), 20, Color(1, 1, 1, 0.18), 1)
	st.shadow_size = 14
	st.shadow_color = Color(0, 0, 0, 0.45)
	st.shadow_offset = Vector2(0, 4)
	st.content_margin_left = 14.0
	st.content_margin_right = 14.0
	st.content_margin_top = 10.0
	st.content_margin_bottom = 10.0
	_banner.add_theme_stylebox_override("panel", st)
	_phone.add_child(_banner)   # na końcu = nad wszystkim
	_banner.gui_input.connect(_on_banner_input)

	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 12)
	_banner.add_child(h)

	_icon = TextureRect.new()
	_icon.custom_minimum_size = Vector2(44, 44)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_SCALE
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.material = PhoneTheme.round_material(0.24)
	h.add_child(_icon)

	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)

	_app_lbl = UiStyle.label("", 13, PhoneTheme.COL_DIM)
	_title = UiStyle.label("", 18, PhoneTheme.COL_TEXT)
	_text = UiStyle.label("", 15, PhoneTheme.COL_DIM)
	for l in [_app_lbl, _title, _text]:
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		v.add_child(l)


func _build_audio() -> void:
	_player = AudioStreamPlayer.new()   # nie 3D: słychać zawsze, niezależnie od tego, gdzie jest telefon
	_player.name = "NotificationSound"
	if ResourceLoader.exists(SOUND_PATH):
		_player.stream = load(SOUND_PATH)
	_player.volume_db = SOUND_DB
	_player.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") != -1 else &"Master"
	add_child(_player)

	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(func(): _hide(Vector2.UP))
	add_child(_timer)


func _fill(app: StringName, title: String, text: String) -> void:
	var def: Dictionary = APPS.get(app, {})
	_app_lbl.text = def.get("name", "Telefon")
	_title.text = title
	_text.text = text.replace("\n", " ")
	_icon.texture = null
	var node_name: String = def.get("icon_node", "")
	if node_name != "":
		var b := _phone.get_node_or_null(node_name) as TextureButton
		if b:
			_icon.texture = b.texture_normal


func _play_sound() -> void:
	if _player.stream:
		_player.play()


# =========================================================================
# ANIMACJE
# =========================================================================

func _rest_pos() -> Vector2:
	return Vector2(MARGIN_X, REST_Y)


func _hidden_pos() -> Vector2:
	return Vector2(MARGIN_X, -HEIGHT - 30.0)


func _kill_tween() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()


func _show() -> void:
	_kill_tween()
	_phone.move_child(_banner, -1)
	_banner.visible = true
	_banner.modulate.a = 1.0
	_state = State.SHOWING
	var full := _rest_pos().y - _hidden_pos().y
	var dist := _banner.position.distance_to(_rest_pos())
	var t := SHOW_TIME * clampf(dist / full, 0.25, 1.0)
	_tween = create_tween()
	_tween.tween_property(_banner, "position", _rest_pos(), t).set_trans(MOVE_TRANS).set_ease(MOVE_EASE)
	_tween.tween_callback(_on_shown)


func _on_shown() -> void:
	_state = State.VISIBLE
	if not _pressed:
		_timer.start(STAY_TIME)


# dir: UP / LEFT / RIGHT
func _hide(dir: Vector2) -> void:
	if _state == State.HIDDEN or _state == State.HIDING:
		return
	_timer.stop()
	_pressed = false
	_kill_tween()
	_state = State.HIDING
	var target := _banner.position
	var t := HIDE_TIME
	if dir.x < 0.0:
		target.x = -_banner.size.x - 24.0
		t = 0.3
	elif dir.x > 0.0:
		target.x = PhoneTheme.SCREEN.x + 24.0
		t = 0.3
	else:
		target.y = -HEIGHT - 30.0
	_tween = create_tween()
	_tween.tween_property(_banner, "position", target, t).set_trans(MOVE_TRANS).set_ease(MOVE_EASE)
	if dir.x != 0.0:
		_tween.parallel().tween_property(_banner, "modulate:a", 0.0, t)
	_tween.tween_callback(_on_hidden)


func _on_hidden() -> void:
	_state = State.HIDDEN
	_banner.visible = false
	_banner.modulate.a = 1.0
	_banner.position = _hidden_pos()
	_current = {}


func _snap_back() -> void:
	_kill_tween()
	_state = State.SHOWING
	_tween = create_tween()
	_tween.tween_property(_banner, "position", _rest_pos(), SNAP_TIME).set_trans(MOVE_TRANS).set_ease(MOVE_EASE)
	_tween.parallel().tween_property(_banner, "modulate:a", 1.0, SNAP_TIME)
	_tween.tween_callback(_on_shown)


# =========================================================================
# MYSZ: kliknięcie i przeciąganie
# =========================================================================
# Uwaga: zdarzenia myszy trafiają do viewportu telefonu z dwóch źródeł (player.gd i phone_interface.gd),
# a to drugie ma współrzędne poza ekranem. Dlatego ignorujemy zdarzenia spoza ekranu,
# a puszczenie przycisku wykrywamy w _process przez Input (działa też poza ekranem telefonu).

func _on_banner_input(event: InputEvent) -> void:
	if _state == State.HIDDEN or _state == State.HIDING:
		return
	var mb := event as InputEventMouseButton
	var mm := event as InputEventMouseMotion
	if mb == null and mm == null:
		return
	var local: Vector2 = (event as InputEventMouse).position
	if not Rect2(Vector2.ZERO, _phone.size).grow(2.0).has_point(_banner.position + local):
		return

	if mb:
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed and not _pressed:
			_pressed = true
			_grab = local
			_drag_total = 0.0
			_timer.stop()
			_kill_tween()
			_state = State.VISIBLE   # przejęty ręką - animacja wysuwania przerwana
	elif mm and _pressed:
		var delta := local - _grab
		_drag_total += delta.length()
		var p := _banner.position + delta
		p.y = minf(p.y, REST_Y)      # w dół nie da się ściągnąć
		_banner.position = p
		var d := p - _rest_pos()
		_banner.modulate.a = 1.0 - clampf(maxf(absf(d.x) / 300.0, -d.y / 100.0), 0.0, 0.6)


func _process(_delta: float) -> void:
	if _pressed and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_pressed = false
		_release()


func _release() -> void:
	if _state != State.VISIBLE:
		return
	var d := _banner.position - _rest_pos()
	if _drag_total < CLICK_SLOP:
		_snap_back()
		_open_current()
	elif d.x <= -DISMISS_X:
		_hide(Vector2.LEFT)
	elif d.x >= DISMISS_X:
		_hide(Vector2.RIGHT)
	elif d.y <= -DISMISS_Y:
		_hide(Vector2.UP)
	else:
		_snap_back()


# =========================================================================
# OTWIERANIE APLIKACJI
# =========================================================================

func _open_current() -> void:
	var app: StringName = _current.get("app", &"")
	var data: Dictionary = _current.get("data", {})
	_hide(Vector2.UP)
	await _open_app(app, data)


func _open_app(app: StringName, data: Dictionary) -> void:
	for n in ["AuthentcatorApp", "MessagesApp", "BankApp"]:
		var a := _phone.get_node_or_null(n) as Control
		if a:
			a.visible = false
	match app:
		&"sms":
			var m := _phone.get_node_or_null("MessagesApp") as Control
			if m:
				m.visible = true
				await get_tree().process_frame   # niech układ się policzy (szerokość dymków)
				if data.has("chat") and m.has_method("open_chat"):
					m.open_chat(data["chat"])
		&"bank":
			var b := _phone.get_node_or_null("BankApp") as Control
			if b:
				b.visible = true
		&"auth":
			var a2 := _phone.get_node_or_null("AuthentcatorApp") as Control
			if a2:
				a2.visible = true
