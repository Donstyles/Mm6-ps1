// Draws a flat display colour, or a ramp across the quad, as the screen shows it (story 014's
// picture test), and optionally the colour taken through engine_light(). Texture reads: none.
// Used by: tests/picture/render_screen_and_haze_picture.gd only (never in the game).
shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://src/render/shaders/screen.gdshaderinc"

uniform vec3 flat_rgb = vec3(0.5);
// A ramp from 0 to ramp_max across the quad's width when above 0 (the dark end's banding test).
uniform float ramp_max = 0.0;
// Above 0: draw engine_light(colour) times this in place of the colour, to read the cubic off the
// screen (the scale lifts the dark end, where the cubic and the sRGB curve differ most).
uniform float engine_light_scale = 0.0;

void fragment() {
	vec3 c = ramp_max > 0.0 ? vec3(UV.x * ramp_max) : flat_rgb;
	c = engine_light_scale > 0.0 ? engine_light(c) * engine_light_scale : c;
	ALBEDO = to_screen(c);
}
