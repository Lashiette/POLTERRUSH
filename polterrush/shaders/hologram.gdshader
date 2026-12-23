shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform vec4 holo_color : source_color = vec4(0.12, 0.94, 1.0, 1.0);
uniform float opacity : hint_range(0.05, 1.0) = 0.72;
uniform float scanline_density = 42.0;
uniform float fresnel_power = 2.4;

varying vec3 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	float ndotv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - ndotv, fresnel_power);
	float scan = sin(local_pos.y * scanline_density - TIME * 7.5) * 0.5 + 0.5;
	scan = smoothstep(0.25, 0.92, scan);
	float pulse = 0.85 + sin(TIME * 3.2) * 0.15;

	ALBEDO = holo_color.rgb * (1.2 + rim * 1.8);
	ALPHA = clamp((0.18 + rim * 0.75) * (0.45 + scan * 0.55) * opacity * pulse, 0.0, 0.95);
}
