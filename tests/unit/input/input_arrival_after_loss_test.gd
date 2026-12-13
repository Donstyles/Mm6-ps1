## Input story 021 follow-up (Lead rulings 2026-12-13, item 4; ADR-0009 Decision 8; GDD rules 9 and
## 18): after the active controller is lost, the first meaningful input from any device emits
## `input_arrived_after_loss` once.
extends "res://tests/support/test_case.gd"

var _arrived: int = 0
var _lost: int = 0
var _log: Array[String] = []


func _on_arrived() -> void:
	_arrived += 1
	_log.append("arrived")


func _on_lost() -> void:
	_lost += 1
	_log.append("lost")


func _on_returned() -> void:
	_log.append("returned")


func _rig() -> InputRig:
	var defs: Array[ActionDef] = InputDefs.defaults()
	defs.append_array(InputDefs.move_and_look())
	var rig: InputRig = InputRig.new(scene_root, defs, InputDefs.tuning(), InputOptions.new())
	rig.host.pads = [0] as Array[int]
	rig.system.controller_lost.connect(_on_lost)
	rig.system.controller_returned.connect(_on_returned)
	rig.system.input_arrived_after_loss.connect(_on_arrived)
	rig.button(JOY_BUTTON_A, true)
	rig.frame()
	rig.button(JOY_BUTTON_A, false)
	rig.frame()
	return rig


func _lose(rig: InputRig) -> void:
	rig.host.pads = [] as Array[int]
	rig.frame()


func test_the_first_key_after_a_loss_emits_once_and_the_next_does_not() -> void:
	var rig: InputRig = _rig()
	_lose(rig)
	assert_eq(_lost, 1)
	assert_eq(_arrived, 0, "the loss alone is not input")

	rig.key(KEY_E, true)
	rig.frame()
	assert_eq(_arrived, 1)
	rig.key(KEY_E, false)
	rig.key(KEY_E, true)
	rig.frame()
	rig.frame()
	assert_eq(_arrived, 1, "once")


func test_nothing_is_emitted_without_a_loss() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_E, true)
	rig.button(JOY_BUTTON_A, true)
	rig.frame()
	rig.frame()
	assert_eq(_arrived, 0)


func test_a_pad_coming_back_is_not_input_but_its_first_press_is() -> void:
	var rig: InputRig = _rig()
	_lose(rig)
	rig.host.pads = [0] as Array[int]
	rig.frame()
	assert_eq(_log, ["lost", "returned"], "the return alone ends nothing")

	rig.button(JOY_BUTTON_B, true)
	rig.frame()
	assert_eq(_log, ["lost", "returned", "arrived"])


func test_a_stick_inside_the_switch_threshold_is_not_input_and_past_it_is() -> void:
	var rig: InputRig = _rig()
	_lose(rig)
	rig.host.pads = [0] as Array[int]
	rig.axis(JOY_AXIS_LEFT_X, 0.1)
	rig.frame()
	assert_eq(_arrived, 0)
	rig.axis(JOY_AXIS_LEFT_X, 0.9)
	rig.frame()
	assert_eq(_arrived, 1)


func test_mouse_travel_below_the_switch_distance_is_not_input_and_enough_is() -> void:
	var rig: InputRig = _rig()
	_lose(rig)
	rig.mouse_move(Vector2(5.0, 0.0))
	rig.frame()
	assert_eq(_arrived, 0)
	rig.mouse_move(Vector2(200.0, 0.0))
	rig.frame()
	assert_eq(_arrived, 1)


func test_a_wheel_notch_is_input() -> void:
	var rig: InputRig = _rig()
	_lose(rig)
	rig.wheel(true)
	rig.frame()
	assert_eq(_arrived, 1)


func test_a_second_loss_owes_a_second_arrival() -> void:
	var rig: InputRig = _rig()
	_lose(rig)
	rig.key(KEY_E, true)
	rig.frame()
	assert_eq(_arrived, 1)
	rig.host.pads = [0] as Array[int]
	rig.button(JOY_BUTTON_X, true)
	rig.frame()
	assert_eq(rig.system.active_device(), InputCode.DeviceKind.PAD)
	_lose(rig)
	assert_eq(_lost, 2)
	rig.mouse_button(MOUSE_BUTTON_LEFT, true)
	rig.frame()
	assert_eq(_arrived, 2)


func test_a_loss_and_the_next_input_in_one_frame_announce_in_that_order() -> void:
	var rig: InputRig = _rig()
	rig.host.pads = [] as Array[int]
	rig.key(KEY_E, true)
	rig.frame()
	assert_eq(_log, ["lost", "arrived"])
