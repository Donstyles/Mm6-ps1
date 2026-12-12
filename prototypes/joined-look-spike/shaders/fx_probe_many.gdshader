// PROTOTYPE - NOT FOR PRODUCTION
// fx_probe_many: M5 (5). A flat opaque quad whose colour comes from two instance uniforms
// (haze_colour x fade), for 2,000 instances. Reads: 0.
shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://shaders/screen.gdshaderinc"

instance uniform vec3 haze_colour = vec3(0.62, 0.66, 0.70);
instance uniform float fade = 1.0;

void fragment() {
	ALBEDO = to_screen(haze_colour * fade);
}
