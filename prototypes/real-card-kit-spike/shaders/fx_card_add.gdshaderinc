// PROTOTYPE - NOT FOR PRODUCTION
// fx_card_add body: R79's added-light fight card (fire, sparks, magic), ADR-0002 Decisions 9 and
// 10. Plain, faces the view, soft edge from a small filtered texture, blend_add, writes no depth.
// Takes no light, by design. Haze: scaled by (1 - h), never mixed toward the haze colour
// (Decision 9); h from env_haze. Fade: `fade` x the instance/vertex colour's alpha.
//   #define FADE_FROM_INSTANCE: `fade` is an instance uniform (one shared material for every card);
//   otherwise a material uniform (a material per card). Criterion 19 (d) compares the two.
// The including shader gives shader_type and render_mode (unshaded, blend_add, depth_draw_never,
// cull_disabled, shadows_disabled): Godot takes them only from the .gdshader file itself.
// Compatibility first. Reads: 1.

#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/env_haze.gdshaderinc"

uniform sampler2D card_tex : filter_linear_mipmap;
uniform vec3 colour = vec3(1.0, 0.55, 0.2);
#ifdef FADE_FROM_INSTANCE
instance uniform float fade = 1.0;
#else
uniform float fade = 1.0;
#endif
varying float v_fade;

void vertex() {
	// Face the view: keep the card's own position and scale, take the eye's axes.
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
			INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	v_fade = COLOR.a;
}

void fragment() {
	float a = texture(card_tex, UV).a * fade * v_fade;
	float h = haze_share(VERTEX);
	ALBEDO = to_screen(colour * (1.0 - h) * a);
}
