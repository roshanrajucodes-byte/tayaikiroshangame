extends CharacterBody2D

const SPEED = 700.0

var direction := Vector2.ZERO
var moving := false

func _physics_process(delta: float) -> void:

	# Get input only when stopped
	if not moving:
		if Input.is_action_just_pressed("ui_left"):
			direction = Vector2.LEFT
		elif Input.is_action_just_pressed("ui_right"):
			direction = Vector2.RIGHT
		elif Input.is_action_just_pressed("ui_up"):
			direction = Vector2.UP
		elif Input.is_action_just_pressed("ui_down"):
			direction = Vector2.DOWN

		if direction != Vector2.ZERO:
			moving = true

	if moving:
		velocity = direction * SPEED
		move_and_slide()

		# Check if collision blocks the current direction
		for i in range(get_slide_collision_count()):
			var collision = get_slide_collision(i)
			var normal = collision.get_normal()

			if normal.dot(direction) < -0.9:
				moving = false
				direction = Vector2.ZERO
				velocity = Vector2.ZERO
				break
