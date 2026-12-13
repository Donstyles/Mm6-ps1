## Title-screen story 002 (TR-title-002; ADR-0011 Decision 6; ADR-0005 Decision 9 stage 10 (f);
## Interface foundation rules 19 and 20): the real Boot builds the kit and `TitleOwner` at stage 10
## (`Screens.define` with the title's definition and the owner's `ModeAsker`) and wires the kit at
## stage 11. Frames are run by hand so each is counted: on frame 1 Boot is on top and nothing of
## the title is drawn; on frame 2 Title is the base mode on top, the title sheet's root is under
## `Screens`, OverWorld is hidden, focus is on the first entry, `describe()` lists the game's name
## and every entry with its state, the root was instantiated once and no fault is logged.
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _FRAME_TIME: float = 1.0 / 60.0
const _ENTRIES: Array[StringName] = [&"new_game", &"load", &"quit"]

var _app: App = null


func after_each() -> void:
	if _app != null and is_instance_valid(_app):
		_app.teardown_modules()
	_app = null
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


# The real Boot over the shipped data and text; the loop is then driven by hand, one frame a call.
func _boot() -> Services:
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
	return services


func _owner(services: Services) -> TitleOwner:
	for module: Object in services.built:
		if module is TitleOwner:
			return module as TitleOwner
	return null


func _frame(services: Services) -> void:
	services.frame_loop.run_frames(1, _FRAME_TIME)


func _state_of(states: Array[PieceState], piece_id: StringName) -> PieceState:
	for state: PieceState in states:
		if state.piece_id == piece_id:
			return state
	return null


func test_the_owner_is_built_at_stage_ten_and_its_screen_defined_for_title() -> void:
	var services: Services = _boot()

	var owner: TitleOwner = _owner(services)
	assert_not_null(owner, "TitleOwner in built")
	if owner == null:
		return
	var handle: ScreenHandle = services.kit.screens().handle_of(TitleOwner.SCREEN_ID)
	assert_not_null(handle)
	assert_true(is_same(owner.handle(), handle), "the owner keeps the handle")
	assert_eq(handle.def().mode_id, &"title")
	assert_eq(handle.def().form, ScreenDef.Form.SHEET)
	assert_true(handle.def().is_sealed())
	assert_eq(owner.builds(), 1)


func test_frame_one_draws_nothing_and_frame_two_shows_the_title_sheet() -> void:
	var services: Services = _boot()
	var owner: TitleOwner = _owner(services)
	assert_not_null(owner)
	if owner == null:
		return
	var root: KitScreen = owner.handle().root()
	var screens_layer: Node = services.kit.get_node(^"Screens")
	var over_world: CanvasItem = services.kit.get_node(^"OverWorld") as CanvasItem

	_frame(services)

	assert_eq(services.game_flow.top().mode_id, &"boot")
	assert_null(root.get_parent(), "frame 1: nothing of the title is drawn")
	assert_null(services.kit.screens().top())

	_frame(services)

	assert_eq(services.game_flow.top().mode_id, &"title")
	assert_eq(services.game_flow.top().base_mode_id, &"title")
	assert_true(root.get_parent() == screens_layer, "frame 2: the sheet's root is under Screens")
	assert_false(over_world.visible, "OverWorld is hidden under the title sheet")
	assert_eq(owner.handle().shown(), ScreenHandle.Shown.OPEN)
	var focused: KitPiece = services.kit.focus().focused()
	assert_not_null(focused)
	if focused != null:
		assert_eq(focused.piece_id, &"new_game")
	assert_eq(owner.builds(), 1, "instantiated once")
	assert_eq((services.log_sink as RecordingLogSink).fault_count(), 0)


func test_describe_lists_the_games_name_and_every_entry_with_its_state() -> void:
	var services: Services = _boot()
	var owner: TitleOwner = _owner(services)
	assert_not_null(owner)
	if owner == null:
		return
	_frame(services)
	_frame(services)

	var states: Array[PieceState] = []
	owner.handle().root().describe(states)

	var name_state: PieceState = _state_of(states, &"name")
	assert_not_null(name_state, "the game's name is described")
	if name_state != null:
		assert_eq(name_state.words, services.text.line(&"title.name"))
		assert_false(name_state.words.begins_with("["), "the name has words")
	var order: Array[StringName] = []
	for state: PieceState in states:
		if _ENTRIES.has(state.piece_id):
			order.append(state.piece_id)
			assert_true(state.focusable, "%s takes focus" % state.piece_id)
			assert_true(state.shown, "%s is shown" % state.piece_id)
			assert_false(state.words.begins_with("["), "%s has words" % state.piece_id)
	assert_eq(order, _ENTRIES, "every entry, in order")
	assert_eq(_state_of(states, &"new_game").look, KitPiece.Look.FOCUSED)
	assert_eq(_state_of(states, &"quit").look, KitPiece.Look.REST)


func test_later_frames_keep_the_one_root() -> void:
	var services: Services = _boot()
	var owner: TitleOwner = _owner(services)
	assert_not_null(owner)
	if owner == null:
		return
	var root: KitScreen = owner.handle().root()

	for index: int in 4:
		_frame(services)

	assert_eq(owner.builds(), 1)
	assert_eq(services.kit.get_node(^"Screens").get_child_count(), 1)
	assert_true(services.kit.screens().top().root() == root)
	assert_eq((services.log_sink as RecordingLogSink).fault_count(), 0)
