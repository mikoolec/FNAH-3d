extends Node2D


@export var diff: HSlider
@export var night: HSlider

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass



func _on_button_pressed() -> void:
	var difficulty:float = ( (diff.value) + (night.value - 1.0)/5.0 ) / 2.0
	print("Wybrana noc: ", night.value, " z 1 - 6")
	print("Wybrana trudność: ", diff.value, " z 0 - 1")
	print("Sumaryczna trudność: ", difficulty, " z 0 - 1")
	DiffData.set_n_d(diff.value, night.value)
	DiffData.calc_diff_setup(difficulty)
	print("dla mietka min czas to ", DiffData.Mieciu.time_min)
	print(" = ")
	GameManager.start_game()
	get_tree().change_scene_to_file("res://Scenes/World/model_harcowka.tscn")
