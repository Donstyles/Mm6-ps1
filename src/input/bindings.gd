## The live bindings: defaults from the `ActionDef`s, then the player's saved rows (GDD rules 5 to
## 8, ADR-0009 Decisions 9 and 11), then the player's changes at run time through `set_slot` and
## the resets (input story 023), each applied whole or not at all under rule 7.
class_name Bindings
extends RefCounted

## Actions whose keyboard slots are fixed and never offered (ADR-0009 Decision 2, ruling R97).
const FIXED_KEYS_ACTIONS: Array[StringName] = [&"delete"]
## Actions that may never hold a key that types a character (ruling R55).
const NO_TYPING_KEY_ACTIONS: Array[StringName] = [&"delete"]
## The only actions that may hold the mouse's movement (rule 7, ruling R56).
const MOUSE_MOTION_ACTIONS: Array[StringName] = [&"look"]

const _DEVICE_WORDS: Array[String] = ["keys", "pad"]

var _defs: Dictionary = {}  # StringName -> ActionDef
var _order: Array[StringName] = []
var _slots: Dictionary = {}  # StringName -> Array of four Array[int]: keys 1, keys 2, pad 1, pad 2
var _defaults: Dictionary = {}
var _lookup: Dictionary = {}  # context -> {code -> action}
var _host: InputHost
var _logger: Log
var _revision: int = 0  # counts every change set_slot or a reset made


## Builds the default bindings of `defs`.
func _init(defs: Array[ActionDef], host: InputHost, logger: Log) -> void:
	_host = host
	_logger = logger
	for def: ActionDef in defs:
		_defs[def.id] = def
		_order.append(def.id)
		var list: Array = [def.keys_1.duplicate(), def.keys_2.duplicate(), def.pad_1.duplicate(), def.pad_2.duplicate()]
		_slots[def.id] = list
		_defaults[def.id] = [def.keys_1.duplicate(), def.keys_2.duplicate(), def.pad_1.duplicate(), def.pad_2.duplicate()]
	_rebuild()


## Applies the saved `rows` in order (rule 7). A row naming no action, a device other than
## `keys` or `pad`, a slot outside 1 to 2, an input that does not parse or does not fit the
## action, a reserved input, a clash, or that leaves an essential action unbound is dropped
## alone and logged; its slot keeps its default. A new action whose default the player gave
## away is left unbound and marked in `marked`; an essential one keeps its default and the
## other action loses the input and is marked. Returns true when a notice is owed (something
## was marked).
func apply_saved(rows: Array[Dictionary], marked: Array[StringName]) -> bool:
	var valid: Array[Dictionary] = []
	for index: int in rows.size():
		var parsed: Dictionary = _parse_row(rows[index], index)
		if not parsed.is_empty():
			valid.append(parsed)
	var touched: Dictionary = {}  # "action|slot index" -> index in valid of the last row
	for i: int in valid.size():
		touched["%s|%d" % [valid[i]["action"], valid[i]["slot_index"]]] = i
	var kept: Array[Dictionary] = []
	for i: int in valid.size():
		var row: Dictionary = valid[i]
		if _apply_row(row, i, touched, marked):
			kept.append(row)
	_drop_unbound_essentials(kept, marked)
	_rebuild()
	return not marked.is_empty()


## The action that `code` drives in `context`, or `&""`.
func action_for(context: StringName, code: int) -> StringName:
	var by_code: Dictionary = _lookup.get(context, {})
	return by_code.get(code, &"")


## Fills `out` with one slot (`index` 1 or 2) of `action` on `device`; empty for no such action.
func slot(action: StringName, device: InputCode.DeviceKind, index: int, out: Array[int]) -> void:
	out.clear()
	if _slots.has(action) and index >= 1 and index <= 2:
		out.append_array(_slots[action][int(device) * 2 + index - 1])


## Fills `out` with slot 1, slot 2 and the reserved inputs of `action` on `device`.
func bound(action: StringName, device: InputCode.DeviceKind, out: Array[int]) -> void:
	out.clear()
	if not _slots.has(action):
		return
	out.append_array(_slots[action][int(device) * 2])
	out.append_array(_slots[action][int(device) * 2 + 1])
	var def: ActionDef = _defs[action]
	out.append_array(def.reserved_pad if device == InputCode.DeviceKind.PAD else def.reserved_keys)


## Sets slot `index` (1 or 2) of `action` on `device` to `codes` under rule 7, whole or not at all,
## and fills `out`: APPLIED; SWAPPED (the action that held an input now takes this slot's old
## inputs) or TAKEN (this slot was empty, so the other loses the input), naming that action; or
## REFUSED with a `Why`, nothing changed and a line logged. Checks, in order: RESERVED,
## OTHER_SLOT, NOT_FOR_ACTION, TYPING_KEY, FIXED, REPEATED_DIRECTION, then the clash, NEW_CLASH
## (ruling R54) and ESSENTIAL (reserved inputs count as bindings).
func set_slot(action: StringName, device: InputCode.DeviceKind, index: int, codes: Array[int], out: RebindResult) -> void:
	out.outcome = RebindResult.Outcome.APPLIED
	out.why = RebindResult.Why.NONE
	out.other_action = &""
	if not _defs.has(action) or index < 1 or index > 2:
		_refuse(out, RebindResult.Why.NOT_FOR_ACTION, &"", action, "no such action or slot")
		return
	var def: ActionDef = _defs[action]
	var at: int = int(device) * 2 + index - 1
	var why: RebindResult.Why = _first_fault(def, device, at, codes, out)
	if why != RebindResult.Why.NONE:
		_refuse(out, why, out.other_action, action, "rule 7")
		return
	var old: Array[int] = []
	old.assign(_slots[action][at])
	if old == codes:
		return  # nothing to change
	var trial: Dictionary = {action: _copy_slots(action)}  # action -> its four slots as they would be
	(trial[action] as Array)[at] = codes.duplicate()
	var moved: Array = []  # [action, slot index] pairs that took this slot's old inputs
	var first_other: StringName = &""
	var swapped: bool = false
	for position: int in codes.size():
		var code: int = codes[position]
		if old.has(code):
			continue
		for other: StringName in _order:
			if other == action or not _share_context(def, _defs[other]):
				continue
			for other_at: int in range(int(device) * 2, int(device) * 2 + 2):
				if not trial.has(other):
					trial[other] = _copy_slots(other)
				var held: Array = (trial[other] as Array)[other_at]
				var found: int = held.find(code)
				if found < 0:
					continue
				if first_other == &"":
					first_other = other
				var other_def: ActionDef = _defs[other]
				if not old.is_empty() and held.size() == 1 and InputSchema.slot_fault(other_def.shape, old, device) == "":
					(trial[other] as Array)[other_at] = old.duplicate()
					moved.append([other, other_at])
					swapped = true
				elif not old.is_empty() and held.size() == codes.size() and old.size() == codes.size() and not held.has(old[position]):
					held[found] = old[position]
					moved.append([other, other_at])
					swapped = true
				else:
					held.clear()  # the other loses the input; a slot of several inputs is no longer whole
	for pair: Array in moved:
		var blocker: StringName = _new_clash(pair[0], pair[1], trial)
		if blocker != &"":
			_refuse(out, RebindResult.Why.NEW_CLASH, blocker, action, "the moved action %s would clash with %s" % [pair[0], blocker])
			return
	for touched: StringName in trial:
		if _leaves_unbound(touched, device, trial[touched]):
			_refuse(out, RebindResult.Why.ESSENTIAL, touched, action, "it leaves %s unbound" % touched)
			return
	for touched: StringName in trial:
		_slots[touched] = trial[touched]
	if first_other != &"":
		out.outcome = RebindResult.Outcome.SWAPPED if swapped else RebindResult.Outcome.TAKEN
		out.other_action = first_other
	_revision += 1
	_rebuild()


## Puts every slot of `action` back to its default, each through `set_slot` (rule 7); a slot whose
## default would break rule 7 now is left as it is and logged.
func reset_action(action: StringName) -> void:
	if not _defs.has(action):
		return
	var result: RebindResult = RebindResult.new()
	var codes: Array[int] = []
	for at: int in 4:
		codes.assign(_defaults[action][at])
		set_slot(action, (at >> 1) as InputCode.DeviceKind, (at & 1) + 1, codes, result)


## Puts every slot on `device` back to its default; the defaults hold rule 7 (the data's check).
func reset_device(device: InputCode.DeviceKind) -> void:
	var changed: bool = false
	for id: StringName in _order:
		for at: int in [int(device) * 2, int(device) * 2 + 1]:
			if _slots[id][at] != _defaults[id][at]:
				_slots[id][at] = (_defaults[id][at] as Array).duplicate()
				changed = true
	if changed:
		_revision += 1
		_rebuild()


## Puts every slot on both devices back to its default.
func reset_all() -> void:
	var before: int = _revision
	reset_device(InputCode.DeviceKind.KEYS_MOUSE)
	reset_device(InputCode.DeviceKind.PAD)
	if _revision > before + 1:
		_revision = before + 1  # one reset is one change


## Counts the changes `set_slot` and the resets have made; a caller compares two readings.
func revision() -> int:
	return _revision


## Fills `out` with one row for each slot that differs from the defaults.
func saved_rows(out: Array[Dictionary]) -> void:
	out.clear()
	for id: StringName in _order:
		for index: int in 4:
			var codes: Array = _slots[id][index]
			if codes == _defaults[id][index]:
				continue
			var texts: Array = []
			for code: int in codes:
				texts.append(InputCode.to_text(code))
			out.append({"action": String(id), "device": _DEVICE_WORDS[index >> 1], "slot": (index & 1) + 1, "inputs": texts})


# The first rule-7 fault of `codes` alone, or NONE; `out.other_action` names a reserving action.
func _first_fault(def: ActionDef, device: InputCode.DeviceKind, at: int, codes: Array[int], out: RebindResult) -> RebindResult.Why:
	for other: StringName in _order:
		var other_def: ActionDef = _defs[other]
		var reserved: Array[int] = other_def.reserved_pad if device == InputCode.DeviceKind.PAD else other_def.reserved_keys
		for code: int in codes:
			if reserved.has(code):
				out.other_action = other
				return RebindResult.Why.RESERVED
	var other_slot: Array = _slots[def.id][at ^ 1]
	for code: int in codes:
		if other_slot.has(code):
			out.other_action = def.id
			return RebindResult.Why.OTHER_SLOT
	if InputSchema.slot_fault(def.shape, codes, device) != "":
		return RebindResult.Why.NOT_FOR_ACTION
	for code: int in codes:
		var single: RebindResult.Why = input_fault(def.id, code)
		if single != RebindResult.Why.NONE:
			return single
	if device == InputCode.DeviceKind.KEYS_MOUSE and FIXED_KEYS_ACTIONS.has(def.id):
		return RebindResult.Why.FIXED
	for i: int in codes.size():
		if codes.find(codes[i]) != i:
			return RebindResult.Why.REPEATED_DIRECTION
	return RebindResult.Why.NONE


## The rule-7 fault of the one input `code` for `action`, whatever slot it goes in: NOT_FOR_ACTION
## for the mouse's movement outside `look` or the wheel on a pair, directions or held action;
## TYPING_KEY for a key that types on `delete` (ruling R55); else NONE. Capture asks it of each
## input as it comes (rule 8), `set_slot` of each input it is given.
func input_fault(action: StringName, code: int) -> RebindResult.Why:
	var def: ActionDef = _defs.get(action)
	if def == null:
		return RebindResult.Why.NOT_FOR_ACTION
	var kind: InputCode.Kind = InputCode.kind_of(code)
	if kind == InputCode.Kind.MOUSE_MOTION and not MOUSE_MOTION_ACTIONS.has(action):
		return RebindResult.Why.NOT_FOR_ACTION
	if kind == InputCode.Kind.WHEEL and def.shape != ActionDef.Shape.BUTTON and def.shape != ActionDef.Shape.ONE_AXIS:
		return RebindResult.Why.NOT_FOR_ACTION  # the wheel for a pair, directions or held action
	if kind == InputCode.Kind.KEY and NO_TYPING_KEY_ACTIONS.has(action) and _host != null and _host.types_character((code & 0xFFFFFF) as Key):
		return RebindResult.Why.TYPING_KEY
	return RebindResult.Why.NONE


## True when `code` is a reserved input of some action (rule 6).
func is_reserved(code: int) -> bool:
	for id: StringName in _order:
		var def: ActionDef = _defs[id]
		if def.reserved_keys.has(code) or def.reserved_pad.has(code):
			return true
	return false


## Fills `out` with the actions that fire in `context`, in table order.
func actions_in(context: StringName, out: Array[StringName]) -> void:
	out.clear()
	for id: StringName in _order:
		if (_defs[id] as ActionDef).contexts.has(context):
			out.append(id)


## True when `action` is one of the actions.
func has_action(action: StringName) -> bool:
	return _defs.has(action)


## How many buttons fill one slot of `action` (rule 7): 1 for a button or held action, 2 for one
## axis (`scroll`), 4 for a pair or directions.
func buttons_per_slot(action: StringName) -> int:
	var def: ActionDef = _defs.get(action)
	if def == null or def.shape == ActionDef.Shape.BUTTON or def.shape == ActionDef.Shape.HELD:
		return 1
	return 2 if def.shape == ActionDef.Shape.ONE_AXIS else 4


func _refuse(out: RebindResult, why: RebindResult.Why, other: StringName, action: StringName, detail: String) -> void:
	out.outcome = RebindResult.Outcome.REFUSED
	out.why = why
	out.other_action = other
	_logger.info(&"input", "binding change of %s refused (%s): %s" % [action, RebindResult.Why.keys()[why], detail])


func _copy_slots(action: StringName) -> Array:
	var copy: Array = []
	for list: Array in _slots[action]:
		copy.append(list.duplicate())
	return copy


# The third action that holds one of the inputs `moved` took, in a context `moved` lives in.
func _new_clash(moved: StringName, moved_at: int, trial: Dictionary) -> StringName:
	var taken: Array = (trial[moved] as Array)[moved_at]
	var first: int = (moved_at >> 1) * 2
	for third: StringName in _order:
		if third == moved or not _share_context(_defs[moved], _defs[third]):
			continue
		var slots: Array = trial[third] if trial.has(third) else _slots[third]
		for third_at: int in [first, first + 1]:
			for code: int in taken:
				if (slots[third_at] as Array).has(code):
					return third
	return &""


# True when `action` is essential on `device` and `slots` leave it with nothing, reserved included.
func _leaves_unbound(action: StringName, device: InputCode.DeviceKind, slots: Array) -> bool:
	var def: ActionDef = _defs[action]
	var essential: bool = def.essential_pad if device == InputCode.DeviceKind.PAD else def.essential_keys
	if not essential:
		return false
	var reserved: Array[int] = def.reserved_pad if device == InputCode.DeviceKind.PAD else def.reserved_keys
	return reserved.is_empty() and (slots[int(device) * 2] as Array).is_empty() and (slots[int(device) * 2 + 1] as Array).is_empty()


func _parse_row(row: Dictionary, index: int) -> Dictionary:
	var action: StringName = StringName(str(row.get("action", "")))
	if not _defs.has(action):
		return _drop(index, "no action '%s'" % action)
	var device_at: int = _DEVICE_WORDS.find(str(row.get("device", "")))
	if device_at < 0:
		return _drop(index, "device '%s' is not keys or pad" % row.get("device", ""))
	var slot_value: Variant = row.get("slot")
	if typeof(slot_value) not in [TYPE_INT, TYPE_FLOAT] or int(slot_value) < 1 or int(slot_value) > 2 or float(slot_value) != float(int(slot_value)):
		return _drop(index, "slot %s is not 1 or 2" % str(slot_value))
	var inputs: Variant = row.get("inputs")
	if typeof(inputs) != TYPE_ARRAY or (inputs as Array).size() > 4:
		return _drop(index, "inputs is not a list of at most four")
	var codes: Array[int] = []
	for text: Variant in inputs:
		var code: int = InputCode.from_text(str(text))
		if typeof(text) != TYPE_STRING or code == InputCode.NONE:
			return _drop(index, "input '%s' does not parse" % str(text))
		codes.append(code)
	var device: InputCode.DeviceKind = device_at as InputCode.DeviceKind
	var fault: String = InputSchema.slot_fault((_defs[action] as ActionDef).shape, codes, device)
	if fault != "":
		return _drop(index, "inputs do not fit %s: %s" % [action, fault])
	for other: StringName in _order:
		var def: ActionDef = _defs[other]
		var reserved: Array[int] = def.reserved_pad if device == InputCode.DeviceKind.PAD else def.reserved_keys
		for code: int in codes:
			if reserved.has(code):
				return _drop(index, "%s is reserved" % InputCode.to_text(code))
	return {"action": action, "device": device, "slot_index": device_at * 2 + int(slot_value) - 1, "codes": codes, "index": index}


func _drop(index: int, why: String) -> Dictionary:
	_logger.warn(&"input", "saved binding row %d dropped: %s" % [index, why])
	return {}


# Applies one valid row; false (and the slot back at its default) when it breaks rule 7.
func _apply_row(row: Dictionary, i: int, touched: Dictionary, marked: Array[StringName]) -> bool:
	var action: StringName = row["action"]
	var slot_index: int = row["slot_index"]
	var codes: Array[int] = row["codes"]
	var device: InputCode.DeviceKind = row["device"]
	var def: ActionDef = _defs[action]
	var lost: Array[int] = []
	for code: int in codes:
		for other: StringName in _order:
			if other == action or not _share_context(def, _defs[other]):
				continue
			for other_index: int in range(int(device) * 2, int(device) * 2 + 2):
				if not (_slots[other][other_index] as Array).has(code):
					continue
				var later: int = int(touched.get("%s|%d" % [other, other_index], -1))
				if later > i:
					continue  # that row moves it away
				if later >= 0 and later < i:
					_logger.warn(&"input", "saved binding row %d dropped: %s is already given to %s" % [row["index"], InputCode.to_text(code), other])
					return false
				var other_def: ActionDef = _defs[other]
				var essential: bool = other_def.essential_pad if device == InputCode.DeviceKind.PAD else other_def.essential_keys
				if essential:
					lost.append(code)
					_mark(marked, action)
				else:
					(_slots[other][other_index] as Array).clear()
					_mark(marked, other)
	var kept: Array[int] = []
	for code: int in codes:
		if not lost.has(code):
			kept.append(code)
	if not lost.is_empty() and InputSchema.slot_fault(def.shape, kept, device) != "":
		kept = []
	_slots[action][slot_index] = kept
	return true


func _drop_unbound_essentials(kept: Array[Dictionary], marked: Array[StringName]) -> void:
	for id: StringName in _order:
		var def: ActionDef = _defs[id]
		for device: int in 2:
			var essential: bool = def.essential_pad if device == 1 else def.essential_keys
			if not essential:
				continue
			var list: Array[int] = []
			bound(id, device as InputCode.DeviceKind, list)
			if not list.is_empty():
				continue
			for row: Dictionary in kept:
				if row["action"] == id and int(row["slot_index"]) >> 1 == device:
					_slots[id][row["slot_index"]] = (_defaults[id][row["slot_index"]] as Array).duplicate()
					_logger.warn(&"input", "saved binding row %d dropped: it leaves %s unbound" % [row["index"], id])


func _mark(marked: Array[StringName], action: StringName) -> void:
	if not marked.has(action):
		marked.append(action)


func _share_context(a: ActionDef, b: ActionDef) -> bool:
	for context: StringName in a.contexts:
		if b.contexts.has(context):
			return true
	return false


func _rebuild() -> void:
	_lookup.clear()
	for id: StringName in _order:
		var def: ActionDef = _defs[id]
		var codes: Array[int] = []
		for index: int in 4:
			codes.append_array(_slots[id][index])
		codes.append_array(def.reserved_keys)
		codes.append_array(def.reserved_pad)
		for context: StringName in def.contexts:
			if not _lookup.has(context):
				_lookup[context] = {}
			for code: int in codes:
				_lookup[context][code] = id


## True when `action` is a button or held action (not an axis pair or direction set).
func is_button(action: StringName) -> bool:
	var def: ActionDef = _defs.get(action)
	return def != null and (def.shape == ActionDef.Shape.BUTTON or def.shape == ActionDef.Shape.HELD)


## True when `action` exists and fires in `context`.
func fires_in(action: StringName, context: StringName) -> bool:
	var def: ActionDef = _defs.get(action)
	return def != null and def.contexts.has(context)
