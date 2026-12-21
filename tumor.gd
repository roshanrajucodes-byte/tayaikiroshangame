extends Area2D
var player_in_range: bool = false
@onready var player: CharacterBody2D = $"../player"
@export var zoomed_out_value := Vector2(0.9, 0.9)
@export var default_zoom := Vector2(1.0, 1.0)

@export var dialogue_resource: DialogueResource
@export var dialogue_start: String = "start"
@onready var arrow = get_tree().current_scene.find_child("ObjectiveArrow", true, false)
func _ready() -> void:
	print("1. Area2D is ready! Monitoring: ", monitoring)
	print("2. Dialogue resource assigned: ", dialogue_resource)

func _on_body_entered(body: Node2D) -> void:
	
	if body.name == "player":
		player_in_range = true
		var cam := body.get_node_or_null("Camera2D") as Camera2D
		if cam:
			var tween := create_tween()
			tween.tween_property(cam, "zoom", zoomed_out_value, 0.5)
		print("3. Something entered: ", body.name, " | Groups: ", body.get_groups())
		DialogueManager.show_dialogue_balloon(dialogue_resource, dialogue_start)
		
