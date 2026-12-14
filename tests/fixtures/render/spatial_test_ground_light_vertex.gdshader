// A grounded surface in the sun's call and lit by dynamic lights, its texture the mesh's vertex colour
// (the torch view over story 013's stand-in corridor). No haze (h 0); the bake is the uniform
// `bake_rgb` (a baked shade); `s` from CUSTOM0.r. Story 015 added the sun's branch to the first form
// of story 017, which had only the dynamic branch and a neutral bake.
// Texture reads: none. Used by: tests/picture/views/torch_corridor_view.gd only (never in the game).
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;

#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_ground_light.gdshaderinc"

// The baked light (0.5 is none): the corridor's shade.
uniform vec3 bake_rgb = vec3(0.5);

void vertex() {
	GROUND_SET_SUN(CUSTOM0, CUSTOM1);
}

void fragment() {
	vec3 vt;
	vec3 vl;
	vec3 vb;
	vec3 albedo = ground_prepare_sun(COLOR.rgb, bake_rgb, vec3(0.0), 0.0, vt, vl, vb);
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
