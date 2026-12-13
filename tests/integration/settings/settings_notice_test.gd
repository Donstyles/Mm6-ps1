## Settings story 016 (TR-settings-016), stepped half: `SettingsNotice` posts one Notice over the
## first base mode when `SettingsRead`'s told flags are set, and never otherwise (ADR-0015
## Decision 4, Validation 20; Input AC-36). The Notice itself (`Notices.post`) is a Callable seam.
extends "res://tests/support/test_case.gd"

var _posted: Array[String] = []
var _deferrer: Deferrer
var _notice: SettingsNotice


func _build(options: bool, bindings: bool) -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	var text: Text = Text.new(ResDataSource.new(), logger)
	text.load_language(&"en", ValidationReport.new())
	var read: SettingsRead = SettingsRead.new()
	read.told_options = options
	read.told_bindings = bindings
	_posted = []
	_deferrer = Deferrer.new(1000, logger)
	_notice = SettingsNotice.new(read, text, _deferrer, _on_post, logger)


func _on_post(words: String) -> void:
	_posted.append(words)


func _top(mode_id: StringName, base_id: StringName) -> TopState:
	var top: TopState = TopState.new()
	top.mode_id = mode_id
	top.base_mode_id = base_id
	return top


func test_no_told_flag_gives_no_request() -> void:
	_build(false, false)
	_notice._on_top_changed(_top(&"title", &"title"))
	_deferrer.drain()

	assert_eq(_posted.size(), 0)


func test_damaged_bindings_with_no_copy_give_one_request_with_the_bindings_words() -> void:
	_build(false, true)
	_notice._on_top_changed(_top(&"title", &"title"))
	assert_eq(_posted.size(), 0, "a handler only defers")
	_deferrer.drain()

	assert_eq(_posted.size(), 1)
	assert_false(_posted[0].begins_with("["), "a missing text key: " + _posted[0])


func test_damaged_options_give_one_request_with_the_options_words() -> void:
	_build(true, false)
	_notice._on_top_changed(_top(&"title", &"title"))
	_deferrer.drain()

	assert_eq(_posted.size(), 1)
	assert_false(_posted[0].begins_with("["), _posted[0])


func test_both_damaged_give_one_notice_naming_both() -> void:
	_build(true, true)
	_notice._on_top_changed(_top(&"title", &"title"))
	_deferrer.drain()
	var both: String = _posted[0]
	_build(true, false)
	_notice._on_top_changed(_top(&"title", &"title"))
	_deferrer.drain()
	var options_only: String = _posted[0]

	assert_eq(_posted.size(), 1)
	assert_true(both.contains(options_only))
	assert_true(both.length() > options_only.length())


func test_it_posts_once_only_and_never_over_boot_loading_or_exploring_or_an_overlay() -> void:
	_build(true, true)
	for mode: StringName in [&"boot", &"loading", &"exploring"]:
		_notice._on_top_changed(_top(mode, mode))
	_notice._on_top_changed(_top(&"pause", &"title"))
	_deferrer.drain()
	assert_eq(_posted.size(), 0)

	_notice._on_top_changed(_top(&"title", &"title"))
	_notice._on_top_changed(_top(&"title", &"title"))
	_deferrer.drain()
	_notice._on_top_changed(_top(&"title", &"title"))
	_deferrer.drain()

	assert_eq(_posted.size(), 1)
