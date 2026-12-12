// PROTOTYPE - NOT FOR PRODUCTION
// spatial_env_blend: ground, masonry and rock, where one material fades into another.
// Written for the look test by the project's agent.
// Purpose: a base tile with two more laid over it by weights the mesh carries in UV2, so
// moss gathers on a wall and grass and earth take a paved floor without any tile edge.
// The first overlay creeps in by the base tile's dark joints first; the second fades in plainly.
// Lit by vertex colour, under smooth haze. No engine lights, no normal maps.
// Vertex alpha is the sun-fleck weight (env_dapple): sun flecks lie where leaves shade it.
// Target renderer: Compatibility (OpenGL ES 3.0). Budget: six texture reads.
shader_type spatial;
render_mode unshaded, cull_back;

#include "res://shaders/env_haze.gdshaderinc"
#include "res://shaders/env_dapple.gdshaderinc"

group_uniforms tiles;
// Read as display values, so no source_color hint.
uniform sampler2D base_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D over_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D second_tex : filter_linear_mipmap, repeat_enable;
// Metres one repeat of each tile covers.
uniform vec3 tile_metres = vec3(3.0, 2.0, 3.0);
group_uniforms;

group_uniforms blend;
// How much the base tile's brightness holds the first overlay back: joints fill before faces.
uniform float joint_pull : hint_range(0.0, 2.0) = 0.9;
// Half the width of the fade between base and overlay, in weight.
uniform float blend_soft : hint_range(0.02, 0.5) = 0.16;
group_uniforms;

// Vertex colour 0.5 shows the tile at its own value; above that is made light.
const float BAKE_RANGE = 2.0;
const vec3 LUMA = vec3(0.299, 0.587, 0.114);
const float HALF = 0.5;

varying vec2 fleck_at;

void vertex() {
	fleck_at = sun_plane((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
}

void fragment() {
	vec3 base = texture(base_tex, UV / tile_metres.x).rgb;
	vec3 over = texture(over_tex, UV / tile_metres.y).rgb;
	vec3 second = texture(second_tex, UV / tile_metres.z).rgb;
	// Dark texels of the base (its joints) take the overlay at a lower weight than its faces.
	float pull = (HALF - dot(base, LUMA)) * joint_pull;
	float w_over = smoothstep(HALF - blend_soft, HALF + blend_soft, UV2.x + pull * (1.0 - abs(2.0 * UV2.x - 1.0)));
	vec3 rgb = mix(base, over, w_over);
	rgb = mix(rgb, second, smoothstep(HALF - blend_soft * 2.0, HALF + blend_soft * 2.0, UV2.y));
	rgb *= COLOR.rgb * BAKE_RANGE + dapple_light(fleck_at, COLOR.a);
	ALBEDO = apply_air(min(rgb, vec3(1.0)), VERTEX, INV_VIEW_MATRIX);
}
