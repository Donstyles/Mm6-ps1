## A `FakePartyStats` that makes no text key per read (Hits story 035): the timed busy frame's stats,
## so the time `FrameTimer` gives Hits' steps is Hits' own and not the double's string formatting
## (about 1.6 us a read). Final values are kept per bearer under `QuietReceivers.key_of`, then per
## stat name, and answered as `FakePartyStats` answers them.
class_name QuietPartyStats
extends FakePartyStats

var _quiet_finals: Dictionary[int, Dictionary] = {}


## Sets the final value `stat_value` answers for `stat_name` on `bearer`.
func set_stat(bearer: BearerId, stat_name: StringName, value: float) -> void:
	var key: int = QuietReceivers.key_of(bearer)
	if not _quiet_finals.has(key):
		_quiet_finals[key] = {}
	_quiet_finals[key][stat_name] = value


## The final value set for `stat_name` on `bearer`; 0.0 when none was set.
func stat_value(bearer: BearerId, stat_name: StringName) -> float:
	stat_reads += 1
	var finals: Dictionary = _quiet_finals.get(QuietReceivers.key_of(bearer), {})
	return finals.get(stat_name, 0.0)
