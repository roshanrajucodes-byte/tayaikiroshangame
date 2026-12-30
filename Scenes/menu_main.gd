extends Control




func _on_play_pressed() -> void:
	LevelTransition.change_scene_to("res://Scenes/chapter_selector.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
