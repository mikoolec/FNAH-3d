extends Node

@onready var kamera: Camera3D = get_viewport().get_camera_3d()
@onready var odtwarzacz = $AudioStreamPlayer

var kat_poczatkowy: float = 0.0
var zapisano: bool = false
var kill: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	odtwarzacz.stream = load("res://Assets/Sounds/amogus_sus.mp3")
	odtwarzacz.play()
	await get_tree().create_timer(5.5).timeout
	if not kill:
		EnemyManager.Mietek_return_tick = EnemyManager.actual_tick
		EnemyManager.Mietek_attack = false
		queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not zapisano:
		await get_tree().create_timer(0.5).timeout
		zapamietaj_kat_kamery()
		zapisano = true
	
	if czy_obrocil_sie_za_bardzo() and not kill:
		kill = true
		FatigueManager.fatigue = 1.0
		await get_tree().create_timer(1.0).timeout
		play_sound(load("res://Assets/Sounds/william-aftons-death.mp3"), 10, 1 )
		play_sound(load("res://Assets/Sounds/careless-whisper-randomly-trimmed-part.mp3"), 10, 1 )
		play_sound(load("res://Assets/Sounds/metal-pipe-clang.mp3"), 3, 1 )
		play_sound(load("res://Assets/Sounds/michael-jackson-hee-hee.mp3"), 10, 1 )
		play_sound(load("res://Assets/Sounds/szatanie-moja-dupa.mp3"), 20, 1 )
		play_sound(load("res://Assets/Sounds/trener-kurwa.mp3"), 3, 1 )
		await odtwarzacz.finished
	
	

# 1. Wywołujesz tę funkcję w momencie rozpoczęcia sprawdzania (np. gdy Mietek się pojawia)
func zapamietaj_kat_kamery() -> void:
	var kamera = get_viewport().get_camera_3d()
	kat_poczatkowy = kamera.global_rotation_degrees.y

# 2. Wywołujesz tę funkcję w _process(delta) lub w pętli, aby sprawdzić czy gracz się odwrócił
func czy_obrocil_sie_za_bardzo() -> bool:
	var kamera = get_viewport().get_camera_3d()
	var aktualny_kat: float = kamera.global_rotation_degrees.y
	
	var roznica_w_radianach: float = angle_difference(deg_to_rad(kat_poczatkowy), deg_to_rad(aktualny_kat))
	var roznica_w_stopniach: float = rad_to_deg(roznica_w_radianach)
	
	return abs(roznica_w_stopniach) > DiffData.Mieciu.degrees



func play_sound(stream: AudioStream, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.bus = &"SFX" # Opcjonalnie: przypisz odpowiednią szynę audio
	
	# Automatyczne usunięcie węzła po zakończeniu dźwięku
	player.finished.connect(player.queue_free)
	
	add_child(player)
	player.play()
