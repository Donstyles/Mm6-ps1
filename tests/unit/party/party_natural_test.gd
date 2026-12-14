## Heroes and party story 010: natural values only rise, and edge (GDD rules 4, 5, 6 and 19;
## Formula 2; Edge Cases "Attributes"; AC-05, AC-06 read half; ADR-0018 Decision 3, Key Interfaces
## `raise_natural`, `edge_of`, `natural_of`, `PartyRules.raise_natural`). `raise_natural` adds a
## whole amount above 0 up to `attr_natural_max` and answers what it really added; a raise that
## adds something is one burst: `attribute_raised`, then `stat_changed` lowest tier first (story
## 008's machinery); a rising limit never fills a pool. Refusals answer 0 with one fault. Nothing
## in `src/party/` writes a natural value but the build and the raise (a text search).
extends "res://tests/support/test_case.gd"

const BRAWN: StringName = &"brawn"
const GRIT: StringName = &"grit"
const WITS: StringName = &"wits"
const MAX_HEALTH: StringName = &"max_health"
const MAX_MANA: StringName = &"max_mana"
const FIND: StringName = &"find"
const FLAT: ModifierChange.Kind = ModifierChange.Kind.FLAT
const TOLERANCE: float = 0.000001
# A test calling with natural Grit 48 (the spread adds to `start_attr_total` 84); its health limit
# is 30 + Grit x 3 (formula 3).
const STALWART_SPREAD: Array = [6, 6, 6, 48, 6, 6, 6]
# Aldith the Warden's natural Brawn; Tobin the Scrivener's natural Wits and mana limit 12 + 18 x 3.
const ALDITH_BRAWN: int = 14
const TOBIN_WITS: int = 18
const TOBIN_MANA: int = 66
# The folder searched for writes to the natural table, and the calls allowed to write it.
const PARTY_ROOT: String = "res://src/party"
const WRITE_CALL: String = "set_base("
const ALLOWED_WRITERS: Array[String] = [
	"heroes_and_party.gd:_begin_building", "heroes_and_party.gd:raise_natural",
	"modifier_book.gd:set_base",
	# Story 015: a creature bearer's bases are set at add (rule 12a); it has no natural values.
	"heroes_and_party.gd:add_creature_bearer",
	# Story 020: the build from a save writes the saved natural values in step 1 (rule 20).
	"heroes_and_party.gd:_fill_from_save",
]


# ---- fixtures ---------------------------------------------------------------------------------

func _live_rig() -> PartyRig:
	var rig: PartyRig = PartyRig.new()
	rig.build_live()
	rig.forget()
	return rig


# A Live party whose first hero is a Stalwart at natural Grit 48.
func _stalwart_rig() -> PartyRig:
	var callings: Array = PartyData.calling_rows()
	callings.append({
		"id": "stalwart", "base_health": 30, "health_per_grit": 3, "casting": "", "base_mana": 0,
		"mana_per_point": 0, "spread": PartyData.spread(STALWART_SPREAD), "default_hero_name": "Stalwart",
	})
	var heroes: Array[FirstHeroDef] = PartyData.party_of(["stalwart", "hewer", "outrider", "scrivener"])
	var rig: PartyRig = PartyRig.new(heroes, [] as Array[StatDef], {"callings": callings})
	rig.build_live()
	rig.forget()
	return rig


func _flat(rig: PartyRig, slot: int, stat_name: StringName, value: float, item: StringName) -> bool:
	var change: ModifierChange = ModifierChange.new()
	change.op = ModifierChange.Op.ADD
	change.bearer = BearerId.hero(slot)
	change.stat_name = stat_name
	change.kind = FLAT
	change.value = value
	change.source_system = &"test_gear"
	change.source_item = item
	change.label = &"party.test.ring"
	var changes: Array[ModifierChange] = [change]
	return rig.party.apply(changes, ChangeAnswer.new())


func _unflat(rig: PartyRig, slot: int, stat_name: StringName, item: StringName) -> bool:
	var change: ModifierChange = ModifierChange.new()
	change.op = ModifierChange.Op.REMOVE
	change.bearer = BearerId.hero(slot)
	change.stat_name = stat_name
	change.kind = FLAT
	change.source_system = &"test_gear"
	change.source_item = item
	var changes: Array[ModifierChange] = [change]
	return rig.party.apply(changes, ChangeAnswer.new())


func _stat(slot: int, stat_name: StringName, old: float, new: float) -> Array:
	return [&"stat_changed", BearerId.hero(slot).describe(), stat_name, old, new]


# ---- AC-05: a raise, to the cap, and nothing past it --------------------------------------------

func test_grit_48_raised_by_5_stops_at_50_answers_2_and_announces_raised_then_grit_then_max_health() -> void:
	# Arrange
	var rig: PartyRig = _stalwart_rig()
	var health_before: int = rig.party.health_of(0)
	# Act
	var added: int = rig.party.raise_natural(0, GRIT, 5, FIND)
	# Assert: 30 + 48 x 3 = 174 to 30 + 50 x 3 = 180; health stays (a rising limit never heals).
	assert_eq(added, 2)
	assert_eq(rig.party.natural_of(0, GRIT), 50)
	assert_eq(health_before, 174)
	assert_eq(rig.party.health_of(0), 174)
	assert_eq(rig.heard, [
		[&"attribute_raised", 0, GRIT, 48, 50, FIND],
		_stat(0, GRIT, 48.0, 50.0),
		_stat(0, MAX_HEALTH, 174.0, 180.0),
	])
	assert_eq(rig.faults(), [] as Array[String])


func test_a_raise_at_the_cap_answers_0_announces_nothing_and_is_no_fault() -> void:
	# Arrange
	var rig: PartyRig = _stalwart_rig()
	rig.party.raise_natural(0, GRIT, 5, FIND)
	rig.forget()
	# Act
	var added: int = rig.party.raise_natural(0, GRIT, 1, FIND)
	# Assert
	assert_eq(added, 0)
	assert_eq(rig.party.natural_of(0, GRIT), 50)
	assert_eq(rig.heard, [])
	assert_eq(rig.faults(), [] as Array[String])


func test_a_raise_to_exactly_the_cap_answers_the_full_amount() -> void:
	# Arrange
	var rig: PartyRig = _stalwart_rig()
	# Act
	var added: int = rig.party.raise_natural(0, GRIT, 2, FIND)
	# Assert
	assert_eq(added, 2)
	assert_eq(rig.party.natural_of(0, GRIT), 50)


func test_each_bad_raise_answers_0_with_one_fault_and_changes_nothing() -> void:
	# Arrange: the GDD's "1.5" cannot reach an int parameter; int(1.5) is 1 (documented only).
	var rig: PartyRig = _live_rig()
	var cases: Array = [
		["amount 0", 0, BRAWN, 0],
		["amount -1", 0, BRAWN, -1],
		["an unknown attribute", 0, &"no_such_attribute", 1],
		["a stat that is not an attribute", 0, MAX_HEALTH, 1],
		["slot 4", 4, BRAWN, 1],
		["slot -1", -1, BRAWN, 1],
	]
	for case: Array in cases:
		rig.forget()
		# Act
		var added: int = rig.party.raise_natural(case[1], case[2], case[3], FIND)
		# Assert
		assert_eq(added, 0, case[0])
		assert_eq(rig.faults().size(), 1, "%s: %s" % [case[0], str(rig.faults())])
		assert_eq(rig.heard, [], case[0])
	assert_eq(rig.party.natural_of(0, BRAWN), ALDITH_BRAWN, "nothing changed")
	assert_eq(int(1.5), 1)


func test_in_no_party_a_raise_answers_0_with_one_fault() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	# Act
	var added: int = rig.party.raise_natural(0, BRAWN, 1, FIND)
	# Assert
	assert_eq(added, 0)
	assert_eq(rig.faults().size(), 1, str(rig.faults()))
	assert_eq(rig.heard, [])


func test_a_raise_while_building_is_made_and_announces_nothing() -> void:
	# Arrange
	var rig: PartyRig = PartyRig.new()
	var task: LoadingTask = rig.party.build_task(false)
	task.begin()
	task.run_slice(rig.clocks)
	assert_eq(rig.party.party_state(), PartyStats.PartyState.BUILDING)
	# Act
	var added: int = rig.party.raise_natural(0, BRAWN, 3, FIND)
	# Assert (rule 20; story 017 tests the Building state whole)
	assert_eq(added, 3)
	assert_eq(rig.party.natural_of(0, BRAWN), ALDITH_BRAWN + 3)
	assert_eq(rig.heard, [])


func test_a_raise_from_inside_a_burst_answers_0_with_one_fault() -> void:
	# Arrange: a test listener that breaks ADR-0006 D5 by raising at once.
	var rig: PartyRig = _live_rig()
	var answers: Array[int] = []
	var listener: Callable = func(_slot: int, _attribute: StringName, _old: int, _new: int, _reason: StringName) -> void:
		answers.append(rig.party.raise_natural(1, BRAWN, 1, FIND))
	rig.party.attribute_raised.connect(listener)
	# Act
	rig.party.raise_natural(0, BRAWN, 1, FIND)
	rig.party.attribute_raised.disconnect(listener)
	# Assert
	assert_eq(answers, [0] as Array[int])
	assert_eq(rig.faults().size(), 1, str(rig.faults()))
	assert_eq(rig.party.natural_of(1, BRAWN), 18, "Corm's Brawn unchanged")


# ---- the bursts of other raises ------------------------------------------------------------------

func test_a_brawn_raise_announces_attribute_raised_and_one_stat_changed() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	var added: int = rig.party.raise_natural(0, BRAWN, 1, FIND)
	# Assert: Brawn feeds no limit.
	assert_eq(added, 1)
	assert_eq(rig.heard, [
		[&"attribute_raised", 0, BRAWN, ALDITH_BRAWN, ALDITH_BRAWN + 1, FIND],
		_stat(0, BRAWN, float(ALDITH_BRAWN), float(ALDITH_BRAWN + 1)),
	])


func test_a_wits_raise_on_a_scrivener_announces_max_mana_and_leaves_mana_where_it_was() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	# Act
	rig.party.raise_natural(PartyRig.TOBIN, WITS, 2, FIND)
	# Assert: 12 + 20 x 3 = 72.
	assert_eq(rig.heard, [
		[&"attribute_raised", PartyRig.TOBIN, WITS, TOBIN_WITS, TOBIN_WITS + 2, FIND],
		_stat(PartyRig.TOBIN, WITS, float(TOBIN_WITS), float(TOBIN_WITS + 2)),
		_stat(PartyRig.TOBIN, MAX_MANA, float(TOBIN_MANA), 72.0),
	])
	assert_eq(rig.party.mana_of(PartyRig.TOBIN), TOBIN_MANA)


# ---- AC-06: edge on the final value ------------------------------------------------------------

func test_edge_of_brawn_made_1_9_10_13_14_19_and_99_by_modifiers_is_minus_3_minus_1_0_0_1_2_22() -> void:
	# Arrange: Aldith's natural Brawn is 14; one source's flat is replaced for each value.
	var rig: PartyRig = _live_rig()
	var finals: Array[int] = [1, 9, 10, 13, 14, 19, 99]
	var edges: Array[int] = []
	var read: Array[float] = []
	# Act
	for final_value: int in finals:
		if final_value == ALDITH_BRAWN:
			_unflat(rig, 0, BRAWN, &"ring")
		else:
			assert_true(_flat(rig, 0, BRAWN, float(final_value - ALDITH_BRAWN), &"ring"), str(final_value))
		read.append(rig.party.stat_value(BearerId.hero(0), BRAWN))
		edges.append(rig.party.edge_of(0, BRAWN))
	# Assert
	assert_eq(read, [1.0, 9.0, 10.0, 13.0, 14.0, 19.0, 99.0] as Array[float])
	assert_eq(edges, [-3, -1, 0, 0, 1, 2, 22] as Array[int])


# ---- natural_of, and the only writers of the natural table ----------------------------------------

func test_natural_of_answers_the_natural_value_and_never_the_final() -> void:
	# Arrange
	var rig: PartyRig = _live_rig()
	_flat(rig, 0, BRAWN, 5.0, &"ring")
	# Act
	var natural: int = rig.party.natural_of(0, BRAWN)
	# Assert
	assert_eq(natural, ALDITH_BRAWN)
	assert_almost_eq(rig.party.stat_value(BearerId.hero(0), BRAWN), ALDITH_BRAWN + 5.0, TOLERANCE)


func test_party_rules_raise_natural_adds_up_to_the_cap_and_never_lowers() -> void:
	# Arrange: [natural, amount, natural_max, added].
	var cases: Array = [
		[48, 5, 50, 2], [50, 1, 50, 0], [45, 5, 50, 5], [10, 0, 50, 0], [10, -1, 50, 0], [52, 1, 50, 0],
	]
	for case: Array in cases:
		# Act
		var added: int = PartyRules.raise_natural(case[0], case[1], case[2])
		# Assert
		assert_eq(added, case[3], str(case))


func test_only_the_build_and_raise_natural_write_the_natural_table() -> void:
	# Arrange: a planted writer in another function is found, so the search sees one.
	var planted: Array[String] = _writers("planted.gd", "func lower(slot: int) -> void:\n\t_book.set_base(id, &\"grit\", 1)\n")
	# Act
	var found: Array[String] = []
	var dir: DirAccess = DirAccess.open(PARTY_ROOT)
	assert_not_null(dir, "the party folder opens")
	if dir == null:
		return
	for file_name: String in dir.get_files():
		if file_name.ends_with(".gd"):
			found.append_array(_writers(file_name, FileAccess.get_file_as_string(PARTY_ROOT.path_join(file_name))))
	# Assert
	assert_eq(planted, ["planted.gd:lower"] as Array[String], "the search sees a planted writer")
	for writer: String in found:
		assert_true(ALLOWED_WRITERS.has(writer), "%s writes the natural table" % writer)
	assert_true(found.has("heroes_and_party.gd:raise_natural"), "the raise writes it: %s" % str(found))
	assert_true(found.has("heroes_and_party.gd:_begin_building"), "the build writes it: %s" % str(found))
	assert_true(found.has("heroes_and_party.gd:_fill_from_save"), "the build from a save writes it: %s" % str(found))


# `file:function` for each line of `text` holding `WRITE_CALL`, named by the last `func` above it.
func _writers(file_name: String, text: String) -> Array[String]:
	var writers: Array[String] = []
	var function: String = ""
	for line: String in text.split("\n"):
		var stripped: String = line.strip_edges()
		if stripped.begins_with("func ") or stripped.begins_with("static func "):
			function = stripped.trim_prefix("static ").trim_prefix("func ").get_slice("(", 0)
		if line.contains(WRITE_CALL) and not stripped.begins_with("#"):
			writers.append("%s:%s" % [file_name, function])
	return writers
