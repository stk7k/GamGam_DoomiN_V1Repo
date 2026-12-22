shader_type spatial;
render_mode unshaded, cull_disabled;

uniform float outline_glow = 3.0;
uniform float sprite_glow = 1.0;

uniform sampler2D texture_albedo : source_color, filter_nearest;
uniform vec4 outline_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float outline_width = 1.0;   // in texels

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
		MODEL_MATRIX[1],
		INV_VIEW_MATRIX[2] * length(MODEL_MATRIX[2].xyz),
		MODEL_MATRIX[3]);
}

void fragment() {
	vec4 c = texture(texture_albedo, UV);
	vec2 px = outline_width / vec2(textureSize(texture_albedo, 0));

	float n = 0.0;
	n = max(n, texture(texture_albedo, UV + vec2(px.x, 0.0)).a);
	n = max(n, texture(texture_albedo, UV - vec2(px.x, 0.0)).a);
	n = max(n, texture(texture_albedo, UV + vec2(0.0, px.y)).a);
	n = max(n, texture(texture_albedo, UV - vec2(0.0, px.y)).a);
	
//	ALBEDO = c.rgb * COLOR.rgb * sprite_glow;
//	ALBEDO = outline_color.rgb * outline_glow;
	
	if (c.a > 0.5) {
		ALBEDO = c.rgb * COLOR.rgb * sprite_glow;
		ALPHA = 1.0;
	} 
	else {
		ALBEDO = outline_color.rgb * outline_glow;
		ALPHA = n * COLOR.a;
	}
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}