extends Control
@onready var synth_bgm = $synth


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_play_pressed():
	get_tree().change_scene_to_file("res://Scenes/WORLD.tscn")


func _on_settings_pressed():
	pass # Replace with function body.


func _on_exit_pressed():
	get_tree().quit()


func _on_play_mouse_entered():
	synth_bgm.play()
func _on_settings_mouse_entered():
	synth_bgm.play()
func _on_exit_mouse_entered():
	synth_bgm.play()
