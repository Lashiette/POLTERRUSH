shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform vec4 holo_color : source_color = vec4(0.12, 0.94, 1.0, 1.0);
uniform float opacity : hint_range(0.0, 1.0) = 0.45;

void fragment() {
	float scan = sin(UV.y * 90.0 - TIME * 5.0) * 0.5 + 0.5;
	float flicker = 0.88 + 0.12 * sin(TIME * 21.0 + sin(TIME * 7.0));
	// Crisp glowing frame border on holographic wall signage
	float border = step(0.95, UV.x) + step(UV.x, 0.05) + step(0.92, UV.y) + step(UV.y, 0.08);
	border = clamp(border, 0.0, 1.0);
	float alpha = (opacity * (0.28 + 0.35 * scan) + border * 0.65) * flicker;
	ALBEDO = holo_color.rgb * (1.2 + border * 1.6);
	ALPHA = clamp(alpha, 0.0, 0.95);
}
