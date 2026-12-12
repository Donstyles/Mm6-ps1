// PROTOTYPE - NOT FOR PRODUCTION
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
// 0: scaled by (1 - h) (the review's rule); 1: mixed toward the haze colour (Decision 9 read literally).
uniform int haze_form = 0;
global uniform vec3 haze_colour;
global uniform float haze_far;
varying float v_fade;

void vertex() {
	// Face the view: keep the card's own position and scale, take the eye's axes.
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
			INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	v_fade = COLOR.a;
}

void fragment() {
	float a = texture(card_tex, UV).a * fade * v_fade;
	float h = clamp(length(VERTEX) / haze_far, 0.0, 1.0);
	vec3 c = haze_form == 0 ? colour * (1.0 - h) : mix(colour, haze_colour, h);
	ALBEDO = to_screen(c * a);
}
