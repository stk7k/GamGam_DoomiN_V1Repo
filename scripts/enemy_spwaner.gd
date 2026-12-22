extends Node3D

@export var enemy_scenes: Array[PackedScene] = []

@onready var timer = $Timer
@onready var spwaner_lable_time_left = $spwaner_lable_time_left
@onready var player = get_tree().get_first_node_in_group("player")

var max_enemies = 1
var wave_count = 0
var wave1 = 5
var wave2 = 12
var wave3 = 22
var wave4 = 35

func _ready():
	pass

func _physics_process(_delta):
	spwaner_lable_time_left.text =  " "+str(int(timer.time_left)) +" SEC "
	spwaner_lable_time_left.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	if player.ground_shoot >= 0 && player.ground_shoot <= 5:
		max_enemies = wave1
		wave_count =1
	elif player.ground_shoot > 5 && player.ground_shoot <= 12:
		max_enemies = wave2
		wave_count =2
	elif player.ground_shoot > 12 && player.ground_shoot <= 18:
		max_enemies = wave3
		wave_count =3
	elif player.ground_shoot > 18 :
		max_enemies = wave4
		wave_count =4
	
	player.wave.text = "MAX = " +str(max_enemies)+"\nWAVE_"+str(wave_count)
	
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
