extends Node

@export var pipe_scene : PackedScene

var game_running : bool
var game_over
var scroll
var score
const SCROLL_SPEED: int = 6
var screensize : Vector2i
var ground_height : int
var pipes : Array
const PIPE_DELAY : int = 100
const PIPE_RANGE: int = 200
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screensize = get_window().size
	ground_height = $Ground.get_node("Sprite2d").texture.get_height()
	new_game()

func new_game():
	game_running = false
	game_over = false
	score = 0
	scroll = 0
	$catflap.reset()
	
func _input(event):
	if game_over == false:
		if event is InputEventMouseButton and event.pressed:
			if game_running == false:
				start_game()
			elif $catflap.flying:
				$catflap.flap()

func start_game():
	game_running = true
	$catflap.flying = true
	$catflap.flap()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_pipe_timer_timeout() -> void:
	pass # Replace with function body.
