// PROTOTYPE - NOT FOR PRODUCTION
// fx_card_add_instance: the same added fight card with its fade an instance uniform, so every
// card shares one material (ADR-0002 Decision 9; Criterion 19 (d)). The body is in
// fx_card_add.gdshaderinc. Compatibility first. Reads: 1.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

#define FADE_FROM_INSTANCE
#include "res://shaders/fx_card_add.gdshaderinc"
