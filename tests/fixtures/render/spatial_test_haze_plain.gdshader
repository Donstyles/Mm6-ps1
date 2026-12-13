// Draws a plain surface sunk into the place's air from the global haze figures (story 014's
// picture test): the hazed colour, or h as a grey. Texture reads: none.
// Used by: tests/picture/render_screen_and_haze_picture.gd only (never in the game).
shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"

uniform vec3 surface_rgb = vec3(0.5);
// 1: draw h as a grey in place of the hazed colour.
uniform float show_h = 0.0;

void fragment() {
	float h;
	vec3 hazed = apply_haze(surface_rgb, length(VERTEX), h);
	ALBEDO = to_screen(show_h > 0.5 ? vec3(h) : hazed);
}
