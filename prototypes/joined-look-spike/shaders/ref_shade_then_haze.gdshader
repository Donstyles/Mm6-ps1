// PROTOTYPE - NOT FOR PRODUCTION
// ref_shade_then_haze: unshaded reference for review finding B3. Inside shade_rect (world x0, z0,
// x1, z1) the lit colour keeps shadow_keep of its light in the renderer's own measure, THEN the
// haze is laid over it, as the record's sentence "colour = texture x (baked light x sun-shadow
// factor), then haze" says. Outside the rect it is the yardstick. Compatibility only.
shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://shaders/screen.gdshaderinc"

uniform sampler2D tile_tex : filter_linear_mipmap, repeat_enable;
uniform float tile_metres = 2.0;
uniform vec3 shadow_keep = vec3(0.30, 0.32, 0.36);
uniform vec4 shade_rect = vec4(0.0);
global uniform vec3 haze_colour;
global uniform float haze_far;
varying vec3 v_world;

// The inverse of engine_light() (Compatibility's cubic), by Newton's method.
vec3 engine_display(vec3 l) {
	vec3 c = clamp(sqrt(max(l, vec3(0.0))), 0.0, 1.0);
	for (int i = 0; i < 8; i++) {
		vec3 f = engine_light(c) - l;
		vec3 d = c * (c * 0.915918033 + 1.364342222) + 0.012522878;
		c = clamp(c - f / d, 0.0, 1.0);
	}
	return c;
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 lit = min(texture(tile_tex, UV / tile_metres).rgb * COLOR.rgb * 2.0, vec3(1.0));
	bool inside = v_world.x > shade_rect.x && v_world.x < shade_rect.z && v_world.z > shade_rect.y && v_world.z < shade_rect.w;
	if (inside) {
		lit = engine_display(engine_light(lit) * shadow_keep);
	}
	float h = clamp(length(VERTEX) / haze_far, 0.0, 1.0);
	ALBEDO = to_screen(mix(lit, haze_colour, h));
}
