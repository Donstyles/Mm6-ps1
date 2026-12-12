// PROTOTYPE - NOT FOR PRODUCTION
// figure: the dynamic light spike's mover shader (prototypes/dynamic-light-spike/shaders/mover.gdshader)
// with one addition for this spike: a soft per-vertex form term, so a figure is "shaded softly by
// the same light as the world" (art bible, Section 5, a proposal) instead of drawn flat. The term
// darkens the baked light on faces turned from the sun and from the sky, worked per vertex
// (ADR-0002: per-vertex light) after skinning. form_strength 0 gives the mover shader exactly.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;

#include "res://shaders/screen.gdshaderinc"
#include "res://shaders/ground_light.gdshaderinc"

uniform sampler2D skin_tex : filter_linear_mipmap, repeat_enable;
uniform vec2 uv_scale = vec2(1.0);
uniform vec3 baked_light = vec3(0.5);
uniform float form_strength = 0.35;
uniform vec3 sun_dir = vec3(-0.5, 0.7, 0.3);
// For the outline picture: draw the figure solid black.
uniform bool solid_black = false;

varying float v_form;

void vertex() {
	v_sun = 0.0;
	vec3 n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float sun = max(dot(n, normalize(sun_dir)), 0.0);
	float sky = 0.5 + 0.5 * n.y;
	v_form = mix(1.0, 0.55 + 0.3 * sun + 0.3 * sky, form_strength);
}

void fragment() {
	vec3 tex = texture(skin_tex, UV * uv_scale).rgb;
	float h = haze_share(VERTEX);
	vec3 vl; vec3 vb; vec3 vt;
	vec3 a = ground_prepare(tex, baked_light * v_form, h, vl, vb, vt);
	if (solid_black) { a = vec3(0.0); vl = vec3(0.0); vb = vec3(0.0); vt = vec3(0.0); }
	ALBEDO = to_screen(a);
	v_lit = vl; v_base = vb; v_tex = vt;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}
