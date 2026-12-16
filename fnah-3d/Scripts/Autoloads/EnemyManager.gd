extends Node

var tick_time: float = 1.0 # czas ticku w sekundach

# Minimalny czas oddechu dla gracza po zakończonym ataku (w sekundach)
@export var global_attack_cooldown: float = 4.0

var is_global_cooldown: bool = false # czy jest w trakcie cooldownu
var underAttack: bool = false # czy jest jakikolwiek atak

var diff_mietek: DiffData.MieciuData
var diff_wifi: DiffData.WiFiData
var diff_korki: DiffData.PowerData

var actual_tick = 0

# -----  Mietek  -----
var Mietek_attack: bool = false # czy atakuje
var Mietek_return_tick: int = 0 # tick w ktorym zakonczyl atak
var Mietek_scena = preload("res://Scenes/Przeciwnicy/Mietek.tscn")

var Wifi_return_tick: int = 0
var Korki_return_tick: int = 0

func _ready() -> void:
	pass

func start_real():
	_set_data()
	var timer := Timer.new()
	timer.wait_time = tick_time
	timer.autostart = true
	timer.timeout.connect(tick)
	add_child(timer)
	

func tick() -> void:
	actual_tick += 1
	# -----  Mietek  -----
	if not Mietek_attack:
		var delta_ticks = actual_tick - Mietek_return_tick
		var multiplier:float = 2.0*float(delta_ticks-diff_mietek.time_min)/float(diff_mietek.time)
		if delta_ticks >= diff_mietek.time_max or (delta_ticks >= diff_mietek.time_min and randf() < diff_mietek.chance*multiplier):
			_spawn_mietek()
	# -----  WiFi    -----
	if Sabotages.does_wifi_work():
		var delta_ticks = actual_tick - Wifi_return_tick
		var multiplier:float = 2.0*float(delta_ticks-diff_wifi.time_min)/float(diff_wifi.time)
		if delta_ticks >= diff_wifi.time_max or (delta_ticks >= diff_wifi.time_min and randf() < diff_wifi.chance*multiplier):
			Sabotages.break_wifi()
	# -----  Korki   -----
	if Sabotages.do_korki_work():
		var delta_ticks = actual_tick - Korki_return_tick
		var multiplier:float = 2.0*float(delta_ticks-diff_korki.time_min)/float(diff_korki.time)
		if delta_ticks >= diff_korki.time_max or (delta_ticks >= diff_korki.time_min and randf() < diff_korki.chance*multiplier):
			Sabotages.break_korki()
	# --------------------

func _spawn_mietek() -> void:
	Mietek_attack = true
	var nowa_instancja = Mietek_scena.instantiate()
	add_child(nowa_instancja)

func _start_cooldown() -> void:
	is_global_cooldown = true
	await get_tree().create_timer(global_attack_cooldown).timeout
	is_global_cooldown = false

func _set_data() -> void:
	diff_mietek = DiffData.Mieciu
	diff_wifi = DiffData.WiFi
	diff_korki = DiffData.Power
