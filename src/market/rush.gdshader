shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float watch_time = 0.;
uniform float span;
void fragment() {
	float edge = smoothstep(.44,.49,abs(UV.x-.5));
	float step_line = fract(UV.y*span*.62+abs(UV.x-.5)*.8+watch_time*1.72);
	float arrow = smoothstep(.87,.93,step_line);
	float heat = max(edge,arrow*.7);
	ALBEDO = mix(vec3(1.,.055,.012),vec3(1.,.73,.19),heat);
	ALPHA = .24+.59*heat+.062*sin(watch_time*16.);
}
