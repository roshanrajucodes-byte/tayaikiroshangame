extends Node2D

@export var bpm: float = 120.0
@export var pixels_per_beat: float = 100.0
@export var judge_y: float = 620.0
@export var hit_window_beats: float = 0.25
@export var base_points: int = 100

@onready var audio_player: AudioStreamPlayer2D = $AudioStreamPlayer2D

var song_beat: float = 0.0
var score: int = 0
var combo: int = 0

var notes = [
	[14.5, 16.0, 19.5, 21.0, 28.5, 33.0, 39.0, 47.0, 53.5, 54.0, 57.0, 59.0, 59.5],
	[10.5, 14.0, 15.0, 18.0, 19.0, 20.0, 27.5, 28.0, 29.0, 32.0, 38.0, 45.0, 46.0, 48.0, 51.0, 53.0, 54.5, 56.5, 57.5, 58.5],
	[10.0, 11.0, 12.0, 18.5, 27.0, 30.0, 36.0, 42.0, 44.5, 45.5, 48.5, 49.5, 50.5, 51.5, 52.5, 55.0, 56.0, 58.0],
	[8.0, 24.0, 44.0, 49.0, 50.0, 52.0]
]

func _ready() -> void:
	if audio_player and audio_player.stream:
		if not audio_player.playing:
			audio_player.play()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("1"):
		_handle_lane_press(0)
	if event.is_action_pressed("2"):
		_handle_lane_press(1)
	if event.is_action_pressed("3"):
		_handle_lane_press(2)
	if event.is_action_pressed("4"):
		_handle_lane_press(3)

func _handle_lane_press(lane: int) -> void:
	var lane_notes: Array = notes[lane]
	if lane_notes.is_empty():
		return

	# Find the closest note in this lane within the hit window
	var closest_index := -1
	var closest_diff := INF

	for idx in lane_notes.size():
		var diff: float = absf(lane_notes[idx] - song_beat)
		if diff <= hit_window_beats and diff < closest_diff:
			closest_diff = diff
			closest_index = idx

	if closest_index != -1:
		lane_notes.remove_at(closest_index)
		combo += 1
		score += base_points * combo

func _update_missed_notes() -> void:
	# Reset combo if a note passes beyond the hit window unhit
	for lane_notes in notes:
		while not lane_notes.is_empty() and (song_beat - lane_notes[0]) > hit_window_beats:
			lane_notes.pop_front()
			combo = 0

func _process(_delta: float) -> void:
	if audio_player and audio_player.playing:
		var playback_pos := audio_player.get_playback_position() + AudioServer.get_time_since_last_mix()
		song_beat = (playback_pos / 60.0) * bpm
	else:
		# Fallback timer if no audio stream is assigned yet
		song_beat += _delta * (bpm / 60.0)

	_update_missed_notes()
	queue_redraw()

func _draw() -> void:
	# Draw score and combo HUD
	draw_string(ThemeDB.fallback_font, Vector2(24.0, 40.0), "Score: %d" % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
	draw_string(ThemeDB.fallback_font, Vector2(24.0, 74.0), "Combo: %d" % combo, HORIZONTAL_ALIGNMENT_LEFT, -1, 20)

	# Draw 5 vertical lane dividers (forming 4 lanes) and lane labels
	for i in 5:
		var x := 100.0 * i + 200.0
		var start := Vector2(x, 0.0)
		var end := Vector2(x, 720.0)
		draw_line(start, end, Color.WHITE)

		if i < 4:
			var label_pos := Vector2(100.0 * (i + 0.5) + 200.0, judge_y + 30.0)
			draw_string(ThemeDB.fallback_font, label_pos, str(i + 1), HORIZONTAL_ALIGNMENT_CENTER)

	# Draw judgment line
	var judge_start := Vector2(200.0, judge_y)
	var judge_end := Vector2(100.0 * 4.0 + 200.0, judge_y)
	draw_line(judge_start, judge_end, Color.WHITE)

	# Draw notes moving down toward judge_y
	for i in 4:
		for note_beat in notes[i]:
			var y: float = judge_y + pixels_per_beat * (song_beat - note_beat)
			if y >= -20.0 and y <= 740.0:
				var start := Vector2(100.0 * i + 200.0, y)
				var end := Vector2(100.0 * (i + 1.0) + 200.0, y)
				draw_line(start, end, Color.WHITE, 4.0)
