shader_type spatial;

uniform vec4 tile_a : source_color = vec4(0.11, 0.13, 0.19, 1.0);
uniform vec4 tile_b : source_color = vec4(0.08, 0.10, 0.15, 1.0);
uniform vec4 grout_color : source_color = vec4(0.03, 0.04, 0.07, 1.0);
uniform vec4 stripe_color : source_color = vec4(0.10, 0.90, 1.0, 1.0);
uniform float tile_scale = 0.5;
uniform float roughness_val : hint_range(0.04, 1.0) = 0.10;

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
	float cell_var = hash21(cell) * 0.035;
	float vein = sin(world_pos.x * 2.4 + sin(world_pos.z * 1.8) * 2.5) * 0.5 + 0.5;
	vein = smoothstep(0.72, 0.98, vein) * 0.045;

	vec3 base = mix(tile_a.rgb, tile_b.rgb, checker * 0.7) + vec3(vein) - vec3(cell_var);

	float line = step(0.968, f.x) + step(0.968, f.y) + step(f.x, 0.032) + step(f.y, 0.032);
	line = clamp(line, 0.0, 1.0);

	// Glowing Neon Cyberpunk guide strip down the center corridor
	float center_stripe = smoothstep(0.55, 0.44, abs(world_pos.x));
	float stripe_edge = smoothstep(0.72, 0.56, abs(world_pos.x)) - center_stripe;

	vec3 final_col = mix(base, grout_color.rgb, line * 0.85);
	final_col = mix(final_col, vec3(0.03, 0.04, 0.06), stripe_edge * 0.9);
	final_col = mix(final_col, stripe_color.rgb, center_stripe * 0.85);

	ALBEDO = final_col;
	ROUGHNESS = mix(roughness_val + cell_var, 0.65, line);
	METALLIC = mix(0.32, 0.05, line);
	EMISSION = stripe_color.rgb * center_stripe * 0.95;
}
