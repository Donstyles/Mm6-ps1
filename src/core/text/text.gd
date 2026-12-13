## Every word the player reads comes from here (ADR-0007 Decision 9, Interface foundation rules
## 31 to 34): our own JSON text tables, `res://assets/text/<lang>/<group>.json`, never the
## engine's translation server. A key missing in the player's language falls back to English,
## then to `[key]`, and the first miss of a key is logged once. Text never stops Boot.
class_name Text
extends RefCounted

## Sent after `load_language` has refilled the tables.
signal language_changed()

## Where the text tables live.
const TEXT_ROOT: String = "res://assets/text"
## The language every other falls back to.
const FALLBACK_LANGUAGE: StringName = &"en"
## The groups of rule 32; the first word of every key.
const GROUPS: Array[StringName] = [
	&"ui", &"action", &"hero", &"stat", &"cond", &"act", &"creature", &"item", &"spell",
	&"skill", &"place", &"person", &"line", &"journal", &"sound", &"sys",
]
const _KEY_PATTERN: String = "\\A[a-z0-9_]+(\\.[a-z0-9_]+){1,4}\\z"
const _KEY_MAX: int = 64
const _FORM_NAMES: Array[String] = ["zero", "one", "two", "few", "many", "other"]
const _TAG: StringName = &"text"

var _source: DataSource
var _logger: Log
var _key_re: RegEx = RegEx.create_from_string(_KEY_PATTERN)
var _placeholder_re: RegEx = RegEx.create_from_string("\\{([A-Za-z_][A-Za-z0-9_]*)\\}")
var _language: StringName = FALLBACK_LANGUAGE
# language -> {key -> {"words": String, "forms": Dictionary}}
var _tables: Dictionary = {}
var _missed: Dictionary = {}


## Builds a `Text` reading through `source`; misses are logged to `logger`.
func _init(source: DataSource, logger: Log) -> void:
	_source = source
	_logger = logger


## Loads English, then `lang`, refilling the tables in place, and emits `language_changed`.
## Problems go to `report`; none of them stops Boot.
func load_language(lang: StringName, report: ValidationReport) -> void:
	_tables = {}
	_missed = {}
	_language = lang
	_load_one(FALLBACK_LANGUAGE, report)
	if lang != FALLBACK_LANGUAGE:
		_load_one(lang, report)
	language_changed.emit()


## Returns the words for `key` with `{name}` values from `args`: the player's language, else
## English, else `[key]`. A value missing from `args` stays as written. Numbers in `args` are
## written with `str`.
func line(key: StringName, args: Dictionary = {}) -> String:
	var entry: Dictionary = _find(key)
	if entry.is_empty():
		_miss(key, "no words in %s or %s" % [_language, FALLBACK_LANGUAGE])
		return "[%s]" % key
	var words: String = entry["words"]
	if words == "":
		words = (entry["forms"] as Dictionary).get("other", "")
	return _fill(key, words, args)


## Returns the words for `key` in the form the player's language uses for `count`, with `{count}`
## written through `number(count, 0)` and the other `{name}` values from `args`. English has two
## forms: `one` for 1, `other` for the rest. A language with no rule here, or an entry without the
## wanted form, uses `other`; an entry of plain `words` is used as it is.
func count_line(key: StringName, count: int, args: Dictionary = {}) -> String:
	var entry: Dictionary = _find(key)
	if entry.is_empty():
		_miss(key, "no words in %s or %s" % [_language, FALLBACK_LANGUAGE])
		return "[%s]" % key
	var filled: Dictionary = args.duplicate()
	filled["count"] = number(float(count), 0)
	var words: String = entry["words"]
	var forms: Dictionary = entry["forms"]
	if words == "" and not forms.is_empty():
		var wanted: String = _form_for(count)
		words = forms.get(wanted, forms.get("other", ""))
	return _fill(key, words, filled)


## Returns `value` written with `decimals` places, the thousands mark between groups of three
## digits and the decimal mark, both from the `sys` table (`sys.number.thousands_mark`,
## `sys.number.decimal_mark`); a table without them gives "," and ".".
func number(value: float, decimals: int) -> String:
	var thousands: String = _mark(&"sys.number.thousands_mark", ",")
	var decimal: String = _mark(&"sys.number.decimal_mark", ".")
	var plain: String = String.num(absf(value), maxi(decimals, 0))
	var parts: PackedStringArray = plain.split(".")
	var whole: String = parts[0]
	var grouped: String = ""
	while whole.length() > 3:
		grouped = thousands + whole.substr(whole.length() - 3) + grouped
		whole = whole.substr(0, whole.length() - 3)
	grouped = whole + grouped
	if parts.size() > 1:
		grouped += decimal + parts[1]
	return ("-" if value < 0.0 and plain.replace("0", "").replace(".", "") != "" else "") + grouped


## Returns true when `key` has words in the player's language or in English.
func has_words(key: StringName) -> bool:
	return not _find(key).is_empty()


## Adds a WARNING to `report` for each key in `keys` that has no English words.
func check_keys(keys: Array[StringName], report: ValidationReport) -> void:
	var english: Dictionary = _tables.get(FALLBACK_LANGUAGE, {})
	for key: StringName in keys:
		if not english.has(key):
			report.add_entry(ValidationReport.Outcome.WARNING, "%s/en" % TEXT_ROOT, String(key), "English words for the key", "none", "shown as [key]")
			_logger.warn(_TAG, "data names the key %s but English has no words for it" % key)


# ---- loading ------------------------------------------------------------------------------

func _load_one(lang: StringName, report: ValidationReport) -> void:
	var table: Dictionary = {}
	_tables[lang] = table
	var folder: String = "%s/%s" % [TEXT_ROOT, lang]
	var paths: PackedStringArray = _source.list_json(folder)
	if paths.is_empty():
		_warn(report, folder, "(folder)", "text files for the language", "none", "its words fall back to English")
		return
	for path: String in paths:
		_load_file(lang, path, table, report)


func _load_file(lang: StringName, path: String, table: Dictionary, report: ValidationReport) -> void:
	var text: String = _source.read_text(path)
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		_warn(report, path, "line %d" % (json.get_error_line() + 1), "valid JSON", "not valid JSON: %s" % json.get_error_message(), "file skipped")
		return
	var repeated: Dictionary = {}
	for problem: Dictionary in JsonScan.problems(text):
		if problem["what"] == &"repeated_key":
			repeated[problem["key"]] = true
			_refuse(report, path, "line %d" % problem["line"], "each key once", "key \"%s\" repeated" % problem["key"], "key left out")
		else:
			_warn(report, path, "line %d" % problem["line"], "no trailing comma", "a trailing comma", "ignored")
	var data: Variant = json.data
	var group: String = path.get_file().get_basename()
	if typeof(data) != TYPE_DICTIONARY:
		_warn(report, path, "(top level)", "an object", "something else", "file skipped")
		return
	var head: Dictionary = data
	var version: Variant = head.get("schema")
	if typeof(version) != TYPE_FLOAT or version != 1.0:
		_warn(report, path, "schema", "version 1", var_to_str(version), "file skipped")
		return
	if String(head.get("language", "")) != String(lang) or String(head.get("group", "")) != group or typeof(head.get("entries")) != TYPE_DICTIONARY:
		_warn(report, path, "language, group, entries", "language %s, group %s and an entries object" % [lang, group], "something else", "file skipped")
		return
	var entries: Dictionary = head["entries"]
	for key: Variant in entries:
		_add_entry(table, path, group, String(key), entries[key], repeated.has(String(key)), lang == FALLBACK_LANGUAGE, report)


func _add_entry(table: Dictionary, path: String, group: String, key: String, raw: Variant, repeated: bool, english: bool, report: ValidationReport) -> void:
	if repeated:
		return
	if _key_re.search(key) == null or key.length() > _KEY_MAX or key.split(".")[0] != group:
		_refuse(report, path, key, "a key of two to five words of a-z, 0-9, _ starting with \"%s\", at most %d characters" % [group, _KEY_MAX], "\"%s\"" % key, "entry left out")
		return
	if typeof(raw) != TYPE_DICTIONARY:
		_refuse(report, path, key, "an entry object", var_to_str(raw), "entry left out")
		return
	var entry: Dictionary = raw
	var words: Variant = entry.get("words")
	var forms: Variant = entry.get("forms")
	var stored: Dictionary = {"words": "", "forms": {}}
	if typeof(words) == TYPE_STRING:
		stored["words"] = words
	elif typeof(forms) == TYPE_DICTIONARY and _forms_ok(forms):
		stored["forms"] = forms
	else:
		_refuse(report, path, key, "words, or forms that include \"other\"", "neither", "entry left out")
		return
	table[StringName(key)] = stored


func _forms_ok(forms: Dictionary) -> bool:
	if not forms.has("other"):
		return false
	for name: Variant in forms:
		if not _FORM_NAMES.has(String(name)) or typeof(forms[name]) != TYPE_STRING:
			return false
	return true


# Returns the plural form name the player's language uses for `count`. Only English has a rule;
# any other language gets "other".
func _form_for(count: int) -> String:
	if _language == FALLBACK_LANGUAGE and count == 1:
		return "one"
	return "other"


# Returns the words of a `sys` entry in the player's language, else English, else `fallback`.
# Silent: a missing mark is not a missing line.
func _mark(key: StringName, fallback: String) -> String:
	for lang: StringName in [_language, FALLBACK_LANGUAGE]:
		var entry: Dictionary = (_tables.get(lang, {}) as Dictionary).get(key, {})
		if not entry.is_empty() and entry["words"] != "":
			return entry["words"]
	return fallback


# ---- lookup -------------------------------------------------------------------------------

# Returns the entry from the player's language, else English; empty when neither has it. A hit
# in English only is a miss of the player's language, logged once.
func _find(key: StringName) -> Dictionary:
	var own: Dictionary = _tables.get(_language, {})
	if own.has(key):
		return own[key]
	var english: Dictionary = _tables.get(FALLBACK_LANGUAGE, {})
	if english.has(key):
		if _language != FALLBACK_LANGUAGE:
			_miss(key, "no words in %s, using English" % _language)
		return english[key]
	return {}


func _miss(key: StringName, why: String) -> void:
	if _missed.has(key):
		return
	_missed[key] = true
	_logger.warn(_TAG, "%s: %s" % [key, why])


func _fill(key: StringName, words: String, args: Dictionary) -> String:
	var result: String = ""
	var cursor: int = 0
	for found: RegExMatch in _placeholder_re.search_all(words):
		result += words.substr(cursor, found.get_start() - cursor)
		var name: String = found.get_string(1)
		if args.has(name):
			result += str(args[name])
		else:
			result += found.get_string()
			_miss(StringName("%s{%s}" % [key, name]), "%s: placeholder {%s} has no value" % [key, name])
		cursor = found.get_end()
	return result + words.substr(cursor)


# ---- report -------------------------------------------------------------------------------

func _warn(report: ValidationReport, file: String, key_path: String, expected: String, found: String, consequence: String) -> void:
	report.add_entry(ValidationReport.Outcome.WARNING, file, key_path, expected, found, consequence)
	_logger.warn(_TAG, "%s: %s: expected %s, found %s; %s" % [file, key_path, expected, found, consequence])


func _refuse(report: ValidationReport, file: String, key_path: String, expected: String, found: String, consequence: String) -> void:
	report.add_entry(ValidationReport.Outcome.REFUSED, file, key_path, expected, found, consequence)
	_logger.warn(_TAG, "%s: %s: expected %s, found %s; %s" % [file, key_path, expected, found, consequence])
