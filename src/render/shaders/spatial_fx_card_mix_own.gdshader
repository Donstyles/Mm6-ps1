// Draws: a see-through fight card on its own values (ADR-0002 Decisions 7 and 10): the same card as
// spatial_fx_card_mix.gdshader, for a card past `instance_uniform_max`. The game duplicates the kind's
// shared material, swaps this shader in and sets `baked_light`, `haze_colour` and `fade` as ordinary
// values. It draws the same as the instance form, one draw call a card. One body for both forms.
// Texture reads: one. Cost: as the instance form. Used by: cards of combat presentation past the cap.
// Target: Compatibility; compiles under Mobile and Forward+.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, skip_vertex_transform, ambient_light_disabled, specular_disabled;

#define HAZE_FROM_UNIFORM
#define NO_PATCH
#include "res://src/render/shaders/fx_card_mix.gdshaderinc"
