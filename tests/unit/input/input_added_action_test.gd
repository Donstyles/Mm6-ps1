## Input story 025 (TR-input-015; GDD rule 19, AC-22; ADR-0009 Decision 10): an action another
## system adds as one data row, with no change to `src/input/`, is listed with its defaults, fires
## in its context, can be rebound, and a clash in its context gives AC-07's swap.
extends "res://tests/support/test_case.gd"

const KEYS: InputCode.DeviceKind = InputCode.DeviceKind.KEYS_MOUSE
const PAD: InputCode.DeviceKind = InputCode.DeviceKind.PAD
const ADDED: StringName = &"test_wave"
const ADDED_KEY: String = "key:G"
const ADDED_PAD: String = "pad:right_stick_click"

var _rig: InputRig
var _result: RebindResult


func before_each() -> void:
	var defs: Array[ActionDef] = InputDefs.shipped()
	var row: Dictionary = ActionDefs.row(String(ADDED), ADDED_KEY, ADDED_PAD)
	row.merge({"reserved_keys": [], "reserved_pad": []})  # the schema's defaults for the fields the row leaves out
	defs.append(ActionDef.from_row(row))
	_rig = InputRig.new(scene_root, defs, InputDefs.tuning(), InputOptions.new())
	_result = RebindResult.new()


func _texts(action: StringName, device: InputCode.DeviceKind) -> Array:
	var codes: Array[int] = []
	_rig.system.bound_inputs(action, device, codes)
	var texts: Array = []
	for code: int in codes:
		texts.append(InputCode.to_text(code))
	return texts


func _codes(text: String) -> Array[int]:
	var out: Array[int] = [InputCode.from_text(text)]
	return out


func _key_tap(context: StringName, key: Key) -> Array:
	_rig.top(context)
	_rig.frame()
	_rig.key(key, true)
	var names: Array = _rig.frame()
	_rig.key(key, false)
	_rig.frame()
	return names


func test_the_added_action_is_listed_with_its_defaults_on_each_device() -> void:
	var rows: Array[Dictionary] = []
	_rig.system.saved_bindings(rows)

	assert_eq(_texts(ADDED, KEYS), [ADDED_KEY])
	assert_eq(_texts(ADDED, PAD), [ADDED_PAD])
	assert_eq(rows.size(), 0, "its defaults are defaults: nothing to save")


func test_the_added_action_fires_in_its_context_only() -> void:
	assert_eq(_key_tap(&"exploring", KEY_G), ["test_wave:0"])
	assert_eq(_key_tap(&"menu", KEY_G), [])


func test_the_added_action_can_be_rebound_and_fires_on_its_new_key() -> void:
	_rig.system.set_slot(ADDED, KEYS, 1, _codes("key:H"), _result)

	assert_eq(_result.outcome, RebindResult.Outcome.APPLIED)
	assert_eq(_texts(ADDED, KEYS), ["key:H"])
	assert_eq(_key_tap(&"exploring", KEY_H), ["test_wave:0"])
	assert_eq(_key_tap(&"exploring", KEY_G), [])


func test_binding_the_added_action_to_an_input_used_in_its_context_swaps_and_names_the_mover() -> void:
	_rig.system.set_slot(ADDED, KEYS, 1, _codes("key:E"), _result)

	assert_eq(_result.outcome, RebindResult.Outcome.SWAPPED)
	assert_eq(_result.other_action, &"use", "the result names the action that moved")
	assert_eq(_texts(ADDED, KEYS), ["key:E"])
	assert_eq(_texts(&"use", KEYS), [ADDED_KEY])
	assert_eq(_key_tap(&"exploring", KEY_E), ["test_wave:0"])
	assert_eq(_key_tap(&"exploring", KEY_G), ["use:0"])
