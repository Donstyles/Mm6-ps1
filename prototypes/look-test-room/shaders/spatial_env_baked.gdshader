// PROTOTYPE - NOT FOR PRODUCTION
// spatial_env_baked: every solid surface of the look test (stone, ground, wood, water).
// Written for the look test by the project's agent.
// Purpose: a hard-texel tile multiplied by light baked into the vertex colours, under banded haze.
// No engine lights, no normal maps, no filtering (art bible, Section 4, "one fictional 1999 machine").
// Target renderer: Compatibility (OpenGL ES 3.0).
shader_type spatial;
render_mode unshaded, cull_back;

#include "res://shaders/env_haze.gdshaderinc"

// The tile. Read as display values, so no source_color hint.
uniform sampler2D tile_tex : filter_nearest, repeat_enable;
// Metres of wall or ground one repeat of the tile covers (32 texels per metre).
uniform float tile_metres : hint_range(0.25, 8.0) = 2.0;

// Vertex colour 0.5 shows the tile at its painted value; above that is made light.
const float BAKE_RANGE = 2.0;

void fragment() {
	vec3 rgb = texture(tile_tex, UV / tile_metres).rgb * COLOR.rgb * BAKE_RANGE;
	rgb = apply_haze(min(rgb, vec3(1.0)), length(VERTEX), FRAGCOORD.xy);
	ALBEDO = rgb;
}
