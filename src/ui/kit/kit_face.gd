## One sealed row of `ui_faces.json`: the face a voice of rule 35 letters in (ADR-0011 Decision 9).
class_name KitFace
extends RefCounted

## The face ident that means the engine's own fallback face (lead ruling 2026-12-13).
const FALLBACK: StringName = &"fallback"
## Where every face lives: `res://assets/ui/faces/<id>/<id>.ttf`.
const FACES_ROOT: String = "res://assets/ui/faces"

## The voice, one of `KitLookSchema.VOICES`.
var voice: StringName:
	set(value):
		if _write_ok(&"voice"):
			voice = value
## The face ident.
var face_id: StringName:
	set(value):
		if _write_ok(&"face_id"):
			face_id = value
## `final` or `stand_in`.
var note: StringName:
	set(value):
		if _write_ok(&"note"):
			note = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("KitFace: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row (ADR-0007 Decision 7).
static func from_row(row: Dictionary) -> KitFace:
	var record: KitFace = KitFace.new()
	record.voice = row["voice"]
	record.face_id = row["face"]
	record.note = row["note"]
	record._sealed = true
	return record


## The one path rule for a face ident other than `fallback`.
static func face_path(id: StringName) -> String:
	return "%s/%s/%s.ttf" % [FACES_ROOT, id, id]


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("KitFace is read-only: %s" % field)
	return not _sealed
