// PROTOTYPE - NOT FOR PRODUCTION
// Shared by the look test's shaders. Written for the look test by the project's agent.
// Purpose: banded haze with ordered-dither joins (art bible, Section 4: "three or four
// flat bands, each lighter and greyer than the last, never a smooth ramp").
// The look test's shaders work in display values from end to end: tiles are read without a
// colour-space hint and written out unshaded, which the Compatibility renderer passes to the
// screen unchanged (measured in the look test), so a tile's painted colours reach the screen
// as painted wherever nothing shades them.
// Target renderer: Compatibility (OpenGL ES 3.0).

// Colours here are display values on purpose: no source_color hint, no conversion.
uniform vec3 haze_near_rgb = vec3(0.722, 0.816, 0.784);
uniform vec3 haze_far_rgb = vec3(0.847, 0.910, 0.878);
// Distance in metres at which each band begins, and how much of the band's tone it lays over the surface.
uniform vec4 haze_band_start = vec4(24.0, 48.0, 95.0, 190.0);
uniform vec4 haze_band_amount = vec4(0.16, 0.38, 0.60, 0.82);
// Width of the dithered join between two bands, as a share of the distance.
uniform float haze_dither_spread : hint_range(0.0, 0.5) = 0.08;

const float BAYER_SIZE = 4.0;
const float BAYER_LEVELS = 16.0;
const float BAYER_CENTRE = 0.5;
const float BAYER4[16] = float[16](
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0);
const float LAST_HAZE_STEP = 3.0;

float bayer4(vec2 frag) {
	ivec2 p = ivec2(mod(frag, BAYER_SIZE));
	return (BAYER4[p.y * int(BAYER_SIZE) + p.x] + BAYER_CENTRE) / BAYER_LEVELS;
}

vec3 apply_haze(vec3 rgb, float dist, vec2 frag) {
	float d = dist * (1.0 + (bayer4(frag) - BAYER_CENTRE) * haze_dither_spread);
	vec4 passed = step(haze_band_start, vec4(d));
	float band = passed.x + passed.y + passed.z + passed.w;
	float amount = dot(passed - vec4(passed.yzw, 0.0), haze_band_amount);
	vec3 tone = mix(haze_near_rgb, haze_far_rgb, max(band - 1.0, 0.0) / LAST_HAZE_STEP);
	return mix(rgb, tone, amount);
}
