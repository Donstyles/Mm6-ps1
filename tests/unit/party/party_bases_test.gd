## Heroes-and-party story 003: the narrow bases `PartyStats`, `PartyPools` and `PartyBuildPart`,
## the records that cross the edge, the fakes `FakeParty` and `RecordingBuildPart`, and Hits and
## Movement holding the party's stats by `PartyStats` (ADR-0018 Decisions 2 and 3, Key Interfaces,
## Guidelines 3, 4 and 11; ADR-0005 Decision 3; ADR-0006 Decision 2 and the catalogue's
## `PartyStats` rows; TR-party-001, TR-party-014).
##
## The bases' signal and method lists are read from each script and compared with the tables
## written here, ADR-0018's Key Interfaces and ADR-0006's catalogue rows typed out by hand.
extends "res://tests/support/test_case.gd"

## Rule 19's order of declaration, each signal with its arguments (ADR-0006 catalogue).
const PARTY_SIGNALS: Array[String] = [
	"attribute_raised(slot: int, attribute: StringName, old: int, new: int, reason: StringName)",
	"stat_changed(bearer: BearerId, stat_name: StringName, old: float, new: float)",
	"health_changed(slot: int, old: int, new: int, applied: int, reason: StringName)",
	"mana_changed(slot: int, old: int, new: int, applied: int, reason: StringName)",
	"band_changed(slot: int, old: int, new: int)",
	"hero_down(slot: int, reason: StringName)",
	"hero_raised(slot: int, reason: StringName)",
	"party_down()",
	"party_ready()",
]

## ADR-0018 Key Interfaces, `party_stats.gd`, sorted by name.
const PARTY_METHODS: Array[String] = [
	"add_creature_bearer(id: BearerId, bases: Dictionary[StringName, float]) -> bool",
	"apply(changes: Array[ModifierChange], out: ChangeAnswer) -> bool",
	"band_of(slot: int) -> PartyStats.Band",
	"edge_of(slot: int, attribute: StringName) -> int",
	"health_of(slot: int) -> int",
	"hero_of(slot: int, out: HeroRecord) -> bool",
	"is_announcing() -> bool",
	"is_down(slot: int) -> bool",
	"list_stat(bearer: BearerId, stat_name: StringName, out: StatListing) -> bool",
	"mana_of(slot: int) -> int",
	"natural_of(slot: int, attribute: StringName) -> int",
	"party_state() -> PartyStats.PartyState",
	"remove_creature_bearer(id: BearerId) -> bool",
	"stat_value(bearer: BearerId, stat_name: StringName) -> float",
]

## ADR-0018 Key Interfaces, `party_pools.gd`, sorted by name.
const POOLS_METHODS: Array[String] = [
	"change_health(slot: int, amount: int, reason: StringName, out: PoolAnswer) -> void",
	"change_mana(slot: int, amount: int, reason: StringName, out: PoolAnswer) -> void",
	"spend_mana(slot: int, amount: int, reason: StringName) -> bool",
]

## ADR-0018 Key Interfaces, `party_build_part.gd`.
const BUILD_PART_METHODS: Array[String] = [
	"rebuild_party(store: WorldState, from_save: bool) -> void",
]

## Each record's fields as Key Interfaces types them, sorted by name.
const MODIFIER_CHANGE_FIELDS: Array[String] = [
	"bearer: BearerId", "kind: ModifierChange.Kind", "label: StringName",
	"op: ModifierChange.Op", "source_item: StringName", "source_system: StringName",
	"stack_key: StringName", "stat_name: StringName", "value: float",
]
const CHANGE_ANSWER_FIELDS: Array[String] = [
	"accepted: bool", "failed_index: int", "reason: StringName",
]
const MODIFIER_ENTRY_FIELDS: Array[String] = [
	"counted: bool", "kind: ModifierChange.Kind", "label: StringName", "source_item: StringName",
	"source_system: StringName", "stack_key: StringName", "stat_name: StringName", "value: float",
]
const STAT_LISTING_FIELDS: Array[String] = [
	"base: float", "bearer: BearerId", "entries: Array[ModifierEntry]", "final_value: float",
	"stat_max: float", "stat_min: float", "stat_name: StringName", "step: float",
]
const POOL_ANSWER_FIELDS: Array[String] = [
	"applied: int", "refused: StringName", "went_down: bool",
]
const HERO_RECORD_FIELDS: Array[String] = [
	"calling: StringName", "name_text: String", "portrait_set: StringName", "slot: int",
	"voice_set: StringName",
]

const SLOT: int = 2
const OTHER_SLOT: int = 3
const MIGHT: StringName = &"might"
const ARMOUR: StringName = &"armour"
const MIGHT_FINAL: float = 14.0
const MIGHT_EDGE: int = 2
const MIGHT_NATURAL: int = 13
const HEALTH: int = 31
const MANA: int = 7
const BLOW: StringName = &"blow"

var _journal: Array[StringName] = []


# ---------- helpers ----------

# A property or argument's type as GDScript writes it.
func _type_text(info: Dictionary) -> String:
	var type: int = info["type"]
	var class_text: String = info["class_name"]
	var hint_text: String = info["hint_string"]
	if class_text != "":
		return class_text
	if type == TYPE_NIL:
		return "void"
	if type == TYPE_ARRAY and hint_text != "":
		return "Array[%s]" % hint_text
	if type == TYPE_DICTIONARY and hint_text != "":
		return "Dictionary[%s]" % hint_text.replace(";", ", ")
	return type_string(type)


func _arguments(args: Array) -> String:
	var parts: Array[String] = []
	for arg: Dictionary in args:
		parts.append("%s: %s" % [arg["name"], _type_text(arg)])
	return ", ".join(parts)


# The script's own signals in their order of declaration, written as GDScript declares them.
func _signals_of(script: Script) -> Array[String]:
	var out: Array[String] = []
	for entry: Dictionary in script.get_script_signal_list():
		out.append("%s(%s)" % [entry["name"], _arguments(entry["args"])])
	return out


# The script's own methods (no implicit ones), sorted by name, written as GDScript declares them.
func _methods_of(script: Script) -> Array[String]:
	var out: Array[String] = []
	for entry: Dictionary in script.get_script_method_list():
		var name: String = entry["name"]
		if name.begins_with("@"):
			continue
		out.append("%s(%s) -> %s" % [name, _arguments(entry["args"]), _type_text(entry["return"])])
	out.sort()
	return out


# The script's own variables, sorted by name, written as GDScript declares them.
func _fields_of(script: Script) -> Array[String]:
	var out: Array[String] = []
	for property: Dictionary in script.get_script_property_list():
		if int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE == 0:
			continue
		out.append("%s: %s" % [property["name"], _type_text(property)])
	out.sort()
	return out


func _init_parameter_count(script: Script) -> int:
	var most: int = 0
	for method: Dictionary in script.get_script_method_list():
		if method["name"] == "_init":
			most = maxi(most, (method["args"] as Array).size())
	return most


func _bases() -> Array[Script]:
	return [PartyStats, PartyPools, PartyBuildPart]


# The argument `name` of `method` declared on `script`, as its type text; "" when absent.
func _parameter_type(script: Script, method: String, name: String) -> String:
	for entry: Dictionary in script.get_script_method_list():
		if entry["name"] != method:
			continue
		for arg: Dictionary in entry["args"]:
			if arg["name"] == name:
				return _type_text(arg)
	return ""


func _field_type(script: Script, name: String) -> String:
	for property: Dictionary in script.get_script_property_list():
		if property["name"] == name:
			return _type_text(property)
	return ""


func _modifier(stat_name: StringName, value: float) -> ModifierChange:
	var change: ModifierChange = ModifierChange.new()
	change.op = ModifierChange.Op.ADD
	change.bearer = BearerId.hero(SLOT)
	change.stat_name = stat_name
	change.kind = ModifierChange.Kind.FLAT
	change.value = value
	change.source_system = &"conditions"
	change.source_item = &"hobbled@2"
	change.stack_key = &""
	change.label = &"cond.hobbled"
	return change


# ---------- the bases ----------

func test_party_stats_declares_the_nine_signals_in_rule_19_order_with_catalogue_args() -> void:
	assert_eq(_signals_of(PartyStats), PARTY_SIGNALS)


func test_the_catalogue_rows_of_party_stats_are_the_same_nine_in_the_same_order() -> void:
	var rows: Array[String] = []
	for row: Array in WiringCatalogue.ROWS:
		if row[WiringCatalogue.BASE] != &"PartyStats":
			continue
		var parts: Array[String] = []
		for arg: Array in row[WiringCatalogue.ARGS]:
			parts.append("%s: %s" % [arg[0], arg[1]])
		rows.append("%s(%s)" % [row[WiringCatalogue.SIGNAL], ", ".join(parts)])

	assert_eq(rows, PARTY_SIGNALS)


func test_band_and_party_state_hold_key_interfaces_numbers() -> void:
	assert_eq(PartyStats.Band, {"WHOLE": 0, "HURT": 1, "GRAVE": 2, "DOWN": 3})
	assert_eq(PartyStats.PartyState, {"NO_PARTY": 0, "BUILDING": 1, "LIVE": 2})


func test_party_stats_declares_every_query_and_command_of_key_interfaces() -> void:
	assert_eq(_methods_of(PartyStats), PARTY_METHODS)


func test_party_pools_declares_its_three_commands_and_no_signal() -> void:
	assert_eq(_methods_of(PartyPools), POOLS_METHODS)
	assert_eq(_signals_of(PartyPools), [] as Array[String])


func test_party_build_part_declares_rebuild_party_and_no_signal() -> void:
	assert_eq(_methods_of(PartyBuildPart), BUILD_PART_METHODS)
	assert_eq(_signals_of(PartyBuildPart), [] as Array[String])


func test_every_party_base_is_abstract_with_no_var_and_no_init_parameter() -> void:
	for base: Script in _bases():
		assert_true(base.is_abstract(), "%s is not @abstract" % base.resource_path)
		assert_eq(_fields_of(base), [] as Array[String], base.resource_path)
		assert_eq(_init_parameter_count(base), 0, base.resource_path)
		assert_eq(base.get_instance_base_type(), &"RefCounted", base.resource_path)


func test_the_bases_live_in_src_party_under_the_manifest_names() -> void:
	var paths: Array[String] = []
	for base: Script in _bases():
		paths.append(base.resource_path)

	assert_eq(paths, ["res://src/party/party_stats.gd", "res://src/party/party_pools.gd",
			"res://src/party/party_build_part.gd"] as Array[String])


# ---------- the records ----------

func test_each_record_has_exactly_key_interfaces_typed_fields() -> void:
	assert_eq(_fields_of(ModifierChange), MODIFIER_CHANGE_FIELDS)
	assert_eq(_fields_of(ChangeAnswer), CHANGE_ANSWER_FIELDS)
	assert_eq(_fields_of(ModifierEntry), MODIFIER_ENTRY_FIELDS)
	assert_eq(_fields_of(StatListing), STAT_LISTING_FIELDS)
	assert_eq(_fields_of(PoolAnswer), POOL_ANSWER_FIELDS)
	assert_eq(_fields_of(HeroRecord), HERO_RECORD_FIELDS)


func test_each_record_is_a_concrete_global_class_with_one_method_clear() -> void:
	for record: Script in [ModifierChange, ChangeAnswer, ModifierEntry, StatListing, PoolAnswer,
			HeroRecord]:
		assert_false(record.is_abstract(), record.resource_path)
		assert_true(record.resource_path.begins_with("res://src/party/"), record.resource_path)
		assert_eq(_methods_of(record), ["clear() -> void"] as Array[String], record.resource_path)


func test_modifier_change_enums_hold_key_interfaces_numbers() -> void:
	assert_eq(ModifierChange.Op, {"ADD": 0, "REMOVE": 1, "REMOVE_ALL_OF_SOURCE": 2})
	assert_eq(ModifierChange.Kind, {"FLAT": 0, "PERCENT": 1})


func test_modifier_change_clear_resets_every_field() -> void:
	var change: ModifierChange = _modifier(MIGHT, 2.0)
	change.op = ModifierChange.Op.REMOVE
	change.kind = ModifierChange.Kind.PERCENT
	change.stack_key = &"stance"

	change.clear()

	assert_eq(change.op, ModifierChange.Op.ADD)
	assert_null(change.bearer)
	assert_eq(change.stat_name, &"")
	assert_eq(change.kind, ModifierChange.Kind.FLAT)
	assert_eq(change.value, 0.0)
	assert_eq(change.source_system, &"")
	assert_eq(change.source_item, &"")
	assert_eq(change.stack_key, &"")
	assert_eq(change.label, &"")


func test_change_answer_clear_sets_failed_index_to_minus_one() -> void:
	var answer: ChangeAnswer = ChangeAnswer.new()
	answer.accepted = true
	answer.failed_index = 4
	answer.reason = &"too_many_modifiers"

	answer.clear()

	assert_false(answer.accepted)
	assert_eq(answer.failed_index, -1)
	assert_eq(answer.reason, &"")


func test_a_new_change_answer_starts_cleared() -> void:
	assert_eq(ChangeAnswer.new().failed_index, -1)
	assert_eq(PoolAnswer.new().refused, &"")


func test_modifier_entry_clear_resets_every_field() -> void:
	var entry: ModifierEntry = ModifierEntry.new()
	entry.stat_name = MIGHT
	entry.kind = ModifierChange.Kind.PERCENT
	entry.value = 10.0
	entry.source_system = &"actions"
	entry.source_item = &"hand_1"
	entry.stack_key = &"stance"
	entry.label = &"act.stance"
	entry.counted = true

	entry.clear()

	assert_eq(entry.stat_name, &"")
	assert_eq(entry.kind, ModifierChange.Kind.FLAT)
	assert_eq(entry.value, 0.0)
	assert_eq(entry.source_system, &"")
	assert_eq(entry.source_item, &"")
	assert_eq(entry.stack_key, &"")
	assert_eq(entry.label, &"")
	assert_false(entry.counted)


func test_stat_listing_clear_empties_its_filled_entries_and_resets_every_field() -> void:
	var listing: StatListing = StatListing.new()
	listing.bearer = BearerId.hero(SLOT)
	listing.stat_name = MIGHT
	listing.base = 12.0
	listing.stat_min = 1.0
	listing.stat_max = 99.0
	listing.step = 1.0
	listing.final_value = MIGHT_FINAL
	listing.entries.append(ModifierEntry.new())
	var entries: Array[ModifierEntry] = listing.entries

	listing.clear()

	assert_null(listing.bearer)
	assert_eq(listing.stat_name, &"")
	assert_eq(listing.base + listing.stat_min + listing.stat_max + listing.step, 0.0)
	assert_eq(listing.final_value, 0.0)
	assert_not_null(listing.entries)
	assert_eq(listing.entries.size(), 0)
	assert_true(is_same(listing.entries, entries), "clear() empties the same typed array")
	assert_true(listing.entries.get_typed_script() == ModifierEntry)


func test_pool_answer_clear_sets_refused_to_empty() -> void:
	var answer: PoolAnswer = PoolAnswer.new()
	answer.applied = -9
	answer.went_down = true
	answer.refused = &"building"

	answer.clear()

	assert_eq(answer.applied, 0)
	assert_false(answer.went_down)
	assert_eq(answer.refused, &"")


func test_hero_record_clear_resets_every_field() -> void:
	var record: HeroRecord = HeroRecord.new()
	record.slot = SLOT
	record.name_text = "Wren"
	record.calling = &"warden"
	record.portrait_set = &"warden_a"
	record.voice_set = &"low_1"

	record.clear()

	assert_eq(record.slot, 0)
	assert_eq(record.name_text, "")
	assert_eq(record.calling, &"")
	assert_eq(record.portrait_set, &"")
	assert_eq(record.voice_set, &"")


# ---------- FakeParty ----------

func test_fake_party_is_a_party_stats_and_answers_each_query_the_test_set() -> void:
	var party: FakeParty = FakeParty.new()
	var hero: BearerId = BearerId.hero(SLOT)
	var record: HeroRecord = HeroRecord.new()
	record.slot = SLOT
	record.name_text = "Wren"
	record.calling = &"warden"

	party.set_stat(hero, MIGHT, MIGHT_FINAL)
	party.set_edge(SLOT, MIGHT, MIGHT_EDGE)
	party.set_natural(SLOT, MIGHT, MIGHT_NATURAL)
	party.set_health(SLOT, HEALTH)
	party.set_mana(SLOT, MANA)
	party.set_band(SLOT, PartyStats.Band.GRAVE)
	party.set_down(SLOT, true)
	party.set_party_state(PartyStats.PartyState.LIVE)
	party.set_hero(record)
	party.announcing = true

	var out: HeroRecord = HeroRecord.new()
	assert_true(party is PartyStats)
	assert_eq(party.stat_value(hero, MIGHT), MIGHT_FINAL)
	assert_eq(party.edge_of(SLOT, MIGHT), MIGHT_EDGE)
	assert_eq(party.natural_of(SLOT, MIGHT), MIGHT_NATURAL)
	assert_eq(party.health_of(SLOT), HEALTH)
	assert_eq(party.mana_of(SLOT), MANA)
	assert_eq(party.band_of(SLOT), PartyStats.Band.GRAVE)
	assert_true(party.is_down(SLOT))
	assert_eq(party.party_state(), PartyStats.PartyState.LIVE)
	assert_true(party.is_announcing())
	assert_true(party.hero_of(SLOT, out))
	assert_eq([out.slot, out.name_text, out.calling], [SLOT, "Wren", &"warden"])
	assert_false(is_same(out, record), "hero_of fills the caller's out, it does not hand its own")


func test_fake_party_answers_neutral_values_for_what_was_not_set() -> void:
	var party: FakeParty = FakeParty.new()
	var out: HeroRecord = HeroRecord.new()
	out.name_text = "stale"
	var listing: StatListing = StatListing.new()

	assert_eq(party.stat_value(BearerId.hero(OTHER_SLOT), ARMOUR), 0.0)
	assert_eq(party.health_of(OTHER_SLOT), 0)
	assert_eq(party.mana_of(OTHER_SLOT), 0)
	assert_eq(party.edge_of(OTHER_SLOT, MIGHT), 0)
	assert_eq(party.natural_of(OTHER_SLOT, MIGHT), 0)
	assert_eq(party.band_of(OTHER_SLOT), PartyStats.Band.WHOLE)
	assert_false(party.is_down(OTHER_SLOT))
	assert_eq(party.party_state(), PartyStats.PartyState.NO_PARTY)
	assert_false(party.is_announcing())
	assert_false(party.hero_of(OTHER_SLOT, out))
	assert_eq(out.name_text, "", "the out record is cleared even when nothing is set")
	assert_false(party.list_stat(BearerId.hero(OTHER_SLOT), ARMOUR, listing))


func test_fake_party_list_stat_fills_out_with_the_listing_the_test_set() -> void:
	var party: FakeParty = FakeParty.new()
	var hero: BearerId = BearerId.hero(SLOT)
	var set_listing: StatListing = StatListing.new()
	set_listing.bearer = hero
	set_listing.stat_name = MIGHT
	set_listing.base = 12.0
	set_listing.final_value = MIGHT_FINAL
	set_listing.entries.append(ModifierEntry.new())
	party.set_listing(hero, MIGHT, set_listing)
	var out: StatListing = StatListing.new()

	assert_true(party.list_stat(hero, MIGHT, out))
	assert_eq([out.stat_name, out.base, out.final_value, out.entries.size()],
			[MIGHT, 12.0, MIGHT_FINAL, 1])
	assert_true(out.bearer.equals(hero))


func test_fake_party_records_apply_with_the_callers_typed_list_and_answers_as_set() -> void:
	var party: FakeParty = FakeParty.new()
	party.set_apply_answer(false, 1, &"too_many_modifiers")
	# Guideline 3: the list is built as typed by the caller's own code.
	var changes: Array[ModifierChange] = []
	changes.append(_modifier(MIGHT, 2.0))
	changes.append(_modifier(ARMOUR, 1.0))
	var out: ChangeAnswer = ChangeAnswer.new()

	var accepted: bool = party.apply(changes, out)

	assert_false(accepted)
	assert_eq([out.accepted, out.failed_index, out.reason], [false, 1, &"too_many_modifiers"])
	assert_eq(party.call_names(), [&"apply"] as Array[StringName])
	var recorded: Array = party.calls[0][1]
	assert_true(recorded.is_typed() and recorded.get_typed_script() == ModifierChange,
			"the recorded list stays an Array[ModifierChange]")
	assert_eq(recorded.size(), 2)
	assert_true(is_same(recorded[0], changes[0]))
	changes.clear()
	assert_eq(recorded.size(), 2, "the record keeps the call as made, not the caller's reused list")


func test_fake_party_apply_accepts_by_default() -> void:
	var party: FakeParty = FakeParty.new()
	var changes: Array[ModifierChange] = [_modifier(MIGHT, 2.0)]
	var out: ChangeAnswer = ChangeAnswer.new()
	out.reason = &"stale"

	assert_true(party.apply(changes, out))
	assert_eq([out.accepted, out.failed_index, out.reason], [true, -1, &""])


func test_fake_party_records_every_command_in_order_with_its_arguments() -> void:
	var party: FakeParty = FakeParty.new()
	var creature: BearerId = BearerId.for_creature(7)
	var bases: Dictionary[StringName, float] = {&"max_health": 20.0}
	var answer: PoolAnswer = PoolAnswer.new()
	party.set_pool_answer(-5, true, &"")
	party.spend_mana_answer = false
	party.add_bearer_answer = false
	party.remove_bearer_answer = true

	party.change_health(SLOT, -9, BLOW, answer)
	var health_answer: Array = [answer.applied, answer.went_down, answer.refused]
	party.change_mana(SLOT, 3, &"draught", answer)
	var spent: bool = party.spend_mana(SLOT, 4, &"act")
	var added: bool = party.add_creature_bearer(creature, bases)
	var removed: bool = party.remove_creature_bearer(creature)

	assert_eq(health_answer, [-5, true, &""])
	assert_false(spent)
	assert_false(added)
	assert_true(removed)
	assert_eq(party.call_names(), [&"change_health", &"change_mana", &"spend_mana",
			&"add_creature_bearer", &"remove_creature_bearer"] as Array[StringName])
	assert_eq(party.calls[0].slice(1), [SLOT, -9, BLOW])
	assert_eq(party.calls[1].slice(1), [SLOT, 3, &"draught"])
	assert_eq(party.calls[2].slice(1), [SLOT, 4, &"act"])
	assert_true(is_same(party.calls[3][1], creature))
	var recorded_bases: Dictionary = party.calls[3][2]
	assert_eq(recorded_bases.get_typed_key_builtin(), TYPE_STRING_NAME)
	assert_eq(recorded_bases.get_typed_value_builtin(), TYPE_FLOAT)
	assert_eq(recorded_bases, {&"max_health": 20.0})
	assert_true(is_same(party.calls[4][1], creature))


func test_fake_party_pools_answer_the_asked_amount_when_no_answer_was_set() -> void:
	var party: FakeParty = FakeParty.new()
	var answer: PoolAnswer = PoolAnswer.new()
	answer.refused = &"stale"

	party.change_health(SLOT, -9, BLOW, answer)

	assert_eq([answer.applied, answer.went_down, answer.refused], [-9, false, &""])
	assert_true(party.spend_mana(SLOT, 1, &"act"))


func test_fake_party_pools_is_a_party_pools_whose_calls_land_in_the_same_record() -> void:
	var party: FakeParty = FakeParty.new()
	var pools: PartyPools = party.pools()
	var answer: PoolAnswer = PoolAnswer.new()
	party.set_pool_answer(-3, false, &"building")

	party.change_health(SLOT, -1, BLOW, answer)
	pools.change_health(OTHER_SLOT, -9, BLOW, answer)
	pools.change_mana(OTHER_SLOT, 2, &"draught", answer)
	var spent: bool = pools.spend_mana(OTHER_SLOT, 4, &"act")

	assert_true(pools is PartyPools)
	assert_eq(answer.refused, &"building")
	assert_true(spent)
	assert_eq(party.call_names(), [&"change_health", &"change_health", &"change_mana",
			&"spend_mana"] as Array[StringName])
	assert_eq(party.calls[1].slice(1), [OTHER_SLOT, -9, BLOW])


func test_fake_party_signals_are_the_bases_and_can_be_emitted_by_a_test() -> void:
	var party: FakeParty = FakeParty.new()
	var heard: Array[int] = []
	var hear: Callable = func(slot: int, _reason: StringName) -> void: heard.append(slot)
	party.hero_down.connect(hear)

	party.hero_down.emit(SLOT, BLOW)
	party.hero_down.disconnect(hear)

	assert_eq(heard, [SLOT] as Array[int])
	assert_eq(_signals_of(FakeParty), PARTY_SIGNALS, "the fake adds no signal to the base's nine")


# ---------- RecordingBuildPart ----------

func test_recording_build_parts_share_one_order_counter() -> void:
	var store: WorldState = WorldState.new(Log.new(RecordingLogSink.new()))
	var first: RecordingBuildPart = RecordingBuildPart.new(&"modifiers", _journal)
	var second: RecordingBuildPart = RecordingBuildPart.new(&"conditions", _journal)
	var parts: Array[PartyBuildPart] = [first, second]

	for part: PartyBuildPart in parts:
		part.rebuild_party(store, false)
	second.rebuild_party(store, true)

	assert_eq(_journal, [&"modifiers", &"conditions", &"conditions"] as Array[StringName])
	assert_eq(first.calls.size(), 1)
	assert_eq([first.calls[0][0], first.calls[0][2]], [0, false])
	assert_true(is_same(first.calls[0][1], store))
	assert_eq([second.calls[0][0], second.calls[0][2]], [1, false])
	assert_eq([second.calls[1][0], second.calls[1][2]], [2, true])


# ---------- Hits and Movement hold PartyStats ----------

func test_hits_and_movement_take_and_keep_their_stats_as_party_stats() -> void:
	assert_eq(_parameter_type(Hits, "_init", "stats"), "PartyStats")
	assert_eq(_field_type(Hits, "_stats"), "PartyStats")
	assert_eq(_parameter_type(Movement, "_init", "stats"), "PartyStats")
	assert_eq(_field_type(Movement, "_stats"), "PartyStats")


func test_the_hits_fakes_are_fake_parties() -> void:
	var fake: Object = FakePartyStats.new()
	var quiet: Object = QuietPartyStats.new()

	assert_true(fake is FakeParty)
	assert_true(quiet is FakeParty)


func test_movement_stat_values_stands_in_with_neutral_answers_and_one_fault_each() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var made: Object = MovementStatValues.new([], Log.new(sink))
	assert_true(made is PartyStats)
	if not made is PartyStats:
		return
	var values: PartyStats = made as PartyStats
	var changes: Array[ModifierChange] = [_modifier(MIGHT, 1.0)]
	var answer: ChangeAnswer = ChangeAnswer.new()
	answer.accepted = true
	var bases: Dictionary[StringName, float] = {}

	assert_false(values.is_announcing())
	assert_false(values.list_stat(BearerId.party(), MIGHT, StatListing.new()))
	assert_eq(values.edge_of(SLOT, MIGHT), 0)
	assert_eq(values.natural_of(SLOT, MIGHT), 0)
	assert_eq(values.health_of(SLOT), 0)
	assert_eq(values.mana_of(SLOT), 0)
	assert_eq(values.band_of(SLOT), PartyStats.Band.WHOLE)
	assert_false(values.is_down(SLOT))
	assert_eq(values.party_state(), PartyStats.PartyState.NO_PARTY)
	assert_false(values.hero_of(SLOT, HeroRecord.new()))
	assert_false(values.apply(changes, answer))
	assert_false(answer.accepted)
	assert_false(values.add_creature_bearer(BearerId.for_creature(1), bases))
	assert_false(values.remove_creature_bearer(BearerId.for_creature(1)))
	assert_eq(sink.fault_count(), 13)
