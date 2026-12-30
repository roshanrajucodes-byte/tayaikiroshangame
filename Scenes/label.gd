extends Label

@export var cycle_speed: float = 0.2 # Full cycles per second

var current_hue: float = 0.0

func _process(delta: float) -> void:
	# Increment hue and wrap it between 0.0 and 1.0
	current_hue = wrapf(current_hue + (cycle_speed * delta), 0.0, 1.0)
	
	# Apply the color (Hue, Saturation, Value)
	modulate = Color.from_hsv(current_hue, 1.0, 1.0)
