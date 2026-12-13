// Draws: a see-through fight card (ADR-0002 Decisions 5 and 10, ruling R79): dust, smoke, spray. A
// flat quad the shader turns to face the eye, laid over what is behind it by plain blending. Unlike
// the other blended surfaces it is lit: it sits in the place's light and takes the torch, through the
// shared light() of env_ground_light.gdshaderinc with its baked light handed in as an instance
// uniform, `s` 0 (v_sun) and no patch (NO_PATCH). A dynamic light lights it as if it faced the eye,
// which suits a soft mass of smoke. In the haze its colour is mixed toward the card's haze colour
// and its see-through value is kept (Decision 10). Every card shares RenderPriorities.FIGHT_CARD,
// so the engine sorts it back to front with the added cards. It does not animate itself.
// The instance uniforms (3 of the 16 a shader allows): `baked_light` (read as light x 2, like the
// bake's vertex colour: 0.5 is no change), `haze_colour` (env_haze), `fade` (0 to 1).
// Texture reads: one. Cost: about 40 ALU for the haze and the split, and the light loop on its pixels.
// Used by: dust, smoke, spray of combat presentation. Target: Compatibility; compiles under Mobile and
// Forward+. Mesh: a unit quad centred on its origin (QuadMesh); the node's scale is its size in metres.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, skip_vertex_transform, ambient_light_disabled, specular_disabled;

#define HAZE_FROM_INSTANCE
#define NO_PATCH
#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"
#include "res://src/render/shaders/env_ground_light.gdshaderinc"

// The card's colour and its see-through value in alpha, display values: no colour hint (Decision 3).
uniform sampler2D card_tex : filter_linear_mipmap, repeat_disable, hint_default_white;
// The place's light at the card, handed in per card (the struck figure's shown light, or one ground
// lookup: ADR-0014), read as light x 2.
instance uniform vec3 baked_light = vec3(0.5);
// The card's fade, 0 (gone) to 1 (full), set on each instance (ADR-0002 Decision 10).
instance uniform float fade : hint_range(0.0, 1.0) = 1.0;

// The way a card faces, in view space: toward the eye.
const vec3 TO_EYE = vec3(0.0, 0.0, 1.0);

void vertex() {
	// To view space by hand, out along the eye's own right and up.
	vec3 centre = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	VERTEX = centre + vec3(VERTEX.xy * size, 0.0);
	NORMAL = TO_EYE;
	// A card takes no share of the sun's shadow: s is 0.
	v_sun = 0.0;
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
