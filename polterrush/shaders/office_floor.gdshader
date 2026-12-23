shader_type spatial;

uniform vec4 tile_a : source_color = vec4(0.94, 0.96, 0.99, 1.0);
uniform vec4 tile_b : source_color = vec4(0.86, 0.90, 0.95, 1.0);
uniform vec4 grout_color : source_color = vec4(0.58, 0.65, 0.74, 1.0);
uniform float tile_scale = 0.5;
uniform float roughness_val : hint_range(0.04, 1.0) = 0.14;

varying vec3 world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = world_pos.xz * tile_scale;
	vec2 cell = floor(uv);
	vec2 f = fract(uv);

	float checker = mod(cell.x + cell.y, 2.0);
	float cell_var = hash21(cell) * 0.06;
	// Subtle polished marble vein grain
	float vein = sin(world_pos.x * 2.1 + sin(world_pos.z * 1.6) * 2.2) * 0.5 + 0.5;
	vein = smoothstep(0.68, 0.98, vein) * 0.05;

	vec3 base = mix(tile_a.rgb, tile_b.rgb, checker * 0.55) - vec3(cell_var + vein);

	float line = step(0.965, f.x) + step(0.965, f.y) + step(f.x, 0.035) + step(f.y, 0.035);
	line = clamp(line, 0.0, 1.0);

	// Sleek Mirror's Edge glowing cyan runner strip down x == 0
	float center_stripe = smoothstep(0.60, 0.50, abs(world_pos.x));
	float stripe_edge = smoothstep(0.76, 0.62, abs(world_pos.x)) - center_stripe;

	vec3 final_col = mix(base, grout_color.rgb, line * 0.72);
	final_col = mix(final_col, vec3(0.14, 0.18, 0.24), stripe_edge * 0.85);
	final_col = mix(final_col, vec3(0.10, 0.88, 1.0), center_stripe * 0.72);

	ALBEDO = final_col;
	// Low roughness on tiles allows crisp real-time SSR reflections!
	ROUGHNESS = mix(roughness_val + cell_var, 0.65, line);
	METALLIC = mix(0.16, 0.02, line);
	EMISSION = vec3(0.06, 0.78, 1.0) * center_stripe * 0.45;
}
