extends Node3D

@export var barrel_scenes: Array[PackedScene] = []
@onready var timer = $Timer

func _ready():
	#timer.timeout.connect(_on_timer_timeout)
	pass
	
func _on_timer_timeout():
	if barrel_scenes.is_empty():
		return
	var chosen_scene = barrel_scenes.pick_random()
	var barr = chosen_scene.instantiate()
	barr.position = position
	get_tree().current_scene.add_child(barr)
