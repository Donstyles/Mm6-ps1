// PROTOTYPE - NOT FOR PRODUCTION
// env_baked_fixture_no_torch_patch: information only: the patch left out of a dynamic light's
// call of light() while the sun's call keeps it. It cannot fail Criterion 25's torch line (a
// lower bound); the record leaves this fault to Criterion 16 (b)'s share under the torch.
// Compatibility first (the kit runs gl_compatibility only). Reads: 1 tile + the patch and skirt loops.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

#define FIXTURE_NO_TORCH_PATCH
#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/env_ground_light.gdshaderinc"

uniform sampler2D tile_tex : filter_linear_mipmap, repeat_enable;
uniform float tile_metres = 2.0;

void vertex() {
	v_sun = CUSTOM0.r;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 tex = texture(tile_tex, UV / tile_metres).rgb;
	vec3 n_world = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 vl; vec3 vb; vec3 vt; float vp; float vs;
	ALBEDO = to_screen(ground_prepare(tex, COLOR.rgb, VERTEX, v_sun, v_world, n_world, vl, vb, vt, vp, vs));
	v_lit = vl; v_base = vb; v_tex = vt; v_patch = vp; v_skirt = vs;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
