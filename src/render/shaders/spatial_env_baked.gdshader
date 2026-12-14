// Draws: a grounded world surface (ground, floors, walls, stairs): a texture under the bake's light
// (the vertex colour, light x 2) sunk into the room's haze, lit only through the shared light() of
// env_ground_light.gdshaderinc (ADR-0002 Decisions 5 and 7). With nothing casting and no dynamic light
// it draws exactly what an unshaded surface of the same colour would. A mover's shadow falls on it
// only where the bake found sun (CUSTOM0.r, `s`), fading with the haze and never past shadow_keep.
// The sun flecks (env_dapple.gdshaderinc, weighted by the vertex colour's alpha) are added to the bake's
// light, so a shadow darkens them like the bake. Texture reads: one, and the flecks' three.
// Cost: about 40 ALU for the haze and the split, about 25 for the flecks. Target: Compatibility;
// compiles under Mobile and Forward+. Mesh: ARRAY_CUSTOM0 as RGBA float (r: s, gba: the room's haze colour).
// ARRAY_CUSTOM1 as R float: the corner's sun_keep, three 1/255 steps packed (0, or no CUSTOM1: shadow_keep).
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;

#define HAZE_FROM_VERTEX
#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"
#include "res://src/render/shaders/env_dapple.gdshaderinc"
#include "res://src/render/shaders/env_ground_light.gdshaderinc"

// The texture, a display value: no colour hint (ADR-0002 Decision 3).
uniform sampler2D albedo_tex : filter_linear_mipmap, repeat_enable, hint_default_white;

void vertex() {
	// Where the sun flecks are read: this point of the world, across the plane facing the sun.
	DAPPLE_SET_AT((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
	// The baked share of sun and the corner's sun_keep, and the room's haze colour, carried on.
	GROUND_SET_SUN(CUSTOM0, CUSTOM1);
	HAZE_SET_ROOM(CUSTOM0);
}

void fragment() {
	vec3 tex = texture(albedo_tex, UV).rgb;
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
