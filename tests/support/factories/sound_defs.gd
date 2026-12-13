## Sound's test data, built in memory: the GDD's starting knobs, the four profiles, the five rooms,
## the seven option rows and definition rows (ADR-0012 Decision 13), and a loader over a
## `MemoryDataSource`. No file is read.
class_name SoundDefs
extends RefCounted

## Where the sound files live under the data root.
const ROOT: String = "res://assets/data/sound/"
## The settings files every options test needs beside Sound's.
const SETTINGS_ROOT: String = "res://assets/data/settings/"


## The knobs at the GDD's starting values (Tuning Knobs), with `overrides` merged over them.
static func knobs(overrides: Dictionary = {}) -> Dictionary:
	var values: Dictionary = {
		"slider_range_db": 40.0, "volume_steps": 10, "max_voices": 32, "critical_reserve": 4,
		"interface_voices": 6, "music_voices": 2, "fade_spare_voices": 4,
		"hold_fade": 0.03, "steal_fade": 0.05, "wake_fade": 0.3, "unload_fade": 0.5, "focus_fade": 0.2,
		"held_music_cut": -6.0, "duck_depth_tell": -4.0, "duck_depth_signature": -8.0,
		"duck_depth_critical": -10.0, "duck_gain_floor": 0.05, "duck_attack": 0.05, "duck_release": 0.4,
		"party_pan_width": 0.6, "pan_width": 0.8, "falloff_power": 2.0, "blocked_cut": -9.0,
		"blocked_fade": 0.2, "recheck_time": 0.25, "wall_rays_max": 8, "room_change_time": 1.0,
		"output_ceiling": -1.0, "limiter_release": 0.1, "default_max_instances": 4,
		"default_min_gap": 0.05, "period_rate": 22050, "decay_full_s": 4.0,
		"keep_level_across_lean": false, "takes_seed": 1,
		"no_world_modes": ["boot", "loading", "title"],
	}
	values.merge(overrides, true)
	return values


## Rule 11's four profiles.
static func profile_rows() -> Array:
	return [
		{"id": "small", "near": 1.0, "far": 12.0},
		{"id": "medium", "near": 2.0, "far": 30.0},
		{"id": "large", "near": 4.0, "far": 70.0},
		{"id": "far", "near": 10.0, "far": 250.0},
	]


## Rule 14's five rooms; Open air has no echo.
static func room_rows() -> Array:
	return [
		{"id": "open_air"},
		{"id": "wood", "wet_db": -20.0, "decay_s": 0.6, "damping": 0.7},
		{"id": "stone_hall", "wet_db": -12.0, "decay_s": 2.0, "damping": 0.3},
		{"id": "cave", "wet_db": -10.0, "decay_s": 3.0, "damping": 0.5},
		{"id": "small_room", "wet_db": -16.0, "decay_s": 0.4, "damping": 0.5},
	]


## The seven option rows of GDD rules 4 and 23, each volume's `hi` at `volume_hi`.
static func option_rows(volume_hi: int = 10) -> Array:
	var rows: Array = []
	for pair: Array in [["master", 10], ["music", 8], ["effects", 10], ["voices", 10], ["interface", 8]]:
		rows.append({"id": "sound.%s_volume" % pair[0], "kind": "whole", "lo": 0, "hi": volume_hi, "default_number": mini(pair[1], volume_hi)})
	rows.append({"id": "sound.output_mode", "kind": "word", "words": ["stereo", "mono"], "default_word": "stereo"})
	rows.append({"id": "sound.mute_in_background", "kind": "flag", "default_flag": true})
	return rows


## One definition row: an Effects Action single on the world clock, Flat, one take, with
## `overrides` merged over it (a key set to null is removed).
static func def_row(id: String, overrides: Dictionary = {}) -> Dictionary:
	var row: Dictionary = {
		"id": id, "group": "effects", "importance": "action", "placement": "flat", "loop": false,
		"through_walls": false, "takes": ["test.%s" % id.replace(".", "_")], "level_db": 0.0,
	}
	for key: Variant in overrides:
		if overrides[key] == null:
			row.erase(key)
		else:
			row[key] = overrides[key]
	return row


## The files of a load: Settings' two, and Sound's five from the given parts.
static func files(defs: Array, knob_overrides: Dictionary = {}, profiles: Array = profile_rows(),
		options: Array = option_rows()) -> Dictionary:
	return {
		SETTINGS_ROOT + "settings_options.json": DataHarness.rows_text([]),
		SETTINGS_ROOT + "settings_knobs.json": DataHarness.knobs_text({"write_delay": 0.5, "retry_delay": 5.0}),
		ROOT + "sound_knobs.json": DataHarness.knobs_text(knobs(knob_overrides)),
		ROOT + "sound_profiles.json": DataHarness.rows_text(profiles),
		ROOT + "sound_rooms.json": DataHarness.rows_text(room_rows()),
		ROOT + "sound_options.json": DataHarness.rows_text(options),
		ROOT + "sound_defs.json": DataHarness.rows_text(defs),
	}


## Loads `files` with the Settings and Sound schemas.
static func load_files(loaded: Dictionary) -> DataHarness:
	var schemas: Array[Schema] = [SettingsSchema.new(), SoundSchema.new()]
	return DataHarness.run(loaded, schemas)
