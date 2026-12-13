// PROTOTYPE - NOT FOR PRODUCTION
// Copied unchanged from prototypes/owners-look-spike/shaders/ for the creature route spike (this line added).
// Copied unchanged from prototypes/figure-route-spike/shaders/ for the owner's look (this line added).
// sky_plain (third pass): a plain sky dome for the staged court, written for this spike after the
// look test's spatial_env_sky (prototypes/look-test-room/shaders/): the upper half of the look
// test's photographed sky (textures/sky.jpg), sinking into the day haze colour at the horizon.
// Unshaded (ADR-0002 Decision 5, plain). Reads: 1.
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, shadows_disabled;

#include "res://shaders/screen.gdshaderinc"

uniform sampler2D sky_tex : filter_linear, repeat_enable;
uniform vec3 horizon = vec3(0.62, 0.66, 0.70);
uniform float horizon_soft = 0.25;

void fragment() {
	vec3 dir = normalize((INV_VIEW_MATRIX * vec4(VERTEX, 0.0)).xyz);
	float up = clamp(dir.y, 0.0, 1.0);
	vec2 uv = vec2(atan(dir.x, -dir.z) / TAU + 0.5, 1.0 - asin(up) / 1.5707963);
	vec3 rgb = texture(sky_tex, uv).rgb;
	ALBEDO = to_screen(mix(horizon, rgb, smoothstep(0.0, horizon_soft, dir.y)));
}
