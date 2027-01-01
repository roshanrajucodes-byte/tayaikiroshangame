
extends Node2D

@export var bpm: float = 120.0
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

@export var next_scene: String = "res://Scenes/inthewatertemple.tscn"

@onready var audio_player: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var water_queen: Sprite2D = $Waterqueen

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
	[1, 4.01, 10, 13, 16, 19.99, 24.99, 27.01, 34, 39, 50.01, 70.99, 81.99, 90.01, 101.01, 111.49, 116, 120, 125.01, 132, 139.99, 170.01, 178, 184, 188.5, 194.5, 199.01, 205.5, 214.99, 228.5, 244.51, 300, 306, 311],

	[1.99, 7, 10.5, 18, 26.01, 28, 47, 52.5, 58, 65.99, 72.01, 76.49, 96.01, 103, 108, 111.99, 116.49, 151, 164.51, 185.99, 191, 202, 212, 218, 223, 234.01, 239.01, 249.99, 254.99, 263, 280.01, 289.99, 295.99],

	[2.49, 15.01, 18.5, 23, 36, 41.99, 47.99, 59.99, 68, 79.01, 84.01, 92, 109.5, 114, 122.49, 127, 135.51, 143, 162, 167, 174.99, 179.99, 196, 207, 212.5, 231, 234.5, 245.01, 252, 256.01, 276, 298, 303.01, 308.51],

	[9.01, 12, 15.51, 24, 26.51, 30.99, 44.01, 55.01, 74, 95.01, 100.49, 105.99, 119.01, 124.51, 156, 164.01, 188.01, 194, 203.99, 208, 220, 228.01, 231.99, 236.5, 242, 247.5, 252.5, 279.01, 287, 292, 304]
]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Reset score
	GameState.rythmscore = 0

	score = 0
	combo = 0
	max_combo = 0

	# Reset song clock
	song_beat = 0.0
	song_time = 0.0

	# Reset statistics
	total_hits = 0
	perfect_hits = 0
	great_hits = 0
	good_hits = 0
	misses = 0

	# Reset visual effects
	judgment_text = ""
	judgment_timer = 0.0
	lane_flash = [0.0, 0.0, 0.0, 0.0]

	rotation_time = 0.0

	# Reset countdown
	countdown = start_delay
	game_started = false
	scene_changing = false

	# Stop audio
	if audio_player:
		audio_player.stop()

	# Reset Water Queen
	if is_instance_valid(water_queen):
		water_queen_original_rotation = water_queen.rotation

	print("RHYTHM GAME READY")
	print("Song beat: ", song_beat)
	print("Countdown: ", countdown)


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

	GameState.rythmscore = score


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
	if not is_instance_valid(water_queen):
		return

	if combo > 3:
		rotation_time += delta * water_queen_rotation_speed

		var rotation_amount = min(combo * 2.0, 25.0)

		water_queen.rotation = water_queen_original_rotation + deg_to_rad(
			sin(rotation_time) * rotation_amount
		)
	else:
		water_queen.rotation = water_queen_original_rotation
		rotation_time = 0.0


func _process(delta: float) -> void:
	if scene_changing:
		return

	# Countdown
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

	# Game-controlled song clock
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
