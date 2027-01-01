extends Area2D


var player_in_range: bool = false
@export var dialogue_resource: DialogueResource
@export var dialogue_start: String = "start"
@onready var arrow = get_tree().current_scene.find_child("ObjectiveArrow", true, false)
func _ready() -> void:
	print("1. Area2D is ready! Monitoring: ", monitoring)
	print("2. Dialogue resource assigned: ", dialogue_resource)
	if GameState.spawn_at_wood_castle:
		var player = get_tree().current_scene.find_child("taya", true, false)
		var spawn = get_tree().current_scene.find_child("CastleExitSpawn", true, false)

		if player and spawn:
			player.global_position = spawn.global_position

		GameState.spawn_at_castle_exit = false

func _on_body_entered(body: Node2D) -> void:
	if body.name == "taya":
		player_in_range = true
		print("3. Something entered: ", body.name)

		if dialogue_resource == null:
			push_error("Dialogue Resource is NOT assigned!")
			return

		DialogueManager.show_dialogue_balloon(dialogue_resource, dialogue_start)

		if arrow:
			arrow.hide_arrow()
			
