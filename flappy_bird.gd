
extends Node

@export var pipe_scene: PackedScene

var game_running: bool
var game_over: bool
var scroll: float
var score: int

const SCROLL_SPEED: int = 6
const PIPE_DELAY: int = 100
const PIPE_RANGE: int = 200

var screensize: Vector2i
var ground_height: int
var pipes: Array = []

func _ready() -> void:
	print("GAME READY")

	screensize = get_window().size
	randomize()
	new_game()

func new_game():
	game_running = false
	game_over = false
	score = 0
	scroll = 0

	$catflap.reset()
	$PipeTimer.stop()

	for pipe in pipes:
		if is_instance_valid(pipe):
			pipe.queue_free()

	pipes.clear()

	print("NEW GAME")

func _input(event):
	if event is InputEventMouseButton and event.pressed:
		print("MOUSE CLICK DETECTED")

		if game_over == false:
			if game_running == false:
				start_game()
			elif $catflap.flying:
				$catflap.flap()

func start_game():
	print("START GAME CALLED")

	game_running = true
	game_over = false

	$catflap.flying = true
	$catflap.flap()

	$PipeTimer.start()

func _process(delta: float) -> void:
	pass

func _on_pipe_timer_timeout() -> void:
	print("PIPE TIMER FIRED")

	if not game_running:
		return

	if pipe_scene == null:
		print("ERROR: PIPE SCENE NOT ASSIGNED")
		return

	var pipe = pipe_scene.instantiate()

	var random_y = randf_range(
		screensize.y * 0.25,
		screensize.y * 0.65
	)

	pipe.position = Vector2(screensize.x + 50, random_y)

	add_child(pipe)
	pipes.append(pipe)

	print("PIPE SPAWNED")

func end_game():
	print("END GAME CALLED")
	print_stack()

	if game_over or not game_running:
		return

	game_over = true
	game_running = false

	$catflap.flying = false
	$catflap.falling = false

	$PipeTimer.stop()
	get_tree().change_scene_to_file("res://game.tscn")
