// PROTOTYPE - NOT FOR PRODUCTION
// Copied unchanged from prototypes/owners-look-spike/shaders/ for the creature route spike (this line added).
// env_baked_vhaze_form with a second tile blended in by a weight the bake writes per vertex
// (COLOR.a), for the court's earth strip along its walls (judgement D 5). The edge is made ragged by
// the second tile's own brightness, so the strip is not a sheet with a hard border. Nothing else
// differs from env_baked_vhaze_form.gdshader.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

#define VERTEX_HAZE
#define PATCH_DYN
#define SKIRT
#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/env_ground_light_form.gdshaderinc"

uniform sampler2D tile_tex : filter_linear_mipmap, repeat_enable;
uniform float tile_metres = 2.0;
uniform sampler2D tile2_tex : filter_linear_mipmap, repeat_enable;
uniform float tile2_metres = 3.0;
uniform float tile2_mean = 0.29;   // earth.png's mean brightness
uniform float edge_rag = 1.2;      // how far the second tile's brightness moves the edge

void vertex() {
	v_sun = CUSTOM0.r;
	v_haze = CUSTOM0.gba;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 t1 = texture(tile_tex, UV / tile_metres).rgb;
	vec3 t2 = texture(tile2_tex, UV / tile2_metres).rgb;
	float w = smoothstep(0.4, 0.6, COLOR.a + (dot(t2, vec3(0.3333)) - tile2_mean) * edge_rag);
	vec3 tex = mix(t1, t2, w * step(0.001, COLOR.a));
	float h = haze_share(VERTEX);
	vec3 n_world = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 vl; vec3 vb; vec3 vt; float vp;
	ALBEDO = to_screen(ground_prepare(tex, COLOR.rgb, h, v_sun, v_world, n_world, vl, vb, vt, vp));
	v_skirt = skirt_k(v_world);
	v_lit = vl; v_base = vb; v_tex = vt; v_patch = vp;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
