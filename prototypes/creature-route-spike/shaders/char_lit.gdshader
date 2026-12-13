// PROTOTYPE - NOT FOR PRODUCTION
// char_lit: the plain lit material for routes A and C (written for this spike; not the old flat
// mover). The service's texture is drawn as it is (display values, filtered, mipmapped). Light:
//   the place's shade light at the feet (the same baked figure the ground takes), softer underneath,
//   plus the sun as a soft (wrapped) Lambert term that the sun's shadow map cuts,
//   plus the scene's dynamic lights (the torch) as a wrapped Lambert term.
// The haze is laid on as the place's surfaces lay it (env_ground_light_form's split into a lit part
// and a hazed part), so the creature fades like the ground it stands on. Reads: 1.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;

#include "res://shaders/screen.gdshaderinc"
instance uniform vec3 haze_colour = vec3(0.690, 0.715, 0.655);   // the room's haze colour, set per frame by the game
#include "res://shaders/env_haze.gdshaderinc"

// copied from env_ground_light_form.gdshaderinc (its light() cannot be included alongside ours)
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
varying vec3 v_lit;
varying vec3 v_base;
varying vec3 v_tex;

uniform sampler2D skin_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 shade_light = vec3(0.14);   // the place's baked shade light at the feet (bake units: 0.5 shows the texture as it is)
uniform vec3 sun_light = vec3(0.32);     // what the sun adds on a face turned to it (bake units)
uniform float sun_wrap = 0.35;           // 0 Lambert, 1 half-Lambert
uniform float under_keep = 0.6;          // what a face turned down keeps of the shade light
uniform float torch_wrap = 0.4;
uniform float skin_gain = 1.0;
uniform float skin_sat = 1.0;

varying float v_upw;

void fragment() {
	vec3 t = texture(skin_tex, UV).rgb;
	float g = dot(t, vec3(0.299, 0.587, 0.114));
	t = clamp(mix(vec3(g), t, skin_sat) * skin_gain, 0.0, 1.0);
	float h = haze_share(VERTEX);
	vec3 full = (shade_light + sun_light) * 2.0;           // a face in full sun
	vec3 lit = min(t * full, 1.0);
	vec3 albedo = max(mix(lit, haze_tone_by_room(h), h), 0.004);
	v_lit = to_light(lit) * (1.0 - h) / to_light(albedo);
	v_base = 1.0 - v_lit;
	v_tex = engine_light(t) * (1.0 - h) / engine_light(albedo);
	v_upw = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz).y;
	ALBEDO = to_screen(albedo);
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		float w = clamp((dot(NORMAL, LIGHT) + sun_wrap) / (1.0 + sun_wrap), 0.0, 1.0);
		vec3 shade = shade_light * mix(under_keep, 1.0, 0.5 + 0.5 * v_upw);
		vec3 now = shade + sun_light * 1.15 * w * ATTENUATION;
		vec3 k = pow(now / max(shade_light + sun_light, vec3(0.001)), vec3(2.2));
		DIFFUSE_LIGHT += v_base + v_lit * k;
	} else {
		float f = clamp((dot(NORMAL, LIGHT) + torch_wrap) / (1.0 + torch_wrap), 0.0, 1.0);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * f * v_tex;
	}
}
