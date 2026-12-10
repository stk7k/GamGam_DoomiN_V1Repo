extends Node3D

const SPEED := 40.0
const MAX_KILLS := 2
const RANGE := 35.0

var player: Node3D
var MainChar
var targets: Array = []
@onready var sound = $sound

func _ready() -> void:
	MainChar = get_tree().get_first_node_in_group("player")
	var trail := CPUParticles3D.new()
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

#	var mesh := QuadMesh.new()
#	mesh.size = Vector2(0.5, 0.6)
#
#	var mat := StandardMaterial3D.new()
#	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
#	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
#	mat.albedo_color = Color(1, 0.9, 0.4)
#	mesh.material = mat
#	trail.mesh = mesh
	
	var mesh := SphereMesh.new()
	mesh.radius = 0.8
	mesh.height = 0.5
	#mesh.radial_segments = 6      # low-poly to match your style
	mesh.rings = 3
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.5, 0.9, 0.8)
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

const LAUNCH_TIME := 0.3
var launch_dir := Vector3.FORWARD
var launch_left := LAUNCH_TIME

func start(p: Node3D, dir: Vector3) -> void:
	player = p
	launch_dir = dir
	var enemies = get_tree().get_nodes_in_group("enemies").filter(
		func(e): return e.global_position.distance_to(global_position) < RANGE)
		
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

	var goal: Vector3 = player.global_position + Vector3.UP if targets.is_empty() \
		else targets[0].global_position
	var to_goal := goal - global_position

	if to_goal.length() < 1.0:
		if targets.is_empty():
			queue_free()          # got back to player
		else:
			sound.play()
			targets[0].kill()  # <- swap for your kill method
			targets.pop_front()
			MainChar.ground_shoot += 1
			MainChar.show_kill_popup("FACE SMASHED!")
		return

	global_position += to_goal.normalized() * SPEED * delta
	rotate_x(12.0 * delta)        # spin
	rotate_z(12.0 * delta) 
