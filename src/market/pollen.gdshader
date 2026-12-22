shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float flight;
void fragment() {
	vec2 p = (UV-.5)*2.;
	float r = length(p);
	if (r>1.) discard;
	float band = step(.93,r) + step(abs(r-(1.-flight)),.028);
	float motif = step(.83,cos(atan(p.y,p.x)*8.)) * step(.74,r);
	ALBEDO = mix(vec3(.64,.06,.24),vec3(1.,.75,.31),min(1.,band+motif));
	ALPHA = .29+min(1.,band+motif)*.67;
}
