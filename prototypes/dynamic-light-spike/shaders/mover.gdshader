// PROTOTYPE - NOT FOR PRODUCTION
// mover: the simplest figure shader that takes light. Its baked light comes in as a uniform
// (the light of the place where it stands, set by script), the dynamic lights add to it.
// It takes no sun shadow (s = 0): whether figures take other movers' shadows is not decided.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;

#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/ground_light.gdshaderinc"

uniform sampler2D skin_tex : filter_linear_mipmap, repeat_enable;
// The baked light where the figure stands, as a vertex colour would hold it.
uniform vec3 baked_light = vec3(0.5);

void vertex() {
	v_sun = 0.0;
}

void fragment() {
	vec3 tex = texture(skin_tex, UV).rgb;
	float h = haze_share(VERTEX);
	vec3 vl; vec3 vb; vec3 vt;
	ALBEDO = to_screen(ground_prepare(tex, baked_light, h, vl, vb, vt));
	v_lit = vl; v_base = vb; v_tex = vt;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
