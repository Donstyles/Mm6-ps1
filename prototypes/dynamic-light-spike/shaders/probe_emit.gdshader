// PROTOTYPE - NOT FOR PRODUCTION
// probe_emit: shaded, black ALBEDO, EMISSION = v. How the renderer takes EMISSION.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
uniform float v = 0.25;
void fragment() { ALBEDO = vec3(0.0); EMISSION = vec3(v); ROUGHNESS = 1.0; METALLIC = 0.0; SPECULAR = 0.0; }
void light() { DIFFUSE_LIGHT += vec3(1.0); }
