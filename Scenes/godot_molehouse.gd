extends Node


# Called when the node enters the scene tree for the first time.
var score: int = 0

@onready var score_label: Label = $"../ScoreLabel"


func score_update(amount: int) -> void:
	score += 1
	score_label.text = "Score: " + str(score)
	print("Score updated: ", score)
