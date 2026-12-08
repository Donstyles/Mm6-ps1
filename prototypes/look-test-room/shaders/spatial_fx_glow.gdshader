// PROTOTYPE - NOT FOR PRODUCTION
// spatial_fx_glow: flame, the fire's glow, sunbeams.
// Written for the look test by the project's agent.
// Purpose: a soft card added onto the picture. Vertex colour tints it and sets its strength;
// it fades with distance at the haze's own rate so it never shines through the air.
// Target renderer: Compatibility (OpenGL ES 3.0). Budget: one texture read, one added layer.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

#include "res://shaders/env_haze.gdshaderinc"

// Read as display values, so no source_color hint.
uniform sampler2D glow_tex : filter_linear, repeat_disable;

// Vertex colour 0.5 shows the card at its own value.
const float BAKE_RANGE = 2.0;

void fragment() {
	vec4 texel = texture(glow_tex, UV);
	float through = 1.0 - min(1.0 - exp(-pow(length(VERTEX) / haze_reach, haze_curve)), haze_most);
	ALBEDO = texel.rgb * COLOR.rgb * BAKE_RANGE * texel.a * through;
}
