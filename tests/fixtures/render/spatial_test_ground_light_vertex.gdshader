// A grounded surface lit only by dynamic lights, its texture the mesh's vertex colour (story 017's
// torch view over story 013's stand-in corridor). No haze (h 0), no sun, neutral bake.
// Texture reads: none. Used by: tests/picture/views/torch_corridor_view.gd only (never in the game).
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;

#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_ground_light.gdshaderinc"

void fragment() {
	vec3 vt;
	vec3 albedo = ground_prepare(COLOR.rgb, vec3(0.5), vec3(0.0), 0.0, vt);
	v_tex = vt;
	ALBEDO = to_screen(albedo);
}
