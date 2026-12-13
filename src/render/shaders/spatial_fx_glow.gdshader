// Draws: a place's glow cards, plain (ADR-0002 Decision 5): a brazier's glow, a lit window, a flame,
// added onto the picture. The vertex colour tints the card and sets its strength (0.5 is its own
// value); the tile's alpha shapes it. It takes no light and no shadow: it adds light of its own. In
// the haze it is only scaled by (1 - h), never mixed toward the haze colour (Decision 9), so it never
// shines through the air and never greys. Drawn after water, falls and mist
// (RenderPriorities.GLOW, Decision 10). It does not flicker (lead decision 10: no plain shader
// animates yet; if it comes to, from world_time; a light's own flicker is the game code's).
// Texture reads: one. Cost: about 40 ALU for the haze; one added layer. Used by: braziers, lit
// windows, fires baked into a place. Target: Compatibility; compiles under Mobile and Forward+.
// Mesh: UV across the card, vertex colour the tint. Both faces are drawn.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"

// The glow's shape, a display value with its strength in alpha: no colour hint (ADR-0002 Decision 3).
uniform sampler2D glow_tex : filter_linear, repeat_disable, hint_default_white;

// The tint is read as light x 2: a vertex colour of 0.5 shows the card at its own value.
const float BAKE_RANGE = 2.0;

void fragment() {
	vec4 texel = texture(glow_tex, UV);
	float h = haze_amount(length(VERTEX));
	// Added light: scaled by its shape's alpha and by the share of it the air lets through.
	ALBEDO = to_screen(texel.rgb * COLOR.rgb * BAKE_RANGE * texel.a) * (1.0 - h);
}
