shader_type spatial;

uniform vec4 wall_color : source_color = vec4(0.085, 0.095, 0.13, 1.0);
uniform vec4 seam_color : source_color = vec4(0.03, 0.035, 0.05, 1.0);
uniform vec4 trim_glow : source_color = vec4(0.10, 0.88, 1.0, 1.0);
uniform float panel_width = 3.6;
uniform float panel_height = 2.7;
uniform float glow_strength : hint_range(0.0, 3.0) = 1.1;

varying vec3 world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(234.12, 567.89));
	p += dot(p, p + 19.19);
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
	// Smooth filmic architectural concrete & brushed steel panels (ZERO pixelated blocks!)
	vec2 puv = vec2((world_pos.x + world_pos.z) / panel_width, world_pos.y / panel_height);
	vec2 pid = floor(puv);
	vec2 pf = fract(puv);

	float p_var = (hash21(pid) - 0.5) * 0.022;
	float concrete = (smooth_noise(puv * 3.5) * 0.65 + smooth_noise(puv * 9.0) * 0.35 - 0.5) * 0.035;

	float seam = smoothstep(0.982, 0.992, pf.x) + smoothstep(0.018, 0.008, pf.x)
		+ smoothstep(0.980, 0.992, pf.y) + smoothstep(0.020, 0.008, pf.y);
	seam = clamp(seam, 0.0, 1.0);

	float floor_mod = mod(world_pos.y, 5.4);
	float baseboard = step(floor_mod, 0.22);
	float upper_trim = step(5.22, floor_mod);
	float neon_strip = smoothstep(0.26, 0.23, floor_mod) * smoothstep(0.19, 0.22, floor_mod);

	vec3 col = wall_color.rgb + vec3(p_var + concrete);
	col = mix(col, seam_color.rgb, seam * 0.78);
	col = mix(col, vec3(0.03, 0.035, 0.05), clamp(baseboard + upper_trim, 0.0, 1.0));

	ALBEDO = col;
	ROUGHNESS = mix(0.46 + concrete * 2.0, 0.78, seam);
	METALLIC = mix(0.22, 0.58, clamp(baseboard + upper_trim, 0.0, 1.0));
	EMISSION = trim_glow.rgb * neon_strip * glow_strength;
}
