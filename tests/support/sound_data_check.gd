## The data check of sound story 017 (GDD rules 3, 20, 25; AC-04, AC-22 data half, AC-27): reads
## sound definition rows and their takes and lists each fault once. Test support: the game's own
## load-time checks are `SoundSchema`'s; this adds the checks that need the recordings.
class_name SoundDataCheck
extends RefCounted

## Fault kinds, the first word of each listed line.
const MISSING_TAKE: String = "missing_take"
const NOT_MONO: String = "not_mono"
const OVER_PERIOD_RATE: String = "over_period_rate"
const WARNING_LOOP: String = "warning_loop"
const CREATURE_NOT_EFFECTS: String = "creature_not_effects"
const BAD_NAME: String = "bad_name"
## Rule 3: a definition whose id starts with this belongs to a creature.
const CREATURE_PREFIX: String = "creature."

static var _dotted: RegEx = RegEx.create_from_string("\\A[a-z][a-z0-9_]*(\\.[a-z][a-z0-9_]*)*\\z")


## Lists `kind: id: detail` for each fault in `rows` (raw definition rows, `takes` as dotted names),
## reading takes through `loader`; Ambience, Effects and Voices takes must be at most `period_rate`.
static func check(rows: Array, loader: TakeLoader, period_rate: int) -> Array[String]:
	var found: Array[String] = []
	for row: Variant in rows:
		var id: String = String(row["id"])
		if _dotted.search(id) == null:
			found.append("%s: %s: not a dotted name" % [BAD_NAME, id])
		var group: StringName = StringName(row["group"])
		var placement: StringName = StringName(row.get("placement", "flat"))
		var importance: int = SoundKinds.importance_of(StringName(row["importance"]))
		if importance >= SoundKinds.Importance.TELL and row.get("loop", false) \
				and group != &"music" and group != &"ambience":
			found.append("%s: %s: a Tell-or-above loop" % [WARNING_LOOP, id])
		if id.begins_with(CREATURE_PREFIX) and group != &"effects":
			found.append("%s: %s: in %s" % [CREATURE_NOT_EFFECTS, id, group])
		var mono_only: bool = placement == &"placed" or placement == &"slot" or placement == &"party"
		var limited: bool = group == &"ambience" or group == &"effects" or group == &"voices"
		for path: String in SoundDef.take_paths(row["takes"]):
			var stream: AudioStream = loader.load_take(path)
			if stream == null:
				found.append("%s: %s: %s" % [MISSING_TAKE, id, path])
				continue
			var wav: AudioStreamWAV = stream as AudioStreamWAV
			if wav == null:
				continue
			if mono_only and wav.stereo:
				found.append("%s: %s: %s" % [NOT_MONO, id, path])
			if limited and wav.mix_rate > period_rate:
				found.append("%s: %s: %s at %d" % [OVER_PERIOD_RATE, id, path, wav.mix_rate])
	return found
