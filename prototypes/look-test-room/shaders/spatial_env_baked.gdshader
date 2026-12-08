// PROTOTYPE - NOT FOR PRODUCTION
// spatial_env_baked: every plain solid surface of the look test (dressed stone, wood, cloth).
// Written for the look test by the project's agent.
// Purpose: a small photo tile read with linear filtering and mipmaps, multiplied by light
// baked into the vertex colours, under smooth haze. No engine lights, no normal maps.
// Target renderer: Compatibility (OpenGL ES 3.0). Budget: one texture read.
shader_type spatial;
render_mode unshaded, cull_back;

#include "res://shaders/env_haze.gdshaderinc"

// The tile. Read as display values, so no source_color hint.
uniform sampler2D tile_tex : filter_linear_mipmap, repeat_enable;
// Metres of wall or ground one repeat of the tile covers.
uniform float tile_metres : hint_range(0.25, 16.0) = 2.0;

// Vertex colour 0.5 shows the tile at its own value; above that is made light.
const float BAKE_RANGE = 2.0;

void fragment() {
	vec3 rgb = texture(tile_tex, UV / tile_metres).rgb * COLOR.rgb * BAKE_RANGE;
	ALBEDO = apply_haze(min(rgb, vec3(1.0)), length(VERTEX));
}
