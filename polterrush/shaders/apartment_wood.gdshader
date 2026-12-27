shader_type spatial;

uniform vec4 wood_a : source_color = vec4(0.14, 0.095, 0.065, 1.0);
uniform vec4 wood_b : source_color = vec4(0.10, 0.068, 0.045, 1.0);

varying vec3 world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.12);
	return fract(p.x * p.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Warm dark walnut hardwood planks for the Apartment Intro!
	float row = floor(world_pos.x * 3.2);
	float col_off = hash21(vec2(row, 1.3)) * 2.5;
	float plank = floor((world_pos.z + col_off) * 0.65);
	float f_x = fract(world_pos.x * 3.2);
	float f_z = fract((world_pos.z + col_off) * 0.65);

	float rnd = hash21(vec2(row, plank));
	float grain = sin(world_pos.z * 28.0 + rnd * 12.0 + sin(world_pos.x * 9.0) * 1.4) * 0.5 + 0.5;
	float seam = smoothstep(0.96, 0.99, f_x) + smoothstep(0.04, 0.01, f_x) + smoothstep(0.98, 0.995, f_z);
	seam = clamp(seam, 0.0, 1.0);

	vec3 base = mix(wood_a.rgb, wood_b.rgb, rnd * 0.75 + grain * 0.25);
	ALBEDO = mix(base, vec3(0.025, 0.018, 0.012), seam * 0.85);
	ROUGHNESS = mix(0.28 + grain * 0.14, 0.78, seam);
	METALLIC = 0.06;
}
