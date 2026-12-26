extends CharacterBody3D
@onready var neck = $neck
@onready var head = $neck/head
@onready var camera_3d = $neck/head/Camera3D
@onready var standing_collision = $StandingCollision
@onready var crouching_collision = $CrouchingCollision
@onready var gun_anim = $CanvasLayer/GunBase/GUN_ANIM   ###########
@onready var gun_anim_2 = $CanvasLayer/GunBase/GUN_ANIM2

@onready var frisbee_pos = $neck/head/pos

@onready var crosshair = $CanvasLayer/CROSSHAIR
@onready var ray_cast_3d = $neck/head/RayCast3D
@onready var gun_shot = $"GUN SHOT"
@onready var ground_shoot_timer = $ground_shoot_timer
@onready var label_ground_count = $CanvasLayer/ground_count
@onready var label_ground_timer = $CanvasLayer/ground_timer
@onready var highest_score = $CanvasLayer/death_screen/Panel/HighestScore
@onready var highest_score_2 = $CanvasLayer/death_screen/Panel/HighestScore2

@onready var fps_count = $CanvasLayer/fps_count
@onready var death_screen = $CanvasLayer/death_screen
@onready var label_score = $CanvasLayer/death_screen/Panel/score
@onready var total_time = $total_time
@onready var label_death_screen = $"CanvasLayer/death_screen/Panel/dead-screen"
@onready var label_tips = $CanvasLayer/death_screen/tips
@onready var boom = $CanvasLayer/boom
@onready var game_over = $game_over
@onready var fireball = $fireball
@onready var elapsed_timer = $CanvasLayer/timer


@onready var slide_timer = $slide_timer
@onready var bg_music = $bg_music
@onready var character = $"."
@onready var speedlines = $CanvasLayer/speedlines
@onready var animation_player = $AnimationPlayer

@onready var wave = $CanvasLayer/wave

@export var tracer_scene: PackedScene
#############  HUD SWAY
@export var sway_amount = 120.0       # how far the GUN shifts, in pixels
@export var sway_smoothing = 8.0     # how quickly it follows/returns
@export var sway_max_offset = 85.0   # clamp so it doesn't fly off-screen on fast flicks
var gun_base_origin: Vector2
# for labels ---------------
@export var label_sway_amount = 4.0       # how far the LABEL shifts, in pixels
@export var label_sway_smoothing = 2.0     # how quickly it follows/returns
@export var label_sway_max_offset = 4.0
var label_count_origin: Vector2
var label_timer_origin: Vector2
#############
var kill_popup_requests = 0
var can_shoot = true
var SPEED = 10.0
var JUMP_VELOCITY = 6.5
var gravity = 18.0
var sensitivity = 0.38
var direction = Vector3.ZERO
var jump_count = 0
var ground_shoot = 0  #KILL COUNT
var mags = 20
var dead = false
var time_left
var sway_target = Vector2.ZERO
var air_left = 20
var sprint_speed = 30

var health = 5

var wall_run
var wall_run_speed = 15.0
var wall_run_jumpPush = 18.0
var last_wall_run := Vector3.ZERO

var shoot_freq = 1
var bob_time = 0.0
var bob_amplitude = 5.0
var bob_frequency = 17.0
var gun_bob_amplitude = 80.0
var gun_bob_frequency = 5.0
var gun_bob_y = 0.0
var bob_target = 0.0

static var Hkills = 0
static var Htime = 0.0

var frisbee_scene = preload("res://Scenes/frisbee.tscn")
var frisbee_out := false

func throw_frisbee() -> void:
	if frisbee_out: return
	frisbee_out = true
	var f = frisbee_scene.instantiate()
	get_tree().current_scene.add_child(f)
	#f.global_position = frisbee_pos.global_position   # your camera node
	var cam_basis = frisbee_pos.global_transform.basis
	f.global_position = frisbee_pos.global_position + (-cam_basis.z * 1.0) - (cam_basis.y * 0.3)
	f.start(self, -cam_basis.z)
	f.tree_exited.connect(func(): frisbee_out = false)


func _ready():	
	Engine.max_fps = 90
	bg_music.play()
	speedlines.modulate.a = 0.0
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	gun_anim.animation_finished.connect(shoot_anim_done)
	gun_anim_2.animation_finished.connect(shoot_anim_done)
	ground_shoot_timer.timeout.connect(ground_shoot_timer_timeout)
	###############
	gun_base_origin = gun_anim.get_parent().position  # GunBase's starting position
	label_count_origin = label_ground_count.position
	label_timer_origin = label_ground_timer.position
	###############
	
func _unhandled_input(event):
	
	if event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x * sensitivity))
		head.rotate_x(deg_to_rad(-event.relative.y * sensitivity))
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-80), deg_to_rad(75))
		
		####################
		sway_target = Vector2(-event.relative.x, -event.relative.y) * sway_amount * 0.01
		sway_target = sway_target.clamp(Vector2(-sway_max_offset, -sway_max_offset), Vector2(sway_max_offset, sway_max_offset))
		#gun_anim.get_parent().position = gun_base_origin + sway_target
		
		var label1_sway = Vector2(-event.relative.x, -event.relative.y) * label_sway_amount * 0.01
		label1_sway = label1_sway.clamp(Vector2(-label_sway_max_offset, -label_sway_max_offset), Vector2(sway_max_offset, sway_max_offset))
		label_ground_timer.position = label_timer_origin + sway_target
		label_ground_count.position = label_count_origin + sway_target
		####################
	
func _physics_process(delta):	
	
#	#	##### ### WALL RUN CODE ### #####
#	if is_on_wall() and not is_on_floor():
#			wall_run = true
#			velocity.y = 0.0
#			var wall_normal = get_wall_normal()
#
#			var side = sign(wall_normal.dot(global_transform.basis.x))
#			var roll = -side * deg_to_rad(12.0)
#			camera_3d.rotation.z = lerp(camera_3d.rotation.z, roll, 14.0 * delta)
#
#			var wall_dir = wall_normal.cross(Vector3.UP) ## -1 for right, 1 for left
#			if wall_dir.dot(-global_transform.basis.z) < 0:
#				wall_dir = -wall_dir
#
#			if wall_run and Input.is_action_just_pressed("jump"):
#				#velocity = get_wall_normal() * wall_run_jumpPush + Vector3.UP * JUMP_VELOCITY
#				#var run = wall_dir * wall_run_jumpPush - wall_normal * 3.0
#				var run = get_wall_normal() * wall_run_jumpPush + Vector3.UP * JUMP_VELOCITY
#				velocity.x = run.x
#				velocity.y = 0.0
#				velocity.z = run.z
#
#
#	else:
#		wall_run = false
#		last_wall_run = Vector3.ZERO
#		velocity = velocity
#
		
	if Input.is_action_pressed("AltWeapon"):
#		fireball.play()
		throw_frisbee()
	
	if is_on_floor() and direction.length() > 0.1:
		#bob_time += delta * SPEED 
		#bob_time += delta * (1.0 if not Input.is_action_pressed("sprint") else 1.3)
		if Input.is_action_pressed("sprint"):
			bob_time += delta * 1.4
		else:
			bob_time += delta * 1.0
		camera_3d.position.y += sin(bob_time * bob_frequency) * bob_amplitude * delta
		#####GUN SHAKE while moving##############
		bob_target = sin(bob_time * gun_bob_frequency) * gun_bob_amplitude * delta * 15
		gun_bob_y = abs(sin(bob_time * gun_bob_frequency)) * 50.0 * delta * 15

	else:
		gun_bob_y = move_toward(gun_bob_y, 0.0, sway_smoothing * delta * 25)
		bob_target = move_toward(bob_target, 0.0, sway_smoothing * delta * 25)
	gun_anim.get_parent().position = gun_anim.get_parent().position.lerp(gun_base_origin + sway_target + Vector2(bob_target, -gun_bob_y), sway_smoothing * delta)
	
	#LABELS
	label_ground_count.text = "KILLS_  " + str(ground_shoot)
	label_ground_timer.text = "_" + str(mags)
	fps_count.text = "FPS_ %d"  %(Engine.get_frames_per_second())

	crosshair.modulate = "WHITE"
	crosshair.modulate.a = 0.5
	crosshair.rotation = 0.0
	crosshair.scale = Vector2(1.0,1.0)
	##############
	#gun_anim.get_parent().position = gun_anim.get_parent().position.lerp(gun_base_origin, sway_smoothing * delta)
	##############
	if dead:
		return
	
	if not is_on_floor():
		velocity.y -= gravity * delta 
	else:
		jump_count = 0
		#camera_3d.rotation.z = 0.0

	# Handle Jump. and double jump
	if Input.is_action_just_pressed("jump") and jump_count < 2:
		camera_3d.rotation.x = lerp(camera_3d.rotation.x, -4.0, 0.5 * delta)
		velocity.y = JUMP_VELOCITY 
		jump_count = jump_count + 1
		
		
		
		
	####STRAFF ROLL ON LEFT AND RIGHT
	var input_dir = Input.get_vector("left", "right", "up", "down")
	var leftright_dir = Input.get_vector("left", "right" , "up" , "down")
	var target_roll = -leftright_dir.x * deg_to_rad(8.5) 
	if not wall_run:
		camera_3d.rotation.z = lerp(camera_3d.rotation.z, target_roll, 10.0 * delta)
	
	if is_on_floor():
		direction = (global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	else:
		if input_dir != Vector2.ZERO:
			direction = (global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if is_on_floor():
		
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
	else:
		if direction:
			velocity.x = lerp(velocity.x, direction.x * SPEED,   0.9 * delta)
			velocity.z = lerp(velocity.z, direction.z * SPEED, 0.9 * delta)
		
	
	if Input.is_action_just_pressed("reload") and ground_shoot_timer.is_stopped() and mags<20:
		animation_player.play("player_reload_IN")
		ground_shoot_timer.start()

		if not ground_shoot_timer.is_stopped():
			label_ground_timer.text = "RELOADING_ " + str(int(ground_shoot_timer.time_left) + 1)
			crosshair.modulate = "RED"
			crosshair.modulate.a = 0.8
			crosshair.rotation = 40.0
			crosshair.scale = Vector2(1.6,1.6)
			mags = 0
			#ground_shoot_timer_timeout()

	
	# End GAME + Restart GAME
	if Input.is_action_just_pressed("escape"):
		get_tree().change_scene_to_file("res://Scenes/pause_menu.tscn")
#		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
#		get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
		
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
		
	if Input.is_action_just_pressed("TimeCtrl"):
		Engine.time_scale = 0.5
	else:
		Engine.time_scale = 1
		

	if Input.is_action_pressed("crouch"):
		SPEED = 7.0
		standing_collision.disabled = true
		crouching_collision.disabled = false
		camera_3d.position.y = lerp(camera_3d.position.y, 0.123, 50*delta)
	else:
		SPEED = 18
		speedlines.modulate.a = lerp(speedlines.modulate.a, 0.0, 5*delta)
		standing_collision.disabled = false
		crouching_collision.disabled = true
		camera_3d.position.y = lerp(camera_3d.position.y, 0.823, 20*delta)
		
	if Input.is_action_pressed("sprint") and Input.is_action_pressed("up"):
		SPEED = sprint_speed
		speedlines.modulate.a = lerp(speedlines.modulate.a, 0.2, 8*delta)
		camera_3d.position.z = lerp(camera_3d.position.z, 1.0, 30*delta)
		camera_3d.rotation.x = lerp(camera_3d.rotation.x, 0.025, 30*delta)
		if not is_on_floor() and direction:  ###MOviNG MIDJUMP
			velocity.x = lerp(velocity.x, direction.x * 25,   0.5 * delta)
			velocity.z = lerp(velocity.z, direction.z * 25, 0.5 * delta)
		
		
	else:
		camera_3d.position.z = lerp(camera_3d.position.z, -0.178, 10*delta)
		camera_3d.rotation.x = lerp(camera_3d.rotation.x, 0.0, 10*delta)

		
	if Input.is_action_pressed("shoot"):
		shoot()
		
	if mags <= 0 and ground_shoot_timer.is_stopped():
		animation_player.play("player_reload_IN")
		ground_shoot_timer.start()

	if not ground_shoot_timer.is_stopped():
		label_ground_timer.text = "RELOADING_ " + str(int(ground_shoot_timer.time_left) + 1)
		crosshair.modulate = "RED"
		crosshair.modulate.a = 0.8
		crosshair.rotation = 40.0
		crosshair.scale = Vector2(1.4,1.4)
	
	if total_time.is_stopped() == false:
		time_left = total_time.wait_time - total_time.time_left
		
	######################### air value
	
	elapsed_timer.text = "%0.2f SEC" %[time_left]	
	move_and_slide()


func shoot():   ##SHOOT METHOD
	if mags != 0:
		label_ground_timer.text =  str(mags)
		if !can_shoot:
			return
		can_shoot = false
		if(shoot_freq % 2 == 0):
			gun_anim_2.play("shoot")
			gun_shot.play()
		else:
			gun_anim.play("shoot")
			gun_shot.play()
		shoot_freq =shoot_freq + 1
		mags -= 1
		
		
		
		if ray_cast_3d.is_colliding() and ray_cast_3d.get_collider().has_method("kill"):
			ray_cast_3d.get_collider().kill()
			crosshair.modulate = "RED"
			ground_shoot += 1
			show_kill_popup()
		
		#barrel check
		elif ray_cast_3d.is_colliding() and ray_cast_3d.get_collider().has_method("explode"):
			ray_cast_3d.get_collider().explode()
			
		#Enemy Frisbee
		elif ray_cast_3d.is_colliding() and ray_cast_3d.get_collider().has_method("killer"):
			ray_cast_3d.get_collider().killer()
			
		####################
		var current_gun_pos = gun_anim.get_parent().position
		var total_ui_displacement = current_gun_pos - gun_base_origin
		var sway_3d_x = total_ui_displacement.x * 0.0007
		var sway_3d_y = -total_ui_displacement.y * 0.0001

		var muzzle_offset = Vector3(0.1 * sway_3d_x , -0.04 * sway_3d_y , -1.0) #x=front y=up z=left/right
		var muzzle_pos = camera_3d.global_transform * muzzle_offset

		var max_range = 50.0
		var end_pos = ray_cast_3d.global_position + (-ray_cast_3d.global_transform.basis.z * max_range)
		
		if ray_cast_3d.is_colliding():
			end_pos = ray_cast_3d.get_collision_point()

		var tracer = tracer_scene.instantiate()
		get_tree().current_scene.add_child(tracer)
		tracer.setup(muzzle_pos, end_pos)
		####################
		
		camera_3d.position.z = 0.05
		camera_3d.rotation.x = 0.06
		if is_on_floor() and rad_to_deg(head.rotation.x) <= -30:
			if ground_shoot > 0:  ##looking down degree
				velocity.y = 11.0 #force of jump
				gravity = 20.0
	

func apply_explosion_force(_force: float):
	animation_player.play("explosion_roll")
	velocity.y = 18.0
	velocity.x = direction.x * 20
	velocity.z = direction.z * 20
	jump_count = 0  # let them air-jump/double-jump out of the launch too	



func show_kill_popup(forced_text: String = ""):
	if forced_text != "":
		boom.text = forced_text
	else:
		var tt = randi_range(1,15)  # MATCH+1 ALWAYS
		match tt:
			1: boom.text = "KILLED"
			2: boom.text = "BOOM"
			3: boom.text = "KAPAO"
			4: boom.text = "GOTCHA"
			5: boom.text = "GOTTEM!"
			6: boom.text = "GET WRECKED!"
			7: boom.text = "EAT SHIT!"
			8: boom.text = "GAWD DAMN"
			9: boom.text = "MOIKKAI!"
			10: boom.text = "SHIII"
			11: boom.text = "GOOD SHIT!"
			12: boom.text = "DAMNN"
			_: boom.text = "SLAYED"
	
	boom.visible = true
	boom.modulate.a = 1.0
	kill_popup_requests += 1
	
	boom.scale = Vector2(1.5, 1.5)
	boom.pivot_offset = boom.size / 2
	var pop_tween = create_tween()
	pop_tween.set_trans(Tween.TRANS_BOUNCE)
	pop_tween.set_ease(Tween.EASE_OUT)
	pop_tween.tween_property(boom, "scale", Vector2(1.0, 1.0), 0.3)
	
	await get_tree().create_timer(0.7).timeout
	
	kill_popup_requests -= 1
	if kill_popup_requests <= 0:
		boom.visible = false
	
	
func ground_shoot_timer_timeout():
	mags = 20
	
func shoot_anim_done():
	can_shoot = true
	
func killed(forced_text: String = ""):
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if dead:
		return
	if(health >=0):
		if ground_shoot > Hkills and time_left > Htime:
			Hkills = ground_shoot
			Htime = time_left
			
		dead = true
		animation_player.play("death")
		#await animation_player.animation_finished
		game_over.play()
		death_screen.show()
		bg_music.stop()
		elapsed_timer.modulate.a = 0.0
		label_death_screen.text = " ☠ YOU'RE  DEAD ☠ "
		label_score.text = " %d  KILLS IN  %0.2f  SEC" %[int(ground_shoot), time_left]
		highest_score.text = "HIGHEST: %d  KILLS IN  %0.2f  SEC" %[Hkills, Htime]
		highest_score_2.text = "HIGHEST: %d  KILLS IN  %0.2f  SEC" %[Hkills, Htime]
		
		
		if forced_text != "":
			label_tips.text = forced_text
		else:
			var phrase = randi_range(1,12)  # MATCH+1 ALWAYS
			match phrase:
				1: label_tips.text = "PRO TIP - BEFRIENDING AN EXPLOSIVE BARREL IS NOT A GOOD IDEA"
				2: label_tips.text = "APPEARENTLY, YOU HAVE BEEN GIVEN A WEAPON INSTEAD OF A BRAIN"
				3: label_tips.text = "PRO TIP - SPRINTING AWAY IN THE OPPOSITE DIRECTION OF THE ENEMIES IS NOT A BAD IDEA!"
				4: label_tips.text = "HAHA, EXPONENTIAL DIFFICULTY CURVE GO BURRRRRRRR"
				5: label_tips.text = "PRO TIP - PRESS SHOOT TO SHOOT THE WEAPON"
				6: label_tips.text = "PRO TIP - SMASHING YOUR RELOAD BUTTON WHILE RELOADING DOES ABSOLUTELY NOTHING"
				7: label_tips.text = "WHY DO YOU THINK THAT THE SAME BARREL THAT BLOWS STUFF UP, WILL BE HAPPY TO HUG YOU?"
				8: label_tips.text = "WELL WELL WELL . . ."
				9: label_tips.text = "CLEARLY YOU ARE NOT THE EPIC GAMER, I THOUGHT YOU'D BE"
				_: label_tips.text = "DYING WITH ONLY %d KILLS IS SHAMEFULL, ISNT IT?" %[ground_shoot]
			
	
func stop_timer() -> void:
	total_time.stop() 
	
func _on_button_restart_pressed():				#RESTART BUTTON DEATH SCREEN
	get_tree().reload_current_scene()
func _on_button_exit_pressed():
	get_tree().quit()


func _on_killzone_body_entered(_body):
	killed("PLAYER TRIED TO SWIM IN LAVA")




#400 lines of code done_ on 4/09/26 
