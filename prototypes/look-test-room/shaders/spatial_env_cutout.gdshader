// PROTOTYPE - NOT FOR PRODUCTION
// spatial_env_cutout: leaf sprays, ivy, grass, fern, lily pads.
// Written for the look test by the project's agent.
// Purpose: cut-out cards whose soft coverage is cut at one half after linear filtering, so
// every leaf edge comes out rounded. Lit by baked vertex colour, under smooth haze.
// Target renderer: Compatibility (OpenGL ES 3.0). Budget: one texture read.
shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://shaders/env_haze.gdshaderinc"

// The card. Read as display values, so no source_color hint. No mipmaps: averaged coverage
// would thin a far crown to nothing.
uniform sampler2D card_tex : filter_linear, repeat_disable;
// Coverage below this is cut away.
uniform float cut_threshold : hint_range(0.0, 1.0) = 0.5;

// Vertex colour 0.5 shows the card at its own value; above that is made light.
const float BAKE_RANGE = 2.0;

void fragment() {
	vec4 texel = texture(card_tex, UV);
	vec3 rgb = texel.rgb * COLOR.rgb * BAKE_RANGE;
	ALBEDO = apply_haze(min(rgb, vec3(1.0)), length(VERTEX));
	ALPHA = texel.a;
	ALPHA_SCISSOR_THRESHOLD = cut_threshold;
}
