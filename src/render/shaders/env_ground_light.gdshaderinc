// Draws: nothing by itself. The shared light of every grounded surface: the share a dynamic light
// lights, and `light()`'s dynamic branch (ADR-0002 Decision 7, the non-directional branch; story 017).
// Texture reads: none. Cost: a few ALU. Used by: every grounded shader (world surfaces, blend,
// cut-out, movers), after `screen.gdshaderinc` (needs engine_light()).
// Target: Compatibility; compiles under Mobile and Forward+.
//
// A grounded shader's fragment() works out its colour and v_tex with ground_prepare(), then writes
// `v_tex = vt;` (a function may not write a varying) and `ALBEDO = to_screen(albedo);`. It declares
// `render_mode ambient_light_disabled, specular_disabled;` and never per-vertex lighting (the engine
// skips light() then).
//
// A dynamic light adds its light to the colour UNDER the haze, never to the haze: v_tex is the
// texture's share before the haze, (1 - h) of it, over what ALBEDO already is.
//   Not yet here (story 015): the sun's branch (v_sun, v_lit, v_base, shadow_keep). A sun drawn
//   through this include adds nothing until then. Story 018 adds the patch, now 1.

// What the dynamic lights are multiplied by before they are added: fixed at 1.0 (ADR-0002 Key
// Interfaces), so light_energy is the share of full sunlight at 1 m.
const float DYN_GAIN = 1.0;
// The darkest albedo, so a black surface can still be lit (v_tex divides by it).
const float DARKEST = 0.004;

// What fragment() hands light(): the texture's share of a dynamic light, before the haze.
varying vec3 v_tex;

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

void light() {
	if (!LIGHT_IS_DIRECTIONAL) {
		// Facing the light: a surface turned away takes none.
		float facing = max(dot(NORMAL, LIGHT), 0.0);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * facing * DYN_GAIN * v_tex;
	}
}
