shader_type sky;
uniform float watch_time = 0.;
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap;
uniform float dawn = 0.;
void sky() {
	vec3 v = EYEDIR;
	vec2 p = v.xz / max(.06,v.y+.13);
	float h = smoothstep(-.05,.65,v.y);
	vec3 horizon = mix(vec3(.145,.195,.306),vec3(.78,.45,.255),dawn);
	vec3 col = mix(horizon,vec3(.015,.028,.083)+dawn*vec3(.21,.22,.29),h);
	vec2 stars = floor(p*76.);
	float r = fract(sin(dot(stars, vec2(34.15,71.73)))*4564.96);
	col += vec3(.76,.82,1.)*step(.997,r)*h*(1.-dawn)*(1.-smoothstep(.06,.27,length(fract(p*76.)-.5)));
	float moon = distance(v,normalize(vec3(-.305,.37,-1.)));
	col += vec3(.67,.79,.92)*(.17*exp(-moon*10.)+.95*(1.-smoothstep(.044,.045,moon)));
	vec2 drift = vec2(watch_time*.001,0.);
	float cloud = texture(clouds,p*.15+drift).r*.74 + texture(clouds,p*.51+drift).r*.26;
	col = mix(col,vec3(.12,.16,.245)+dawn*vec3(.25,.18,.13),smoothstep(.34,.72,cloud)*h*.9);
	COLOR = col;
}
