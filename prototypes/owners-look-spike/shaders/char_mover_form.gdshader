// PROTOTYPE - NOT FOR PRODUCTION
// Copied unchanged from prototypes/figure-route-spike/shaders/ for the owner's look (this line added).
// char_mover_form (third pass): the joined spike's char_mover_room (ADR-0002's spatial_char_mover
// with its haze colour an instance uniform, M5) plus the FORM term of env_ground_light_form:
// a soft form shade from the place's light, chosen by form_mode (0 = the record's flat mover).
// Casts the sun's shadow, takes none, as before. The only lines added to char_mover_room are the
// MOVER_FORM define and the v_up line in fragment(). Reads: 1.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;

#define NO_PATCH
#define ROOM_HAZE
#define MOVER_FORM
#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/env_ground_light_form.gdshaderinc"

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
	v_up = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz).y;   // FORM
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
