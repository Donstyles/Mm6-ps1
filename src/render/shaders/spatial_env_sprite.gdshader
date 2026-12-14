// Draws: grounded leaf sprays of tree crowns and bushes, turned to face the eye, so a crown is a soft
// mass from every side and never shows a card edge-on (after the look test's spatial_env_sprite).
// Every corner of a spray is stored at its centre; UV2 holds how far each corner stands out along the
// eye's right and up, in metres. Cut where the coverage falls under cut_threshold
// (ALPHA_SCISSOR_THRESHOLD, never blended: ADR-0002 Decision 10). Under the bake's light (the vertex
// colour, light x 2, one value at the centre), sunk into the room's haze, lit only through the shared
// light() of env_ground_light.gdshaderinc (Decisions 5 and 7): it takes a mover's shadow where the
// bake found sun, and a dynamic light as if it faced the eye, which suits a soft mass of leaves. It
// takes no shade patch or skirt: its normal is the eye's, not a ground's (NO_PATCH). With nothing
// casting and no dynamic light it draws exactly what an unshaded spray would.
// The quad must be wound with its front face to the eye (ADR-0002 Guidelines): wound the other way the
// engine turns its normal round and no dynamic light reaches it.
// Texture reads: one (the spray) and the flecks' three. Cost: about 40 ALU for the haze and the
// split. Used by: tree crowns, bushes. Target: Compatibility; compiles under Mobile and Forward+. Mesh: UV across the spray, UV2
// the corner offsets, vertex colour the bake (alpha the flecks' weight), ARRAY_CUSTOM0 as RGBA float (r: s,
// gba: the room's haze colour), a custom box covering the sprays' reach. It does not sway; if leaves
// come to sway, from world_time.
// ARRAY_CUSTOM1 as R float: the corner's sun_keep, three 1/255 steps packed (0, or no CUSTOM1: shadow_keep).
shader_type spatial;
render_mode cull_disabled, skip_vertex_transform, ambient_light_disabled, specular_disabled;

#define HAZE_FROM_VERTEX
#define NO_PATCH
#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"
#include "res://src/render/shaders/env_dapple.gdshaderinc"
#include "res://src/render/shaders/env_ground_light.gdshaderinc"

// The spray, a display value: no colour hint (ADR-0002 Decision 3). Filtered as the look test had it.
uniform sampler2D card_tex : filter_linear_mipmap, repeat_disable, hint_default_white;
// Coverage below this is cut away.
uniform float cut_threshold : hint_range(0.0, 1.0) = 0.5;

// The way a spray faces, in view space: toward the eye.
const vec3 TO_EYE = vec3(0.0, 0.0, 1.0);

void vertex() {
	// The flecks are read at the spray's centre plus its corner's own offset, so they turn with the
	// spray and never slide across it as the eye moves.
	DAPPLE_SET_AT((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
	v_dapple_at += UV2;
	// To view space by hand, then out along the eye's own right and up.
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz + vec3(UV2, 0.0);
	NORMAL = TO_EYE;
	// The baked share of sun and the corner's sun_keep, and the room's haze colour, carried on.
	GROUND_SET_SUN(CUSTOM0, CUSTOM1);
	HAZE_SET_ROOM(CUSTOM0);
}

void fragment() {
	vec4 texel = texture(card_tex, UV);
	float h = haze_amount(length(VERTEX));
	vec3 vt;
	vec3 vl;
	vec3 vb;
	vec3 albedo = ground_prepare_sun(texel.rgb, dapple_bake(COLOR.rgb, COLOR.a, v_dapple_at), haze_room_rgb(), h, vt, vl, vb);
	v_tex = vt;
	v_lit = vl;
	v_base = vb;
	// No patch and no skirt on a spray (NO_PATCH): light() reads both, so both are written.
	v_patch = 0.0;
	v_skirt = 0.0;
	ALBEDO = to_screen(albedo);
	ALPHA = texel.a;
	ALPHA_SCISSOR_THRESHOLD = cut_threshold;
}
