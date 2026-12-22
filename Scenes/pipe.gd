
extends Node2D

@export var speed: float = 250.0

var scored: bool = false

func _process(delta: float) -> void:
	position.x -= speed * delta

	var bird = get_tree().current_scene.get_node_or_null("catflap")

	if bird != null and not scored:
		if position.x < bird.global_position.x:
			scored = true
			get_tree().current_scene.add_score()

	if position.x < -200:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.name == "catflap":
		get_tree().current_scene.end_game()
