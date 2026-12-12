// PROTOTYPE - NOT FOR PRODUCTION
// spatial_env_sky: the sky dome of the look test.
// Written for the look test by the project's agent.
// Purpose: the upper half of a photographed sky wrapped round the dome, sinking into the far
// haze tone at the horizon so the last ridge and the sky share one air.
// Target renderer: Compatibility (OpenGL ES 3.0). Budget: one texture read.
shader_type spatial;
render_mode unshaded, cull_back;

#include "res://shaders/env_haze.gdshaderinc"

// The sky: left to right is once round the compass, top row the zenith, bottom row the
// horizon. Display values, so no source_color hint. No mipmaps: the wrap seam would show.
uniform sampler2D sky_tex : filter_linear, repeat_enable;
// Height above the horizon (sine of the elevation) by which the haze tone has let go of the sky.
uniform float horizon_soft : hint_range(0.01, 0.6) = 0.2;

const float HALF_TURN = 0.5;
const float QUARTER_TURN = 1.5707963;

void fragment() {
	vec3 dir = normalize((INV_VIEW_MATRIX * vec4(VERTEX, 0.0)).xyz);
	float up = clamp(dir.y, 0.0, 1.0);
	// Compass bearing to u, elevation to v: v runs 0 at the zenith to 1 at the horizon.
	vec2 uv = vec2(atan(dir.x, -dir.z) / TAU + HALF_TURN, 1.0 - asin(up) / QUARTER_TURN);
	vec3 rgb = texture(sky_tex, uv).rgb;
	// The sky lies beyond any lit air there is.
	ALBEDO = apply_lit_air(mix(haze_far_rgb, rgb, smoothstep(0.0, horizon_soft, dir.y)), INV_VIEW_MATRIX[3].xyz, dir, 4000.0);
}
