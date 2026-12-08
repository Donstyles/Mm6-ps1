// PROTOTYPE - NOT FOR PRODUCTION
// spatial_env_cutout: leaf cards, ivy and moss overlays, grass, flame.
// Written for the look test by the project's agent.
// Purpose: hard-edged cut-outs (alpha scissor, no blending) lit by baked vertex colour, under banded haze.
// Target renderer: Compatibility (OpenGL ES 3.0).
shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://shaders/env_haze.gdshaderinc"

// The card. Read as display values, so no source_color hint. No mipmaps: a card keeps its hard edge.
uniform sampler2D card_tex : filter_nearest, repeat_enable;
// Coverage below this is cut away.
uniform float cut_threshold : hint_range(0.0, 1.0) = 0.5;

// Vertex colour 0.5 shows the card at its painted value; above that is made light.
const float BAKE_RANGE = 2.0;

void fragment() {
	vec4 texel = texture(card_tex, UV);
	vec3 rgb = texel.rgb * COLOR.rgb * BAKE_RANGE;
	rgb = apply_haze(min(rgb, vec3(1.0)), length(VERTEX), FRAGCOORD.xy);
	ALBEDO = rgb;
	ALPHA = texel.a;
	ALPHA_SCISSOR_THRESHOLD = cut_threshold;
}
