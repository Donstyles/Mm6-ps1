// PROTOTYPE - NOT FOR PRODUCTION
// spatial_env_water: the still pool of the look test.
// Written for the look test by the project's agent.
// Purpose: green water you can see a little way into. One slow mottled tile, laid over the
// basin floor by plain blending; vertex alpha says how deep, so the edge is clearer than the middle.
// Target renderer: Compatibility (OpenGL ES 3.0). Budget: one texture read, one blended layer.
shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_draw_never;

#include "res://shaders/env_haze.gdshaderinc"

// Read as display values, so no source_color hint.
uniform sampler2D water_tex : filter_linear_mipmap, repeat_enable;
// Metres one repeat of the tile covers.
uniform float tile_metres : hint_range(0.25, 16.0) = 2.5;

// Vertex colour 0.5 shows the tile at its own value.
const float BAKE_RANGE = 2.0;

void fragment() {
	vec3 rgb = texture(water_tex, UV / tile_metres).rgb * COLOR.rgb * BAKE_RANGE;
	ALBEDO = apply_air(min(rgb, vec3(1.0)), VERTEX, INV_VIEW_MATRIX);
	ALPHA = COLOR.a;
}
