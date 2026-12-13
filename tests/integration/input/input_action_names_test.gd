## Every shipped action's `name_key` resolves in English (GDD rule 19; no dangling text key).
extends "res://tests/support/test_case.gd"


func test_every_action_name_key_has_english_words() -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), logger, false)
	var schemas: Array[Schema] = [CoreSchema.new(), SettingsSchema.new(), InputSchema.new()]
	catalog.load_all("res://assets/data", schemas)
	var text: Text = Text.new(ResDataSource.new(), logger)
	text.load_language(&"en", ValidationReport.new())

	var defs: Array = catalog.records(&"input_actions")

	assert_eq(defs.size(), InputSchema.CODE_ACTIONS.size())
	for def: ActionDef in defs:
		assert_true(text.has_words(def.name_key), "name key %s" % def.name_key)
		assert_ne(text.line(def.name_key), "[%s]" % def.name_key, "line %s" % def.name_key)
