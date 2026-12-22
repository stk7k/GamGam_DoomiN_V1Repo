extends CharacterBody3D

const SPEED := 22.0           # slower than yours so it's dodgeable
const DAMAGE := 10
const HIT_RADIUS := 3.5

var thrower: Node3D
var player: Node3D
var target_pos: Vector3
var returning := false
var has_hit := false
var dead = false
var return_pos: Vector3
var trail_color = Color(6.5, 0.14, 0.08)
var bursting := false

@onready var trail_sound = $trail_sound
@onready var sound = $sound
@onready var collision_shape_3d = $CollisionShape3D
@onready var animated_sprite_3d = $AnimatedSprite3D



var p : CPUParticles3D
var trail : CPUParticles3D

func burst() -> void:
	p = CPUParticles3D.new()
	get_tree().current_scene.add_child(p)   # not a child of the frisbee, it's about to be freed
	p.global_position = global_position
	p.one_shot = true
	p.explosiveness = 1.0                   # all particles spawn at once
	p.amount = 150
	p.lifetime = 1.0
	p.direction = Vector3.ZERO
	p.spread = 180.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 9.0
	p.damping_min = 6.0                     # slows them down fast, gives the "puff" look
	p.damping_max = 10.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0

	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 6
	mesh.rings = 3
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = trail_color
	mesh.material = mat
	p.mesh = mesh

	var curve := Curve.new()
	curve.add_point(Vector2(0, 1))
	curve.add_point(Vector2(1, 0))
	p.scale_amount_curve = curve            # shrink to nothing

	if bursting:
		return
	bursting = true
	set_physics_process(false)      
	$Body.hide()           # hide the frisbee model (your node name)
	animated_sprite_3d.show()
	animated_sprite_3d.play("enemyFrisbee_explode")
	trail.emitting = false 

	p.emitting = true
	p.restart()
	get_tree().create_timer(p.lifetime + 0.1).timeout.connect(p.queue_free)
	await animated_sprite_3d.animation_finished
	queue_free()

func killer():
	if is_instance_valid(thrower):
		thrower.frisbee_out = false
	dead = true
	if dead:
		burst()
		collision_shape_3d.disabled = true
		queue_free()
		return

func _ready() -> void:
	trail_sound.play()
	get_tree().create_timer(10.0).timeout.connect(queue_free)
	add_to_group("enemies")
	add_to_group("enemy_projectile")
	
	collision_shape_3d.disabled = false
	trail = CPUParticles3D.new()
	add_child(trail)
	trail.local_coords = false       # particles stay in world space
	trail.amount = 70
	trail.lifetime = 0.4
	trail.direction = Vector3.ZERO
	trail.spread = 270.0
	trail.initial_velocity_min = 0.0
	trail.initial_velocity_max = 0.5
	trail.gravity = Vector3.ZERO
	trail.scale_amount_min = 0.08
	trail.scale_amount_max = 0.15
	
	var mesh := SphereMesh.new()
	mesh.radius = 0.8
	mesh.height = 0.5
	mesh.rings = 3
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = trail_color
	mesh.material = mat
	trail.mesh = mesh
	trail.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	trail.emission_sphere_radius = 0.8
	trail.initial_velocity_max = 1.8
	trail.scale_amount_min = 0.2
	trail.scale_amount_max = 0.8
		
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 0.9, 0.4, 1))
	grad.set_color(1, Color(1, 0.9, 0.4, 0))
	trail.color_ramp = grad
	var curve := Curve.new()
	curve.add_point(Vector2(0, 1))
	curve.add_point(Vector2(1, 0))
	trail.scale_amount_curve = curve

func start(t: Node3D, p: Node3D) -> void:
	thrower = t
	player = p
	target_pos = p.global_position + Vector3.UP   # locked at throw time

func _physics_process(delta: float) -> void:
	rotate_x(20.0 * delta)      
	rotate_z(20.0 * delta) 
	
	# damage the player once per throw
	if not has_hit and global_position.distance_to(player.global_position + Vector3.UP) < HIT_RADIUS:
		burst()
		#sound.play()
		has_hit = true
		player.killed("YOU GOT BLASTED")    

	var goal := target_pos
	if returning:
		if is_instance_valid(thrower):
			return_pos = thrower.global_position + Vector3.UP
			thrower.frisbee_out = false
			burst()
			goal = thrower.global_position + Vector3.UP
		else:
			goal = player.global_position + Vector3.UP
			has_hit = false      
#			goal = return_pos
		
	
#		return
#		goal = thrower.global_position + Vector3.UP

	var to_goal := goal - global_position
	if to_goal.length() < 1.0:
		if returning:
			thrower.frisbee_out = false
			queue_free()
		else:
			returning = true
		return

	global_position += to_goal.normalized() * SPEED * delta
	

