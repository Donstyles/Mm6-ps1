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
// Its two forms share one body, fx_card_add.gdshaderinc: this one holds `fade` as an instance uniform;
// spatial_fx_card_add_own.gdshader holds it as an ordinary uniform for a card past `instance_uniform_max`.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, skip_vertex_transform;

#define CARD_FADE_FROM_INSTANCE
#include "res://src/render/shaders/fx_card_add.gdshaderinc"
