shader_type sky;
uniform float watch_time = 0.;
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap;
uniform float dawn = 0.;
void sky() {
	vec3 v = EYEDIR;
	vec2 p = v.xz / max(.06,v.y+.13);
	float h = smoothstep(-.04,.59,v.y);
	vec3 horizon = mix(vec3(.155,.211,.242),vec3(.78,.45,.255),dawn);
	vec3 col = mix(horizon,vec3(.019,.032,.05)+dawn*vec3(.21,.22,.29),h);
	vec2 drift = vec2(watch_time*.001,0.);
	float cloud = texture(clouds,p*.15+drift).r*.74 + texture(clouds,p*.51+drift*1.6).r*.26;
	float veil = smoothstep(.24,.45,cloud);
	float moon = distance(v,normalize(vec3(-.305,.37,-1.)));
	float halo = .36*exp(-moon*7.)+.64*(1.-smoothstep(.024,.027,moon));
	col += vec3(.75,.85,.89)*halo*(1.-dawn);
	COLOR = mix(col,vec3(.054,.078,.099)+dawn*vec3(.31,.26,.23),veil*h);
}
