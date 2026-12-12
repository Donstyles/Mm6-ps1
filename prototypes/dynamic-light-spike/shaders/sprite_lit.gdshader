// PROTOTYPE - NOT FOR PRODUCTION
// sprite_lit: the same leaf spray made to take light: shaded, with the shared light function.
// Its normal is set facing the eye (view space), so every light lights it as if it faced the eye.
shader_type spatial;
render_mode cull_disabled, skip_vertex_transform, ambient_light_disabled, specular_disabled;
#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/ground_light.gdshaderinc"
uniform sampler2D card_tex : filter_nearest, repeat_disable;
uniform float cut_threshold = 0.5;
void vertex() {
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz + vec3(UV2, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_sun = CUSTOM0.r;
}
void fragment() {
	vec4 t = texture(card_tex, UV);
	float h = haze_share(VERTEX);
	vec3 vl; vec3 vb; vec3 vt;
	ALBEDO = to_screen(ground_prepare(t.rgb, COLOR.rgb, h, vl, vb, vt));
	v_lit = vl; v_base = vb; v_tex = vt;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = cut_threshold;
}
