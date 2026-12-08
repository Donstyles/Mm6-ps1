// PROTOTYPE - NOT FOR PRODUCTION
// Shared by the look test's shaders. Written for the look test by the project's agent.
// Purpose: one smooth haze that thickens with distance and pales as it goes, so far things
// sink into the air. (The first pass banded and dithered it; the owner asked for a softer
// picture on 2026-12-08, so the bands are gone.)
// The look test's shaders work in display values from end to end: textures are read without a
// colour-space hint and written out unshaded, which the Compatibility renderer passes to the
// screen unchanged (measured in the look test), so a texture's colours reach the screen as
// made wherever nothing shades them.
// Target renderer: Compatibility (OpenGL ES 3.0). Budget: no texture reads, a few ALU.

group_uniforms haze;
// Colours here are display values on purpose: no source_color hint, no conversion.
uniform vec3 haze_near_rgb = vec3(0.722, 0.816, 0.784);
uniform vec3 haze_far_rgb = vec3(0.847, 0.910, 0.878);
// Distance in metres at which the haze has taken about two thirds of a surface.
uniform float haze_reach : hint_range(20.0, 600.0) = 125.0;
// How quickly the haze sets in: above 1 keeps the near ground clear.
uniform float haze_curve : hint_range(0.5, 3.0) = 1.15;
// The most the haze may take, so the farthest ridge keeps a shape against the sky.
uniform float haze_most : hint_range(0.0, 1.0) = 0.93;
// Distances between which the haze tone goes from its near colour to its far colour.
uniform vec2 haze_tone_span = vec2(20.0, 260.0);
group_uniforms;

vec3 apply_haze(vec3 rgb, float dist) {
	float amount = min(1.0 - exp(-pow(dist / haze_reach, haze_curve)), haze_most);
	vec3 tone = mix(haze_near_rgb, haze_far_rgb, smoothstep(haze_tone_span.x, haze_tone_span.y, dist));
	return mix(rgb, tone, amount);
}
