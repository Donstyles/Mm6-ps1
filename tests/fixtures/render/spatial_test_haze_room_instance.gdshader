// Draws a surface sunk into the haze colour set per instance (story 014: the movers' branch of
// env_haze, HAZE_FROM_INSTANCE). Texture reads: none.
// Used by: tests/picture/render_screen_and_haze_picture.gd only (never in the game).
shader_type spatial;
render_mode unshaded, cull_disabled;

#define HAZE_FROM_INSTANCE
#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"

uniform vec3 surface_rgb = vec3(0.5);

void fragment() {
	float h;
	ALBEDO = to_screen(apply_haze_room(surface_rgb, length(VERTEX), haze_room_rgb(), h));
}
