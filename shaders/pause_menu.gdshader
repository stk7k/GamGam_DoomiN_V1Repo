shader_type canvas_item;

uniform float corner_radius : hint_range(0.0, 0.5) = 0.15;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	// Calculate distance from the center and round the edges
	vec2 centered = abs(UV - 0.5) * 2.0;
	vec2 box = max(centered - (1.0 - corner_radius * 2.0), 0.0);
	float dist = length(box);
	float alpha = 1.0 - smoothstep(corner_radius * 2.0 - 0.02, corner_radius * 2.0, dist);
	
	COLOR = vec4(tex.rgb, tex.a * alpha);
}
