// PROTOTYPE - NOT FOR PRODUCTION
// Copied unchanged from prototypes/owners-look-spike/shaders/ for the creature route spike (this line added).
// env_baked_vhaze_form with its tile laid twice, at two scales and turned, mixed by a third, much
// larger sample of the same picture, so a picture's few pale stones cannot be read as an even grid
// (final pass: the court's rubble walls). Lighting, haze and bake are unchanged from
// env_baked_vhaze_form.gdshader (copied from the ADR-0014 spike).
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

#define VERTEX_HAZE
#define PATCH_DYN
#define SKIRT
#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/env_ground_light_form.gdshaderinc"

uniform sampler2D tile_tex : filter_linear_mipmap, repeat_enable;
uniform float tile_metres = 2.0;
uniform float second_scale = 1.618;   // the second laying is this much larger, and turned
uniform float mask_scale = 4.3;       // the mixing sample is this much larger than the first laying
uniform float mask_mean = 0.45;       // rubble.png's mean brightness

void vertex() {
	v_sun = CUSTOM0.r;
	v_haze = CUSTOM0.gba;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv1 = UV / tile_metres;
	vec2 uv2 = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * uv1 / second_scale + vec2(0.37, 0.61);
	vec2 uv3 = uv1 / mask_scale + vec2(0.21, 0.83);
	vec3 t1 = texture(tile_tex, uv1).rgb;
	vec3 t2 = texture(tile_tex, uv2).rgb;
	// the mixing sample's brightness about the picture's mean decides which laying shows
	float m = smoothstep(0.35, 0.65, 0.5 + (dot(texture(tile_tex, uv3).rgb, vec3(0.3333)) - mask_mean) * 4.0);
	vec3 tex = mix(t1, t2, m);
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
