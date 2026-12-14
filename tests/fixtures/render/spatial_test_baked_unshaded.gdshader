// The plain picture of `spatial_env_baked`, drawn unshaded: the same colour work, no light()
// (period rendering story 015's reference, "every grounded shader forced unshaded").
// Texture reads: one. Used by: tests/picture/render_grounded_surface_picture.gd only.
shader_type spatial;
render_mode unshaded;

#define HAZE_FROM_VERTEX
#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"
#include "res://src/render/shaders/env_ground_light.gdshaderinc"

uniform sampler2D albedo_tex : filter_linear_mipmap, repeat_enable, hint_default_white;

void vertex() {
	GROUND_SET_SUN(CUSTOM0, CUSTOM1);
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
	ALBEDO = to_screen(albedo);
}
