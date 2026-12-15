extends Control
var player: Node3D
var MainChar
var pause_toggle = false
var pause_count = 0
@onready var animation_player = $AnimationPlayer

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("escape") and !MainChar.dead:
		pause_and_unpause()

func pause_and_unpause():
	pause_count += 1
	if pause_count >= 1:
		self.visible = true
		pause_toggle = !pause_toggle
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		animation_player.play("Roll_in")
		get_tree().paused = true

func _ready():
	MainChar = get_tree().get_first_node_in_group("player")
	self.visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_resume_pressed():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	animation_player.play("Roll_out")
	await animation_player.animation_finished
	self.visible = false
	pause_toggle = !pause_toggle
	get_tree().paused = false


func _on_settings_pressed():
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")


func _on_main_menu_pressed():
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")


func _on_quit_pressed():
	get_tree().quit()
