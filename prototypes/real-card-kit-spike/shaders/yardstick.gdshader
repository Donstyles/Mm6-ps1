// PROTOTYPE - NOT FOR PRODUCTION
// yardstick: the look test's way, unshaded. A tile times baked vertex light, then the haze
// (env_haze, the look test's formula). What a grounded surface must draw where no dynamic light
// and no caster reaches it. Compatibility first. Reads: 1.
shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/env_haze.gdshaderinc"

uniform sampler2D tile_tex : filter_linear_mipmap, repeat_enable;
uniform float tile_metres = 2.0;
const float BAKE_RANGE = 2.0;

void fragment() {
	vec3 lit = min(texture(tile_tex, UV / tile_metres).rgb * COLOR.rgb * BAKE_RANGE, vec3(1.0));
	ALBEDO = to_screen(mix(lit, haze_tone(VERTEX), haze_share(VERTEX)));
}
