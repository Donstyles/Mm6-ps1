## Hits story 037 (GDD rule 18, formula 5; ADR-0018 Decision 5): Hits makes each kind's ward stat
## name once, at construction, in place of formatting `ward_<kind>` for every hit. With more than
## one kind, each hit still reads the ward of its own strike's kind, takes it off, and writes that
## name into its account. The rig's data has one kind, so this suite builds Hits over two.
extends "res://tests/support/test_case.gd"

## A second kind that armour does not meet, beside the data's `bodily`.
const FLAME: StringName = &"flame"
## The stand-in creature.
const WOLF: int = 1
const WOLF_HEALTH: int = 100
## The blow's harm, 10 to 10, and the creature's flame ward in per cent (within `ward_max`).
const HARM_10: int = 10
const FLAME_WARD: int = 50
## The harm through a 50 per cent ward.
const HARM_THROUGH_WARD: int = 5

var _rig: HitsRig
var _hits: Hits
var _reports: Array[BlowAccount] = []


func before_each() -> void:
	super()
	_rig = HitsRig.new(false)
	var kinds: Array[HarmKind] = HitsStrikes.kind_list()
	kinds.append(HarmKind.from_row({"id": String(FLAME), "armour_meets": false}))
	_hits = Hits.new(kinds, HitsStrikes.tuning(), _rig.stats, _rig.receivers, _rig.world, _rig.registry,
			_rig.chance, _rig.clocks, _rig.deferrer, Log.new(_rig.log_sink))
	_hits.bind_actors(_rig.cover, _rig.open, _rig.party_push, _rig.creature_push)
	_hits.strike_resolved.connect(_on_resolved)
	_rig.receivers.set_health(_wolf(), WOLF_HEALTH)
	_rig.stats.set_stat(_wolf(), HitsRules.ward_stat_of(FLAME), FLAME_WARD)
	_rig.chance.ints.assign([HARM_10])
	_reports.clear()


func after_each() -> void:
	_hits.strike_resolved.disconnect(_on_resolved)
	_rig.release()
	_rig = null
	_hits = null
	_reports.clear()
	super()


func _on_resolved(report: BlowAccount) -> void:
	_reports.append(report)


func _wolf() -> BearerId:
	return BearerId.for_creature(WOLF)


func _strike_of(kind_id: StringName) -> void:
	var named: Array[BearerId] = [_wolf()]
	var blow: Strike = HitsStrikes.direct(named)
	blow.kind_id = kind_id
	blow.rolls_quality = false
	_hits.strike(blow)


func test_a_flame_hit_reads_and_records_the_flame_ward() -> void:
	_strike_of(FLAME)
	assert_eq(_rig.faults().size(), 0, "the strike was taken")
	assert_eq(_reports.size(), 1, "one strike resolved")
	if _reports.size() != 1:
		return
	assert_eq(_reports[0].accounts[0].ward_stat, &"ward_flame", "the account names the flame ward")
	assert_eq(_reports[0].accounts[0].ward_pct, FLAME_WARD, "and its per cent")
	assert_eq(_reports[0].hits[0].harm_worked, HARM_THROUGH_WARD, "half the harm gets through")


func test_a_bodily_hit_on_the_same_creature_reads_the_bodily_ward_not_the_flame_one() -> void:
	_strike_of(HitsStrikes.KIND)
	assert_eq(_reports.size(), 1, "one strike resolved")
	if _reports.size() != 1:
		return
	assert_eq(_reports[0].accounts[0].ward_stat, &"ward_bodily", "the account names the bodily ward")
	assert_eq(_reports[0].accounts[0].ward_pct, 0, "which the creature does not have")
	assert_eq(_reports[0].hits[0].harm_worked, HARM_10, "all the harm gets through")


func test_one_hit_of_each_kind_in_turn_each_reads_its_own_ward() -> void:
	_strike_of(HitsStrikes.KIND)
	_rig.next_frame()
	_strike_of(FLAME)
	assert_eq(_reports.size(), 2, "two strikes resolved")
	if _reports.size() != 2:
		return
	assert_eq(_reports[0].accounts[0].ward_stat, &"ward_bodily", "the first, bodily")
	assert_eq(_reports[1].accounts[0].ward_stat, &"ward_flame", "the second, flame")
