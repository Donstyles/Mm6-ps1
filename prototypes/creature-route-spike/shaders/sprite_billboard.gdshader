// PROTOTYPE - NOT FOR PRODUCTION
// sprite_billboard: route B's pre-rendered creature. The game turns the quad to face the eye about
// the up axis only and picks the sheet cell (frame, direction). The cell is cut at half alpha (the
// late-90s way: hard-edged, no blending) and filtered with mipmaps. It is tinted by the light where
// it stands, the same split as char_lit: the place's shade light, the sun (cut by the sun's shadow
// map at the quad), the torch. Its depth is pulled toward the eye by depth_pull metres so the near
// half of the body, drawn on a flat card, is not cut by the floor. Reads: 1.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled, depth_prepass_alpha;

#include "res://shaders/screen.gdshaderinc"
instance uniform vec3 haze_colour = vec3(0.690, 0.715, 0.655);
#include "res://shaders/env_haze.gdshaderinc"

float haze_share(vec3 view_pos) {
	return min(1.0 - exp(-pow(length(view_pos) / haze_reach, haze_curve)), haze_most);
}
const vec3 HAZE_DARK_RGB = vec3(0.03, 0.03, 0.035);
vec3 haze_tone_by_room(float h) {
	vec3 span = haze_near_rgb - HAZE_DARK_RGB;
	float day = clamp(dot(haze_colour - HAZE_DARK_RGB, span) / dot(span, span), 0.0, 1.0);
	float d = h >= haze_most - 1e-4 ? haze_tone_span.y : haze_reach * pow(-log(max(1.0 - h, 1e-6)), 1.0 / haze_curve);
	vec3 tone = mix(haze_near_rgb, haze_far_rgb, smoothstep(haze_tone_span.x, haze_tone_span.y, d));
	return mix(HAZE_DARK_RGB, tone, day);
}

uniform sampler2D sheet : filter_linear_mipmap, repeat_disable;
uniform vec4 cell = vec4(0.0, 0.0, 1.0, 1.0);   // uv offset (xy) and size (zw) of the frame in the sheet
uniform vec3 shade_light = vec3(0.14);
uniform vec3 sun_light = vec3(0.32);
uniform float sprite_lit = 0.5;                  // the bake's own light: what a sprite pixel already holds (bake units)
uniform float sun_facing = 0.75;                 // the sun's share on the card (its own shading is in the picture)
uniform float torch_facing = 0.7;
uniform float depth_pull = 0.9;

varying vec3 v_lit;
varying vec3 v_base;
varying vec3 v_tex;

void vertex() {
	vec4 vp = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * vp;
	vec4 pulled = PROJECTION_MATRIX * vec4(vp.xyz * (max(-vp.z - depth_pull, 0.05) / max(-vp.z, 0.05)), 1.0);
	POSITION.z = pulled.z / pulled.w * POSITION.w;
}

void fragment() {
	vec2 uv = cell.xy + UV * cell.zw;
	vec4 s = texture(sheet, uv);
	if (s.a < 0.5) {
		discard;
	}
	vec3 t = s.rgb * (0.5 / sprite_lit);
	float h = haze_share(VERTEX);
	vec3 full = (shade_light + sun_light) * 2.0;
	vec3 lit = min(t * full, 1.0);
	vec3 albedo = max(mix(lit, haze_tone_by_room(h), h), 0.004);
	v_lit = to_light(lit) * (1.0 - h) / to_light(albedo);
	v_base = 1.0 - v_lit;
	v_tex = engine_light(t) * (1.0 - h) / engine_light(albedo);
	ALBEDO = to_screen(albedo);
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		vec3 now = shade_light + sun_light * sun_facing * 1.15 * ATTENUATION;
		vec3 k = pow(now / max(shade_light + sun_light, vec3(0.001)), vec3(2.2));
		DIFFUSE_LIGHT += v_base + v_lit * k;
	} else {
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * torch_facing * v_tex;
	}
}
