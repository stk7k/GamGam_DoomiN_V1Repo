shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always, blend_mix;

uniform sampler2D texture_albedo : source_color;
uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float outline_width : hint_range(0.0, 0.01, 0.0001) = 0.002;

void fragment() {
	vec4 col = texture(texture_albedo, UV);

	if (col.a < 0.5) {
		float alpha = 0.0;
		alpha += texture(texture_albedo, UV + vec2(outline_width, 0.0)).a;
		alpha += texture(texture_albedo, UV + vec2(-outline_width, 0.0)).a;
		alpha += texture(texture_albedo, UV + vec2(0.0, outline_width)).a;
		alpha += texture(texture_albedo, UV + vec2(0.0, -outline_width)).a;
		alpha = min(alpha, 1.0);
		ALBEDO = mix(col.rgb, outline_color.rgb, alpha);
		ALPHA = max(col.a, alpha);
	} else {
		ALBEDO = col.rgb;
		ALPHA = col.a;
	}
}