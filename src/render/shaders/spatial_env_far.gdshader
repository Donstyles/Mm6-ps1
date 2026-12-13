// Draws: a far form, plain (ADR-0020 Decision 4; ADR-0002 amendment 2026-12-14 third; story 035).
// Its colour is the far place's own baked light times its textures' mean, in the vertex colour (the
// bake's, place pipeline story 071), never relit here. One air, the held place's: the colour sinks
// into the held place's haze tone by true distance along the world picture's own curve, stretched
// so it reaches haze_most at haze_end, the far end of the reach, and never past 92 percent. The same
// material draws a far form in either picture, so a form at one distance shows one value in both.
// No height term (art bible Section 2 keeps it a proposal; ADR-0002 has not adopted it).
// Texture reads: none. Cost: about 45 ALU.
// Used by: every far form, world layer and far layer, through FarPicture.far_form_material(). Target:
// Compatibility; compiles under Mobile and Forward+. Opaque; writes depth.
shader_type spatial;
render_mode unshaded, cull_back;

#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"

// The far end of the reach in metres: the place's far_far, else its view_far (set by the render
// bridge at place_loaded through FarPicture.set_haze_end).
uniform float haze_end = 1000.0;

void fragment() {
	// True distance from the eye: the length of the view-space point, the same in both pictures.
	float dist = length(VERTEX);
	float h = far_haze_amount(dist, haze_end);
	ALBEDO = to_screen(mix(COLOR.rgb, haze_tone(dist), h));
}
