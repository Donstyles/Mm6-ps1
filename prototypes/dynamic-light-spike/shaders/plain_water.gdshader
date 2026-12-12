// PROTOTYPE - NOT FOR PRODUCTION
// plain_water: a plain surface that blends by mixing (water, mist). Takes no light.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
#include "res://shaders/screen.gdshaderinc"
uniform vec3 col = vec3(0.20, 0.40, 0.55);
uniform float a = 0.6;
void fragment() { ALBEDO = to_screen(col); ALPHA = a; }
