// PROTOTYPE - NOT FOR PRODUCTION
// Copied unchanged from prototypes/owners-look-spike/shaders/ for the creature route spike (this line added).
// The far layer behind the court's far wall (judgement D 2): a hill or tree line as a flat outline
// in the haze's far tone, as the art bible allows for a far thing. Unlit: one colour, mixed toward the
// haze tone at its distance, paler toward its foot.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

#include "res://shaders/screen.gdshaderinc"

uniform vec3 base_rgb = vec3(0.30, 0.34, 0.28);
uniform vec3 tone_rgb = vec3(0.71, 0.73, 0.67);
uniform float k_top = 0.66;
uniform float k_foot = 0.85;
uniform float y_foot = 0.0;
uniform float y_top = 16.0;

varying vec3 w_pos;

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float k = mix(k_foot, k_top, smoothstep(y_foot, y_top, w_pos.y));
	ALBEDO = to_screen(mix(base_rgb, tone_rgb, k));
}
