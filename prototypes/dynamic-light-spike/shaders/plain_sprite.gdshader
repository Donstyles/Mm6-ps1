// PROTOTYPE - NOT FOR PRODUCTION
// plain_sprite: the look test's leaf spray (spatial_env_sprite) cut down: a cut-out that turns to
// face the eye, its corners stored at its centre with their offsets in UV2. Unshaded: no light.
shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform;
#include "res://shaders/screen.gdshaderinc"
uniform sampler2D card_tex : filter_nearest, repeat_disable;
uniform float cut_threshold = 0.5;
global uniform vec3 haze_colour;
global uniform float haze_far;
void vertex() {
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz + vec3(UV2, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	vec4 t = texture(card_tex, UV);
	vec3 lit = min(t.rgb * COLOR.rgb * 2.0, vec3(1.0));
	ALBEDO = to_screen(mix(lit, haze_colour, clamp(length(VERTEX) / haze_far, 0.0, 1.0)));
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = cut_threshold;
}
