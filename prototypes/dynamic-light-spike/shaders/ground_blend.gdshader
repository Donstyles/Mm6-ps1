// PROTOTYPE - NOT FOR PRODUCTION
// ground_blend: ground where two tiles run into each other by a weight in UV2.x. Grounded.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/ground_light.gdshaderinc"

uniform sampler2D base_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D over_tex : filter_linear_mipmap, repeat_enable;
uniform float tile_metres = 2.0;

void vertex() {
	v_sun = CUSTOM0.r;
}

void fragment() {
	vec3 base = texture(base_tex, UV / tile_metres).rgb;
	vec3 over = texture(over_tex, UV / tile_metres).rgb;
	vec3 tex = mix(base, over, smoothstep(0.35, 0.65, UV2.x));
	float h = haze_share(VERTEX);
	vec3 vl; vec3 vb; vec3 vt;
	ALBEDO = to_screen(ground_prepare(tex, COLOR.rgb, h, vl, vb, vt));
	v_lit = vl; v_base = vb; v_tex = vt;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
