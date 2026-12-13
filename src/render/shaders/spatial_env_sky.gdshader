// Draws: the sky, plain (ADR-0002 Decision 5): the upper half of a photographed sky wrapped round the
// dome, sinking into the place's far haze tone at the horizon so the last ridge and the sky share one
// air. Nothing casts on it or lights it. It is the one world shader that applies no haze
// (Decision 9): it softens its own horizon. Opaque; the camera clears to the far haze colour behind it.
// It does not move (lead decision 10: no plain shader animates yet; if clouds drift, from world_time).
// Texture reads: one. Cost: about 30 ALU (the direction to a compass bearing and an elevation).
// Used by: the sky dome of every place with a sky. Target: Compatibility; compiles under Mobile and
// Forward+. Mesh: the dome, its faces wound toward the eye inside it.
shader_type spatial;
render_mode unshaded, cull_back;

#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"

// The sky: left to right once round the compass, top row the zenith, bottom row the horizon. Display
// values: no colour hint (ADR-0002 Decision 3). No mipmaps: the wrap's seam would show.
uniform sampler2D sky_tex : filter_linear, repeat_enable, hint_default_white;
// Height above the horizon (the sine of the elevation) by which the far haze tone has let go of the sky.
uniform float horizon_soft : hint_range(0.01, 0.6) = 0.2;

// Half a turn, to put north in the texture's middle, and a quarter turn, the zenith's elevation.
const float HALF_TURN = 0.5;
const float QUARTER_TURN = 1.5707963;

void fragment() {
	vec3 dir = normalize((INV_VIEW_MATRIX * vec4(VERTEX, 0.0)).xyz);
	float up = clamp(dir.y, 0.0, 1.0);
	// Compass bearing to u, elevation to v: v runs 0 at the zenith to 1 at the horizon.
	vec2 uv = vec2(atan(dir.x, -dir.z) / TAU + HALF_TURN, 1.0 - asin(up) / QUARTER_TURN);
	vec3 sky = texture(sky_tex, uv).rgb;
	ALBEDO = to_screen(mix(haze_far_rgb, sky, smoothstep(0.0, horizon_soft, dir.y)));
}
