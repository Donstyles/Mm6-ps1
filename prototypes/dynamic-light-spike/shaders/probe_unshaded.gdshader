// PROTOTYPE - NOT FOR PRODUCTION
// probe_unshaded: writes ALBEDO = v, unshaded.
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float v = 0.25;
void fragment() { ALBEDO = vec3(v); ROUGHNESS = 1.0; METALLIC = 0.0; SPECULAR = 0.0; }

