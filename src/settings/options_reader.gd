## Reads the player's options file value by value, by each option's row (ADR-0015 Decision 3).
## Pure: no engine call, no file. One bad value costs that option, never the file.
class_name OptionsReader
extends RefCounted

## The file name the report entries name.
const FILE: String = "user://settings.json"
const _IDENT_PATTERN: String = "\\A[a-z][a-z0-9_]{0,31}\\z"

## What a file's version says: GOOD (read and migrate), NEWER (not read) or DAMAGED.
enum FileState { GOOD, NEWER, DAMAGED }

var _defs: Dictionary = {}  # StringName -> OptionDef
var _ident_re: RegEx = RegEx.create_from_string(_IDENT_PATTERN)


## Builds a reader over the option rows.
func _init(defs: Array[OptionDef]) -> void:
	for def: OptionDef in defs:
		_defs[def.id] = def


## Parses a settings file's text with `JSON.new().parse` and scans it with `JsonScan`. Returns
## the parsed value, or null when the text is not JSON or (`repeat_is_damage`, for bindings.json)
## a key is repeated. A repeated key otherwise reads the last value with a WARNING and its line;
## a trailing comma is a WARNING.
static func parse_text(text: String, file: String, repeat_is_damage: bool, report: ValidationReport) -> Variant:
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		report.add_entry(ValidationReport.Outcome.REFUSED, file, "line %d" % (json.get_error_line() + 1),
			"valid JSON", json.get_error_message(), "file damaged")
		return null
	var problems: Array[Dictionary] = JsonScan.problems(text)
	for problem: Dictionary in problems:
		if problem["what"] == &"repeated_key":
			if repeat_is_damage:
				report.add_entry(ValidationReport.Outcome.REFUSED, file, "line %d" % problem["line"],
					"each key once", "key \"%s\" repeated" % problem["key"], "file damaged")
				return null
			report.add_entry(ValidationReport.Outcome.WARNING, file, "line %d" % problem["line"],
				"each key once", "key \"%s\" repeated" % problem["key"], "the last value read")
	for problem: Dictionary in problems:
		if problem["what"] == &"trailing_comma":
			report.add_entry(ValidationReport.Outcome.WARNING, file, "line %d" % problem["line"],
				"no trailing comma", "a trailing comma", "ignored")
	return json.data


## The file's version before migration: a finite whole `schema` of 1 or more, else -1 (damaged).
## Used for both files.
static func schema_of(parsed: Variant) -> int:
	if typeof(parsed) != TYPE_DICTIONARY:
		return -1
	var body: Dictionary = parsed
	var version: Variant = body.get("schema")
	if typeof(version) != TYPE_INT and typeof(version) != TYPE_FLOAT:
		return -1
	var x: float = float(version)
	if not is_finite(x) or x != floorf(x) or x < 1.0:
		return -1
	return int(x)


## The state of a file by its version against `this_version` (the build's, from
## `SettingsMigrations`).
static func state_of(parsed: Variant, this_version: int) -> FileState:
	var version: int = schema_of(parsed)
	if version < 0:
		return FileState.DAMAGED
	return FileState.NEWER if version > this_version else FileState.GOOD


## Reads a parsed settings.json (after migration). Fills `out_set` with each accepted value,
## converted (int, float, bool, StringName, Array[StringName]), keyed by option id; reports every
## drop, clamp and refusal. False when the shape is wrong (not an object, `knobs` not an object):
## the file is damaged.
func read_options(parsed: Variant, out_set: Dictionary, report: ValidationReport) -> bool:
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var body: Dictionary = parsed
	var knobs: Variant = body.get("knobs")
	if typeof(knobs) != TYPE_DICTIONARY:
		return false
	var values: Dictionary = knobs
	for key: Variant in values:
		var option_name: StringName = StringName(str(key))
		if not _defs.has(option_name):
			report.add_entry(ValidationReport.Outcome.WARNING, FILE, "knobs.%s" % option_name, "a known option", "unknown option", "dropped")
			continue
		var checked: Variant = check_value(option_name, values[key], report)
		if checked != null:
			out_set[option_name] = checked
	return true


## One value, by the same rules: the converted (maybe clamped) value, or null when refused.
## Takes `int` or `float` for a whole and a number (an `int` for a number becomes `float`); `NAN`
## and `INF` are refused; `bool` is never a number.
func check_value(option_name: StringName, value: Variant, report: ValidationReport) -> Variant:
	if not _defs.has(option_name):
		_refuse(report, option_name, "a known option", "unknown option")
		return null
	var def: OptionDef = _defs[option_name]
	match def.kind:
		OptionDef.Kind.WHOLE:
			return _check_number(def, value, report, true)
		OptionDef.Kind.NUMBER:
			return _check_number(def, value, report, false)
		OptionDef.Kind.FLAG:
			if typeof(value) != TYPE_BOOL:
				_refuse(report, option_name, "true or false", str(value))
				return null
			return value
		OptionDef.Kind.WORD:
			var word_ok: bool = typeof(value) == TYPE_STRING or typeof(value) == TYPE_STRING_NAME
			if not word_ok or not def.words.has(StringName(value)):
				_refuse(report, option_name, "one of %s" % str(def.words), str(value))
				return null
			return StringName(value)
		_:
			return _check_idents(def, value, report)


func _check_number(def: OptionDef, value: Variant, report: ValidationReport, whole: bool) -> Variant:
	var kind_ok: bool = typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT
	if not kind_ok:
		_refuse(report, def.id, "a number", str(value))
		return null
	var x: float = float(value)
	if not is_finite(x):
		_refuse(report, def.id, "a finite number", str(value))
		return null
	if whole and x != floorf(x):
		_refuse(report, def.id, "a whole number", str(value))
		return null
	var held: float = clampf(x, def.lo, def.hi)
	if held != x:
		report.add_entry(ValidationReport.Outcome.CLAMPED, FILE, "knobs.%s" % def.id,
			"%s to %s" % [def.lo, def.hi], str(value), "held to %s" % held)
	return int(held) if whole else held


func _check_idents(def: OptionDef, value: Variant, report: ValidationReport) -> Variant:
	if typeof(value) != TYPE_ARRAY:
		_refuse(report, def.id, "a list of identifiers", str(value))
		return null
	var items: Array[StringName] = []
	var list: Array = value
	for i: int in list.size():
		var item: Variant = list[i]
		if typeof(item) != TYPE_STRING or _ident_re.search(item) == null:
			report.add_entry(ValidationReport.Outcome.REFUSED, FILE, "knobs.%s[%d]" % [def.id, i],
				"an identifier", str(item), "item dropped")
			continue
		if items.has(StringName(item)):
			report.add_entry(ValidationReport.Outcome.WARNING, FILE, "knobs.%s[%d]" % [def.id, i],
				"each item once", str(item), "repeat dropped")
			continue
		items.append(StringName(item))
	if def.max_items > 0 and items.size() > def.max_items:
		report.add_entry(ValidationReport.Outcome.CLAMPED, FILE, "knobs.%s" % def.id,
			"at most %d items" % def.max_items, "%d items" % items.size(), "extra items dropped")
		items.resize(def.max_items)
	return items


func _refuse(report: ValidationReport, option_name: StringName, expected: String, found: String) -> void:
	report.add_entry(ValidationReport.Outcome.REFUSED, FILE, "knobs.%s" % option_name, expected, found, "option left unset")
