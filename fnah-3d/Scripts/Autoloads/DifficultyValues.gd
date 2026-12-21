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
	var time: int
	
	func _oblicz(t: float) -> void:
		time_min = roundi(lerp(_time_min_easy, _time_min_hard, t))
		time_max = roundi(lerp(_time_max_easy, _time_max_hard, t))
		chance = lerp(_chance_easy, _chance_hard, t)
		degrees = lerp(_degrees_easy, _degrees_hard, t)
		time = time_max - time_min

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
	var time: int
	
	func _oblicz(t: float) -> void:
		time_min = roundi(lerp(_time_min_easy, _time_min_hard, t))
		time_max = roundi(lerp(_time_max_easy, _time_max_hard, t))
		chance = lerp(_chance_easy, _chance_hard, t)
		time = time_max - time_min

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
	var time: int
	
	func _oblicz(t: float) -> void:
		time_min = roundi(lerp(_time_min_easy, _time_min_hard, t))
		time_max = roundi(lerp(_time_max_easy, _time_max_hard, t))
		chance = lerp(_chance_easy, _chance_hard, t)
		time = time_max - time_min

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

class CoffeeData:
	@export var _coffee_replenish_easy: float = 1
	@export var _coffee_replenish_hard: float = 0.25
	@export var _fatigue_start_easy: float = 0.0
	@export var _fatigue_start_hard: float = 0.25
	@export var _fatigue_fall_asleep_easy: int = 10
	@export var _fatigue_fall_asleep_hard: int = 4
	
	var coffee_replenish: float
	var fatigue_start: float
	var fatigue_fall_asleep: int
	
	func _oblicz(t:float):
		coffee_replenish = lerp(_coffee_replenish_easy, _coffee_replenish_hard, t)
		fatigue_start = lerp(_fatigue_start_easy, _fatigue_start_hard, t)
		fatigue_fall_asleep = roundi(lerp(_fatigue_fall_asleep_easy, _fatigue_fall_asleep_hard, t))

class RequiredMaterialsData:
	@export var _laminator_breaks_easy: int = 10
	@export var _laminator_breaks_hard: int = 3
	
	var laminator_breaks: int
	
	func _oblicz(t:float):
		laminator_breaks = roundi(lerp(_laminator_breaks_easy, _laminator_breaks_hard, t))

class PlayerData:
	@export var _health_easy: int = 5
	@export var _health_hard: int = 1
	
	var health: int
	
	func oblicz(t:float, d:float):
		health = roundi(lerp(_health_easy, _health_hard, d))

var Mieciu: MieciuData = MieciuData.new()
var WiFi: WiFiData = WiFiData.new()
var Power: PowerData = PowerData.new()
var Ink: InkData = InkData.new()
var Coffee: CoffeeData = CoffeeData.new()
var RequiredMaterials: RequiredMaterialsData = RequiredMaterialsData.new()
var Player: PlayerData = PlayerData.new()
var Difficulty: int
var Diff: float
var Night: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func set_n_d(d:float, n:int):
	Diff = d
	Night = n

func calc_diff_setup(diff) -> void:
	Mieciu._oblicz(diff)
	WiFi._oblicz(diff)
	Power._oblicz(diff)
	Ink._oblicz(diff)
	Coffee._oblicz(diff)
	RequiredMaterials._oblicz(diff)
	Player.oblicz(diff, Diff)
	Difficulty = diff
