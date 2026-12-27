shader_type spatial;

uniform vec4 albedo_color : source_color = vec4(1.0, 0.8, 0.1, 1.0);
uniform vec4 shadow_tint : source_color = vec4(0.32, 0.34, 0.52, 1.0);
uniform vec4 rim_color : source_color = vec4(0.25, 0.95, 1.0, 1.0);
uniform float rim_strength : hint_range(0.0, 3.0) = 0.72;
uniform float rim_power : hint_range(1.0, 8.0) = 3.2;
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_strength : hint_range(0.0, 5.0) = 0.0;
uniform float metallic_val : hint_range(0.0, 1.0) = 0.10;
uniform float roughness_val : hint_range(0.0, 1.0) = 0.36;

void fragment() {
	ALBEDO = albedo_color.rgb;
	METALLIC = metallic_val;
	ROUGHNESS = roughness_val;

	float ndotv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - ndotv, rim_power) * rim_strength;
	EMISSION = emission_color.rgb * emission_strength + rim_color.rgb * rim;
}

void light() {
	// Sleek stylized Neon-Noir shading with cool midnight shadows & silky soft specular (no flat cartoon ovals!)
	float ndotl = dot(NORMAL, LIGHT);
	float lit_band = smoothstep(-0.18, 0.32, ndotl * ATTENUATION);
	vec3 diffuse_col = mix(ALBEDO * shadow_tint.rgb, ALBEDO, lit_band);
	DIFFUSE_LIGHT += diffuse_col * LIGHT_COLOR / PI;

	// Smooth stylized Blinn-Phong specular highlight (clean on both props and architecture)
	vec3 half_vec = normalize(LIGHT + VIEW);
	float ndoth = max(dot(NORMAL, half_vec), 0.0);
	float spec_power = mix(96.0, 14.0, roughness_val);
	float raw_spec = pow(ndoth, spec_power);
	float spec = raw_spec * (1.0 - roughness_val * 0.78) * lit_band;
	SPECULAR_LIGHT += LIGHT_COLOR * spec * (0.28 + metallic_val * 0.55);
}
