## Sound's Design knobs (`assets/data/sound/sound_knobs.json`), each held to the GDD's safe range
## at load and sealed after Boot (GDD Tuning Knobs; ADR-0012 Decision 13).
class_name SoundTuning
extends RefCounted

## How far below full level step 1 would be, in dB (formula 1).
var slider_range_db: float:
	set(value):
		if _write_ok(&"slider_range_db"):
			slider_range_db = value
## Steps above silence of each volume option; held to 10, not a knob (formula 1).
var volume_steps: int:
	set(value):
		if _write_ok(&"volume_steps"):
			volume_steps = value
## Most counted sounds heard at once (rule 18).
var max_voices: int:
	set(value):
		if _write_ok(&"max_voices"):
			max_voices = value
## Counted voices only Critical sounds may use; held below max_voices (rule 18).
var critical_reserve: int:
	set(value):
		if _write_ok(&"critical_reserve"):
			critical_reserve = value
## Voices of the Interface group's own share (rule 18).
var interface_voices: int:
	set(value):
		if _write_ok(&"interface_voices"):
			interface_voices = value
## Voices of the Music group's own share; provisional (rule 3).
var music_voices: int:
	set(value):
		if _write_ok(&"music_voices"):
			music_voices = value
## Voices kept for displaced sounds fading out (ADR-0012 Decision 8).
var fade_spare_voices: int:
	set(value):
		if _write_ok(&"fade_spare_voices"):
			fade_spare_voices = value
## Seconds a held sound takes to fall silent or rise again (rule 6).
var hold_fade: float:
	set(value):
		if _write_ok(&"hold_fade"):
			hold_fade = value
## Seconds a stopped or replaced sound fades over (rules 16 to 18).
var steal_fade: float:
	set(value):
		if _write_ok(&"steal_fade"):
			steal_fade = value
## Seconds a waking loop rises over (States).
var wake_fade: float:
	set(value):
		if _write_ok(&"wake_fade"):
			wake_fade = value
## Seconds a removed source's loop fades over (rule 26).
var unload_fade: float:
	set(value):
		if _write_ok(&"unload_fade"):
			unload_fade = value
## Seconds the mix fades over when the window loses or regains focus (rule 23).
var focus_fade: float:
	set(value):
		if _write_ok(&"focus_fade"):
			focus_fade = value
## Lowering of the Music group while the level is Stopped, in dB (rule 9).
var held_music_cut: float:
	set(value):
		if _write_ok(&"held_music_cut"):
			held_music_cut = value
## Lowering a Tell asks for, in dB (formula 5).
var duck_depth_tell: float:
	set(value):
		if _write_ok(&"duck_depth_tell"):
			duck_depth_tell = value
## Lowering a Signature sound asks for, in dB (formula 5).
var duck_depth_signature: float:
	set(value):
		if _write_ok(&"duck_depth_signature"):
			duck_depth_signature = value
## Lowering a Critical sound asks for, in dB (formula 5).
var duck_depth_critical: float:
	set(value):
		if _write_ok(&"duck_depth_critical"):
			duck_depth_critical = value
## Faintest ear gain that still lowers the rest (formula 5).
var duck_gain_floor: float:
	set(value):
		if _write_ok(&"duck_gain_floor"):
			duck_gain_floor = value
## Seconds within which lowering arrives (rule 19).
var duck_attack: float:
	set(value):
		if _write_ok(&"duck_attack"):
			duck_attack = value
## Seconds over which lowering lifts (rule 19).
var duck_release: float:
	set(value):
		if _write_ok(&"duck_release"):
			duck_release = value
## How far the outer heroes lean (formula 2).
var party_pan_width: float:
	set(value):
		if _write_ok(&"party_pan_width"):
			party_pan_width = value
## The furthest a placed sound may lean (formula 4).
var pan_width: float:
	set(value):
		if _write_ok(&"pan_width"):
			pan_width = value
## The shape of the fade with distance (formula 3).
var falloff_power: float:
	set(value):
		if _write_ok(&"falloff_power"):
			falloff_power = value
## Lowering of a sound behind a wall, in dB (rule 12).
var blocked_cut: float:
	set(value):
		if _write_ok(&"blocked_cut"):
			blocked_cut = value
## Seconds a change of blocked takes (rule 12).
var blocked_fade: float:
	set(value):
		if _write_ok(&"blocked_fade"):
			blocked_fade = value
## Seconds between wall and sleeping-loop checks, interface clock (rules 12, 18).
var recheck_time: float:
	set(value):
		if _write_ok(&"recheck_time"):
			recheck_time = value
## Most wall rechecks a frame (ADR-0012 Decision 10).
var wall_rays_max: int:
	set(value):
		if _write_ok(&"wall_rays_max"):
			wall_rays_max = value
## Seconds a change of room sound takes (rule 14).
var room_change_time: float:
	set(value):
		if _write_ok(&"room_change_time"):
			room_change_time = value
## The limiter's ceiling on the whole mix, in dB (rule 24).
var output_ceiling: float:
	set(value):
		if _write_ok(&"output_ceiling"):
			output_ceiling = value
## The limiter's release, in seconds (ADR-0012 Decision 12).
var limiter_release: float:
	set(value):
		if _write_ok(&"limiter_release"):
			limiter_release = value
## max_instances of a definition that states none (rule 16).
var default_max_instances: int:
	set(value):
		if _write_ok(&"default_max_instances"):
			default_max_instances = value
## min_gap of a definition that states none, in seconds (rule 16).
var default_min_gap: float:
	set(value):
		if _write_ok(&"default_min_gap"):
			default_min_gap = value
## Most samples a second of an Ambience, Effects or Voices take (rule 25).
var period_rate: int:
	set(value):
		if _write_ok(&"period_rate"):
			period_rate = value
## Decay in seconds that maps to the reverb's full room_size (ADR-0012 Decision 11).
var decay_full_s: float:
	set(value):
		if _write_ok(&"decay_full_s"):
			decay_full_s = value
## Seed of the `sound.takes` presentation stream (ADR-0012 Decision 8).
var takes_seed: int:
	set(value):
		if _write_ok(&"takes_seed"):
			takes_seed = value
## True multiplies a leaning voice's gain by 1 / sqrt(1 + pan^2) (ADR-0012 Decision 1).
var keep_level_across_lean: bool:
	set(value):
		if _write_ok(&"keep_level_across_lean"):
			keep_level_across_lean = value
## Base modes in which rule 9's music cut does not apply; read-only.
var no_world_modes: Array[StringName]:
	set(value):
		if _write_ok(&"no_world_modes"):
			no_world_modes = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("SoundTuning: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row (ADR-0007 Decision 7).
static func from_row(row: Dictionary) -> SoundTuning:
	var record: SoundTuning = SoundTuning.new()
	record.slider_range_db = row["slider_range_db"]
	record.volume_steps = row["volume_steps"]
	record.max_voices = row["max_voices"]
	record.critical_reserve = row["critical_reserve"]
	record.interface_voices = row["interface_voices"]
	record.music_voices = row["music_voices"]
	record.fade_spare_voices = row["fade_spare_voices"]
	record.hold_fade = row["hold_fade"]
	record.steal_fade = row["steal_fade"]
	record.wake_fade = row["wake_fade"]
	record.unload_fade = row["unload_fade"]
	record.focus_fade = row["focus_fade"]
	record.held_music_cut = row["held_music_cut"]
	record.duck_depth_tell = row["duck_depth_tell"]
	record.duck_depth_signature = row["duck_depth_signature"]
	record.duck_depth_critical = row["duck_depth_critical"]
	record.duck_gain_floor = row["duck_gain_floor"]
	record.duck_attack = row["duck_attack"]
	record.duck_release = row["duck_release"]
	record.party_pan_width = row["party_pan_width"]
	record.pan_width = row["pan_width"]
	record.falloff_power = row["falloff_power"]
	record.blocked_cut = row["blocked_cut"]
	record.blocked_fade = row["blocked_fade"]
	record.recheck_time = row["recheck_time"]
	record.wall_rays_max = row["wall_rays_max"]
	record.room_change_time = row["room_change_time"]
	record.output_ceiling = row["output_ceiling"]
	record.limiter_release = row["limiter_release"]
	record.default_max_instances = row["default_max_instances"]
	record.default_min_gap = row["default_min_gap"]
	record.period_rate = row["period_rate"]
	record.decay_full_s = row["decay_full_s"]
	record.takes_seed = row["takes_seed"]
	record.keep_level_across_lean = row["keep_level_across_lean"]
	record.no_world_modes = _modes(row["no_world_modes"])
	record._sealed = true
	return record


static func _modes(listed: Array) -> Array[StringName]:
	var modes: Array[StringName] = []
	for mode: Variant in listed:
		modes.append(StringName(mode))
	modes.make_read_only()
	return modes


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("SoundTuning is read-only: %s" % field)
	return not _sealed
