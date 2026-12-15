extends Control
@onready var synth_bgm = $imgs/Vertical/synth
@onready var animation_player = $AnimationPlayer
@onready var bg_music_gg = $music/bg_music_gg
@onready var settings_panel = $SettingsPanel

@onready var play = $imgs/Vertical/PLAY
@onready var settings = $imgs/Vertical/SETTINGS
@onready var exit = $imgs/Vertical/EXIT
@onready var bg_title = $Title/Bg_title
@onready var fg_title = $Title/fg_title
@onready var label = $Title/ver_2

@onready var settings_save = $SettingsPanel/Node/Settings_save
@onready var vol_slider = $SettingsPanel/Node/Vol_slider
@onready var vol_label = $SettingsPanel/Node/vol_label
@onready var vol_rect = $SettingsPanel/Node/vol_rect
@onready var multiplayer_toll = $SettingsPanel/Node/dificulty          # NOW dificulty dropdown
@onready var dificulty_rect = $SettingsPanel/Node/dificulty_rect
@onready var dificulty_label = $SettingsPanel/Node/dificulty_label
@onready var control_label = $SettingsPanel/Node/control_label
@onready var controls = $SettingsPanel/Node/controls
@onready var control_rect = $SettingsPanel/Node/control_rect


# Called when the node enters the scene tree for the first time.
func _ready():
	get_tree().paused = false
	animation_player.play("start_anim")
	bg_music_gg.play()
	settings_save.visible = false
	vol_slider.visible = false
	vol_label.visible = false
	vol_rect.visible = false
	multiplayer_toll.visible = false
	
	settings_panel.visible = false
	controls.visible = false
	control_label.visible = false
	control_rect.visible = false
	dificulty_label.visible = false
	dificulty_rect.visible = false
	play.visible = true
	settings.visible = true
	exit.visible = true
	bg_title.visible = true
	fg_title.visible = true
	label.visible = true
	

func _process(_delta):
	fg_title.modulate.a = 0.8


func _on_play_pressed():
	get_tree().change_scene_to_file("res://Scenes/WORLD.tscn")


func _on_settings_pressed():
	settings_save.visible = true
	controls.visible = true
	control_label.visible = true
	control_rect.visible = true
	dificulty_label.visible = true
	dificulty_rect.visible = true
	vol_slider.visible = true
	vol_label.visible = true
	vol_rect.visible = true
	multiplayer_toll.visible = true
	
	settings_panel.visible = true
	play.visible = false
	settings.visible = false
	exit.visible = false
	bg_title.visible = false
	fg_title.visible = false
	label.visible = false


func _on_exit_pressed():
	get_tree().quit()


func _on_play_mouse_entered():
	synth_bgm.play()
func _on_settings_mouse_entered():
	synth_bgm.play()
func _on_exit_mouse_entered():
	synth_bgm.play()


func _on_settings_save_pressed():
	settings_save.visible = false
	controls.visible = false
	control_label.visible = false
	control_rect.visible = false
	dificulty_label.visible = false
	dificulty_rect.visible = false
	vol_slider.visible = false
	vol_label.visible = false
	vol_rect.visible = false
	multiplayer_toll.visible = false
	
	settings_panel.visible = false
	play.visible = true
	settings.visible = true
	exit.visible = true
	bg_title.visible = true
	fg_title.visible = true
	label.visible = true
	synth_bgm.play()

func _on_vol_slider_value_changed(value):
	print(value)
