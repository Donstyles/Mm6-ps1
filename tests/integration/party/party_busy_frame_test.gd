## Heroes and party story 023: bounded work (GDD AC-27, rules 12 and 16; TR-party-011,
## TR-party-016; ADR-0013 Decision 4 row 3, Decisions 7 and 8 (a); ADR-0018 Performance
## Implications).
##
## Over `PartyBusyFrame` (a Live first party, 40 modifiers on each hero, 32 creature bearers with 8
## each), one modifier on every bearer changes in one frame, each on `MARK`, a tier-2 stat no other
## stat reads: 36 `apply` calls. The counts block: exactly 36 final values are worked out (the
## store's `recompute_count`), no other stat, `stat_changed` at most 36 times. The frame makes one
## `ModifierEntry` per ADD and leaves no other object, and the recompute's functions make no
## `Array` (a search of their source; the engine has no count of Arrays made). The time, taken by
## `FrameTimer` over the step that holds the 36 calls, is printed as a `PERF party_busy_frame:`
## line and is ADVISORY: no time is asserted (ADR-0013 Decision 3).
##
## Story 024: this frame is ADR-0013's named worst frame (h) (amendment 2026-12-14 (b)): all 36
## bearers changed in one frame, up to 2.0 ms at the reference class. Row 3's 0.5 ms stays the
## scene mean and is not this frame's line. The PERF line prints the container's mean, the mean x
## 1.5 (the container-to-class factor the amendment uses) and that figure's verdict against (h).
extends "res://tests/support/test_case.gd"

## ADR-0013 amendment 2026-12-14 (b), named worst frame (h): all 36 bearers changed in one frame,
## up to 4 times row 3, 2.0 ms at the reference class (a proposal until the class's benchmark runs;
## TR-party-016). Not row 3's 0.5 ms, which is a scene mean.
const BUDGET_MS: float = 2.0
## The factor ADR-0013 amendment 2026-12-14 (b) applies to a container time to compare it with a
## line at the class (1.557 ms is 2.34 ms at x 1.5).
const CLASS_FACTOR: float = 1.5
## Frames run before the timed ones and not kept, then frames timed (each a new sample).
const WARM_UP_FRAMES: int = 5
const TIMED_FRAMES: int = 40
## Microseconds in a millisecond.
const USEC_PER_MS: float = 1000.0
## The line's opening, as the Hits timing's "PERF hits_busy_frame:".
const PERF_PREFIX: String = "PERF party_busy_frame:"
## The source files the recompute lives in, and its functions there (story 023's third criterion).
const MODULE_PATH: String = "res://src/party/heroes_and_party.gd"
const FINALS_PATH: String = "res://src/party/bearer_finals.gd"
const RECOMPUTE_FUNCS: Array[String] = ["_final_steps", "_work_out_steps", "_touch_change",
		"_ready_closure", "_mark_closure", "_take_bands", "_settle"]
## An Array made in GDScript source: a literal (an opening bracket not after a name, a closing
## bracket or a call), a constructor, a copy, or a dictionary's lists. A lambda is caught too.
const ARRAY_MADE: String = "(^|[\\s(=,:{])\\[|\\bArray\\(|Packed\\w+Array\\(|\\.duplicate\\(|\\.values\\(\\)|\\.keys\\(\\)|\\bfunc\\s*\\("


var _frame: PartyBusyFrame


func after_each() -> void:
	if _frame != null:
		_frame.free_all()
		_frame = null


# ---- the set-up is AC-27's ----------------------------------------------------------------------

func test_the_set_up_is_a_live_party_with_40_modifiers_on_each_hero_and_32_creatures_with_8() -> void:
	_frame = PartyBusyFrame.new()
	var party: HeroesAndParty = _frame.party

	assert_eq(party.party_state(), PartyStats.PartyState.LIVE)
	assert_eq(_frame.bearers.size(), PartyBusyFrame.BEARERS, "four heroes and 32 creatures")
	for slot: int in BearerId.HERO_SLOTS:
		assert_eq(party.modifier_count(BearerId.hero(slot)), PartyBusyFrame.HERO_MODIFIERS, "hero %d" % slot)
	for creature: BearerId in _frame.creatures:
		assert_eq(party.modifier_count(creature), PartyBusyFrame.CREATURE_MODIFIERS, creature.describe())
	assert_eq(_frame.faults(), [] as Array[String])


func test_the_changing_modifier_sits_on_a_stat_no_other_stat_reads() -> void:
	_frame = PartyBusyFrame.new()
	var party: HeroesAndParty = _frame.party
	var hero: BearerId = BearerId.hero(PartyRig.ALDITH)
	var creature: BearerId = _frame.creatures[0]
	var hero_before: Dictionary = _finals_of(party, hero, BearerId.Kind.HERO)
	var creature_before: Dictionary = _finals_of(party, creature, BearerId.Kind.CREATURE)
	var answer: ChangeAnswer = ChangeAnswer.new()

	var big: float = PartyBusyFrame.MARK_HIGHEST - PartyBusyFrame.MARK_BASE
	party.apply(_one_add(hero, big), answer)
	party.apply(_one_add(creature, big), answer)

	var hero_after: Dictionary = _finals_of(party, hero, BearerId.Kind.HERO)
	var creature_after: Dictionary = _finals_of(party, creature, BearerId.Kind.CREATURE)
	hero_before.erase(PartyBusyFrame.MARK)
	hero_after.erase(PartyBusyFrame.MARK)
	creature_before.erase(PartyBusyFrame.MARK)
	creature_after.erase(PartyBusyFrame.MARK)
	assert_eq(hero_after, hero_before, "no other hero stat moved with the mark")
	assert_eq(creature_after, creature_before, "no other creature stat moved with the mark")


# ---- AC-27, counts (blocking) -------------------------------------------------------------------

func test_one_change_on_each_of_36_bearers_works_out_exactly_36_finals() -> void:
	_frame = PartyBusyFrame.new()
	_frame.prepare_sample()

	_frame.run_frame()

	assert_true(_frame.all_accepted, "every apply accepted")
	assert_eq(_frame.recomputes(), PartyBusyFrame.BEARERS, "final values worked out in the frame")


func test_the_frame_announces_stat_changed_at_most_36_times_and_nothing_else() -> void:
	_frame = PartyBusyFrame.new()
	_frame.prepare_sample()

	_frame.run_frame()

	assert_true(_frame.announced() <= PartyBusyFrame.BEARERS,
			"stat_changed %d times, at most %d" % [_frame.announced(), PartyBusyFrame.BEARERS])
	assert_eq(_frame.announced(), PartyBusyFrame.BEARERS, "each mark moved, so each is told once")
	assert_eq(_frame.other_announcements(), 0, "no pool or band announcement")
	assert_eq(_frame.faults(), [] as Array[String])


func test_every_frame_of_a_run_works_out_36_finals_and_tells_36() -> void:
	_frame = PartyBusyFrame.new()
	var recomputes: Array[int] = []
	var announced: Array[int] = []

	for sample: int in 3:
		_frame.prepare_sample()
		_frame.run_frame()
		recomputes.append(_frame.recomputes())
		announced.append(_frame.announced())

	assert_eq(recomputes, [36, 36, 36] as Array[int], "each frame, the value going back and forth")
	assert_eq(announced, [36, 36, 36] as Array[int])


func test_after_the_frame_only_the_36_marks_moved_and_reading_every_stat_works_out_none() -> void:
	_frame = PartyBusyFrame.new()
	var party: HeroesAndParty = _frame.party
	var before: Array[Dictionary] = []
	for bearer: BearerId in _frame.bearers:
		before.append(_finals_of(party, bearer, bearer.kind))
	_frame.prepare_sample()

	_frame.run_frame()

	var read_from: int = party.recompute_count()
	for at: int in _frame.bearers.size():
		var bearer: BearerId = _frame.bearers[at]
		var after: Dictionary = _finals_of(party, bearer, bearer.kind)
		var mark: float = PartyBusyFrame.MARK_BASE + PartyBusyFrame.mark_value(0)
		assert_eq(after[PartyBusyFrame.MARK], mark, "%s's mark is the new value" % bearer.describe())
		after.erase(PartyBusyFrame.MARK)
		var was: Dictionary = before[at]
		was.erase(PartyBusyFrame.MARK)
		assert_eq(after, was, "%s's other stats are as they were" % bearer.describe())
	assert_eq(party.recompute_count() - read_from, 0,
			"every final was fresh after the frame: the 36 were the marks, no other stat")


# ---- allocations (story 023's third criterion) --------------------------------------------------

func test_the_frame_makes_one_modifier_entry_per_add_and_leaves_no_other_object() -> void:
	_frame = PartyBusyFrame.new()
	_frame.prepare_sample()

	_frame.run_frame()

	assert_eq(_frame.entries_made(), PartyBusyFrame.BEARERS, "one ModifierEntry for each of 36 ADDs")
	assert_eq(_frame.objects_left(), 0, "each new entry took an old one's place; no object kept")


func test_the_recompute_functions_make_no_array() -> void:
	var module: String = FileAccess.get_file_as_string(MODULE_PATH)
	var finals: String = FileAccess.get_file_as_string(FINALS_PATH)
	var made: RegEx = RegEx.create_from_string(ARRAY_MADE)
	var found: Array[String] = []

	for func_name: String in RECOMPUTE_FUNCS:
		var body: String = _body_of(module, func_name)
		assert_false(body.is_empty(), "%s is in %s" % [func_name, MODULE_PATH])
		found.append_array(_array_lines(made, body, func_name))
	found.append_array(_array_lines(made, finals, FINALS_PATH.get_file()))

	assert_eq(found, [] as Array[String], "lines that make an Array in the recompute")


func test_the_array_search_finds_a_literal_a_copy_and_a_values_list() -> void:
	var made: RegEx = RegEx.create_from_string(ARRAY_MADE)

	var lines: Array[String] = _array_lines(made,
			"\tvar a: Array = []\n\tvar b = c.duplicate()\n\tfor d in e.values():\n\tvar f: int = g[0]\n", "probe")

	assert_eq(lines.size(), 3, "the three that make one, not the index read: %s" % [lines])


# ---- AC-27, time (advisory) ---------------------------------------------------------------------

func test_the_frame_timed_by_frame_timer_is_recorded_against_named_worst_frame_h_as_advisory() -> void:
	_frame = PartyBusyFrame.new()
	var timer: FrameTimer = FrameTimer.new()
	_frame.build_loop(timer)
	var steps_usec: PackedInt64Array = PackedInt64Array()
	var samples: PackedInt64Array = PackedInt64Array()
	var every_frame_ac27: bool = true

	for sample: int in WARM_UP_FRAMES + TIMED_FRAMES:
		_frame.prepare_sample()
		_frame.run_frame()
		if not (_frame.all_accepted and _frame.recomputes() == PartyBusyFrame.BEARERS
				and _frame.announced() == PartyBusyFrame.BEARERS):
			every_frame_ac27 = false
		if sample < WARM_UP_FRAMES:
			continue
		timer.last_frame_steps_usec(steps_usec)
		samples.append(steps_usec[_frame.step_slot()])

	print(_perf_line(samples))
	assert_true(every_frame_ac27, "every timed frame was AC-27's frame, so the figure measures it")
	assert_eq(samples.size(), TIMED_FRAMES, "frames timed")


# ---- helpers ------------------------------------------------------------------------------------

# Every stat of `bearer`'s kind by name, its final value now.
func _finals_of(party: HeroesAndParty, bearer: BearerId, kind: BearerId.Kind) -> Dictionary:
	var finals: Dictionary = {}
	var names: Array[StringName] = [PartyBusyFrame.MARK]
	if kind == BearerId.Kind.HERO:
		names.append_array(PartyBusyFrame.hero_spread())
	else:
		names.append(PartyBusyFrame.GROUND)
	for stat_name: StringName in names:
		finals[stat_name] = party.stat_value(bearer, stat_name)
	return finals


func _one_add(bearer: BearerId, value: float) -> Array[ModifierChange]:
	var change: ModifierChange = ModifierChange.new()
	change.op = ModifierChange.Op.ADD
	change.bearer = bearer
	change.stat_name = PartyBusyFrame.MARK
	change.kind = ModifierChange.Kind.FLAT
	change.value = value
	change.source_system = PartyBusyFrame.SYSTEM
	change.source_item = PartyBusyFrame.CHANGING
	change.label = PartyBusyFrame.LABEL
	var changes: Array[ModifierChange] = [change]
	return changes


# The body of `func_name` in `source`: from its `func` line to the next line that is not indented
# or blank (a comment at column 0 ends it too).
func _body_of(source: String, func_name: String) -> String:
	var lines: PackedStringArray = source.split("\n")
	var body: PackedStringArray = PackedStringArray()
	var inside: bool = false
	for line: String in lines:
		if line.begins_with("func %s(" % func_name):
			inside = true
			continue
		if inside:
			if not line.is_empty() and not line.begins_with("\t"):
				break
			body.append(line)
	return "\n".join(body)


# The lines of `text` that make an Array, comments left out, each named with `where`.
func _array_lines(made: RegEx, text: String, where: String) -> Array[String]:
	var found: Array[String] = []
	for line: String in text.split("\n"):
		var code: String = line.get_slice("#", 0)
		if code.strip_edges().begins_with("##"):
			continue
		if made.search(code) != null:
			found.append("%s: %s" % [where, line.strip_edges()])
	return found


func _perf_line(samples: PackedInt64Array) -> String:
	if samples.is_empty():
		return "%s NOT MEASURED: nothing timed" % PERF_PREFIX
	var sorted: Array[int] = []
	var total: int = 0
	for usec: int in samples:
		sorted.append(usec)
		total += usec
	sorted.sort()
	var mean_ms: float = float(total) / float(samples.size()) / USEC_PER_MS
	var median_ms: float = float(sorted[(sorted.size() - 1) / 2]) / USEC_PER_MS
	var worst_ms: float = float(sorted[sorted.size() - 1]) / USEC_PER_MS
	var class_ms: float = mean_ms * CLASS_FACTOR
	var verdict: String = "UNDER (advisory)" if class_ms <= BUDGET_MS else "OVER (advisory)"
	return "%s frames %d, mean %.3f ms, median %.3f ms, worst %.3f ms; mean x %.1f = %.3f ms against named worst frame (h) %.1f ms: %s; machine: %s, %s, %d cores (container); ADVISORY: awaiting the reference machine" % [
			PERF_PREFIX, samples.size(), mean_ms, median_ms, worst_ms, CLASS_FACTOR, class_ms, BUDGET_MS,
			verdict, OS.get_name(), OS.get_processor_name(), OS.get_processor_count()]
