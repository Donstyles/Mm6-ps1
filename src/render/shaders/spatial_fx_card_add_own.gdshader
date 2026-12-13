// Draws: a fight card that adds light, plain, on its own values (ADR-0002 Decisions 7 and 10): the
// same card as spatial_fx_card_add.gdshader, for a card past `instance_uniform_max`. The game
// duplicates the kind's shared material, swaps this shader in and sets `fade` as an ordinary value.
// It draws the same as the instance form, one draw call a card. One body for both forms.
// Texture reads: one. Cost: as the instance form. Used by: cards of combat presentation past the cap.
// Target: Compatibility; compiles under Mobile and Forward+.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, skip_vertex_transform;

#include "res://src/render/shaders/fx_card_add.gdshaderinc"
