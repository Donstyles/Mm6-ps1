## The Settings knobs record (`assets/data/settings/settings_knobs.json`), sealed after Boot.
## Loaded now; used once ADR-0003 lets Settings write (ADR-0015 Decisions 6 and 7).
class_name SettingsKnobs
extends RefCounted

## Seconds after the last change before a write.
var write_delay: float:
	set(value):
		if _write_ok(&"write_delay"):
			write_delay = value
## Seconds before a stopped write is tried again.
var retry_delay: float:
	set(value):
		if _write_ok(&"retry_delay"):
			retry_delay = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("SettingsKnobs: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row.
static func from_row(row: Dictionary) -> SettingsKnobs:
	var knobs: SettingsKnobs = SettingsKnobs.new()
	knobs.write_delay = row["write_delay"]
	knobs.retry_delay = row["retry_delay"]
	knobs._sealed = true
	return knobs


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("SettingsKnobs is read-only: %s" % field)
	return not _sealed
