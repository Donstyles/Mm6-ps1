## Settings' data: the options table `settings_options` (its own rows and every owner's, added by
## `extra_rows_file`) and the knobs file `settings_knobs` (ADR-0015 Decision 2).
class_name SettingsSchema
extends Schema

const _KINDS: Array[StringName] = [&"whole", &"number", &"flag", &"word", &"idents"]


## Declares `settings_options.json` and `settings_knobs.json`.
func _init() -> void:
	super(&"settings")
	var rows: RowSpec = RowSpec.new().key_slug_is_file_slug()
	rows.dotted_key(&"id")
	rows.word(&"kind", _KINDS)
	rows.number(&"lo", -float(WHOLE_LIMIT), float(WHOLE_LIMIT)).nullable() \
		.means("Lowest value of a whole or number option.")
	rows.number(&"hi", -float(WHOLE_LIMIT), float(WHOLE_LIMIT)).nullable() \
		.means("Highest value of a whole or number option.")
	rows.list_of(&"words", RowSpec.new().ident(&"word"), 0, 32).optional([]) \
		.means("The allowed words of a word option, two or more.")
	rows.number(&"default_number", -float(WHOLE_LIMIT), float(WHOLE_LIMIT)).nullable() \
		.means("The default of a whole or number option.")
	rows.flag(&"default_flag").nullable().means("The default of a flag option.")
	rows.ident(&"default_word").nullable().means("The default of a word option.")
	rows.list_of(&"default_idents", RowSpec.new().ident(&"item"), 0, 64).optional([]) \
		.means("The default of an idents option; empty for every other kind.")
	rows.whole(&"max_items", 0, 64, &"items").optional(0) \
		.means("Most items an idents option keeps; 0 for no limit.")
	rows.check_row(_check_row)
	table_file(&"settings_options", 1, true, rows, OptionDef.from_row)

	var knobs: RowSpec = RowSpec.new()
	knobs.number(&"write_delay", 0.0, 60.0, &"s") \
		.means("Seconds after the last change before the options file is written (ADR-0015 Decision 7).") \
		.owned_by(&"ADR-0015")
	knobs.number(&"retry_delay", 0.0, 3600.0, &"s") \
		.means("Seconds before a stopped write is tried again (ADR-0015 Decision 6).") \
		.owned_by(&"ADR-0015")
	knobs_file(&"settings_knobs", 1, true, knobs, SettingsKnobs.from_row)


# One entry at most: the first fault of the row refuses it.
func _check_row(row: Dictionary, out: CheckSink) -> void:
	var kind: OptionDef.Kind = OptionDef.kind_from_word(row["kind"])
	var numeric: bool = kind == OptionDef.Kind.WHOLE or kind == OptionDef.Kind.NUMBER
	var id: String = String(row["id"])
	if numeric:
		if not row["lo_set"] or not row["hi_set"]:
			out.refuse_row(id, "lo and hi for a whole or number", "a limit missing")
			return
		if row["lo"] > row["hi"]:
			out.refuse_row(id, "lo not above hi", "%s above %s" % [row["lo"], row["hi"]])
			return
		if kind == OptionDef.Kind.WHOLE and (row["lo"] != floorf(row["lo"]) or row["hi"] != floorf(row["hi"])):
			out.refuse_row(id, "whole limits for a whole option", "a fraction")
			return
	var given: Array[StringName] = []
	if row["default_number_set"]:
		given.append(&"default_number")
	if row["default_flag_set"]:
		given.append(&"default_flag")
	if row["default_word_set"]:
		given.append(&"default_word")
	if not (row["default_idents"] as Array).is_empty():
		given.append(&"default_idents")
	var wanted: StringName = _default_field(kind)
	var only_wanted: Array[StringName] = [wanted]
	if kind == OptionDef.Kind.IDENTS:
		if not given.is_empty() and given != only_wanted:
			out.refuse_row(id, "only default_idents for an idents option", given)
		return
	if given != only_wanted:
		out.refuse_row(id, "exactly %s" % wanted, given)
		return
	match kind:
		OptionDef.Kind.WHOLE:
			var value: float = row["default_number"]
			if value != floorf(value) or value < row["lo"] or value > row["hi"]:
				out.refuse_row(id, "a whole default from %s to %s" % [row["lo"], row["hi"]], value)
		OptionDef.Kind.NUMBER:
			var value: float = row["default_number"]
			if value < row["lo"] or value > row["hi"]:
				out.refuse_row(id, "a default from %s to %s" % [row["lo"], row["hi"]], value)
		OptionDef.Kind.WORD:
			var listed: Array = row["words"]
			if listed.size() < 2:
				out.refuse_row(id, "two or more words", "%d words" % listed.size())
			elif not listed.has(row["default_word"]):
				out.refuse_row(id, "a default among the words", row["default_word"])


func _default_field(kind: OptionDef.Kind) -> StringName:
	match kind:
		OptionDef.Kind.WHOLE, OptionDef.Kind.NUMBER:
			return &"default_number"
		OptionDef.Kind.FLAG:
			return &"default_flag"
		OptionDef.Kind.WORD:
			return &"default_word"
		_:
			return &"default_idents"
