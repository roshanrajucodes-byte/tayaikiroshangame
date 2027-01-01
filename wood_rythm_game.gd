
extends Node2D

@export var pixels_per_beat: float = 100.0
@export var judge_y: float = 620.0
@export var hit_window_beats: float = 0.25
@export var base_points: int = 100

@export var perfect_window: float = 0.05
@export var great_window: float = 0.10
@export var good_window: float = 0.18

@export var start_delay: float = 3.0

@export var water_queen_rotation_amount: float = 5.0
@export var water_queen_rotation_speed: float = 3.0

@export var next_scene: String = "res://Scenes/insidewood_temple.tscn"
@export var bpm: float = 129.2

@onready var audio_player: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var treeking: Sprite2D = $Treeking

var water_queen_original_rotation: float
var rotation_time: float = 0.0

var song_beat: float = 0.0
var song_time: float = 0.0

var score: int = 0
var combo: int = 0
var max_combo: int = 0

var total_hits: int = 0
var perfect_hits: int = 0
var great_hits: int = 0
var good_hits: int = 0
var misses: int = 0

var judgment_text: String = ""
var judgment_timer: float = 0.0
var lane_flash: Array = [0.0, 0.0, 0.0, 0.0]

var countdown: float = 0.0
var game_started: bool = false
var scene_changing: bool = false

var lane_colors: Array = [
	Color(0.2, 0.8, 1.0),
	Color(1.0, 0.35, 0.5),
	Color(0.5, 1.0, 0.4),
	Color(1.0, 0.8, 0.2)
]

var notes = [
	[
		2.63, 10.63, 12.13, 14.63, 16.13,
		20.13, 22.63, 24.13, 28.13, 30.63,
		32.13, 36.13, 38.63, 46.63, 56.13,
		58.63, 66.63, 70.63, 72.13, 74.63,
		76.13, 80.13, 90.63, 92.13, 98.63,
		100.13, 102.63, 106.63, 108.13,
		132.13, 134.63, 136.13, 138.63,
		140.13, 144.13, 146.63, 148.13,
		154.63, 156.13
	],
	[
		5.13, 13.13, 21.13, 25.13, 27.63,
		29.13, 35.63, 39.63, 49.13, 51.63,
		57.13, 59.63, 61.13, 67.63, 69.13,
		71.63, 77.13, 81.13, 91.63, 93.13,
		97.13, 101.13, 103.63, 105.13,
		109.13, 113.13, 115.63, 133.13,
		135.63, 137.13, 139.63, 143.63,
		147.63, 149.13, 151.63
	],
	[
		4.63, 18.13, 24.63, 26.13, 28.63,
		30.13, 32.63, 36.63, 38.13, 40.63,
		50.13, 60.63, 62.13, 64.63, 66.13,
		72.63, 74.13, 76.63, 78.13, 92.63,
		94.13, 102.13, 104.63, 106.13,
		108.63, 112.63, 116.63, 118.13,
		120.63, 138.13, 140.63, 148.63,
		150.13, 152.63, 154.13, 160.63,
		162.13
	],
	[
		1.63, 5.63, 7.13, 9.63, 15.13,
		23.13, 31.13, 33.63, 35.13, 45.63,
		47.13, 51.13, 53.63, 55.13, 63.13,
		65.63, 69.63, 71.13, 73.63, 75.13,
		77.63, 83.13, 87.13, 89.63, 101.63,
		109.63, 119.13, 121.63, 123.13,
		131.13, 133.63, 151.13, 155.13,
		163.13, 165.63
	]
]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Reset game state
	GameState.woodrythmscore = 0

	score = 0
	combo = 0
	max_combo = 0

	song_beat = 0.0
	song_time = 0.0

	total_hits = 0
	perfect_hits = 0
	great_hits = 0
	good_hits = 0
	misses = 0

	countdown = start_delay
	game_started = false
	scene_changing = false

	judgment_text = ""
	judgment_timer = 0.0
	lane_flash = [0.0, 0.0, 0.0, 0.0]

	rotation_time = 0.0

	# Stop audio immediately
	if audio_player:
		audio_player.stop()
		audio_player.volume_db = 0.0

	water_queen_original_rotation = treeking.rotation

	print("WOOD RHYTHM GAME READY")
	print("Countdown: ", countdown)
	print("Audio stopped: ", not audio_player.playing)


func _unhandled_input(event: InputEvent) -> void:
	if not game_started or scene_changing:
		return

	if event.is_action_pressed("ui_left"):
		_handle_lane_press(0)

	elif event.is_action_pressed("ui_down"):
		_handle_lane_press(1)

	elif event.is_action_pressed("ui_up"):
		_handle_lane_press(2)

	elif event.is_action_pressed("ui_right"):
		_handle_lane_press(3)


func _handle_lane_press(lane: int) -> void:
	lane_flash[lane] = 0.15

	var lane_notes: Array = notes[lane]

	if lane_notes.is_empty():
		return

	var closest_index := -1
	var closest_diff := INF

	for idx in lane_notes.size():
		var diff: float = absf(lane_notes[idx] - song_beat)

		if diff <= hit_window_beats and diff < closest_diff:
			closest_diff = diff
			closest_index = idx

	if closest_index == -1:
		return

	lane_notes.remove_at(closest_index)

	total_hits += 1
	combo += 1
	max_combo = max(max_combo, combo)

	if closest_diff <= perfect_window:
		perfect_hits += 1
		score += base_points * 3
		_show_judgment("PERFECT!", Color.GOLD)

	elif closest_diff <= great_window:
		great_hits += 1
		score += base_points * 2
		_show_judgment("GREAT!", Color.GREEN)

	elif closest_diff <= good_window:
		good_hits += 1
		score += base_points
		_show_judgment("GOOD!", Color.CYAN)

	GameState.woodrythmscore = score


func _show_judgment(message: String, color: Color) -> void:
	judgment_text = message
	judgment_timer = 0.5
	queue_redraw()


func _update_missed_notes() -> void:
	for lane_notes in notes:
		while not lane_notes.is_empty() and (song_beat - lane_notes[0]) > hit_window_beats:
			lane_notes.pop_front()

			combo = 0
			misses += 1

			_show_judgment("MISS", Color.RED)


func _check_song_finished() -> void:
	if scene_changing:
		return

	for lane_notes in notes:
		if not lane_notes.is_empty():
			return

	scene_changing = true

	if audio_player:
		audio_player.stop()

	LevelTransition.change_scene_to(next_scene)


func _update_water_queen(delta: float) -> void:
	if not is_instance_valid(treeking):
		return

	if combo > 3:
		rotation_time += delta * water_queen_rotation_speed

		var rotation_amount = min(combo * 2.0, 25.0)

		treeking.rotation = water_queen_original_rotation + deg_to_rad(
			sin(rotation_time) * rotation_amount
		)
	else:
		treeking.rotation = water_queen_original_rotation
		rotation_time = 0.0


func _process(delta: float) -> void:
	if scene_changing:
		return

	# Countdown before the song starts
	if not game_started:
		countdown -= delta

		if countdown <= 0.0:
			countdown = 0.0
			game_started = true
			song_time = 0.0
			song_beat = 0.0

			if audio_player and audio_player.stream:
				audio_player.stop()
				audio_player.play(0.0)

			print("SONG STARTED AT BEAT ZERO")

		_update_water_queen(delta)
		queue_redraw()
		return

	# Use a clock controlled by the game start, not scene load time.
	song_time += delta
	song_beat = (song_time / 60.0) * bpm

	_update_missed_notes()
	_update_water_queen(delta)

	_check_song_finished()

	judgment_timer = maxf(0.0, judgment_timer - delta)

	for i in 4:
		lane_flash[i] = maxf(0.0, lane_flash[i] - delta)

	queue_redraw()


func _draw() -> void:
	var font = ThemeDB.fallback_font

	# Background
	draw_rect(Rect2(200, 0, 400, 720), Color(0.06, 0.07, 0.12))

	# Lanes
	for i in 4:
		var x := 200.0 + i * 100.0
		var lane_color: Color = lane_colors[i]

		draw_rect(
			Rect2(x, 0, 100, 720),
			Color(lane_color.r, lane_color.g, lane_color.b, 0.05)
		)

		if lane_flash[i] > 0.0:
			draw_rect(
				Rect2(x, 0, 100, 720),
				Color(lane_color.r, lane_color.g, lane_color.b, lane_flash[i] * 1.5)
			)

		draw_line(
			Vector2(x, 0),
			Vector2(x, 720),
			Color(0.4, 0.4, 0.5),
			2.0
		)

	draw_line(Vector2(600, 0), Vector2(600, 720), Color(0.4, 0.4, 0.5), 2.0)

	# Judgment line
	draw_line(
		Vector2(200, judge_y),
		Vector2(600, judge_y),
		Color.WHITE,
		4.0
	)

	# Notes
	for i in 4:
		for note_beat in notes[i]:
			var y: float = judge_y + pixels_per_beat * (song_beat - note_beat)

			if y >= -30.0 and y <= 750.0:
				var x := 200.0 + i * 100.0
				var rect := Rect2(x + 10, y - 9, 80, 18)

				draw_rect(rect, lane_colors[i], true)
				draw_rect(rect, Color.WHITE, false, 2.0)

	# HUD
	draw_string(font, Vector2(25, 45), "SCORE: %d" % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 25)
	draw_string(font, Vector2(25, 80), "COMBO: %d" % combo, HORIZONTAL_ALIGNMENT_LEFT, -1, 22)
	draw_string(font, Vector2(25, 115), "MAX COMBO: %d" % max_combo, HORIZONTAL_ALIGNMENT_LEFT, -1, 18)

	var accuracy := 0.0

	if total_hits + misses > 0:
		accuracy = float(perfect_hits * 100 + great_hits * 80 + good_hits * 50) / float(total_hits + misses)

	draw_string(font, Vector2(25, 150), "ACCURACY: %.1f%%" % accuracy, HORIZONTAL_ALIGNMENT_LEFT, -1, 18)

	# Countdown
	if not game_started:
		draw_string(
			font,
			Vector2(400, 350),
			str(ceili(countdown)),
			HORIZONTAL_ALIGNMENT_CENTER,
			-1,
			60,
			Color.WHITE
		)

	# Judgment text
	if judgment_timer > 0.0:
		var color := Color.WHITE

		match judgment_text:
			"PERFECT!":
				color = Color.GOLD
			"GREAT!":
				color = Color.GREEN
			"GOOD!":
				color = Color.CYAN
			"MISS":
				color = Color.RED

		draw_string(
			font,
			Vector2(400, 560),
			judgment_text,
			HORIZONTAL_ALIGNMENT_CENTER,
			-1,
			32,
			color
		)

	# Key labels
	var key_labels = ["←", "↓", "↑", "→"]

	for i in 4:
		var label_x := 200.0 + i * 100.0 + 50.0

		draw_string(
			font,
			Vector2(label_x, 680),
			key_labels[i],
			HORIZONTAL_ALIGNMENT_CENTER,
			-1,
			25,
			lane_colors[i]
		)
