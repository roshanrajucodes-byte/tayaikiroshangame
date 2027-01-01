
extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect

var scene_to_load: String
var color_rect_tween: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	color_rect.color = Color.BLACK
	color_rect.modulate.a = 0.0
	color_rect.visible = true

func change_scene_to(scene_path: String) -> void:
	if color_rect_tween and color_rect_tween.is_running():
		color_rect_tween.kill()

	scene_to_load = scene_path
	get_tree().paused = true

	color_rect_tween = create_tween()
	color_rect_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	color_rect_tween.set_trans(Tween.TRANS_SINE)

	color_rect_tween.tween_property(
		color_rect, "modulate:a", 1.0, 0.2
	)

	color_rect_tween.tween_callback(_load_new_scene)

func _load_new_scene() -> void:
	get_tree().paused = false

	var error = get_tree().change_scene_to_file(scene_to_load)

	if error != OK:
		print("Scene change failed: ", error)
		return

	color_rect.modulate.a = 1.0

	color_rect_tween = create_tween()
	color_rect_tween.set_trans(Tween.TRANS_SINE)
	color_rect_tween.tween_property(
		color_rect, "modulate:a", 0.0, 0.2
	)
