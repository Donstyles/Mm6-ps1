// PROTOTYPE - NOT FOR PRODUCTION
// spatial_env_fall: falling water, for the look test's gorge (sixth pass).
// Written for the look test by the project's agent.
// Purpose: a sheet of white threads laid over what is behind it by plain blending. The tile
// carries its own coverage; vertex alpha thins the sheet toward its edges and its foot, and
// vertex colour is the light on it. It does not move: the look test saves still pictures.
// Target renderer: Compatibility (OpenGL ES 3.0). Budget: one texture read, one blended layer.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

#include "res://shaders/env_haze.gdshaderinc"

// Read as display values, so no source_color hint.
uniform sampler2D fall_tex : filter_linear_mipmap, repeat_enable;
// Metres one repeat of the tile covers: across the sheet, and down it.
uniform vec2 tile_metres = vec2(2.2, 5.5);

// Vertex colour 0.5 shows the tile at its own value.
const float BAKE_RANGE = 2.0;

void fragment() {
	vec4 texel = texture(fall_tex, UV / tile_metres);
	vec3 rgb = texel.rgb * COLOR.rgb * BAKE_RANGE;
	ALBEDO = apply_air(min(rgb, vec3(1.0)), VERTEX, INV_VIEW_MATRIX);
	ALPHA = texel.a * COLOR.a;
}
