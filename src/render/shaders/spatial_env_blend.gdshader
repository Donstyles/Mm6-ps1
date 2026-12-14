// Draws: grounded ground where two or three tiles run into each other (a paved floor going to earth
// and grass, moss gathering on a wall): a base tile with two more laid over it by the weights the
// mesh carries in UV2 (x: the first overlay, y: the second), blended inside the shader, opaque. The
// first overlay creeps in by the base tile's dark joints first; the second fades in plainly (after
// the look test's spatial_env_blend). Then, as spatial_env_baked: under the bake's light (the vertex
// colour, light x 2), sunk into the room's haze, lit only through the shared light() of
// env_ground_light.gdshaderinc (ADR-0002 Decisions 5 and 7). With nothing casting and no dynamic
// light it draws exactly what an unshaded surface of the same colour would; it takes a mover's shadow
// where the bake found sun, the shade patch, the skirt and a dynamic light like any ground.
// Texture reads: three (the tiles) and the flecks' three, and the shared patch loop's when a figure is listed. Cost: about
// 60 ALU for the blend, the haze and the split. Used by: ground, floors and walls where tiles meet.
// Target: Compatibility; compiles under Mobile and Forward+. Mesh: UV in metres (each tile repeats
// every tile_metres), UV2 the two weights (0 to 1), vertex colour the bake (its alpha the sun flecks'
// weight, env_dapple.gdshaderinc), ARRAY_CUSTOM0 as RGBA float (r: s, gba: the room's haze colour).
// ARRAY_CUSTOM1 as R float: the corner's sun_keep, three 1/255 steps packed (0, or no CUSTOM1: shadow_keep).
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;

#define HAZE_FROM_VERTEX
#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"
#include "res://src/render/shaders/env_dapple.gdshaderinc"
#include "res://src/render/shaders/env_ground_light.gdshaderinc"

group_uniforms tiles;
// The three tiles, display values: no colour hint (ADR-0002 Decision 3). Filtering chosen here.
uniform sampler2D base_tex : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D over_tex : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D second_tex : filter_linear_mipmap, repeat_enable, hint_default_white;
// Metres one repeat of each tile covers: base, first overlay, second overlay.
uniform vec3 tile_metres = vec3(3.0, 2.0, 3.0);
group_uniforms;

group_uniforms blend;
// How much the base tile's brightness holds the first overlay back: its joints fill before its faces.
uniform float joint_pull : hint_range(0.0, 2.0) = 0.9;
// Half the width of the fade between the base and the first overlay, in weight (twice it for the second).
uniform float blend_soft : hint_range(0.02, 0.5) = 0.16;
group_uniforms;

// The brightness of a display value, for the joints.
const vec3 LUMA = vec3(0.299, 0.587, 0.114);
// The middle of a weight's range, where a fade is half way.
const float HALF = 0.5;

void vertex() {
	// Where the sun flecks are read: this point of the world, across the plane facing the sun.
	DAPPLE_SET_AT((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
	// The baked share of sun and the corner's sun_keep, and the room's haze colour, carried on.
	GROUND_SET_SUN(CUSTOM0, CUSTOM1);
	HAZE_SET_ROOM(CUSTOM0);
}

void fragment() {
	vec3 base = texture(base_tex, UV / tile_metres.x).rgb;
	vec3 over = texture(over_tex, UV / tile_metres.y).rgb;
	vec3 second = texture(second_tex, UV / tile_metres.z).rgb;
	// Dark texels of the base (its joints) take the first overlay at a lower weight than its faces;
	// the pull is gone at weights 0 and 1, so a pure tile stays pure.
	float pull = (HALF - dot(base, LUMA)) * joint_pull;
	float w_over = smoothstep(HALF - blend_soft, HALF + blend_soft, UV2.x + pull * (1.0 - abs(2.0 * UV2.x - 1.0)));
	vec3 tex = mix(base, over, w_over);
	tex = mix(tex, second, smoothstep(HALF - blend_soft * 2.0, HALF + blend_soft * 2.0, UV2.y));
	float h = haze_amount(length(VERTEX));
	vec3 vt;
	vec3 vl;
	vec3 vb;
	vec3 albedo = ground_prepare_sun(tex, dapple_bake(COLOR.rgb, COLOR.a, v_dapple_at), haze_room_rgb(), h, vt, vl, vb);
	v_tex = vt;
	v_lit = vl;
	v_base = vb;
	float fp;
	float fk;
	ground_feet(INV_VIEW_MATRIX, VERTEX, NORMAL, v_sun_keep.x, fp, fk);
	v_patch = fp;
	v_skirt = fk;
	ALBEDO = to_screen(albedo);
}
