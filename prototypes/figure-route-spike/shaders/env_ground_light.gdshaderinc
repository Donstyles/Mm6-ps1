// PROTOTYPE - NOT FOR PRODUCTION
// Copied unchanged from prototypes/joined-look-spike/shaders/ for the figure route spike's second pass.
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
instance uniform vec3 haze_colour = vec3(0.62, 0.66, 0.70);
#else
global uniform vec3 haze_colour;
#endif
global uniform float haze_far;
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

const float BAKE_RANGE = 2.0;

// CHOICE: the record names env_haze.gdshaderinc but does not give it; the look test's linear haze.
float haze_share(vec3 view_pos) {
	return clamp(length(view_pos) / haze_far, 0.0, 1.0);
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
	vec3 hazed = mix(lit, haze_colour, h);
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
		DIFFUSE_LIGHT += v_base + v_lit * mix(vec3(1.0), shadow_keep, cut)
				* mix(vec3(1.0), shadow_keep, v_patch);
	} else {                                       // a dynamic light (Decision 4)
#ifdef SOFT_FACING
		float facing = 1.0;                        // a soft card: lit as a volume, from any side
#else
		float facing = max(dot(NORMAL, LIGHT), 0.0);
#endif
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * facing * dyn_gain * v_tex;
	}
}
