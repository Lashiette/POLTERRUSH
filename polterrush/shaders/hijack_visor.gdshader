shader_type canvas_item;

uniform vec4 visor_color : source_color = vec4(1.0, 0.18, 0.16, 1.0);
uniform float warning_pulse : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 centered = uv * 2.0 - 1.0;
	// Subtle curved helmet visor bezel vignette
	float edge = length(centered * vec2(0.88, 1.08));
	float bezel = smoothstep(0.66, 1.28, edge);

	// Crisp fine robotic scanlines
	float scan = sin(uv.y * 520.0 + TIME * 6.0) * 0.5 + 0.5;
	float scan_alpha = mix(0.02, 0.07, scan) * (0.35 + bezel * 0.65);

	// Pulsing critical overload glow along edges in final 1.5 seconds
	float warn = warning_pulse * (0.55 + 0.45 * sin(TIME * 22.0)) * smoothstep(0.45, 1.15, edge);

	// Thin horizontal visor tech frame lines top & bottom
	float frame_bar = step(0.955, abs(centered.y)) * 0.35;

	float alpha = clamp(bezel * 0.42 + scan_alpha + warn * 0.45 + frame_bar, 0.0, 0.78);
	vec3 col = mix(vec3(0.03, 0.01, 0.02), visor_color.rgb, clamp(bezel * 0.52 + warn * 0.85 + scan * 0.12, 0.0, 1.0));
	COLOR = vec4(col, alpha);
}
