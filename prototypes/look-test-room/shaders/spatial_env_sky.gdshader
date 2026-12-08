// PROTOTYPE - NOT FOR PRODUCTION
// spatial_env_sky: the sky dome of the look test.
// Written for the look test by the project's agent.
// Purpose: a sky in flat bands with dithered joins that starts at the far haze tone, so the
// last haze band and the horizon are one colour.
// Target renderer: Compatibility (OpenGL ES 3.0).
shader_type spatial;
render_mode unshaded, cull_back;

#include "res://shaders/env_haze.gdshaderinc"

// Display values, lowest band to highest.
uniform vec3 sky_low_rgb = vec3(0.847, 0.910, 0.878);
uniform vec3 sky_high_rgb = vec3(0.700, 0.820, 0.860);
// Height above the horizon (sine of the elevation) at which each higher band begins.
uniform vec3 sky_band_start = vec3(0.10, 0.24, 0.42);
uniform float sky_dither_spread : hint_range(0.0, 0.2) = 0.05;

const float LAST_SKY_STEP = 3.0;

void fragment() {
	vec3 dir = normalize((INV_VIEW_MATRIX * vec4(VERTEX, 0.0)).xyz);
	float height = dir.y + (bayer4(FRAGCOORD.xy) - BAYER_CENTRE) * sky_dither_spread;
	vec3 passed = step(sky_band_start, vec3(height));
	float band = passed.x + passed.y + passed.z;
	ALBEDO = mix(sky_low_rgb, sky_high_rgb, band / LAST_SKY_STEP);
}
