// PROTOTYPE - NOT FOR PRODUCTION
// spatial_env_plain: the look test's way. A tile times baked vertex light, unshaded.
// Written for the spike by the project's agent. It can take no shadow: it is the yardstick.
shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://shaders/screen.gdshaderinc"

uniform sampler2D tile_tex : filter_linear_mipmap, repeat_enable;
// 0: write the display value as it is. 1: turn it into a measure of light first.
uniform float convert = 0.0;
const float BAKE_RANGE = 2.0;

void fragment() {
	vec3 rgb = min(texture(tile_tex, UV).rgb * COLOR.rgb * BAKE_RANGE, vec3(1.0));
	ALBEDO = mix(rgb, to_light(rgb), convert);
}
