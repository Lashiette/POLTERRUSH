shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

uniform vec4 glass_tint : source_color = vec4(0.16, 0.46, 0.72, 0.18);
uniform vec4 rain_color : source_color = vec4(0.45, 0.90, 1.0, 1.0);

varying vec3 world_pos;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Animated Cyberpunk rain streaks running down panoramic night windows
	vec2 uv = vec2((world_pos.x + world_pos.z) * 1.4, world_pos.y * 0.45);
	float col_id = floor(uv.x * 6.0);
	float col_x = fract(uv.x * 6.0);
	float speed = 0.85 + hash12(vec2(col_id, 1.0)) * 0.9;
	float y_scroll = fract(uv.y + TIME * speed + hash12(vec2(col_id, 7.0)));

	float drop_width = smoothstep(0.42, 0.50, col_x) * smoothstep(0.58, 0.50, col_x);
	float streak = smoothstep(0.0, 0.25, y_scroll) * smoothstep(0.95, 0.75, y_scroll) * drop_width;
	float head = smoothstep(0.72, 0.88, y_scroll) * smoothstep(0.98, 0.88, y_scroll) * drop_width * 2.0;

	float rain_mask = clamp(streak * 0.65 + head, 0.0, 1.0);
	ALBEDO = mix(glass_tint.rgb, rain_color.rgb, rain_mask);
	ALPHA = clamp(glass_tint.a + rain_mask * 0.45, 0.0, 0.85);
	ROUGHNESS = 0.06;
	METALLIC = 0.25;
	EMISSION = rain_color.rgb * rain_mask * 1.3;
}
