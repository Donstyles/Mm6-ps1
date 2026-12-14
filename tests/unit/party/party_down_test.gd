## Heroes and party story 013: "party down" counted at the end of every drawn frame (GDD rule 10;
## States and Transitions, the party-down mark; Edge Cases "all four fall and one is raised in a
## frame", "raised after the party is down", "a save holds all four heroes at 0"; AC-12, AC-29;
## ADR-0004 Decision 2, the `f5_end_frame` row; ADR-0006 Decision 7's worked example, F5).
##
## `end_frame(clocks)` is the module's step in `f5_end_frame`. When a frame in which a hero went
## Down (or in which building ended) ends with nobody Standing, and the mark is Up, the mark goes
## Down and `party_down` is announced in its own burst. A hero raised puts the mark Up, silently.
## Some tests drive a real `FrameLoop` over a `ManualClockSource` (ADR-0004 Decision 10) with the
## end step registered in `f5_end_frame`; the rest call `end_frame` directly, as story 021's App
## line will.
extends "res://tests/support/test_case.gd"

const BLOW: StringName = &"blow"
const HEAL: StringName = &"item"
## The fourth hero's health in AC-12's start.
const LAST_HEALTH: int = 5
## AC-12's heal of a Down hero, and AC-29's.
const RAISE: int = 3
## The step of a 60 Hz frame.
const FRAME_60: float = 1.0 / 60.0
## Frames run after the fall to show nothing more is announced.
const LATER_FRAMES: int = 5

var _rig: PartyRig
var _loop: FrameLoop
var _source: ManualClockSource
# The fourth hero's -5 (and any heal) handed in at the named phase of the next frame.
var _pending: Array[Array] = []
# `party_down`s heard when F4's probe ran, one entry per frame.
var _down_before_f5: Array[int] = []


func before_each() -> void:
	_pending.clear()
	_down_before_f5.clear()


func after_each() -> void:
	if _loop != null:
		_loop.free()
		_loop = null
	_rig = null


# ---- fixtures ---------------------------------------------------------------------------------

# AC-12's start: Aldith, Corm and Wenna Down, Tobin at health 5, every fall already counted by
# an `end_frame` and every announcement forgotten.
func _three_down_rig() -> PartyRig:
	var rig: PartyRig = PartyRig.new()
	rig.build_live()
	rig.party.end_frame(rig.clocks)
	for slot: int in [PartyRig.ALDITH, PartyRig.CORM, PartyRig.WENNA]:
		_health(rig, slot, -rig.party.health_of(slot))
	_health(rig, PartyRig.TOBIN, LAST_HEALTH - rig.party.health_of(PartyRig.TOBIN))
	rig.party.end_frame(rig.clocks)
	rig.forget()
	return rig


func _health(rig: PartyRig, slot: int, amount: int, reason: StringName = BLOW) -> PoolAnswer:
	var answer: PoolAnswer = PoolAnswer.new()
	rig.party.party_pools().change_health(slot, amount, reason, answer)
	return answer


func _count(rig: PartyRig, signal_name: StringName) -> int:
	return rig.heard_names().count(signal_name)


# A real loop over the rig's clocks: the pending changes are made in `w2_creatures` (a blow) or
# `f2_input` (a menu use), F4 records how many `party_down`s were heard so far, and the module's
# `end_frame` runs in `f5_end_frame`.
func _loop_over(rig: PartyRig) -> void:
	_rig = rig
	_source = ManualClockSource.new(ClockWriter.new(rig.clocks))
	_loop = FrameLoop.new()
	_loop.setup(rig.deferrer, _source, rig.clocks, Log.new(rig.sink), false)
	_loop.add_step(&"f2_input", _menu_step)
	_loop.add_step(&"w2_creatures", _creature_step)
	_loop.add_step(&"f4_stage", _probe_step)
	_loop.add_step(&"f5_end_frame", rig.party.end_frame)


func _menu_step(_clocks: ClockView) -> void:
	_hand(&"f2_input")


func _creature_step(_clocks: ClockView) -> void:
	_hand(&"w2_creatures")


func _probe_step(_clocks: ClockView) -> void:
	_down_before_f5.append(_count(_rig, &"party_down"))


func _hand(phase: StringName) -> void:
	var left: Array[Array] = []
	for one: Array in _pending:
		if one[0] == phase:
			_health(_rig, one[1], one[2], one[3])
		else:
			left.append(one)
	_pending = left


# ---- AC-12: one fall, one announcement, at F5 --------------------------------------------------

func test_the_last_hero_falling_announces_party_down_once_at_f5_and_never_again() -> void:
	var rig: PartyRig = _three_down_rig()
	_loop_over(rig)
	_pending.append([&"w2_creatures", PartyRig.TOBIN, -LAST_HEALTH, BLOW])
	_source.set_next(FRAME_60, FRAME_60)

	_loop.run_frames(1, FRAME_60)

	assert_eq(_down_before_f5, [0] as Array[int], "nothing announced before F5")
	assert_eq(rig.heard_names(), [&"health_changed", &"band_changed", &"hero_down", &"party_down"] as Array[StringName])
	assert_true(rig.party.is_party_down(), "the mark is Down")
	_loop.run_frames(LATER_FRAMES, FRAME_60)
	assert_eq(_count(rig, &"party_down"), 1, "not again with no new fall")
	assert_eq(rig.faults(), [] as Array[String])


func test_end_frame_called_twice_in_one_frame_announces_once() -> void:
	var rig: PartyRig = _three_down_rig()
	_health(rig, PartyRig.TOBIN, -LAST_HEALTH)

	rig.party.end_frame(rig.clocks)
	rig.party.end_frame(rig.clocks)

	assert_eq(_count(rig, &"party_down"), 1)


func test_a_frame_with_no_fall_announces_nothing_even_with_nobody_standing() -> void:
	var rig: PartyRig = _three_down_rig()
	_health(rig, PartyRig.TOBIN, -LAST_HEALTH)
	rig.party.end_frame(rig.clocks)
	rig.forget()

	_health(rig, PartyRig.ALDITH, -1)
	rig.party.end_frame(rig.clocks)

	assert_eq(rig.heard_names(), [] as Array[StringName], "harm to a Down hero applies 0, no fall")


func test_party_down_is_its_own_burst_and_nothing_is_announcing_after() -> void:
	var rig: PartyRig = _three_down_rig()
	_health(rig, PartyRig.TOBIN, -LAST_HEALTH)
	var announcing: Array[bool] = []
	var listener: Callable = func() -> void: announcing.append(rig.party.is_announcing())
	rig.party.party_down.connect(listener)

	rig.party.end_frame(rig.clocks)
	rig.party.party_down.disconnect(listener)

	assert_eq(announcing, [true] as Array[bool], "announced inside a burst")
	assert_false(rig.party.is_announcing())


# ---- AC-12: a fall and a heal in one frame, either order ---------------------------------------

func test_a_fall_then_a_heal_in_one_frame_announces_no_party_down() -> void:
	var rig: PartyRig = _three_down_rig()
	_health(rig, PartyRig.TOBIN, -LAST_HEALTH)
	_health(rig, PartyRig.CORM, RAISE, HEAL)

	rig.party.end_frame(rig.clocks)

	assert_eq(_count(rig, &"party_down"), 0)
	assert_false(rig.party.is_party_down())


func test_a_heal_then_a_fall_in_one_frame_announces_no_party_down() -> void:
	var rig: PartyRig = _three_down_rig()
	_health(rig, PartyRig.CORM, RAISE, HEAL)
	_health(rig, PartyRig.TOBIN, -LAST_HEALTH)

	rig.party.end_frame(rig.clocks)

	assert_eq(_count(rig, &"party_down"), 0)
	assert_false(rig.party.is_party_down())


func test_two_falls_both_raised_in_one_frame_announce_no_party_down() -> void:
	var rig: PartyRig = _three_down_rig()
	_health(rig, PartyRig.CORM, RAISE, HEAL)
	rig.party.end_frame(rig.clocks)
	rig.forget()

	_health(rig, PartyRig.TOBIN, -LAST_HEALTH)
	_health(rig, PartyRig.CORM, -RAISE)
	_health(rig, PartyRig.TOBIN, RAISE, HEAL)
	_health(rig, PartyRig.CORM, RAISE, HEAL)
	rig.party.end_frame(rig.clocks)

	assert_eq(_count(rig, &"party_down"), 0)


func test_a_fall_and_a_heal_in_one_looped_frame_announce_no_party_down() -> void:
	var rig: PartyRig = _three_down_rig()
	_loop_over(rig)
	_pending.append([&"w2_creatures", PartyRig.TOBIN, -LAST_HEALTH, BLOW])
	_pending.append([&"w2_creatures", PartyRig.WENNA, RAISE, HEAL])
	_source.set_next(FRAME_60, FRAME_60)

	_loop.run_frames(1 + LATER_FRAMES, FRAME_60)

	assert_eq(_count(rig, &"party_down"), 0)
	assert_eq(rig.faults(), [] as Array[String])


# ---- AC-12: the world stopped ------------------------------------------------------------------

func test_a_menu_fall_with_the_world_stopped_announces_party_down_at_the_end_of_that_frame() -> void:
	var rig: PartyRig = _three_down_rig()
	_loop_over(rig)
	_pending.append([&"f2_input", PartyRig.TOBIN, -LAST_HEALTH, BLOW])
	_source.set_next(0.0, 0.0, 1.0, ClockView.Level.STOPPED, false)

	_loop.run_frames(1, FRAME_60)

	assert_eq(rig.clocks.world_step(), 0.0, "the world is stopped")
	assert_eq(_down_before_f5, [0] as Array[int], "nothing announced before F5")
	assert_eq(_count(rig, &"party_down"), 1)
	_loop.run_frames(LATER_FRAMES, FRAME_60)
	assert_eq(_count(rig, &"party_down"), 1, "not again")
	assert_eq(rig.faults(), [] as Array[String])


# ---- AC-29: raised after the party is down -----------------------------------------------------

func test_a_hero_raised_after_party_down_puts_the_mark_up_and_announces_only_its_own() -> void:
	var rig: PartyRig = _three_down_rig()
	_health(rig, PartyRig.TOBIN, -LAST_HEALTH)
	rig.party.end_frame(rig.clocks)
	rig.forget()

	_health(rig, PartyRig.WENNA, RAISE, HEAL)
	rig.party.end_frame(rig.clocks)

	assert_false(rig.party.is_party_down(), "the mark is Up")
	assert_eq(rig.heard_names(), [&"health_changed", &"band_changed", &"hero_raised"] as Array[StringName])
	for entry: Array in rig.heard:
		assert_eq(entry[1], PartyRig.WENNA, "only Wenna's own")


func test_the_raised_hero_falling_again_announces_party_down_once_more() -> void:
	var rig: PartyRig = _three_down_rig()
	_health(rig, PartyRig.TOBIN, -LAST_HEALTH)
	rig.party.end_frame(rig.clocks)
	_health(rig, PartyRig.WENNA, RAISE, HEAL)
	rig.party.end_frame(rig.clocks)
	rig.forget()

	_health(rig, PartyRig.WENNA, -RAISE)
	rig.party.end_frame(rig.clocks)
	rig.party.end_frame(rig.clocks)

	assert_eq(rig.heard_names(), [&"health_changed", &"band_changed", &"hero_down", &"party_down"] as Array[StringName])
	assert_true(rig.party.is_party_down())


# ---- building ends with all four at 0 ----------------------------------------------------------

func test_a_build_ending_with_all_four_at_0_announces_party_ready_then_party_down_at_f5() -> void:
	var rig: PartyRig = PartyRig.new()
	var task: LoadingTask = rig.party.build_task(false)
	task.begin()
	assert_eq(task.run_slice(rig.clocks), LoadingTask.Status.PROGRESSED)
	# Stand-in for story 020's saved pools (or story 017's build part): each pool set to 0 in the
	# store while Building, as the save build writes them from the record.
	for slot: int in BearerId.HERO_SLOTS:
		rig.party._book.heroes().set_health(slot, 0)

	assert_eq(task.run_slice(rig.clocks), LoadingTask.Status.DONE)
	assert_false(rig.party.is_party_down(), "the mark is Up when building ends")
	rig.party.end_frame(rig.clocks)
	rig.party.end_frame(rig.clocks)

	assert_eq(rig.heard_names(), [&"party_ready", &"party_down"] as Array[StringName])


func test_a_build_ending_with_a_hero_standing_announces_only_party_ready() -> void:
	var rig: PartyRig = PartyRig.new()
	rig.build_live()

	rig.party.end_frame(rig.clocks)

	assert_eq(rig.heard_names(), [&"party_ready"] as Array[StringName])
	assert_false(rig.party.is_party_down())


# ---- other states ------------------------------------------------------------------------------

func test_end_frame_in_no_party_and_while_building_is_silent() -> void:
	var rig: PartyRig = PartyRig.new()
	rig.party.end_frame(rig.clocks)
	var task: LoadingTask = rig.party.build_task(false)
	task.begin()
	task.run_slice(rig.clocks)
	assert_eq(rig.party.party_state(), PartyStats.PartyState.BUILDING)

	rig.party.end_frame(rig.clocks)

	assert_eq(rig.heard_names(), [] as Array[StringName])
	assert_eq(rig.faults(), [] as Array[String])
	assert_false(rig.party.is_party_down())


func test_dropping_a_down_party_puts_the_mark_up_and_the_next_build_starts_clean() -> void:
	var rig: PartyRig = _three_down_rig()
	_health(rig, PartyRig.TOBIN, -LAST_HEALTH)
	rig.party.end_frame(rig.clocks)
	assert_true(rig.party.drop_party())
	assert_false(rig.party.is_party_down(), "No party: the mark is Up")
	rig.build_live()
	rig.forget()

	rig.party.end_frame(rig.clocks)

	assert_eq(rig.heard_names(), [] as Array[StringName], "four Standing heroes, nothing")


func test_end_frame_from_inside_a_burst_is_refused_with_one_fault() -> void:
	var rig: PartyRig = _three_down_rig()
	var inner: Array[int] = []
	var listener: Callable = func(_slot: int, _reason: StringName) -> void:
		rig.party.end_frame(rig.clocks)
		inner.append(rig.heard_names().count(&"party_down"))
	rig.party.hero_down.connect(listener)

	_health(rig, PartyRig.TOBIN, -LAST_HEALTH)
	rig.party.hero_down.disconnect(listener)
	rig.party.end_frame(rig.clocks)

	assert_eq(inner, [0] as Array[int], "nothing from inside the burst")
	assert_eq(rig.faults().size(), 1, str(rig.faults()))
	assert_eq(_count(rig, &"party_down"), 1, "the frame's own end still counts")
