// Draws: the far picture, on the world's sky mesh (ADR-0020 Decision 4; ADR-0002 amendment
// 2026-12-14 third). The sky's gradient and the far forms are drawn in the far picture, a second
// viewport of the world picture's size; this shader shows its texture at SCREEN_UV, so a pixel of the
// sky mesh is the far picture's pixel at the same place on the screen. Plain: it lights and shades
// nothing and takes no haze (the far picture holds its own air).
// Texture reads: one. Cost: about 2 ALU.
// Used by: the sky mesh of every place with a sky, through FarPicture.world_sky_material(). Target:
// Compatibility; compiles under Mobile and Forward+. Opaque, behind everything: its vertex() moves each
// point along its own view ray out to sky_distance (the render bridge's 0.99 of the world camera's
// far), so whatever the mesh's own size, every world surface inside the camera's reach stands in
// front of it whatever order the two draw in; the ray is kept, so SCREEN_UV is unchanged (story 035
// found a 50 m sky mesh covering the world's surfaces when it drew last). It writes no depth.
shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, skip_vertex_transform;

#include "res://src/render/shaders/screen.gdshaderinc"

// The far picture's own texture (a ViewportTexture set by FarPicture). Display values, no colour hint.
uniform sampler2D far_picture : filter_linear, repeat_disable, hint_default_black;
// Metres from the eye the sky stands at: just inside the world camera's far (set by the bridge).
uniform float sky_distance = 990.0;

void vertex() {
	vec3 view_point = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX = normalize(view_point) * sky_distance;
}

void fragment() {
	ALBEDO = to_screen(texture(far_picture, SCREEN_UV).rgb);
}
