## One distance profile of `sound_profiles.json` (GDD rule 11, formula 3), sealed after Boot.
class_name SoundProfile
extends RefCounted

## The profile's name, such as `medium`.
var id: StringName:
	set(value):
		if _write_ok(&"id"):
			id = value
## Within this distance, in metres, a sound is at full level.
var near: float:
	set(value):
		if _write_ok(&"near"):
			near = value
## At this distance, in metres, a sound is gone; at least `near` + 1.
var far: float:
	set(value):
		if _write_ok(&"far"):
			far = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("SoundProfile: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row (ADR-0007 Decision 7).
static func from_row(row: Dictionary) -> SoundProfile:
	var record: SoundProfile = SoundProfile.new()
	record.id = row["id"]
	record.near = row["near"]
	record.far = row["far"]
	record._sealed = true
	return record


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("SoundProfile is read-only: %s" % field)
	return not _sealed
