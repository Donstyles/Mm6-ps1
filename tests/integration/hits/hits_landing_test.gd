## Hits story 025 (TR-hits-013): a landing heard from Party movement and camera in `w4_bodies` is
## charged by formula 7 in `w4_landings` (`charge_landings`), on each Standing hero's own limit,
## with the reason `fall`; armour and wards do not meet it; one landing is charged once, for the
## whole height it was announced with (GDD rule 23, formula 7; AC-34, AC-59; ruling R71; ADR-0004
## Decision 2; ADR-0010 Decision 4).
##
## Party movement is not built: `ScriptedPartyBody` announces `landed(height, speed)` as the
## `PartyBodyView` row does, wired to Hits as App's `wire_hits` would. Down is a hero whose
## `RecordingReceivers` health is 0 (ADR-0018 Decision 4; story 021's ruling 1).
extends "res://tests/support/test_case.gd"

const ALDITH: int = HitsRig.ALDITH
const WENNA: int = HitsRig.WENNA
## AC-34's heights, metres.
const SAFE: float = 3.0
const JUST_PAST: float = 3.1
const LOW: float = 5.5
const MIDDLE: float = 8.0
const HIGH: float = 13.0
const DEADLY: float = 15.5
const LONGEST: float = 200.0
## AC-59: dropped from 10.5 m above flat ground (onto a 3.2 m creature's top, then off it).
const OVER_A_CREATURE: float = 10.5
## AC-34: Aldith's ward against bodily harm and her armour, which a fall does not meet.
const WARD: int = 50
const ARMOUR: int = 20

var _rig: HitsRig
var _body: ScriptedPartyBody


func before_each() -> void:
	super()
	_make(HitsStrikes.tuning())


func after_each() -> void:
	_rig.release()
	_rig = null
	_body = null
	super()


func _make(tuning: HitsTuning) -> void:
	if _rig != null:
		_rig.release()
	_rig = HitsRig.new(true, tuning)
	_rig.full_first_party()
	_body = ScriptedPartyBody.new()
	_body.wire(_rig.hits)


# One frame: the landing heard in w4_bodies, then the landings step.
func _land(height: float) -> void:
	_rig.next_frame()
	_body.land(height)
	_rig.hits.charge_landings(_rig.clocks)


# What each hero lost through "take harm", in slot order, and every reason seen.
func _losses() -> Array[int]:
	var lost: Array[int] = [0, 0, 0, 0]
	for call: Array in _rig.receivers.harm_calls:
		var bearer: BearerId = call[0]
		lost[bearer.slot] += call[1] as int
	return lost


func _reasons() -> Array[StringName]:
	var out: Array[StringName] = []
	for call: Array in _rig.receivers.harm_calls:
		out.append(call[2])
	return out


func test_an_8_m_landing_costs_each_hero_a_share_of_their_own_limit() -> void:
	_land(MIDDLE)
	assert_eq(_losses(), [22, 19, 13, 8] as Array[int], "8 m")
	assert_eq(_reasons(), [&"fall", &"fall", &"fall", &"fall"] as Array[StringName], "reason fall")


func test_a_landing_at_safe_fall_calls_nobody() -> void:
	_land(SAFE)
	assert_eq(_rig.receivers.harm_calls.size(), 0, "3.0 m: nobody is called")


func test_the_other_heights_of_ac_34() -> void:
	_land(JUST_PAST)
	assert_eq(_losses(), [6, 5, 4, 2] as Array[int], "3.1 m")
	_make(HitsStrikes.tuning())
	_land(LOW)
	assert_eq(_losses(), [11, 10, 7, 4] as Array[int], "5.5 m")
	_make(HitsStrikes.tuning())
	_land(HIGH)
	assert_eq(_losses(), [87, 74, 51, 29] as Array[int], "13 m")
	for slot: int in BearerId.HERO_SLOTS:
		assert_true(_rig.receivers.can_be_harmed(BearerId.hero(slot)), "13 m: slot %d Standing" % slot)


func test_a_deadly_landing_puts_every_hero_down() -> void:
	_land(DEADLY)
	assert_eq(_losses(), [108, 92, 63, 36] as Array[int], "15.5 m")
	for slot: int in BearerId.HERO_SLOTS:
		assert_eq(_rig.receivers.health_of(BearerId.hero(slot)), 0, "15.5 m: slot %d Down" % slot)


func test_a_200_m_landing_is_the_same_and_reports_no_fault() -> void:
	_land(LONGEST)
	assert_eq(_losses(), [108, 92, 63, 36] as Array[int], "200 m")
	for slot: int in BearerId.HERO_SLOTS:
		assert_eq(_rig.receivers.health_of(BearerId.hero(slot)), 0, "200 m: slot %d Down" % slot)
	assert_eq(_rig.faults().size(), 0, "no fault")


func test_armour_and_wards_do_not_meet_a_fall() -> void:
	var aldith: BearerId = BearerId.hero(ALDITH)
	_rig.stats.set_stat(aldith, HitsRules.ward_stat_of(&"bodily"), WARD)
	_rig.stats.set_stat(aldith, Hits.STAT_ARMOUR, ARMOUR)
	_land(MIDDLE)
	assert_eq(_losses()[ALDITH], 22, "Aldith still loses 22")


func test_fall_pct_max_below_100_leaves_a_hero_standing() -> void:
	_make(HitsStrikes.tuning({"fall_pct_max": 90}))
	_land(LONGEST)
	assert_eq(_losses()[ALDITH], 98, "Aldith loses 98")
	assert_true(_rig.receivers.can_be_harmed(BearerId.hero(ALDITH)), "Aldith still Standing")


func test_a_drop_over_a_creature_is_one_landing_for_the_whole_height() -> void:
	# Ruling R71: touching the creature's top is no landing, so Movement announces nothing there.
	_rig.next_frame()
	_rig.hits.charge_landings(_rig.clocks)
	assert_eq(_rig.receivers.harm_calls.size(), 0, "nothing charged at the creature's top")
	_land(OVER_A_CREATURE)
	assert_eq(_losses(), [44, 37, 26, 15] as Array[int], "one landing, 10.5 m, 40%")
	assert_eq(_rig.receivers.harm_calls.size(), 4, "each hero charged once")


func test_a_landing_is_charged_in_the_landings_step_and_only_once() -> void:
	_rig.next_frame()
	_body.land(MIDDLE)
	assert_eq(_rig.receivers.harm_calls.size(), 0, "hearing the landing charges nothing")
	_rig.hits.charge_landings(_rig.clocks)
	assert_eq(_rig.receivers.harm_calls.size(), 4, "charged in w4_landings")
	_rig.next_frame()
	_rig.hits.charge_landings(_rig.clocks)
	assert_eq(_rig.receivers.harm_calls.size(), 4, "not charged again")


func test_a_down_hero_is_not_called() -> void:
	_rig.receivers.set_health(BearerId.hero(WENNA), 0)
	_land(MIDDLE)
	assert_eq(_losses(), [22, 19, 0, 8] as Array[int], "Wenna is Down")
	assert_eq(_rig.receivers.harm_calls.size(), 3, "three calls")
