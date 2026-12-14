## Heroes and party story 014, first half: a listener's answer runs after the change in hand, in
## the order made, through the one `Deferrer` (GDD rule 19's last bullet; Edge Cases "a listener
## answers hero down by healing that hero"; AC-21 first half; ADR-0006 Decisions 5, 7 and 8).
##
## A real `FrameLoop` over a `ManualClockSource` runs the phases (ADR-0004 Decision 10) with the
## rig's real `Deferrer`: a blow is made in `w2_creatures`, a probe in `w3_conditions` reads what
## was heard after W2's drain, and the module's `end_frame` runs in `f5_end_frame`. Test listeners
## only defer a named method on `hero_down` or `party_down` (ADR-0006 Decision 5); the answer heals
## through `PartyPools`. Heroes and party itself queues nothing (it hears no signal today).
extends "res://tests/support/test_case.gd"

## A listener that answers `hero_down` (or `party_down`, for `slot`) by healing the hero by
## `amount`, deferred; it records each run as `[tag, slot, applied, announcing, heard so far]`.
class HealOnDown:
	extends RefCounted

	var tag: StringName
	var amount: int
	var slot_on_party_down: int = -1
	var runs: Array[Array] = []
	var _deferrer: Deferrer
	var _pools: PartyPools
	var _stats: PartyStats
	var _heard: Array

	func _init(listener_tag: StringName, heal: int, deferrer: Deferrer, rig: PartyRig) -> void:
		tag = listener_tag
		amount = heal
		_deferrer = deferrer
		_pools = rig.party.party_pools()
		_stats = rig.party
		_heard = rig.heard

	func _on_hero_down(slot: int, _reason: StringName) -> void:
		_deferrer.defer(_heal.bind(slot))

	func _on_party_down() -> void:
		_deferrer.defer(_heal.bind(slot_on_party_down))

	func _heal(slot: int) -> void:
		var answer: PoolAnswer = PoolAnswer.new()
		var announcing: bool = _stats.is_announcing()
		var heard_before: int = _heard.size()
		_pools.change_health(slot, amount, HEAL, answer)
		runs.append([tag, slot, answer.applied, announcing, heard_before])


const BLOW: StringName = &"blow"
const HEAL: StringName = &"item"
## AC-21's heal.
const SMALL_HEAL: int = 3
## Two heals that together pass Tobin's limit of 36: the second applies only what is left.
const BIG_HEAL: int = 30
## Tobin's health limit at the first party's spread (story 005).
const TOBIN_LIMIT: int = 36
const FRAME_60: float = 1.0 / 60.0

var _rig: PartyRig
var _loop: FrameLoop
var _source: ManualClockSource
var _listeners: Array[HealOnDown] = []
# Blows made in `w2_creatures` of the next frame: `[slot, amount]`.
var _blows: Array[Array] = []
# Per frame, at W2's step end: `[heard, pending]`; at W3: heard.
var _after_w2_step: Array[Array] = []
var _at_w3: Array[int] = []
# Per frame at F6: queued calls and party_down heard so far.
var _at_f6: Array[Array] = []


func before_each() -> void:
	_rig = PartyRig.new()
	_rig.build_live()
	_rig.party.end_frame(_rig.clocks)
	_rig.forget()
	_source = ManualClockSource.new(ClockWriter.new(_rig.clocks))
	_source.set_next(FRAME_60, FRAME_60)
	_loop = FrameLoop.new()
	_loop.setup(_rig.deferrer, _source, _rig.clocks, Log.new(_rig.sink), false)
	_loop.add_step(&"w2_creatures", _creature_step)
	_loop.add_step(&"w3_conditions", _w3_probe)
	_loop.add_step(&"f5_end_frame", _rig.party.end_frame)
	_loop.add_step(&"f6_present", _f6_probe)


func after_each() -> void:
	for listener: HealOnDown in _listeners:
		if _rig.party.hero_down.is_connected(listener._on_hero_down):
			_rig.party.hero_down.disconnect(listener._on_hero_down)
		if _rig.party.party_down.is_connected(listener._on_party_down):
			_rig.party.party_down.disconnect(listener._on_party_down)
	_listeners.clear()
	_loop.free()
	_loop = null
	_rig = null


func _listen_down(tag: StringName, heal: int) -> HealOnDown:
	var listener: HealOnDown = HealOnDown.new(tag, heal, _rig.deferrer, _rig)
	_rig.party.hero_down.connect(listener._on_hero_down)
	_listeners.append(listener)
	return listener


func _creature_step(_clocks: ClockView) -> void:
	for blow: Array in _blows:
		var answer: PoolAnswer = PoolAnswer.new()
		_rig.party.party_pools().change_health(blow[0], blow[1], BLOW, answer)
	_blows.clear()
	_after_w2_step.append([_rig.heard.size(), _rig.deferrer.pending()])


func _w3_probe(_clocks: ClockView) -> void:
	_at_w3.append(_rig.heard.size())


func _f6_probe(_clocks: ClockView) -> void:
	_at_f6.append([_rig.deferrer.pending(), _rig.heard_names().count(&"party_down")])


func _run_one_frame_with_blow(slot: int, amount: int) -> void:
	_blows.append([slot, amount])
	_loop.run_frames(1, FRAME_60)


# ---- AC-21 first half: the heal runs after the fall's burst -------------------------------------

func test_a_heal_answering_hero_down_runs_at_the_drain_after_the_fall_has_announced() -> void:
	var listener: HealOnDown = _listen_down(&"healer", SMALL_HEAL)

	_run_one_frame_with_blow(PartyRig.TOBIN, -TOBIN_LIMIT)

	assert_eq(_rig.heard_names(), [&"health_changed", &"band_changed", &"hero_down",
			&"health_changed", &"band_changed", &"hero_raised"] as Array[StringName])
	assert_eq(_after_w2_step, [[3, 1]], "at W2's step end: the fall's three announcements, one answer queued")
	assert_eq(_at_w3, [6] as Array[int], "W2's drain ran the heal before W3")
	assert_eq(listener.runs, [[&"healer", PartyRig.TOBIN, SMALL_HEAL, false, 3]],
			"the heal ran once, outside any burst, after hero_down")
	assert_eq(_rig.party.health_of(PartyRig.TOBIN), SMALL_HEAL)
	assert_false(_rig.party.is_down(PartyRig.TOBIN))
	assert_eq(_rig.heard[5], [&"hero_raised", PartyRig.TOBIN, HEAL])
	assert_eq(_rig.faults(), [] as Array[String])


func test_heroes_and_party_queues_nothing_of_its_own() -> void:
	_run_one_frame_with_blow(PartyRig.TOBIN, -TOBIN_LIMIT)

	assert_eq(_after_w2_step, [[3, 0]], "no listener: nothing queued by the fall")
	assert_eq(_rig.deferrer.pending(), 0)
	assert_eq(_rig.faults(), [] as Array[String])


# ---- FIFO: two listeners, connection order -----------------------------------------------------

func test_two_listeners_heal_in_connection_order_and_the_second_applies_only_up_to_the_limit() -> void:
	var first: HealOnDown = _listen_down(&"first", BIG_HEAL)
	var second: HealOnDown = _listen_down(&"second", BIG_HEAL)

	_run_one_frame_with_blow(PartyRig.TOBIN, -TOBIN_LIMIT)

	assert_eq(first.runs.size(), 1)
	assert_eq(second.runs.size(), 1)
	if first.runs.size() == 1 and second.runs.size() == 1:
		assert_eq(first.runs[0][2], BIG_HEAL, "the first raises Tobin by 30")
		assert_eq(second.runs[0][2], TOBIN_LIMIT - BIG_HEAL, "the second applies only the 6 left")
		assert_true(first.runs[0][4] < second.runs[0][4], "the first ran first")
	assert_eq(_rig.party.health_of(PartyRig.TOBIN), TOBIN_LIMIT)
	assert_eq(_rig.heard_names(), [&"health_changed", &"band_changed", &"hero_down",
			&"health_changed", &"band_changed", &"hero_raised", &"health_changed"] as Array[StringName],
			"30 of 36 is Whole already, so the second heal moves no band")
	assert_eq(_rig.faults(), [] as Array[String])


func test_reversing_the_connection_order_reverses_the_answers() -> void:
	var second: HealOnDown = _listen_down(&"second", BIG_HEAL)
	var first: HealOnDown = _listen_down(&"first", SMALL_HEAL)

	_run_one_frame_with_blow(PartyRig.TOBIN, -TOBIN_LIMIT)

	assert_eq(second.runs.size(), 1)
	assert_eq(first.runs.size(), 1)
	if first.runs.size() == 1 and second.runs.size() == 1:
		assert_true(second.runs[0][4] < first.runs[0][4], "connected first, answered first")
		assert_eq(second.runs[0][2], BIG_HEAL)
		assert_eq(first.runs[0][2], SMALL_HEAL)


func test_two_heroes_down_in_one_step_are_answered_in_the_order_they_fell() -> void:
	var listener: HealOnDown = _listen_down(&"healer", SMALL_HEAL)
	_blows.append([PartyRig.WENNA, -999])
	_blows.append([PartyRig.CORM, -999])

	_loop.run_frames(1, FRAME_60)

	assert_eq(listener.runs.size(), 2)
	if listener.runs.size() == 2:
		assert_eq([listener.runs[0][1], listener.runs[1][1]], [PartyRig.WENNA, PartyRig.CORM])


# ---- an answer deferred in F5 runs at F5's drain -----------------------------------------------

func test_an_answer_to_party_down_runs_at_f5s_drain_before_f6() -> void:
	for slot: int in [PartyRig.ALDITH, PartyRig.CORM, PartyRig.WENNA]:
		var answer: PoolAnswer = PoolAnswer.new()
		_rig.party.party_pools().change_health(slot, -999, BLOW, answer)
	_rig.party.end_frame(_rig.clocks)
	_rig.forget()
	var listener: HealOnDown = HealOnDown.new(&"rescuer", SMALL_HEAL, _rig.deferrer, _rig)
	listener.slot_on_party_down = PartyRig.ALDITH
	_rig.party.party_down.connect(listener._on_party_down)
	_listeners.append(listener)

	_run_one_frame_with_blow(PartyRig.TOBIN, -TOBIN_LIMIT)

	assert_eq(_at_f6, [[0, 1]], "at F6: party_down heard and its answer already run")
	assert_eq(listener.runs.size(), 1)
	assert_eq(_rig.party.health_of(PartyRig.ALDITH), SMALL_HEAL)
	assert_false(_rig.party.is_party_down(), "the raise put the mark Up")
	assert_eq(_rig.faults(), [] as Array[String])
