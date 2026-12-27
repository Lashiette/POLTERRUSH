shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform vec4 beam_color : source_color = vec4(0.28, 0.84, 1.0, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.14;

void fragment() {
	// Silky Fresnel-soft volumetric spotlight shaft — ZERO hard cylinder polygon edges!
	float ndotv = abs(dot(NORMAL, VIEW));
	float edge_soft = pow(ndotv, 2.6);
	float top_fade = smoothstep(0.0, 0.25, UV.y);
	float bot_fade = smoothstep(1.0, 0.12, UV.y);
	float alpha = edge_soft * top_fade * bot_fade * intensity;
	ALBEDO = beam_color.rgb;
	ALPHA = clamp(alpha, 0.0, 0.45);
}
