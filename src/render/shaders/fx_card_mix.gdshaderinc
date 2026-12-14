// The body of the see-through fight card (stories 022 and 023), written once and compiled in two forms
// by the two shaders that include it (story 024): spatial_fx_card_mix.gdshader, with `baked_light`,
// `haze_colour` and `fade` instance uniforms on the kind's one shared material, and
// spatial_fx_card_mix_own.gdshader, the same three as ordinary uniforms on a card's own duplicated
// material (HAZE_FROM_UNIFORM). The including shader writes shader_type and render_mode and defines
// HAZE_FROM_INSTANCE or HAZE_FROM_UNIFORM, and NO_PATCH, before the include.
// Texture reads: one. Used by: those two shaders only. Target: Compatibility.

#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"
#include "res://src/render/shaders/env_ground_light.gdshaderinc"

// The card's colour and its see-through value in alpha, display values: no colour hint (Decision 3).
uniform sampler2D card_tex : filter_linear_mipmap, repeat_disable, hint_default_white;
// The place's light at the card, handed in per card (the struck figure's shown light, or one ground
// lookup: ADR-0014), read as light x 2.
#ifdef HAZE_FROM_INSTANCE
instance uniform vec3 baked_light = vec3(0.5);
#else
uniform vec3 baked_light = vec3(0.5);
#endif
// The card's fade, 0 (gone) to 1 (full): an instance uniform on the kind's one shared material
// (ADR-0002 Decision 10), or, past `instance_uniform_max`, an ordinary uniform on the card's own
// duplicated material (Decision 7).
#ifdef HAZE_FROM_INSTANCE
instance uniform float fade : hint_range(0.0, 1.0) = 1.0;
#else
uniform float fade : hint_range(0.0, 1.0) = 1.0;
#endif

// The way a card faces, in view space: toward the eye.
const vec3 TO_EYE = vec3(0.0, 0.0, 1.0);

void vertex() {
	// To view space by hand, out along the eye's own right and up.
	vec3 centre = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	VERTEX = centre + vec3(VERTEX.xy * size, 0.0);
	NORMAL = TO_EYE;
	// A card takes no share of the sun's shadow: s is 0.
	GROUND_NO_SUN;
}

void fragment() {
	vec4 texel = texture(card_tex, UV);
	float h = haze_amount(length(VERTEX));
	vec3 vt;
	vec3 vl;
	vec3 vb;
	vec3 albedo = ground_prepare_sun(texel.rgb, baked_light, haze_room_rgb(), h, vt, vl, vb);
	v_tex = vt;
	v_lit = vl;
	v_base = vb;
	// No patch and no skirt on a card (NO_PATCH): light() reads both, so both are written.
	v_patch = 0.0;
	v_skirt = 0.0;
	ALBEDO = to_screen(albedo);
	ALPHA = texel.a * fade;
}
