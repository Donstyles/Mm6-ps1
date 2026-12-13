// Draws: the far picture, on the world's sky mesh (ADR-0020 Decision 4; ADR-0002 amendment
// 2026-12-14 third). The sky's gradient and the far forms are drawn in the far picture, a second
// viewport of the world picture's size; this shader shows its texture at SCREEN_UV, so a pixel of the
// sky mesh is the far picture's pixel at the same place on the screen. Plain: it lights and shades
// nothing and takes no haze (the far picture holds its own air).
// Texture reads: one. Cost: about 2 ALU.
// Used by: the sky mesh of every place with a sky, through FarPicture.world_sky_material(). Target:
// Compatibility; compiles under Mobile and Forward+. Opaque, behind everything: it writes no depth, so
// everything in the world picture stands in front of it whatever its distance.
shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled;

#include "res://src/render/shaders/screen.gdshaderinc"

// The far picture's own texture (a ViewportTexture set by FarPicture). Display values, no colour hint.
uniform sampler2D far_picture : filter_linear, repeat_disable, hint_default_black;

void fragment() {
	ALBEDO = to_screen(texture(far_picture, SCREEN_UV).rgb);
}
