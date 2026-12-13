## Title-screen story 003 (TR-title-003; Interface foundation rule 8, AC-10's shape): on the real
## Boot's title, "new game" and "load" are Unavailable with their `title.*` reason keys and keep
## their place and focus; `navigate` down goes new game, load, quit; `confirm` on an unavailable
## entry is used by the screen, asks Game flow for nothing and changes no mode; every word comes
## from a key in `assets/text/en/title.json`. Focus is driven through the kit's one `Focus` with a
## scripted `navigate` (the real Input cannot be scripted). The reason line shows each Unavailable
## entry's reason words while it has focus (kit story 011). The refusal cue is tested at the kit
## (kit story 011's `ui_unavailable_test.gd`); Boot's `Text.check_keys` call is open (story 003).
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _TITLE_TEXT: String = "res://assets/text/en/title.json"
const _FRAME_TIME: float = 1.0 / 60.0

var _app: App = null


func after_each() -> void:
	if _app != null and is_instance_valid(_app):
		_app.teardown_modules()
	_app = null
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


# The real Boot, then two hand-run frames: the title is shown.
func _boot_to_title() -> Services:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	var prefilled: Services = Services.new()
	prefilled.log_sink = RecordingLogSink.new()
	prefilled.data_source = memory
	var app: App = App.new()
	app.setup(prefilled)
	scene_root.add_child(app)
	_app = app
	var services: Services = app.services()
	services.frame_loop.set_process(false)
	services.frame_loop.run_frames(2, _FRAME_TIME)
	return services


func _root(services: Services) -> TitleScreen:
	var handle: ScreenHandle = services.kit.screens().handle_of(TitleOwner.SCREEN_ID)
	return handle.root() as TitleScreen if handle != null else null


func _navigate_down(services: Services) -> void:
	var input: ScriptedInputActions = ScriptedInputActions.new()
	input.fire_navigate(ActionEvent.Dir.DOWN, false, 0.0)
	input.read_input(services.clock_view)
	services.kit.focus().read_input(input)


func _focused_id(services: Services) -> StringName:
	var piece: KitPiece = services.kit.focus().focused()
	return piece.piece_id if piece != null else &""


func test_new_game_and_load_are_unavailable_with_their_reason_keys_and_quit_is_not() -> void:
	var services: Services = _boot_to_title()
	var root: TitleScreen = _root(services)
	assert_not_null(root)
	if root == null:
		return

	for entry: StringName in [&"new_game", &"load"]:
		var piece: KitPiece = Screens.find_piece(root, entry)
		assert_true(piece.is_unavailable(), "%s is Unavailable" % entry)
		assert_true(piece.takes_focus(), "%s keeps its focus" % entry)
		assert_eq(root.reason_key_of(entry), StringName("title.%s.unavailable" % entry))
		assert_true(services.text.has_words(root.reason_key_of(entry)), "%s's reason has words" % entry)
	assert_false(Screens.find_piece(root, &"quit").is_unavailable())
	assert_eq(root.reason_key_of(&"quit"), &"")


func test_navigate_down_rests_on_load_then_on_quit() -> void:
	var services: Services = _boot_to_title()
	assert_eq(_focused_id(services), &"new_game")

	_navigate_down(services)
	assert_eq(_focused_id(services), &"load")
	assert_eq(Screens.find_piece(_root(services), &"load").drawn_look(),
			KitPiece.Look.UNAVAILABLE_FOCUSED)

	_navigate_down(services)
	assert_eq(_focused_id(services), &"quit")


func test_the_reason_line_shows_the_focused_entrys_reason_words_and_nothing_on_quit() -> void:
	var services: Services = _boot_to_title()
	var root: TitleScreen = _root(services)
	assert_not_null(root)
	if root == null:
		return
	var line: KitReasonLine = root.reason_line()
	assert_not_null(line, "the title has a reason line")
	if line == null:
		return

	for entry: StringName in [&"new_game", &"load"]:
		assert_eq(_focused_id(services), entry)
		assert_eq(line.shown_key(), root.reason_key_of(entry))
		assert_eq(line.shown_words(), services.text.line(root.reason_key_of(entry)))
		assert_false(line.shown_words().is_empty(), "%s's reason has words" % entry)
		_navigate_down(services)
		services.frame_loop.run_frames(1, _FRAME_TIME)
	assert_eq(_focused_id(services), &"quit")
	assert_eq(line.shown_key(), &"", "quit is usable: the reason line is empty")
	assert_eq(line.shown_words(), "")


func test_confirm_on_an_unavailable_entry_is_used_and_changes_no_mode() -> void:
	var services: Services = _boot_to_title()
	var root: TitleScreen = _root(services)
	assert_not_null(root)
	if root == null:
		return

	for entry: StringName in [&"new_game", &"load"]:
		var used: bool = root._act(&"confirm", Screens.find_piece(root, entry), null)
		assert_true(used, "confirm on %s is the screen's (refused), not the kit's default" % entry)
	services.frame_loop.run_frames(2, _FRAME_TIME)

	assert_eq(services.game_flow.top().mode_id, &"title")
	assert_eq(services.game_flow.top().base_mode_id, &"title")
	assert_eq((services.log_sink as RecordingLogSink).fault_count(), 0)


func test_every_word_on_the_screen_is_a_key_of_title_json() -> void:
	var services: Services = _boot_to_title()
	var root: TitleScreen = _root(services)
	assert_not_null(root)
	if root == null:
		return
	var json: JSON = JSON.new()
	assert_eq(json.parse(FileAccess.get_file_as_string(_TITLE_TEXT)), OK)
	var entries: Dictionary = (json.data as Dictionary).get("entries", {})

	var keys: Array[StringName] = root.text_keys()
	assert_false(keys.is_empty())
	for key: StringName in keys:
		assert_true(entries.has(String(key)), "%s is in title.json" % key)
		assert_true(String((entries[String(key)] as Dictionary).get("note", "")) != "", "%s has a note" % key)
	var report: ValidationReport = ValidationReport.new()
	services.text.check_keys(keys, report)
	assert_eq(report.entries().size(), 0, "every key passes Text.check_keys")


# Title story 005 (its open clause) and interface-kit story 015: the shipped data defines the
# kit's confirm and refusal cues, so the real game's Sound plays them instead of refusing them.
func test_in_the_real_game_sound_plays_the_kits_confirm_and_refusal_cues() -> void:
	var services: Services = _boot_to_title()
	for cue: StringName in [Kit.CONFIRM_CUE, Kit.REFUSAL_CUE]:
		var handle: SoundHandle = services.sound.requests().play(cue, SoundRequest.new())
		assert_ne(handle.state(), SoundHandle.State.REFUSED, "%s refused" % cue)
	services.frame_loop.run_frames(1, _FRAME_TIME)
	assert_eq((services.log_sink as RecordingLogSink).fault_count(), 0)
