## Input story 021 (TR-input-014; AC-21 controller half, AC-50 third clause; rule 18; ADR-0009
## Decision 8): the active pad going away cancels what is held and is announced once; the device
## stays the controller; on its return held buttons wait.
extends "res://tests/support/test_case.gd"

var _lost: int = 0
var _returned: int = 0


func _on_lost() -> void:
	_lost += 1


func _on_returned() -> void:
	_returned += 1


func _rig() -> InputRig:
	var defs: Array[ActionDef] = InputDefs.defaults()
	defs.append_array(InputDefs.move_and_look())
	var rig: InputRig = InputRig.new(scene_root, defs, InputDefs.tuning(), InputOptions.new())
	rig.host.pads = [0] as Array[int]
	rig.system.controller_lost.connect(_on_lost)
	rig.system.controller_returned.connect(_on_returned)
	rig.frame()
	return rig


func test_the_left_stick_forward_then_the_pad_gone_stops_move_and_announces_once() -> void:
	var rig: InputRig = _rig()
	rig.axis(JOY_AXIS_LEFT_Y, -1.0)
	rig.frame()
	assert_true(rig.system.move().y < -0.9)
	rig.host.pads = [] as Array[int]
	rig.frame()

	assert_eq(rig.system.move(), Vector2.ZERO)
	assert_eq(_lost, 1)
	assert_eq(rig.system.active_device(), InputCode.DeviceKind.PAD)
	rig.frame()
	assert_eq(_lost, 1, "once")
	assert_eq(_returned, 0)


func test_a_held_action_is_cancelled_by_the_loss() -> void:
	var rig: InputRig = _rig()
	rig.button(JOY_BUTTON_LEFT_STICK, true)
	assert_eq(rig.frame(), ["walk_slowly:0"])
	rig.host.pads = [] as Array[int]

	assert_eq(rig.frame(), ["walk_slowly:2"])
	assert_false(rig.system.is_down(&"walk_slowly"))


func test_the_button_held_through_the_return_waits_until_let_go_and_pressed_again() -> void:
	var rig: InputRig = _rig()
	rig.button(JOY_BUTTON_A, true)
	assert_eq(rig.frame(), ["use:0"])
	rig.host.pads = [] as Array[int]
	assert_eq(rig.frame(), ["use:2"])
	rig.host.pads = [0] as Array[int]
	rig.host.buttons_down = {0: [JOY_BUTTON_A]}
	assert_eq(rig.frame(), [], "held: fires nothing")
	assert_eq(_returned, 1)
	rig.frame()
	assert_eq(_returned, 1, "once")
	rig.button(JOY_BUTTON_A, false)
	assert_eq(rig.frame(), [], "its release is no release")
	rig.button(JOY_BUTTON_A, true)
	assert_eq(rig.frame(), ["use:0"])


func test_a_button_let_go_while_the_pad_was_away_does_not_wait() -> void:
	var rig: InputRig = _rig()
	rig.button(JOY_BUTTON_A, true)
	rig.frame()
	rig.host.pads = [] as Array[int]
	rig.frame()
	rig.host.pads = [0] as Array[int]
	rig.frame()
	rig.button(JOY_BUTTON_A, true)

	assert_eq(rig.frame(), ["use:0"])


func test_a_stick_held_forward_through_the_return_counts_after_a_new_reading() -> void:
	var rig: InputRig = _rig()
	rig.axis(JOY_AXIS_LEFT_Y, -1.0)
	rig.frame()
	rig.host.pads = [] as Array[int]
	rig.frame()
	rig.host.pads = [0] as Array[int]
	rig.frame()
	assert_eq(rig.system.move(), Vector2.ZERO, "the old reading went with the pad")
	rig.axis(JOY_AXIS_LEFT_Y, -1.0)
	rig.frame()
	assert_true(rig.system.move().y < -0.9)


func test_the_loss_of_the_pad_while_keys_are_active_is_not_announced() -> void:
	var rig: InputRig = _rig()
	rig.button(JOY_BUTTON_A, true)
	rig.frame()
	rig.key(KEY_W, true)
	rig.frame()
	assert_eq(rig.system.active_device(), InputCode.DeviceKind.KEYS_MOUSE)
	rig.host.pads = [] as Array[int]
	rig.frame()

	assert_eq(_lost, 0)
	assert_eq(rig.system.move(), Vector2(0.0, -1.0), "the keys still move")
	rig.host.pads = [0] as Array[int]
	rig.frame()
	assert_eq(_returned, 0)


func test_another_pad_gone_is_forgotten_without_a_word() -> void:
	var rig: InputRig = _rig()
	rig.host.pads = [0, 1] as Array[int]
	rig.frame()
	rig.axis(JOY_AXIS_LEFT_X, 1.0, 1)
	rig.frame()
	rig.axis(JOY_AXIS_LEFT_Y, -1.0, 0)
	rig.frame()
	rig.host.pads = [0] as Array[int]
	rig.frame()

	assert_eq(_lost, 0)
	assert_eq(rig.system.active_device(), InputCode.DeviceKind.PAD)


func test_a_pad_there_at_the_first_step_has_its_down_buttons_wait() -> void:
	var defs: Array[ActionDef] = InputDefs.defaults()
	var rig: InputRig = InputRig.new(scene_root, defs, InputDefs.tuning(), InputOptions.new())
	rig.host.pads = [0] as Array[int]
	rig.host.buttons_down = {0: [JOY_BUTTON_A]}
	rig.button(JOY_BUTTON_A, true)

	assert_eq(rig.frame(), [], "held since before Boot: fires nothing")
	rig.button(JOY_BUTTON_A, false)
	rig.frame()
	rig.button(JOY_BUTTON_A, true)
	assert_eq(rig.frame(), ["use:0"])
