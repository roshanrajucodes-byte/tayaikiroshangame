extends TextureRect

@export_group("Alpha Settings")
@export var min_alpha: float = 0.5
@export var max_alpha: float = 0.8
@export var min_alpha_speed: float = 0.2
@export var max_alpha_speed: float = 1.0

@export_group("Slide Settings")
@export var slide_range: float = 25.0  # Max pixels to drift in any direction
@export var min_slide_speed: float = 1.0
@export var max_slide_speed: float = 3.0

var _start_position: Vector2

func _ready() -> void:
	# Remember the starting position so it only drifts around the center
	_start_position = position
	
	_animate_random_alpha()
	_animate_random_slide()

func _animate_random_alpha() -> void:
	var target_alpha = randf_range(min_alpha, max_alpha)
	var duration = randf_range(min_alpha_speed, max_alpha_speed)
	
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", target_alpha, duration)
	tween.tween_callback(_animate_random_alpha)

func _animate_random_slide() -> void:
	# Pick a random X and Y offset within the allowed slide range
	var random_offset = Vector2(
		randf_range(-slide_range, slide_range),
		randf_range(-slide_range, slide_range)
	)
	var target_pos = _start_position + random_offset
	var duration = randf_range(min_slide_speed, max_slide_speed)
	
	var tween = create_tween()
	# Sine easing makes the sliding float smoothly instead of stopping abruptly
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position", target_pos, duration)
	tween.tween_callback(_animate_random_slide)


func _on_zoomout_body_entered(body: Node2D) -> void:
	pass # Replace with function body.
