## Hits story 033 (TR-hits-018): when the party leaves an area every shot in flight is spent, with
## no hit, no harm, no whiff and no answer to its issuer, and nothing Hits holds about the place
## carries into the next one: no creature number's `stagger_rest` (story 017, lead ruling 5) and no
## hero's ground merge window (story 026, lead ruling 4), both emptied by `HitsStore.clear()` (GDD
## rules 28 and 29, AC-44; ADR-0008 Decision 8: Hits is D on `area_left` and announces nothing;
## ADR-0010 Decision 11: a shot whose issuer's place has unloaded is spent with no call; ADR-0005:
## Hits saves nothing).
##
## World structure is not built: `ScriptedAreaLeaving` announces `area_left` as `LeavePlaceTask`
## slice 2 does, and the test drains the one deferrer as FrameLoop does after `step_loading`.
## Save and load is not built either (ADR-0003 Proposed): the save half runs against the seam a
## load passes through, `leave_place_task(&"")` announcing `area_left` for the played place
## (ADR-0008 Decision 4), then `party_ready` from the party build. The real save and load re-runs
## it when that epic exists.
extends "res://tests/support/test_case.gd"

## One frame at 60 a second, world Running.
const FRAME: float = 1.0 / 60.0
const ALDITH: int = HitsRig.ALDITH
const CORM: int = HitsRig.CORM
## The stand-in creature's number; a creature of the same number stands in the next place.
const WOLF: int = 1
## Enough health that nobody goes down.
const HEALTH: int = 1000
## The party's body height (Party movement and camera, rule 1).
const PARTY_HEIGHT: float = 1.8
## The stand-in 10 m ahead of the party, middle to middle; the shot leaves at 0.9 m.
const WOLF_DISTANCE: float = 10.0
const SHOT_HEIGHT: float = 0.9
## Frames the shot flies before the party leaves: well short of the 29 it needs to meet the wolf.
const FLOWN_BEFORE_LEAVING: int = 5
## The place left, and the place loaded (a load passes `&""`; the name left is the held one).
const PLACE_LEFT: StringName = &"test_place_a"
## The stand-in's footing; the stagger blows' jolt equals it, so each meets it (formula 6).
const WOLF_FOOTING: int = 40
## World seconds between the two blows on the same creature number, and between a landing and a
## return: inside both `stagger_rest` and `fall_merge_time` (checked against the data).
const SOON: float = 0.5
## Story 026's middle-sized landing: 5.5 m.
const LOW: float = 5.5

var _rig: HitsRig
var _leaving: ScriptedAreaLeaving
var _body: ScriptedPartyBody
var _issuer: RecordingStrikeIssuer
var _wolf: BearerId
var _resolved: Array[BlowAccount] = []
var _whiffs: Array[Strike] = []
var _staggers: Array[BearerId] = []


func before_each() -> void:
	super()
	_rig = HitsRig.new()
	_rig.first_party(HEALTH)
	_rig.registry.set_body(BearerId.party(), Vector3.ZERO, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)
	_wolf = BearerId.for_creature(WOLF)
	_rig.registry.set_body(_wolf, Vector3(0.0, 0.0, -WOLF_DISTANCE), HitsStrikes.STAND_IN_RADIUS,
			HitsStrikes.STAND_IN_HEIGHT)
	_rig.receivers.set_health(_wolf, HEALTH)
	_rig.receivers.set_side(_wolf, HitsStrikes.SIDE_HOSTILE)
	_rig.stats.set_stat(_wolf, Hits.STAT_FOOTING, WOLF_FOOTING)
	_issuer = RecordingStrikeIssuer.new()
	_leaving = ScriptedAreaLeaving.new()
	_leaving.wire(_rig.hits)
	_body = ScriptedPartyBody.new()
	_body.wire(_rig.hits)
	_resolved.clear()
	_whiffs.clear()
	_staggers.clear()
	_rig.hits.strike_resolved.connect(_on_resolved)
	_rig.hits.whiffed.connect(_on_whiffed)
	_rig.hits.staggered.connect(_on_staggered)


func after_each() -> void:
	_rig.release()
	_rig = null
	_issuer = null
	_resolved.clear()
	_whiffs.clear()
	_staggers.clear()
	super()


func _on_resolved(account: BlowAccount) -> void:
	_resolved.append(account)


func _on_whiffed(blow: Strike) -> void:
	_whiffs.append(blow)


func _on_staggered(receiver: BearerId) -> void:
	_staggers.append(receiver)


# Corm's shot from the party's middle, along `direction` (FORWARD meets the wolf).
func _corm_shot(direction: Vector3) -> Strike:
	var blow: Strike = HitsStrikes.shot(Vector3(0.0, SHOT_HEIGHT, 0.0), direction, _issuer,
			BearerId.hero(CORM))
	blow.rolls_quality = false
	return blow


# `count` frames of one world step each, the shots' step in each.
func _fly(count: int) -> void:
	for frame: int in count:
		_rig.next_frame_after(FRAME)
		_rig.hits.step_shots(_rig.clocks)


# Frames enough for any shot here to reach its range and one more.
func _frames_past_range() -> int:
	return ceili(HitsStrikes.SHOT_RANGE / HitsStrikes.SHOT_SPEED / FRAME) + 1


# The party leaves the place: `area_left` in F0, Hits' answer at the drain after `step_loading`.
func _leave() -> void:
	_leaving.leave(PLACE_LEFT)
	_rig.deferrer.drain()


func _assert_nothing_happened(what: String) -> void:
	assert_eq(_issuer.answers.size(), 0, "%s: the issuer is not answered" % what)
	assert_eq(_resolved.size(), 0, "%s: no strike resolved" % what)
	assert_eq(_whiffs.size(), 0, "%s: no whiff" % what)
	assert_eq(_rig.receivers.harm_calls.size(), 0, "%s: nobody harmed" % what)
	assert_eq(_rig.faults().size(), 0, "%s: no fault" % what)


# ---- Controls: the same shots, the party staying ----

func test_control_a_shot_left_flying_meets_the_stand_in() -> void:
	_rig.hits.strike(_corm_shot(Vector3.FORWARD))
	_fly(_frames_past_range())
	assert_eq(_issuer.answers.size(), 1, "the shot is answered")
	assert_eq(_resolved.size(), 1, "and resolved on the wolf")


func test_control_a_shot_that_meets_nothing_whiffs_at_its_range() -> void:
	_rig.hits.strike(_corm_shot(Vector3.BACK))
	_fly(_frames_past_range())
	assert_eq(_whiffs.size(), 1, "the shot whiffs at its range")


# ---- AC-44, the leaving half (rule 29) ----

func test_ac44_leaving_spends_a_shot_bound_for_a_receiver_with_no_call() -> void:
	_rig.hits.strike(_corm_shot(Vector3.FORWARD))
	_fly(FLOWN_BEFORE_LEAVING)
	_leave()
	_fly(_frames_past_range())
	_assert_nothing_happened("after leaving")


func test_ac44_leaving_spends_a_shot_bound_for_nothing_with_no_whiff() -> void:
	_rig.hits.strike(_corm_shot(Vector3.BACK))
	_fly(FLOWN_BEFORE_LEAVING)
	_leave()
	_fly(_frames_past_range())
	_assert_nothing_happened("after leaving")


func test_ac44_the_answer_waits_for_the_drain() -> void:
	# ADR-0008 Decision 8: Hits is D on `area_left`; nothing is spent inside the announcement.
	var blow: Strike = _corm_shot(Vector3.FORWARD)
	_rig.hits.strike(blow)
	_leaving.leave(PLACE_LEFT)
	_rig.hits.strike(blow)
	assert_eq(_rig.faults().size(), 1, "before the drain the shot still flies: handing it again is refused")
	_rig.deferrer.drain()
	_fly(_frames_past_range())
	assert_eq(_issuer.answers.size(), 0, "after the drain it is spent")


func test_ac44_leaving_frees_every_shot_slot() -> void:
	var most: int = HitsStrikes.tuning().max_shots
	for shot: int in most:
		_rig.hits.strike(_corm_shot(Vector3.BACK))
	_rig.hits.strike(_corm_shot(Vector3.BACK))
	assert_eq(_rig.faults().size(), 1, "control: one past max_shots is refused while they fly")
	_leave()
	_rig.next_frame()
	_rig.hits.strike(_corm_shot(Vector3.FORWARD))
	assert_eq(_rig.faults().size(), 1, "after leaving, a new shot is taken")
	_fly(_frames_past_range())
	assert_eq(_issuer.answers.size(), 1, "only the new shot is answered")
	assert_eq(_whiffs.size(), 0, "none of the spent shots whiffs")


# ---- AC-44, the save half (rule 28), against the load's seam ----

func test_ac44_after_a_load_no_shot_exists() -> void:
	# A save is made in play, so the place held is played: the load's `leave_place_task(&"")`
	# announces `area_left` for it (ADR-0008 Decision 4), and the party build announces
	# `party_ready`. Hits registers no field with the save, so nothing it held comes back.
	_rig.hits.strike(_corm_shot(Vector3.FORWARD))
	_fly(FLOWN_BEFORE_LEAVING)
	_leaving.leave(PLACE_LEFT)
	_rig.deferrer.drain()
	_rig.hits._on_party_ready()
	_rig.deferrer.drain()
	_fly(_frames_past_range())
	_assert_nothing_happened("after the load")


# ---- Story 017 ruling 5: no creature number's rest carries into the next place ----

func _jolt_on_wolf() -> Strike:
	var named: Array[BearerId] = [_wolf]
	var blow: Strike = HitsStrikes.direct(named, _issuer, BearerId.hero(ALDITH))
	blow.rolls_quality = false
	blow.jolt = WOLF_FOOTING
	return blow


func _second_blow_staggers(leave_between: bool) -> bool:
	assert_true(SOON < HitsStrikes.tuning().stagger_rest, "SOON falls inside stagger_rest")
	_rig.hits.strike(_jolt_on_wolf())
	assert_eq(_staggers.size(), 1, "the first blow staggers")
	if leave_between:
		_leave()
	_rig.next_frame_after(SOON)
	_rig.hits.strike(_jolt_on_wolf())
	return _staggers.size() == 2


func test_control_without_leaving_the_same_creature_number_still_rests() -> void:
	assert_false(_second_blow_staggers(false), "inside stagger_rest the second blow does not stagger")


func test_r17_5_after_leaving_a_creature_of_the_same_number_is_not_resting() -> void:
	assert_true(_second_blow_staggers(true), "the next place's creature number 1 staggers")


# ---- Story 026 ruling 4: no hero's ground merge window carries into the next place ----

func _aldith_charges() -> Array[int]:
	var out: Array[int] = []
	for call: Array in _rig.receivers.harm_calls:
		var bearer: BearerId = call[0]
		if bearer.kind == BearerId.Kind.HERO and bearer.slot == ALDITH:
			out.append(call[1] as int)
	return out


func _land_then_return(leave_between: bool) -> Array[int]:
	var tuning: HitsTuning = HitsStrikes.tuning()
	assert_true(SOON <= tuning.fall_merge_time, "SOON falls inside fall_merge_time")
	_rig.full_first_party()
	_rig.next_frame()
	_body.land(LOW)
	_rig.hits.charge_landings(_rig.clocks)
	if leave_between:
		_leave()
	_rig.next_frame_after(SOON)
	_body.return_to_safe(&"fell_out")
	_rig.hits.charge_landings(_rig.clocks)
	return _aldith_charges()


func test_control_without_leaving_a_return_soon_after_a_landing_is_merged() -> void:
	var tuning: HitsTuning = HitsStrikes.tuning()
	var limit: int = HitsRig.FIRST_PARTY_LIMITS[ALDITH]
	var landing: int = HitsRules.fall_cost(LOW, limit, tuning)
	var full_return: int = HitsRules.return_cost(limit, tuning)
	assert_eq(_land_then_return(false),
			[landing, HitsRules.merged_charge(full_return, landing)] as Array[int],
			"merged: the return costs only the difference")


func test_r26_4_after_leaving_a_return_is_charged_in_full() -> void:
	var tuning: HitsTuning = HitsStrikes.tuning()
	var limit: int = HitsRig.FIRST_PARTY_LIMITS[ALDITH]
	var landing: int = HitsRules.fall_cost(LOW, limit, tuning)
	var full_return: int = HitsRules.return_cost(limit, tuning)
	assert_ne(HitsRules.merged_charge(full_return, landing), full_return,
			"the fixture makes a merge show")
	assert_eq(_land_then_return(true), [landing, full_return] as Array[int],
			"the window closed on leaving: the return is charged in full")


func test_r26_4_after_leaving_the_window_opens_afresh_from_the_next_charge() -> void:
	# Leaving must close the window, not only forget its cost: the full return opens a new one, so a
	# landing soon after it merges with the return (ruling 2: a merge closes the window; a window
	# left open by the old place would have been closed by the return instead).
	var tuning: HitsTuning = HitsStrikes.tuning()
	var limit: int = HitsRig.FIRST_PARTY_LIMITS[ALDITH]
	var landing: int = HitsRules.fall_cost(LOW, limit, tuning)
	var full_return: int = HitsRules.return_cost(limit, tuning)
	var expected: Array[int] = [landing, full_return]
	var merged_landing: int = HitsRules.merged_charge(landing, full_return)
	assert_ne(merged_landing, landing, "the fixture makes the second merge show")
	if merged_landing > 0:
		expected.append(merged_landing)
	_land_then_return(true)
	_rig.next_frame_after(SOON)
	_body.land(LOW)
	_rig.hits.charge_landings(_rig.clocks)
	assert_eq(_aldith_charges(), expected, "the landing merges with the return after leaving")


# ---- Lead ruling 2 (2026-12-14): `party_ready` alone also spends every shot, and only shots ----
# A route that reaches a load with no `area_left` (a load from Title) must not carry a shot into
# the new world. `party_ready` is answered at the drain (ADR-0006's row, Hits D), and spends the
# shots with no hit, no whiff and no answer, as leaving does; nothing else is cleared.

# The party is built for a new game, a load or "Try again", with no `area_left` before it.
func _party_ready() -> void:
	_rig.hits._on_party_ready()
	_rig.deferrer.drain()


func test_ruling2_party_ready_spends_a_shot_bound_for_a_receiver_with_no_call() -> void:
	_rig.hits.strike(_corm_shot(Vector3.FORWARD))
	_fly(FLOWN_BEFORE_LEAVING)
	_party_ready()
	_fly(_frames_past_range())
	_assert_nothing_happened("after party_ready")


func test_ruling2_party_ready_spends_a_shot_bound_for_nothing_with_no_whiff() -> void:
	_rig.hits.strike(_corm_shot(Vector3.BACK))
	_fly(FLOWN_BEFORE_LEAVING)
	_party_ready()
	_fly(_frames_past_range())
	_assert_nothing_happened("after party_ready")


func test_ruling2_party_ready_spends_at_the_drain() -> void:
	var blow: Strike = _corm_shot(Vector3.FORWARD)
	_rig.hits.strike(blow)
	_rig.hits._on_party_ready()
	# A new frame empties the frame's handed list, so only a shot still in flight refuses it.
	_rig.next_frame()
	_rig.hits.strike(blow)
	assert_eq(_rig.faults().size(), 1, "before the drain the shot still flies: handing it again is refused")
	_rig.deferrer.drain()
	_fly(_frames_past_range())
	assert_eq(_issuer.answers.size(), 0, "after the drain it is spent")


func test_ruling2_party_ready_frees_every_shot_slot() -> void:
	var most: int = HitsStrikes.tuning().max_shots
	for shot: int in most:
		_rig.hits.strike(_corm_shot(Vector3.BACK))
	_party_ready()
	_rig.next_frame()
	_rig.hits.strike(_corm_shot(Vector3.FORWARD))
	assert_eq(_rig.faults().size(), 0, "after party_ready, a new shot is taken")
	_fly(_frames_past_range())
	assert_eq(_issuer.answers.size(), 1, "only the new shot is answered")
	assert_eq(_whiffs.size(), 0, "none of the spent shots whiffs")


func test_ruling2_party_ready_keeps_a_creature_numbers_rest() -> void:
	# Shots only: `party_ready` is not leaving, so `last_staggered` stays.
	_rig.hits.strike(_jolt_on_wolf())
	assert_eq(_staggers.size(), 1, "the first blow staggers")
	_party_ready()
	_rig.next_frame_after(SOON)
	_rig.hits.strike(_jolt_on_wolf())
	assert_eq(_staggers.size(), 1, "inside stagger_rest the second blow still does not stagger")


func test_ruling2_party_ready_keeps_the_ground_merge_window() -> void:
	# Shots only (story 026 ruling 4 keeps `party_ready` from closing the window).
	var tuning: HitsTuning = HitsStrikes.tuning()
	var limit: int = HitsRig.FIRST_PARTY_LIMITS[ALDITH]
	var landing: int = HitsRules.fall_cost(LOW, limit, tuning)
	var full_return: int = HitsRules.return_cost(limit, tuning)
	_rig.full_first_party()
	_rig.next_frame()
	_body.land(LOW)
	_rig.hits.charge_landings(_rig.clocks)
	_party_ready()
	_rig.next_frame_after(SOON)
	_body.return_to_safe(&"fell_out")
	_rig.hits.charge_landings(_rig.clocks)
	assert_eq(_aldith_charges(), [landing, HitsRules.merged_charge(full_return, landing)] as Array[int],
			"still merged after party_ready")
