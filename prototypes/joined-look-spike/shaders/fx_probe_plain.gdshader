// PROTOTYPE - NOT FOR PRODUCTION
// fx_probe_plain: M5 (5). The same flat quad with material uniforms only (no instance uniform),
// the frame-time comparison for fx_probe_many. Reads: 0.
shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://shaders/screen.gdshaderinc"

uniform vec3 haze_colour = vec3(0.62, 0.66, 0.70);
uniform float fade = 1.0;

void fragment() {
	ALBEDO = to_screen(haze_colour * fade);
}
