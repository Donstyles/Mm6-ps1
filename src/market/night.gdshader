shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform float watch_time = 0.;

uniform sampler2D diffuse : filter_linear_mipmap, repeat_enable, source_color;
uniform sampler2D stone : filter_linear_mipmap, repeat_enable, source_color;
uniform float scale = 1.0;
uniform float glow = 0.0;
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
	moonlight = vec3(.165,.193,.31) + moon * vec3(.22,.3,.44);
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
	vec3 light = moonlight + dawn * vec3(.38,.245,.11);

	float d = distance(CAMERA_POSITION_WORLD,pos);
	float flicker = sin(watch_time*6.6) * .042 + sin(watch_time*11.3)*.035;
	vec3 warm = vec3(1.,.57,.235);

	float heat = 0.;
	float cold = 0.;
	if (d < 49.) {
		for(int i=0;i<20;i++){
			vec3 diff = lamps[i].xyz - pos;
			float ds = dot(diff,diff);
			float radiance = lamps[i].w * max(0.,1.0-ds*.008) / (1.68+ds*1.49);
			vec3 l = diff * inversesqrt(ds+.001);
			radiance *= .16+.84*max(0.,dot(n,l));
			heat += max(0.,radiance);
			cold += max(0.,-radiance);
		}
		vec3 blue = spirit.xyz - pos;
		float dist_sq = dot(blue,blue);
		light += vec3(.042,.56,.81)*spirit.w*max(0.,1.-dist_sq*.038)/(1.+dist_sq);
		vec3 rel = player - pos;
		heat += carried / (1.8 + dot(rel,rel));
	}
	light += vec3(.09,.68,1.) * cold * (.7+.1*sin(watch_time*2.7));
	light += warm * heat * (.82 + flicker);
	if(ground){
		// Darken where the counters and fire bowls meet the street.
		vec2 local = mat2(vec2(.9946,-.104),vec2(.104,.9946))*at;
		vec2 q = abs(vec2(abs(local.x)-4.95,abs(local.y)-2.2))-vec2(.63,1.55);
		float shadow = 1.-smoothstep(-.3,1.25,max(q.x,q.y));
		if(local.x<0. || local.y>0.) light *= 1.-.73*shadow;
		light *= 1.-.48*(1.-smoothstep(.15,.83,abs(abs(local.x)-3.05)))*(1.-smoothstep(.2,1.2,abs(local.y-5.8)));
	}
	vec3 col = albedo * light;
	// Soft shoulder for lamp highlights, preserving the colour of the dye.
	col = min(col,vec3(.50)) + .5*(1.-exp(-2.*max(vec3(0.),col-.5)));
	if(glow>0.) col = mix(col,albedo*(1.+flicker),glow);
	float haze = 1.0-exp(-pow(d*.025,1.55));
	vec3 mist = mix(vec3(.104,.151,.244),vec3(.50,.37,.31),dawn);
	ALBEDO = mix(col,mist,haze);
}
