shader_type spatial;

uniform vec4 rack_color : source_color = vec4(0.05, 0.06, 0.09, 1.0);
uniform vec4 led_primary : source_color = vec4(0.10, 0.94, 1.0, 1.0);
uniform vec4 led_alert : source_color = vec4(1.0, 0.20, 0.16, 1.0);

varying vec3 local_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.12);
	return fract(p.x * p.y);
}

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	// Towering Cyberpunk Server Rack with animated blinking data LEDs & cooling vents!
	vec2 uv = vec2(local_pos.x * 6.5, local_pos.y * 8.0);
	vec2 cell = floor(uv);
	vec2 f = fract(uv);

	// Horizontal blade server dividers
	float blade_gap = step(0.86, f.y);
	// Small LED rectangles along each blade
	float led_mask = step(0.18, f.x) * step(f.x, 0.42) * step(0.32, f.y) * step(f.y, 0.56);
	float rnd = hash21(cell + vec2(floor(TIME * (1.5 + hash21(cell) * 3.0)), 0.0));
	float active = step(0.52, rnd) * led_mask;
	float is_red = step(0.86, hash21(cell * 1.7));

	// Only light up front & back faces of the rack (avoid glowing on sides/top)
	float face_mask = step(0.5, abs(NORMAL.z));
	vec3 led_col = mix(led_primary.rgb, led_alert.rgb, is_red);

	ALBEDO = mix(rack_color.rgb, vec3(0.015, 0.02, 0.03), blade_gap);
	METALLIC = 0.78;
	ROUGHNESS = 0.28;
	EMISSION = led_col * active * face_mask * 3.6;
}
