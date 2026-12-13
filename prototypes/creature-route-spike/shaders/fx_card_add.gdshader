// PROTOTYPE - NOT FOR PRODUCTION
// Copied unchanged from prototypes/owners-look-spike/shaders/ for the creature route spike's skin B look clip (this line added).
// Copied unchanged from prototypes/figure-route-spike/shaders/ for the owner's look (this line added).
// Copied unchanged from prototypes/joined-look-spike/shaders/ for the figure route spike's third pass.
// fx_card_add: R79's added-light fight card (fire, sparks, magic). Plain, faces the view, soft
// edge from a small filtered texture, blend_add, writes no depth. Takes no light, by design.
// Reads: 1. Fade: material uniform `fade` x the instance/vertex colour's alpha (MultiMesh).
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

#include "res://shaders/screen.gdshaderinc"

uniform sampler2D card_tex : filter_linear_mipmap;
uniform vec3 colour = vec3(1.0, 0.55, 0.2);
uniform float fade = 1.0;
// Third pass (judgement F 2, the "changed" hit only): the core paler than the rim. 0: as decided.
uniform float core_mix = 0.0;
uniform vec3 core_colour = vec3(1.0, 0.9, 0.62);
// 0: scaled by (1 - h) (the review's rule); 1: mixed toward the haze colour (Decision 9 read literally).
uniform int haze_form = 0;
uniform int quarter = 0;   // the picture turned by this many quarter turns (a different one each hit)
global uniform vec3 haze_colour;
// Second pass: the haze share is env_haze's (ADR-0002 Decision 9), as in env_ground_light_form.
#include "res://shaders/env_haze.gdshaderinc"
varying float v_fade;

void vertex() {
	// Face the view: keep the card's own position and scale, take the eye's axes.
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
			INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	v_fade = COLOR.a;
}

void fragment() {
	float qa = float(quarter) * 1.5707963;
	vec2 uv = mat2(vec2(cos(qa), sin(qa)), vec2(-sin(qa), cos(qa))) * (UV - 0.5) + 0.5;
	float a = texture(card_tex, uv).a * fade * v_fade;
	float h = min(1.0 - exp(-pow(length(VERTEX) / haze_reach, haze_curve)), haze_most);
	float tex_a = texture(card_tex, uv).a;
	vec3 base = mix(colour, core_colour, core_mix * smoothstep(0.35, 0.95, tex_a));
	vec3 c = haze_form == 0 ? base * (1.0 - h) : mix(base, haze_colour, h);
	ALBEDO = to_screen(c * a);
}
