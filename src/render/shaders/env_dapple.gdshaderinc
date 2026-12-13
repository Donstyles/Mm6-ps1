// Draws: nothing by itself. The sun flecks: the small soft spots of sun that fall through whole
// leaves onto the ground, a trunk, a card or a spray under them (the art bible's "How a wood is lit";
// after the look test's env_dapple, written fresh with the global names the render bridge adds).
// Texture reads: three (the pattern, at two sizes for the spots and once for the gaps).
// Cost: about 25 ALU. Used by: every grounded shader (spatial_env_baked, spatial_env_blend,
// spatial_env_cutout, spatial_env_sprite), before env_ground_light.gdshaderinc.
// Target: Compatibility; compiles under Mobile and Forward+. Values are display values.
//
// The bake writes, in the vertex colour's alpha, how much of a surface's sun is held back by leaves
// (ADR-0002 Key Interfaces; ADR-0001: the weight of the sun flecks): 0 in open sun and in a wall's
// shadow, so a surface there draws exactly as without this file. The flecks are light, added to the
// bake's light, so they go into `lit` like the bake does and a mover's shadow and the shade patch
// darken them as they darken the bake, never past shadow_keep. A shader hands
// `dapple_bake(COLOR.rgb, COLOR.a, v_dapple_at)` to ground_prepare_sun() in place of `COLOR.rgb`.
//
// The pattern is read in the plane that faces the sun, so one shaft of light runs unbroken from the
// ground up a trunk, round on the ground and drawn long up the trunk. It never moves: the flecks are
// world light, and nothing here reads a clock. Where it is read is set in vertex() with
// `DAPPLE_SET_AT(world position);` (a macro: a function may not write a varying). A spray sets it at
// its centre plus its corner's own offset, so its flecks turn with it and never slide across it.
//
// Two global values the render bridge adds (RenderBridge, story 021):
//   dapple_pattern  the fixed pattern (DapplePattern): red the soft spots, green the slow noise
//                   that says where leaves leave no gap at all. No mipmaps: averaged out, the flecks
//                   on a far road would fade to nothing.
//   sun_toward      the way to the place's sun, written when the sun is handed.

global uniform sampler2D dapple_pattern : filter_linear, repeat_enable;
global uniform vec3 sun_toward;

group_uniforms dapple;
// The light a fleck adds, as a display value on the bake's scale (light x 2): a little dimmer and less
// orange than a pool of plain sun (the look test's value; the art-director judges it).
uniform vec3 dapple_rgb = vec3(0.9, 0.74, 0.48);
// Metres one repeat of the pattern covers: the spots, the spots again smaller and turned a quarter
// round, and the slow noise.
uniform vec3 dapple_metres = vec3(7.0, 4.3, 31.0);
// Slow-noise values between which the flecks come in: below the first there are none.
uniform vec2 dapple_cut = vec2(0.3, 0.52);
group_uniforms;

// Where on the pattern a fragment reads, in metres across the plane that faces the sun.
varying vec2 v_dapple_at;

// Call from vertex() with the world position (or a spray's centre plus its offset).
#define DAPPLE_SET_AT(world) v_dapple_at = dapple_plane(world)

// The way up, and a way across to use when the sun stands straight overhead.
const vec3 DAPPLE_UP = vec3(0.0, 1.0, 0.0);
const vec3 DAPPLE_ACROSS = vec3(1.0, 0.0, 0.0);
// The pattern's offsets for its second and third reads, so the three never line up.
const vec2 DAPPLE_SPECK_SHIFT = vec2(0.2, 0.6);
const vec2 DAPPLE_GAP_SHIFT = vec2(0.37, 0.11);
// The smaller spots' share of a full spot.
const float DAPPLE_SPECK_GAIN = 0.85;

// A world position flattened onto the plane that faces the sun.
vec2 dapple_plane(vec3 world) {
	vec3 to_sun = normalize(sun_toward);
	vec3 across = cross(to_sun, DAPPLE_UP);
	across = length(across) > 0.001 ? normalize(across) : DAPPLE_ACROSS;
	return vec2(dot(world, across), dot(world, cross(across, to_sun)));
}

// The light the flecks add at `at`, a display value on the bake's scale; `weight` is the bake's alpha.
vec3 dapple_light(vec2 at, float weight) {
	float spots = texture(dapple_pattern, at / dapple_metres.x).r;
	float specks = texture(dapple_pattern, vec2(at.y, -at.x) / dapple_metres.y + DAPPLE_SPECK_SHIFT).r * DAPPLE_SPECK_GAIN;
	float gaps = smoothstep(dapple_cut.x, dapple_cut.y, texture(dapple_pattern, at.yx / dapple_metres.z + DAPPLE_GAP_SHIFT).g);
	return dapple_rgb * (max(spots, specks) * gaps * weight);
}

// The bake with the flecks in it, for ground_prepare_sun()'s `bake` (read there as light x 2, so the
// flecks' light is halved here): tex x (bake x 2 + flecks), as the look test drew it.
vec3 dapple_bake(vec3 bake, float weight, vec2 at) {
	return bake + 0.5 * dapple_light(at, weight);
}
