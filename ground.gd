extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.name == "catflap":
		get_tree().current_scene.end_game()
