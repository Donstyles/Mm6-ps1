## One sound definition of `sound_defs.json` or another owner's extra rows (GDD rule 2; ADR-0012
## Decision 13), sealed after Boot. Sound asks for it by `id` (rule 1).
class_name SoundDef
extends RefCounted

## The sound's dotted name, such as `hero.fall`.
var id: StringName:
	set(value):
		if _write_ok(&"id"):
			id = value
## Its group (rule 3).
var group: SoundKinds.Group:
	set(value):
		if _write_ok(&"group"):
			group = value
## Its placement (rule 10).
var placement: SoundKinds.Placement:
	set(value):
		if _write_ok(&"placement"):
			placement = value
## Its own clock; read only when `has_clock` (else the group's, rule 6).
var clock: SoundKinds.Clock:
	set(value):
		if _write_ok(&"clock"):
			clock = value
## True when the definition states its clock.
var has_clock: bool:
	set(value):
		if _write_ok(&"has_clock"):
			has_clock = value
## Its importance (rule 5).
var importance: SoundKinds.Importance:
	set(value):
		if _write_ok(&"importance"):
			importance = value
## True when it keeps pace with a slowed world (rule 8).
var follows_world_speed: bool:
	set(value):
		if _write_ok(&"follows_world_speed"):
			follows_world_speed = value
## True for a loop, false for a single sound.
var loop: bool:
	set(value):
		if _write_ok(&"loop"):
			loop = value
## True when it carries through walls (rule 12).
var through_walls: bool:
	set(value):
		if _write_ok(&"through_walls"):
			through_walls = value
## True when a request's `pitch` is taken (rule 1a).
var takes_pitch: bool:
	set(value):
		if _write_ok(&"takes_pitch"):
			takes_pitch = value
## True when a request's `from` is taken (rule 1a).
var takes_from: bool:
	set(value):
		if _write_ok(&"takes_from"):
			takes_from = value
## Its takes: 1 to 8 paths under `res://assets/audio/`, read-only (rule 15).
var takes: Array[String]:
	set(value):
		if _write_ok(&"takes"):
			takes = value
## Its level in the mix, -24 to +6 dB.
var level_db: float:
	set(value):
		if _write_ok(&"level_db"):
			level_db = value
## Its pitch spread, 0 to 2 semitones either way (rule 15).
var pitch_spread: float:
	set(value):
		if _write_ok(&"pitch_spread"):
			pitch_spread = value
## Its level spread, 0 to 3 dB either way (rule 15).
var level_spread: float:
	set(value):
		if _write_ok(&"level_spread"):
			level_spread = value
## Its distance profile; `&""` unless Placed (rule 11).
var profile: StringName:
	set(value):
		if _write_ok(&"profile"):
			profile = value
## The most of this name heard at once (rule 16).
var max_instances: int:
	set(value):
		if _write_ok(&"max_instances"):
			max_instances = value
## The shortest time on its clock between two starts, in seconds (rule 16).
var min_gap: float:
	set(value):
		if _write_ok(&"min_gap"):
			min_gap = value
## What shows the same on screen; required at Tell and above (rule 21).
var visible_equivalent: String:
	set(value):
		if _write_ok(&"visible_equivalent"):
			visible_equivalent = value
## A text key naming the sound in words; `&""` when none.
var caption_key: StringName:
	set(value):
		if _write_ok(&"caption_key"):
			caption_key = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("SoundDef: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row (ADR-0007 Decision 7).
static func from_row(row: Dictionary) -> SoundDef:
	var record: SoundDef = SoundDef.new()
	record.id = row["id"]
	record.group = SoundKinds.group_of(row["group"])
	record.placement = SoundKinds.placement_of(row["placement"])
	record.clock = SoundKinds.clock_of(row["clock"]) if row["clock_set"] else SoundKinds.group_clock(SoundKinds.group_of(row["group"]))
	record.has_clock = row["clock_set"]
	record.importance = SoundKinds.importance_of(row["importance"])
	record.follows_world_speed = row["follows_world_speed"]
	record.loop = row["loop"]
	record.through_walls = row["through_walls"]
	record.takes_pitch = row["takes_pitch"]
	record.takes_from = row["takes_from"]
	record.takes = take_paths(row["takes"])
	record.level_db = row["level_db"]
	record.pitch_spread = row["pitch_spread"]
	record.level_spread = row["level_spread"]
	record.profile = row["profile"] if row["profile_set"] else &""
	record.max_instances = row["max_instances"]
	record.min_gap = row["min_gap"]
	record.visible_equivalent = String(row["visible_equivalent"]) if row["visible_equivalent_set"] else ""
	record.caption_key = row["caption_key"] if row["caption_key_set"] else &""
	record._sealed = true
	return record


## Where the takes live: each take's dotted name is a path under it, `.wav` added (ADR-0012
## Decision 13). For example `stand_in.ui_confirm` is `res://assets/audio/stand_in/ui_confirm.wav`.
const TAKES_ROOT: String = "res://assets/audio/"


## Returns the read-only typed paths of the dotted take names `names`.
static func take_paths(names: Array) -> Array[String]:
	var paths: Array[String] = []
	for take: Variant in names:
		paths.append("%s%s.wav" % [TAKES_ROOT, String(take).replace(".", "/")])
	paths.make_read_only()
	return paths


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("SoundDef is read-only: %s" % field)
	return not _sealed
