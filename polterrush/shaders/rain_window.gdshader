shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;

uniform vec4 glass_tint : source_color = vec4(0.10, 0.28, 0.48, 0.14);
uniform vec4 rain_color : source_color = vec4(0.38, 0.88, 1.0, 1.0);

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
	// Clean, sparse, cinema-grade rain droplets on skyscraper glass (ZERO noisy moire lines!)
	vec2 uv = vec2((world_pos.x + world_pos.z) * 0.45, world_pos.y * 0.35);
	float col_id = floor(uv.x * 4.5);
	float col_x = fract(uv.x * 4.5);
	float col_rand = hash12(vec2(col_id, 3.1));
	float active_col = step(0.42, col_rand); // Sparse organic streaks

	float speed = 0.55 + hash12(vec2(col_id, 1.7)) * 0.65;
	float y_scroll = fract(uv.y + TIME * speed + hash12(vec2(col_id, 9.3)));

	float drop_width = smoothstep(0.45, 0.50, col_x) * smoothstep(0.55, 0.50, col_x);
	float tail = smoothstep(0.15, 0.72, y_scroll) * smoothstep(0.92, 0.78, y_scroll) * drop_width * 0.45;
	float head = smoothstep(0.76, 0.86, y_scroll) * smoothstep(0.94, 0.86, y_scroll) * drop_width * 1.4;

	float rain_mask = clamp((tail + head) * active_col, 0.0, 1.0);
	ALBEDO = mix(glass_tint.rgb, rain_color.rgb, rain_mask * 0.85);
	ALPHA = clamp(glass_tint.a + rain_mask * 0.32, 0.0, 0.52);
	ROUGHNESS = 0.05;
	METALLIC = 0.22;
	EMISSION = rain_color.rgb * rain_mask * 0.75;
}
