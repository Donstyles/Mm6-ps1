// PROTOTYPE - NOT FOR PRODUCTION
// fx_card_mix: R79's see-through fight card (dust, smoke), way A of M3 (c): plain (unshaded),
// faces the view, blend_mix, writes no depth. The place's light at the card's spot is handed in
// when the card is made (`place_light`, as a vertex colour would hold it); dynamic lights do not
// reach it. Haze: colour mixed toward the haze colour, see-through value kept (Decision 9); h and
// the colour from env_haze. Fade: material uniform `fade` x instance/vertex colour alpha.
// Compatibility first. Reads: 1.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/env_haze.gdshaderinc"

uniform sampler2D card_tex : filter_linear_mipmap;
uniform vec3 colour = vec3(0.5, 0.48, 0.45);
uniform vec3 place_light = vec3(0.5);
uniform float fade = 1.0;
varying float v_fade;
varying vec3 v_tint;   // instance/vertex colour's rgb tints the card

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
			INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	v_fade = COLOR.a;
	v_tint = COLOR.rgb;
}

void fragment() {
	float a = texture(card_tex, UV).a * fade * v_fade;
	float h = haze_share(VERTEX);
	vec3 lit = min(colour * v_tint * place_light * 2.0, vec3(1.0));
	ALBEDO = to_screen(mix(lit, haze_tone(VERTEX), h));
	ALPHA = a;
}
