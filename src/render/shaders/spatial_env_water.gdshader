// Draws: still water, plain (ADR-0002 Decision 5): a slow tile under the bake's light (the vertex
// colour, light x 2), sunk into the room's haze and laid over what is behind it by plain blending.
// It takes no light and no shadow of its own: a torch over it and a mover's shadow show only on the
// ground seen through it (light spike, L3), and a shot flying over it does not light its surface.
// The vertex colour's alpha is how much of the water shows over the floor (the edge clearer than the
// middle). Drawn first of the blended surfaces (RenderPriorities.WATER, Decision 10). It does not
// move (lead decision 10: no plain shader animates yet; if it comes to, from world_time).
// Texture reads: one. Cost: about 45 ALU for the haze; one blended layer. Used by: pools, ponds,
// rivers, still water in a basin. Target: Compatibility; compiles under Mobile and Forward+.
// Mesh: UV in metres, vertex colour the bake and alpha the cover, ARRAY_CUSTOM0 as RGBA float (gba: the
// room's haze colour).
shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_draw_never;

#define HAZE_FROM_VERTEX
#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"

// The water tile, a display value: no colour hint (ADR-0002 Decision 3).
uniform sampler2D water_tex : filter_linear_mipmap, repeat_enable, hint_default_white;
// Metres of water one repeat of the tile covers.
uniform float tile_metres : hint_range(0.25, 16.0) = 2.5;

// The bake is read as light x 2: a vertex colour of 0.5 shows the tile at its own value.
const float BAKE_RANGE = 2.0;

void vertex() {
	// The room's haze colour, carried to fragment().
	HAZE_SET_ROOM(CUSTOM0);
}

void fragment() {
	vec3 rgb = min(texture(water_tex, UV / tile_metres).rgb * COLOR.rgb * BAKE_RANGE, vec3(1.0));
	float h;
	// See-through: the colour sinks toward the haze and keeps its cover (ADR-0002 Decision 10).
	vec3 hazed = apply_haze_room(rgb, length(VERTEX), haze_room_rgb(), h);
	ALBEDO = to_screen(hazed);
	ALPHA = COLOR.a;
}
