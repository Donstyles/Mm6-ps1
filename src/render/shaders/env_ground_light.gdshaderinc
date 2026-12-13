// Draws: nothing by itself. The shared light of every grounded surface: the sun's split of the colour,
// the share a dynamic light lights, and `light()` with both branches (ADR-0002 Decision 7; the dynamic
// branch is story 017's, the sun's is story 015's).
// Texture reads: none. Cost: a few ALU. Used by: every grounded shader (world surfaces, blend,
// cut-out, movers), after `screen.gdshaderinc` (needs engine_light()).
// Target: Compatibility; compiles under Mobile and Forward+.
//
// A grounded shader that takes the sun's call (spatial_env_baked and its kin) writes in vertex()
// `v_sun = CUSTOM0.r;` (the bake's `s`), and in fragment() works out its colour with
// ground_prepare_sun(), then writes `v_tex = vt; v_lit = vl; v_base = vb;` (a function may not write a
// varying) and `ALBEDO = to_screen(albedo);`. One that takes dynamic lights only (story 017's
// fixtures) uses ground_prepare() and writes `v_tex`. It declares
// `render_mode ambient_light_disabled, specular_disabled;` and never per-vertex lighting (the engine
// skips light() then).
//
// A dynamic light adds its light to the colour UNDER the haze, never to the haze: v_tex is the
// texture's share before the haze, (1 - h) of it, over what ALBEDO already is.
//
// The sun's branch lays a mover's shadow only on the lit share v_lit, scaled by v_sun (`s`, the
// baked share of sun), so the shadow falls only where the bake found sun and the haze share v_base is
// never darkened. With nothing casting (ATTENUATION 1) the branch adds exactly 1 and the surface draws
// the plain picture. Never darker than `shadow_keep` of the light. Story 018 adds the patch and the
// skirt: until then the patch factor is 1 and the skirt term 0, so they are not written here.

// The place's shadow tone, a share of light per channel: a global the bridge writes from the place's
// manifest (RenderBridge, `shadow_keep`; never typed into a scene or knob).
global uniform vec3 shadow_keep;

// What the dynamic lights are multiplied by before they are added: fixed at 1.0 (ADR-0002 Key
// Interfaces), so light_energy is the share of full sunlight at 1 m.
const float DYN_GAIN = 1.0;
// The darkest albedo, so a black surface can still be lit (v_tex divides by it).
const float DARKEST = 0.004;

// What the shader hands light(): the texture's share of a dynamic light before the haze (v_tex), the
// baked share of sun (v_sun, `s`, from CUSTOM0.r in vertex()) and the sun's split of the colour into
// the share its shadow may darken (v_lit, haze taken off) and the share nothing touches (v_base).
varying vec3 v_tex;
varying float v_sun;
varying vec3 v_lit;
varying vec3 v_base;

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

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		// The sun: the shadow (1 - ATTENUATION, the engine's own) cuts only where the bake found sun,
		// and only the lit share, down to shadow_keep. Nothing casting adds exactly 1.
		float cut = v_sun * (1.0 - ATTENUATION);
		DIFFUSE_LIGHT += v_base + v_lit * mix(vec3(1.0), shadow_keep, cut);
	} else {
		// Facing the light: a surface turned away takes none.
		float facing = max(dot(NORMAL, LIGHT), 0.0);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * facing * DYN_GAIN * v_tex;
	}
}
