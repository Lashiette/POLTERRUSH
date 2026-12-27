shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

uniform vec4 holo_color : source_color = vec4(0.12, 0.92, 1.0, 1.0);
uniform float opacity : hint_range(0.0, 1.0) = 0.76;

void fragment() {
	// Sleek dark smoked-glass corporate display panel with crisp neon edge frame (100% legible text!)
	float scan = sin(UV.y * 70.0 - TIME * 4.0) * 0.5 + 0.5;
	float bx = step(0.985, UV.x) + step(UV.x, 0.015);
	float by = step(0.945, UV.y) + step(UV.y, 0.055);
	float border = clamp(bx + by, 0.0, 1.0);

	vec3 dark_glass = vec3(0.015, 0.025, 0.045) + holo_color.rgb * (0.05 + scan * 0.04);
	ALBEDO = mix(dark_glass, holo_color.rgb * 1.15, border);
	ALPHA = clamp(mix(opacity, 0.94, border), 0.0, 0.96);
}
