// Draws: a far form, plain (ADR-0020 Decision 4; ADR-0002 amendment 2026-12-14 third; story 035).
// Its colour is the far place's own baked light times its textures' mean, in the vertex colour (the
// bake's, place pipeline story 071), never relit here. One air, the held place's: the colour sinks
// into the held place's haze tone by true distance along the one curve every world surface takes
// (haze_amount(), art bible Section 2 "One air, one curve"): to 92 percent at most, at haze_end. The
// same material draws a far form in either picture, so a form at one distance shows one value in
// both, and the same value as the held place's own ground there.
// No height term (art bible Section 2 keeps it a proposal; ADR-0002 has not adopted it).
// Texture reads: none. Cost: about 45 ALU.
// Used by: every far form, world layer and far layer, through FarPicture.far_form_material(). Target:
// Compatibility; compiles under Mobile and Forward+. Opaque; writes depth.
shader_type spatial;
render_mode unshaded, cull_back;

#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"

void fragment() {
	// True distance from the eye: the length of the view-space point, the same in both pictures.
	float dist = length(VERTEX);
	float h;
	ALBEDO = to_screen(apply_haze(COLOR.rgb, dist, h));
}
