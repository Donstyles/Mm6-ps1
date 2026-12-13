// PROTOTYPE - NOT FOR PRODUCTION
// Copied unchanged from prototypes/owners-look-spike/shaders/ for the creature route spike (this line added).
// Copied unchanged from prototypes/adr-probes/adr-0014/spike/shaders/ (SKIRT on) for the owner's look (this line added).
// env_baked_vhaze_form (fourth pass): env_baked_vhaze on env_ground_light_form with PATCH_DYN, so the
// foot patch also darkens what the party's light adds. No other change.
// env_baked_vhaze: the same grounded surface with VERTEX_HAZE: haze colour per vertex from CUSTOM0.gba (M5).
// env_baked: ADR-0002's spatial_env_baked as the record specifies it: a grounded world surface
// (floor, wall, ceiling) with the joined include (record's light function, shade patch).
// Reads: 1 tile + 2 x mover_count (patch).
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

#define VERTEX_HAZE
#define PATCH_DYN
#define SKIRT
#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/env_ground_light_form.gdshaderinc"

uniform sampler2D tile_tex : filter_linear_mipmap, repeat_enable;
uniform float tile_metres = 2.0;

void vertex() {
	v_sun = CUSTOM0.r;
	v_haze = CUSTOM0.gba;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 tex = texture(tile_tex, UV / tile_metres).rgb;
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
