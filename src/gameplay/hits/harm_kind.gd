## One kind of harm, a row of `hits_kinds.json` or of another owner's extra rows into it (GDD
## rule 18; ADR-0018 Decision 7). Sealed after Boot.
class_name HarmKind
extends RefCounted

## The text key pattern of a kind's name, filled from the id (Decision 7).
const NAME_KEY_PATTERN: String = "harm.%s.name"

## The kind's id, such as `bodily`; one id space across every owner (ADR-0007 Decision 2).
var id: StringName:
	set(value):
		if _write_ok(&"id"):
			id = value
## The text key of the kind's name, `harm.<id>.name`; not a field of the file.
var name_key: StringName:
	set(value):
		if _write_ok(&"name_key"):
			name_key = value
## True when armour meets this kind (rule 18).
var armour_meets: bool:
	set(value):
		if _write_ok(&"armour_meets"):
			armour_meets = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("HarmKind: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row (ADR-0007 Decision 7); `name_key` from the id.
static func from_row(row: Dictionary) -> HarmKind:
	var record: HarmKind = HarmKind.new()
	record.id = row["id"]
	record.name_key = StringName(NAME_KEY_PATTERN % row["id"])
	record.armour_meets = row["armour_meets"]
	record._sealed = true
	return record


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("HarmKind is read-only: %s" % field)
	return not _sealed
