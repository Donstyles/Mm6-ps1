// PROTOTYPE - NOT FOR PRODUCTION
// Copied unchanged from prototypes/owners-look-spike/shaders/ for the creature route spike (this line added).
// Copied unchanged from prototypes/look-test-room/shaders/ for the owner's look (this line added): ADR-0002 Decision 9's haze. Its uniform defaults are the look test's day figures.
// Shared by the look test's shaders. Written for the look test by the project's agent.
// Purpose: one smooth haze that thickens with distance and pales as it goes, so far things
// sink into the air. (The first pass banded and dithered it; the owner asked for a softer
// picture on 2026-12-08, so the bands are gone.)
// The look test's shaders work in display values from end to end: textures are read without a
// colour-space hint and written out unshaded, which the Compatibility renderer passes to the
// screen unchanged (measured in the look test), so a texture's colours reach the screen as
// made wherever nothing shades them.
// Fourth pass (the owner's "More references", 2026-12-12: air that grows luminous toward a
// gate): one soft ball of sunlit air can stand in the world. What lies beyond it is veiled
// in its light, what stands in front of it stays dark, so trunks before a lit gate keep
// their shape. It is summed along the line of sight in closed form: no steps, no texture.
// Target renderer: Compatibility (OpenGL ES 3.0). Budget: no texture reads, about 40 ALU.

group_uniforms haze;
// Colours here are display values on purpose: no source_color hint, no conversion.
uniform vec3 haze_near_rgb = vec3(0.690, 0.715, 0.655);
uniform vec3 haze_far_rgb = vec3(0.830, 0.845, 0.790);
// Distance in metres at which the haze has taken about two thirds of a surface.
uniform float haze_reach : hint_range(20.0, 600.0) = 125.0;
// How quickly the haze sets in: above 1 keeps the near ground clear.
uniform float haze_curve : hint_range(0.5, 3.0) = 1.15;
// The most the haze may take, so the farthest ridge keeps a shape against the sky.
uniform float haze_most : hint_range(0.0, 1.0) = 0.93;
// Distances between which the haze tone goes from its near colour to its far colour.
uniform vec2 haze_tone_span = vec2(20.0, 260.0);
group_uniforms;

group_uniforms lit_air;
// The ball of lit air: xyz its centre in the world, in metres; w its radius. Radius 0: none.
uniform vec4 air_at = vec4(0.0);
// Its colour, as a display value.
uniform vec3 air_rgb = vec3(1.0, 0.95, 0.80);
// The share of the view one metre of its thickest air takes.
uniform float air_gain : hint_range(0.0, 0.3) = 0.04;
// The most it may take, so a gate seen through it keeps its shape.
uniform float air_most : hint_range(0.0, 1.0) = 0.45;
group_uniforms;

group_uniforms low_mist;
// Sixth pass (the owner's environment references of 2026-12-12: a gorge whose depths go
// pale): mist that lies in low ground. A surface below mist_top sinks into the far haze
// tone, more the lower it lies and the farther off it is. mist_most 0 means there is none,
// and the picture is then exactly what it was before this was added.
// World height below which the mist lies, in metres.
uniform float mist_top = 0.0;
// Metres below mist_top by which the mist is at its thickest.
uniform float mist_depth : hint_range(1.0, 60.0) = 12.0;
// Distance in metres at which the mist has taken about two thirds of what it may take.
uniform float mist_reach : hint_range(10.0, 400.0) = 70.0;
// The most the mist may take.
uniform float mist_most : hint_range(0.0, 1.0) = 0.0;
group_uniforms;

const float HALF_ROOT_PI = 0.8862269;

vec3 apply_haze(vec3 rgb, float dist) {
	float amount = min(1.0 - exp(-pow(dist / haze_reach, haze_curve)), haze_most);
	vec3 tone = mix(haze_near_rgb, haze_far_rgb, smoothstep(haze_tone_span.x, haze_tone_span.y, dist));
	return mix(rgb, tone, amount);
}

// The error function, near enough (Winitzki's form), for summing a bell curve along a line.
float erf_near(float x) {
	float x2 = x * x;
	return sign(x) * sqrt(1.0 - exp(-x2 * (1.2732395 + 0.147 * x2) / (1.0 + 0.147 * x2)));
}

// The lit air between the eye and a surface dist metres off along dir (world space, unit).
vec3 apply_lit_air(vec3 rgb, vec3 eye, vec3 dir, float dist) {
	float r = max(air_at.w, 0.001);
	vec3 to_centre = air_at.xyz - eye;
	float nearest = dot(to_centre, dir);
	float off2 = max(dot(to_centre, to_centre) - nearest * nearest, 0.0);
	float metres = HALF_ROOT_PI * r * (erf_near((dist - nearest) / r) + erf_near(nearest / r)) * exp(-off2 / (r * r));
	float amount = min(1.0 - exp(-air_gain * metres), air_most) * step(0.01, air_at.w);
	return mix(rgb, air_rgb, amount);
}

// The mist over a surface at world height world_y, dist metres from the eye.
vec3 apply_mist(vec3 rgb, float world_y, float dist) {
	float low = smoothstep(0.0, mist_depth, mist_top - world_y);
	return mix(rgb, haze_far_rgb, mist_most * low * (1.0 - exp(-dist / mist_reach)));
}

// All the airs at once. view_pos is the surface in view space, inv_view the camera's transform.
vec3 apply_air(vec3 rgb, vec3 view_pos, mat4 inv_view) {
	float dist = length(view_pos);
	vec3 dir = mat3(inv_view) * (view_pos / max(dist, 0.0001));
	float world_y = (inv_view * vec4(view_pos, 1.0)).y;
	return apply_lit_air(apply_haze(apply_mist(rgb, world_y, dist), dist), inv_view[3].xyz, dir, dist);
}
