## Title-screen story 006 (Game flow rule 18; ADR-0004 amendment 2026-12-13, B): when a failed
## launch lands on the title, the title's root reads `top().message_key` once in `_opened()` (the
## kit's step) and posts one kit notice of those words over the sheet, in the frame the title opens.
## A missing key shows `Text`'s missing-key fallback; one press of Enter (the real Input, through
## `InputReader.push_event`, title story 005 ruling 5) answers it and focus is on the title's first
## entry again; a normal start, and a later normal return to the title, show no notice.
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _FRAME_TIME: float = 1.0 / 60.0
const _FRAMES_MAX: int = 30
const _MISSING_KEY: StringName = &"test.no_such_message"

var _app: App = null
var _task_log: Array[String] = []
var _last_task: FailingOnceLoadingTask = null


func after_each() -> void:
	if _app != null and is_instance_valid(_app):
		_app.teardown_modules()
	_app = null
	_task_log.clear()
	_last_task = null
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


# The real Boot over a memory copy of the shipped data, then two hand-run frames: the title is shown.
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


# Asks for Loading with one task that fails with `key`, then runs one frame at a time until the
# title is on top again. Returns false if it never came back.
func _fail_a_launch(services: Services, key: StringName) -> bool:
	_last_task = FailingOnceLoadingTask.new(&"launch", _task_log, key)
	var tasks: Array[LoadingTask] = [_last_task]
	var none: Array[LoadingTask] = []
	var answer: RequestAnswer = services.game_flow.request_loading(none, tasks, &"exploring",
			ModeAsker.new(&"test"))
	assert_eq(answer.answer, RequestAnswer.Answer.YES, "Loading is accepted from the title")
	var left: bool = false
	for frame: int in _FRAMES_MAX:
		services.frame_loop.run_frames(1, _FRAME_TIME)
		var top: StringName = services.game_flow.top().mode_id
		if top != &"title":
			left = true
		elif left:
			return true
	return false


func _press_enter(services: Services) -> void:
	for pressed: bool in [true, false]:
		var key: InputEventKey = InputEventKey.new()
		key.keycode = KEY_ENTER
		key.physical_keycode = KEY_ENTER
		key.pressed = pressed
		services.input_reader.push_event(key)
		services.frame_loop.run_frames(1, _FRAME_TIME)


func _title(services: Services) -> TitleScreen:
	var handle: ScreenHandle = services.kit.screens().handle_of(TitleOwner.SCREEN_ID)
	return handle.root() as TitleScreen if handle != null else null


func _focused_id(services: Services) -> StringName:
	var piece: KitPiece = services.kit.focus().focused()
	return piece.piece_id if piece != null else &""


func _notices_layer(services: Services) -> Node:
	return services.kit.get_node(^"Notices")


func test_a_failed_launch_shows_one_notice_of_the_tasks_words_in_the_frame_the_title_opens() -> void:
	var services: Services = _boot_to_title()
	assert_true(_fail_a_launch(services, &"sys.flow.load_given_up"), "the title is on top again")
	assert_eq(services.game_flow.top().message_key, &"sys.flow.load_given_up")

	var shown: KitNotice = services.kit.notices().showing()
	assert_not_null(shown, "a notice shows in the frame the title opens")
	if shown == null:
		return
	assert_eq(_notices_layer(services).get_child_count(), 1, "one notice under the Notices layer")
	assert_true(shown.get_parent() == _notices_layer(services))
	assert_eq(shown.message_words(), services.text.line(&"sys.flow.load_given_up"))
	assert_false(shown.message_words().is_empty())
	assert_eq(services.kit.notices().waiting(), 0, "nothing else is queued")
	assert_eq(_focused_id(services), StringName(KitNotice.CHOICE_PREFIX + String(NoticeRequest.CHOICE_OK)))
	assert_eq(services.kit.screens().handle_of(TitleOwner.SCREEN_ID).shown(),
			ScreenHandle.Shown.COVERED, "the sheet is drawn beneath, covered")


func test_a_task_with_no_key_shows_the_load_failed_words() -> void:
	var services: Services = _boot_to_title()
	assert_true(_fail_a_launch(services, &""), "the title is on top again")
	var shown: KitNotice = services.kit.notices().showing()
	assert_not_null(shown)
	if shown == null:
		return
	assert_eq(shown.message_key(), GameFlow.KEY_LOAD_FAILED)
	assert_eq(shown.message_words(), services.text.line(GameFlow.KEY_LOAD_FAILED))


func test_a_missing_key_shows_the_missing_key_fallback_never_a_blank_notice() -> void:
	var services: Services = _boot_to_title()
	assert_true(_fail_a_launch(services, _MISSING_KEY), "the title is on top again")
	var shown: KitNotice = services.kit.notices().showing()
	assert_not_null(shown)
	if shown == null:
		return
	assert_eq(shown.message_words(), "[%s]" % _MISSING_KEY)
	assert_false(shown.message_words().is_empty())


func test_one_press_answers_the_notice_and_focus_is_on_the_first_entry() -> void:
	var services: Services = _boot_to_title()
	assert_true(_fail_a_launch(services, &"sys.flow.load_given_up"), "the title is on top again")
	var ticket: NoticeTicket = services.kit.notices().showing_ticket()
	assert_not_null(ticket)
	if ticket == null:
		return

	_press_enter(services)

	assert_true(ticket.answered(), "one press answered the notice")
	assert_eq(ticket.choice(), NoticeRequest.CHOICE_OK)
	assert_null(services.kit.notices().showing(), "the notice is gone")
	assert_eq(_notices_layer(services).get_child_count(), 0)
	assert_eq(_focused_id(services), TitleScreen.FIRST_ENTRY)
	assert_eq(services.kit.screens().handle_of(TitleOwner.SCREEN_ID).shown(),
			ScreenHandle.Shown.OPEN)
	assert_eq(services.game_flow.top().mode_id, &"title", "the answer changes no mode")


func test_a_normal_start_shows_no_notice() -> void:
	var services: Services = _boot_to_title()
	assert_eq(services.game_flow.top().message_key, &"")
	assert_null(services.kit.notices().showing())
	assert_eq(_notices_layer(services).get_child_count(), 0)
	assert_eq(_focused_id(services), TitleScreen.FIRST_ENTRY)


func test_a_later_normal_return_to_the_title_does_not_show_the_old_message() -> void:
	var services: Services = _boot_to_title()
	assert_true(_fail_a_launch(services, &"sys.flow.load_given_up"), "the title is on top again")
	_press_enter(services)
	assert_null(services.kit.notices().showing())

	# A normal path back: Loading whose one task (begun once already) now ends, then the title.
	var tasks: Array[LoadingTask] = []
	tasks.assign([_last_task])
	var none: Array[LoadingTask] = []
	var answer: RequestAnswer = services.game_flow.request_loading(none, tasks, &"title",
			ModeAsker.new(&"test"))
	assert_eq(answer.answer, RequestAnswer.Answer.YES, "Loading into the title is accepted")
	var left: bool = false
	var back: bool = false
	for frame: int in _FRAMES_MAX:
		services.frame_loop.run_frames(1, _FRAME_TIME)
		if services.game_flow.top().mode_id != &"title":
			left = true
		elif left:
			back = true
			break
	assert_true(back, "the title is on top again by the normal path")
	assert_eq(services.game_flow.top().message_key, &"")
	assert_eq(services.kit.screens().handle_of(TitleOwner.SCREEN_ID).shown(),
			ScreenHandle.Shown.OPEN)
	assert_null(services.kit.notices().showing(), "no notice the second time")
	assert_eq(_notices_layer(services).get_child_count(), 0)
