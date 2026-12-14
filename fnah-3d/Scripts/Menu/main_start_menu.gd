extends Node2D


@export var diff: HSlider

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass



func _on_button_pressed() -> void:
	DiffData.calc_diff_setup(diff.value)
	print("difficulty is ", diff.value*4, " out of 0-4")
	print("dla mietka min czas to ", DiffData.Mieciu.time_min)
	GameManager.start_game()
	get_tree().change_scene_to_file("res://Scenes/World/model_harcowka.tscn")
