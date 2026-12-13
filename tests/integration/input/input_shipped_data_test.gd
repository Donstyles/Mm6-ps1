## Input story 003 (TR-input-004, AC-04): the shipped input files load clean and give every action
## exactly its default inputs (GDD rules 4 and 5).
extends "res://tests/support/test_case.gd"


func _load() -> Array:
	var logger: Log = Log.new(RecordingLogSink.new())
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), logger, false)
	var schemas: Array[Schema] = [CoreSchema.new(), SettingsSchema.new(), InputSchema.new()]
	var report: ValidationReport = catalog.load_all("res://assets/data", schemas)
	return [catalog, report]


func _texts(codes: Array[int]) -> Array:
	var texts: Array = []
	for code: int in codes:
		texts.append(InputCode.to_text(code))
	return texts


func test_the_shipped_files_load_with_no_stop_refused_or_clamped_entry() -> void:
	var report: ValidationReport = _load()[1]

	assert_eq(report.count_of(ValidationReport.Outcome.STOP), 0, str(report.as_lines()))
	assert_eq(report.count_of(ValidationReport.Outcome.REFUSED), 0, str(report.as_lines()))
	assert_eq(report.count_of(ValidationReport.Outcome.CLAMPED), 0, str(report.as_lines()))


func test_each_action_has_its_contexts_and_exactly_its_default_inputs() -> void:
	var catalog: DataCatalog = _load()[0]
	var defs: Array[ActionDef] = []
	defs.assign(catalog.records(&"input_actions"))
	var by_id: Dictionary = {}
	for def: ActionDef in defs:
		by_id[def.id] = def

	assert_eq(defs.size(), DefaultBindingsExpected.ROWS.size())
	for expected: Array in DefaultBindingsExpected.ROWS:
		var def: ActionDef = by_id.get(expected[0])
		if not assert_not_null(def, "action %s" % expected[0]):
			continue
		var context_texts: Array = []
		for context: StringName in def.contexts:
			context_texts.append(String(context))
		assert_eq(context_texts, expected[1], "%s contexts" % expected[0])
		assert_eq(_texts(def.keys_1), expected[2], "%s keys_1" % expected[0])
		assert_eq(_texts(def.keys_2), expected[3], "%s keys_2" % expected[0])
		assert_eq(_texts(def.pad_1), expected[4], "%s pad_1" % expected[0])
		assert_eq(_texts(def.pad_2), expected[5], "%s pad_2" % expected[0])
		assert_eq(_texts(def.reserved_keys), expected[6], "%s reserved_keys" % expected[0])
		assert_eq(_texts(def.reserved_pad), expected[7], "%s reserved_pad" % expected[0])
		assert_eq([def.essential_keys, def.essential_pad], expected[8], "%s essential" % expected[0])


func test_the_actions_file_names_exactly_the_actions_the_code_names() -> void:
	var catalog: DataCatalog = _load()[0]
	var ids: Array[StringName] = []
	for def: ActionDef in catalog.records(&"input_actions"):
		ids.append(def.id)

	assert_eq(ids, InputSchema.CODE_ACTIONS)


func test_the_input_options_rows_join_settings_options() -> void:
	var catalog: DataCatalog = _load()[0]
	var ids: Array[StringName] = []
	for def: OptionDef in catalog.records(&"settings_options"):
		ids.append(def.id)

	assert_true(ids.has(&"input.dz_inner_left"))
	assert_true(ids.has(&"input.toggles"))
	assert_true(ids.has(&"settings.vsync"))
