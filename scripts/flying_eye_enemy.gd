extends CharacterBody3D

@onready var animated_sprite_3d = $AnimatedSprite3D
@onready var player: CharacterBody3D = get_tree().get_first_node_in_group("player")
@onready var collision_shape_3d = $CollisionShape3D
@onready var enemy_die = $fly_die
@onready var ray_cast_3d = $RayCast3D
@onready var shoot_timer = $shoot_timer
@onready var gunshot = $gunshot


@export var move_speed = 18.0  ###ENEMY WALKING SPEED
@export var attack_range = 6.0
@export var seperation_radius = 90.0
@export var seperation_strength = 8.0
@export var min_distance_to_player = 1.0

#############
@export var hover_height = 5.0
@export var charge_interval_min = 3.0
@export var charge_interval_max = 5.0
@export var charge_speed = 50.0
@export var charge_duration = 0.3

var color_warning_started = false
@export var warning_time = 1.0

var state = "hover"
var charge_timer = 0.0
var next_charge_time = 0.0
var hover_timer = 0.0
var charge_elapsed = 0.0
#############

var dead = false
var enemy_health = 1
var separation



func _ready():
	next_charge_time = randf_range(charge_interval_min, charge_interval_max)
	add_to_group("enemies")
func _physics_process(delta):
	
	var flat_target = player.global_position
	flat_target.y = ray_cast_3d.global_position.y  # cancel out vertical difference
	if flat_target.distance_to(ray_cast_3d.global_position) > 0.01:
		ray_cast_3d.look_at(flat_target, Vector3.UP)
		
	if ray_cast_3d.is_colliding():
		if ray_cast_3d.get_collider() == player  and ray_cast_3d.get_collider().has_method("killed") and shoot_timer.timeout and state== "charge":
			player.killed()
			if !gunshot.playing:
				gunshot.play()
			
		
	
	if dead:
		return
	if player == null:
		return

	var dir: Vector3
	var real_dist_to_player = global_position.distance_to(player.global_position)

	if state == "hover":
		var hover_target = player.global_position + Vector3(8, hover_height, 0)
		dir = (hover_target - global_position).normalized()

		hover_timer += delta
		##
		if hover_timer >= next_charge_time - warning_time:
			color_warning_started = true
			animated_sprite_3d.modulate = Color.PURPLE
		##
		
		if hover_timer >= next_charge_time:
			state = "charge"
			
			hover_timer = 0.0
			move_speed = charge_speed

	elif state == "charge":
		dir = (player.global_position - global_position).normalized()

		charge_elapsed += delta
		if charge_elapsed >= charge_duration:
			state = "hover"
			animated_sprite_3d.modulate = Color.WHITE
			charge_elapsed = 0.0
			move_speed = 8.0
			next_charge_time = randf_range(charge_interval_min, charge_interval_max)

	if real_dist_to_player <= min_distance_to_player:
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
		velocity.y = dir.y * move_speed
		velocity.z = dir.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed)
		velocity.y = move_toward(velocity.y, 0, move_speed)
		velocity.z = move_toward(velocity.z, 0, move_speed)

	move_and_slide()
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if (collider == player or collider.get_parent() == player) and (state == "hover" or state == "charge"):
			var to_enemy = global_position - player.global_position
			to_enemy.y = 0
			to_enemy = to_enemy.normalized()
		
			var player_forward = -player.global_transform.basis.z
			player_forward.y = 0
			player_forward = player_forward.normalized()
			
			if player_forward.dot(to_enemy) > 0.0:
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
	animated_sprite_3d.play("eye_idle")
	enemy_die.play()
	collision_shape_3d.disabled = true
	if dead:
		#await animated_sprite_3d.animation_finished
		await get_tree().create_timer(2.0).timeout
		queue_free()
		return
	animated_sprite_3d.modulate = Color.RED
	await get_tree().create_timer(0.05).timeout
	if not dead:
		animated_sprite_3d.modulate = Color.WHITE

