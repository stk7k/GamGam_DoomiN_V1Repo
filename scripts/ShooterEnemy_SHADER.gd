extends AnimatedSprite3D


func _ready() -> void:
	frame_changed.connect(_update_outline_texture)
	_update_outline_texture()

func _update_outline_texture() -> void:
	var tex = sprite_frames.get_frame_texture(animation, frame)
	material_override.set_shader_parameter("texture_albedo", tex)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass
