// PROTOTYPE - NOT FOR PRODUCTION
// probe_pass: ALBEDO 1; the sun adds sun_d, any other light adds omni_d, plus EMISSION em.
// Shows how the contributions of separate passes are summed.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
uniform float sun_d = 0.1;
uniform float omni_d = 0.1;
uniform float em = 0.0;
void fragment() { ALBEDO = vec3(1.0); EMISSION = vec3(em); ROUGHNESS = 1.0; METALLIC = 0.0; SPECULAR = 0.0; }
void light() { DIFFUSE_LIGHT += vec3(LIGHT_IS_DIRECTIONAL ? sun_d : omni_d); }
