## One sealed row of `ui_inks.json` or `ui_grounds.json`: a named colour (rule 7's inks, or a
## ground's flat tone while it has no material).
class_name KitTone
extends RefCounted

## The ink or ground word.
var id: StringName:
	set(value):
		if _write_ok(&"id"):
			id = value
## The colour.
var color: Color:
	set(value):
		if _write_ok(&"color"):
			color = value
## `final` or `stand_in`; inks are always `final` data.
var note: StringName:
	set(value):
		if _write_ok(&"note"):
			note = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("KitTone: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed ink record from a checked row.
static func from_ink_row(row: Dictionary) -> KitTone:
	return _make(row["ink"], row, &"final")


## Builds a sealed ground record from a checked row.
static func from_ground_row(row: Dictionary) -> KitTone:
	return _make(row["ground"], row, row["note"])


static func _make(tone_id: StringName, row: Dictionary, tone_note: StringName) -> KitTone:
	var record: KitTone = KitTone.new()
	record.id = tone_id
	record.color = Color8(int(row["r"]), int(row["g"]), int(row["b"]))
	record.note = tone_note
	record._sealed = true
	return record


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("KitTone is read-only: %s" % field)
	return not _sealed
