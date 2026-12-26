extends WorldEnvironment
  
var pano := PanoramaSkyMaterial.new()
var sky_tween: Tween

@onready var player = get_tree().get_first_node_in_group("player")
@export var sky_textures: Array[Texture2D] = []



func set_sky(wave: int, fade: float):
	if sky_textures.is_empty():
		return
	var tex: Texture2D = sky_textures[(maxi(wave, 1) - 1) % sky_textures.size()]
	if pano.panorama == tex:
		return
	if sky_tween:
		sky_tween.kill()
	if fade <= 0.0:
		pano.panorama = tex
		environment.background_energy_multiplier = 1.0
		return

	sky_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	sky_tween.tween_property(environment, "background_energy_multiplier", 0.8, fade)
	sky_tween.tween_callback(func(): pano.panorama = tex)
	sky_tween.tween_property(environment, "background_energy_multiplier", 1.0, fade)


func apply_look(wave: int, duration: float):
	set_sky(wave, duration / 2.0)

func _ready():
	environment.sky.sky_material = pano
	set_sky(1, 0.0)
	apply_look(1, 6.0)                       


func _process(_delta):
	if player.ground_shoot <= 1:
		set_sky(1, 0.0)
	elif player.ground_shoot <= 3:
		set_sky(2, 0.0)
	elif player.ground_shoot <= 5:
		set_sky(3, 0.0)
	else:
		set_sky(4, 0.0)
