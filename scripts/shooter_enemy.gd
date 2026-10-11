extends CharacterBody3D

@onready var animated_sprite_3d = $AnimatedSprite3D
@onready var player: CharacterBody3D = get_tree().get_first_node_in_group("player")
@onready var collision_shape_3d = $CollisionShape3D

@export var move_speed = 8.0  ###ENEMY WALKING SPEED
@export var attack_range = 5.0
@export var seperation_radius = 90.0
@export var seperation_strength = 8.0
@export var min_distance_to_player = 1.0


var dead = false
var enemy_health = 1
var separation

func _ready():
	add_to_group("enemies")

func _physics_process(_delta):
	
	pass
		

func kill():
	$AnimatedSprite3D.modulate = Color.RED
	dead = true
#	animated_sprite_3d.play("shooter_die")
	
#	collision_shape_3d.disabled = true
	if dead:
		#await animated_sprite_3d.animation_finished
		await get_tree().create_timer(0.2).timeout
		animated_sprite_3d.modulate = Color.WEB_GREEN
#		return
#	animated_sprite_3d.modulate = Color.RED
#	await get_tree().create_timer(0.2).timeout
#	if not dead:
#		animated_sprite_3d.modulate = Color.WHITE
	

