extends CharacterBody3D


@onready var player: CharacterBody3D = get_tree().get_first_node_in_group("player")
@onready var collision_shape_3d = $CollisionShape3D
@onready var animated_sprite_3d = $AnimatedSprite3D
@onready var die_audio = $die

const THROW_COOLDOWN := 5.0
const THROW_RANGE := 35.0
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
	animated_sprite_3d.play("dragon_idle")
	add_to_group("enemies")
	collision_shape_3d.disabled = false
	
func _physics_process(_delta):
	try_throw(0.1)
	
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
