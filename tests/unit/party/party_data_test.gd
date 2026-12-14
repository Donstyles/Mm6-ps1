## Heroes and party story 001 (TR-party-002, TR-party-008's own rows): the callings, the first
## party, the knobs and the party's stat rows are checked at Boot; a bad spread, a short first party
## or a broken knob pair is refused (GDD rules 3, 4, 12, 22; Tuning Knobs; Edge Cases; AC-03,
## AC-06, AC-13, AC-25, AC-32 load halves; ADR-0007 Decisions 1, 2, 5, 7).
extends "res://tests/support/test_case.gd"

const KNOBS_PATH: String = PartyData.ROOT + "party_knobs.json"
const CALLINGS_PATH: String = PartyData.ROOT + "party_callings.json"
const FIRST_PATH: String = PartyData.ROOT + "party_first_party.json"
const STATS_PATH: String = PartyData.ROOT + "party_stats.json"


func _callings(harness: DataHarness) -> Array[CallingDef]:
	var found: Array[CallingDef] = []
	found.assign(harness.catalog.records(PartySchema.CALLINGS_FILE_ID))
	return found


func _heroes(harness: DataHarness) -> Array[FirstHeroDef]:
	var found: Array[FirstHeroDef] = []
	found.assign(harness.catalog.records(PartySchema.FIRST_PARTY_FILE_ID))
	return found


func _calling_ids(harness: DataHarness) -> Array[StringName]:
	var ids: Array[StringName] = []
	for calling: CallingDef in _callings(harness):
		ids.append(calling.id)
	return ids


func _entries_naming(harness: DataHarness, text: String) -> Array[ReportEntry]:
	var found: Array[ReportEntry] = []
	for entry: ReportEntry in harness.report.entries():
		if entry.as_line().contains(text):
			found.append(entry)
	return found


func _entries_for_file(harness: DataHarness, path: String) -> Array[ReportEntry]:
	var found: Array[ReportEntry] = []
	for entry: ReportEntry in harness.report.entries():
		if entry.file == path:
			found.append(entry)
	return found


# ---- the shipped shape loads clean ---------------------------------------------------------

func test_the_four_files_load_clean_into_sealed_records() -> void:
	var harness: DataHarness = PartyData.load_files(PartyData.files())

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	assert_not_null(harness.catalog.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning)
	assert_eq(_callings(harness).size(), 6)
	assert_eq(_heroes(harness).size(), 4)


func test_six_callings_hold_both_tables_of_rule_3_and_every_spread_adds_up_to_84() -> void:
	var harness: DataHarness = PartyData.load_files(PartyData.files())
	var expected: Array = PartyData.calling_rows()

	var callings: Array[CallingDef] = _callings(harness)

	assert_eq(_calling_ids(harness), [&"warden", &"hewer", &"outrider", &"wayfarer", &"tender", &"scrivener"] as Array[StringName])
	if callings.size() != 6:
		return
	for i: int in 6:
		var row: Dictionary = expected[i]
		var calling: CallingDef = callings[i]
		assert_eq(calling.base_health, row["base_health"], "%s base_health" % calling.id)
		assert_eq(calling.health_per_grit, row["health_per_grit"], "%s health_per_grit" % calling.id)
		assert_eq(calling.casting, StringName(row["casting"]), "%s casting" % calling.id)
		assert_eq(calling.base_mana, row["base_mana"], "%s base_mana" % calling.id)
		assert_eq(calling.mana_per_point, row["mana_per_point"], "%s mana_per_point" % calling.id)
		assert_eq(calling.default_hero_name, row["default_hero_name"], "%s default_hero_name" % calling.id)
		var total: int = 0
		for attribute: StringName in PartyData.ATTRIBUTES:
			assert_eq(calling.spread[attribute], row["spread"][String(attribute)], "%s %s" % [calling.id, attribute])
			total += calling.spread[attribute]
		assert_eq(total, 84, "%s spread total" % calling.id)
		assert_eq(calling.name_key, StringName("party.calling.%s.name" % calling.id))
	assert_eq(callings[0].casting, &"", "a Warden casts nothing")
	assert_eq(callings[3].casting, &"wits")
	assert_eq(callings[4].casting, &"spirit")


func test_a_calling_record_is_sealed_and_its_spread_read_only() -> void:
	var harness: DataHarness = PartyData.load_files(PartyData.files())
	var callings: Array[CallingDef] = _callings(harness)
	if callings.is_empty():
		fail("no callings")
		return

	assert_true(callings[0].spread.is_read_only(), "the spread lookup is read-only")
	assert_true(callings[0].spread.is_typed(), "the spread lookup is a typed Dictionary")
	assert_true(harness.catalog.named_text_keys().has(&"party.calling.warden.name"))


# ---- AC-03: the spread must add up to start_attr_total ------------------------------------

func test_a_spread_adding_up_to_85_refuses_that_calling_with_exactly_one_report() -> void:
	var callings: Array = PartyData.with_row(PartyData.calling_rows(), 4,
			{"spread": PartyData.spread([10, 10, 11, 12, 11, 18, 13])})

	var harness: DataHarness = PartyData.load_files(PartyData.files({"callings": callings}))

	assert_false(_calling_ids(harness).has(&"tender"), "the Tender is refused")
	assert_eq(_callings(harness).size(), 5)
	var naming: Array[ReportEntry] = _entries_naming(harness, "tender")
	assert_eq(naming.size(), 1, str(harness.report.as_lines()))
	if naming.size() == 1:
		assert_eq(naming[0].outcome, ValidationReport.Outcome.REFUSED)
		assert_true(naming[0].found.contains("85"), naming[0].as_line())
	assert_false(harness.report.stops_boot(), "a refused calling no hero names does not stop Boot")


func test_a_spread_adding_up_to_83_is_refused_as_85_is() -> void:
	var callings: Array = PartyData.with_row(PartyData.calling_rows(), 4,
			{"spread": PartyData.spread([10, 10, 11, 12, 11, 16, 13])})

	var harness: DataHarness = PartyData.load_files(PartyData.files({"callings": callings}))

	assert_false(_calling_ids(harness).has(&"tender"))
	assert_eq(_entries_naming(harness, "tender").size(), 1, str(harness.report.as_lines()))


func test_the_spread_total_follows_the_start_attr_total_knob() -> void:
	var callings: Array = []
	for row: Dictionary in PartyData.calling_rows():
		var spread: Dictionary = (row["spread"] as Dictionary).duplicate()
		spread["fortune"] = int(spread["fortune"]) + 1
		var copy: Dictionary = row.duplicate(true)
		copy["spread"] = spread
		callings.append(copy)

	var harness: DataHarness = PartyData.load_files(PartyData.files({"callings": callings, "knobs": {"start_attr_total": 85}}))

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	assert_eq(_callings(harness).size(), 6)


func test_a_spread_value_above_attr_natural_max_is_refused() -> void:
	var callings: Array = PartyData.with_row(PartyData.calling_rows(), 5,
			{"spread": PartyData.spread([1, 1, 1, 1, 51, 15, 14])})

	var harness: DataHarness = PartyData.load_files(PartyData.files({"callings": callings}))

	assert_false(_calling_ids(harness).has(&"scrivener"))
	assert_eq(_entries_naming(harness, "spread.wits").size(), 1, str(harness.report.as_lines()))


# ---- formula 4's data half and the calling numbers' safe ranges ---------------------------

func test_a_calling_that_does_not_cast_with_base_mana_or_mana_per_point_is_refused() -> void:
	for field: String in ["base_mana", "mana_per_point"]:
		var callings: Array = PartyData.with_row(PartyData.calling_rows(), 1, {field: 1})

		var harness: DataHarness = PartyData.load_files(PartyData.files({"callings": callings}))

		assert_false(_calling_ids(harness).has(&"hewer"), "%s 1 on a calling that casts nothing" % field)
		var naming: Array[ReportEntry] = _entries_for_file(harness, CALLINGS_PATH)
		assert_eq(naming.size(), 1, str(harness.report.as_lines()))
		if naming.size() == 1:
			assert_true(naming[0].key_path.contains(field), naming[0].as_line())


func test_each_calling_number_at_both_ends_of_its_safe_range_passes() -> void:
	var ends: Dictionary = {"base_health": [10, 80], "health_per_grit": [1, 6], "base_mana": [0, 40], "mana_per_point": [0, 5]}
	for field: String in ends:
		for value: int in ends[field]:
			var callings: Array = PartyData.with_row(PartyData.calling_rows(), 3, {field: value})

			var harness: DataHarness = PartyData.load_files(PartyData.files({"callings": callings}))

			assert_eq(harness.report.entries().size(), 0, "%s %d: %s" % [field, value, harness.report.as_lines()])


func test_each_calling_number_outside_its_safe_range_refuses_the_calling_naming_the_field() -> void:
	var outside: Dictionary = {"base_health": [9, 81], "health_per_grit": [0, 7], "base_mana": [-1, 41], "mana_per_point": [-1, 6]}
	for field: String in outside:
		for value: int in outside[field]:
			var callings: Array = PartyData.with_row(PartyData.calling_rows(), 3, {field: value})

			var harness: DataHarness = PartyData.load_files(PartyData.files({"callings": callings}))

			assert_false(_calling_ids(harness).has(&"wayfarer"), "%s %d" % [field, value])
			var refused: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.REFUSED)
			assert_eq(refused.size(), 1, "%s %d: %s" % [field, value, harness.report.as_lines()])
			if refused.size() == 1:
				assert_true(refused[0].key_path.ends_with(field), refused[0].as_line())


# ---- story 020: the calling's `default_hero_name` (epic lead ruling 4) ----------------------

func test_an_empty_default_hero_name_refuses_that_calling_naming_the_field() -> void:
	# Arrange
	var callings: Array = PartyData.with_row(PartyData.calling_rows(), 3, {"default_hero_name": ""})
	# Act
	var harness: DataHarness = PartyData.load_files(PartyData.files({"callings": callings}))
	# Assert
	assert_false(_calling_ids(harness).has(&"wayfarer"), "the Wayfarer is refused")
	var refused: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.REFUSED)
	assert_eq(refused.size(), 1, str(harness.report.as_lines()))
	if refused.size() == 1:
		assert_true(refused[0].key_path.contains("default_hero_name"), refused[0].as_line())


func test_a_default_hero_name_of_16_passes_and_17_is_refused_whatever_hero_name_max() -> void:
	# Arrange
	var at_16: Array = PartyData.with_row(PartyData.calling_rows(), 3, {"default_hero_name": "Wayfarer of Alla"})
	var at_17: Array = PartyData.with_row(PartyData.calling_rows(), 3, {"default_hero_name": "Wayfarer of Allan"})
	# Act
	var passed: DataHarness = PartyData.load_files(PartyData.files({"callings": at_16}))
	var refused: DataHarness = PartyData.load_files(PartyData.files({"callings": at_17}))
	var low_knob: DataHarness = PartyData.load_files(PartyData.files({"knobs": {"hero_name_max": 8}}))
	# Assert
	assert_eq(passed.report.entries().size(), 0, str(passed.report.as_lines()))
	assert_eq(_callings(passed)[3].default_hero_name, "Wayfarer of Alla")
	assert_false(_calling_ids(refused).has(&"wayfarer"), "17 characters over DEFAULT_NAME_MAX 16")
	assert_eq(low_knob.report.entries().size(), 0, "Scrivener (9) at hero_name_max 8: %s" % str(low_knob.report.as_lines()))


func test_a_calling_without_default_hero_name_is_refused() -> void:
	# Arrange
	var callings: Array = PartyData.calling_rows()
	(callings[3] as Dictionary).erase("default_hero_name")
	# Act
	var harness: DataHarness = PartyData.load_files(PartyData.files({"callings": callings}))
	# Assert
	assert_false(_calling_ids(harness).has(&"wayfarer"), "a missing default_hero_name refuses the calling")


func test_a_casting_attribute_other_than_none_wits_or_spirit_is_refused() -> void:
	var callings: Array = PartyData.with_row(PartyData.calling_rows(), 3, {"casting": "brawn"})

	var harness: DataHarness = PartyData.load_files(PartyData.files({"callings": callings}))

	assert_false(_calling_ids(harness).has(&"wayfarer"))
	assert_eq(_entries_naming(harness, "casting").size(), 1, str(harness.report.as_lines()))


# ---- the knobs: AC-06, AC-13, AC-32 load halves -------------------------------------------

func test_party_tuning_holds_every_tuning_knobs_value() -> void:
	var harness: DataHarness = PartyData.load_files(PartyData.files())

	var tuning: PartyTuning = harness.catalog.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning

	assert_not_null(tuning)
	if tuning == null:
		return
	var expected: Dictionary = PartyData.knobs()
	assert_eq(expected.size(), 15)
	for knob: String in expected:
		assert_eq(tuning.get(knob), expected[knob], knob)
		assert_eq(typeof(tuning.get(knob)), TYPE_INT, "%s is whole" % knob)


func test_party_tuning_is_sealed() -> void:
	var harness: DataHarness = PartyData.load_files(PartyData.files())
	var tuning: PartyTuning = harness.catalog.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning
	if tuning == null:
		fail("no tuning")
		return

	assert_true(tuning.is_sealed())


func test_each_knob_at_both_ends_of_its_safe_range_passes() -> void:
	# Pairs are kept apart from each other's limits: natural 70 with final 99, final 60 with natural 50
	# held to 60, hurt 40 with grave 25, grave 40 with hurt 50.
	var ends: Dictionary = {
		"attr_baseline": [8, 12], "attr_step": [2, 6], "attr_natural_max": [30, 70], "attr_final_max": [60, 99],
		"attr_min": [1, 1], "start_attr_total": [70, 98], "pool_limit_cap": [500, 999], "hurt_pct": [40, 75],
		"grave_pct": [10, 40], "flat_limit_low": [-999, -1], "flat_limit_high": [1, 999], "pct_limit_low": [-100, -100],
		"pct_limit_high": [200, 500], "max_modifiers_per_bearer": [64, 256], "hero_name_max": [8, 16],
	}
	assert_eq(ends.size(), 15)
	for knob: String in ends:
		for value: int in ends[knob]:
			var overrides: Dictionary = {knob: value}
			if knob == "attr_final_max" and value == 60:
				overrides["attr_natural_max"] = 50

			var harness: DataHarness = PartyData.load_files(PartyData.files({"knobs": overrides}))

			assert_eq(_entries_for_file(harness, KNOBS_PATH).size(), 0, "%s %d: %s" % [knob, value, harness.report.as_lines()])
			assert_not_null(harness.catalog.knobs(PartySchema.KNOBS_FILE_ID), "%s %d" % [knob, value])


func test_each_knob_just_outside_its_safe_range_refuses_the_file_naming_it() -> void:
	var outside: Dictionary = {
		"attr_baseline": [7, 13], "attr_step": [1, 7], "attr_natural_max": [29, 71], "attr_final_max": [59, 100],
		"attr_min": [0, 2], "start_attr_total": [69, 99], "pool_limit_cap": [499, 1000], "hurt_pct": [39, 76],
		"grave_pct": [9, 41], "flat_limit_low": [-1000, 0], "flat_limit_high": [0, 1000], "pct_limit_low": [-101, -99],
		"pct_limit_high": [199, 501], "max_modifiers_per_bearer": [63, 257], "hero_name_max": [7, 17],
	}
	for knob: String in outside:
		for value: int in outside[knob]:
			var harness: DataHarness = PartyData.load_files(PartyData.files({"knobs": {knob: value}}))

			assert_true(harness.report.stops_boot(), "%s %d" % [knob, value])
			assert_null(harness.catalog.knobs(PartySchema.KNOBS_FILE_ID), "%s %d" % [knob, value])
			var stops: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.STOP)
			var named: bool = false
			for entry: ReportEntry in stops:
				named = named or (entry.file == KNOBS_PATH and entry.key_path.contains(knob))
			assert_true(named, "%s %d: %s" % [knob, value, harness.report.as_lines()])


func test_attr_step_0_refuses_the_file_naming_attr_step() -> void:
	var harness: DataHarness = PartyData.load_files(PartyData.files({"knobs": {"attr_step": 0}}))

	var stops: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.STOP)

	assert_eq(stops.size(), 1, str(harness.report.as_lines()))
	if stops.size() == 1:
		assert_eq(stops[0].file, KNOBS_PATH)
		assert_eq(stops[0].key_path, "knobs.attr_step")


func test_a_missing_knob_is_refused_not_defaulted() -> void:
	for knob: String in PartyData.knobs():
		var harness: DataHarness = PartyData.load_files(PartyData.files_without_knob(knob))

		assert_true(harness.report.stops_boot(), knob)
		assert_null(harness.catalog.knobs(PartySchema.KNOBS_FILE_ID), knob)
		assert_eq(_entries_naming(harness, "knobs.%s" % knob).size(), 1, "%s: %s" % [knob, harness.report.as_lines()])


func test_grave_pct_50_with_hurt_pct_50_refuses_the_file_naming_grave_pct() -> void:
	var harness: DataHarness = PartyData.load_files(PartyData.files({"knobs": {"grave_pct": 50, "hurt_pct": 50}}))

	var stops: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.STOP)

	assert_null(harness.catalog.knobs(PartySchema.KNOBS_FILE_ID))
	assert_eq(stops.size(), 1, str(harness.report.as_lines()))
	if stops.size() == 1:
		assert_true(stops[0].key_path.contains("grave_pct"), stops[0].as_line())


func test_grave_pct_not_below_hurt_pct_inside_both_ranges_refuses_the_file_naming_both() -> void:
	var harness: DataHarness = PartyData.load_files(PartyData.files({"knobs": {"grave_pct": 40, "hurt_pct": 40}}))

	var stops: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.STOP)

	assert_null(harness.catalog.knobs(PartySchema.KNOBS_FILE_ID))
	assert_eq(stops.size(), 1, str(harness.report.as_lines()))
	if stops.size() == 1:
		assert_true(stops[0].key_path.contains("grave_pct"), stops[0].as_line())
		assert_true(stops[0].key_path.contains("hurt_pct"), stops[0].as_line())


func test_attr_natural_max_70_above_attr_final_max_60_refuses_the_file_naming_both() -> void:
	var harness: DataHarness = PartyData.load_files(PartyData.files({"knobs": {"attr_natural_max": 70, "attr_final_max": 60}}))

	var stops: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.STOP)

	assert_null(harness.catalog.knobs(PartySchema.KNOBS_FILE_ID))
	assert_eq(stops.size(), 1, str(harness.report.as_lines()))
	if stops.size() == 1:
		assert_eq(stops[0].file, KNOBS_PATH)
		assert_true(stops[0].key_path.contains("attr_natural_max"), stops[0].as_line())
		assert_true(stops[0].key_path.contains("attr_final_max"), stops[0].as_line())


func test_attr_natural_max_equal_to_attr_final_max_passes() -> void:
	var harness: DataHarness = PartyData.load_files(PartyData.files({"knobs": {"attr_natural_max": 60, "attr_final_max": 60}}))

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))


# ---- the first party: AC-25 data half, Edge Cases -----------------------------------------

func test_the_first_party_is_four_heroes_in_slot_order_with_calling_portrait_and_voice() -> void:
	var harness: DataHarness = PartyData.load_files(PartyData.files())

	var heroes: Array[FirstHeroDef] = _heroes(harness)

	assert_eq(heroes.size(), 4)
	if heroes.size() != 4:
		return
	var names: Array[String] = ["Aldith", "Corm", "Wenna", "Tobin"]
	var callings: Array[StringName] = [&"warden", &"hewer", &"outrider", &"scrivener"]
	for i: int in 4:
		assert_eq(heroes[i].slot, i + 1)
		assert_eq(heroes[i].name_text, names[i])
		assert_eq(typeof(heroes[i].name_text), TYPE_STRING, "a hero's name is the player's words, a String")
		assert_eq(heroes[i].calling, callings[i])
		assert_ne(heroes[i].portrait_set, &"")
		assert_ne(heroes[i].voice_set, &"")


func test_a_hero_naming_an_unknown_calling_leaves_three_and_refuses_the_file_so_boot_stops() -> void:
	var heroes: Array = PartyData.with_row(PartyData.first_party_rows(), 2, {"calling": "ranger"})

	var harness: DataHarness = PartyData.load_files(PartyData.files({"first_party": heroes}))

	var refused: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.REFUSED)
	assert_eq(refused.size(), 1, str(harness.report.as_lines()))
	if refused.size() == 1:
		assert_eq(refused[0].file, FIRST_PATH)
		assert_true(refused[0].key_path.contains("calling"), refused[0].as_line())
	assert_true(harness.report.stops_boot(), "a first party short of four stops Boot")
	var stops: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.STOP)
	assert_eq(stops.size(), 1, str(harness.report.as_lines()))
	if stops.size() == 1:
		assert_true(stops[0].key_path.contains(String(PartySchema.FIRST_PARTY_FILE_ID)), stops[0].as_line())
		assert_true(stops[0].found.contains("3"), stops[0].as_line())


func test_a_hero_whose_calling_was_refused_is_refused_too_and_boot_stops() -> void:
	var callings: Array = PartyData.with_row(PartyData.calling_rows(), 0,
			{"spread": PartyData.spread([15, 12, 9, 16, 9, 12, 12])})

	var harness: DataHarness = PartyData.load_files(PartyData.files({"callings": callings}))

	assert_eq(_heroes(harness).size(), 3)
	assert_true(harness.report.stops_boot())


func test_exactly_four_good_heroes_pass_and_a_fifth_in_slot_5_is_refused() -> void:
	var heroes: Array = PartyData.first_party_rows()
	heroes.append({"slot": 5, "name_text": "Edda", "calling": "tender", "portrait_set": "edda", "voice_set": "voice_a"})

	var harness: DataHarness = PartyData.load_files(PartyData.files({"first_party": heroes}))

	assert_eq(_heroes(harness).size(), 4)
	assert_false(harness.report.stops_boot(), str(harness.report.as_lines()))
	var refused: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.REFUSED)
	assert_eq(refused.size(), 1, str(harness.report.as_lines()))
	if refused.size() == 1:
		assert_true(refused[0].key_path.contains("slot"), refused[0].as_line())


func test_two_heroes_in_one_slot_refuse_the_second_and_boot_stops() -> void:
	var heroes: Array = PartyData.with_row(PartyData.first_party_rows(), 3, {"slot": 3})

	var harness: DataHarness = PartyData.load_files(PartyData.files({"first_party": heroes}))

	assert_eq(_heroes(harness).size(), 3)
	assert_eq(harness.entries_of(ValidationReport.Outcome.REFUSED).size(), 1, str(harness.report.as_lines()))
	assert_true(harness.report.stops_boot())


func test_a_name_longer_than_hero_name_max_refuses_the_hero_and_boot_stops() -> void:
	var heroes: Array = PartyData.with_row(PartyData.first_party_rows(), 0, {"name_text": "Aldith of Hills"})

	var harness: DataHarness = PartyData.load_files(PartyData.files({"first_party": heroes}))

	assert_eq(_heroes(harness).size(), 3)
	var refused: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.REFUSED)
	assert_eq(refused.size(), 1, str(harness.report.as_lines()))
	if refused.size() == 1:
		assert_true(refused[0].key_path.contains("name_text"), refused[0].as_line())
	assert_true(harness.report.stops_boot())


func test_a_name_of_exactly_hero_name_max_characters_passes() -> void:
	var heroes: Array = PartyData.with_row(PartyData.first_party_rows(), 0, {"name_text": "Aldith of Hill"})

	var harness: DataHarness = PartyData.load_files(PartyData.files({"first_party": heroes}))

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	assert_eq(_heroes(harness).size(), 4)


func test_the_name_limit_follows_the_hero_name_max_knob() -> void:
	var heroes: Array = PartyData.with_row(PartyData.first_party_rows(), 0, {"name_text": "Aldith of"})

	var at_8: DataHarness = PartyData.load_files(PartyData.files({"first_party": heroes, "knobs": {"hero_name_max": 8}}))
	var at_9_rows: Array = PartyData.with_row(PartyData.first_party_rows(), 0, {"name_text": "Aldith of"})
	var at_9: DataHarness = PartyData.load_files(PartyData.files({"first_party": at_9_rows, "knobs": {"hero_name_max": 9}}))

	assert_eq(_heroes(at_8).size(), 3, "9 characters over a hero_name_max of 8")
	assert_true(at_8.report.stops_boot())
	assert_eq(at_9.report.entries().size(), 0, str(at_9.report.as_lines()))


func test_a_name_is_kept_as_the_players_words_with_capitals_and_spaces() -> void:
	var heroes: Array = PartyData.with_row(PartyData.first_party_rows(), 2, {"name_text": "Wenna Ash"})

	var harness: DataHarness = PartyData.load_files(PartyData.files({"first_party": heroes}))

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	var found: Array[FirstHeroDef] = _heroes(harness)
	if found.size() == 4:
		assert_eq(found[2].name_text, "Wenna Ash")


func test_an_empty_name_refuses_the_hero() -> void:
	var heroes: Array = PartyData.with_row(PartyData.first_party_rows(), 1, {"name_text": ""})

	var harness: DataHarness = PartyData.load_files(PartyData.files({"first_party": heroes}))

	assert_eq(_heroes(harness).size(), 3)
	assert_true(harness.report.stops_boot())


# ---- the party's own stat rows ------------------------------------------------------------

func test_the_nine_stat_rows_load_clean() -> void:
	var harness: DataHarness = PartyData.load_files(PartyData.files())

	assert_eq(_entries_for_file(harness, STATS_PATH).size(), 0, str(harness.report.as_lines()))
	assert_eq(PartyData.stat_rows().size(), 9)


func test_a_stat_row_with_a_bad_tier_step_or_base_is_refused_with_one_report() -> void:
	var bad: Array = [{"tier": 4}, {"step": "tenths"}, {"base": "formula"}, {"bearer": "crowd"}]
	for changes: Dictionary in bad:
		var stats: Array = PartyData.with_row(PartyData.stat_rows(), 7, changes)

		var harness: DataHarness = PartyData.load_files(PartyData.files({"stats": stats}))

		var refused: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.REFUSED)
		assert_eq(refused.size(), 1, "%s: %s" % [changes, harness.report.as_lines()])
		if refused.size() == 1:
			assert_eq(refused[0].file, STATS_PATH)
			assert_true(refused[0].key_path.contains(String(changes.keys()[0])), refused[0].as_line())


func test_every_base_kind_of_adr_0018_decision_3_is_accepted_in_a_party_row() -> void:
	# A per_edge base names its attribute; a constant base lies within the limits (StatRows).
	var extra: Dictionary = {"per_edge": {"per_edge": 2, "attribute": "aim"}, "constant": {"base_value": 10}}
	for base: String in ["natural", "constant", "per_edge", "calling", "creature"]:
		var changes: Dictionary = {"base": base}
		changes.merge(extra.get(base, {}))
		var stats: Array = PartyData.with_row(PartyData.stat_rows(), 0, changes)

		var harness: DataHarness = PartyData.load_files(PartyData.files({"stats": stats}))

		assert_eq(_entries_for_file(harness, STATS_PATH).size(), 0, "%s: %s" % [base, harness.report.as_lines()])


func test_a_repeated_stat_name_for_the_same_bearer_is_refused() -> void:
	var stats: Array = PartyData.stat_rows()
	stats.append((stats[0] as Dictionary).duplicate())

	var harness: DataHarness = PartyData.load_files(PartyData.files({"stats": stats}))

	assert_eq(harness.entries_of(ValidationReport.Outcome.REFUSED).size(), 1, str(harness.report.as_lines()))


func test_a_stat_row_with_lowest_above_highest_is_refused() -> void:
	var stats: Array = PartyData.with_row(PartyData.stat_rows(), 8, {"lowest": 10, "highest": 5})

	var harness: DataHarness = PartyData.load_files(PartyData.files({"stats": stats}))

	var refused: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.REFUSED)
	assert_eq(refused.size(), 1, str(harness.report.as_lines()))


func test_the_nine_stat_rows_seal_as_stat_defs_in_file_order() -> void:
	var harness: DataHarness = PartyData.load_files(PartyData.files())

	var defs: Array = harness.catalog.records(PartySchema.STATS_FILE_ID)

	assert_eq(defs.size(), 9)
	var expected: Array = PartyData.stat_rows()
	for i: int in mini(defs.size(), expected.size()):
		var def: StatDef = defs[i] as StatDef
		assert_not_null(def)
		if def == null:
			continue
		assert_eq(def.stat_name, StringName(expected[i]["name"]))
		assert_eq(def.base, StringName(expected[i]["base"]))
		assert_eq(def.tier, expected[i]["tier"])
		assert_eq(def.attribute, &"", "absent attribute reads as none")
		assert_eq(def.per_edge, 0.0, "absent per_edge reads as 0")
		assert_true(def.is_sealed())


func test_a_per_edge_row_without_an_attribute_is_refused_naming_attribute() -> void:
	var stats: Array = PartyData.stat_rows()
	stats.append(PartyData.stat_row("t_edge", "hero", "per_edge", 2, {"per_edge": 2}))

	var harness: DataHarness = PartyData.load_files(PartyData.files({"stats": stats}))

	var refused: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.REFUSED)
	assert_eq(refused.size(), 1, str(harness.report.as_lines()))
	if refused.size() == 1:
		assert_true(refused[0].key_path.contains("t_edge.attribute"), refused[0].as_line())
	assert_eq(harness.catalog.records(PartySchema.STATS_FILE_ID).size(), 9)


func test_a_whole_stat_with_a_fraction_is_refused_naming_the_field() -> void:
	for field: String in ["base_value", "lowest", "highest", "per_edge"]:
		var stats: Array = PartyData.stat_rows()
		stats.append(PartyData.stat_row("t_whole", "hero", "per_edge", 2,
				{"attribute": "aim", "base_value": 1, "lowest": 1, "highest": 9, "per_edge": 2, field: 2.5}))

		var harness: DataHarness = PartyData.load_files(PartyData.files({"stats": stats}))

		var refused: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.REFUSED)
		assert_eq(refused.size(), 1, "%s: %s" % [field, harness.report.as_lines()])
		if refused.size() == 1:
			assert_true(refused[0].key_path.contains("t_whole.%s" % field), refused[0].as_line())


func test_a_hundredths_stat_may_hold_fractions() -> void:
	var stats: Array = PartyData.stat_rows()
	stats.append(PartyData.stat_row("t_speed", "party", "constant", 3,
			{"base_value": 2.25, "lowest": 0.5, "highest": 9.75, "step": "hundredths"}))

	var harness: DataHarness = PartyData.load_files(PartyData.files({"stats": stats}))

	assert_eq(_entries_for_file(harness, STATS_PATH).size(), 0, str(harness.report.as_lines()))
	assert_eq(harness.catalog.records(PartySchema.STATS_FILE_ID).size(), 10)


func test_a_constant_base_outside_its_limits_is_refused() -> void:
	for base_value: float in [0.0, 100.0]:
		var stats: Array = PartyData.stat_rows()
		stats.append(PartyData.stat_row("t_const", "party", "constant", 3,
				{"base_value": base_value, "lowest": 1, "highest": 99}))

		var harness: DataHarness = PartyData.load_files(PartyData.files({"stats": stats}))

		var refused: Array[ReportEntry] = harness.entries_of(ValidationReport.Outcome.REFUSED)
		assert_eq(refused.size(), 1, "%s: %s" % [base_value, harness.report.as_lines()])
		if refused.size() == 1:
			assert_true(refused[0].key_path.contains("t_const.base_value"), refused[0].as_line())


# ---- the schema itself --------------------------------------------------------------------

func test_the_schema_declares_four_required_files_and_has_no_faults() -> void:
	var schema: PartySchema = PartySchema.new()

	assert_eq(schema.slug, &"party")
	assert_eq(schema.files.size(), 4)
	for spec: FileSpec in schema.files:
		assert_true(spec.required, String(spec.file_id))
	assert_eq(schema.faults(), PackedStringArray())


func test_the_spread_check_takes_plain_values() -> void:
	var report: ValidationReport = ValidationReport.new()
	var sink: CheckSink = CheckSink.new(report, Log.new(RecordingLogSink.new()), "f", ValidationReport.Outcome.STOP, false)
	var row: Dictionary = {"id": &"warden", "spread": {&"brawn": 50, &"aim": 34}}

	PartySchema.refuse_spread_off_total(row, 84, sink)
	PartySchema.refuse_spread_off_total(row, 85, sink)

	assert_eq(report.entries().size(), 1, str(report.as_lines()))
