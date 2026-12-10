extends Node2D

@export var target: Node2D
@export var player: = get_parent()
@onready var glep = get_tree().current_scene.find_child("Glep", true, false)
@onready var fishing_area = get_tree().current_scene.find_child("FishingArea", true, false)
@onready var grillunlockglep = get_tree().current_scene.find_child("Glep", true, false)
@onready var finalglep = get_tree().current_scene.find_child("Glep", true, false)
@onready var garry = get_tree().current_scene.find_child("Garry", true, false)
@onready var taya = get_tree().current_scene.find_child("Taya", true, false)
@onready var grill = get_tree().current_scene.find_child("Grill", true, false)

func _process(delta: float) -> void:
	if not GameState.talked_to_taya and GameState.talked_to_gary_final:
		target = taya
	elif GameState.area2unlock and not GameState.talked_to_gary:
		target = garry
	elif not GameState.area2unlock and GameState.cooked_taiyaki>=10:
		target = finalglep
	elif GameState.grilled_taiyaki_garry and GameState.cooked_taiyaki<10:
		target = grill
	elif GameState.taiyaki_caught>=10 and not GameState.grilled_taiyaki_garry:
		target = grillunlockglep
	elif GameState.talked_to_glep:
		target= fishing_area
	else:
		target = glep
	if not target or not player:
		return
	
	visible = true

	global_position = player.global_position + Vector2(0, -15)
	

	var direction = target.global_position - global_position
	rotation = direction.angle()
	
func set_target(new_target: Area2D):
	target = new_target
	visible = true
	
func hide_arrow():
	visible = false
