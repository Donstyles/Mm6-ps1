// PROTOTYPE - NOT FOR PRODUCTION
// env_ground_light: the production include as ADR-0002 Decision 7 writes it (the record's light()
// snippet, its "The shade patch", "The skirt" and "The list" paragraphs, and Key Interfaces'
// 16 by 4 `mover_feet`). Built from the joined-look spike's include (itself the record's first
// snippet written as code) with the later changes the record made:
//   - the patch also darkens a dynamic light's share (`* patch` in the else branch; ADR-0014
//     Decision 9);
//   - the skirt, `cut = max(v_sun * (1 - ATTENUATION), v_sun * v_skirt)`, read from rows 2 and 3
//     of `mover_feet`, its ellipse full inside 0.3 and gone at 1 (ADR-0014 Decision 8);
//   - `mover_feet` is 16 by 4 (rows 0, 1 the patch; rows 2, 3 the skirt) and `skirt_on` a global;
//   - `shadow_keep` is a global shader value (Decision 7: set by RenderBridge from the manifest);
//   - h and the haze colour come from env_haze (Decision 7's "from env_haze"; Decision 9).
// Kit version 2 (2026-12-13): the haze was a linear stand-in and shadow_keep a material uniform in
// version 1; both now follow the record.
//
// Switches:
//   #define NO_PATCH before the include: no patch and no skirt (movers, lit cards).
//   #define SOFT_FACING: a dynamic light lights the surface whatever way it faces (fight cards).
//   #define FIXTURE_NO_SHARE: Criterion 25's fixture (i), the patch without its (1 - s) factor,
//           which takes a sunlit point past the shadow tone (shadow times patch). Must fail.
//   #define FIXTURE_TORCH_PATCH_TWICE: Criterion 25's fixture (2), the patch applied twice to a
//           dynamic light's call, so that pass keeps shadow_keep squared. Must fail.
//   #define FIXTURE_NO_TORCH_PATCH: information, the patch left out of a dynamic light's call
//           while the sun's call keeps it (cannot fail Criterion 25; Criterion 16 (b) catches it).
// Cost: up to 2 x mover_count texelFetch reads for the patch where s < 1, 2 x mover_count more
// for the skirt where s > 0 (64 at 16 movers). Compatibility first.

#include "res://shaders/env_haze.gdshaderinc"

global uniform vec3 shadow_keep;
uniform float dyn_gain = 1.0;

#ifndef NO_PATCH
global uniform sampler2D mover_feet : filter_nearest;
global uniform int mover_count;
global uniform float patch_on;
global uniform float skirt_on;
global uniform float patch_reach_h;
#endif

varying float v_sun;
varying vec3 v_lit;
varying vec3 v_base;
varying vec3 v_tex;
varying float v_patch;
varying float v_skirt;
varying vec3 v_world;

const float BAKE_RANGE = 2.0;
const float SKIRT_INNER = 0.3;   // ADR-0014 Decision 8: full inside 0.3, gone at 1

#ifndef NO_PATCH
// Decision 7, "The shade patch": soft ellipse along the facing, faded by height, faces looking up.
float patch_cover(vec3 p, vec3 n) {
	float cover = 0.0;
	for (int i = 0; i < 16; i++) {
		if (i >= mover_count) {
			break;
		}
		vec4 a = texelFetch(mover_feet, ivec2(i, 0), 0);
		vec4 b = texelFetch(mover_feet, ivec2(i, 1), 0);
		vec2 d = p.xz - a.xz;
		float u = dot(d, b.xy) / a.w;
		float v = dot(d, vec2(-b.y, b.x)) / b.z;
		float k = 1.0 - smoothstep(0.3, 1.0, length(vec2(u, v)));
		k *= 1.0 - smoothstep(0.05, patch_reach_h, abs(p.y - a.y));
		cover = max(cover, k * b.w);
	}
	return cover * smoothstep(0.5, 0.9, n.y);
}

// ADR-0014 Decision 8, "The skirt": the strongest over the listed figures of the skirt's ellipse
// x height(|dy|) x skirt strength. Row 2: centre x, y, z, strength; row 3: axis x, z, half along,
// half across.
float skirt_cover(vec3 p) {
	float cover = 0.0;
	for (int i = 0; i < 16; i++) {
		if (i >= mover_count) {
			break;
		}
		vec4 c = texelFetch(mover_feet, ivec2(i, 2), 0);
		vec4 ax = texelFetch(mover_feet, ivec2(i, 3), 0);
		vec2 d = p.xz - c.xz;
		float u = dot(d, ax.xy) / ax.z;
		float v = dot(d, vec2(-ax.y, ax.x)) / ax.w;
		float k = 1.0 - smoothstep(SKIRT_INNER, 1.0, length(vec2(u, v)));
		k *= 1.0 - smoothstep(0.05, patch_reach_h, abs(p.y - c.y));
		cover = max(cover, k * c.w);
	}
	return cover;
}
#endif

// The record's fragment() lines, word for word where they compile.
// tex: texture (display value); bake: vertex colour; view_pos: VERTEX (for env_haze);
// sun: v_sun; world: v_world; n_world: world normal.
vec3 ground_prepare(vec3 tex, vec3 bake, vec3 view_pos, float sun, vec3 world, vec3 n_world,
		out vec3 vl, out vec3 vb, out vec3 vt, out float vp, out float vs) {
	float h = haze_share(view_pos);
	vec3 lit = min(tex * bake * BAKE_RANGE, 1.0);
	vec3 hazed = mix(lit, haze_tone(view_pos), h);
	vec3 albedo = max(hazed, 0.004);
	vl = to_light(lit) * (1.0 - h) / to_light(albedo);         // the record's snippet
	vb = 1.0 - vl;
	vt = engine_light(tex) * (1.0 - h) / engine_light(albedo);
	vp = 0.0;
	vs = 0.0;
#ifndef NO_PATCH
	// patch_on 0 reads nothing; the patch loop runs only where s < 1 (its (1 - s) is 0 at s 1).
	if (patch_on > 0.0 && sun < 1.0) {
#ifdef FIXTURE_NO_SHARE
		vp = patch_on * patch_cover(world, n_world);
#else
		vp = patch_on * patch_cover(world, n_world) * (1.0 - sun);
#endif
	}
#ifdef FIXTURE_NO_SHARE
	if (patch_on > 0.0 && sun >= 1.0) {
		vp = patch_on * patch_cover(world, n_world);
	}
#endif
	// "0 where v_sun is 0 or skirt_on is 0": the loop runs only where s is above 0.
	if (skirt_on > 0.0 && sun > 0.0) {
		vs = skirt_on * skirt_cover(world);
	}
#endif
	return albedo;
}

void light() {
	vec3 patch = mix(vec3(1.0), shadow_keep, v_patch);
	if (LIGHT_IS_DIRECTIONAL) {                    // the place's sun
		float cut = max(v_sun * (1.0 - ATTENUATION), v_sun * v_skirt);
		DIFFUSE_LIGHT += v_base + v_lit * mix(vec3(1.0), shadow_keep, cut) * patch;
	} else {                                       // a dynamic light (Decision 4)
#ifdef SOFT_FACING
		float facing = 1.0;                        // a soft card: lit as a volume, from any side
#else
		float facing = max(dot(NORMAL, LIGHT), 0.0);
#endif
#if defined(FIXTURE_NO_TORCH_PATCH)
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * facing * dyn_gain * v_tex;
#elif defined(FIXTURE_TORCH_PATCH_TWICE)
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * facing * dyn_gain * v_tex * patch * patch;
#else
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * facing * dyn_gain * v_tex * patch;
#endif
	}
}
