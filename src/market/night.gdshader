shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform float watch_time = 0.;

uniform sampler2D diffuse : filter_linear_mipmap, repeat_enable;
uniform sampler2D stone : filter_linear_mipmap, repeat_enable;
uniform float scale = 1.0;
uniform float glow = 0.0;
uniform bool glass = false;
uniform bool ground = false;
uniform bool path = false;
uniform bool cutout = false;
uniform bool weathered = false;
uniform bool painted = false;
uniform vec3 tint = vec3(1.);
uniform vec4 lamps[20];
uniform float dawn = 0.0;
uniform vec3 player;
uniform vec4 spirit;
uniform float carried = 0.0;
varying vec3 pos;
varying vec3 normal_world;
varying vec3 moonlight;

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	normal_world = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	float moon = max(dot(normal_world, normalize(vec3(-0.45,0.65,-0.65))),0.);
	moonlight = vec3(.071,.098,.124) + moon * vec3(.145,.215,.268);
}

void fragment() {
	vec2 uv = ground ? pos.xz / scale : UV / scale;
	vec4 sample_color = texture(diffuse,uv);
	if(cutout && sample_color.a < .46) discard;
	vec3 albedo = sample_color.rgb * tint;
	if(painted) albedo *= COLOR.rgb;
	vec3 n = normalize(normal_world);
	if (weathered) {
		vec2 grain_uv = vec2(pos.x - pos.z, pos.y + .47 * pos.z) * 1.8;
		float grain = texture(stone,grain_uv).r;
		albedo *= vec3(.54,.57,.60) + grain * .66;
	}
	vec2 at = pos.xz-vec2(94.5,110.);
	float walk = 0.;
	if (ground) {
		float square = length(at*vec2(.87,1.05)) - 7.6;
		float road = abs(at.x - at.y * (at.y < 0. ? .10 : -.03)) - 2.45;
		float edge = min(road,square) + (sample_color.r-.38)*1.6;
		walk = max(1.-smoothstep(-.45,.38,edge), path ? 1.:0.);
		albedo = mix(albedo,texture(stone,pos.xz*.345).rgb * .94,walk);
	}
	float ash = dot(albedo,vec3(.30,.59,.11));
	albedo = mix(vec3(ash),albedo,.53+.32*dawn);
	vec3 light = moonlight + dawn * vec3(.38,.245,.11);

	float d = distance(CAMERA_POSITION_WORLD,pos);
	float flicker = sin(watch_time*6.6) * .042 + sin(watch_time*11.3)*.035;
	vec3 warm = vec3(1.,.62,.33);

	// Broken reflections on damp paving, strongest at grazing angles.
	vec3 view_ray = normalize(CAMERA_POSITION_WORLD-pos);
	float sheen = 0.;
	float heat = 0.;
	float cold = 0.;
	if (d < 49.) {
		for(int i=0;i<20;i++){
			vec3 diff = lamps[i].xyz - pos;
			float ds = dot(diff,diff);
			float radiance = lamps[i].w * max(0.,1.0-ds*.024) / (3.4+ds*2.85);
			vec3 l = diff * inversesqrt(ds+.001);
			if (ground && ds < 36.) {
				vec3 halfway = normalize(view_ray+l);
				sheen += max(0.,radiance)*pow(max(0.,dot(n,halfway)),22.);
			}
			radiance *= .16+.84*max(0.,dot(n,l));
			heat += max(0.,radiance);
			cold += max(0.,-radiance);
		}
		vec3 blue = spirit.xyz - pos;
		float dist_sq = dot(blue,blue);
		light += vec3(.18,.39,.45)*spirit.w*max(0.,1.-dist_sq*.038)/(1.+dist_sq);
		vec3 rel = player - pos;
		heat += carried / (1.8 + dot(rel,rel));
	}
	light += vec3(.23,.48,.56) * cold * (.7+.1*sin(watch_time*2.7));
	light += warm * heat * (.59 + flicker);
	if(ground){
		// Darken where the counters and fire bowls meet the street.
		vec2 local = mat2(vec2(.9946,-.104),vec2(.104,.9946))*at;
		vec2 q = abs(vec2(abs(local.x)-4.95,abs(local.y)-2.2))-vec2(.63,1.55);
		float shadow = 1.-smoothstep(-.3,1.25,max(q.x,q.y));
		if(local.x<0. || local.y>0.) light *= 1.-.73*shadow;
		light *= 1.-.48*(1.-smoothstep(.15,.83,abs(abs(local.x)-3.05)))*(1.-smoothstep(.2,1.2,abs(local.y-5.8)));
	}
	vec3 col = albedo * light;
	if (ground) {
		float pools = smoothstep(.28,.50,texture(stone,pos.xz*.19).r);
		float wet = pools * smoothstep(.24,.5,albedo.r) * walk;
		col += wet * (warm * sheen * .6 + vec3(.05,.08,.105)*pow(1.-abs(dot(n,view_ray)),3.));
	}
	// Soft shoulder for lamp highlights, preserving the colour of the dye.
	col = min(col,vec3(.50)) + .5*(1.-exp(-2.*max(vec3(0.),col-.5)));
	if(glow>0.) col = mix(col,mix(COLOR.rgb,albedo,.28)*(.87+flicker),glow);
	if (glass) {
		// Each pane uses the lantern lathe's UV span. Soot collects at the cap.
		vec2 pane = UV / vec2(.23,.85);
		float grime = texture(stone,pos.xy*.46+pos.z*.29).r;
		float wick = 1.-smoothstep(.02,.63,length(pane-vec2(.5,.42+flicker)));
		col *= (.35+.52*grime+.55*wick)*(1.-.52*smoothstep(.7,1.,pane.y));
		col += vec3(.23,.25,.14)*wick*wick;
	}
	float haze = 1.0-exp(-pow(d*.035,1.72));
	vec3 mist = mix(vec3(.155,.211,.242),vec3(.50,.37,.31),dawn);
	ALBEDO = mix(col,mist,haze);
}
