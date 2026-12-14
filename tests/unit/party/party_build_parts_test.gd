## Heroes and party story 017, the build parts (GDD rule 20; Edge Cases "a modifier added while
## Building"; AC-22, new-game form; ADR-0018 Decision 9, Key Interfaces `bind_build_parts`,
## Guideline 9, Validation 11's new-game form; ADR-0005 Decision 2). `bind_build_parts` is called
## once; the building step runs each bound part's `rebuild_party(store, from_save)` once, in bind
## order, one part a slice, after the records are filled (step 1) and before step 3; modifiers a
## part adds take effect silently and the pools are filled at the end; `party_ready` is the only
## announcement of the build.
##
## A part's `on_rebuild` is a Callable to a method of this suite (held by object id, not a strong
## reference), and the suite keeps the module in `_party`: a lambda capturing the rig would make
## module, part and rig hold each other (a leak at exit).
extends "res://tests/support/test_case.gd"

const SYSTEM: StringName = &"test_kit"
const LABEL: StringName = &"party.test.ring"
# Formula 3 for the Warden (base 44, 4 per Grit) at Grit 16, and at Grit 18 (AC-22).
const ALDITH_HEALTH: int = 108
const ALDITH_HEALTH_WITH_GRIT_2: int = 116

# The module the parts' callbacks read, and what each callback saw: `[label, state, records filled,
# heard so far]`.
var _rig: PartyRig = null
var _seen: Array = []
var _answers: Array[ChangeAnswer] = []


func after_each() -> void:
	_rig = null
	_seen.clear()
	_answers.clear()


# ---- fixtures ---------------------------------------------------------------------------------

func _parts(labels: Array[StringName], journal: Array[StringName]) -> Array[PartyBuildPart]:
	var parts: Array[PartyBuildPart] = []
	for label: StringName in labels:
		var part: RecordingBuildPart = RecordingBuildPart.new(label, journal)
		part.on_rebuild = _look.bind(label)
		parts.append(part)
	return parts


# A part's callback: what the module looks like while it runs.
func _look(_store: WorldState, _from_save: bool, label: StringName) -> void:
	var record: HeroRecord = HeroRecord.new()
	var filled: bool = true
	for slot: int in BearerId.HERO_SLOTS:
		filled = filled and _rig.party.hero_of(slot, record)
	_seen.append([label, _rig.party.party_state(), filled, _rig.heard.size()])


func _change(op: ModifierChange.Op, bearer: BearerId, stat_name: StringName, value: float) -> ModifierChange:
	var change: ModifierChange = ModifierChange.new()
	change.op = op
	change.bearer = bearer
	change.stat_name = stat_name
	change.kind = ModifierChange.Kind.FLAT
	change.value = value
	change.source_system = SYSTEM
	change.source_item = &"kit"
	change.label = LABEL
	return change


# A part's callback: +2 Grit on the Warden (AC-22).
func _grit_ring(_store: WorldState, _from_save: bool) -> void:
	var changes: Array[ModifierChange] = [_change(ModifierChange.Op.ADD, BearerId.hero(PartyRig.ALDITH), &"grit", 2.0)]
	var answer: ChangeAnswer = ChangeAnswer.new()
	_rig.party.apply(changes, answer)
	_answers.append(answer)


# A part's callback: a modifier of value 0 (refused `zero_value`).
func _bad_modifier(_store: WorldState, _from_save: bool) -> void:
	var changes: Array[ModifierChange] = [_change(ModifierChange.Op.ADD, BearerId.hero(PartyRig.CORM), &"brawn", 0.0)]
	var answer: ChangeAnswer = ChangeAnswer.new()
	_rig.party.apply(changes, answer)
	_answers.append(answer)


# ---- Validation 11, new-game form --------------------------------------------------------------

func test_three_parts_run_once_each_in_bind_order_after_the_records_and_before_party_ready() -> void:
	# Arrange
	_rig = PartyRig.new()
	var journal: Array[StringName] = []
	var parts: Array[PartyBuildPart] = _parts([&"source", &"conditions", &"granter"] as Array[StringName], journal)
	_rig.party.bind_build_parts(parts)
	# Act
	var status: int = _rig.build_live()
	# Assert
	assert_eq(status, LoadingTask.Status.DONE)
	assert_eq(journal, [&"source", &"conditions", &"granter"] as Array[StringName], "bind order, once each")
	for part: PartyBuildPart in parts:
		var calls: Array[Array] = (part as RecordingBuildPart).calls
		assert_eq(calls.size(), 1, "called once")
		if calls.size() == 1:
			assert_true(calls[0][1] == null, "the module's store: null, since this rig never calls register_fields (story 019 sets it)")
			assert_eq(calls[0][2], false, "from_save false")
	var building: int = PartyStats.PartyState.BUILDING
	assert_eq(_seen, [[&"source", building, true, 0], [&"conditions", building, true, 0],
			[&"granter", building, true, 0]], "Building, records filled, nothing announced yet")
	assert_eq(_rig.heard, [[&"party_ready"]], "party_ready is the only announcement")
	assert_eq(_rig.faults(), [] as Array[String])


func test_each_part_runs_in_its_own_slice() -> void:
	# Arrange
	_rig = PartyRig.new()
	var journal: Array[StringName] = []
	_rig.party.bind_build_parts(_parts([&"a", &"b", &"c"] as Array[StringName], journal))
	# Act
	_rig.build_live()
	# Assert: step 1, three parts, step 3.
	var progressed: int = LoadingTask.Status.PROGRESSED
	assert_eq(_rig.statuses, [progressed, progressed, progressed, progressed, LoadingTask.Status.DONE] as Array[int])
	var building: int = PartyStats.PartyState.BUILDING
	assert_eq(_rig.states, [PartyStats.PartyState.NO_PARTY, building, building, building, building,
			PartyStats.PartyState.LIVE] as Array[int])


func test_with_no_parts_bound_the_build_is_step_1_then_step_3() -> void:
	# Arrange
	_rig = PartyRig.new()
	# Act
	var status: int = _rig.build_live()
	# Assert
	assert_eq(status, LoadingTask.Status.DONE)
	assert_eq(_rig.statuses, [LoadingTask.Status.PROGRESSED, LoadingTask.Status.DONE] as Array[int])


# ---- AC-22, new-game form ----------------------------------------------------------------------

func test_a_part_adding_2_grit_to_the_warden_gives_limit_and_health_116_and_only_party_ready() -> void:
	# Arrange
	_rig = PartyRig.new()
	var journal: Array[StringName] = []
	var part: RecordingBuildPart = RecordingBuildPart.new(&"kit", journal)
	part.on_rebuild = _grit_ring
	var parts: Array[PartyBuildPart] = [part]
	_rig.party.bind_build_parts(parts)
	# Act
	_rig.build_live()
	# Assert
	assert_eq(_answers.size(), 1)
	if _answers.size() == 1:
		assert_true(_answers[0].accepted, "accepted while Building")
	assert_eq(_rig.party.stat_value(BearerId.hero(PartyRig.ALDITH), &"max_health"), float(ALDITH_HEALTH_WITH_GRIT_2))
	assert_eq(_rig.party.health_of(PartyRig.ALDITH), ALDITH_HEALTH_WITH_GRIT_2, "the unset pool filled to the limit")
	assert_eq(_rig.heard, [[&"party_ready"]], "nothing but party_ready")


func test_a_part_whose_modifier_is_refused_does_not_stop_the_build() -> void:
	# Arrange
	_rig = PartyRig.new()
	var journal: Array[StringName] = []
	var bad: RecordingBuildPart = RecordingBuildPart.new(&"bad", journal)
	bad.on_rebuild = _bad_modifier
	var after: RecordingBuildPart = RecordingBuildPart.new(&"after", journal)
	var parts: Array[PartyBuildPart] = [bad, after]
	_rig.party.bind_build_parts(parts)
	# Act
	var status: int = _rig.build_live()
	# Assert
	assert_eq(status, LoadingTask.Status.DONE)
	assert_eq(journal, [&"bad", &"after"] as Array[StringName], "the next part still runs")
	assert_eq(_answers.size(), 1)
	if _answers.size() == 1:
		assert_eq([_answers[0].accepted, _answers[0].reason], [false, PartyRules.ZERO_VALUE], "the part is told why")
	assert_eq(_rig.party.modifier_count(BearerId.hero(PartyRig.CORM)), 0)
	assert_eq(_rig.heard, [[&"party_ready"]])


func test_a_build_abandoned_between_parts_goes_back_to_no_party_and_runs_no_later_part() -> void:
	# Arrange
	_rig = PartyRig.new()
	var journal: Array[StringName] = []
	_rig.party.bind_build_parts(_parts([&"a", &"b"] as Array[StringName], journal))
	var task: LoadingTask = _rig.party.build_task(false)
	task.begin()
	task.run_slice(_rig.clocks)
	task.run_slice(_rig.clocks)
	# Act
	task.abandon()
	# Assert
	assert_eq(journal, [&"a"] as Array[StringName])
	assert_eq(_rig.party.party_state(), PartyStats.PartyState.NO_PARTY)
	assert_eq(_rig.heard, [])


func test_a_second_build_runs_every_part_again() -> void:
	# Arrange
	_rig = PartyRig.new()
	var journal: Array[StringName] = []
	_rig.party.bind_build_parts(_parts([&"a", &"b"] as Array[StringName], journal))
	_rig.build_live()
	_rig.party.drop_party()
	# Act
	_rig.build_live()
	# Assert
	assert_eq(journal, [&"a", &"b", &"a", &"b"] as Array[StringName])


# ---- bind_build_parts is called once -----------------------------------------------------------

func test_a_second_bind_is_one_fault_and_the_first_binding_is_kept() -> void:
	# Arrange
	_rig = PartyRig.new()
	var journal: Array[StringName] = []
	_rig.party.bind_build_parts(_parts([&"first"] as Array[StringName], journal))
	# Act
	_rig.party.bind_build_parts(_parts([&"second"] as Array[StringName], journal))
	_rig.build_live()
	# Assert
	assert_eq(_rig.faults().size(), 1, str(_rig.faults()))
	assert_eq(journal, [&"first"] as Array[StringName], "the first binding kept")


func test_a_bind_holding_a_null_part_is_one_fault_and_binds_nothing() -> void:
	# Arrange
	_rig = PartyRig.new()
	var journal: Array[StringName] = []
	var parts: Array[PartyBuildPart] = _parts([&"a"] as Array[StringName], journal)
	parts.append(null)
	# Act
	_rig.party.bind_build_parts(parts)
	_rig.build_live()
	# Assert
	assert_eq(_rig.faults().size(), 1, str(_rig.faults()))
	assert_eq(journal, [] as Array[StringName], "nothing bound")


func test_after_a_refused_null_bind_a_good_bind_is_taken() -> void:
	# Arrange
	_rig = PartyRig.new()
	var journal: Array[StringName] = []
	var holed: Array[PartyBuildPart] = [null]
	_rig.party.bind_build_parts(holed)
	# Act
	_rig.party.bind_build_parts(_parts([&"good"] as Array[StringName], journal))
	_rig.build_live()
	# Assert
	assert_eq(_rig.faults().size(), 1, str(_rig.faults()))
	assert_eq(journal, [&"good"] as Array[StringName])


func test_binding_the_parts_array_then_changing_it_changes_nothing_bound() -> void:
	# Arrange
	_rig = PartyRig.new()
	var journal: Array[StringName] = []
	var parts: Array[PartyBuildPart] = _parts([&"a"] as Array[StringName], journal)
	_rig.party.bind_build_parts(parts)
	# Act
	parts.append(RecordingBuildPart.new(&"late", journal))
	_rig.build_live()
	# Assert
	assert_eq(journal, [&"a"] as Array[StringName], "the module keeps its own copy")
