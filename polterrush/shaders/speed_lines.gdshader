shader_type canvas_item;

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform vec4 line_color : source_color = vec4(0.15, 0.95, 1.0, 0.85);
uniform float line_density : hint_range(10.0, 120.0) = 48.0;

void fragment() {
	vec2 uv = UV - vec2(0.5);
	float dist = length(uv);
	float angle = atan(uv.y, uv.x);
	float rays = sin(angle * line_density + TIME * 24.0) * 0.5 + 0.5;
	rays = smoothstep(0.72, 0.98, rays);
	float radial_mask = smoothstep(0.28, 0.68, dist);
	float alpha = rays * radial_mask * intensity * line_color.a;
	COLOR = vec4(line_color.rgb, alpha);
}
