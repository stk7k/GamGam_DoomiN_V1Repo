extends MeshInstance3D

@export var block_count := 6
@export var block_height := 3.0
@export var size := 30            # tiles per side
@export var tile := 10.0           # width of one tile
@export var max_height := 8.0
@export var step := 2.0           # snaps heights to steps; 0 = smooth hills

@export var props: PackedScene

func _ready() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 12345 ########
	noise.frequency = 0.08

	# one height per grid corner
	var h := []
	for x in size + 1:
		h.append([])
		for z in size + 1:
			var v = noise.get_noise_2d(x, z) * max_height
			if step > 0.0:
				v = snappedf(v, step)
			h[x].append(v)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)       # flat shading = the faceted look
	for x in size:
		for z in size:
			var a := Vector3(x * tile, h[x][z], z * tile)
			var b := Vector3((x + 1) * tile, h[x + 1][z], z * tile)
			var c := Vector3((x + 1) * tile, h[x + 1][z + 1], (z + 1) * tile)
			var d := Vector3(x * tile, h[x][z + 1], (z + 1) * tile)
			for p in [a, b, c, a, c, d]:
				st.add_vertex(p)
	st.generate_normals()
	mesh = st.commit()
	create_trimesh_collision()    # so the player and enemies can stand on it
	_add_blocks(h)
	
	###
	await get_tree().physics_frame
	await get_tree().physics_frame 
	_spawn_things()


func _add_blocks(h: Array) -> void:
	for i in block_count:
		var x := randi() % size
		var z := randi() % size
		var corners := [h[x][z], h[x + 1][z], h[x][z + 1], h[x + 1][z + 1]]
		var bottom: float = corners.min() - 0.5      # sunk below the slope, no gaps
		var top: float = corners.max() + block_height
		var box_size := Vector3(tile, top - bottom, tile)

		var body := StaticBody3D.new()
		body.position = Vector3((x + 0.5) * tile, (top + bottom) / 2.0, (z + 0.5) * tile)
		add_child(body)

		var mi := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = box_size
		mi.mesh = box
		mi.material_override = material_override
		body.add_child(mi)

		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box_size
		cs.shape = shape
		body.add_child(cs)


#### SPWAN PROPS
func ground_point(x: float, z: float) -> Vector3:
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 100, z), Vector3(x, -100, z))
	var hit := space.intersect_ray(q)
	return hit.position if hit else Vector3(x, 0, z)
	
func _spawn_things() -> void:
	for i in 10:
		var x := randf_range(2.0, size * tile - 2.0)
		var z := randf_range(2.0, size * tile - 2.0)
		var e = props.instantiate()
		get_parent().add_child(e)
		e.global_position = ground_point(x, z) + Vector3.UP * 1.8
