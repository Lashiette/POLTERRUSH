shader_type spatial;

uniform vec4 base_color : source_color = vec4(0.14, 0.18, 0.28, 1.0);
uniform vec4 warm_window : source_color = vec4(1.0, 0.78, 0.36, 1.0);
uniform vec4 cyan_window : source_color = vec4(0.20, 0.90, 1.0, 1.0);
uniform float seed_offset = 0.0;

varying vec3 world_pos;
varying vec3 world_normal;

float hash21(vec2 p) {
	p = fract(p * vec2(234.34, 435.345));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	// Skip roof top faces from having windows
	float is_wall = 1.0 - step(0.65, abs(world_normal.y));
	vec2 wuv = vec2((world_pos.x + world_pos.z) * 0.55, world_pos.y * 0.36);
	vec2 cell = floor(wuv);
	vec2 f = fract(wuv);

	// Crisp skyscraper window panes inside dark glass curtain-wall frame
	float pane = step(0.18, f.x) * step(f.x, 0.82) * step(0.24, f.y) * step(f.y, 0.80) * is_wall;
	float rnd = hash21(cell + vec2(seed_offset, seed_offset * 1.7));
	float lit = step(0.54, rnd) * pane;
	float is_cyan = step(0.84, rnd);

	vec3 win_col = mix(warm_window.rgb, cyan_window.rgb, is_cyan);
	vec3 glass_dark = base_color.rgb * 0.55;
	vec3 col = mix(base_color.rgb, glass_dark, pane * 0.65);
	col = mix(col, win_col, lit);

	ALBEDO = col;
	ROUGHNESS = mix(0.55, 0.12, pane);
	METALLIC = mix(0.25, 0.65, pane);
	EMISSION = win_col * lit * (1.25 + rnd * 0.9);
}
