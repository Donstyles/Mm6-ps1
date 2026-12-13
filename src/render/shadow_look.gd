## One look of the movers' sun shadow (ADR-0002 Decision 11 and Key Interfaces, Data:
## `shadow_looks`): the directional shadow map's size and its soft filter. Read once at Boot from
## `render_knobs.json` and sealed (ADR-0007 Decision 7); `RenderKnobs.shadow_look_now()` gives the
## one `shadow_look` names. Everything else about a look (reach 40 m, one split, the biases) is
## fixed by Decision 11, not data.
##
## Example:
## [codeblock]
## var look: ShadowLook = knobs.shadow_look_now()
## RenderingServer.directional_shadow_atlas_set_size(look.map_size, true)
## [/codeblock]
class_name ShadowLook
extends RefCounted

## The directional shadow map's size in texels: 1024, 2048 or 4096.
var map_size: int:
	set(value):
		if _write_ok(&"map_size"):
			map_size = value
## The soft filter's quality, one of `RenderSchema.SHADOW_FILTERS` (`soft_high` for looks c and e,
## `soft_low` for d).
var filter: StringName:
	set(value):
		if _write_ok(&"filter"):
			filter = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("ShadowLook: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked look.
static func from_row(row: Dictionary) -> ShadowLook:
	var record: ShadowLook = ShadowLook.new()
	record.map_size = row["map_size"]
	record.filter = row["filter"]
	record._sealed = true
	return record


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("ShadowLook is read-only: %s" % field)
	return not _sealed
