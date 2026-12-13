## Story 016: every shipped data and text file loads clean, every data-named key has English
## words and every English entry a note (ADR-0007 Decision 12, Validation 14).
##
## The only test folder allowed to read `res://assets/`. It loads with every `Schema` found under
## `src/`, so it covers each module's files as they land, without edits.
extends "res://tests/support/test_case.gd"

const DATA_ROOT: String = "res://assets/data"
const ENGLISH_ROOT: String = "res://assets/text/en"


func _load() -> Array:
	var logger: Log = Log.new(RecordingLogSink.new())
	var source: ResDataSource = ResDataSource.new()
	var catalog: DataCatalog = DataCatalog.new(source, logger, false)
	var schemas: Array[Schema] = RealSchemas.all()
	var report: ValidationReport = catalog.load_all(DATA_ROOT, schemas)
	var text: Text = Text.new(source, logger)
	text.load_language(&"en", report)
	return [catalog, text, report]


func test_shipped_data_has_no_stop_refused_or_clamped_entry() -> void:
	var report: ValidationReport = _load()[2]

	for outcome: ValidationReport.Outcome in [ValidationReport.Outcome.STOP, ValidationReport.Outcome.REFUSED, ValidationReport.Outcome.CLAMPED]:
		for entry: ReportEntry in report.entries():
			if entry.outcome == outcome:
				assert_true(false, entry.as_line())
	assert_eq(report.count_of(ValidationReport.Outcome.STOP), 0)
	assert_eq(report.count_of(ValidationReport.Outcome.REFUSED), 0)
	assert_eq(report.count_of(ValidationReport.Outcome.CLAMPED), 0)


func test_shipped_text_loads_with_no_report_entry() -> void:
	var made: Array = _load()
	var report: ValidationReport = made[2]

	for entry: ReportEntry in report.entries():
		if entry.file.begins_with(Text.TEXT_ROOT):
			assert_true(false, entry.as_line())


func test_every_key_named_by_data_has_english_words() -> void:
	var made: Array = _load()
	var catalog: DataCatalog = made[0]
	var text: Text = made[1]
	var check: ValidationReport = ValidationReport.new()

	text.check_keys(catalog.named_text_keys(), check)

	for entry: ReportEntry in check.entries():
		assert_true(false, entry.as_line())
	assert_eq(check.entries().size(), 0)


func test_every_english_entry_has_a_note() -> void:
	var source: ResDataSource = ResDataSource.new()
	var paths: PackedStringArray = source.list_json(ENGLISH_ROOT)

	assert_ge(paths.size(), 1, "English text files are shipped")
	for path: String in paths:
		var parsed: Variant = JSON.parse_string(source.read_text(path))
		if typeof(parsed) != TYPE_DICTIONARY:
			assert_true(false, "%s: not an object" % path)
			continue
		var entries: Dictionary = (parsed as Dictionary).get("entries", {})
		for key: Variant in entries:
			var entry: Variant = entries[key]
			var note: String = ""
			if typeof(entry) == TYPE_DICTIONARY:
				note = String((entry as Dictionary).get("note", "")).strip_edges()
			assert_ne(note, "", "%s: key %s has no note" % [path, key])
