## Input's data: `input_actions.json` (the actions and their default bindings), `input_knobs.json`
## (the Design knobs) and, later, `input_options.json` (rows into `settings_options`)
## (ADR-0009 Decision 10).
class_name InputSchema
extends Schema

## Every action the code names (GDD rule 4); the actions file is refused when one is missing.
const CODE_ACTIONS: Array[StringName] = [
	&"move", &"look", &"walk_slowly", &"attack", &"quick_spell", &"hero_previous", &"hero_next",
	&"hero_pick_1", &"hero_pick_2", &"hero_pick_3", &"hero_pick_4", &"use", &"free_pointer",
	&"open_hero_menus", &"open_map", &"open_system_menu", &"navigate", &"confirm", &"back",
	&"tab_previous", &"tab_next", &"shown_hero_previous", &"shown_hero_next", &"secondary", &"scroll", &"delete",
]
const _CONTEXTS: Array[StringName] = [&"exploring", &"menu", &"conversation", &"text_entry", &"watching"]
const _SHAPES: Array[StringName] = [&"button", &"held", &"pair", &"one_axis", &"directions"]
const _RELEASE_GAP: float = 0.05
# [press knob, release knob] pairs: the release is held to the press minus the gap.
const _RELEASE_PAIRS: Array = [[&"trig_press", &"trig_release"], [&"stick_press", &"stick_release"]]


## Declares the Input files.
func _init() -> void:
	super(&"input")
	var texts: Array[Variant] = []
	for text: StringName in InputCode.all_texts():
		texts.append(String(text))
	var rows: RowSpec = RowSpec.new()
	rows.ident(&"id")
	rows.word(&"shape", _SHAPES)
	rows.list_of(&"contexts", RowSpec.new().word(&"context", _CONTEXTS), 1, 5)
	rows.text_key(&"name_key")
	rows.flag(&"essential_keys").optional(false)
	rows.flag(&"essential_pad").optional(false)
	for slot: StringName in [&"reserved_keys", &"reserved_pad", &"keys_1", &"keys_2", &"pad_1", &"pad_2"]:
		rows.list_of(slot, RowSpec.new().one_of(&"input", texts), 0, 4).optional([])
	rows.check_row(_check_slots)
	table_file(&"input_actions", 1, true, rows, ActionDef.from_row)
	check_across(_check_actions)

	var knobs: RowSpec = RowSpec.new()
	_knob(knobs, &"dz_outer", 0.80, 1.00, "Outer dead zone (GDD formula 1).")
	_knob(knobs, &"curve_exp_move", 1.0, 3.0, "Response curve exponent for move.")
	_knob(knobs, &"curve_exp_look", 1.0, 3.0, "Response curve exponent for look.")
	_knob(knobs, &"trig_press", 0.10, 0.90, "Trigger pull that presses.")
	_knob(knobs, &"trig_release", 0.05, 0.85, "Trigger pull that releases.")
	_knob(knobs, &"stick_press", 0.30, 0.90, "Stick push that presses a direction.")
	_knob(knobs, &"stick_release", 0.05, 0.85, "Stick push that releases a direction.")
	_knob(knobs, &"switch_stick_min", 0.30, 0.90, "Stick length that switches the active device.")
	_knob(knobs, &"switch_mouse_min", 10.0, 400.0, "Mouse travel that switches the active device.")
	_knob(knobs, &"switch_window", 0.05, 1.00, "Seconds in which mouse travel adds up.")
	_knob(knobs, &"nav_repeat_delay", 0.20, 1.00, "Seconds before navigation repeats.")
	_knob(knobs, &"nav_repeat_interval", 0.03, 0.50, "Seconds between navigation repeats.")
	_knob(knobs, &"capture_stick_min", 0.50, 0.95, "Stick push that Capture takes.")
	_knob(knobs, &"capture_timeout", 3.0, 15.0, "Seconds Capture waits, on the interface clock.")
	knobs.check_row(_hold_releases)
	knobs_file(&"input_knobs", 1, true, knobs, InputTuning.from_row)
	extra_rows_file(&"input_options", 1, true, &"settings_options")


## The spec of the player's bindings file, built after stage 2 from the loaded `actions`
## (ADR-0009 Decision 11): rows keyed by `action`, `device` and `slot`, each field refusing its row.
## `version` is ADR-0015's. The file's name and place belong to the options module.
static func saved_bindings_spec(actions: Array[ActionDef], version: int) -> FileSpec:
	var ids: Array[StringName] = []
	var shapes: Dictionary = {}
	for def: ActionDef in actions:
		ids.append(def.id)
		shapes[def.id] = def.shape
	var texts: Array[Variant] = []
	for text: StringName in InputCode.all_texts():
		texts.append(String(text))
	var rows: RowSpec = RowSpec.new()
	rows.keyed_by([&"action", &"device", &"slot"])
	rows.word(&"action", ids)
	rows.word(&"device", [&"keys", &"pad"])
	rows.whole(&"slot", 1, 2)
	rows.list_of(&"inputs", RowSpec.new().one_of(&"input", texts), 0, 4)
	rows.check_row(func(row: Dictionary, out: CheckSink) -> void:
		var device: InputCode.DeviceKind = InputCode.DeviceKind.PAD if row["device"] == &"pad" else InputCode.DeviceKind.KEYS_MOUSE
		var fault: String = slot_fault(shapes[row["action"]], ActionDef.codes_of(row["inputs"]), device)
		if fault != "":
			out.refuse_row("%s.inputs" % row["action"], fault, row["inputs"]))
	var schema: Schema = Schema.new(&"input")
	return schema.table_file(&"input_bindings", version, false, rows, _keep_row)


# The record of a saved row: the checked row. Rows are read from the file's rows, not records.
static func _keep_row(row: Dictionary) -> SavedRow:
	var record: SavedRow = SavedRow.new()
	record.row = row
	return record


func _knob(knobs: RowSpec, key: StringName, lo: float, hi: float, meaning: String) -> void:
	knobs.number(key, lo, hi).on_bad(Bad.CLAMP).means(meaning).owned_by(&"ADR-0009")


# A release is held to its press value minus the gap (GDD Tuning Knobs).
func _hold_releases(values: Dictionary, out: CheckSink) -> void:
	for pair: Array in _RELEASE_PAIRS:
		var limit: float = float(values[pair[0]]) - _RELEASE_GAP
		if float(values[pair[1]]) > limit:
			out.hold("knobs.%s" % pair[1], "at most %s" % limit, values[pair[1]], limit)
			values[pair[1]] = limit


# Holds each slot to its action's shape and its device (rule 6, rule 7's axis list).
func _check_slots(row: Dictionary, out: CheckSink) -> void:
	var shape: ActionDef.Shape = ActionDef.shape_from_word(row["shape"])
	var id: String = String(row["id"])
	for slot: StringName in [&"keys_1", &"keys_2", &"pad_1", &"pad_2"]:
		var codes: Array[int] = ActionDef.codes_of(row[slot])
		var device: InputCode.DeviceKind = InputCode.DeviceKind.PAD if String(slot).begins_with("pad") else InputCode.DeviceKind.KEYS_MOUSE
		var fault: String = slot_fault(shape, codes, device)
		if fault != "":
			out.refuse_row("%s.%s" % [id, slot], fault, row[slot])
			return
	for slot: StringName in [&"reserved_keys", &"reserved_pad"]:
		var device: InputCode.DeviceKind = InputCode.DeviceKind.PAD if String(slot).ends_with("pad") else InputCode.DeviceKind.KEYS_MOUSE
		for code: int in ActionDef.codes_of(row[slot]):
			if InputCode.device_kind_of(code) != device:
				out.refuse_row("%s.%s" % [id, slot], "inputs of the slot's device", row[slot])
				return


## Returns what is wrong with a slot holding `codes` for an action of `shape` on `device`, or
## the empty string when it fits.
static func slot_fault(shape: ActionDef.Shape, codes: Array[int], device: InputCode.DeviceKind) -> String:
	for code: int in codes:
		if InputCode.device_kind_of(code) != device:
			return "inputs of the slot's device"
	var buttons: int = 0
	var singles: int = 0
	for code: int in codes:
		match InputCode.kind_of(code):
			InputCode.Kind.KEY, InputCode.Kind.MOUSE_BUTTON, InputCode.Kind.WHEEL, InputCode.Kind.PAD_BUTTON, InputCode.Kind.PAD_PULL:
				buttons += 1
			InputCode.Kind.PAD_STICK:
				singles += 1
			InputCode.Kind.MOUSE_MOTION:
				if shape == ActionDef.Shape.PAIR:
					singles += 1
				else:
					return "no mouse movement on this action"
	var size: int = codes.size()
	if size == 0:
		return ""
	match shape:
		ActionDef.Shape.BUTTON, ActionDef.Shape.HELD:
			return "" if size == 1 and buttons == 1 else "one button"
		ActionDef.Shape.PAIR, ActionDef.Shape.DIRECTIONS:
			return "" if (size == 1 and singles == 1) or (size == 4 and buttons == 4) else "one stick or four buttons"
		_:
			return "" if (size == 1 and singles == 1) or (size == 2 and buttons == 2) else "one stick or two buttons"


# The cross-file check: a fault in shipped defaults is a STOP at the first start.
func _check_actions(view: DataView, out: CheckSink) -> void:
	var rows: Array[Dictionary] = view.rows_of_table(&"input_actions")
	var by_id: Dictionary = {}
	for row: Dictionary in rows:
		by_id[row["id"]] = row
	for id: StringName in CODE_ACTIONS:
		if not by_id.has(id):
			out.refuse_file("input_actions.%s" % id, "an action the code names", "missing")
	var held: Dictionary = {}  # action id -> Array[int] every default input, slots and reserved
	for row: Dictionary in rows:
		var id: String = String(row["id"])
		var inputs: Array[int] = []
		for slot: StringName in [&"keys_1", &"keys_2", &"pad_1", &"pad_2"]:
			inputs.append_array(ActionDef.codes_of(row[slot]))
		var reserved: Array[int] = ActionDef.codes_of(row["reserved_keys"])
		reserved.append_array(ActionDef.codes_of(row["reserved_pad"]))
		for code: int in reserved:
			if inputs.has(code):
				out.refuse_file("input_actions.%s" % id, "a reserved input outside the slots", InputCode.to_text(code))
		inputs.append_array(reserved)
		held[id] = inputs
		_check_essential(row, out)
	_check_clashes(rows, held, out)
	# A reserved input in another action's slot.
	for row: Dictionary in rows:
		var reserved_codes: Array[int] = ActionDef.codes_of(row["reserved_keys"])
		reserved_codes.append_array(ActionDef.codes_of(row["reserved_pad"]))
		for other: Dictionary in rows:
			if other == row:
				continue
			for slot: StringName in [&"keys_1", &"keys_2", &"pad_1", &"pad_2"]:
				for code: int in ActionDef.codes_of(other[slot]):
					if reserved_codes.has(code):
						out.refuse_file("input_actions.%s" % other["id"], "no reserved input in a slot", InputCode.to_text(code))


func _check_essential(row: Dictionary, out: CheckSink) -> void:
	var id: String = String(row["id"])
	for device: Array in [["essential_keys", ["keys_1", "keys_2", "reserved_keys"]], ["essential_pad", ["pad_1", "pad_2", "reserved_pad"]]]:
		if not row[device[0]]:
			continue
		var bound: bool = false
		for slot: String in device[1]:
			bound = bound or not (row[slot] as Array).is_empty()
		if not bound:
			out.refuse_file("input_actions.%s" % id, "a default input on the device of an essential action", "none")


func _check_clashes(rows: Array[Dictionary], held: Dictionary, out: CheckSink) -> void:
	for i: int in rows.size():
		for j: int in range(i + 1, rows.size()):
			var a: Dictionary = rows[i]
			var b: Dictionary = rows[j]
			var shared: bool = false
			for context: Variant in a["contexts"]:
				shared = shared or (b["contexts"] as Array).has(context)
			if not shared:
				continue
			for code: int in held[String(a["id"])]:
				if (held[String(b["id"])] as Array).has(code):
					out.refuse_file("input_actions.%s" % a["id"], "no default shared with %s in a common context" % b["id"], InputCode.to_text(code))
