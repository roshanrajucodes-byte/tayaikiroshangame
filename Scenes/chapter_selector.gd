extends Control


# Called when the node enters the scene tree for the first time.



func _on_chapter_1_pressed() -> void:
	LevelTransition.change_scene_to("res://Scenes/game.tscn")
	


func _on_chapter_2_pressed() -> void:
	LevelTransition.change_scene_to("res://Scenes/Chapter2_the_start.tscn")
	

func _on_return_pressed() -> void:
	LevelTransition.change_scene_to("res://Scenes/menu_main.tscn")
