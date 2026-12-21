extends CharacterBody3D


@onready var player: CharacterBody3D = get_tree().get_first_node_in_group("player")
@onready var collision_shape_3d = $CollisionShape3D
@onready var animated_sprite_3d = $AnimatedSprite3D
@onready var die_audio = $die

@export var hover_radius_min := 3.0
@export var hover_radius_max := 10.0
@export var hover_speed := 3.0
@export var hover_height := 2.0
@export var bob_amount := 0.3

var spawn_point: Vector3
var hover_target: Vector3
var bob_time := randf() * TAU
var hover_ready := false

const THROW_COOLDOWN := 5.0
const THROW_RANGE := 80.0
var throw_timer := 5.0
var frisbee_out := false
var frisbee_scene = preload("res://Scenes/enemy_frisbee.tscn")
var dead = false

func try_throw(delta: float) -> void:
		throw_timer -= delta
		if throw_timer > 0.0 or frisbee_out:
			return
		
		if player == null or global_position.distance_to(player.global_position) > THROW_RANGE:
			return
		throw_timer = THROW_COOLDOWN
		frisbee_out = true
		var f = frisbee_scene.instantiate()
		get_tree().current_scene.add_child(f)
		f.global_position = global_position + Vector3.UP
		f.start(self, player)

func _ready():
	
	await get_tree().physics_frame      # wait until the spawner has placed us
	spawn_point = global_position
	_pick_hover_target()
	hover_ready = true
	
	animated_sprite_3d.play("dragon_idle")
	add_to_group("enemies")
	collision_shape_3d.disabled = false
	
func _physics_process(_delta):
	_hover(_delta)
	try_throw(0.1)
	
func _pick_hover_target() -> void:
	var angle := randf() * TAU
	var dist := randf_range(hover_radius_min, hover_radius_max)
	hover_target = spawn_point + Vector3(cos(angle), 0, sin(angle)) * dist

func _hover(delta: float) -> void:
	if not hover_ready:
		return
	var flat := Vector3(hover_target.x - global_position.x, 0, hover_target.z - global_position.z)
	if flat.length() < 0.5:
		_pick_hover_target()
	else:
		global_position += flat.normalized() * hover_speed * delta
	bob_time += delta * 2.0
	global_position.y = spawn_point.y + hover_height + sin(bob_time) * bob_amount
	

func kill():
	dead = true
	if dead:
		die_audio.play()
		animated_sprite_3d.play("dragon_die")
		collision_shape_3d.disabled = true
		animated_sprite_3d.modulate = Color.RED
		await get_tree().create_timer(0.8).timeout
		queue_free()
		return
