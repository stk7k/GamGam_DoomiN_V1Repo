extends Node3D

@export var enemy_scenes: Array[PackedScene] = []

@onready var timer = $Timer
@onready var spwaner_lable_time_left = $spwaner_lable_time_left

var max_enemies = 10

func _ready():
	pass
func _physics_process(_delta):
	spwaner_lable_time_left.text =  " "+str(int(timer.time_left)) +" SEC "
	spwaner_lable_time_left.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	
func _on_timer_timeout():
	var alive := get_tree().get_nodes_in_group("enemies").filter(
		func(e): return not e.is_in_group("enemy_projectile")).size()
	if alive >= max_enemies:
		return
		
	if enemy_scenes.is_empty():
		return
	var chosen_scene = enemy_scenes.pick_random()
	var ene = chosen_scene.instantiate()
	ene.position = position
	get_tree().current_scene.add_child(ene)
