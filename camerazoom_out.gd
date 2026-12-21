extends Area2D
var player_in_range = false


func _on_body_entered(body: Node2D) -> void:
	if body.name == "player":
		player_in_range = true
		print("Player entered the Area2D range.")
		if label and not is_minigame_active:
			label.visible = true
