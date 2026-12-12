// PROTOTYPE - NOT FOR PRODUCTION
// ref_shadow_spike (copy of the soft-shadow spike's first-form shader, the patch reference; tile read as UV / 2 here). grounded: ADR-0002 Decision 7's grounded surface (tile times baked vertex light, takes only
// the sun's shadow, scaled by the baked sun share s and by the haze), plus a trial soft patch
// under each mover where the sun does not reach (scaled by 1 - s).
// Written for the soft-shadow spike by the project's agent.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

#include "res://shaders/screen.gdshaderinc"

uniform sampler2D tile_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 shadow_keep = vec3(0.30, 0.32, 0.36);
const float BAKE_RANGE = 2.0;

global uniform vec3 haze_colour;
global uniform float haze_far;
// Up to 16 movers, a 16 by 2 float texture. Row 0: feet x, y, z and the patch's radius along
// the facing. Row 1: facing x, z, radius across, strength.
global uniform sampler2D mover_feet : filter_nearest;
global uniform int mover_count;
global uniform float patch_on;
// Height above or below the feet at which the patch has gone.
global uniform float patch_reach_h;

varying float v_sun;
varying float v_clear;
varying vec3 v_world;
varying float v_patch;

void vertex() {
	v_sun = CUSTOM0.r;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// How much of a full shade the movers' patches put on this point: 0 to 1.
float patch_cover(vec3 p, vec3 n) {
	float cover = 0.0;
	for (int i = 0; i < 16; i++) {
		if (i >= mover_count) {
			break;
		}
		vec4 a = texelFetch(mover_feet, ivec2(i, 0), 0);
		vec4 b = texelFetch(mover_feet, ivec2(i, 1), 0);
		vec2 d = p.xz - a.xz;
		float u = dot(d, b.xy) / a.w;
		float v = dot(d, vec2(-b.y, b.x)) / b.z;
		float k = 1.0 - smoothstep(0.3, 1.0, length(vec2(u, v)));
		k *= 1.0 - smoothstep(0.05, patch_reach_h, abs(p.y - a.y));
		cover = max(cover, k * b.w);
	}
	// Only on faces that look up: a wall beside the feet takes none.
	return cover * smoothstep(0.5, 0.9, n.y);
}

void fragment() {
	vec3 rgb = min(texture(tile_tex, UV / 2.0).rgb * COLOR.rgb * BAKE_RANGE, vec3(1.0));
	float h = clamp(length(VERTEX) / haze_far, 0.0, 1.0);
	rgb = mix(rgb, haze_colour, h);
	v_clear = 1.0 - h;
	vec3 world_n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	// The patch is applied in light(), in the same measure as the sun's shadow.
	v_patch = patch_on * patch_cover(v_world, abs(world_n)) * (1.0 - v_sun) * v_clear;
	ALBEDO = to_screen(rgb);
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}

void light() {
	float cut = v_sun * v_clear * (1.0 - ATTENUATION);
	DIFFUSE_LIGHT += mix(vec3(1.0), shadow_keep, cut) * mix(vec3(1.0), shadow_keep, v_patch);
}
