shader_type spatial;

uniform vec4 wall_color : source_color = vec4(0.14, 0.16, 0.23, 1.0);
uniform vec4 seam_color : source_color = vec4(0.05, 0.06, 0.10, 1.0);
uniform vec4 trim_glow : source_color = vec4(0.10, 0.90, 1.0, 1.0);
uniform float panel_width = 2.6;
uniform float panel_height = 2.4;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float px = fract((world_pos.x + world_pos.z) / panel_width);
	float py = fract(world_pos.y / panel_height);
	float seam = step(0.972, px) + step(px, 0.028) + step(0.972, py) + step(py, 0.028);
	seam = clamp(seam, 0.0, 1.0);

	float floor_mod = mod(world_pos.y, 4.8);
	float baseboard = step(floor_mod, 0.24);
	float neon_strip = smoothstep(0.26, 0.24, floor_mod) * smoothstep(0.18, 0.21, floor_mod);

	vec3 col = mix(wall_color.rgb, seam_color.rgb, seam * 0.8);
	col = mix(col, vec3(0.05, 0.06, 0.09), baseboard);

	ALBEDO = col;
	ROUGHNESS = mix(0.34, 0.72, seam);
	METALLIC = mix(0.22, 0.45, baseboard);
	EMISSION = trim_glow.rgb * neon_strip * 1.8;
}
