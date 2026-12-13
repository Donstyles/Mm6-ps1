## One ground kind, a row of `world_ground_kinds.json` (ADR-0010 Decision 7; ADR-0007's
## `GroundKind` row). A hit's `ground_kind` names one by its `id`. Sealed after Boot.
##
## Example: `for kind: GroundKind in catalog.records(&"world_ground_kinds"): if kind.wade: ...`
class_name GroundKind
extends RefCounted

## The kind's id, such as `stone`; the bake's face runs name it.
var id: StringName:
	set(value):
		if _write_ok(&"id"):
			id = value
## The sound definition a footfall on this kind plays; &"" when none is named.
var footfall: StringName:
	set(value):
		if _write_ok(&"footfall"):
			footfall = value
## True when the file named a footfall.
var footfall_set: bool:
	set(value):
		if _write_ok(&"footfall_set"):
			footfall_set = value
## True when the kind is waded, walked at `wade_factor` of the speed (Movement rule 13).
var wade: bool:
	set(value):
		if _write_ok(&"wade"):
			wade = value
## True when a body never stands, walks or lands on the kind (deep water, Decision 7).
var cannot_stand: bool:
	set(value):
		if _write_ok(&"cannot_stand"):
			cannot_stand = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("GroundKind: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row (ADR-0007 Decision 7).
static func from_row(row: Dictionary) -> GroundKind:
	var record: GroundKind = GroundKind.new()
	record.id = row["id"]
	record.footfall_set = row["footfall_set"]
	record.footfall = row["footfall"] if record.footfall_set else &""
	record.wade = row["wade"]
	record.cannot_stand = row["cannot_stand"]
	record._sealed = true
	return record


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("GroundKind is read-only: %s" % field)
	return not _sealed
