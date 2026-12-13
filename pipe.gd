
extends Node2D

@export var speed: float = 250.0

func _process(delta: float) -> void:
	position.x -= speed * delta

	if position.x < -200:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.name == "catflap":
		get_tree().current_scene.end_game()
