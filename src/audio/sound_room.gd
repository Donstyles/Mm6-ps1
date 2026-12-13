## One room sound of `sound_rooms.json` (GDD rule 14; ADR-0012 Decision 11), sealed after Boot.
## A nullable value carries `<key>_set`; an unset `wet_db` is no echo (Open air).
class_name SoundRoom
extends RefCounted

## The room sound's name, such as `stone_hall`.
var id: StringName:
	set(value):
		if _write_ok(&"id"):
			id = value
## How loud the echo is against what feeds it, in dB; read only when `wet_db_set`.
var wet_db: float:
	set(value):
		if _write_ok(&"wet_db"):
			wet_db = value
## False when the room has no echo.
var wet_db_set: bool:
	set(value):
		if _write_ok(&"wet_db_set"):
			wet_db_set = value
## Seconds for the echo to die away by 60 dB; read only when `decay_s_set`.
var decay_s: float:
	set(value):
		if _write_ok(&"decay_s"):
			decay_s = value
## False when the row leaves `decay_s` out (no echo).
var decay_s_set: bool:
	set(value):
		if _write_ok(&"decay_s_set"):
			decay_s_set = value
## How fast the echo's high part dies, 0 bright to 1 dull; read only when set.
var damping: float:
	set(value):
		if _write_ok(&"damping"):
			damping = value
## False when the row leaves `damping` out (no echo).
var damping_set: bool:
	set(value):
		if _write_ok(&"damping_set"):
			damping_set = value
## A by-ear override of the reverb's `wet`; read only when set.
var reverb_wet: float:
	set(value):
		if _write_ok(&"reverb_wet"):
			reverb_wet = value
## True when the room overrides `wet` by ear.
var reverb_wet_set: bool:
	set(value):
		if _write_ok(&"reverb_wet_set"):
			reverb_wet_set = value
## A by-ear override of the reverb's `room_size`; read only when set.
var reverb_room_size: float:
	set(value):
		if _write_ok(&"reverb_room_size"):
			reverb_room_size = value
## True when the room overrides `room_size` by ear.
var reverb_room_size_set: bool:
	set(value):
		if _write_ok(&"reverb_room_size_set"):
			reverb_room_size_set = value
## A by-ear override of the reverb's pre-delay in ms; read only when set.
var reverb_predelay_ms: float:
	set(value):
		if _write_ok(&"reverb_predelay_ms"):
			reverb_predelay_ms = value
## True when the room overrides the pre-delay by ear.
var reverb_predelay_ms_set: bool:
	set(value):
		if _write_ok(&"reverb_predelay_ms_set"):
			reverb_predelay_ms_set = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("SoundRoom: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row (ADR-0007 Decision 7).
static func from_row(row: Dictionary) -> SoundRoom:
	var record: SoundRoom = SoundRoom.new()
	record.id = row["id"]
	record.wet_db = row["wet_db"]
	record.wet_db_set = row["wet_db_set"]
	record.decay_s = row["decay_s"]
	record.decay_s_set = row["decay_s_set"]
	record.damping = row["damping"]
	record.damping_set = row["damping_set"]
	record.reverb_wet = row["reverb_wet"]
	record.reverb_wet_set = row["reverb_wet_set"]
	record.reverb_room_size = row["reverb_room_size"]
	record.reverb_room_size_set = row["reverb_room_size_set"]
	record.reverb_predelay_ms = row["reverb_predelay_ms"]
	record.reverb_predelay_ms_set = row["reverb_predelay_ms_set"]
	record._sealed = true
	return record


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("SoundRoom is read-only: %s" % field)
	return not _sealed
