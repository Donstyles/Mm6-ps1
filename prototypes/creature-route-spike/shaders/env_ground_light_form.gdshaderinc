// PROTOTYPE - NOT FOR PRODUCTION
// Copied unchanged from prototypes/owners-look-spike/shaders/ for the creature route spike (this line added).
// Copied unchanged from prototypes/adr-probes/adr-0014/spike/shaders/ (the fifth pass's include plus probe P2's skirt, ADR-0014 Decision 8) for the owner's look (this line added). Second pass: the haze is now env_haze's, see haze_share() and haze_tone_by_room().
// THIRD PASS: a copy of env_ground_light.gdshaderinc (itself the joined spike's, unchanged) with
// one addition, marked "FORM", compiled in only by `#define MOVER_FORM`: a soft form term on a
// mover. Every other line is the joined spike's. Without MOVER_FORM the two files draw the same.
// FOURTH PASS: `form_depth` (how far toward shadow_keep the form's shade side may go), and
// `#define PATCH_DYN` (a ground shader's option): the shade patch also takes its share of the
// light a dynamic light adds, so the foot patch shows under the party's light.
// env_ground_light: ADR-0002 Decision 7's shared include, built as the record writes it (second
// form, 2026-12-12): the varyings, the shared fragment() work (results in out arguments, since a
// function may not write a varying), the shade patch and the light() function, joined in one
// file. Where the record is silent or ambiguous the choice made here is marked "CHOICE".
//
// Spike switches (not production):
//   vlit_engine  false: v_lit uses to_light() as the record's snippet writes it;
//                true:  v_lit uses engine_light() as the record's Implementation Guidelines ask.
//   #define NO_PATCH before the include: the shader has no patch (the mover, A6).
//   #define VERTEX_HAZE: haze_colour comes per vertex from CUSTOM0.gba (M5 fallback).
//   #define ROOM_HAZE: haze_colour is an instance uniform (M5) instead of a global.
//   #define SOFT_FACING: a dynamic light lights the surface whatever way it faces (fight cards).
// Cost: up to 2 x mover_count texelFetch reads a pixel for the patch (32 at 16 movers).

uniform vec3 shadow_keep = vec3(0.30, 0.32, 0.36);   // CHOICE: a material uniform; the record says "from the manifest"
uniform float dyn_gain = 1.0;
uniform bool vlit_engine = false;

#if defined(VERTEX_HAZE)
// M5 fallback: the bake writes the haze colour per vertex into CUSTOM0.gba (a gradient across a
// room boundary); vertex() copies it into v_haze.
varying vec3 v_haze;
#define haze_colour v_haze
#elif defined(ROOM_HAZE)
// ADR-0002 third form: the haze colour belongs to the surface's room (written by the bake, or set
// by the game on movers and cards from room_at()); the distance figures stay global.
instance uniform vec3 haze_colour = vec3(0.690, 0.715, 0.655);   // second pass: the day room = haze_near_rgb
#else
global uniform vec3 haze_colour;
#endif
#include "res://shaders/env_haze.gdshaderinc"
#ifndef NO_PATCH
global uniform sampler2D mover_feet : filter_nearest;
global uniform int mover_count;
global uniform float patch_on;
global uniform float patch_reach_h;
#endif

varying float v_sun;
varying vec3 v_lit;
varying vec3 v_base;
varying vec3 v_tex;
varying float v_patch;
varying vec3 v_world;
// PROBE-0014 P2: a soft skirt round a mover's sun shadow, an ellipse on the ground laid along the
// sun from the mover's projected body, deepening the rim only where the bake found sun.
global uniform vec4 skirt_c;      // xyz: centre on the ground; w: strength (0 off)
global uniform vec4 skirt_ax;     // xy: unit axis along the shadow (x, z); z: half along; w: half across
global uniform float skirt_inner; // full inside this share of the ellipse
varying float v_skirt;
float skirt_k(vec3 p) {
	vec2 d = p.xz - skirt_c.xz;
	float u = dot(d, skirt_ax.xy) / skirt_ax.z;
	float v = dot(d, vec2(-skirt_ax.y, skirt_ax.x)) / skirt_ax.w;
	float k = 1.0 - smoothstep(skirt_inner, 1.0, length(vec2(u, v)));
	k *= 1.0 - smoothstep(0.05, 0.5, abs(p.y - skirt_c.y));
	return k * skirt_c.w;
}

#ifdef MOVER_FORM
// FORM (third pass). The mover's share of the place's light (v_lit, the share the ground's
// shadow darkens) is scaled by a soft form term; the haze share v_base is never touched, so the
// form fades with the haze as the shadow does. Ways, by form_mode:
//   0 flat: no form (the record's char_mover, pass 2)
//   1 A: wrapped diffuse from the sun's own direction (LIGHT in the sun's call, so the
//        direction needs no new value), scaled by the place's sun share at the feet, sun_share
//   2 B: a fixed soft term from above (the world normal's height), the same in every place
//   3 A where the sun reaches, B where it does not: mix(B, A, sun_share)
// The shade side never falls below form_floor: shadow_keep for A (the place's shadow tone: in
// sun the shade side falls as far as ground under a mover's shadow), form_floor_cover for B.
uniform int form_mode = 0;
uniform float form_wrap = 0.5;             // A: 0 = Lambert, 1 = half-Lambert's full wrap
uniform vec3 form_floor_cover = vec3(0.55); // B: what the underside keeps of the place's light
instance uniform float sun_share = 1.0;    // A and 3: the bake's s under the feet, set by the game
uniform int dyn_wrap = 0;                  // FORM: 1 wraps a dynamic light's facing like A's
// OWNER'S LOOK, second pass: the wrap dyn_wrap uses. It was form_wrap, which is 0 as decided, so
// dyn_wrap 1 changed nothing (measured: the same picture to the last value); 0.5 is this file's
// own form_wrap default. Used only by the art director's variants v3 and v4.
uniform float dyn_wrap_by = 0.5;
uniform float form_depth = 1.0;            // FORM, fourth pass: 1 = floor at shadow_keep
varying float v_up;                        // world normal's height, written in fragment()

vec3 form_term(vec3 n_view, vec3 l_view) {
	float w = clamp((dot(n_view, l_view) + form_wrap) / (1.0 + form_wrap), 0.0, 1.0);
	vec3 a = mix(mix(vec3(1.0), shadow_keep, form_depth), vec3(1.0), w);
	vec3 b = mix(form_floor_cover, vec3(1.0), 0.5 + 0.5 * v_up);
	if (form_mode == 1) {
		return mix(vec3(1.0), a, sun_share);
	} else if (form_mode == 2) {
		return b;
	} else if (form_mode == 3) {
		return mix(b, a, sun_share);
	}
	return vec3(1.0);
}
#endif

const float BAKE_RANGE = 2.0;

// OWNER'S LOOK, second pass: the haze is the look test's env_haze (ADR-0002 Decision 9; its
// author confirmed on 2026-12-13 that the look test's haze is not linear, so the line this
// replaced, "CHOICE: ... the look test's linear haze", was wrong). The share is env_haze's
// amount, min(1 - exp(-(d / haze_reach)^haze_curve), haze_most), with its day figures.
float haze_share(vec3 view_pos) {
	return min(1.0 - exp(-pow(length(view_pos) / haze_reach, haze_curve)), haze_most);
}

// The dark room's haze colour (ADR-0002 Decision 7's measured colour), as main.gd's HAZE_DARK.
const vec3 HAZE_DARK_RGB = vec3(0.03, 0.03, 0.035);

// OWNER'S LOOK, second pass: the haze colour by room. The room colour handed in (per vertex or per
// instance) is the dark colour faded toward haze_near_rgb by Decision 7's 4 m opening fade; its
// share of day is read back from it, and the day's part takes env_haze's tone (near to far over
// haze_tone_span) at the surface's distance. The distance is found from the share h (the share
// rises with distance until haze_most, past which the tone is at its far colour anyway).
vec3 haze_tone_by_room(float h) {
	vec3 span = haze_near_rgb - HAZE_DARK_RGB;
	float day = clamp(dot(haze_colour - HAZE_DARK_RGB, span) / dot(span, span), 0.0, 1.0);
	float d = h >= haze_most - 1e-4 ? haze_tone_span.y : haze_reach * pow(-log(max(1.0 - h, 1e-6)), 1.0 / haze_curve);
	vec3 tone = mix(haze_near_rgb, haze_far_rgb, smoothstep(haze_tone_span.x, haze_tone_span.y, d));
	return mix(HAZE_DARK_RGB, tone, day);
}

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
	// CHOICE: n.y as the record writes it (the shadow spike used abs(n), which also darkens ceilings).
	return cover * smoothstep(0.5, 0.9, n.y);
}
#endif

// The record's fragment() lines, word for word where they compile.
// tex: texture (display value); bake: vertex colour; h: haze share; n_world: world normal.
vec3 ground_prepare(vec3 tex, vec3 bake, float h, float sun, vec3 world, vec3 n_world,
		out vec3 vl, out vec3 vb, out vec3 vt, out float vp) {
	vec3 lit = min(tex * bake * 2.0, 1.0);
	vec3 hazed = mix(lit, haze_tone_by_room(h), h);
	vec3 albedo = max(hazed, 0.004);
	if (vlit_engine) {
		vl = engine_light(lit) * (1.0 - h) / engine_light(albedo);
	} else {
		vl = to_light(lit) * (1.0 - h) / to_light(albedo);         // the snippet, l.345
	}
	vb = 1.0 - vl;
	vt = engine_light(tex) * (1.0 - h) / engine_light(albedo);
#ifndef NO_PATCH
	// "times the mover's strength and (1 - s)"; the haze term is left out (record, l.405).
	vp = patch_on * patch_cover(world, n_world) * (1.0 - sun);
#else
	vp = 0.0;
#endif
	return albedo;
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {                    // the place's sun
		float cut = v_sun * (1.0 - ATTENUATION);
#ifdef SKIRT
		cut = max(cut, v_sun * v_skirt);
#endif
#ifdef MOVER_FORM
#ifdef TAKE_SHADOW
		DIFFUSE_LIGHT += v_base + v_lit * form_term(NORMAL, LIGHT) * mix(vec3(1.0), shadow_keep, 1.0 - ATTENUATION);   // PROBE P6
#else
		DIFFUSE_LIGHT += v_base + v_lit * form_term(NORMAL, LIGHT);   // FORM (v_sun is 0: no cut, no patch)
#endif
#else
		DIFFUSE_LIGHT += v_base + v_lit * mix(vec3(1.0), shadow_keep, cut)
				* mix(vec3(1.0), shadow_keep, v_patch);
#endif
	} else {                                       // a dynamic light (Decision 4)
#ifdef SOFT_FACING
		float facing = 1.0;                        // a soft card: lit as a volume, from any side
#else
		float facing = max(dot(NORMAL, LIGHT), 0.0);
#endif
#ifdef MOVER_FORM
		if (dyn_wrap == 1) {
			facing = clamp((dot(NORMAL, LIGHT) + dyn_wrap_by) / (1.0 + dyn_wrap_by), 0.0, 1.0);   // FORM
		}
#endif
#ifdef PATCH_DYN
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * facing * dyn_gain * v_tex
				* mix(vec3(1.0), shadow_keep, v_patch);                 // PATCH_DYN (fourth pass)
#else
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * facing * dyn_gain * v_tex;
#endif
	}
}
