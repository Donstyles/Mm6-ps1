// Draws: a grounded world surface (ground, floors, walls, stairs): a texture under the bake's light
// (the vertex colour, light x 2) sunk into the room's haze, lit only through the shared light() of
// env_ground_light.gdshaderinc (ADR-0002 Decisions 5 and 7). With nothing casting and no dynamic light
// it draws exactly what an unshaded surface of the same colour would. A mover's shadow falls on it
// only where the bake found sun (CUSTOM0.r, `s`), fading with the haze and never past shadow_keep.
// Texture reads: one. Cost: about 40 ALU for the haze and the split. Target: Compatibility; compiles
// under Mobile and Forward+. Mesh: ARRAY_CUSTOM0 as RGBA float (r: s, gba: the room's haze colour).
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;

#define HAZE_FROM_VERTEX
#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"
#include "res://src/render/shaders/env_ground_light.gdshaderinc"

// The texture, a display value: no colour hint (ADR-0002 Decision 3).
uniform sampler2D albedo_tex : filter_linear_mipmap, repeat_enable, hint_default_white;

void vertex() {
	// The baked share of sun, and the room's haze colour, both carried to fragment() and light().
	v_sun = CUSTOM0.r;
	HAZE_SET_ROOM(CUSTOM0);
}

void fragment() {
	vec3 tex = texture(albedo_tex, UV).rgb;
	float h = haze_amount(length(VERTEX));
	vec3 vt;
	vec3 vl;
	vec3 vb;
	vec3 albedo = ground_prepare_sun(tex, COLOR.rgb, haze_room_rgb(), h, vt, vl, vb);
	v_tex = vt;
	v_lit = vl;
	v_base = vb;
	float fp;
	float fk;
	ground_feet(INV_VIEW_MATRIX, VERTEX, NORMAL, v_sun, fp, fk);
	v_patch = fp;
	v_skirt = fk;
	ALBEDO = to_screen(albedo);
}
