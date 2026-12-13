## Input story 029 (TR-input-021; GDD AC-43; ADR-0009 Validation 31; ADR-0013 Decision 10): with
## every action bound, a pad connected and input held steady, 1,000 steps keep nothing new (the
## object count and static memory do not move), poll the pads once a step and emit no signal.
## A temporary made and freed inside one step is invisible to every monitor; story 029's review
## holds that half.
extends "res://tests/support/test_case.gd"

## Validation 31's run length.
const FRAMES: int = 1000

var _rig: InputRig
var _signals: int = 0


func before_each() -> void:
	_rig = InputRig.new(scene_root, InputDefs.shipped(), InputDefs.tuning(), InputOptions.new())
	_rig.host.pads.assign([0])
	_signals = 0
	_rig.system.system_menu_pressed.connect(_on_signal)
	_rig.system.focus_lost.connect(_on_signal)
	_rig.system.focus_regained.connect(_on_signal)
	_rig.system.controller_lost.connect(_on_signal)
	_rig.system.controller_returned.connect(_on_signal)
	_rig.system.input_arrived_after_loss.connect(_on_signal)
	_rig.system.bindings_changed.connect(_on_signal)
	_rig.system.device_changed.connect(_on_signal_with)
	_rig.system.context_changed.connect(_on_signal_with)
	_rig.system.capture_ended.connect(_on_signal_with)


func _on_signal() -> void:
	_signals += 1


func _on_signal_with(_value: Variant) -> void:
	_signals += 1


# Holds a key, a pad button and a stick for the whole run, then lets one step settle.
func _hold_steady() -> void:
	_rig.step()
	_rig.key(KEY_W, true)
	_rig.button(JOY_BUTTON_A, true)
	_rig.axis(JOY_AXIS_LEFT_X, 0.8)
	_rig.step()
	_rig.step()


func test_ac43_a_thousand_steady_steps_keep_nothing_poll_once_and_emit_nothing() -> void:
	_hold_steady()
	var objects: PackedFloat64Array = PackedFloat64Array()
	var memory: PackedFloat64Array = PackedFloat64Array()
	objects.resize(FRAMES)
	memory.resize(FRAMES)
	_signals = 0
	var polls_before: int = _rig.host.polls
	for index: int in FRAMES:
		_rig.step()
		objects[index] = Performance.get_monitor(Performance.OBJECT_COUNT)
		memory[index] = Performance.get_monitor(Performance.MEMORY_STATIC)
	var objects_moved: int = 0
	var memory_moved: int = 0
	for index: int in FRAMES:
		if objects[index] != objects[0]:
			objects_moved += 1
		if memory[index] != memory[0]:
			memory_moved += 1
	assert_eq(objects_moved, 0, "steps whose object count differs from the first (last %d, first %d)" % [objects[FRAMES - 1], objects[0]])
	assert_eq(memory_moved, 0, "steps whose static memory differs from the first (last %d, first %d)" % [memory[FRAMES - 1], memory[0]])
	assert_eq(_rig.host.polls - polls_before, FRAMES, "connected_pads once a step")
	assert_eq(_signals, 0, "no InputActions signal while nothing changed")
	assert_true(_rig.system.is_down(&"secondary") or _rig.system.move() != Vector2.ZERO, "the held input is still held")
