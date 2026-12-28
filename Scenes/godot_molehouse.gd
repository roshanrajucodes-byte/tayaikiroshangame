extends Node


# Called when the node enters the scene tree for the first time.
var score: int = 0
var changing_scene: bool = false

@onready var score_label: Label = $"../ScoreLabel"


func score_update(_mole_click_count: int) -> void:
	if changing_scene:
		return

	score += 1
	score_label.text = "Score: " + str(score)

	print("Total score: ", score)

	if score >= 15:
		changing_scene = true
		GameState.wackamole = true
		get_tree().change_scene_to_file("res://Scenes/dreamdimensionfinal.tscn")
