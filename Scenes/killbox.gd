extends Area2D
@onready var player: CharacterBody2D = $"../CharacterBody2D"
@onready var area_2d_2: Area2D = $"../Area2D2"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if is_in_group("player"):
		player.position = area_2d_2.position
