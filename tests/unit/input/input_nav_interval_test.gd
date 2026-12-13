## Lead ruling (kit story 015, ruling 5): `InputActions.nav_repeat_interval()` is a read-only query
## of the seconds between `navigate` repeats; `InputSystem` answers it from `InputTuning`, and
## `ScriptedInputActions` holds a settable value that starts at the shipped one.
extends "res://tests/support/test_case.gd"


func test_the_system_answers_the_tuning_value() -> void:
	var rig: InputRig = InputRig.new(scene_root, InputDefs.defaults(), InputDefs.tuning({"nav_repeat_interval": 0.25}), InputOptions.new())

	assert_almost_eq(rig.system.nav_repeat_interval(), 0.25, 0.0001)


func test_the_scripted_fake_starts_at_the_shipped_value_and_can_be_set() -> void:
	var scripted: ScriptedInputActions = ScriptedInputActions.new()
	assert_almost_eq(scripted.nav_repeat_interval(), InputDefs.knobs_row()["nav_repeat_interval"], 0.0001)

	scripted.set_nav_repeat_interval(0.5)

	assert_almost_eq(scripted.nav_repeat_interval(), 0.5, 0.0001)
