// Draws: a see-through card with the place's light handed in and NO light function: the reference the
// lit card is judged against (ADR-0002 Decision 5's "unshaded card with the place's light handed in").
// Texture reads: one. Used by: tests/picture/render_see_through_card_lit_picture.gd only (never in the game).
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, skip_vertex_transform;

#define HAZE_FROM_INSTANCE
#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"

uniform sampler2D card_tex : filter_linear_mipmap, repeat_disable, hint_default_white;
instance uniform vec3 baked_light = vec3(0.5);

void vertex() {
	vec3 centre = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	VERTEX = centre + vec3(VERTEX.xy * size, 0.0);
}

void fragment() {
	vec4 texel = texture(card_tex, UV);
	float h = haze_amount(length(VERTEX));
	vec3 lit = min(texel.rgb * baked_light * 2.0, vec3(1.0));
	ALBEDO = to_screen(mix(lit, haze_room_rgb(), h));
	ALPHA = texel.a;
}
