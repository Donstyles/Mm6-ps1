## The three looks of the movers' sun shadow listed beside `shadow_look` in `render_knobs.json`
## (ADR-0002 Key Interfaces, Data: `c` 2048 soft high, `d` 1024 soft low, `e` 1024 soft high).
## Sealed after Boot (ADR-0007 Decision 7).
##
## Example:
## [codeblock]
## var look: ShadowLook = knobs.shadow_looks.look(&"d")   # 1024, soft_low
## [/codeblock]
class_name ShadowLooks
extends RefCounted

## Look C: the start look (ADR-0002 Decision 11).
var c: ShadowLook:
	set(value):
		if _write_ok(&"c"):
			c = value
## Look D.
var d: ShadowLook:
	set(value):
		if _write_ok(&"d"):
			d = value
## Look E.
var e: ShadowLook:
	set(value):
		if _write_ok(&"e"):
			e = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("ShadowLooks: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from the checked looks (each already a `ShadowLook`).
static func from_row(row: Dictionary) -> ShadowLooks:
	var record: ShadowLooks = ShadowLooks.new()
	record.c = row["c"]
	record.d = row["d"]
	record.e = row["e"]
	record._sealed = true
	return record


## The look named `look_name` (`&"c"`, `&"d"` or `&"e"`), or null for any other name. Allocates
## nothing.
func look(look_name: StringName) -> ShadowLook:
	match look_name:
		&"c":
			return c
		&"d":
			return d
		&"e":
			return e
	return null


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("ShadowLooks is read-only: %s" % field)
	return not _sealed
