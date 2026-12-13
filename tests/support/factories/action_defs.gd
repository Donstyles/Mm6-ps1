## Builds `ActionDef`s and row dictionaries for other modules' tests (ADR-0009 Decision 10).
class_name ActionDefs
extends RefCounted


## One `input_actions.json` row as a Dictionary: a button of the exploring context with one key.
static func row(id: String, key_text: String = "", pad_text: String = "") -> Dictionary:
	var keys: Array = [] if key_text == "" else [key_text]
	var pad: Array = [] if pad_text == "" else [pad_text]
	return {
		"id": id, "shape": "button", "contexts": ["exploring"], "name_key": "input.%s.name" % id,
		"essential_keys": false, "essential_pad": false,
		"keys_1": keys, "keys_2": [], "pad_1": pad, "pad_2": [],
	}


## One row for every action the code names, each with its own key, `overrides` (id to row
## Dictionary) replacing the plain row of that id.
static func code_rows(overrides: Dictionary = {}) -> Array:
	var rows: Array = []
	var texts: Array[StringName] = InputCode.all_texts()
	var index: int = 40  # past the letters, so a test's own keys (Q, W, Escape...) never clash
	for id: StringName in InputSchema.CODE_ACTIONS:
		if overrides.has(String(id)):
			rows.append(overrides[String(id)])
		else:
			rows.append(row(String(id), String(texts[index])))
		index += 1
	return rows
