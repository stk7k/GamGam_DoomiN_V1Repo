extends Node3D

const SPEED := 40.0
const MAX_KILLS := 10
const RANGE := 80.0

var player: Node3D
var MainChar
var targets: Array = []
var bursting := false
@onready var sound = $sound
@onready var animated_sprite_3d = $AnimatedSprite3D
@onready var fireball_audio = $fireball

var trail : CPUParticles3D
var p : CPUParticles3D
var trail_orange = Color(2.8, 0.55, 0.02)

const LAUNCH_TIME := 0.3
var launch_dir := Vector3.FORWARD
var launch_left := LAUNCH_TIME


func _ready() -> void:
	trail = CPUParticles3D.new()
	MainChar = get_tree().get_first_node_in_group("player")
	add_child(trail)
	fireball_audio.play()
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
	#mesh.radial_segments = 6      # low-poly to match your style
	mesh.rings = 3
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = trail_orange			#Color(1.5, 0.9, 0.8)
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


func start(play: Node3D, dir: Vector3) -> void:
	player = play
	launch_dir = dir
	var enemies = get_tree().get_nodes_in_group("enemies").filter(
		func(e): return not e.is_in_group("enemy_projectile") \
			and e.global_position.distance_to(global_position) < RANGE)
			
	enemies.sort_custom(func(a, b):
		return a.global_position.distance_to(global_position) < b.global_position.distance_to(global_position))
	targets = enemies.slice(0, MAX_KILLS)

func _physics_process(delta: float) -> void:
	
	if launch_left > 0.0:
		launch_left -= delta
		global_position += launch_dir * SPEED * delta
		rotate_y(20.0 * delta)
		return
	
	# skip enemies that died some other way
	while not targets.is_empty() and not is_instance_valid(targets[0]):
		targets.pop_front()

	if targets.is_empty():
		animated_sprite_3d.play("frisbee_explode")
		sound.play()
		burst()                      # use the same name as your function
		return

	var to_goal: Vector3 = targets[0].global_position - global_position

	if to_goal.length() < 1.0:
		sound.play()
		burst()
		targets[0].kill()
		targets.pop_front()
		MainChar.ground_shoot += 1
		MainChar.show_kill_popup("SMASHED FACE!")
		return

	global_position += to_goal.normalized() * SPEED * delta
	rotate_x(50.0 * delta)
	rotate_z(50.0 * delta)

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
	mat.albedo_color = trail_orange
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
	animated_sprite_3d.play("frisbee_explode")
	trail.emitting = false 
	
	
	p.emitting = true
	p.restart()
	get_tree().create_timer(p.lifetime + 0.1).timeout.connect(p.queue_free)
	await animated_sprite_3d.animation_finished
	queue_free()
#	await get_tree().create_timer(p.lifetime + 0.1).timeout.connect(p.queue_free)
#	queue_free()
