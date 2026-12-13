// PROTOTYPE - NOT FOR PRODUCTION
// fx_probe_instance: does a per-instance shader uniform (`instance uniform`) compile and reach the
// shader under Compatibility in 4.7.2? An added card whose fade comes from it. Reads: 1.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

#include "res://shaders/screen.gdshaderinc"

uniform sampler2D card_tex : filter_linear_mipmap;
uniform vec3 colour = vec3(1.0, 0.55, 0.2);
instance uniform float fade = 1.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
			INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	float a = texture(card_tex, UV).a * fade;
	ALBEDO = to_screen(colour * a);
}
