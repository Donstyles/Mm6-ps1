// PROTOTYPE - NOT FOR PRODUCTION
// ref_ground (copy of the light spike's ground.gdshader, the measured reference): a grounded world surface (floors, walls, ceilings) that takes the sun's shadow and the
// dynamic lights. A tile times baked vertex light, under haze.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/ref_light_spike.gdshaderinc"

uniform sampler2D tile_tex : filter_linear_mipmap, repeat_enable;
// Metres of surface one repeat of the tile covers.
uniform float tile_metres = 2.0;

void vertex() {
	v_sun = CUSTOM0.r;
}

void fragment() {
	vec3 tex = texture(tile_tex, UV / tile_metres).rgb;
	float h = haze_share(VERTEX);
	vec3 vl; vec3 vb; vec3 vt;
	ALBEDO = to_screen(ground_prepare(tex, COLOR.rgb, h, vl, vb, vt));
	v_lit = vl; v_base = vb; v_tex = vt;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
