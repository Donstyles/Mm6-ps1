// Draws: grounded cut-out cards: leaves, ivy, grass, fern, railings and cards that stand on the
// ground, cut where the card's coverage falls under cut_threshold (ALPHA_SCISSOR_THRESHOLD, never
// blended: ADR-0002 Decision 10). The card under the bake's light (the vertex colour, light x 2),
// sunk into the room's haze, lit only through the shared light() of env_ground_light.gdshaderinc
// (Decisions 5 and 7): it takes a mover's shadow where the bake found sun, and a dynamic light, and the
// ground seen through its holes takes them as its own. A card lying flat takes the shade patch and the
// skirt; a standing one faces sideways and takes neither. With nothing casting and no dynamic light it
// draws exactly what an unshaded card would. Both faces are drawn. A world card casts nothing (a
// cell's mesh, Decision 6); a mover-style part drawn with it casts a shadow with its holes in it.
// Texture reads: one (the card) and the flecks' three, and the shared patch loop's when a figure is listed. Cost: about 40
// ALU for the haze and the split. Used by: leaves, ivy, grass, fern, lily pads, railings, standing
// cards. Target: Compatibility; compiles under Mobile and Forward+. Mesh: UV across the card, vertex
// colour the bake (its alpha the sun flecks' weight, env_dapple.gdshaderinc), ARRAY_CUSTOM0 as RGBA float
// (r: s, gba: the room's haze colour). It does not sway; if leaves come to sway, from world_time.
// ARRAY_CUSTOM1 as R float: the corner's sun_keep, three 1/255 steps packed (0, or no CUSTOM1: shadow_keep).
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

#define HAZE_FROM_VERTEX
#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"
#include "res://src/render/shaders/env_dapple.gdshaderinc"
#include "res://src/render/shaders/env_ground_light.gdshaderinc"

// The card, a display value: no colour hint (ADR-0002 Decision 3). Read with its mip levels (art bible
// Section 6; art director's ruling on story 028, 2026-12-14), so a far crown does not speckle; a far
// crown keeps at least 95 percent of its full-resolution coverage at 30, 60 and 100 m (story 037).
uniform sampler2D card_tex : filter_linear_mipmap, repeat_disable, hint_default_white;
// Coverage below this is cut away. 0.42, not 0.5: the mip levels average alpha, which thinned a 100 m crown to 86.5 percent of its full-resolution coverage at 0.5 (story 037).
uniform float cut_threshold : hint_range(0.0, 1.0) = 0.42;

void vertex() {
	// Where the sun flecks are read: this point of the world, across the plane facing the sun.
	DAPPLE_SET_AT((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
	// The baked share of sun and the corner's sun_keep, and the room's haze colour, carried on.
	GROUND_SET_SUN(CUSTOM0, CUSTOM1);
	HAZE_SET_ROOM(CUSTOM0);
}

void fragment() {
	vec4 texel = texture(card_tex, UV);
	float h = haze_amount(length(VERTEX));
	vec3 vt;
	vec3 vl;
	vec3 vb;
	vec3 albedo = ground_prepare_sun(texel.rgb, dapple_bake(COLOR.rgb, COLOR.a, v_dapple_at), haze_room_rgb(), h, vt, vl, vb);
	v_tex = vt;
	v_lit = vl;
	v_base = vb;
	float fp;
	float fk;
	ground_feet(INV_VIEW_MATRIX, VERTEX, NORMAL, v_sun_keep.x, fp, fk);
	v_patch = fp;
	v_skirt = fk;
	ALBEDO = to_screen(albedo);
	ALPHA = texel.a;
	ALPHA_SCISSOR_THRESHOLD = cut_threshold;
}
