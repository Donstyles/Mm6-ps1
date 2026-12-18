// Draws: falling water and mist, plain (ADR-0002 Decision 5): a sheet of threads (or a veil of mist)
// whose tile carries its own cover, under the bake's light (the vertex colour, light x 2), sunk into
// the room's haze and laid over what is behind it by plain blending. It takes no light and no shadow
// of its own; what changes on it is only what shows through it. The vertex colour's alpha thins the
// sheet toward its edges and its foot. Falls draw after water and mist after falls, each with its own
// material's render_priority (RenderPriorities.FALL, RenderPriorities.MIST; Decision 10). A sheet
// scrolls down its length at scroll_speed, read against the global world_time the render bridge
// writes, so it stops when the world's clock stops (place pipeline story 030); mist is left at 0.
// Texture reads: one. Cost: about 45 ALU for the haze; one blended layer. Used by: waterfalls, spray
// at a fall's foot, mist banks. Target: Compatibility; compiles under Mobile and Forward+.
// Mesh: UV in metres, vertex colour the bake and alpha the thinning, ARRAY_CUSTOM0 as RGBA float (gba:
// the room's haze colour). Both faces are drawn.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

#define HAZE_FROM_VERTEX
#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"

// The sheet's tile, a display value with its cover in alpha: no colour hint (ADR-0002 Decision 3).
uniform sampler2D fall_tex : filter_linear_mipmap, repeat_enable, hint_default_white;
// Metres one repeat of the tile covers: across the sheet, and down it.
uniform vec2 tile_metres = vec2(2.2, 5.5);
// Metres a second the tile runs down the sheet (UV.y grows down it); 0 stands still.
uniform float scroll_speed = 0.0;
// The world's clock, seconds, written by the render bridge once a frame.
global uniform float world_time;

// The bake is read as light x 2: a vertex colour of 0.5 shows the tile at its own value.
const float BAKE_RANGE = 2.0;

void vertex() {
	// The room's haze colour, carried to fragment().
	HAZE_SET_ROOM(CUSTOM0);
}

void fragment() {
	vec4 texel = texture(fall_tex, (UV - vec2(0.0, scroll_speed * world_time)) / tile_metres);
	vec3 rgb = min(texel.rgb * COLOR.rgb * BAKE_RANGE, vec3(1.0));
	float h;
	// See-through: the colour sinks toward the haze and keeps its cover (ADR-0002 Decision 10).
	vec3 hazed = apply_haze_room(rgb, length(VERTEX), haze_room_rgb(), h);
	ALBEDO = to_screen(hazed);
	ALPHA = texel.a * COLOR.a;
}
