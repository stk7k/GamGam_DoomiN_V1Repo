extends CharacterBody3D

@onready var animated_sprite_3d = $AnimatedSprite3D
@onready var player: CharacterBody3D = get_tree().get_first_node_in_group("player")
@onready var collision_shape_3d = $CollisionShape3D
@onready var enemy_die = $"ENEMY DIE"

@export var move_speed = 18.0  ###ENEMY WALKING SPEED
@export var attack_range = 5.0
@export var seperation_radius = 90.0
@export var seperation_strength = 8.0
@export var min_distance_to_player = 1.0


var dead = false
var enemy_health = 1
var separation

func _ready():
	add_to_group("enemies")

func _physics_process(delta):
	
	if dead:
		return
	if player == null:
		return
	if not is_on_floor():
		velocity.y -= 12 * delta 
	var dir = player.global_position - global_position
	dir.y = 0.0
	var dist_to_player = dir.length()
	dir = dir.normalized()
	velocity.x = dir.x * move_speed
	velocity.z = dir.z * move_speed
	
	
	if dist_to_player <= min_distance_to_player:
		dir = Vector3.ZERO
	
	
	########SEPERATION FROM OTHERS
	separation = Vector3.ZERO
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == self:
			continue
		var offset = global_position - enemy.global_position
		offset.y = 0
		var dist = offset.length()
		if dist < seperation_radius and dist > 0.01:
			separation += offset.normalized() / dist
			
		if dir.length() > 0.01:
			dir = dir.normalized()
			velocity.x = dir.x * move_speed
			velocity.z = dir.z * move_speed
		else:
			velocity.x = move_toward(velocity.x, 0, move_speed)
			velocity.z = move_toward(velocity.z, 0, move_speed)
	
	move_and_slide()
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if (collider == player or collider.get_parent() == player):
			player.health -=1
			if(player.health<=0):
				player.killed()
	
func _move():
	var dist_to_player = global_position.distance_to(player.global_position)
	if dist_to_player > attack_range:
		return
	var eye_line = Vector3.UP * 1.5
	var query = PhysicsRayQueryParameters3D.create(global_position + eye_line, player.global_position + eye_line, 2)
	var result = get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		player.killed()
		

func kill():
	
	$AnimatedSprite3D.modulate = Color.RED
	dead = true
	animated_sprite_3d.play("enemy_die")
	enemy_die.play()
	collision_shape_3d.disabled = true
	if dead:
		#await animated_sprite_3d.animation_finished
		await get_tree().create_timer(2.0).timeout
		queue_free()
		return
	animated_sprite_3d.modulate = Color.RED
	await get_tree().create_timer(0.2).timeout
	if not dead:
		animated_sprite_3d.modulate = Color.WHITE
	

