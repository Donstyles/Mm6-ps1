## Hits story 002 (TR-hits-002): a strike is one record, and one outside rule 5's limits is
## refused and reported, harms nobody and announces nothing (GDD rules 5, 6; AC-04;
## ADR-0018 Decision 5; ADR-0010 Decision 11).
extends "res://tests/support/test_case.gd"


func _fault(blow: Strike, world_running: bool = true, striker_down_earlier: bool = false) -> StringName:
	return HitsRules.strike_fault(blow, HitsStrikes.tuning(), HitsStrikes.kinds(), world_running,
			striker_down_earlier)


## A Hits over the rig's doubles whose log writes to `sink`.
func _hits(sink: RecordingLogSink) -> Hits:
	return HitsRig.new(true, HitsStrikes.tuning(), sink).hits


## AC-04's five strikes, each with its expected fault, `[Strike, StringName]`.
func _ac04_cases(issuer: StrikeIssuer) -> Array:
	var low_above_high: Strike = HitsStrikes.reach(issuer)
	low_above_high.harm_low = 12
	low_above_high.harm_high = 8
	var unknown_kind: Strike = HitsStrikes.reach(issuer)
	unknown_kind.kind_id = &"fire"
	var no_label: Strike = HitsStrikes.reach(issuer)
	no_label.label = &""
	var lean_41: Strike = HitsStrikes.reach(issuer)
	lean_41.lean = 41
	var push_9: Strike = HitsStrikes.reach(issuer)
	push_9.push = 9.0
	return [
		[low_above_high, HitsRules.FAULT_HARM_LOW_ABOVE_HIGH],
		[unknown_kind, HitsRules.FAULT_UNKNOWN_KIND],
		[no_label, HitsRules.FAULT_NO_LABEL],
		[lean_41, HitsRules.FAULT_LEAN],
		[push_9, HitsRules.FAULT_PUSH],
	]


func test_the_default_strike_is_acceptable() -> void:
	assert_eq(_fault(HitsStrikes.reach()), &"")


func test_each_ac04_strike_has_its_own_fault() -> void:
	for case: Array in _ac04_cases(null):
		assert_eq(_fault(case[0]), case[1])


func test_harm_is_held_to_0_and_harm_cap() -> void:
	var shove: Strike = HitsStrikes.reach()
	shove.harm_low = 0
	shove.harm_high = 0
	assert_eq(_fault(shove), &"", "harm 0 to 0 is a shove (lead ruling 1)")
	var at_cap: Strike = HitsStrikes.reach()
	at_cap.harm_high = HitsTuning.HARM_CAP
	assert_eq(_fault(at_cap), &"")
	var over_cap: Strike = HitsStrikes.reach()
	over_cap.harm_high = HitsTuning.HARM_CAP + 1
	assert_eq(_fault(over_cap), HitsRules.FAULT_HARM)
	var below_0: Strike = HitsStrikes.reach()
	below_0.harm_low = -1
	assert_eq(_fault(below_0), HitsRules.FAULT_HARM)


func test_lean_is_held_to_plus_or_minus_40_both_edges_included() -> void:
	for value: int in [-Strike.LEAN_LIMIT, Strike.LEAN_LIMIT]:
		var blow: Strike = HitsStrikes.reach()
		blow.lean = value
		assert_eq(_fault(blow), &"", "lean %d" % value)
	var below: Strike = HitsStrikes.reach()
	below.lean = -41
	assert_eq(_fault(below), HitsRules.FAULT_LEAN)


func test_most_receivers_is_held_to_1_and_max_targets_limit() -> void:
	var tuning: HitsTuning = HitsStrikes.tuning()
	for value: int in [1, tuning.max_targets_limit]:
		var blow: Strike = HitsStrikes.reach()
		blow.most_receivers = value
		assert_eq(_fault(blow), &"", "most receivers %d" % value)
	for value: int in [0, tuning.max_targets_limit + 1]:
		var blow: Strike = HitsStrikes.reach()
		blow.most_receivers = value
		assert_eq(_fault(blow), HitsRules.FAULT_MOST_RECEIVERS, "most receivers %d" % value)


func test_jolt_and_push_are_held_to_their_limits() -> void:
	var edges: Strike = HitsStrikes.reach()
	edges.jolt = Strike.JOLT_MAX
	edges.push = Strike.PUSH_MAX
	assert_eq(_fault(edges), &"")
	for value: int in [-1, Strike.JOLT_MAX + 1]:
		var blow: Strike = HitsStrikes.reach()
		blow.jolt = value
		assert_eq(_fault(blow), HitsRules.FAULT_JOLT, "jolt %d" % value)
	var backward: Strike = HitsStrikes.reach()
	backward.push = -0.5
	assert_eq(_fault(backward), HitsRules.FAULT_PUSH)


func test_a_stopped_world_and_a_striker_down_earlier_are_refused() -> void:
	assert_eq(_fault(HitsStrikes.reach(), false), HitsRules.FAULT_WORLD_NOT_RUNNING)
	assert_eq(_fault(HitsStrikes.reach(), true, true), HitsRules.FAULT_STRIKER_DOWN)


func test_each_ac04_strike_is_refused_and_reported_with_the_issuers_name() -> void:
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	for case: Array in _ac04_cases(issuer):
		var sink: RecordingLogSink = RecordingLogSink.new()
		var hits: Hits = _hits(sink)
		var whiffs: Array[Strike] = []
		hits.whiffed.connect(func(blow: Strike) -> void: whiffs.append(blow))
		hits.strike(case[0])
		assert_eq(sink.fault_count(), 1, "one fault for %s" % case[1])
		if sink.entries.size() != 1:
			continue
		var text: String = sink.entries[0][2]
		assert_true(text.contains("RecordingStrikeIssuer"), "names the issuer: %s" % text)
		assert_true(text.contains(String(case[1])), "names the fault: %s" % text)
		assert_eq(whiffs.size(), 0, "nothing announced for %s" % case[1])
	assert_eq(issuer.answers.size(), 0, "the issuer is told nothing")


func test_an_acceptable_strike_logs_no_fault() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var named: Array[BearerId] = [BearerId.for_creature(1)]
	_hits(sink).strike(HitsStrikes.direct(named, RecordingStrikeIssuer.new()))
	assert_eq(sink.fault_count(), 0)


func test_hits_knows_its_kinds_of_harm() -> void:
	var hits: Hits = _hits(RecordingLogSink.new())
	assert_true(hits.is_harm_kind(&"bodily"))
	assert_false(hits.is_harm_kind(&"fire"))
