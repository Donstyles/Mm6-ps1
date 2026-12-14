## Heroes and party story 001: the shipped `party_knobs.json`, `party_callings.json`,
## `party_first_party.json` and `party_stats.json` load at Boot with no report entry and hold the
## GDD's values (rules 3, 12, 22; Tuning Knobs; AC-03, AC-25 data half). Here because this folder
## is the one allowed to read `res://assets/`.
extends "res://tests/support/test_case.gd"

const PARTY_ROOT: String = "res://assets/data/party/"


func _load() -> DataCatalog:
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), Log.new(RecordingLogSink.new()), false)
	var report: ValidationReport = catalog.load_all("res://assets/data", RealSchemas.all())
	for entry: ReportEntry in report.entries():
		assert_false(entry.file.contains("party_") or entry.file.begins_with("party "), entry.as_line())
	return catalog


func test_the_shipped_knobs_hold_every_tuning_knobs_value() -> void:
	var tuning: PartyTuning = _load().knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning

	assert_not_null(tuning)
	if tuning == null:
		return
	var expected: Dictionary = PartyData.knobs()
	for knob: String in expected:
		assert_eq(tuning.get(knob), expected[knob], knob)


func test_the_shipped_callings_are_rule_3s_six_with_spreads_of_84() -> void:
	var callings: Array[CallingDef] = []
	callings.assign(_load().records(PartySchema.CALLINGS_FILE_ID))
	var expected: Array = PartyData.calling_rows()

	assert_eq(callings.size(), 6)
	if callings.size() != 6:
		return
	for i: int in 6:
		var row: Dictionary = expected[i]
		assert_eq(callings[i].id, StringName(row["id"]))
		assert_eq(callings[i].base_health, row["base_health"], row["id"])
		assert_eq(callings[i].health_per_grit, row["health_per_grit"], row["id"])
		assert_eq(callings[i].casting, StringName(row["casting"]), row["id"])
		assert_eq(callings[i].base_mana, row["base_mana"], row["id"])
		assert_eq(callings[i].mana_per_point, row["mana_per_point"], row["id"])
		assert_eq(callings[i].default_hero_name, row["default_hero_name"], row["id"])
		var total: int = 0
		for attribute: StringName in PartyData.ATTRIBUTES:
			assert_eq(callings[i].spread[attribute], row["spread"][String(attribute)], "%s %s" % [row["id"], attribute])
			total += callings[i].spread[attribute]
		assert_eq(total, 84, row["id"])


func test_the_shipped_first_party_is_aldith_corm_wenna_and_tobin() -> void:
	var heroes: Array[FirstHeroDef] = []
	heroes.assign(_load().records(PartySchema.FIRST_PARTY_FILE_ID))

	assert_eq(heroes.size(), 4)
	if heroes.size() != 4:
		return
	var names: Array[String] = ["Aldith", "Corm", "Wenna", "Tobin"]
	var callings: Array[StringName] = [&"warden", &"hewer", &"outrider", &"scrivener"]
	for i: int in 4:
		assert_eq(heroes[i].slot, i + 1)
		assert_eq(heroes[i].name_text, names[i])
		assert_eq(heroes[i].calling, callings[i])
		assert_ne(heroes[i].portrait_set, &"")
		assert_ne(heroes[i].voice_set, &"")


func test_the_shipped_stats_file_holds_the_nine_rows_of_rule_12() -> void:
	_load()
	var source: ResDataSource = ResDataSource.new()
	var parsed: Variant = JSON.parse_string(source.read_text(PARTY_ROOT + "party_stats.json"))

	assert_eq(typeof(parsed), TYPE_DICTIONARY)
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var rows: Array = (parsed as Dictionary)["rows"]
	assert_eq(rows.size(), 9)
	var expected: Array = PartyData.stat_rows()
	for i: int in mini(rows.size(), expected.size()):
		for field: String in expected[i]:
			var want: Variant = expected[i][field]
			var got: Variant = rows[i].get(field)
			if typeof(want) == TYPE_INT:
				assert_eq(typeof(got), TYPE_FLOAT, "row %d %s is a number" % [i + 1, field])
				assert_eq(float(got) if typeof(got) == TYPE_FLOAT else NAN, float(want), "row %d %s" % [i + 1, field])
			else:
				assert_eq(str(got), str(want), "row %d %s" % [i + 1, field])


# ---- story 004: the shipped stat rows as StatDef, registered ----------------------------------

func test_the_shipped_stat_files_register_clean_and_party_walk_speed_is_5() -> void:
	# Arrange: the shipped party and movement stats, sealed as the game seals them (AC-14, story 004).
	var catalog: DataCatalog = _load()
	var sink: RecordingLogSink = RecordingLogSink.new()
	var logger: Log = Log.new(sink)
	var callings: Array[CallingDef] = []
	callings.assign(catalog.records(PartySchema.CALLINGS_FILE_ID))
	var heroes: Array[FirstHeroDef] = []
	heroes.assign(catalog.records(PartySchema.FIRST_PARTY_FILE_ID))
	var party: HeroesAndParty = HeroesAndParty.new(callings, heroes,
			catalog.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning,
			Deferrer.new(PartyData.DEFERRED_CALLS_MAX, logger), logger)
	var party_rows: Array[StatDef] = []
	party_rows.assign(catalog.records(PartySchema.STATS_FILE_ID))
	var movement_rows: Array[StatDef] = []
	movement_rows.assign(catalog.records(MovementSchema.STATS_FILE_ID))
	# Act
	party.register_stats(party_rows)
	party.register_stats(movement_rows)
	party.close_catalogue()
	# Assert
	assert_eq(sink.fault_count(), 0, str(sink.entries))
	assert_eq(party.catalogue_size(), 10)
	assert_almost_eq(party.stat_value(BearerId.party(), MovementSchema.WALK_SPEED), 5.0, 0.0000001)
	var values: MovementStatValues = MovementStatValues.new(movement_rows, logger)
	assert_almost_eq(values.base_of(MovementSchema.WALK_SPEED), 5.0, 0.0000001)
