// PROTOTYPE - NOT FOR PRODUCTION
// yardstick: the look test's way, unshaded. A tile times baked vertex light, then haze.
// What a grounded surface must draw where no dynamic light and no caster reaches it.
shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://shaders/screen.gdshaderinc"

uniform sampler2D tile_tex : filter_linear_mipmap, repeat_enable;
uniform float tile_metres = 2.0;
global uniform vec3 haze_colour;
global uniform float haze_far;
const float BAKE_RANGE = 2.0;

void fragment() {
	vec3 lit = min(texture(tile_tex, UV / tile_metres).rgb * COLOR.rgb * BAKE_RANGE, vec3(1.0));
	float h = clamp(length(VERTEX) / haze_far, 0.0, 1.0);
	ALBEDO = to_screen(mix(lit, haze_colour, h));
}
