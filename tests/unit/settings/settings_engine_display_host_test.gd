## Settings story 011 (TR-settings-011): `EngineDisplayHost` is a `DisplayHost` that is a silent
## no-op headless (ADR-0015 Decision 9, R5). The real window is Validation 19's manual evidence.
extends "res://tests/support/test_case.gd"


func test_headless_calls_change_nothing_and_print_no_error() -> void:
	var host: DisplayHost = EngineDisplayHost.new()
	var before: int = DisplayServer.window_get_mode()

	host.set_window_mode(&"fullscreen")
	host.set_vsync(false)
	host.set_window_mode(&"windowed")
	host.set_vsync(true)

	assert_eq(DisplayServer.get_name(), "headless")
	assert_eq(DisplayServer.window_get_mode(), before)


func test_an_unknown_mode_word_is_left_alone() -> void:
	var host: EngineDisplayHost = EngineDisplayHost.new()

	assert_eq(host.mode_for(&"windowed"), DisplayServer.WINDOW_MODE_WINDOWED)
	assert_eq(host.mode_for(&"fullscreen"), DisplayServer.WINDOW_MODE_FULLSCREEN)
	assert_eq(host.mode_for(&"sideways"), -1)
