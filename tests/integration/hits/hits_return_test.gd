## Hits story 026 (TR-hits-013): a return to safe ground for `fell_out` or `cannot_stand` costs each
## Standing hero formula 8's share, never the last point, with the reason `return`; `stuck` costs
## nothing; Down heroes are not called. A landing and a return within `fall_merge_time` of each
## other on the world clock, in either order, cost the larger of the two in all (GDD rule 23,
## formulas 7 and 8; AC-35, AC-36, AC-48; ADR-0018 Decision 5; ADR-0004).
##
## Party movement is not built: `ScriptedPartyBody` announces `landed` and `returned` as the
## `PartyBodyView` rows do. Down is a hero whose `RecordingReceivers` health is 0.
extends "res://tests/support/test_case.gd"

const ALDITH: int = HitsRig.ALDITH
const CORM: int = HitsRig.CORM
const WENNA: int = HitsRig.WENNA
const TOBIN: int = HitsRig.TOBIN
## AC-35's health.
const ALDITH_HURT: int = 60
const TOBIN_HURT: int = 4
const CORM_LAST_POINT: int = 1
## Low enough that a return's cost (17) is held at `health - 1`.
const ALDITH_LOW: int = 10
## Heights, metres.
const LOW: float = 5.5
const MIDDLE: float = 8.0
const DEADLY: float = 15.5
## World seconds between the two announcements: inside and outside `fall_merge_time` (1.0 s).
const SOON: float = 0.5
const LATER: float = 1.5

var _rig: HitsRig
var _body: ScriptedPartyBody


func before_each() -> void:
	super()
	_make()


func after_each() -> void:
	_rig.release()
	_rig = null
	_body = null
	super()


func _make() -> void:
	if _rig != null:
		_rig.release()
	_rig = HitsRig.new()
	_rig.full_first_party()
	_body = ScriptedPartyBody.new()
	_body.wire(_rig.hits)


func _hurt_party() -> void:
	_rig.receivers.set_health(BearerId.hero(ALDITH), ALDITH_HURT)
	_rig.receivers.set_health(BearerId.hero(TOBIN), TOBIN_HURT)
	_rig.receivers.set_health(BearerId.hero(CORM), CORM_LAST_POINT)
	_rig.receivers.set_health(BearerId.hero(WENNA), 0)


# One frame `after` world seconds on: what Movement announced, then the landings step.
func _return(cause: StringName, after: float = 0.0) -> void:
	_rig.next_frame_after(after)
	_body.return_to_safe(cause)
	_rig.hits.charge_landings(_rig.clocks)


func _land(height: float, after: float = 0.0) -> void:
	_rig.next_frame_after(after)
	_body.land(height)
	_rig.hits.charge_landings(_rig.clocks)


# Every "take harm" amount on `slot`, in order, and each reason.
func _charges(slot: int) -> Array[int]:
	var out: Array[int] = []
	for call: Array in _rig.receivers.harm_calls:
		var bearer: BearerId = call[0]
		if bearer.slot == slot:
			out.append(call[1] as int)
	return out


func _health(slot: int) -> int:
	return _rig.receivers.health_of(BearerId.hero(slot))


func _assert_ac_35(cause: StringName) -> void:
	_hurt_party()
	_return(cause)
	assert_eq(_health(ALDITH), 43, "%s: Aldith left with 43" % cause)
	assert_eq(_health(TOBIN), 1, "%s: Tobin left with 1" % cause)
	assert_eq(_charges(CORM).size(), 0, "%s: Corm not called" % cause)
	assert_eq(_charges(WENNA).size(), 0, "%s: Wenna not called" % cause)
	assert_eq(_rig.receivers.harm_calls.size(), 2, "%s: two calls" % cause)
	for call: Array in _rig.receivers.harm_calls:
		assert_eq(call[2], &"return", "%s: reason return" % cause)


func test_a_return_for_fell_out_costs_a_share_but_never_the_last_point() -> void:
	_assert_ac_35(&"fell_out")


func test_a_return_for_cannot_stand_costs_the_same() -> void:
	_assert_ac_35(&"cannot_stand")


func test_a_return_for_stuck_calls_nobody() -> void:
	_hurt_party()
	_return(&"stuck")
	assert_eq(_rig.receivers.harm_calls.size(), 0, "stuck: nobody is called")


func test_an_unknown_cause_is_a_fault_and_costs_nothing() -> void:
	_return(&"blown_away")
	assert_eq(_rig.receivers.harm_calls.size(), 0, "nobody is called")
	assert_eq(_rig.faults().size(), 1, "one fault")


func test_a_return_soon_after_a_dear_landing_costs_nothing_more() -> void:
	_land(MIDDLE)
	_return(&"fell_out", SOON)
	assert_eq(_charges(ALDITH), [22] as Array[int], "22 and then nothing more")


func test_a_return_soon_after_a_cheap_landing_costs_the_difference() -> void:
	_land(LOW)
	_return(&"fell_out", SOON)
	assert_eq(_charges(ALDITH), [11, 6] as Array[int], "11 and then 6")


func test_a_return_long_after_a_landing_costs_in_full() -> void:
	_land(LOW)
	_return(&"fell_out", LATER)
	assert_eq(_charges(ALDITH), [11, 17] as Array[int], "11 and then 17")


func test_a_landing_soon_after_a_return_costs_the_difference() -> void:
	_return(&"cannot_stand")
	_land(MIDDLE, SOON)
	assert_eq(_charges(ALDITH), [17, 5] as Array[int], "17 and then 5")
	assert_eq(_health(ALDITH), 86, "leaving 86")


func test_a_deadly_landing_soon_after_a_return_still_puts_a_hero_down() -> void:
	_return(&"cannot_stand")
	_land(DEADLY, SOON)
	assert_eq(_charges(ALDITH), [17, 91] as Array[int], "17 and then 91")
	assert_eq(_health(ALDITH), 0, "Aldith is Down")


func test_a_landing_long_after_a_return_costs_in_full() -> void:
	_return(&"cannot_stand")
	_land(MIDDLE, LATER)
	assert_eq(_charges(ALDITH), [17, 22] as Array[int], "17 and then 22")


func test_a_landing_and_a_return_in_one_frame_are_merged() -> void:
	_rig.next_frame()
	_body.land(LOW)
	_body.return_to_safe(&"cannot_stand")
	_rig.hits.charge_landings(_rig.clocks)
	assert_eq(_charges(ALDITH), [11, 6] as Array[int], "11 and then 6, in one step")


func test_the_merge_window_is_measured_on_the_world_clock() -> void:
	# Frames with no world step (the world held) add no world time, however many pass.
	_land(LOW)
	for frame: int in 5:
		_rig.next_frame()
	_return(&"fell_out")
	assert_eq(_charges(ALDITH), [11, 6] as Array[int], "still within fall_merge_time")


func test_a_merge_compares_costs_not_the_amounts_taken() -> void:
	# Aldith at 10: the return costs 17 and is held to 9; the 8 m landing 0.5 s later costs 22,
	# and is charged 22 - 17 = 5 (rule 23: "the costs are compared and not the amounts taken").
	_rig.receivers.set_health(BearerId.hero(ALDITH), ALDITH_LOW)
	_return(&"cannot_stand")
	_land(MIDDLE, SOON)
	assert_eq(_charges(ALDITH), [9, 5] as Array[int], "9 and then 5")
