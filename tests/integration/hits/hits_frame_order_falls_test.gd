## Hits story 027 (TR-hits-013, TR-hits-016): a return is charged with the frame's landings, after
## the frame's shots and before the end of the frame, and "strike resolved" carries each hit's place
## and the strike's reason (GDD rules 23, 26 and 27; AC-58, AC-53; rulings R24 and R48; ADR-0004
## Decision 2: `w4_bodies`, `w4_shots`, `w4_landings`, then `f5_end_frame`; ADR-0006's
## `strike_resolved(account)` row; ADR-0010 Decision 8: `nearest_point` gives a hit's place).
##
## Party movement and Heroes and party are not built: `ScriptedPartyBody` announces `landed` and
## `returned` as the `PartyBodyView` rows do, and Heroes and party's count at the end of the frame
## is a step this test adds to `f5_end_frame` of a real `FrameLoop`. The recording handler is
## connected to `strike_resolved` directly, as App's catalogue wires Combat presentation (R).
## Story 026's lead ruling 1: the merge window's edge, exactly `fall_merge_time`, merges.
extends "res://tests/support/test_case.gd"

const ALDITH: int = HitsRig.ALDITH
const WOLF: int = 1
const STAND_IN_HEALTH: int = 100
## The party body's height, metres (Party movement's standing body).
const PARTY_HEIGHT: float = 1.8
## Where the party stands for the fall and return cases, so its middle is not the origin.
const PARTY_FEET: Vector3 = Vector3(2.0, 0.0, 3.0)
## One world step, seconds (60 Hz).
const STEP: float = 1.0 / 60.0
## Frames a shot is stepped at most before the test gives up on it.
const MOST_STEPS: int = 30
## AC-53's landing, metres, and story 026's cheap one.
const LANDING_8: float = 8.0
const LANDING_LOW: float = 5.5
## A drop no higher than `safe_fall`, which costs nothing.
const LANDING_SAFE: float = 3.0
## The quality roll that lands solid, and the harm roll.
const ROLL_SOLID: int = 50
const HARM_ROLL: int = HitsStrikes.HARM
## The first Standing hero picked by rule 14.
const PICK_FIRST: int = 0
## Tolerance on a place, metres.
const PLACE_TOLERANCE: float = 0.001
## The shot's height above the ground, metres.
const SHOT_HEIGHT: float = 1.0

var _rig: HitsRig
var _body: ScriptedPartyBody
var _loop: FrameLoop
var _reports: Array[BlowAccount] = []
var _events: PackedStringArray = PackedStringArray()
## `harm_calls.size()` when the end-of-frame step ran.
var _calls_at_end: int = -1
var _wolf: BearerId


func before_each() -> void:
	super()
	_rig = HitsRig.new()
	_rig.full_first_party()
	_body = ScriptedPartyBody.new()
	_body.wire(_rig.hits)
	_rig.hits.strike_resolved.connect(_on_resolved)
	_wolf = BearerId.for_creature(WOLF)
	_rig.receivers.set_health(_wolf, STAND_IN_HEALTH)
	_rig.receivers.set_side(_wolf, HitsStrikes.SIDE_HOSTILE)
	_reports.clear()
	_events.clear()
	_calls_at_end = -1


func after_each() -> void:
	_rig.release()
	_rig = null
	_body = null
	if _loop != null:
		_loop.free()
		_loop = null
	super()


func _on_resolved(account: BlowAccount) -> void:
	_reports.append(account)
	_events.append("strike_resolved %s" % account.reason)


func _middle(feet: Vector3, height: float) -> Vector3:
	return feet + Vector3.UP * height * 0.5


func _stand_party(feet: Vector3) -> void:
	_rig.registry.set_body(BearerId.party(), feet, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)


func _stand_wolf(feet: Vector3) -> void:
	_rig.registry.set_body(_wolf, feet, HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)


# Steps the shots a frame at a time until a strike is resolved or `MOST_STEPS` pass.
func _step_until_resolved() -> void:
	for at: int in MOST_STEPS:
		if not _reports.is_empty():
			return
		_rig.next_frame_after(STEP)
		_rig.hits.step_shots(_rig.clocks)


func _assert_places_are(report: BlowAccount, place: Vector3, what: String) -> void:
	for hit: HitResult in report.hits:
		assert_le(hit.place.distance_to(place), PLACE_TOLERANCE,
				"%s: %s's place is %s, got %s" % [what, hit.receiver.describe(), place, hit.place])


# ---- AC-58 (rule 27): the shot first, the return with the landings, all before the count ----

var _shot_for_frame: Strike = null


func _loose_shot(_clocks: ClockView) -> void:
	if _shot_for_frame != null:
		_rig.hits.strike(_shot_for_frame)
		_shot_for_frame = null


func _body_returns(_clocks: ClockView) -> void:
	_body.return_to_safe(&"fell_out")


func _end_of_frame(_clocks: ClockView) -> void:
	_calls_at_end = _rig.receivers.harm_calls.size()
	_events.append("end_frame")


func test_ac58_a_shot_and_a_return_in_one_frame_resolve_shot_first_then_return_before_the_count() -> void:
	_stand_party(Vector3.ZERO)
	_stand_wolf(Vector3(0.0, 0.0, -3.0))
	_rig.chance.ints.assign([PICK_FIRST, ROLL_SOLID, HARM_ROLL])
	# 0.2 m short of the party body's padded side: it meets the party in the frame's one step.
	_shot_for_frame = HitsStrikes.shot(Vector3(0.0, SHOT_HEIGHT, -0.7), Vector3(0.0, 0.0, 1.0), null, _wolf)
	var source: ManualClockSource = ManualClockSource.new(ClockWriter.new(_rig.clocks))
	source.set_next(STEP, STEP)
	_loop = FrameLoop.new()
	_loop.setup(_rig.deferrer, source, _rig.clocks, Log.new(_rig.log_sink), false)
	_loop.add_step(&"w2_creatures", _loose_shot)
	_loop.add_step(&"w4_bodies", _body_returns)
	_loop.add_step(&"w4_shots", _rig.hits.step_shots)
	_loop.add_step(&"w4_landings", _rig.hits.charge_landings)
	_loop.add_step(&"f5_end_frame", _end_of_frame)

	_loop.run_frames(1, STEP)

	assert_eq(_events, PackedStringArray(["strike_resolved shot", "strike_resolved return", "end_frame"]),
			"the shot resolves, then the return is charged, then the frame ends")
	var calls: Array[Array] = _rig.receivers.harm_calls
	if assert_eq(calls.size(), 5, "one shot's harm and four heroes' return"):
		assert_eq(calls[0][2], &"shot", "the shot's harm is first")
		for at: int in range(1, calls.size()):
			assert_eq(calls[at][2], &"return", "then the return's, reason return")
	assert_eq(_calls_at_end, calls.size(), "every charge is made before the count at the end of F")
	if assert_eq(_reports.size(), 2, "two strikes resolved"):
		_assert_places_are(_reports[0], Vector3(0.0, SHOT_HEIGHT, -HitsStrikes.PARTY_BODY_RADIUS),
				"the shot on the party")


# ---- AC-53 (rule 26): the place and the reason ----

func test_ac53_a_shot_on_a_creature_carries_where_its_path_met_the_body_and_the_reason_shot() -> void:
	_stand_wolf(Vector3(0.0, 0.0, -5.0))
	_rig.chance.ints.assign([ROLL_SOLID, HARM_ROLL])
	_rig.hits.strike(HitsStrikes.shot(Vector3(0.0, SHOT_HEIGHT, -3.0), Vector3(0.0, 0.0, -1.0), null,
			BearerId.hero(ALDITH)))

	_step_until_resolved()

	if assert_eq(_reports.size(), 1, "one strike resolved"):
		assert_eq(_reports[0].reason, &"shot", "the reason shot")
		var met: Vector3 = Vector3(0.0, SHOT_HEIGHT, -5.0 + HitsStrikes.STAND_IN_RADIUS)
		if assert_eq(_reports[0].hits.size(), 1, "one hit"):
			_assert_places_are(_reports[0], met, "the shot on the creature")


func test_ac53_an_8_m_landing_carries_the_reason_fall_and_the_party_body_middle() -> void:
	_stand_party(PARTY_FEET)
	_body.land(LANDING_8)
	_rig.hits.charge_landings(_rig.clocks)

	if assert_eq(_reports.size(), 1, "one strike resolved for the landing"):
		var report: BlowAccount = _reports[0]
		assert_eq(report.reason, &"fall", "the reason fall")
		assert_eq(report.shape, Strike.Shape.DIRECT, "a direct strike")
		assert_eq(report.kind_id, &"bodily", "of the bodily kind")
		assert_null(report.striker, "struck by the world")
		if assert_eq(report.hits.size(), 4, "every Standing hero"):
			for at: int in report.hits.size():
				assert_eq(report.hits[at].harm_taken, _rig.receivers.harm_calls[at][1] as int,
						"hit %d tells the harm taken" % at)
		_assert_places_are(report, _middle(PARTY_FEET, PARTY_HEIGHT), "the landing")


func test_ac53_a_return_for_fell_out_carries_the_reason_return_not_fall() -> void:
	_stand_party(PARTY_FEET)
	_body.return_to_safe(&"fell_out")
	_rig.hits.charge_landings(_rig.clocks)

	if assert_eq(_reports.size(), 1, "one strike resolved for the return"):
		assert_eq(_reports[0].reason, &"return", "the reason return, not fall")
		assert_eq(_reports[0].hits.size(), 4, "every Standing hero")
		_assert_places_are(_reports[0], _middle(PARTY_FEET, PARTY_HEIGHT), "the return")


func test_a_landing_or_return_keeps_an_account_for_each_hero_charged() -> void:
	_stand_party(PARTY_FEET)
	_body.land(LANDING_8)
	_rig.hits.charge_landings(_rig.clocks)
	var kept: Array[HitAccount] = []
	_rig.hits.accounts(kept)
	if assert_eq(kept.size(), 4, "four accounts kept"):
		for at: int in kept.size():
			assert_eq(kept[at].receiver.slot, at, "in slot order")
			assert_eq(kept[at].harm_taken, _rig.receivers.harm_calls[at][1] as int, "the harm taken")


func test_a_landing_that_costs_nothing_announces_nothing() -> void:
	_body.land(LANDING_SAFE)
	_rig.hits.charge_landings(_rig.clocks)
	assert_eq(_reports.size(), 0, "a safe drop is not a strike")


func test_a_return_merged_into_a_dearer_landing_announces_nothing_more() -> void:
	_body.land(LANDING_8)
	_rig.hits.charge_landings(_rig.clocks)
	_rig.next_frame_after(STEP)
	_body.return_to_safe(&"fell_out")
	_rig.hits.charge_landings(_rig.clocks)
	assert_eq(_reports.size(), 1, "only the landing is told")


# ---- Story 026's lead ruling 1: exactly `fall_merge_time` apart still merges ----

func test_a_return_exactly_fall_merge_time_after_a_landing_is_merged() -> void:
	_body.land(LANDING_LOW)
	_rig.hits.charge_landings(_rig.clocks)
	_rig.next_frame_after(HitsStrikes.tuning().fall_merge_time)
	_body.return_to_safe(&"fell_out")
	_rig.hits.charge_landings(_rig.clocks)
	var aldith: Array[int] = []
	for call: Array in _rig.receivers.harm_calls:
		if (call[0] as BearerId).slot == ALDITH:
			aldith.append(call[1] as int)
	assert_eq(aldith, [11, 6] as Array[int], "11 and then only the 6 the return exceeds it by")


# ---- Rule 26's place for the other shapes ----

func test_a_direct_strike_places_its_hit_at_the_receiver_middle() -> void:
	_stand_wolf(Vector3(0.0, 0.0, -1.0))
	_rig.chance.ints.assign([ROLL_SOLID, HARM_ROLL])
	_rig.hits.strike(HitsStrikes.direct([_wolf] as Array[BearerId]))
	if assert_eq(_reports.size(), 1, "one strike resolved"):
		_assert_places_are(_reports[0], _middle(Vector3(0.0, 0.0, -1.0), HitsStrikes.STAND_IN_HEIGHT),
				"direct")


func test_a_reach_places_its_hit_nearest_the_striker_at_the_body_middle_height() -> void:
	_stand_wolf(Vector3(0.0, 0.0, -1.0))
	_rig.chance.ints.assign([ROLL_SOLID, HARM_ROLL])
	var blow: Strike = HitsStrikes.reach()
	blow.striker = BearerId.hero(ALDITH)
	HitsStrikes.sides_for(blow)
	blow.feet = Vector3.ZERO
	blow.facing = 0.0
	_rig.hits.strike(blow)
	if assert_eq(_reports.size(), 1, "one strike resolved"):
		_assert_places_are(_reports[0], Vector3(0.0, HitsStrikes.STAND_IN_HEIGHT * 0.5,
				-1.0 + HitsStrikes.STAND_IN_RADIUS), "reach")


func test_a_burst_places_its_hit_nearest_its_centre() -> void:
	_stand_wolf(Vector3(0.0, 0.0, -1.0))
	_rig.chance.ints.assign([ROLL_SOLID, HARM_ROLL])
	var centre: Vector3 = Vector3(1.5, HitsStrikes.STAND_IN_HEIGHT * 0.5, -1.0)
	_rig.hits.strike(HitsStrikes.burst(centre, 2.0, null, BearerId.hero(ALDITH)))
	if assert_eq(_reports.size(), 1, "one strike resolved"):
		_assert_places_are(_reports[0], Vector3(HitsStrikes.STAND_IN_RADIUS, centre.y, -1.0), "burst")
