// PROTOTYPE - NOT FOR PRODUCTION
// spatial_env_baked: every plain solid surface of the look test (dressed stone, wood, cloth).
// Written for the look test by the project's agent.
// Purpose: a small photo tile read with linear filtering and mipmaps, multiplied by light
// baked into the vertex colours, under smooth haze. No engine lights, no normal maps.
// Vertex alpha is the sun-fleck weight (env_dapple): sun flecks lie where leaves shade it.
// Target renderer: Compatibility (OpenGL ES 3.0). Budget: four texture reads.
shader_type spatial;
render_mode unshaded, cull_back;

#include "res://shaders/env_haze.gdshaderinc"
#include "res://shaders/env_dapple.gdshaderinc"

// The tile. Read as display values, so no source_color hint.
uniform sampler2D tile_tex : filter_linear_mipmap, repeat_enable;
// Metres of wall or ground one repeat of the tile covers.
uniform float tile_metres : hint_range(0.25, 16.0) = 2.0;

// Vertex colour 0.5 shows the tile at its own value; above that is made light.
const float BAKE_RANGE = 2.0;

varying vec2 fleck_at;

void vertex() {
	fleck_at = sun_plane((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
}

void fragment() {
	vec3 light = COLOR.rgb * BAKE_RANGE + dapple_light(fleck_at, COLOR.a);
	vec3 rgb = texture(tile_tex, UV / tile_metres).rgb * light;
	ALBEDO = apply_air(min(rgb, vec3(1.0)), VERTEX, INV_VIEW_MATRIX);
}
