shader_type spatial;

uniform vec4 tile_a : source_color = vec4(0.93, 0.95, 0.98, 1.0);
uniform vec4 tile_b : source_color = vec4(0.87, 0.90, 0.95, 1.0);
uniform vec4 grout_color : source_color = vec4(0.72, 0.77, 0.85, 1.0);
uniform float tile_scale = 0.5;
uniform float roughness_val : hint_range(0.05, 1.0) = 0.22;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = world_pos.xz * tile_scale;
	vec2 cell = floor(uv);
	vec2 f = fract(uv);

	float checker = mod(cell.x + cell.y, 2.0);
	vec3 base = mix(tile_a.rgb, tile_b.rgb, checker * 0.55);

	float line = step(0.955, f.x) + step(0.955, f.y) + step(f.x, 0.045) + step(f.y, 0.045);
	line = clamp(line, 0.0, 1.0);

	// Subtle cyan architectural guide line along x == 0 corridor
	float center_stripe = smoothstep(0.65, 0.55, abs(world_pos.x));
	vec3 final_col = mix(base, grout_color.rgb, line * 0.65);
	final_col = mix(final_col, vec3(0.08, 0.82, 1.0), center_stripe * 0.55);

	ALBEDO = final_col;
	ROUGHNESS = mix(roughness_val, 0.55, line);
	METALLIC = 0.08;
	EMISSION = vec3(0.05, 0.65, 0.95) * center_stripe * 0.25;
}
