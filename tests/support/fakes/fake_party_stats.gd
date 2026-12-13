## Test double for `PartyStats` (ADR-0018 Guideline 11) until the heroes-and-party epic builds the
## base: it has the one signal Game flow hears, `party_down`, and emits it on `go_down`, and it
## answers `stat_value` from final values a test sets per bearer (Hits reads `might`, `keenness`,
## `slip`, `armour` and `ward_<kind>` through it). When the real base exists this becomes
## `extends PartyStats` and the wiring row connects it.
class_name FakePartyStats
extends RefCounted

## Every hero is down (ADR-0006 catalogue; emitted in `f5_end_frame`).
signal party_down

## How many times `go_down` was called.
var downs: int = 0
## How many times `stat_value` was called.
var stat_reads: int = 0

## Where `health_of` reads a hero's health; unset, every hero has 0. `HitsRig` points it at its
## `RecordingReceivers`, so one health serves both doubles.
var health_source: RecordingReceivers

var _finals: Dictionary[String, float] = {}


## Emits `party_down`, as the real party does when its last hero falls.
func go_down() -> void:
	downs += 1
	party_down.emit()


## Sets the final value `stat_value` answers for `stat_name` on `bearer`.
func set_stat(bearer: BearerId, stat_name: StringName, value: float) -> void:
	_finals[_key(bearer, stat_name)] = value


## The final value set for `stat_name` on `bearer`; 0.0 when none was set (the real base also
## logs a fault for an unknown bearer or stat; this fake does not).
func stat_value(bearer: BearerId, stat_name: StringName) -> float:
	stat_reads += 1
	return _finals.get(_key(bearer, stat_name), 0.0)


## The health of the hero in `slot`, read from `health_source`; 0 when none is set.
func health_of(slot: int) -> int:
	if health_source == null:
		return 0
	return health_source.health_of(BearerId.hero(slot))


static func _key(bearer: BearerId, stat_name: StringName) -> String:
	return "%s/%s" % [bearer.describe(), stat_name]
