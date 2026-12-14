## Reads every data file once at Boot, checks it against the schemas and hands out sealed typed
## records (ADR-0007 Decisions 2 to 7). Play code never sees the catalog or a dictionary: App
## hands each module its records. `load_all` runs once; then the catalog is closed.
class_name DataCatalog
extends RefCounted

# Why a file or row is treated as it is: see ADR-0007 Decision 5.
const _IDENT_PATTERN: String = "\\A[a-z][a-z0-9_]{0,31}\\z"
const _DOTTED_PATTERN: String = "\\A[a-z][a-z0-9_]*(\\.[a-z][a-z0-9_]*)*\\z"
const _TEXT_KEY_PATTERN: String = "\\A[a-z0-9_]+(\\.[a-z0-9_]+){1,4}\\z"
const _TEXT_KEY_MAX: int = 64
const _TAG: StringName = &"data"


# One file a schema declares, with what was read from it.
class _Loaded:
	extends RefCounted
	var spec: FileSpec
	var path: String
	## True when the file was read and passed the file-level checks.
	var usable: bool = false
	## True when a file that is not usable is read as absent (knobs: defaults; table: empty).
	var absent_ok: bool = false
	## True once a knobs field refused the file.
	var dead: bool = false
	## True once the file was refused whole (at read, by a check, or by a `whole_file()` row fault).
	var refused: bool = false
	var knobs: Dictionary = {}
	var rows: Array = []
	## The checked, converted knob values.
	var values: Dictionary = {}


# A row that passed every check, with where it came from.
class _Row:
	extends RefCounted
	var file: String
	var number: int
	var values: Dictionary


# A note a conversion raises: a held or reported value, or an unknown key.
class _Note:
	extends RefCounted
	var outcome: ValidationReport.Outcome
	var key_path: String
	var expected: String
	var found: String
	var consequence: String


# The result of converting one value.
class _Conv:
	extends RefCounted
	var ok: bool = true
	var value: Variant = null
	var key_path: String = ""
	var expected: String = ""
	var found: String = ""
	var notes: Array[_Note] = []


var _source: DataSource
var _logger: Log
var _ship_build: bool
var _ident_re: RegEx = RegEx.create_from_string(_IDENT_PATTERN)
var _dotted_re: RegEx = RegEx.create_from_string(_DOTTED_PATTERN)
var _text_key_re: RegEx = RegEx.create_from_string(_TEXT_KEY_PATTERN)

var _report: ValidationReport
var _loading: bool = false
var _closed: bool = false
# Work state, dropped at close.
var _loaded: Array[_Loaded] = []
var _knob_files: Dictionary = {}  # file id -> _Loaded
var _tables: Dictionary = {}  # table id -> Array[_Row]
var _table_specs: Dictionary = {}  # table id -> FileSpec
var _text_keys: Array[StringName] = []
# Results.
var _knob_records: Dictionary = {}
var _table_records: Dictionary = {}


## Builds a catalog over `source`. `ship_build` true skips REPORT checks; App passes
## `not OS.is_debug_build()`.
func _init(source: DataSource, logger: Log, ship_build: bool) -> void:
	_source = source
	_logger = logger
	_ship_build = ship_build


## Reads, checks and closes. Once only: a second call is a fault and returns an empty report.
func load_all(root: String, schemas: Array[Schema]) -> ValidationReport:
	if _loading or _closed:
		_logger.fault(_TAG, "DataCatalog.load_all called twice")
		return ValidationReport.new()
	_loading = true
	_report = ValidationReport.new()
	_claim_files(root, schemas)
	_report_unclaimed(root)
	for loaded: _Loaded in _loaded:
		_read_file(loaded)
	_check_knobs()
	_check_tables()
	_resolve_refs()
	_run_across(schemas)
	_build_records()
	_close()
	return _report


## Returns the table's records: a read-only `Array` typed with the record's script and its native
## base (`RefCounted` or `Resource`). Assign it to an `Array[T]`; never convert it.
##
## Example: `var classes: Array[NavClass] = catalog.records(&"world_nav_classes")`.
func records(table_id: StringName) -> Array:
	if not _table_records.has(table_id):
		_logger.fault(_TAG, "records(%s): no such table" % table_id)
		return []
	return _table_records[table_id]


## Returns the knobs file's sealed record, cast by App with `as`; null and a fault when absent.
func knobs(file_id: StringName) -> RefCounted:
	if not _knob_records.has(file_id):
		_logger.fault(_TAG, "knobs(%s): no such knobs file" % file_id)
		return null
	return _knob_records[file_id]


## Returns every text key the data names, in the order found.
func named_text_keys() -> Array[StringName]:
	return _text_keys.duplicate()


## Returns true once `load_all` has finished.
func is_closed() -> bool:
	return _closed


## Returns true while parsed dictionaries or rows are still held; false once the catalog closed.
func holds_parsed_data() -> bool:
	return not (_loaded.is_empty() and _tables.is_empty() and _knob_files.is_empty())


## Checks `text` against the file-level rules of `spec` (parse, repeated key, version, shape)
## and returns the parsed Dictionary, or null when refused. Migrates nothing. For a table file
## each row is also checked by the spec's row rules: a refused row is one `REFUSED` entry in
## `report` and is left out, and `"rows"` holds the converted rows that passed. The catalog's own
## text keys and report are untouched.
func check_text(spec: FileSpec, path: String, text: String, report: ValidationReport) -> Variant:
	var loaded: _Loaded = _Loaded.new()
	loaded.spec = spec
	loaded.path = path
	var saved: ValidationReport = _report
	_report = report
	_read_text(loaded, text)
	if loaded.usable and spec.shape == FileSpec.Shape.TABLE:
		var kept_keys: Array[StringName] = _text_keys.duplicate()
		var accepted: Array = []
		_check_rows(loaded, loaded, accepted, {})
		_text_keys = kept_keys
		var checked: Array = []
		for row: _Row in accepted:
			checked.append(row.values)
		loaded.rows = checked
	_report = saved
	if not loaded.usable:
		return null
	return loaded.knobs if spec.shape == FileSpec.Shape.KNOBS else {"rows": loaded.rows}


# ---- step 1: list, read, parse, scan ------------------------------------------------------

func _claim_files(root: String, schemas: Array[Schema]) -> void:
	var claimed: Dictionary = {}
	for schema: Schema in schemas:
		for spec: FileSpec in schema.files:
			var loaded: _Loaded = _Loaded.new()
			loaded.spec = spec
			loaded.path = spec.path_under(root)
			if claimed.has(loaded.path):
				_add(ValidationReport.Outcome.STOP, loaded.path, "(file)", "one schema claiming the file", "claimed twice", "boot stops")
				continue
			claimed[loaded.path] = true
			_loaded.append(loaded)
			if spec.shape == FileSpec.Shape.KNOBS:
				_knob_files[spec.file_id] = loaded
			elif spec.shape == FileSpec.Shape.TABLE:
				_table_specs[spec.file_id] = spec
				_tables[spec.file_id] = []
	for loaded: _Loaded in _loaded:
		if loaded.spec.shape == FileSpec.Shape.EXTRA_ROWS and not _table_specs.has(loaded.spec.into_table):
			_add(ValidationReport.Outcome.STOP, loaded.path, "(file)", "rows for a declared table", "no table %s" % loaded.spec.into_table, "boot stops")
			loaded.dead = true
	_claimed_paths = claimed


var _claimed_paths: Dictionary = {}


func _report_unclaimed(root: String) -> void:
	for path: String in _source.list_json(root):
		if not _claimed_paths.has(path):
			_add(ValidationReport.Outcome.WARNING, path, "(file)", "a file a schema declares", "no schema claims it", "ignored")


func _read_file(loaded: _Loaded) -> void:
	if loaded.dead:
		return
	if not _source.has_file(loaded.path):
		if loaded.spec.required:
			_add(ValidationReport.Outcome.STOP, loaded.path, "(file)", "the file present", "missing", "boot stops")
		else:
			_add(ValidationReport.Outcome.WARNING, loaded.path, "(file)", "the optional file", "missing", "read as absent")
			loaded.absent_ok = true
		return
	_read_text(loaded, _source.read_text(loaded.path))


func _read_text(loaded: _Loaded, text: String) -> void:
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		_refuse_file(loaded, "line %d" % (json.get_error_line() + 1), "valid JSON", "not valid JSON: %s" % json.get_error_message())
		return
	var scan: Array[Dictionary] = JsonScan.problems(text)
	for problem: Dictionary in scan:
		if problem["what"] == &"repeated_key":
			_refuse_file(loaded, "line %d" % problem["line"], "each key once", "key \"%s\" repeated" % problem["key"])
			return
	for problem: Dictionary in scan:
		_add(ValidationReport.Outcome.WARNING, loaded.path, "line %d" % problem["line"], "no trailing comma", "a trailing comma", "ignored")
	if typeof(json.data) != TYPE_DICTIONARY:
		_refuse_file(loaded, "(top level)", "an object", _show(json.data))
		return
	var data: Dictionary = json.data
	var version: Variant = data.get("schema")
	if not _is_whole(version) or int(version) != loaded.spec.version:
		_refuse_file(loaded, "schema", "version %d" % loaded.spec.version, _show(version))
		return
	var body_key: String = "knobs" if loaded.spec.shape == FileSpec.Shape.KNOBS else "rows"
	var want_type: int = TYPE_DICTIONARY if body_key == "knobs" else TYPE_ARRAY
	if typeof(data.get(body_key)) != want_type:
		_refuse_file(loaded, body_key, "an object" if body_key == "knobs" else "an array", _show(data.get(body_key)))
		return
	for key: Variant in data:
		if str(key) != "schema" and str(key) != body_key:
			_warn_unknown(loaded.path, "", str(key), PackedStringArray(["schema", body_key]))
	loaded.usable = true
	if body_key == "knobs":
		loaded.knobs = data["knobs"]
	else:
		loaded.rows = data["rows"]


# A file-level refusal: STOP for a required file; an optional one is read as absent.
func _refuse_file(loaded: _Loaded, key_path: String, expected: String, found: String) -> void:
	loaded.refused = true
	if loaded.spec.required:
		_add(ValidationReport.Outcome.STOP, loaded.path, key_path, expected, found, "boot stops")
	else:
		_add(ValidationReport.Outcome.REFUSED, loaded.path, key_path, expected, found, "file read as absent")
		loaded.absent_ok = true


func _warn_unknown(file: String, prefix: String, key: String, known: PackedStringArray) -> void:
	var nearest: String = _nearest(key, known)
	var hint: String = "a known key (nearest: %s)" % nearest if nearest != "" else "a known key"
	_add(ValidationReport.Outcome.WARNING, file, prefix + key, hint, "unknown key \"%s\"" % key, "ignored")


func _nearest(key: String, known: PackedStringArray) -> String:
	var best: String = ""
	var best_distance: int = 1 << 30
	for candidate: String in known:
		var distance: int = _distance(key, candidate)
		if distance < best_distance:
			best_distance = distance
			best = candidate
	return best


func _distance(a: String, b: String) -> int:
	var previous: Array[int] = []
	for j: int in b.length() + 1:
		previous.append(j)
	for i: int in a.length():
		var current: Array[int] = [i + 1]
		for j: int in b.length():
			var cost: int = 0 if a[i] == b[j] else 1
			current.append(mini(mini(current[j] + 1, previous[j + 1] + 1), previous[j] + cost))
		previous = current
	return previous[b.length()]


# ---- step 2: knobs -----------------------------------------------------------------------

func _check_knobs() -> void:
	var units: Dictionary = {}  # "file|key" -> [_Loaded, FieldSpec]
	var declared: Array[String] = []
	for loaded: _Loaded in _loaded:
		if loaded.spec.shape != FileSpec.Shape.KNOBS or loaded.dead:
			continue
		if not loaded.usable and not loaded.absent_ok:
			continue
		for field: FieldSpec in loaded.spec.rows.fields:
			var id: String = "%s|%s" % [loaded.spec.file_id, field.key]
			units[id] = [loaded, field]
			declared.append(id)
		if loaded.usable:
			for key: Variant in loaded.knobs:
				if loaded.spec.rows.field_named(StringName(str(key))) == null:
					_warn_unknown(loaded.path, "knobs.", str(key), _field_names(loaded.spec.rows))
	var order: Array[String] = []
	var visiting: Dictionary = {}
	for id: String in declared:
		_visit_unit(id, units, order, visiting)
	for id: String in order:
		var loaded: _Loaded = units[id][0]
		var field: FieldSpec = units[id][1]
		if not loaded.dead:
			_check_knob(loaded, field)
	for loaded: _Loaded in _loaded:
		if loaded.spec.shape == FileSpec.Shape.KNOBS and not loaded.dead and (loaded.usable or loaded.absent_ok):
			_check_knobs_rows(loaded)
		if loaded.dead and loaded.spec.shape == FileSpec.Shape.KNOBS and not loaded.spec.required:
			_apply_defaults(loaded)


func _field_names(spec: RowSpec) -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	for field: FieldSpec in spec.fields:
		names.append(String(field.key))
	return names


func _visit_unit(id: String, units: Dictionary, order: Array[String], visiting: Dictionary) -> void:
	if visiting.has(id):
		return
	visiting[id] = true
	var field: FieldSpec = units[id][1]
	for dep: String in [
		"%s|%s" % [field.lo_file, field.lo_knob],
		"%s|%s" % [field.hi_file, field.hi_knob],
		"%s|%s" % [field.default_file, field.default_knob],
	]:
		if units.has(dep):
			_visit_unit(dep, units, order, visiting)
	order.append(id)


func _check_knob(loaded: _Loaded, field: FieldSpec) -> void:
	var path: String = "knobs.%s" % field.key
	var present: bool = loaded.usable and loaded.knobs.has(field.key)
	if field.is_nullable and (not present or loaded.knobs[field.key] == null):
		_store_unset(loaded.values, field)
		return
	if not present:
		var fallback: Dictionary = _default_for(field)
		if fallback["ok"]:
			loaded.values[field.key] = fallback["value"]
		elif loaded.usable:
			_knob_refusal(loaded, path, "a value", "missing")
		else:
			_knob_refusal(loaded, path, "a default", "none declared")
		return
	var conv: _Conv = _convert(field, loaded.knobs[field.key], path)
	if conv.ok:
		loaded.values[field.key] = conv.value
		if field.is_nullable:
			loaded.values[String(field.key) + "_set"] = true
		_emit_notes(loaded.path, conv)
		return
	var fallback_value: Dictionary = _default_for(field)
	if fallback_value["ok"]:
		loaded.values[field.key] = fallback_value["value"]
		_add(ValidationReport.Outcome.REFUSED, loaded.path, conv.key_path, conv.expected, conv.found, "default %s stands" % _show(fallback_value["value"]))
	else:
		_knob_refusal(loaded, conv.key_path, conv.expected, conv.found)


func _knob_refusal(loaded: _Loaded, key_path: String, expected: String, found: String) -> void:
	loaded.dead = true
	if loaded.spec.required:
		_add(ValidationReport.Outcome.STOP, loaded.path, key_path, expected, found, "file refused, boot stops")
	else:
		_add(ValidationReport.Outcome.REFUSED, loaded.path, key_path, expected, found, "file read as absent")


func _apply_defaults(loaded: _Loaded) -> void:
	loaded.values = {}
	for field: FieldSpec in loaded.spec.rows.fields:
		var fallback: Dictionary = _default_for(field)
		if fallback["ok"]:
			loaded.values[field.key] = fallback["value"]
		elif field.is_nullable:
			_store_unset(loaded.values, field)
	loaded.dead = false


func _check_knobs_rows(loaded: _Loaded) -> void:
	var sink: CheckSink = CheckSink.new(_report, _logger, loaded.path, _file_outcome(loaded), _ship_build)
	for check: Callable in loaded.spec.rows.row_checks:
		check.call(loaded.values, sink)
	if sink.file_refused() or sink.row_refused():
		loaded.dead = true
		if not loaded.spec.required:
			_apply_defaults(loaded)


func _file_outcome(loaded: _Loaded) -> ValidationReport.Outcome:
	return ValidationReport.Outcome.STOP if loaded.spec.required else ValidationReport.Outcome.REFUSED


# Returns {"ok": bool, "value": Variant}: the default of an absent field.
func _default_for(field: FieldSpec) -> Dictionary:
	if field.has_default:
		return {"ok": true, "value": _coerce_default(field, field.default_value)}
	if field.default_knob != &"":
		var knob: Variant = _knob_value(field.default_file, field.default_knob)
		if knob != null:
			return {"ok": true, "value": knob}
	return {"ok": false, "value": null}


func _coerce_default(field: FieldSpec, value: Variant) -> Variant:
	if field.kind == FieldSpec.Kind.NUMBER and typeof(value) == TYPE_INT:
		return float(value)
	if field.kind == FieldSpec.Kind.WHOLE and typeof(value) == TYPE_FLOAT:
		return int(value)
	if typeof(value) == TYPE_STRING and (field.kind == FieldSpec.Kind.WORD or field.kind == FieldSpec.Kind.IDENT or field.kind == FieldSpec.Kind.DOTTED_KEY or field.kind == FieldSpec.Kind.TEXT_KEY or field.kind == FieldSpec.Kind.REF):
		return StringName(value)
	return value


func _store_unset(into: Dictionary, field: FieldSpec) -> void:
	into[field.key] = _zero(field)
	into[String(field.key) + "_set"] = false


func _zero(field: FieldSpec) -> Variant:
	match field.kind:
		FieldSpec.Kind.WHOLE:
			return 0
		FieldSpec.Kind.NUMBER:
			return NAN
		FieldSpec.Kind.FLAG:
			return false
		FieldSpec.Kind.ONE_OF:
			return 0 if field.value_type() == TYPE_INT else (0.0 if field.value_type() == TYPE_FLOAT else "")
		_:
			return &""


func _knob_value(file_id: StringName, knob: StringName) -> Variant:
	if not _knob_files.has(file_id):
		return null
	var loaded: _Loaded = _knob_files[file_id]
	return loaded.values.get(knob)


# ---- conversion -------------------------------------------------------------------------

func _convert(field: FieldSpec, raw: Variant, path: String) -> _Conv:
	var conv: _Conv = _Conv.new()
	conv.key_path = path
	match field.kind:
		FieldSpec.Kind.WHOLE:
			_convert_whole(field, raw, conv)
		FieldSpec.Kind.NUMBER:
			_convert_number(field, raw, conv)
		FieldSpec.Kind.FLAG:
			if typeof(raw) == TYPE_BOOL:
				conv.value = raw
			else:
				_fail(conv, "true or false", raw)
		FieldSpec.Kind.WORD:
			_convert_word(field, raw, conv)
		FieldSpec.Kind.ONE_OF:
			_convert_one_of(field, raw, conv)
		FieldSpec.Kind.IDENT:
			_convert_pattern(field, raw, conv, _ident_re, "an identifier (a-z, 0-9, _, a leading letter, at most 32)")
		FieldSpec.Kind.DOTTED_KEY, FieldSpec.Kind.REF:
			_convert_pattern(field, raw, conv, _dotted_re, "a dotted name (a.b_c.d1)")
		FieldSpec.Kind.TEXT_KEY:
			_convert_pattern(field, raw, conv, _text_key_re, "a text key (two to five words of a-z, 0-9, _ joined by dots)")
			if conv.ok and String(conv.value).length() > _TEXT_KEY_MAX:
				_fail(conv, "a text key of at most %d characters" % _TEXT_KEY_MAX, raw)
		FieldSpec.Kind.LIST_OF:
			_convert_list(field, raw, conv)
		FieldSpec.Kind.TEXT:
			_convert_text(field, raw, conv)
		FieldSpec.Kind.ROWS_OF:
			_convert_rows_of(field, raw, conv)
		FieldSpec.Kind.OBJECT:
			if typeof(raw) != TYPE_DICTIONARY:
				_fail(conv, "an object", raw)
			else:
				var sub: _Conv = _convert_row(field.rows, raw, path)
				if sub.ok:
					conv.value = sub.value
					conv.notes.append_array(sub.notes)
				else:
					return sub
	return conv


func _fail(conv: _Conv, expected: String, found: Variant) -> void:
	conv.ok = false
	conv.expected = expected
	conv.found = _show(found)


func _is_whole(raw: Variant) -> bool:
	if typeof(raw) != TYPE_FLOAT and typeof(raw) != TYPE_INT:
		return false
	var x: float = float(raw)
	return is_finite(x) and x == floorf(x)


# The limits of a numeric field: the literal and the knob limit, the tighter holding.
func _limits(field: FieldSpec) -> PackedFloat64Array:
	var lo: float = maxf(field.lo, -float(Schema.WHOLE_LIMIT))
	var hi: float = minf(field.hi, float(Schema.WHOLE_LIMIT))
	if field.lo_knob != &"":
		var knob_lo: Variant = _knob_value(field.lo_file, field.lo_knob)
		if knob_lo != null:
			lo = maxf(lo, float(knob_lo))
	if field.hi_knob != &"":
		var knob_hi: Variant = _knob_value(field.hi_file, field.hi_knob)
		if knob_hi != null:
			hi = minf(hi, float(knob_hi))
	return PackedFloat64Array([lo, hi])


func _convert_whole(field: FieldSpec, raw: Variant, conv: _Conv) -> void:
	if not _is_whole(raw):
		_fail(conv, "a whole number", raw)
		return
	var x: float = float(raw)
	conv.value = int(_range(field, x, conv, true))


func _convert_number(field: FieldSpec, raw: Variant, conv: _Conv) -> void:
	if (typeof(raw) != TYPE_FLOAT and typeof(raw) != TYPE_INT) or not is_finite(float(raw)):
		_fail(conv, "a number", raw)
		return
	conv.value = _range(field, float(raw), conv, false)


# Judges a right-kind number against the limits, as a float, before any int(); returns the value
# to keep (held, kept, or unchanged), or marks `conv` failed.
func _range(field: FieldSpec, x: float, conv: _Conv, whole: bool) -> float:
	var limits: PackedFloat64Array = _limits(field)
	if x >= limits[0] and x <= limits[1]:
		return x
	var expected: String = "%s from %s to %s" % ["a whole number" if whole else "a number", _num(limits[0]), _num(limits[1])]
	var held: float = minf(maxf(x, limits[0]), limits[1])
	if field.bad == Schema.Bad.CLAMP:
		_note(conv, ValidationReport.Outcome.CLAMPED, expected, _num(x), "held to %s" % _num(held))
		return held
	if field.bad == Schema.Bad.REPORT:
		if not _ship_build:
			_note(conv, ValidationReport.Outcome.REPORTED, expected, _num(x), "kept")
		return clampf(x, -float(Schema.WHOLE_LIMIT), float(Schema.WHOLE_LIMIT)) if whole else x
	_fail(conv, expected, _num(x))
	return x


func _note(conv: _Conv, outcome: ValidationReport.Outcome, expected: String, found: String, consequence: String) -> void:
	var note: _Note = _Note.new()
	note.outcome = outcome
	note.key_path = conv.key_path
	note.expected = expected
	note.found = found
	note.consequence = consequence
	conv.notes.append(note)


func _num(x: float) -> String:
	return str(int(x)) if x == floorf(x) and absf(x) < 1.0e15 else str(x)


func _convert_word(field: FieldSpec, raw: Variant, conv: _Conv) -> void:
	if typeof(raw) != TYPE_STRING or not field.words.has(StringName(raw)) or field.excluded.has(StringName(raw)):
		_fail(conv, "one of: %s" % ", ".join(PackedStringArray(field.words.map(func(w: StringName) -> String: return String(w)))), raw)
		return
	conv.value = StringName(raw)


func _convert_one_of(field: FieldSpec, raw: Variant, conv: _Conv) -> void:
	var listed: PackedStringArray = PackedStringArray()
	var all_whole: bool = not field.values.is_empty()
	for value: Variant in field.values:
		listed.append(str(value))
		if not _is_whole(value):
			all_whole = false
	var expected: String = "one of: %s" % ", ".join(listed)
	if all_whole:
		if not _is_whole(raw):
			_fail(conv, expected, raw)
			return
		var whole_value: int = int(float(raw))
		for value: Variant in field.values:
			if int(float(value)) == whole_value:
				conv.value = whole_value
				return
		_fail(conv, expected, raw)
		return
	for value: Variant in field.values:
		if typeof(value) == typeof(raw) and value == raw:
			conv.value = raw
			return
	_fail(conv, expected, raw)


func _convert_pattern(field: FieldSpec, raw: Variant, conv: _Conv, pattern: RegEx, expected: String) -> void:
	if typeof(raw) != TYPE_STRING or pattern.search(raw) == null or field.excluded.has(StringName(raw)):
		_fail(conv, expected, raw)
		return
	conv.value = StringName(raw)


# A plain text field: a string whose length in characters lies within the field's limits, the
# tighter of the literal and the knob holding. Never cut or padded; out of range is refused.
func _convert_text(field: FieldSpec, raw: Variant, conv: _Conv) -> void:
	var limits: PackedFloat64Array = _limits(field)
	var expected: String = "text of %s to %s characters" % [_num(limits[0]), _num(limits[1])]
	if typeof(raw) != TYPE_STRING:
		_fail(conv, expected, raw)
		return
	var length: float = float(String(raw).length())
	if length < limits[0] or length > limits[1]:
		_fail(conv, expected, "%d characters" % int(length))
		return
	conv.value = String(raw)


func _convert_list(field: FieldSpec, raw: Variant, conv: _Conv) -> void:
	if typeof(raw) != TYPE_ARRAY:
		_fail(conv, "a list", raw)
		return
	var source: Array = raw
	if source.size() < field.min_count or source.size() > field.max_count:
		_fail(conv, "%d to %d items" % [field.min_count, field.max_count], "%d items" % source.size())
		return
	var items: Array = []
	for i: int in source.size():
		var sub: _Conv = _convert(field.item, source[i], "%s[%d]" % [conv.key_path, i])
		if not sub.ok:
			conv.ok = false
			conv.key_path = sub.key_path
			conv.expected = sub.expected
			conv.found = sub.found
			return
		conv.notes.append_array(sub.notes)
		items.append(sub.value)
	conv.value = items


func _convert_rows_of(field: FieldSpec, raw: Variant, conv: _Conv) -> void:
	if typeof(raw) != TYPE_ARRAY:
		_fail(conv, "a list of objects", raw)
		return
	var source: Array = raw
	var kept: Array = []
	for i: int in source.size():
		var path: String = "%s[%d]" % [conv.key_path, i]
		var sub: _Conv = _Conv.new()
		sub.key_path = path
		if typeof(source[i]) != TYPE_DICTIONARY:
			_fail(sub, "an object", source[i])
		else:
			sub = _convert_row(field.rows, source[i], path)
		if sub.ok:
			conv.notes.append_array(sub.notes)
			kept.append(sub.value)
		else:
			var note: _Note = _Note.new()
			note.outcome = ValidationReport.Outcome.REFUSED
			note.key_path = sub.key_path
			note.expected = sub.expected
			note.found = sub.found
			note.consequence = "element refused"
			conv.notes.append(note)
	if kept.size() < field.min_count or kept.size() > field.max_count:
		_fail(conv, "%d to %d elements" % [field.min_count, field.max_count], "%d elements" % kept.size())
		return
	conv.value = kept


# Converts every field of a row. The first failure fails the row (one entry per refusal).
func _convert_row(spec: RowSpec, raw: Dictionary, path: String) -> _Conv:
	var conv: _Conv = _Conv.new()
	conv.key_path = path
	var out: Dictionary = {}
	for field: FieldSpec in spec.fields:
		var field_path: String = "%s.%s" % [path, field.key]
		var present: bool = raw.has(field.key)
		if field.is_nullable and (not present or raw[field.key] == null):
			_store_unset(out, field)
			continue
		if not present:
			var fallback: Dictionary = _default_for(field)
			if not fallback["ok"]:
				conv.ok = false
				conv.key_path = field_path
				conv.expected = "a value"
				conv.found = "missing"
				return conv
			out[field.key] = fallback["value"]
			continue
		var sub: _Conv = _convert(field, raw[field.key], field_path)
		if not sub.ok:
			return sub
		out[field.key] = sub.value
		if field.is_nullable:
			out[String(field.key) + "_set"] = true
		conv.notes.append_array(sub.notes)
	var known: PackedStringArray = _field_names(spec)
	for key: Variant in raw:
		if spec.field_named(StringName(str(key))) == null:
			var note: _Note = _Note.new()
			note.outcome = ValidationReport.Outcome.WARNING
			note.key_path = "%s.%s" % [path, key]
			var nearest: String = _nearest(str(key), known)
			note.expected = "a known key (nearest: %s)" % nearest if nearest != "" else "a known key"
			note.found = "unknown key \"%s\"" % key
			note.consequence = "ignored"
			conv.notes.append(note)
	conv.value = out
	return conv


func _emit_notes(file: String, conv: _Conv) -> void:
	for note: _Note in conv.notes:
		_add(note.outcome, file, note.key_path, note.expected, note.found, note.consequence)


# ---- step 3: tables -----------------------------------------------------------------------

func _check_tables() -> void:
	for loaded: _Loaded in _loaded:
		if loaded.spec.shape != FileSpec.Shape.TABLE:
			continue
		var table_id: StringName = loaded.spec.file_id
		var accepted: Array = _tables[table_id]
		var seen: Dictionary = {}
		var sources: Array[_Loaded] = [loaded]
		for other: _Loaded in _loaded:
			if other.spec.shape == FileSpec.Shape.EXTRA_ROWS and other.spec.into_table == table_id:
				sources.append(other)
		for source: _Loaded in sources:
			if source.usable:
				_check_rows(loaded, source, accepted, seen)


# Checks the rows of `source` into `accepted`. A bad row is refused alone; with `whole_file()`
# the first row fault refuses `source` whole and takes back every row it gave (`_take_back`).
func _check_rows(table: _Loaded, source: _Loaded, accepted: Array, seen: Dictionary) -> void:
	var spec: RowSpec = table.spec.rows
	var whole: bool = spec.refuse_file_on_row_fault
	var start: int = accepted.size()
	var text_keys_before: int = _text_keys.size()
	var seen_here: Array[String] = []
	var sink: CheckSink = CheckSink.new(_report, _logger, source.path, _file_outcome(source), _ship_build)
	for i: int in source.rows.size():
		var number: int = i + 1
		var path: String = "row %d" % number
		if typeof(source.rows[i]) != TYPE_DICTIONARY:
			if whole:
				_refuse_rows_file(source, path, "an object", _show(source.rows[i]))
				break
			_add(ValidationReport.Outcome.REFUSED, source.path, path, "an object", _show(source.rows[i]), "row refused")
			continue
		var conv: _Conv = _convert_row(spec, source.rows[i], path)
		if not conv.ok:
			if whole:
				_refuse_rows_file(source, conv.key_path, conv.expected, conv.found)
				break
			_add(ValidationReport.Outcome.REFUSED, source.path, conv.key_path, conv.expected, conv.found, "row refused")
			continue
		var fault: _Note = _first_fault(conv) if whole else null
		if fault != null:
			_refuse_rows_file(source, fault.key_path, fault.expected, fault.found)
			break
		_emit_notes(source.path, conv)
		var values: Dictionary = conv.value
		sink.clear_row()
		if whole:
			sink.refuse_file_for_rows(path)
		for check: Callable in spec.row_checks:
			check.call(values, sink)
		if sink.file_refused():
			source.usable = false
			source.refused = true
			break
		if sink.row_refused():
			continue
		if spec.slug_must_match:
			var slug_problem: PackedStringArray = _slug_problem(spec, values, source, path)
			if not slug_problem.is_empty():
				if whole:
					_refuse_rows_file(source, slug_problem[0], slug_problem[1], slug_problem[2])
					break
				_add(ValidationReport.Outcome.REFUSED, source.path, slug_problem[0], slug_problem[1], slug_problem[2], "row refused")
				continue
		var key_text: String = _key_of(spec, values)
		if key_text != "" and seen.has(key_text):
			if whole:
				_refuse_rows_file(source, "%s.%s" % [path, ", ".join(_key_names(spec))], "a key not used before",
						"%s repeated (first in %s)" % [_key_shown(spec, values), seen[key_text]])
				break
			_add(ValidationReport.Outcome.REFUSED, source.path, path, "a key not used before", "the key of %s" % seen[key_text], "row refused")
			continue
		var limit: int = _row_limit(spec)
		if limit >= 0 and accepted.size() >= limit:
			if whole:
				_refuse_rows_file(source, path, "at most %d rows" % limit, "row %d past the limit" % (accepted.size() + 1))
				break
			_add(ValidationReport.Outcome.REFUSED, source.path, path, "at most %d rows" % limit, "row %d past the limit" % (accepted.size() + 1), "row refused")
			continue
		if key_text != "":
			seen[key_text] = "row %d of %s" % [number, source.path]
			seen_here.append(key_text)
		var row: _Row = _Row.new()
		row.file = source.path
		row.number = number
		row.values = values
		accepted.append(row)
		_collect_text_keys(spec, values)
	if whole and source.refused:
		_take_back(accepted, start, seen, seen_here, text_keys_before)


# Refuses `source` whole for a row fault of a `whole_file()` table: one entry, as a check's
# `refuse_file` writes it.
func _refuse_rows_file(source: _Loaded, key_path: String, expected: String, found: String) -> void:
	source.usable = false
	source.refused = true
	_add(_file_outcome(source), source.path, key_path, expected, found, "file refused")


# Takes back what a refused file gave: its accepted rows, its keys and its text keys.
func _take_back(accepted: Array, start: int, seen: Dictionary, seen_here: Array[String], text_keys_before: int) -> void:
	accepted.resize(start)
	for key_text: String in seen_here:
		seen.erase(key_text)
	_text_keys.resize(text_keys_before)


# The first note of `conv` that is a row fault under `whole_file()`: an unknown key (a warning
# elsewhere) or a refused element of a row list. A held or kept value is not a fault.
func _first_fault(conv: _Conv) -> _Note:
	for note: _Note in conv.notes:
		if note.outcome == ValidationReport.Outcome.WARNING or note.outcome == ValidationReport.Outcome.REFUSED:
			return note
	return null


# Returns [] when the row's first key part is its file's slug, else [key path, expected, found].
func _slug_problem(spec: RowSpec, values: Dictionary, source: _Loaded, path: String) -> PackedStringArray:
	var text: String = str(values.get(spec.key_fields[0]))
	if text.split(".")[0] == String(source.spec.slug):
		return PackedStringArray()
	return PackedStringArray(["%s.%s" % [path, spec.key_fields[0]], "a key beginning \"%s.\"" % source.spec.slug,
			"\"%s\"" % text])


# The names of the fields that key a row, for a fault's key path.
func _key_names(spec: RowSpec) -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	for key: StringName in spec.key_fields:
		names.append(String(key))
	return names


# A row's key as a fault shows it: each key value quoted.
func _key_shown(spec: RowSpec, values: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for key: StringName in spec.key_fields:
		parts.append("\"%s\"" % str(values.get(key)))
	return ", ".join(parts)


func _key_of(spec: RowSpec, values: Dictionary) -> String:
	var parts: Array = []
	for key: StringName in spec.key_fields:
		if not values.has(key):
			return ""
		parts.append(values[key])
	return var_to_str(parts)


func _row_limit(spec: RowSpec) -> int:
	var limit: int = spec.row_limit
	if spec.row_limit_knob != &"":
		var knob: Variant = _knob_value(spec.row_limit_file, spec.row_limit_knob)
		if knob != null and (limit < 0 or int(knob) < limit):
			limit = int(knob)
	return limit


func _collect_text_keys(spec: RowSpec, values: Dictionary) -> void:
	for field: FieldSpec in spec.fields:
		if field.kind == FieldSpec.Kind.TEXT_KEY and values.has(field.key) and String(values[field.key]) != "":
			_text_keys.append(values[field.key])
	if spec.key_fields.size() > 0 and values.has(spec.key_fields[0]):
		for pattern: String in spec.text_key_patterns:
			_text_keys.append(StringName(pattern % str(values[spec.key_fields[0]])))


# ---- step 4: references --------------------------------------------------------------------

func _resolve_refs() -> void:
	var changed: bool = true
	while changed:
		changed = false
		var keysets: Dictionary = {}
		for table_id: StringName in _tables:
			var spec: RowSpec = _table_specs[table_id].rows
			var keys: Dictionary = {}
			if spec.key_fields.size() > 0:
				for row: _Row in _tables[table_id]:
					if row.values.has(spec.key_fields[0]):
						keys[row.values[spec.key_fields[0]]] = true
			keysets[table_id] = keys
		for table_id: StringName in _tables:
			var spec: RowSpec = _table_specs[table_id].rows
			var kept: Array = []
			var refused_files: Dictionary = {}
			for row: _Row in _tables[table_id]:
				var problem: Array = _ref_problem(spec, row.values, keysets)
				if problem.is_empty():
					kept.append(row)
					continue
				changed = true
				var key_path: String = "row %d.%s" % [row.number, problem[0]]
				if spec.refuse_file_on_row_fault:
					refused_files[row.file] = true
					_refuse_rows_file(_loaded_at(row.file), key_path, "a key of table %s" % problem[2], str(problem[1]))
				else:
					_add(ValidationReport.Outcome.REFUSED, row.file, key_path, "a key of table %s" % problem[2], str(problem[1]), "row refused")
			if not refused_files.is_empty():
				kept = kept.filter(func(held: _Row) -> bool: return not refused_files.has(held.file))
			_tables[table_id] = kept


# The file read from `path` in this load.
func _loaded_at(path: String) -> _Loaded:
	for loaded: _Loaded in _loaded:
		if loaded.path == path:
			return loaded
	return null


# Returns [] when every reference in `values` holds, else [key, found, table].
func _ref_problem(spec: RowSpec, values: Dictionary, keysets: Dictionary) -> Array:
	for field: FieldSpec in spec.fields:
		if not values.has(field.key):
			continue
		# An unset nullable field names nothing, so it has nothing to resolve.
		if field.is_nullable and not values.get(String(field.key) + "_set", true):
			continue
		var found: Array = _ref_in_field(field, values[field.key], keysets)
		if not found.is_empty():
			if found[0] != "":
				found[0] = "%s.%s" % [field.key, found[0]]
			else:
				found[0] = String(field.key)
			return found
	return []


func _ref_in_field(field: FieldSpec, value: Variant, keysets: Dictionary) -> Array:
	match field.kind:
		FieldSpec.Kind.REF:
			var keys: Dictionary = keysets.get(field.table_id, {})
			if not keys.has(value):
				return ["", value, field.table_id]
		FieldSpec.Kind.LIST_OF:
			var items: Array = value
			for i: int in items.size():
				var inner: Array = _ref_in_field(field.item, items[i], keysets)
				if not inner.is_empty():
					inner[0] = "[%d]" % i
					return inner
		FieldSpec.Kind.OBJECT:
			return _ref_problem(field.rows, value, keysets)
		FieldSpec.Kind.ROWS_OF:
			var elements: Array = value
			for i: int in elements.size():
				var inner_row: Array = _ref_problem(field.rows, elements[i], keysets)
				if not inner_row.is_empty():
					inner_row[0] = "[%d].%s" % [i, inner_row[0]]
					return inner_row
	return []


# ---- step 5: cross-file checks ------------------------------------------------------------

func _run_across(schemas: Array[Schema]) -> void:
	var knob_values: Dictionary = {}
	for file_id: StringName in _knob_files:
		knob_values[file_id] = _knob_files[file_id].values
	var table_rows: Dictionary = {}
	for table_id: StringName in _tables:
		var rows: Array = []
		for row: _Row in _tables[table_id]:
			rows.append(row.values)
		table_rows[table_id] = rows
	var refused_tables: Dictionary = {}
	for loaded: _Loaded in _loaded:
		if loaded.refused and loaded.spec.shape == FileSpec.Shape.TABLE:
			refused_tables[loaded.spec.file_id] = true
		elif loaded.refused and loaded.spec.shape == FileSpec.Shape.EXTRA_ROWS:
			refused_tables[loaded.spec.into_table] = true
	var view: DataView = DataView.new(knob_values, table_rows, refused_tables)
	for schema: Schema in schemas:
		var sink: CheckSink = CheckSink.new(_report, _logger, "%s (across files)" % schema.slug, ValidationReport.Outcome.STOP, _ship_build)
		for check: Callable in schema.across:
			check.call(view, sink)


# ---- step 6: records -----------------------------------------------------------------------

func _build_records() -> void:
	for loaded: _Loaded in _loaded:
		if loaded.spec.shape != FileSpec.Shape.KNOBS or loaded.dead:
			continue
		if not (loaded.usable or loaded.absent_ok) or not loaded.spec.record_maker.is_valid():
			continue
		if not loaded.usable:
			_apply_defaults(loaded)
		_knob_records[loaded.spec.file_id] = loaded.spec.record_maker.call(_built_dict(loaded.spec.rows, loaded.values))
	for table_id: StringName in _tables:
		var spec: FileSpec = _table_specs[table_id]
		var built: Array = []
		for row: _Row in _tables[table_id]:
			if spec.record_maker.is_valid():
				built.append(spec.record_maker.call(_built_dict(spec.rows, row.values)))
		_table_records[table_id] = _sealed_array(TYPE_OBJECT, spec.record_maker, built)


# Replaces nested objects, row lists and lists by their records and typed read-only arrays.
func _built_dict(spec: RowSpec, values: Dictionary) -> Dictionary:
	var out: Dictionary = values.duplicate()
	for field: FieldSpec in spec.fields:
		if not values.has(field.key):
			continue
		out[field.key] = _built_value(field, values[field.key])
	return out


func _built_value(field: FieldSpec, value: Variant) -> Variant:
	match field.kind:
		FieldSpec.Kind.OBJECT:
			return field.record_maker.call(_built_dict(field.rows, value))
		FieldSpec.Kind.ROWS_OF:
			var records_built: Array = []
			for element: Variant in value:
				records_built.append(field.record_maker.call(_built_dict(field.rows, element)))
			return _sealed_array(TYPE_OBJECT, field.record_maker, records_built)
		FieldSpec.Kind.LIST_OF:
			return _sealed_array(field.item.value_type(), Callable(), value)
	return value


func _sealed_array(type: int, maker: Callable, items: Array) -> Array:
	var script: Script = null
	if type == TYPE_OBJECT:
		if not items.is_empty():
			script = (items[0] as Object).get_script() as Script
		elif maker.is_valid() and maker.is_standard():
			script = maker.get_object() as Script
	var result: Array
	if type == TYPE_OBJECT and script != null:
		result = Array([], TYPE_OBJECT, script.get_instance_base_type(), script)
	elif type == TYPE_OBJECT or type == TYPE_ARRAY:
		result = []
	else:
		result = Array([], type, &"", null)
	for item: Variant in items:
		result.append(item)
	result.make_read_only()
	return result


func _close() -> void:
	_loaded = []
	_knob_files = {}
	_tables = {}
	_table_specs = {}
	_claimed_paths = {}
	_loading = false
	_closed = true


# ---- helpers ------------------------------------------------------------------------------

func _add(outcome: ValidationReport.Outcome, file: String, key_path: String, expected: String, found: String, consequence: String) -> void:
	_report.add_entry(outcome, file, key_path, expected, found, consequence)
	_logger.warn(_TAG, "%s: %s: expected %s, found %s; %s" % [file, key_path, expected, found, consequence])


func _show(value: Variant) -> String:
	return var_to_str(value)
