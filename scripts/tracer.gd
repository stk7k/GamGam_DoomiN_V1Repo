#extends MeshInstance3D
#
#func setup(start: Vector3, end: Vector3):
#	var distance = start.distance_to(end)
#	global_position = start.lerp(end, 0.5)
##
#	look_at(end, Vector3.UP)
#	rotate_object_local(Vector3.LEFT, deg_to_rad(90))
#
#
##	scale = Vector3(0.02, distance, 0.02)
#	var material = get_active_material(0)
#	if material:
#		material = material.duplicate()
#		set_surface_override_material(0, material)
#
#		var tween = create_tween()
#		tween.tween_property(material, "albedo_color:a", 0.0, 0.08)
#		tween.tween_callback(queue_free)
#	else:
#		get_tree().create_timer(0.08).timeout.connect(queue_free)
#
extends MeshInstance3D

@export var trail_count = 12
@export var sphere_scale = 0.09
@export var fade_duration = 0.1
@export var stagger_amount = -5.0  # how spread out the fades are

func setup(start: Vector3, end: Vector3):
	for i in range(trail_count):
		var t = float(i) / float(trail_count - 1)
		var pos = start.lerp(end, t)
		spawn_trail_point(pos, t)
	queue_free()  # this original mesh isn't needed; the spawned points do the work

func spawn_trail_point(pos: Vector3, t: float):
	var point = MeshInstance3D.new()
	point.mesh = mesh
	point.scale = Vector3.ONE * sphere_scale
	get_tree().current_scene.add_child(point)
	point.global_position = pos       #disables tracer kinda

	var material = get_active_material(0)
	if material:
		material = material.duplicate()
		point.set_surface_override_material(0, material)

		var tween = point.create_tween()
		tween.tween_interval(t * stagger_amount)  # spheres near muzzle fade first
		tween.tween_property(material, "albedo_color:a", 0.0, fade_duration)
		tween.tween_callback(point.queue_free)
	else:
		get_tree().create_timer(fade_duration).timeout.connect(point.queue_free)
