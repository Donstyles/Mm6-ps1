## The Hits and Movement suites' `PartyStats` double (ADR-0018 Guideline 11), rebased on
## `FakeParty` (heroes-and-party story 003): it answers `stat_value` from final values a test sets
## per bearer (Hits reads `might`, `keenness`, `slip`, `armour` and `ward_<kind>` through it) and
## counts the reads, emits the base's `party_down` on `go_down`, and reads `health_of` from a
## `RecordingReceivers` when one is set.
class_name FakePartyStats
extends FakeParty

## How many times `go_down` was called.
var downs: int = 0
## How many times `stat_value` was called.
var stat_reads: int = 0

## Where `health_of` reads a hero's health; unset, `FakeParty.set_health` answers (0 when nothing
## is set). `HitsRig` points it at its `RecordingReceivers`, so one health serves both doubles.
var health_source: RecordingReceivers


## Emits `party_down`, as the real party does when its last hero falls.
func go_down() -> void:
	downs += 1
	party_down.emit()


## The final value set for `stat_name` on `bearer` (`FakeParty.set_stat`); 0.0 when none was set
## (the real base also logs a fault for an unknown bearer or stat; this fake does not).
func stat_value(bearer: BearerId, stat_name: StringName) -> float:
	stat_reads += 1
	return super(bearer, stat_name)


## The health of the hero in `slot`, read from `health_source` when set, else as `FakeParty`.
func health_of(slot: int) -> int:
	if health_source == null:
		return super(slot)
	return health_source.health_of(BearerId.hero(slot))
