// PROTOTYPE - NOT FOR PRODUCTION
// probe: writes what the light function is handed, scaled by k, so a picture can be read back.
// mode 0: ATTENUATION. mode 1: LIGHT_COLOR. mode 2: 1 for a directional light, 0.5 for others.
// Directional lights are skipped in modes 0 and 1.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
uniform int mode = 0;
uniform float k = 0.25;
void fragment() {
	ALBEDO = vec3(1.0);
	ROUGHNESS = 1.0; METALLIC = 0.0; SPECULAR = 0.0;
}
void light() {
	if (mode == 2) {
		DIFFUSE_LIGHT += LIGHT_IS_DIRECTIONAL ? vec3(0.0, 0.0, 0.25) : vec3(0.25, 0.0, 0.0);
	} else if (!LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += (mode == 0 ? vec3(ATTENUATION) : LIGHT_COLOR) * k;
	}
}
