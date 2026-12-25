shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform sampler2D soot : filter_linear_mipmap, repeat_enable;
uniform float watch_time;
uniform float phase;

void vertex() {
	// Keep the column upright when the player looks down from the steps.
	vec3 across = normalize(cross(vec3(0.,1.,0.),INV_VIEW_MATRIX[2].xyz));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(across,0.),vec4(0.,1.,0.,0.),
			vec4(cross(across,vec3(0.,1.,0.)),0.),MODEL_MATRIX[3]);
}

void fragment() {
	float h = 1.-UV.y;
	float t = watch_time*.18+phase;
	float x = UV.x-.5-h*(.13+.095*sin(t*3.-h*6.));
	vec2 flow = vec2(x,h-t);
	float curl = texture(soot,flow*.41).r-.34;
	float plume = 1.-smoothstep(.0,.08+.25*h,abs(x+curl*.33));
	float wisp = smoothstep(.18,.48,texture(soot,flow*.72+curl*.15).r);
	float fade = 1.-smoothstep(12.,32.,length(VERTEX));
	ALBEDO = mix(vec3(.48,.29,.15),vec3(.22,.25,.27),smoothstep(.02,.38,h));
	ALPHA = plume*wisp*.46*smoothstep(.0,.14,h)*(1.-h)*fade;
}
