shader_type spatial;
render_mode diffuse_toon, specular_toon;

uniform vec4 albedo_color : source_color = vec4(1.0, 0.8, 0.1, 1.0);
uniform vec4 rim_color : source_color = vec4(0.25, 0.95, 1.0, 1.0);
uniform float rim_strength : hint_range(0.0, 3.0) = 0.75;
uniform float rim_power : hint_range(1.0, 8.0) = 3.2;
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_strength : hint_range(0.0, 5.0) = 0.0;
uniform float metallic_val : hint_range(0.0, 1.0) = 0.08;
uniform float roughness_val : hint_range(0.0, 1.0) = 0.42;

void fragment() {
	ALBEDO = albedo_color.rgb;
	METALLIC = metallic_val;
	ROUGHNESS = roughness_val;

	float ndotv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - ndotv, rim_power) * rim_strength;
	EMISSION = emission_color.rgb * emission_strength + rim_color.rgb * rim;
}
