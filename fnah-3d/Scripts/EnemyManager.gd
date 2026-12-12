extends Node

var tick_time: float = 1.0 # czas ticku w sekundach

# Minimalny czas oddechu dla gracza po zakończonym ataku (w sekundach)
@export var global_attack_cooldown: float = 4.0

var is_global_cooldown: bool = false # czy jest w trakcie cooldownu
var underAttack: bool = false # czy jest jakikolwiek atak

var actual_tick = 0

# -----  Mietek  -----
var Mietek_chance: float = 0.05 # szansa na Mietka 0.0 - 1.0, przy tym ustawieniu jakis raz na minute
var Mietek_min: int = 30 # min tickow miedzy atakami
var Mietek_max: int = 120 # max tickow miedzy atakami
var Mietek_angle: int = 30 # dozwolony ruch kamery w stopniach
var Mietek_attack: bool = false # czy atakuje
var Mietek_return_tick: int = 0 # tick w ktorym zakonczyl atak
var Mietek_scena = preload("res://Scenes/Przeciwnicy/Mietek.tscn")

func _ready() -> void:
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
		if delta_ticks >= Mietek_max or (delta_ticks >= Mietek_min and randf() < Mietek_chance):
			_spawn_mietek()
	# --------------------

func _spawn_mietek() -> void:
	Mietek_attack = true
	var nowa_instancja = Mietek_scena.instantiate()
	add_child(nowa_instancja)

func _start_cooldown() -> void:
	is_global_cooldown = true
	await get_tree().create_timer(global_attack_cooldown).timeout
	is_global_cooldown = false
