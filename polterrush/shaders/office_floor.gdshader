shader_type spatial;

uniform vec4 tile_a : source_color = vec4(0.075, 0.085, 0.12, 1.0);
uniform vec4 tile_b : source_color = vec4(0.05, 0.06, 0.085, 1.0);
uniform vec4 grout_color : source_color = vec4(0.02, 0.024, 0.038, 1.0);
uniform vec4 stripe_color : source_color = vec4(0.10, 0.90, 1.0, 1.0);
uniform float tile_scale = 0.42;
uniform float roughness_val : hint_range(0.02, 1.0) = 0.11;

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
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = world_pos.xz * tile_scale;
	vec2 cell = floor(uv);
	vec2 f = fract(uv);

	float checker = mod(cell.x + cell.y, 2.0);
	float cell_var = (hash21(cell) - 0.5) * 0.022;

	// Sleek dark obsidian marble veins + subtle glossy sheen variation
	float vein = sin(world_pos.x * 1.9 + smooth_noise(world_pos.xz * 0.55) * 4.2) * 0.5 + 0.5;
	vein = smoothstep(0.78, 0.99, vein) * 0.04;
	float sheen = smoothstep(0.45, 0.80, smooth_noise(world_pos.xz * 0.22));

	vec3 base = mix(tile_a.rgb, tile_b.rgb, checker * 0.55) + vec3(vein + cell_var);
	base = mix(base, base * 0.82, sheen * 0.45);

	float line = smoothstep(0.978, 0.990, f.x) + smoothstep(0.022, 0.010, f.x)
		+ smoothstep(0.978, 0.990, f.y) + smoothstep(0.022, 0.010, f.y);
	line = clamp(line, 0.0, 1.0);

	// Razor-thin twin architectural LED guide inlay (0.06m wide — NO blinding white runway!)
	float abs_x = abs(world_pos.x);
	float rail = smoothstep(0.075, 0.030, abs(abs_x - 1.35));

	vec3 final_col = mix(base, grout_color.rgb, line * 0.88);
	final_col = mix(final_col, stripe_color.rgb, rail * 0.78);

	ALBEDO = final_col;
	ROUGHNESS = mix(mix(roughness_val + abs(cell_var), 0.045, sheen), 0.72, line);
	METALLIC = mix(mix(0.28, 0.52, sheen), 0.08, line);
	EMISSION = stripe_color.rgb * rail * 0.72;
}
