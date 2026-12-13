## Settings story 015 (TR-settings-015): every shipped `assets/data/*/*_options.json` passes the row
## spec and the slug rule, and each `from_options` under `src/` reads only ids that exist and reads
## every row of its owner (ADR-0015 Validation 15, first two clauses).
extends "res://tests/support/test_case.gd"

const _SRC: String = "res://src"
const _DATA: String = "res://assets/data"


func _load() -> Array:
	var logger: Log = Log.new(RecordingLogSink.new())
	var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), logger, false)
	var schemas: Array[Schema] = [CoreSchema.new(), FlowSchema.new(), SettingsSchema.new(),
			InputSchema.new(), KitLookSchema.new(), SoundSchema.new()]
	var report: ValidationReport = catalog.load_all(_DATA, schemas)
	return [catalog, report]


func _defs() -> Array[OptionDef]:
	var out: Array[OptionDef] = []
	out.assign((_load()[0] as DataCatalog).records(&"settings_options"))
	return out


# The global class names whose file declares `static func from_options`, found by scanning src/.
func _builders(dir_path: String, out: Array[String]) -> void:
	for sub: String in DirAccess.get_directories_at(dir_path):
		_builders(dir_path + "/" + sub, out)
	for file_name: String in DirAccess.get_files_at(dir_path):
		if not file_name.ends_with(".gd"):
			continue
		var text: String = FileAccess.get_file_as_string(dir_path + "/" + file_name)
		if not text.contains("static func from_options"):
			continue
		for line: String in text.split("\n"):
			if line.begins_with("class_name "):
				out.append(line.get_slice(" ", 1).strip_edges())


func _script_of(global_name: String) -> Script:
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		if entry["class"] == global_name:
			return load(entry["path"]) as Script
	return null


func test_every_shipped_options_file_loads_with_no_stop_refused_or_clamped_entry() -> void:
	var report: ValidationReport = _load()[1]

	assert_eq(report.count_of(ValidationReport.Outcome.STOP), 0, str(report.as_lines()))
	assert_eq(report.count_of(ValidationReport.Outcome.REFUSED), 0, str(report.as_lines()))
	assert_eq(report.count_of(ValidationReport.Outcome.CLAMPED), 0, str(report.as_lines()))


func test_every_row_key_starts_with_its_file_slug() -> void:
	var files: int = 0
	for folder: String in DirAccess.get_directories_at(_DATA):
		for file_name: String in DirAccess.get_files_at(_DATA + "/" + folder):
			if not file_name.ends_with("_options.json"):
				continue
			files += 1
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(_DATA + "/" + folder + "/" + file_name))
			for row: Dictionary in (parsed as Dictionary)["rows"]:
				var slug: String = String(row["id"]).get_slice(".", 0)
				assert_true(file_name.begins_with(slug + "_") or folder == slug,
						"%s: row %s is not %s's" % [file_name, row["id"], folder])
	assert_ge(files, 5)


func test_the_flow_pause_on_focus_loss_row_ships_on_by_default() -> void:
	var found: OptionDef = null
	for def: OptionDef in _defs():
		if def.id == &"flow.pause_on_focus_loss":
			found = def
	if not assert_not_null(found, "flow.pause_on_focus_loss does not ship"):
		return

	assert_eq(found.kind, OptionDef.Kind.FLAG)
	assert_eq(found.default_value, true)


func test_each_from_options_reads_only_ids_that_exist_and_every_row_of_its_owner() -> void:
	var names: Array[String] = []
	_builders(_SRC, names)
	assert_ge(names.size(), 2, "from_options found: %s" % str(names))
	var defs: Array[OptionDef] = _defs()
	for global_name: String in names:
		var script: Script = _script_of(global_name)
		if not assert_not_null(script, global_name):
			continue
		var view: RecordingOptionsView = RecordingOptionsView.new(defs)
		script.call(&"from_options", view)

		assert_eq(view.missing_ids, [] as Array[StringName], "%s reads ids with no row" % global_name)
		var owners: Dictionary = {}
		for id: StringName in view.read_ids:
			owners[String(id).get_slice(".", 0)] = true
		for owner: String in owners:
			for def: OptionDef in defs:
				if String(def.id).get_slice(".", 0) == owner:
					assert_true(view.read_ids.has(def.id), "%s never reads %s (file %s_options.json)" % [global_name, def.id, owner])
