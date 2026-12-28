extends AnimatedSprite2D

func _ready() -> void:
	print("SPRITE LOADED")
	print("Flappy complete: ", GameState.flappy_bird_complete)
	print("Available animations: ", sprite_frames.get_animation_names())
	if GameState.wackamole:
		animation = "1 tower"
	elif GameState.sliderminigame:
		animation = "2 tower"
	elif GameState.flappy_bird_complete:
		animation = "3 tower"
	else:
		animation = "default"
	#animation change
	play()
	print("Current animation: ", animation)
