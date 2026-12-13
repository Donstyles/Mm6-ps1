## Builds Game flow's records for tests (ADR-0004 Appendix): rows for rule 11's table and the test
## overlays, and a `FlowTuning` with the GDD's values. Rows go through `ModeRow.from_row`, as the
## catalog's do, so they are sealed.
class_name FlowFactory
extends RefCounted


## Returns one row of rule 11's table or a test overlay by id: `boot`, `loading`, `exploring`,
## `pause`, `title`, `defeat`, `notice` (rule 11) and the test overlays `conversation`, `service`,
## `staged` (Entrance's values) and `crossing`. `overrides` replaces the named fields of the row's
## dictionary (`mode_id`, `kind`, `level`, `context`, ...). An unknown id gives null.
static func row(mode_id: StringName, overrides: Dictionary = {}) -> ModeRow:
	var values: Dictionary = row_values(mode_id)
	if values.is_empty():
		return null
	for key: Variant in overrides:
		values[key] = overrides[key]
	return ModeRow.from_row(values)


## Returns the checked-row dictionary `ModeRow.from_row` takes for `mode_id`; empty when unknown.
static func row_values(mode_id: StringName) -> Dictionary:
	match mode_id:
		&"boot":
			return _values(mode_id, "base", "stopped", &"blocked", [&"launch"], false, 100)
		&"loading":
			return _values(mode_id, "base", "stopped", &"blocked",
					[&"boot", &"title", &"pause", &"defeat", &"crossing"], false, 100)
		&"exploring":
			return _values(mode_id, "base", "running", &"exploring", [&"loading"], true, 100)
		&"title":
			return _values(mode_id, "base", "stopped", &"menu",
					[&"boot", &"loading", &"pause", &"defeat"], false, 100)
		&"pause":
			var pause: Dictionary = _values(mode_id, "overlay", "stopped", &"menu",
					[&"any_with_pause_menu"], false, 60)
			pause["choices"] = [&"resume", &"quit"]
			return pause
		&"defeat":
			var defeat: Dictionary = _values(mode_id, "overlay", "staged", &"",
					[&"exploring"], false, 90)
			defeat["phases"] = [&"watching", &"menu"]
			defeat["phase_contexts"] = [&"watching", &"menu"]
			defeat["phase_plates"] = [true, false]
			defeat["choices"] = [&"try_again", &"quit"]
			return defeat
		&"notice":
			return _values(mode_id, "overlay", "stopped", &"menu", [&"any_but_boot"], false, 95)
		&"crossing":
			return _values(mode_id, "overlay", "stopped", &"blocked", [&"exploring"], false, 80)
		&"staged":
			return _values(mode_id, "overlay", "staged", &"watching", [&"exploring"], true, 70)
		&"conversation":
			return _values(mode_id, "overlay", "stopped", &"conversation", [&"exploring"], false, 50)
		&"service":
			return _values(mode_id, "overlay", "stopped", &"menu", [&"conversation"], false, 40)
	return {}


## Returns the rows of `ids`, in that order.
static func rows(ids: Array[StringName]) -> Array[ModeRow]:
	var made: Array[ModeRow] = []
	for id: StringName in ids:
		made.append(row(id))
	return made


## Returns the combat room's six rows (rule 11).
static func combat_room() -> Array[ModeRow]:
	var ids: Array[StringName] = [&"boot", &"loading", &"exploring", &"pause", &"defeat", &"notice"]
	return rows(ids)


## Returns the combat room's rows, a test Title and the four test overlays.
static func every_row() -> Array[ModeRow]:
	var ids: Array[StringName] = [&"boot", &"loading", &"exploring", &"pause", &"defeat", &"notice",
			&"title", &"conversation", &"service", &"staged", &"crossing"]
	return rows(ids)


## Returns a sealed `FlowTuning` with the GDD's values (Tuning Knobs); `overrides` replaces named
## knobs.
static func tuning(overrides: Dictionary = {}) -> FlowTuning:
	var values: Dictionary = tuning_values()
	for key: Variant in overrides:
		values[key] = overrides[key]
	return FlowTuning.from_row(values)


## Returns the checked-row dictionary `FlowTuning.from_row` takes, the GDD's values.
static func tuning_values() -> Dictionary:
	return {
		"max_world_step": 0.10,
		"slow_max_duration": 1.0,
		"resume_delay": 0.0,
		"max_stack_depth": 6,
		"loading_stall_time": 30.0,
		"party_down_hold": 1.5,
	}


static func _values(mode_id: StringName, kind: String, level: String, context: StringName,
		entered_from: Array[StringName], pause_menu: bool, priority: int) -> Dictionary:
	return {
		"mode_id": mode_id,
		"kind": StringName(kind),
		"level": StringName(level),
		"context": context,
		"phases": [] as Array[StringName],
		"phase_contexts": [] as Array[StringName],
		"phase_plates": [] as Array[bool],
		"entered_from": entered_from,
		"pause_menu": pause_menu,
		"priority": priority,
		"choices": [] as Array[StringName],
	}


## Returns the JSON text of `flow_tuning` with the GDD's values; `overrides` replaces named knobs.
static func tuning_json(overrides: Dictionary = {}) -> String:
	var knobs: Dictionary = tuning_values()
	for key: Variant in overrides:
		knobs[key] = overrides[key]
	return JSON.stringify({"schema": 1, "knobs": knobs})


## Returns one `flow_modes` row as a JSON-ready dictionary (words as strings), for `mode_id`.
static func row_json(mode_id: StringName) -> Dictionary:
	var values: Dictionary = row_values(mode_id)
	var out: Dictionary = {}
	for key: Variant in values:
		var value: Variant = values[key]
		if key == "context" and value == &"":
			continue  # a mode with phases states no context of its own
		if value is Array:
			var items: Array = []
			for item: Variant in value:
				items.append(String(item) if item is StringName else item)
			out[key] = items
		elif value is StringName:
			out[key] = String(value)
		else:
			out[key] = value
	return out


## Returns the JSON text of `flow_modes` holding `rows` (dictionaries from `row_json`).
static func modes_json(rows_in: Array) -> String:
	return JSON.stringify({"schema": 1, "rows": rows_in})


## Returns the JSON text of `flow_options`: the one shipped row, `flow.pause_on_focus_loss`.
static func options_json() -> String:
	return JSON.stringify({"schema": 1, "rows": [
			{"id": "flow.pause_on_focus_loss", "kind": "flag", "default_flag": true}]})


## Returns `path -> text` for the three flow files: the GDD's knobs and the rows of `ids`
## (default: the combat room's six).
static func files(ids: Array[StringName] = [], overrides: Dictionary = {}) -> Dictionary:
	var use: Array[StringName] = ids
	if use.is_empty():
		use = [&"boot", &"loading", &"exploring", &"pause", &"defeat", &"notice"]
	var listed: Array = []
	for id: StringName in use:
		listed.append(row_json(id))
	return {
		DataFixtures.path_of(&"flow", &"flow_tuning"): tuning_json(overrides),
		DataFixtures.path_of(&"flow", &"flow_modes"): modes_json(listed),
		DataFixtures.path_of(&"flow", &"flow_options"): options_json(),
	}
