extends CharacterBody2D
@onready var animated: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 600

func _physics_process(delta: float) -> void:
	var  direction := Input.get_axis("ui_left","ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	move_and_slide()
func _ready() -> void:
	animated.sprite_frames.set_animation_loop("walk", true)
	animated.play("default")
#bro
