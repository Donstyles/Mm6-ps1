shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float running = 0.;
uniform sampler2D pattern : repeat_enable, filter_linear_mipmap;
void fragment() {
	vec2 at = UV*vec2(.82,2.4);
	float f = texture(pattern,at+vec2(TIME*.03,-TIME*running*.72)).r;
	f += texture(pattern,at*1.72+vec2(-TIME*.06,-TIME*running*1.12)).b;
	float foam = smoothstep(.61,.87,f+running*.14);
	ALBEDO = mix(vec3(.036,.103,.124),vec3(.39,.8,.82),foam)*(.52+.48*running);
}
