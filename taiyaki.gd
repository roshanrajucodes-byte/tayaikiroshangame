extends Area2D

var speed = 10
@onready var main_scene = get_parent()

func _process(delta: float) -> void:
	position.y += speed
	if position.y > 800:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	get_parent().update_score()
	queue_free()
