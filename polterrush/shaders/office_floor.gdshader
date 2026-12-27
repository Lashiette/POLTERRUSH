shader_type spatial;

uniform vec4 tile_a : source_color = vec4(0.08, 0.09, 0.13, 1.0);
uniform vec4 tile_b : source_color = vec4(0.05, 0.06, 0.09, 1.0);
uniform vec4 grout_color : source_color = vec4(0.02, 0.025, 0.04, 1.0);
uniform vec4 stripe_color : source_color = vec4(0.10, 0.90, 1.0, 1.0);
uniform float tile_scale = 0.45;
uniform float roughness_val : hint_range(0.02, 1.0) = 0.08;

varying vec3 world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float smooth_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = world_pos.xz * tile_scale;
	vec2 cell = floor(uv);
	vec2 f = fract(uv);

	float checker = mod(cell.x + cell.y, 2.0);
	float cell_var = hash21(cell) * 0.028;

	// Subtle dark marble veins + wet rain-sheen puddles for Control x Ghostrunner reflections
	float vein = sin(world_pos.x * 2.1 + smooth_noise(world_pos.xz * 0.65) * 4.5) * 0.5 + 0.5;
	vein = smoothstep(0.76, 0.99, vein) * 0.055;
	float puddle = smoothstep(0.52, 0.78, smooth_noise(world_pos.xz * 0.24));

	vec3 base = mix(tile_a.rgb, tile_b.rgb, checker * 0.65) + vec3(vein) - vec3(cell_var);
	base = mix(base, base * 0.76, puddle * 0.6);

	float line = step(0.974, f.x) + step(0.974, f.y) + step(f.x, 0.026) + step(f.y, 0.026);
	line = clamp(line, 0.0, 1.0);

	// Razor-sharp central neon architectural guide strip (twin thin rails)
	float abs_x = abs(world_pos.x);
	float rail = smoothstep(0.46, 0.41, abs(abs_x - 0.55));
	float center_dark = smoothstep(0.62, 0.50, abs_x);

	vec3 final_col = mix(base, grout_color.rgb, line * 0.90);
	final_col = mix(final_col, vec3(0.025, 0.03, 0.05), center_dark * 0.75);
	final_col = mix(final_col, stripe_color.rgb, rail * 0.92);

	ALBEDO = final_col;
	float wet_rough = mix(roughness_val + cell_var * 1.4, 0.03, puddle);
	ROUGHNESS = mix(wet_rough, 0.72, line);
	METALLIC = mix(mix(0.30, 0.55, puddle), 0.08, line);
	EMISSION = stripe_color.rgb * rail * 1.35;
}
