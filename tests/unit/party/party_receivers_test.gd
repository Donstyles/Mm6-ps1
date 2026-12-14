## Heroes and party story 018: `hero_receivers()`, the `HarmReceivers` adapter for heroes, and
## `party_pools()`, the `PartyPools` adapter (ADR-0018 Decision 4 and Key Interfaces; ADR-0005
## Decision 3; GDD rules 8 and 9, Interactions rows 8 and 9; Hits rule 2). For a hero: side
## `party`, harmable while Standing, never untouchable, immune to no kind of harm, the Fortune edge
## of formula 2 on final Fortune, and `take_harm` as `change_health(slot, -amount, reason, out)`
## with `HarmTaken.taken` the health really taken. Every bearer goes through
## `PartyRules.hero_call_refusal`: a creature or the party is one fault and the neutral answer.
## Both adapters are made once, hold Callables and the logger only, and do not keep the module.
extends "res://tests/support/test_case.gd"

const BLOW: StringName = &"blow"
const SYSTEM: StringName = &"test_gear"
const LABEL: StringName = &"party.test.ring"
const KINDS: Array[StringName] = [&"bodily", &"venom", &"fire", &"cold", &"spark", &"mind"]
# Rule 22's first party: Corm the Hewer, health 92, Fortune 12 (rule 3's spread).
const CORM_HEALTH: int = 92


# ---- fixtures ---------------------------------------------------------------------------------

func _live_rig() -> PartyRig:
	var rig: PartyRig = PartyRig.new()
	rig.build_live()
	rig.forget()
	return rig


func _corm() -> BearerId:
	return BearerId.hero(PartyRig.CORM)


func _add_flat(rig: PartyRig, slot: int, stat_name: StringName, value: float) -> bool:
	var change: ModifierChange = ModifierChange.new()
	change.op = ModifierChange.Op.ADD
	change.bearer = BearerId.hero(slot)
	change.stat_name = stat_name
	change.kind = ModifierChange.Kind.FLAT
	change.value = value
	change.source_system = SYSTEM
	change.source_item = &"charm"
	change.label = LABEL
	var changes: Array[ModifierChange] = [change]
	return rig.party.apply(changes, ChangeAnswer.new())


func _harm(receivers: HarmReceivers, bearer: BearerId, amount: int) -> HarmTaken:
	var taken: HarmTaken = HarmTaken.new()
	receivers.take_harm(bearer, amount, BLOW, taken)
	return taken


# True when every script property of `object` is a Callable or the logger (no module reference).
func _holds_only_callables(object: Object) -> bool:
	for property: Dictionary in object.get_script().get_script_property_list():
		if not (property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		if property["type"] == TYPE_CALLABLE:
			continue
		if property["type"] == TYPE_OBJECT and property["class_name"] == &"Log":
			continue
		if property["type"] == TYPE_STRING_NAME:
			continue
		return false
	return true


func _faults_with(sink: RecordingLogSink, text: String) -> int:
	var count: int = 0
	for entry: Array in sink.entries:
		if entry[0] == Log.Level.FAULT and String(entry[2]).contains(text):
			count += 1
	return count


# ---- the answers for a hero --------------------------------------------------------------------

func test_a_standing_hero_is_on_the_party_side_harmable_touchable_and_immune_to_nothing() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var receivers: HarmReceivers = rig.party.hero_receivers()
	# Act
	var side: StringName = receivers.side_of(_corm())
	var harmable: bool = receivers.can_be_harmed(_corm())
	var untouchable: bool = receivers.is_untouchable(_corm())
	var immune: Array[bool] = []
	for kind: StringName in KINDS:
		immune.append(receivers.is_immune_to_harm(_corm(), kind))
	# Assert
	assert_eq(side, &"party")
	assert_true(harmable, "harmable while Standing")
	assert_false(untouchable, "never untouchable")
	assert_false(immune.has(true), "immune to no kind of harm")
	assert_eq(rig.faults(), [] as Array[String])


func test_a_down_hero_cannot_be_harmed() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var receivers: HarmReceivers = rig.party.hero_receivers()
	_harm(receivers, _corm(), 999)
	# Act
	var harmable: bool = receivers.can_be_harmed(_corm())
	# Assert
	assert_false(harmable, "Down")
	assert_true(receivers.can_be_harmed(BearerId.hero(PartyRig.TOBIN)), "another hero still stands")


func test_the_fortune_edge_is_edge_of_fortune_0_at_12_and_1_with_a_flat_plus_2() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var receivers: HarmReceivers = rig.party.hero_receivers()
	# Act
	var at_12: int = receivers.fortune_edge(_corm())
	assert_true(_add_flat(rig, PartyRig.CORM, &"fortune", 2.0), "the charm")
	var at_14: int = receivers.fortune_edge(_corm())
	# Assert
	assert_eq(at_12, 0, "Fortune 12")
	assert_eq(at_14, 1, "Fortune 14")
	assert_eq(at_14, rig.party.edge_of(PartyRig.CORM, &"fortune"), "the same as edge_of")


# ---- take_harm ---------------------------------------------------------------------------------

func test_take_harm_is_change_health_by_minus_the_amount_and_reports_what_was_taken() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var receivers: HarmReceivers = rig.party.hero_receivers()
	# Act
	var first: HarmTaken = _harm(receivers, _corm(), 14)
	var health_after_first: int = rig.party.health_of(PartyRig.CORM)
	var second: HarmTaken = _harm(receivers, _corm(), 200)
	var third: HarmTaken = _harm(receivers, _corm(), 5)
	# Assert
	assert_eq(health_after_first, CORM_HEALTH - 14, "92 to 78")
	assert_eq([first.taken, first.went_down], [14, false], "14 taken, not down")
	assert_eq([second.taken, second.went_down], [CORM_HEALTH - 14, true], "78 taken, down")
	assert_eq([third.taken, third.went_down], [0, false], "a Down hero takes 0")
	assert_eq(rig.party.health_of(PartyRig.CORM), 0)
	assert_eq(rig.heard_names().count(&"hero_down"), 1, "hero_down announced once")
	assert_true(rig.heard.has([&"hero_down", PartyRig.CORM, BLOW]), "with the harm's reason")
	assert_eq(rig.faults(), [] as Array[String])


func test_take_harm_of_0_is_refused_by_change_health_and_takes_nothing() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var taken: HarmTaken = HarmTaken.new()
	taken.taken = 7
	taken.went_down = true
	# Act
	rig.party.hero_receivers().take_harm(_corm(), 0, BLOW, taken)
	# Assert
	assert_eq([taken.taken, taken.went_down], [0, false], "cleared, nothing taken")
	assert_eq(rig.party.health_of(PartyRig.CORM), CORM_HEALTH)
	assert_eq(rig.heard, [])


func test_take_harm_of_a_negative_amount_is_one_fault_and_heals_nothing() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var receivers: HarmReceivers = rig.party.hero_receivers()
	_harm(receivers, _corm(), 10)
	rig.forget()
	# Act
	var taken: HarmTaken = _harm(receivers, _corm(), -10)
	# Assert
	assert_eq([taken.taken, taken.went_down], [0, false])
	assert_eq(rig.party.health_of(PartyRig.CORM), CORM_HEALTH - 10, "not healed")
	assert_eq(rig.faults().size(), 1, str(rig.faults()))
	assert_eq(rig.heard, [])


func test_in_no_party_a_hero_cannot_be_harmed_and_takes_nothing() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	var receivers: HarmReceivers = rig.party.hero_receivers()
	# Act
	var harmable: bool = receivers.can_be_harmed(_corm())
	var taken: HarmTaken = _harm(receivers, _corm(), 5)
	# Assert
	assert_false(harmable)
	assert_eq([taken.taken, taken.went_down], [0, false])
	assert_eq(rig.heard, [])


# ---- not a hero --------------------------------------------------------------------------------

func test_a_creature_or_the_party_is_one_fault_and_the_neutral_answer_for_each_call() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var receivers: HarmReceivers = rig.party.hero_receivers()
	for bearer: BearerId in [BearerId.for_creature(3), BearerId.party()]:
		rig.forget()
		var taken: HarmTaken = HarmTaken.new()
		taken.taken = 7
		# Act
		var answers: Array = [
			receivers.side_of(bearer),
			receivers.can_be_harmed(bearer),
			receivers.is_untouchable(bearer),
			receivers.is_immune_to_harm(bearer, &"fire"),
			receivers.fortune_edge(bearer),
		]
		receivers.take_harm(bearer, 5, BLOW, taken)
		# Assert
		assert_eq(answers, [&"", false, false, false, 0], bearer.describe())
		assert_eq([taken.taken, taken.went_down], [0, false], "nothing taken: " + bearer.describe())
		assert_eq(rig.faults().size(), 6, str(rig.faults()))
		assert_eq(rig.heard, [], "nothing announced")
	var party_faults: int = 0
	for fault: String in rig.faults():
		if fault.contains(String(PartyRules.UNKNOWN_BEARER)):
			party_faults += 1
	assert_eq(party_faults, 6, "the party is named unknown_bearer")


func test_a_creature_is_refused_with_the_reason_creature_bearer() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	rig.party.hero_receivers().take_harm(BearerId.for_creature(3), 5, BLOW, HarmTaken.new())
	# Assert
	var faults: Array[String] = rig.faults()
	assert_eq(faults.size(), 1, str(faults))
	if faults.size() == 1:
		assert_true(faults[0].contains(String(PartyRules.CREATURE_BEARER)), faults[0])


func test_a_null_bearer_is_one_fault_and_the_neutral_answer() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var side: StringName = rig.party.hero_receivers().side_of(null)
	# Assert
	assert_eq(side, &"")
	assert_eq(rig.faults().size(), 1, str(rig.faults()))


# ---- the two adapters --------------------------------------------------------------------------

func test_hero_receivers_and_party_pools_are_each_one_adapter_holding_only_callables() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var receivers: HarmReceivers = rig.party.hero_receivers()
	var pools: PartyPools = rig.party.party_pools()
	# Assert
	assert_true(receivers != null and is_same(receivers, rig.party.hero_receivers()), "hero_receivers made once")
	assert_true(is_same(pools, rig.party.party_pools()), "party_pools made once")
	assert_true(_holds_only_callables(receivers), "the receiver holds Callables and the logger")
	assert_true(_holds_only_callables(pools), "the pools adapter holds Callables and the logger")


func test_the_pools_adapters_three_calls_reach_the_modules_commands() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	var pools: PartyPools = rig.party.party_pools()
	var answer: PoolAnswer = PoolAnswer.new()
	# Act
	pools.change_health(PartyRig.CORM, -12, BLOW, answer)
	var health_answer: Array = [answer.applied, answer.refused]
	pools.change_mana(PartyRig.TOBIN, -6, BLOW, answer)
	var spent: bool = pools.spend_mana(PartyRig.TOBIN, 10, BLOW)
	# Assert
	assert_eq(health_answer, [-12, &""])
	assert_eq(rig.party.health_of(PartyRig.CORM), CORM_HEALTH - 12)
	assert_true(spent)
	assert_eq(rig.party.mana_of(PartyRig.TOBIN), 66 - 6 - 10)
	assert_eq(rig.heard_names(), [&"health_changed", &"mana_changed", &"mana_changed"] as Array[StringName])


func test_the_receiver_does_not_keep_the_module_and_answers_neutral_with_a_fault_once_it_is_gone() -> void:
	# Arrange: hold only the receiver and the log; the rig, and so the module, go.
	var rig: PartyRig = PartyRig.new()
	var sink: RecordingLogSink = rig.sink
	var receivers: HarmReceivers = rig.party.hero_receivers()
	rig = null
	var taken: HarmTaken = HarmTaken.new()
	taken.taken = 7
	# Act
	receivers.take_harm(_corm(), 5, BLOW, taken)
	var harmable: bool = receivers.can_be_harmed(_corm())
	var edge: int = receivers.fortune_edge(_corm())
	# Assert
	assert_eq([taken.taken, taken.went_down], [0, false], "nothing taken")
	assert_false(harmable)
	assert_eq(edge, 0)
	assert_eq(_faults_with(sink, "was freed"), 3, "one fault per call, so the module really was freed")
