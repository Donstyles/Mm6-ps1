// Draws a grounded floor lit only by dynamic lights, through the shared include (story 017's
// picture test): no sun, no bake beyond the neutral 0.5, the haze from the global figures.
// Texture reads: none. Used by: tests/picture/render_dynamic_light_picture.gd only (never in the game).
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;

#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"
#include "res://src/render/shaders/env_ground_light.gdshaderinc"

uniform vec3 tex_rgb = vec3(0.5);
// The baked light: 0.5 is "no bake" (the bake is read as light x 2).
uniform vec3 bake_rgb = vec3(0.5);

void fragment() {
	float dist = length(VERTEX);
	float h = haze_amount(dist);
	vec3 vt;
	vec3 albedo = ground_prepare(tex_rgb, bake_rgb, haze_tone(dist), h, vt);
	v_tex = vt;
	float fp;
	float fk;
	ground_feet(INV_VIEW_MATRIX, VERTEX, NORMAL, 0.0, fp, fk);
	v_patch = fp;
	v_skirt = fk;
	ALBEDO = to_screen(albedo);
}
