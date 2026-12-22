extends StaticBody3D


@onready var animated_sprite_3d = $AnimatedSprite3D
@onready var blast_radius_collision = $Area3D/blast_radius
@onready var collision_shape_3d = $CollisionShape3D
@onready var explode_sound = $explode

@export var enemy_blast_radius = 7.5
@export var player_blast_radius = 5.0
@export var player_launch_force = 17.0
@export var explosion_scene: PackedScene  # optional VFX

var exploded = false

func explode():
	if exploded:
		return
	exploded = true
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var dist = global_position.distance_to(player.global_position)
		if dist <= enemy_blast_radius and dist > player_blast_radius:
#			var falloff = 1.0 - (dist / enemy_blast_radius)
			if player.has_method("apply_explosion_force"):
				player.apply_explosion_force(player_launch_force)
		elif(dist<=player_blast_radius):
			player.killed("DONT HUG AN EXPLODING BARREL")
			
	
	for enemy in get_tree().get_nodes_in_group("enemies"):
		
#		if enemy.has_method("kill"):
#			enemy.kill()
		var dist = global_position.distance_to(enemy.global_position)
		if dist <= enemy_blast_radius and enemy.has_method("kill"):
			enemy.kill()
			player.ground_shoot += 1
			player.show_kill_popup("BOOOM BABY!")
	
	animated_sprite_3d.scale = Vector3(2.0, 2.0, 2.0)
	collision_shape_3d.disabled = true
	animated_sprite_3d.play("barrel_blast")
	if !explode_sound.playing:
		explode_sound.play()
	await get_tree().create_timer(2.0).timeout
	queue_free()
		

