// The body of the added fight card (story 022), written once and compiled in two forms by the two
// shaders that include it (story 024): spatial_fx_card_add.gdshader, `fade` an instance uniform on the
// kind's one shared material, and spatial_fx_card_add_own.gdshader, `fade` an ordinary uniform on a
// card's own duplicated material. The own form's haze is the same: the card has no haze colour.
// Texture reads: one. Used by: those two shaders only. Target: Compatibility.
// The including shader writes shader_type and render_mode, and defines CARD_FADE_FROM_INSTANCE (or not).

#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"

// The card's shape, a display value with its strength in alpha: no colour hint (ADR-0002 Decision 3).
uniform sampler2D card_tex : filter_linear_mipmap, repeat_disable, hint_default_white;
// The card's colour, multiplied into the texture.
uniform vec3 tint = vec3(1.0);
// The card's fade, 0 (gone) to 1 (full): an instance uniform on the kind's one shared material
// (ADR-0002 Decision 10), or, past `instance_uniform_max`, an ordinary uniform on the card's own
// duplicated material (Decision 7).
#ifdef CARD_FADE_FROM_INSTANCE
instance uniform float fade : hint_range(0.0, 1.0) = 1.0;
#else
uniform float fade : hint_range(0.0, 1.0) = 1.0;
#endif

void vertex() {
	// To view space by hand: the card's centre, then out along the eye's own right and up, so the
	// card faces the eye whatever way the node is turned.
	vec3 centre = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	VERTEX = centre + vec3(VERTEX.xy * size, 0.0);
}

void fragment() {
	vec4 texel = texture(card_tex, UV);
	float h = haze_amount(length(VERTEX));
	// Added light: scaled by its shape's alpha, its fade and the share of it the air lets through.
	ALBEDO = to_screen(texel.rgb * tint * texel.a * fade) * (1.0 - h);
}
