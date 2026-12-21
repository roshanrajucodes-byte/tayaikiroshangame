
extends CharacterBody2D

const GRAVITY: int = 800
const MAX_VEL: int = 600
const FLAP_SPEED: int = -300

var flying: bool = false
var falling: bool = false

const START_POS = Vector2(100, 400)

func _ready():
	reset()

func reset():
	falling = false
	flying = false
	velocity = Vector2.ZERO
	position = START_POS
	set_rotation(0)

func _physics_process(delta):
	if flying or falling:
		velocity.y += GRAVITY * delta

		if velocity.y > MAX_VEL:
			velocity.y = MAX_VEL

		if flying:
			set_rotation(deg_to_rad(velocity.y * 0.05))
		elif falling:
			set_rotation(PI / 2)

		var collision = move_and_collide(velocity * delta)

		if collision:
			get_tree().current_scene.end_game()

func flap():
	if flying:
		velocity.y = FLAP_SPEED
