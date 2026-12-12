// PROTOTYPE - NOT FOR PRODUCTION
// plain_glow: a plain surface that blends by adding (a glow, the shot's own core). Takes no light.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
#include "res://shaders/screen.gdshaderinc"
uniform vec3 col = vec3(1.0, 0.75, 0.40);
void fragment() { ALBEDO = to_screen(col); }
