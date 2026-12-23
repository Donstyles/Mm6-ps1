shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float watch_time = 0.;
varying float light;

void vertex() {
	float id = INSTANCE_CUSTOM.x;
	float t = watch_time*(.75+id*.53) + id*124.;
	float angle = t*2.7;
	vec3 leaf = VERTEX;
	leaf.xy = mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle))) * leaf.xy;
	leaf.z = leaf.y*sin(t*3.);
	leaf.x += 1.48*sin(t) + .64*cos(t*.62);
	leaf.z += .51*sin(t*1.3);
	leaf.y += 8.-mod(t*.82,8.5);
	VERTEX = leaf;
	light = (.55+.35*sin(t))*(1.-smoothstep(12.,38.,length(MODELVIEW_MATRIX[3].xyz)));
}
void fragment() {
	vec2 p = UV*2.-1.;
	if(abs(p.x)+abs(p.y)>.96 || light<.008) discard;
	ALBEDO = vec3(.96,.41,.068)*light;
}
