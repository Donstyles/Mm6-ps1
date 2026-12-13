## Settings (system 28): the player's option values, read once at Boot stage 4 and changed by the
## options screens (ADR-0015). Only set values are kept, so a chosen value differs from a default.
## A read tries each file, then its `.bak` and `.bak.old`, migrates an older one and never reads a
## newer one; writing waits for ADR-0003.
class_name Settings
extends OptionsEditor

const _TAG: StringName = &"settings"
const _OPTIONS_FILE: String = "settings.json"
const _BINDINGS_FILE: String = "bindings.json"
const _COPY_SUFFIXES: Array[String] = [".bak", ".bak.old"]

var _defs: Dictionary = {}  # StringName -> OptionDef
var _order: Array[OptionDef] = []
var _knobs: SettingsKnobs
var _catalog: DataCatalog
var _disk: SettingsDisk
var _display: DisplayHost
var _migrations: SettingsMigrations
var _bindings_spec: FileSpec
var _logger: Log
var _reader: OptionsReader
var _values: Dictionary = {}  # StringName -> converted value
var _binding_rows: Array[Dictionary] = []
var _loaded: bool = false
var _bindings_source: BindingsSource
var _changed: Dictionary = {}  # owner slug -> true, until the next step
var _applied_mode: StringName = &""
var _applied_vsync: Variant = null


## Builds Settings over the option rows and its collaborators (Boot stage 4).
func _init(defs: Array[OptionDef], knobs: SettingsKnobs, catalog: DataCatalog, disk: SettingsDisk,
		display: DisplayHost, migrations: SettingsMigrations, bindings_spec: FileSpec, logger: Log) -> void:
	for def: OptionDef in defs:
		_defs[def.id] = def
		_order.append(def)
	_knobs = knobs
	_catalog = catalog
	_disk = disk
	_display = display
	_migrations = migrations
	_bindings_spec = bindings_spec
	_logger = logger
	_reader = OptionsReader.new(defs)


## Once, at stage 4: reads the files and applies the engine options. Never writes. A second call
## is a fault.
func load_files() -> SettingsRead:
	var read: SettingsRead = SettingsRead.new()
	if _loaded:
		_logger.fault(_TAG, "Settings.load_files called twice")
		return read
	_loaded = true
	_read_options_file(read)
	_read_bindings_file(read)
	_apply_engine_options()
	return read


## The checked bindings rows, for the input system at stage 6.
func saved_binding_rows() -> Array[Dictionary]:
	return _binding_rows.duplicate()


## Once, at stage 6: takes App's adapter over `InputSystem.saved_bindings`, asked when the file is
## written. A second call is a fault.
func bind_bindings(source: BindingsSource) -> void:
	if _bindings_source != null:
		_logger.fault(_TAG, "Settings.bind_bindings called twice")
		return
	_bindings_source = source


## Step, f2_input, after the kit's step: engine options, then `options_changed`.
func step_settings(_clocks: ClockView) -> void:
	if _changed.is_empty():
		return
	var owners: Array = _changed.keys()
	_changed.clear()
	owners.sort_custom(_slug_before)
	if owners.has(&"settings"):
		_apply_engine_options()
	for owner: StringName in owners:
		options_changed.emit(owner)


func _slug_before(a: StringName, b: StringName) -> bool:
	return String(a) < String(b)


func option(option_name: StringName) -> Variant:
	if not _defs.has(option_name):
		_logger.fault(_TAG, "option(%s): no such option" % option_name)
		return null
	if _values.has(option_name):
		return _values[option_name]
	return (_defs[option_name] as OptionDef).default_value


func option_is_set(option_name: StringName) -> bool:
	return _values.has(option_name)


func option_whole(option_name: StringName) -> int:
	return _typed(option_name, OptionDef.Kind.WHOLE, 0)


func option_number(option_name: StringName) -> float:
	return _typed(option_name, OptionDef.Kind.NUMBER, 0.0)


func option_flag(option_name: StringName) -> bool:
	return _typed(option_name, OptionDef.Kind.FLAG, false)


func option_word(option_name: StringName) -> StringName:
	return _typed(option_name, OptionDef.Kind.WORD, &"")


func option_idents(option_name: StringName, out: Array[StringName]) -> void:
	out.clear()
	var held: Variant = _typed(option_name, OptionDef.Kind.IDENTS, null)
	if held != null:
		out.append_array(held)


func set_option(option_name: StringName, value: Variant) -> bool:
	var scratch: ValidationReport = ValidationReport.new()
	var checked: Variant = _reader.check_value(option_name, value, scratch)
	if checked == null:
		_logger.warn(_TAG, "set_option(%s) refused: %s" % [option_name, "; ".join(scratch.as_lines())])
		return false
	_values[option_name] = checked
	_mark_changed(option_name)
	return true


func reset_option(option_name: StringName) -> void:
	if _values.erase(option_name):
		_mark_changed(option_name)


func reset_owner(owner_slug: StringName) -> void:
	for def: OptionDef in _order:
		if def.owner_slug == owner_slug and _values.erase(def.id):
			_changed[owner_slug] = true


func reset_all() -> void:
	for def: OptionDef in _order:
		if _values.has(def.id):
			_changed[def.owner_slug] = true
	_values.clear()


func option_def(option_name: StringName) -> OptionDef:
	return _defs.get(option_name)


func option_names(owner_slug: StringName, out: Array[StringName]) -> void:
	out.clear()
	for def: OptionDef in _order:
		if def.owner_slug == owner_slug:
			out.append(def.id)


func _typed(option_name: StringName, kind: OptionDef.Kind, zero: Variant) -> Variant:
	var def: OptionDef = _defs.get(option_name)
	if def == null:
		_logger.fault(_TAG, "option(%s): no such option" % option_name)
		return zero
	if def.kind != kind:
		_logger.fault(_TAG, "option(%s) read as the wrong kind" % option_name)
		return zero
	return option(option_name)


# Reads settings.json, then its copies, by ADR-0015 Decision 4's table.
func _read_options_file(read: SettingsRead) -> void:
	var found: Dictionary = _resolve(_OPTIONS_FILE, _try_options, read)
	read.options_from = found["source"]
	read.told_options = found["told"]
	if found["result"] != null:
		_values = found["result"]


# Reads bindings.json, then its copies, by the same table.
func _read_bindings_file(read: SettingsRead) -> void:
	var found: Dictionary = _resolve(_BINDINGS_FILE, _try_bindings, read)
	read.bindings_from = found["source"]
	read.told_bindings = found["told"]
	if found["result"] != null:
		var rows: Array[Dictionary] = []
		rows.assign(found["result"])
		_binding_rows = rows


# Tries the main file, `.bak`, then `.bak.old` with `loader(file_name, report)`, which returns the
# checked content or null when that file is not good. Returns {"source", "result", "told"}. Never
# writes. Told: defaults stand and some file existed that was not good.
func _resolve(file_name: String, loader: Callable, read: SettingsRead) -> Dictionary:
	var candidates: Array[String] = [file_name]
	for suffix: String in _COPY_SUFFIXES:
		candidates.append(file_name + suffix)
	var some_bad: bool = false
	for index: int in candidates.size():
		if not _disk.exists(candidates[index]):
			continue
		var result: Variant = loader.call(candidates[index], read.report)
		if result == null:
			some_bad = true
			continue
		if index > 0:
			_logger.warn(_TAG, "user://%s could not be used; read user://%s instead" % [file_name, candidates[index]])
		return {"source": index, "result": result, "told": false}
	if some_bad:
		_logger.warn(_TAG, "user://%s and its copies could not be used; defaults stand" % file_name)
	return {"source": SettingsRead.Source.DEFAULTS, "result": null, "told": some_bad}


# One options file: its values, or null when unreadable, damaged, newer or its migration fails.
func _try_options(file_name: String, report: ValidationReport) -> Variant:
	var out: PackedStringArray = PackedStringArray()
	if _disk.read_text(file_name, out) != OK:
		return null
	var path: String = "user://" + file_name
	var parsed: Variant = OptionsReader.parse_text(out[0], path, false, report)
	var version: int = OptionsReader.schema_of(parsed)
	var state: OptionsReader.FileState = OptionsReader.state_of(parsed, _migrations.options_version())
	if state != OptionsReader.FileState.GOOD:
		report.add_entry(ValidationReport.Outcome.REFUSED, path, "schema",
			"a version up to %d" % _migrations.options_version(), "version %d" % version, "file not read")
		return null
	if version < _migrations.options_version():
		parsed = _migrations.migrate_options(parsed, version)
		if parsed == null:
			_logger.fault(_TAG, "user://%s: a migration step from version %d failed" % [file_name, version])
			return null
	var values: Dictionary = {}
	if not _reader.read_options(parsed, values, report):
		return null
	return values


# One bindings file: {"rows": ...}, or null when unreadable, damaged, newer or its migration fails.
func _try_bindings(file_name: String, report: ValidationReport) -> Variant:
	var out: PackedStringArray = PackedStringArray()
	if _disk.read_text(file_name, out) != OK:
		return null
	var path: String = "user://" + file_name
	var text: String = out[0]
	var parsed: Variant = OptionsReader.parse_text(text, path, true, ValidationReport.new())
	var version: int = OptionsReader.schema_of(parsed)
	var state: OptionsReader.FileState = OptionsReader.state_of(parsed, _migrations.bindings_version())
	if state == OptionsReader.FileState.GOOD and version < _migrations.bindings_version():
		parsed = _migrations.migrate_bindings(parsed, version)
		if parsed == null:
			_logger.fault(_TAG, "user://%s: a migration step from version %d failed" % [file_name, version])
			return null
		text = JSON.stringify(parsed)
	var checked: Variant = _catalog.check_text(_bindings_spec, path, text, report)
	if state != OptionsReader.FileState.GOOD or checked == null:
		return null
	return (checked as Dictionary)["rows"]


func _apply_engine_options() -> void:
	if _defs.has(&"settings.window_mode"):
		var mode: StringName = option_word(&"settings.window_mode")
		if mode != _applied_mode:
			_applied_mode = mode
			_display.set_window_mode(mode)
	if _defs.has(&"settings.vsync"):
		var vsync: bool = option_flag(&"settings.vsync")
		if _applied_vsync == null or vsync != _applied_vsync:
			_applied_vsync = vsync
			_display.set_vsync(vsync)


func _mark_changed(option_name: StringName) -> void:
	_changed[(_defs[option_name] as OptionDef).owner_slug] = true
