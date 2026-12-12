// PROTOTYPE - NOT FOR PRODUCTION
// fx_card_mix_lit_room: the same see-through card, way B with ROOM_HAZE: its haze colour is an instance uniform (M5).
// fx_card_mix_lit: the see-through fight card, way B of M3 (c): shaded through the record's
// shared light function (joined include, no patch, s 0, SOFT_FACING), blend_mix, no depth. Its
// baked light is `place_light`, handed in like the mover's; dynamic lights add to it. Reads: 1.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, ambient_light_disabled, specular_disabled;

#define NO_PATCH
#define SOFT_FACING
#define ROOM_HAZE
#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/env_ground_light.gdshaderinc"

uniform sampler2D card_tex : filter_linear_mipmap;
uniform vec3 colour = vec3(0.5, 0.48, 0.45);
uniform vec3 place_light = vec3(0.5);
uniform float fade = 1.0;
varying float v_fade;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
			INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	v_sun = 0.0;
	v_world = MODEL_MATRIX[3].xyz;
	v_fade = COLOR.a;
}

void fragment() {
	float a = texture(card_tex, UV).a * fade * v_fade;
	float h = haze_share(VERTEX);
	vec3 vl; vec3 vb; vec3 vt; float vp;
	ALBEDO = to_screen(ground_prepare(colour, place_light, h, 0.0, v_world, vec3(0.0, 1.0, 0.0), vl, vb, vt, vp));
	v_lit = vl; v_base = vb; v_tex = vt; v_patch = vp;
	ALPHA = a;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
