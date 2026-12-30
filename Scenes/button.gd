extends Button

@export var hover_scale: Vector2 = Vector2(1.1, 1.1) # 10% larger
@export var transition_duration: float = 0.15

var tween: Tween

func _ready() -> void:
	# Center the pivot point so it scales from the middle
	# Using call_deferred ensures the button's size is calculated first
	call_deferred("_center_pivot")
	
	# Connect hover signals via code
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _center_pivot() -> void:
	pivot_offset = size / 2.0

func _on_mouse_entered() -> void:
	_animate_scale(hover_scale)

func _on_mouse_exited() -> void:
	_animate_scale(Vector2.ONE)

func _animate_scale(target_scale: Vector2) -> void:
	# Stop any currently running animation so they don't fight each other
	if tween and tween.is_running():
		tween.kill()
		
	tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE) # Smooth ease
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", target_scale, transition_duration)
