// PROTOTYPE - NOT FOR PRODUCTION
// spatial_env_shadowed: the same tile and baked light, on a surface the engine shades, with a
// light function that takes nothing from a light but its shadow.
// Written for the spike by the project's agent.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

#include "res://shaders/screen.gdshaderinc"

uniform sampler2D tile_tex : filter_linear_mipmap, repeat_enable;
// 0: write the display value as it is. 1: turn it into a measure of light first.
uniform float convert = 1.0;
// The share of its light a surface keeps in a mover's full shadow.
uniform vec3 shadow_keep = vec3(0.30, 0.32, 0.36);
const float BAKE_RANGE = 2.0;

void fragment() {
	vec3 rgb = min(texture(tile_tex, UV).rgb * COLOR.rgb * BAKE_RANGE, vec3(1.0));
	ALBEDO = mix(rgb, to_light(rgb), convert);
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}

void light() {
	DIFFUSE_LIGHT += mix(shadow_keep, vec3(1.0), ATTENUATION);
}
