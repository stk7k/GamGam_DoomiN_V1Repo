shader_type spatial;

uniform sampler2D depth_texture : hint_depth_texture, filter_linear_mipmap;
uniform sampler2D lava_texture : source_color, filter_linear_mipmap, repeat_enable;

uniform vec2 uv_scale = vec2(5.0, 5.0);
uniform vec2 scroll_speed = vec2(0.05, 0.02);

uniform vec4 lava_tint : source_color = vec4(1.0, 0.4, 0.1, 1.0);
uniform vec4 edge_glow_color : source_color = vec4(3.5, 1.8, 0.2, 1.0);
uniform float edge_thickness = 0.8;

void fragment() {
    // 1. Sample and scroll the lava texture
    vec2 scaled_uv = UV * uv_scale + (TIME * scroll_speed);
    vec3 tex_color = texture(lava_texture, scaled_uv).rgb * lava_tint.rgb;

    // 2. Read scene depth behind the lava
    float depth = texture(depth_texture, SCREEN_UV).x;
    vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);
    vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
    view.xyz /= view.w;
    float linear_depth = -view.z;

    // 3. Compare scene depth with the lava surface depth
    float surface_depth = -VERTEX.z;
    float diff = linear_depth - surface_depth;
    float edge_mask = 1.0 - clamp(diff / edge_thickness, 0.0, 1.0);

    // 4. Combine the textured lava with the bright mountain contact edge
    vec3 final_color = mix(tex_color, edge_glow_color.rgb, edge_mask);

    ALBEDO = final_color;
    EMISSION = final_color * 1.5;
}
