
extends TextureRect

signal minigame_finished(success: bool)
signal bonus_done()
signal fail()

@export var duration: float = 1.0
@export var indicator: TextureRect
@export var bonusRangeX: Vector2 = Vector2(93.0, 120.0)
@export var min_duration: float = 0.5
@export var max_duration: float = 1.5

var xEndPosition: float
var is_moving: bool = false
var current_duration: float
var direction: int = -1

func _ready() -> void:
	if indicator:
		xEndPosition = 0.0 - (indicator.size.x / 2)
	else:
		push_error("ERROR: No indicator assigned in the Inspector!")

func start() -> void:
	if not indicator:
		return

	current_duration = randf_range(min_duration, max_duration)

	visible = true
	indicator.position.x = size.x - (indicator.size.x / 2)
	indicator.position.y = (size.y / 2) - (indicator.size.y / 2)

	direction = -1
	is_moving = true
	set_process(true)

	print("Indicator duration: ", current_duration)

func _process(delta: float) -> void:
	if not is_moving or not indicator:
		return

	if size.x <= 0:
		return

	indicator.position.x += direction * (size.x / current_duration) * delta

	if indicator.position.x <= xEndPosition:
		indicator.position.x = xEndPosition
		direction = 1

	elif indicator.position.x >= size.x - (indicator.size.x / 2):
		indicator.position.x = size.x - (indicator.size.x / 2)
		direction = -1

func _input(event: InputEvent) -> void:
	if not is_moving:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_finish()

func _finish():
	is_moving = false
	set_process(false)

	var inBonusRange = _in_range(bonusRangeX)

	if inBonusRange:
		minigame_finished.emit(true)
		GameState.taiyaki_caught += 1
		print(GameState.taiyaki_caught)
		bonus_done.emit()
		print("you caught the taiyaki")
	else:
		minigame_finished.emit(false)
		fail.emit()

	visible = false

func _in_range(eventRange: Vector2):
	if not indicator:
		return false

	var indicatorCenter = indicator.position.x + (indicator.size.x / 2)

	return indicatorCenter >= eventRange.x and indicatorCenter <= eventRange.y
