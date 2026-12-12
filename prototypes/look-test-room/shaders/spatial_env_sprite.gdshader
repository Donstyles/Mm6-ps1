// PROTOTYPE - NOT FOR PRODUCTION
// spatial_env_sprite: leaf sprays of tree crowns and bushes, near and far.
// Written for the look test by the project's agent.
// Purpose: a cut-out that turns to face the eye, so a crown is a soft mass from every side
// and never shows a card edge-on. Every corner of a spray is stored at its centre; the
// second texture coordinate holds how far each corner stands out, in metres.
// Lit by baked vertex colour (one sample at the centre), under smooth haze.
// Target renderer: Compatibility (OpenGL ES 3.0). Budget: one texture read.
shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform;

#include "res://shaders/env_haze.gdshaderinc"

// The spray. Read as display values, so no source_color hint.
uniform sampler2D card_tex : filter_linear_mipmap, repeat_disable;
// Coverage below this is cut away.
uniform float cut_threshold : hint_range(0.0, 1.0) = 0.5;

// Vertex colour 0.5 shows the spray at its own value; above that is made light.
const float BAKE_RANGE = 2.0;

void vertex() {
	// To view space by hand, then out along the screen's own right and up.
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz + vec3(UV2, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec4 texel = texture(card_tex, UV);
	vec3 rgb = texel.rgb * COLOR.rgb * BAKE_RANGE;
	ALBEDO = apply_air(min(rgb, vec3(1.0)), VERTEX, INV_VIEW_MATRIX);
	ALPHA = texel.a;
	ALPHA_SCISSOR_THRESHOLD = cut_threshold;
}
