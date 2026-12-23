shader_type spatial;

uniform vec4 wall_color : source_color = vec4(0.95, 0.96, 0.98, 1.0);
uniform vec4 seam_color : source_color = vec4(0.76, 0.80, 0.86, 1.0);
uniform vec4 baseboard_color : source_color = vec4(0.14, 0.17, 0.22, 1.0);
uniform float panel_width = 2.5;
uniform float panel_height = 2.4;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Architectural modern office wall panels + subtle seams + dark baseboard at each floor level
	float px = fract((world_pos.x + world_pos.z) / panel_width);
	float py = fract(world_pos.y / panel_height);
	float seam = step(0.975, px) + step(px, 0.025) + step(0.975, py) + step(py, 0.025);
	seam = clamp(seam, 0.0, 1.0);

	// Subtle horizontal micro-variation
	float grain = (sin(world_pos.x * 11.0 + world_pos.y * 9.0) * 0.5 + 0.5) * 0.018;

	// Dark architectural baseboard at y=0, y=4.8, y=9.6
	float floor_mod = mod(world_pos.y, 4.8);
	float baseboard = step(floor_mod, 0.22);

	vec3 col = mix(wall_color.rgb - vec3(grain), seam_color.rgb, seam * 0.55);
	col = mix(col, baseboard_color.rgb, baseboard);

	ALBEDO = col;
	ROUGHNESS = mix(0.42, 0.75, seam);
	METALLIC = mix(0.04, 0.25, baseboard);
}
