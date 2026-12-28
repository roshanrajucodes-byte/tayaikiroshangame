extends Area2D

signal update_score

@onready var timer: Timer = $Timer
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

@export var bank_height := 50.0
@export var ease_value := 0.5
var click_count: int = 0 
var rand_int: int
var hitable: bool = false
var mouse_in: bool = false
var init_pos: Vector2


func _ready() -> void:
	init_pos = position
	collision_shape.set_deferred("disabled", true)

	var parent := get_parent()
	if parent and parent.has_method("score_update"):
		if not update_score.is_connected(parent.score_update):
			update_score.connect(parent.score_update)
	print("[DEBUG] Ready | init_pos=", init_pos, " | hitable=", hitable)
	
	


func move_up() -> void:
	print("[DEBUG] move_up() called | pos=", position)
	collision_shape.set_deferred("disabled", false)
	var target_pos := init_pos - Vector2(0, bank_height)
	var tween := create_tween()
	tween.tween_property(self, "position", target_pos, 0.25) \
		.set_trans(Tween.TRANS_CUBIC) \
		.set_ease(Tween.EASE_OUT)
	timer.start()


func move_down() -> void:
	print("[DEBUG] move_down() called | pos=", position)
	hitable = false
	collision_shape.set_deferred("disabled", true)
	var tween := create_tween()
	tween.tween_property(self, "position", init_pos, 0.25) \
		.set_trans(Tween.TRANS_CUBIC) \
		.set_ease(Tween.EASE_OUT)
	timer.start()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("click") and mouse_in and hitable:
		click_count += 1
		print("[CLICKED] Hit! Total: ", click_count)
		move_down()
		update_score.emit(click_count)

	if event.is_action_pressed("click"):
		print("[DEBUG] Click pressed | mouse_in=", mouse_in, " | hitable=", hitable)

func _on_mouse_entered() -> void:
	mouse_in = true
	print("[DEBUG] mouse_entered")


func _on_mouse_exited() -> void:
	mouse_in = false
	print("[DEBUG] mouse_exited")


func _on_timer_timeout() -> void:
	rand_int = randi() % 11
	print("[DEBUG] Timer tick | rand_int=", rand_int, " | hitable=", hitable)
	print("Tick! rand_int=", rand_int, " hitable=", hitable)
	if rand_int > 5 and not hitable:
		hitable = true
		move_up()
	elif rand_int <= 5 and hitable:
		hitable = false
		move_down()
