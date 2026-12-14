## Heroes and party story 022, the module's half (GDD rule 20, ruling R69; ADR-0005 Decisions 5 and
## 10; story 022's lead rulings 1 and 2). Game flow keeps the launch list and re-runs the same task
## objects on "Try again", so a `PartyBuildTask` that ended `DONE` starts again from step 1 when it is
## begun again; after the list's `drop_party` that is a fresh first party, Building to Live and one
## `party_ready`. Begun again on a party still Live, step 1 fails it as a late build does.
## `teardown()` lets go of the bound parts, the store and the writer, and emits nothing.
## Story type: Logic. Run by `bash tests/run.sh party`.
extends "res://tests/support/test_case.gd"

const FIRST_HEALTH: Array[int] = [108, 92, 63, 36]
const FIRST_MANA: Array[int] = [0, 0, 0, 66]
const KEY_PARTY_EXISTS: StringName = &"party.build.party_exists"
const NO_PARTY: int = PartyStats.PartyState.NO_PARTY
const BUILDING: int = PartyStats.PartyState.BUILDING
const LIVE: int = PartyStats.PartyState.LIVE
const DONE: int = LoadingTask.Status.DONE
const FAILED: int = LoadingTask.Status.FAILED
const KIND: StringName = &"hero"
# More than any first hero's health, so one change puts the hero Down.
const FELL: int = -100000


func _healths(rig: PartyRig) -> Array[int]:
	var out: Array[int] = []
	for slot: int in BearerId.HERO_SLOTS:
		out.append(rig.party.health_of(slot))
	return out


func _manas(rig: PartyRig) -> Array[int]:
	var out: Array[int] = []
	for slot: int in BearerId.HERO_SLOTS:
		out.append(rig.party.mana_of(slot))
	return out


# A flat +5 Brawn on each hero, the test's own source.
func _test_modifiers() -> Array[ModifierChange]:
	var changes: Array[ModifierChange] = []
	for slot: int in BearerId.HERO_SLOTS:
		var change: ModifierChange = ModifierChange.new()
		change.op = ModifierChange.Op.ADD
		change.bearer = BearerId.hero(slot)
		change.stat_name = &"brawn"
		change.kind = ModifierChange.Kind.FLAT
		change.value = 5.0
		change.source_system = &"test"
		change.source_item = &"ring"
		change.label = &"party.test.ring"
		changes.append(change)
	return changes


# ---- Lead ruling 2: begin() starts a DONE build again from step 1 -----------------------------

func test_a_done_build_begun_again_after_the_drop_builds_the_first_party_again() -> void:
	# Arrange: the launch list's two tasks, run once, then the party harmed, modified and Down
	var rig: PartyRig = PartyRig.new()
	var drop: LoadingTask = rig.party.drop_task()
	var build: LoadingTask = rig.party.build_task(false)
	assert_eq(rig.run_task(drop), DONE)
	assert_eq(rig.run_task(build), DONE)
	var answer: ChangeAnswer = ChangeAnswer.new()
	assert_true(rig.party.apply(_test_modifiers(), answer), String(answer.reason))
	assert_true(rig.party.party_pools().spend_mana(PartyRig.TOBIN, 56, &"spell"))
	var pool: PoolAnswer = PoolAnswer.new()
	for slot: int in BearerId.HERO_SLOTS:
		rig.party.party_pools().change_health(slot, FELL, &"blow", pool)
	rig.forget()
	# Act: "Try again" re-runs the same two task objects
	var dropped: int = rig.run_task(drop)
	var after_drop: int = rig.party.party_state()
	var rebuilt: int = rig.run_task(build)
	# Assert
	assert_eq(dropped, DONE)
	assert_eq(after_drop, NO_PARTY)
	assert_eq(rebuilt, DONE)
	assert_eq(rig.states, [NO_PARTY, BUILDING, LIVE] as Array[int], "step 1 again, then Live")
	assert_eq(_healths(rig), FIRST_HEALTH, "every hero Standing at full health")
	assert_eq(_manas(rig), FIRST_MANA, "full mana")
	for slot: int in BearerId.HERO_SLOTS:
		assert_eq(rig.party.modifier_count(BearerId.hero(slot)), 0, "no test modifier on slot %d" % (slot + 1))
	assert_eq(rig.heard_names(), [&"party_ready"] as Array[StringName], "one party_ready, no hero_raised")
	assert_eq(rig.faults(), [] as Array[String])


func test_a_done_build_begun_again_twice_gives_the_same_party_both_times() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	var drop: LoadingTask = rig.party.drop_task()
	var build: LoadingTask = rig.party.build_task(false)
	rig.run_task(drop)
	rig.run_task(build)
	var answer: ChangeAnswer = ChangeAnswer.new()
	rig.party.apply(_test_modifiers(), answer)
	rig.run_task(drop)
	rig.run_task(build)
	var first: Array = [_healths(rig), _manas(rig), rig.party.edge_of(PartyRig.ALDITH, &"brawn")]
	rig.party.apply(_test_modifiers(), answer)
	rig.forget()
	# Act
	rig.run_task(drop)
	var status: int = rig.run_task(build)
	# Assert
	assert_eq(status, DONE)
	assert_eq([_healths(rig), _manas(rig), rig.party.edge_of(PartyRig.ALDITH, &"brawn")], first)
	assert_eq(rig.heard_names(), [&"party_ready"] as Array[StringName])
	assert_eq(rig.faults(), [] as Array[String])


func test_a_done_build_begun_again_on_a_live_party_fails_party_exists_and_changes_nothing() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	var build: LoadingTask = rig.party.build_task(false)
	rig.run_task(build)
	rig.party.party_pools().change_health(PartyRig.ALDITH, -10, &"blow", PoolAnswer.new())
	rig.forget()
	# Act
	var status: int = rig.run_task(build)
	# Assert
	assert_eq(status, FAILED)
	assert_eq(build.failure_text_key(), KEY_PARTY_EXISTS)
	assert_eq(rig.party.party_state(), LIVE)
	assert_eq(rig.party.health_of(PartyRig.ALDITH), FIRST_HEALTH[0] - 10, "the Live party is untouched")
	assert_eq(rig.heard, [])
	assert_eq(rig.faults().size(), 1, str(rig.faults()))


func test_a_failed_build_begun_again_after_its_cause_is_gone_builds() -> void:
	# Arrange: failed once on a Live party, then the party dropped
	var rig: PartyRig = PartyRig.new()
	var build: LoadingTask = rig.party.build_task(false)
	rig.build_live()
	assert_eq(rig.run_task(build), FAILED)
	assert_true(rig.party.drop_party())
	rig.forget()
	# Act
	var status: int = rig.run_task(build)
	# Assert
	assert_eq(status, DONE)
	assert_eq(build.failure_text_key(), &"")
	assert_eq(rig.heard_names(), [&"party_ready"] as Array[StringName])


# ---- Lead ruling 1: teardown() ----------------------------------------------------------------

func test_teardown_lets_go_of_the_parts_so_a_later_build_runs_none() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	var journal: Array[StringName] = []
	var part: RecordingBuildPart = RecordingBuildPart.new(&"kit", journal)
	rig.party.bind_build_parts([part] as Array[PartyBuildPart])
	# Act
	rig.party.teardown()
	var status: int = rig.build_live()
	# Assert
	assert_eq(status, DONE)
	assert_eq(part.calls.size(), 0, "no bound part is kept")


func test_teardown_lets_go_of_the_store_so_a_build_from_a_save_is_refused() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	var store: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	rig.party.register_fields(store)
	# Act
	rig.party.teardown()
	var task: LoadingTask = rig.party.build_task(true)
	# Assert
	assert_true(task == null, "no store, no build from a save")
	assert_eq(rig.faults().size(), 1, str(rig.faults()))


func test_after_teardown_the_save_writer_writes_nothing_and_logs_nothing() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	var store: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	rig.party.register_fields(store)
	rig.build_live()
	rig.forget()
	# Act
	rig.party.teardown()
	rig.party.save_writer().write_to(store)
	# Assert
	assert_eq(store.ids_by_kind(KIND), [] as Array[String])
	assert_eq(rig.faults(), [] as Array[String])


func test_teardown_is_safe_twice_emits_nothing_keeps_the_binding_and_leaves_the_party_as_it_is() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	var parts: Array[PartyBuildPart] = []
	rig.party.bind_build_parts(parts)
	rig.build_live()
	rig.forget()
	# Act
	rig.party.teardown()
	rig.party.teardown()
	rig.party.bind_build_parts(parts)
	# Assert
	assert_eq(rig.heard, [], "teardown emits nothing")
	assert_eq(rig.party.party_state(), LIVE)
	assert_eq(rig.faults().size(), 1, "the later bind is refused: %s" % [rig.faults()])
