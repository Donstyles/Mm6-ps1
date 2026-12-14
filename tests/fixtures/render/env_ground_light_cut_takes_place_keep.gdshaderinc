// TEST FIXTURE, never in the game (place pipeline story 079, ADR-0002 Validation 25 fixture (3)):
// a copy of src/render/shaders/env_ground_light.gdshaderinc with ONE planted fault: the sun's cut
// takes the place's shadow_keep in place of the corner's own sun_keep (story 008's rule), so on ground
// whose sun_keep is lighter than shadow_keep a mover's full shadow at s 1 falls past the corner's own
// line. tests/picture/render_shadow_tone_bound_picture.gd must see it fail the sun line at s 1 on the
// lighter frame. Keep the rest in step with the production include.

// Draws: nothing by itself. The shared light of every grounded surface: the sun's split of the colour,
// the share a dynamic light lights, and `light()` with both branches (ADR-0002 Decision 7; the dynamic
// branch is story 017's, the sun's is story 015's).
// Texture reads: none. Cost: a few ALU. Used by: every grounded shader (world surfaces, blend,
// cut-out, movers), after `screen.gdshaderinc` (needs engine_light()).
// Target: Compatibility; compiles under Mobile and Forward+.
//
// EVERY shader that includes this must write v_patch and v_skirt in fragment() (0.0 if it has none):
// an unwritten varying read by light() draws black.
//
// A grounded shader that takes the sun's call (spatial_env_baked and its kin) writes in vertex()
// `GROUND_SET_SUN(CUSTOM0, CUSTOM1);` (the bake's `s` and the corner's `sun_keep`; one that takes no
// share of sun writes `GROUND_NO_SUN;`), and in fragment() works out its colour with
// ground_prepare_sun(), then writes `v_tex = vt; v_lit = vl; v_base = vb;` (a function may not write a
// varying) and `ALBEDO = to_screen(albedo);`. One that takes dynamic lights only (story 017's
// fixtures) uses ground_prepare() and writes `v_tex`. It declares
// `render_mode ambient_light_disabled, specular_disabled;` and never per-vertex lighting (the engine
// skips light() then).
//
// A dynamic light adds its light to the colour UNDER the haze, never to the haze: v_tex is the
// texture's share before the haze, (1 - h) of it, over what ALBEDO already is.
//
// The sun's branch lays a mover's shadow only on the lit share v_lit, scaled by `s` (v_sun_keep.x, the
// baked share of sun), so the shadow falls only where the bake found sun and the haze share v_base is
// never darkened. With nothing casting (ATTENUATION 1) the branch adds exactly 1 and the surface draws
// the plain picture. The shadow darkens toward the corner's own `sun_keep` (v_sun_keep.yzw, place
// pipeline story 079; ADR-0001 Decision 6 as revised 2026-12-14), so a mover's full shadow takes the
// shadow tone of the ground it falls on; the patch and the dynamic branch keep `shadow_keep`. Never
// darker than the smaller of the two keeps at the point: exactly `sun_keep` at s 1, `shadow_keep` at
// s 0 (ADR-0002 Decision 7).
//
// Story 018: the patch and the skirt, from the 16 by 4 `mover_feet` texture (MoverFeet's row layout:
// row 0 feet x, y, z and the patch's half along; row 1 facing x, z, half across, strength; row 2 the
// skirt's centre x, y, z and strength; row 3 its axis x, z, half along, half across). A grounded
// shader's fragment() calls ground_feet() and writes `v_patch = fp; v_skirt = fk;` (a function may
// not write a varying). The patch is the shade's stand-in for the sun's shadow: it fades in as `s`
// falls (1 - s), the sun's shadow fades out with `s`, so a figure has one or the other at full, never
// both and never neither. Both are applied in light(), never on ALBEDO. A shader that defines NO_PATCH
// before the include (a mover, a see-through card) has neither: ground_feet() is not compiled.

// The place's shadow tone, a share of light per channel: a global the bridge writes from the place's
// manifest (RenderBridge, `shadow_keep`; never typed into a scene or knob). The shade patch's, the
// dynamic branch's, and the sun's for a mesh written without a corner's `sun_keep`.
global uniform vec3 shadow_keep;

// The figures' feet (story 018): the texture MoverFeet writes, how many columns are in use, the two
// switches (floats, 1 or 0) and how far above or below the feet a patch reaches, in metres.
global uniform sampler2D mover_feet : filter_nearest;
global uniform int mover_count;
global uniform float patch_on;
global uniform float skirt_on;
global uniform float patch_reach_h;

// What the dynamic lights are multiplied by before they are added: fixed at 1.0 (ADR-0002 Key
// Interfaces), so light_energy is the share of full sunlight at 1 m.
const float DYN_GAIN = 1.0;
// The darkest albedo, so a black surface can still be lit (v_tex divides by it).
const float DARKEST = 0.004;

// What the shader hands light(): the texture's share of a dynamic light before the haze (v_tex), the
// baked share of sun and the corner's keep (v_sun_keep: x `s`, from CUSTOM0.r; yzw `sun_keep`, from
// CUSTOM1.r; one vec4, so the varying count is what one float for `s` took) and the sun's split of
// the colour into the share its shadow may darken (v_lit, haze taken off) and the share nothing
// touches (v_base).
varying vec3 v_tex;
varying vec4 v_sun_keep;
varying vec3 v_lit;
varying vec3 v_base;
// The shade patch's share of the shadow tone at this pixel (0 to 1) and the skirt's share of the full
// shadow (0 to 1): worked out in fragment() by ground_feet().
varying float v_patch;
varying float v_skirt;

// The corner's `sun_keep` from CUSTOM1.r: three whole numbers of 1/255 steps packed r + 256 g +
// 65536 b in one float (the bake's PlaceSunKeep.pack; exact in float32). 0 means none was written (a
// travelling part, a mesh made without it, a mesh with no CUSTOM1, which reads 0): `shadow_keep`.
// Call it in vertex() only, never per pixel: the keep is interpolated across a triangle as the light
// is. Float custom formats only: under Compatibility on 4.7.2 a byte or half one arrives incomplete.
vec3 ground_unpack_keep(float packed) {
	uint u = uint(packed + 0.5);
	vec3 keep = vec3(float(u & 255u), float((u >> 8u) & 255u), float((u >> 16u) & 255u)) / 255.0;
	return u == 0u ? shadow_keep : keep;
}

// Call from vertex() with CUSTOM0 and CUSTOM1: `s` from the bake's CUSTOM0.r and the corner's keep. A
// macro, since the shading language lets a varying be assigned only in vertex() itself.
#define GROUND_SET_SUN(custom0, custom1) v_sun_keep = vec4((custom0).r, ground_unpack_keep((custom1).r))
// Call from vertex() in a shader that takes no share of sun (`s` 0: a see-through card).
#define GROUND_NO_SUN v_sun_keep = vec4(0.0, shadow_keep)

// tex: the texture (display value). bake: the vertex colour (read as light x 2, so 0.5 is no bake).
// haze_rgb, h: the air's colour here and the share it took (env_haze). Returns the display value to
// hand to to_screen(); vt is what fragment() must copy into v_tex.
vec3 ground_prepare(vec3 tex, vec3 bake, vec3 haze_rgb, float h, out vec3 vt) {
	vec3 lit = min(tex * bake * 2.0, vec3(1.0));
	vec3 albedo = max(mix(lit, haze_rgb, h), vec3(DARKEST));
	// engine_light(), never to_light(): the renderer's own conversion of ALBEDO (ADR-0002 Decision 2).
	vt = engine_light(tex) * (1.0 - h) / engine_light(albedo);
	return albedo;
}

// The same, and the sun's split. vl is the share of the displayed colour the sun's shadow may darken,
// as the light spike measured it, so it keeps to_light() (never engine_light()); vb = 1 - vl is the
// haze, which no shadow touches. fragment() must copy vt, vl and vb into v_tex, v_lit and v_base.
vec3 ground_prepare_sun(vec3 tex, vec3 bake, vec3 haze_rgb, float h, out vec3 vt, out vec3 vl, out vec3 vb) {
	vec3 lit = min(tex * bake * 2.0, vec3(1.0));
	vec3 albedo = max(mix(lit, haze_rgb, h), vec3(DARKEST));
	vt = engine_light(tex) * (1.0 - h) / engine_light(albedo);
	vl = to_light(lit) * (1.0 - h) / to_light(albedo);
	vb = vec3(1.0) - vl;
	return albedo;
}

#ifndef NO_PATCH
// One soft ellipse on the ground (full inside 0.3 of its radius, gone at 1): `d` is the ground offset
// from the centre (x, z), `axis` the unit direction of the long half, then the two half sizes.
float feet_ellipse(vec2 d, vec2 axis, float half_along, float half_across) {
	vec2 q = vec2(dot(d, axis) / max(half_along, 0.001), dot(d, vec2(-axis.y, axis.x)) / max(half_across, 0.001));
	return 1.0 - smoothstep(0.3, 1.0, length(q));
}

// The patch and the skirt at this pixel. `inv_view`, `view_pos` and `view_normal` are INV_VIEW_MATRIX, VERTEX and NORMAL of
// fragment(); `sun` is `s`, v_sun_keep.x. patch: (1 - sun) x the strongest patch x its height share x the up-facing
// share (signed world n.y, so a ceiling takes none). skirt: the strongest skirt x its height share x
// the up-facing share, 0 where sun is 0. Each loop reads nothing when its switch is 0, the patch's when
// sun is 1, the skirt's when sun is 0, and stops at mover_count (at most 16 columns, 2 reads each).
void ground_feet(mat4 inv_view, vec3 view_pos, vec3 view_normal, float sun, out float patch, out float skirt) {
	patch = 0.0;
	skirt = 0.0;
	float up = smoothstep(0.5, 0.9, (inv_view * vec4(view_normal, 0.0)).y);
	if (up <= 0.0 || mover_count <= 0) {
		return;
	}
	vec3 world = (inv_view * vec4(view_pos, 1.0)).xyz;
	float strongest = 0.0;
	if (patch_on > 0.5 && sun < 1.0) {
		for (int i = 0; i < 16; i++) {
			if (i >= mover_count) {
				break;
			}
			vec4 at = texelFetch(mover_feet, ivec2(i, 0), 0);
			vec4 shape = texelFetch(mover_feet, ivec2(i, 1), 0);
			float height = 1.0 - smoothstep(0.05, patch_reach_h, abs(world.y - at.y));
			strongest = max(strongest, shape.w * height * feet_ellipse(world.xz - at.xz, shape.xy, at.w, shape.z));
		}
		patch = (1.0 - sun) * strongest * up;
	}
	strongest = 0.0;
	if (skirt_on > 0.5 && sun > 0.0) {
		for (int i = 0; i < 16; i++) {
			if (i >= mover_count) {
				break;
			}
			vec4 at = texelFetch(mover_feet, ivec2(i, 2), 0);
			vec4 shape = texelFetch(mover_feet, ivec2(i, 3), 0);
			float height = 1.0 - smoothstep(0.05, patch_reach_h, abs(world.y - at.y));
			strongest = max(strongest, at.w * height * feet_ellipse(world.xz - at.xz, shape.xy, shape.z, shape.w));
		}
		skirt = strongest * up;
	}
}
#endif

void light() {
	// The patch darkens the sun's lit share and each dynamic light's share alike: a body keeps the floor
	// under it from the torch as from the bounce.
	vec3 patch = mix(vec3(1.0), shadow_keep, v_patch);
	if (LIGHT_IS_DIRECTIONAL) {
		// The sun: the shadow (1 - ATTENUATION, the engine's own) and the skirt cut only where the bake
		// found sun, and only the lit share, down to the corner's sun_keep. Nothing casting adds exactly 1.
		float cut = max(v_sun_keep.x * (1.0 - ATTENUATION), v_sun_keep.x * v_skirt);
		DIFFUSE_LIGHT += v_base + v_lit * mix(vec3(1.0), shadow_keep, cut) * patch;  // PLANTED: the place's keep, not the corner's
	} else {
		// Facing the light: a surface turned away takes none.
		float facing = max(dot(NORMAL, LIGHT), 0.0);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * facing * DYN_GAIN * v_tex * patch;
	}
}
