extends Control
@onready var check_button = $Panel/CheckButton
@onready var agree_button = $Panel/agree_button
@onready var quit_button = $Panel/quit_button



# Called when the node enters the scene tree for the first time.
func _ready():
	agree_button.disabled = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if Input.is_action_pressed("fyi_back"):
		get_tree().change_scene_to_file("res://Scenes/WORLD.tscn")


func _on_check_button_pressed():
	agree_button.disabled = false


func _on_agree_button_pressed():
	get_tree().change_scene_to_file("res://Scenes/WORLD.tscn")


func _on_quit_button_pressed():
	get_tree().quit()


func _on_check_button_toggled(button_pressed):
	pass
	
