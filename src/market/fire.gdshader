shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
uniform float watch_time = 0.;
uniform float phase;
uniform float intensity = 1.;
uniform bool halo;
uniform vec3 hue = vec3(1.,.45,.095);
void vertex(){
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p = UV * 2. - 1.;
	float time = watch_time*5. + phase;
	float a = 0.;
	vec3 c = hue;
	if (halo) {
		a = pow(max(0.,1.-length(p)),3.)*.63;
	} else {
		float y = 1.-UV.y;
		float fire = 0.;
		// Split the flame above the coals into separately moving tongues.
		for(int i=0;i<5;i++){
			float k = float(i)-2.;
			float t = time*(1.17+.08*k)+k*5.;
			float h = .95-.207*abs(k)+.088*sin(1.24*t);
			float v = y/h;
			float x = p.x-.215*k*(1.-.39*v);
			x += v*(.14*sin(v*8.-t)+.076*sin(13.*v-t*1.4))-.12*v*v;
			float w = (.44-.065*abs(k))*(1.-v)*(.94+.18*sin(16.*v-t));
			float f = 1.-smoothstep(.0,1.,abs(x)/max(.001,w));
			fire += f*(1.-smoothstep(.57,1.,v));
		}
		fire *= smoothstep(.036,.103,y);
		c = mix(vec3(1.,.112,.013),hue,smoothstep(.04,.44,fire));
		c = mix(c,vec3(1.,.97,.52),smoothstep(.48,1.3,fire));
		a = fire*1.94;
		for(int i=0;i<5;i++){
			float k = float(i);
			float t = fract(watch_time*(.6+k*.063)+phase+k*.313);
			vec2 ember = vec2(.31*sin(k*3.+t*4.)+.24*t*t, .32-t*1.3);
			a += (1.-smoothstep(.005,.033,length(p-ember)))*(1.-t);
		}
	}
	ALBEDO = c;
	ALPHA = clamp(a*intensity*(1.+.055*sin(time*1.7)),0.,1.);
}
