## The production shaders of ADR-0002 Decision 5's table, each grounded or plain, kept in step
## with that table by hand (place pipeline story 002). A builder surface must name one of the rows
## marked for places; the figure and fight-card rows are drawn by the game, never baked.
##
## Example: `PlaceShaderTable.is_grounded(&"spatial_env_baked")` is true: its triangles are lit and
## must be built under a room (ADR-0001 Decision 12).
class_name PlaceShaderTable
extends RefCounted

## The two kinds of surface (ADR-0002 Decision 5).
enum Kind {
	GROUNDED, ## Shaded: takes the bake, the haze, a mover's shadow and dynamic lights.
	PLAIN, ## Unshaded: takes no shadow and no light.
}

## The cut-out shader, cut at a threshold and never blended: the only shader a plant's cards may
## name (place pipeline story 031 lead ruling 2).
const CUTOUT: StringName = &"spatial_env_cutout"

## Each shader's kind and whether a place's bake may build it, as `[Kind, for_places]`.
const ROWS: Dictionary[StringName, Array] = {
	&"spatial_env_baked": [Kind.GROUNDED, true],
	&"spatial_env_blend": [Kind.GROUNDED, true],
	&"spatial_env_cutout": [Kind.GROUNDED, true],
	&"spatial_env_sprite": [Kind.GROUNDED, true],
	&"spatial_char_mover": [Kind.GROUNDED, false],
	&"spatial_char_shadow": [Kind.PLAIN, false],
	&"spatial_env_sky": [Kind.PLAIN, true],
	&"spatial_env_water": [Kind.PLAIN, true],
	&"spatial_env_fall": [Kind.PLAIN, true],
	&"spatial_fx_glow": [Kind.PLAIN, true],
	&"spatial_fx_card_add": [Kind.PLAIN, false],
	&"spatial_fx_card_mix": [Kind.GROUNDED, false],
}


## Returns every shader name in the table, in ADR-0002's order.
static func names() -> Array[StringName]:
	var out: Array[StringName] = []
	out.assign(ROWS.keys())
	return out


## Returns true when `shader` is a row of ADR-0002's table.
static func has_shader(shader: StringName) -> bool:
	return ROWS.has(shader)


## Returns true when `shader` is grounded (lit); false when plain or not in the table.
static func is_grounded(shader: StringName) -> bool:
	return ROWS.has(shader) and ROWS[shader][0] == Kind.GROUNDED


## Returns true when a place's bake may build surfaces with `shader`.
static func for_places(shader: StringName) -> bool:
	return ROWS.has(shader) and ROWS[shader][1]
