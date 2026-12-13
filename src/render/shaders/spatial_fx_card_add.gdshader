// Draws: a fight card that adds light, plain (ADR-0002 Decisions 5 and 10, ruling R79): fire, sparks,
// magic. A flat quad the shader turns to face the eye, added onto the picture; it takes no light and
// no shadow, it adds light of its own. In the haze it is only scaled by (1 - h), never mixed toward
// the haze colour (Decision 9), so it never greys. Every card shares RenderPriorities.FIGHT_CARD, above
// water, falls, mist and glows, and the engine sorts them back to front by distance, added and
// see-through together (Decision 10). Its fade is an instance uniform on the kind's one shared
// material. It does not animate itself: the game hands each card its fade (story 024).
// Texture reads: one. Cost: about 40 ALU for the haze; one added layer. Used by: fire, sparks, magic
// of combat presentation. Target: Compatibility; compiles under Mobile and Forward+.
// Mesh: a unit quad centred on its origin (QuadMesh); the node's scale is the card's size in metres.
// Judge the card at its real colours: under Compatibility an added channel under about 0.2 composites
// short (story 021, ruling 4).
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, skip_vertex_transform;

#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"

// The card's shape, a display value with its strength in alpha: no colour hint (ADR-0002 Decision 3).
uniform sampler2D card_tex : filter_linear_mipmap, repeat_disable, hint_default_white;
// The card's colour, multiplied into the texture.
uniform vec3 tint = vec3(1.0);
// The card's fade, 0 (gone) to 1 (full), set on each instance (ADR-0002 Decision 10).
instance uniform float fade : hint_range(0.0, 1.0) = 1.0;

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
