
extends Node

@export var pipe_scene: PackedScene

var game_running: bool
var game_over: bool
var scroll: float
var score: int

const SCROLL_SPEED: int = 6
const PIPE_DELAY: int = 100
const PIPE_RANGE: int = 200
const SCORE_LIMIT: int = 15

var screensize: Vector2i
var ground_height: int
var pipes: Array = []

func _ready() -> void:
	screensize = get_window().size
	randomize()
	new_game()

func new_game():
	game_running = false
	game_over = false
	score = 0

	$ScoreLabel.text = str(score)
	$catflap.reset()
	$PipeTimer.stop()

	for pipe in pipes:
		if is_instance_valid(pipe):
			pipe.queue_free()

	pipes.clear()

func _input(event):
	if event is InputEventMouseButton and event.pressed:
		if not game_over:
			if not game_running:
				start_game()
			elif $catflap.flying:
				$catflap.flap()

func start_game():
	game_running = true
	game_over = false

	$catflap.flying = true
	$catflap.flap()

	$PipeTimer.start()

func _process(delta: float) -> void:
	pass

func _on_pipe_timer_timeout() -> void:
	if not game_running:
		return

	if pipe_scene == null:
		return

	var pipe = pipe_scene.instantiate()

	var random_y = randf_range(
		screensize.y * 0.25,
		screensize.y * 0.65
	)

	pipe.position = Vector2(screensize.x + 50, random_y)

	add_child(pipe)
	pipes.append(pipe)

func add_score():
	score += 1
	$ScoreLabel.text = str(score)

	if score >= SCORE_LIMIT:
		game_running = false
		game_over = true
		$PipeTimer.stop()
		GameState.flappy_bird_complete = true
		get_tree().change_scene_to_file("res://Scenes/dreamdimensionfinal.tscn")

func end_game():
	if game_over or not game_running:
		return

	game_over = true
	game_running = false

	$catflap.flying = false
	$catflap.falling = false

	$PipeTimer.stop()

	await get_tree().create_timer(1.0).timeout
	new_game()
