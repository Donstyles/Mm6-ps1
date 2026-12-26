shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform vec3 ambient = vec3(.38,.47,.54);
uniform float shine = 0.0;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	if (!FRONT_FACING) n = -n;
	float fleck = fract(sin(dot(floor(local * 125.), vec3(19.2, 45.7, 86.8))) * 7142.1);
	vec3 sun = normalize(vec3(-.44, .7, .56));
	vec3 rim = normalize(vec3(.82, .37, -.32));
	vec3 dye = mix(vec3(dot(COLOR.rgb, vec3(.3,.59,.11))), COLOR.rgb, .68);
	float glint = pow(max(dot(n, normalize(sun + VIEW)), 0.), 18.);
	vec3 light = vec3(.34,.38,.53) + vec3(.87,.75,.55) * max(dot(n,sun),0.);
	light += vec3(.46,.51,.71) * max(dot(n,rim),0.);
	vec3 finish = dye * light * (.88 + .13 * fleck) + vec3(.44,.38,.31)*glint;
	ALBEDO = mix(finish * ambient + vec3(.15,.16,.17)*glint, COLOR.rgb * .92, shine);
}
