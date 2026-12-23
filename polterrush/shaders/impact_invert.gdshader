shader_type canvas_item;

uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint : source_color = vec4(0.15, 0.96, 1.0, 1.0);

void fragment() {
	vec2 uv = UV - vec2(0.5);
	float dist = length(uv);
	// Dramatic comic radial flash + edge contrast ring on Spider-Verse impact frame!
	float ring = smoothstep(0.15, 0.65, dist);
	float rays = step(0.65, sin(atan(uv.y, uv.x) * 32.0 + TIME * 40.0) * 0.5 + 0.5);
	vec3 col = mix(vec3(1.0), tint.rgb, ring * 0.75 + rays * 0.25);
	COLOR = vec4(col, strength * (0.62 + ring * 0.38));
}
