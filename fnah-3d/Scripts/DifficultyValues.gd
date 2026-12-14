extends Node

class MieciuData:
	@export var _time_min_easy: int = 45
	@export var _time_min_hard: int = 30
	@export var _time_max_easy: int = 60
	@export var _time_max_hard: int = 45
	@export var _chance_easy: float = 0.05
	@export var _chance_hard: float = 0.1
	@export var _degrees_easy: int = 90
	@export var _degrees_hard: int = 30
	
	var time_min: int
	var time_max: int
	var chance: float
	var degrees: int
	
	func _oblicz(t: float) -> void:
		time_min = roundi(lerp(_time_min_easy, _time_min_hard, t))
		time_max = roundi(lerp(_time_max_easy, _time_max_hard, t))
		chance = lerp(_chance_easy, _chance_hard, t)
		degrees = lerp(_degrees_easy, _degrees_hard, t)

class WiFiData:
	@export var _time_min_easy: int = 180
	@export var _time_min_hard: int = 120
	@export var _time_max_easy: int = 240
	@export var _time_max_hard: int = 180
	@export var _chance_easy: float = 0.02
	@export var _chance_hard: float = 0.05
	
	var time_min: int
	var time_max: int
	var chance: float
	
	func _oblicz(t: float) -> void:
		time_min = roundi(lerp(_time_min_easy, _time_min_hard, t))
		time_max = roundi(lerp(_time_max_easy, _time_max_hard, t))
		chance = lerp(_chance_easy, _chance_hard, t)

class PowerData:
	@export var _time_min_easy: int = 180
	@export var _time_min_hard: int = 120
	@export var _time_max_easy: int = 240
	@export var _time_max_hard: int = 180
	@export var _chance_easy: float = 0.02
	@export var _chance_hard: float = 0.05
	
	var time_min: int
	var time_max: int
	var chance: float
	
	func _oblicz(t: float) -> void:
		time_min = roundi(lerp(_time_min_easy, _time_min_hard, t))
		time_max = roundi(lerp(_time_max_easy, _time_max_hard, t))
		chance = lerp(_chance_easy, _chance_hard, t)

class InkData:
	@export var _start_ink_easy: int = 100
	@export var _start_ink_hard: int = 0
	@export var _use_ink_easy: int = 10
	@export var _use_ink_hard: int = 25
	
	var start_ink: int
	var use_ink: int
	
	func _oblicz(t: float) -> void:
		start_ink = roundi(lerp(_start_ink_easy, _start_ink_hard, t))
		use_ink = roundi(lerp(_use_ink_easy, _use_ink_hard, t))
	
	
var Mieciu: MieciuData = MieciuData.new()
var WiFi: WiFiData = WiFiData.new()
var Power: PowerData = PowerData.new()
var Ink: InkData = InkData.new()
var Difficulty: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func calc_diff_setup(difficulty) -> void:
	Mieciu._oblicz(difficulty)
	WiFi._oblicz(difficulty)
	Power._oblicz(difficulty)
	Ink._oblicz(difficulty)
	Difficulty = difficulty*4
