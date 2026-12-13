## Interface kit story 010's screenshot: the real Game flow and the real kit from the shipped data
## at 1920x1080 with the real renderer. A test sheet bound to a test mode is defined, asked for on
## one frame and shown under `Screens` on the next, with the one hand on its first piece; the
## picture is saved, then the game quits. Run under a display (xvfb): see
## `.claude/docs/run-and-observe.md`.
extends Node

const OUT_DIR: String = "res://production/qa/evidence/interface-kit-story-010-screen-shown/"
const SHOT_ASKED: String = "01-frame-n-asked-nothing-drawn.png"
const SHOT_SHOWN: String = "02-frame-n-plus-1-sheet-shown-hand-on-first.png"
const WINDOW: Vector2i = Vector2i(1920, 1080)
const SETTLE_FRAMES: int = 12
const FRAME_TIME: float = 1.0 / 60.0
const INTERFACE_LAYER: int = 10
const TEST_MODE: StringName = &"test_sheet"

var _loop: FrameLoop = null
var _flow: GameFlow = null
var _kit: Kit = null


func _ready() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var window: Window = get_window()
	window.size = WINDOW
	var services: Services = Services.new()
	services.log_sink = RecordingLogSink.new()
	services.logger = Log.new(services.log_sink)
	var stages: BootStages = BootStages.new()
	var report: ValidationReport = stages.stage_2(services, false)
	stages.stage_3(services, report)
	var view: ClockView = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, services.logger)
	var rows: Array[ModeRow] = [FlowFactory.row(&"exploring"), FlowFactory.row(&"notice"),
			FlowFactory.row(&"conversation", {"mode_id": TEST_MODE})]
	_flow = GameFlow.new(rows, FlowFactory.tuning(), ClockWriter.new(view), view,
			RecordingAppExit.new(), deferrer, services.logger)
	var parts: KitParts = _parts(services)
	var mode_ids: Array[StringName] = []
	for row: ModeRow in rows:
		mode_ids.append(row.mode_id)
	var input: ScriptedInputActions = ScriptedInputActions.new()
	parts.input = input
	_kit = Kit.new()
	_kit.setup(parts, _WindowOf.new(window), _flow, input, null, mode_ids)
	_flow.mode_changed.connect(_kit._on_mode_changed)
	_flow.top_changed.connect(_kit._on_top_changed)
	_flow.asker_told.connect(_kit._on_asker_told)
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = INTERFACE_LAYER
	layer.add_child(_kit)
	add_child(layer)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), view, services.logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"f2_input", input.read_input)
	_loop.add_step(&"f2_input", _kit.step_interface)
	_loop.add_step(&"f6_present", _kit.present)
	_flow.start(&"exploring", [] as Array[LoadingTask], &"")
	_loop.run_frames(1, FRAME_TIME)
	var def: ScreenDef = ScreenDef.new()
	def.screen_id = &"test_sheet"
	def.mode_id = TEST_MODE
	def.form = ScreenDef.Form.SHEET
	def.first_piece = &"first"
	def.back_at_last = ScreenDef.BACK_CLOSES
	var handle: ScreenHandle = _kit.screens().define(def, _sheet(parts), ModeAsker.new(&"capture"))
	# Frame N: the owner's ask, made inside the frame (here: after N's steps ran, before it is drawn).
	_loop.run_frames(1, FRAME_TIME)
	var answer: RequestAnswer = handle.open()
	await _shoot(SHOT_ASKED)
	# Frame N+1: the mode applies in F0 and the kit's step shows the sheet.
	_loop.run_frames(1, FRAME_TIME)
	await _shoot(SHOT_SHOWN)
	var focused: KitPiece = _kit.focus().focused()
	print("kit screen: answer %s, top %s, shown %s, focus %s, hand %s, faults %d, report errors %d" % [
			answer.answer, _flow.top().mode_id, handle.shown(),
			focused.piece_id if focused != null else &"", _kit.focus().hand().visible,
			services.logger.fault_count(), report.entries().size()])
	_kit.teardown()
	_flow.teardown()
	_loop.free()
	get_tree().quit()


func _shoot(file: String) -> void:
	for i: int in SETTLE_FRAMES:
		await get_tree().process_frame
	var image: Image = get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	image.save_png(OUT_DIR + file)


func _parts(services: Services) -> KitParts:
	var knobs: KitKnobs = services.data.knobs(&"ui_knobs") as KitKnobs
	var entries: Array[KitLookEntry] = []
	entries.assign(services.data.records(&"ui_look"))
	var faces: Array[KitFace] = []
	faces.assign(services.data.records(&"ui_faces"))
	var inks: Array[KitTone] = []
	inks.assign(services.data.records(&"ui_inks"))
	var grounds: Array[KitTone] = []
	grounds.assign(services.data.records(&"ui_grounds"))
	var parts: KitParts = KitParts.new()
	parts.units = UiUnits.new(knobs)
	parts.text = services.text
	parts.look = KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, services.logger)
	parts.logger = services.logger
	return parts


# The test sheet, as the kit sheet lays out its table, sheet, title and rows.
func _sheet(parts: KitParts) -> KitScreen:
	var root: KitScreen = KitScreen.new()
	root.name = &"TestSheet"
	root.piece_id = &"test_sheet"
	var oak: KitPlate = KitPlate.new()
	oak.look_kind = &"table_top"
	var table: KitPlate = _piece(root, oak, &"table", Rect2(0.0, 0.0, 640.0, 360.0), &"") as KitPlate
	var sheet: KitPlate = _piece(table, KitPlate.new(), &"sheet", Rect2(40.0, 20.0, 560.0, 320.0), &"") as KitPlate
	_piece(sheet, KitLabel.new(), &"title", Rect2(20.0, 12.0, 500.0, 20.0), &"ui.kit_sheet.title")
	_piece(sheet, KitChoice.new(), &"first", Rect2(230.0, 52.0, 300.0, 20.0), &"ui.kit_sheet.choice")
	_piece(sheet, KitChoice.new(), &"second", Rect2(230.0, 88.0, 300.0, 20.0), &"ui.kit_sheet.choice")
	root.setup_pieces(parts)
	return root


func _piece(parent: Node, piece: KitPiece, id: StringName, place: Rect2, key: StringName) -> KitPiece:
	piece.name = String(id).capitalize().replace(" ", "")
	piece.piece_id = id
	piece.place_u = place
	piece.text_key = key
	parent.add_child(piece)
	return piece


# App's root-window adapter, as `App.RootWindowSize` reads it.
class _WindowOf:
	extends WindowSize

	var _window: Window = null

	func _init(window: Window) -> void:
		_window = window

	func pixels() -> Vector2i:
		return _window.size
