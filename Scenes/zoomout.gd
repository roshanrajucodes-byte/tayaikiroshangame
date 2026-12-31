extends Area2D

var player_in_range: bool = false
@onready var taya: CharacterBody2D = $"../taya"
@export var zoomed_out_value := Vector2(0.9, 0.9)
@export var zoomed_in_value := Vector2(9.0, 9.0)
@export var zoom_duration: float = 0.5
@onready var texture_rect: TextureRect = $"../CanvasLayer/TextureRect"


var _zoom_tween: Tween


func _on_body_entered(body: Node2D) -> void:
	if body == taya or body.name == "taya":
		player_in_range = true
		var cam := _get_player_camera(body)
		texture_rect.hide()
		if cam:
			_tween_zoom(cam, zoomed_out_value)


func _get_player_camera(body: Node2D) -> Camera2D:
	var cam := body.get_node_or_null("Camera2D") as Camera2D
	if cam == null and taya != null:
		cam = taya.get_node_or_null("Camera2D") as Camera2D
	return cam


func _tween_zoom(cam: Camera2D, target_zoom: Vector2) -> void:
	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()
	_zoom_tween = create_tween()
	_zoom_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_zoom_tween.tween_property(cam, "zoom", target_zoom, zoom_duration)

func _ready() -> void:
	if GameState.spawn_at_castle_exit:
		var player = get_tree().current_scene.find_child("taya", true, false)
		var spawn = get_tree().current_scene.find_child("CastleExitSpawn", true, false)

		if player and spawn:
			player.global_position = spawn.global_position

		GameState.spawn_at_castle_exit = false

func _on_body_exited(body: Node2D) -> void:
	if body == taya or body.name == "taya":
		player_in_range = false
		var cam := _get_player_camera(body)
		texture_rect.show()
		if cam:
			_tween_zoom(cam, zoomed_in_value)
