// PROTOTYPE - NOT FOR PRODUCTION
// char_mover_room: the same figure with ROOM_HAZE: its haze colour is an instance uniform (M5).
// char_mover: a figure. The joined include with the patch compiled out and v_sun 0 (review A6),
// its baked light a uniform. Casts the sun's shadow, takes none. Reads: 1.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;

#define NO_PATCH
#define ROOM_HAZE
#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/env_ground_light.gdshaderinc"

uniform sampler2D skin_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 baked_light = vec3(0.5);

void vertex() {
	v_sun = 0.0;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 tex = texture(skin_tex, UV).rgb;
	float h = haze_share(VERTEX);
	vec3 vl; vec3 vb; vec3 vt; float vp;
	ALBEDO = to_screen(ground_prepare(tex, baked_light, h, 0.0, v_world, vec3(0.0, 1.0, 0.0), vl, vb, vt, vp));
	v_lit = vl; v_base = vb; v_tex = vt; v_patch = vp;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
