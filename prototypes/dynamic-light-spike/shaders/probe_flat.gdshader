// PROTOTYPE - NOT FOR PRODUCTION
// probe_flat: writes ALBEDO = v. shaded 1: shaded, light() adds 1 on the sun only.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
uniform float v = 0.25;
uniform float d = 1.0;
void fragment() { ALBEDO = vec3(v); ROUGHNESS = 1.0; METALLIC = 0.0; SPECULAR = 0.0; }
void light() { if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(d); } }
