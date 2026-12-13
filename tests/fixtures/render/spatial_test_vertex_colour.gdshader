// Draws a mesh's vertex colour, a display value, as the screen shows it (story 013's stand-in
// views: the picture test's hand-built geometry). Texture reads: none. Lights: none (unshaded).
// Targets: Compatibility (gl_compatibility); not yet drawn under Mobile or Forward+ (story 027).
// Used by: tests/fixtures/render/stand_in_corridor.gd only (never in the game).
shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://src/render/shaders/screen.gdshaderinc"

void fragment() {
	ALBEDO = to_screen(COLOR.rgb);
}
