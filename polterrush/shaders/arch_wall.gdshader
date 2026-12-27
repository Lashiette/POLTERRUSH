shader_type spatial;

uniform vec4 wall_color : source_color = vec4(0.09, 0.10, 0.14, 1.0);
uniform vec4 seam_color : source_color = vec4(0.03, 0.035, 0.055, 1.0);
uniform vec4 trim_glow : source_color = vec4(0.10, 0.90, 1.0, 1.0);
uniform float panel_width = 3.2;
uniform float panel_height = 2.7;

varying vec3 world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(234.12, 567.89));
	p += dot(p, p + 19.19);
	return fract(p.x * p.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Control-inspired Brutalist Dark Architectural Concrete + Recessed Steel Panels
	vec2 puv = vec2((world_pos.x + world_pos.z) / panel_width, world_pos.y / panel_height);
	vec2 pid = floor(puv);
	vec2 pf = fract(puv);

	float p_var = (hash21(pid) - 0.5) * 0.035;
	float micro_grain = (hash21(floor(world_pos.xy * 18.0 + world_pos.z * 11.0)) - 0.5) * 0.018;

	float seam = step(0.978, pf.x) + step(pf.x, 0.022) + step(0.976, pf.y) + step(pf.y, 0.024);
	seam = clamp(seam, 0.0, 1.0);

	// Architectural recessed horizontal dado & subtle LED floor cove strip (every 5.4m tier)
	float floor_mod = mod(world_pos.y, 5.4);
	float baseboard = step(floor_mod, 0.28);
	float upper_trim = step(5.18, floor_mod);
	float neon_strip = smoothstep(0.32, 0.29, floor_mod) * smoothstep(0.22, 0.26, floor_mod);

	vec3 col = wall_color.rgb + vec3(p_var + micro_grain);
	col = mix(col, seam_color.rgb, seam * 0.85);
	col = mix(col, vec3(0.035, 0.04, 0.06), clamp(baseboard + upper_trim, 0.0, 1.0));

	ALBEDO = col;
	ROUGHNESS = mix(0.42 + p_var, 0.80, seam);
	METALLIC = mix(0.24, 0.62, clamp(baseboard + upper_trim, 0.0, 1.0));
	EMISSION = trim_glow.rgb * neon_strip * 1.9;
}
