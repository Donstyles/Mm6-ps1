// PROTOTYPE - NOT FOR PRODUCTION
// fx_card_add: the added fight card with its fade a material uniform (a material per card).
// The body is in fx_card_add.gdshaderinc. Compatibility first. Reads: 1.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

#include "res://shaders/fx_card_add.gdshaderinc"
