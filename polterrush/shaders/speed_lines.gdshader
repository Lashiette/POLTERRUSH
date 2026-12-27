shader_type canvas_item;

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform vec4 line_color : source_color = vec4(0.15, 0.95, 1.0, 0.40);
uniform float line_density : hint_range(10.0, 120.0) = 62.0;

void fragment() {
	// Sleek outer-edge-only speed streaks (never clutters the center combat viewport!)
	vec2 uv = UV - vec2(0.5);
	float dist = length(uv);
	float angle = atan(uv.y, uv.x);
	float rays = sin(angle * line_density + TIME * 28.0) * 0.5 + 0.5;
	rays = smoothstep(0.84, 0.99, rays);
	float radial_mask = smoothstep(0.46, 0.78, dist);
	float alpha = rays * radial_mask * intensity * line_color.a;
	COLOR = vec4(line_color.rgb, clamp(alpha, 0.0, 0.38));
}
