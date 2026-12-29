extends Area2D

var speed = 10
@onready var main_scene = get_parent()

func _process(delta: float) -> void:
	position.y += speed
	if position.y > 800 and GameState.taiyaki_caught <0 :
		GameState.taiyaki_caught -= 1
		queue_free()
	if GameState.taiyaki_caught == 0:
		LevelTransition.change_scene_to("res://Scenes/game.tscn")
func _on_body_entered(body: Node2D) -> void:
	get_parent().update_score()
	GameState.taiyaki_caught -= 1
	GameState.cooked_taiyaki += 1
	queue_free()
	
