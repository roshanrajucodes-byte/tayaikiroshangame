extends Node

var time_left: float = 30.0
var game_over: bool = false

@onready var timer_label: Label = $"../TimerLabel"
# Called when the node enters the scene tree for the first time.
var score: int = 0
var changing_scene: bool = false

@onready var score_label: Label = $"../ScoreLabel"


func score_update(_mole_click_count: int) -> void:
	if changing_scene or game_over:
		return

	score += 1
	score_label.text = "Score: " + str(score)

	if score >= 15:
		changing_scene = true
		GameState.wackamole = true
		get_tree().change_scene_to_file("res://Scenes/dreamdimensionfinal.tscn")
		
func _process(delta: float) -> void:
	if game_over:
		return

	time_left -= delta

	if time_left <= 0:
		time_left = 30.0
		score = 0
		score_label.text = "Score: 0"

	timer_label.text = "Time: " + str(ceil(time_left))
