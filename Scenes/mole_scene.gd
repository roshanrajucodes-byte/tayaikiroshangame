extends Node2D # Or whatever root node type that scene uses

@onready var label: Label = $ScoreLabel # Change "Label" if your node is named differently


func _on_target_update_score(new_count: int) -> void:
	label.text = "Clicked! Total: %d" % new_count
	
