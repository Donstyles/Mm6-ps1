// Draws a surface sunk into the haze colour that rides in CUSTOM0.gba per vertex (story 014: the
// bake's branch of env_haze). Texture reads: none.
// Used by: tests/picture/render_screen_and_haze_picture.gd only (never in the game).
shader_type spatial;
render_mode unshaded, cull_disabled;

#define HAZE_FROM_VERTEX
#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"

uniform vec3 surface_rgb = vec3(0.5);

void vertex() {
	HAZE_SET_ROOM(CUSTOM0);
}

void fragment() {
	float h;
	ALBEDO = to_screen(apply_haze_room(surface_rgb, length(VERTEX), haze_room_rgb(), h));
}
