## Interface kit story 006 (TR-ui-008, TR-ui-002; Interface foundation AC-06): the kit stands under
## `InterfaceLayer` with OverWorld, Screens and Notices, its two steps run where ADR-0011 Decision 6
## puts them, a resize refills `UiUnits` once and the window never goes under `min_window`
## (ADR-0011 Decisions 1, 2 and 6, amendment 2026-12-13).
##
## The rig stands in for App (ADR-0011 amendment D3): stage 2 and `stage_2_window` are the shipped
## lines; stage 10 (Boot story 014) and stage 12 are built here, over the real `FrameLoop` with a
## stand-in `read_input` step. The root window is shared by every test: its `min_size` and `size`
## are put back in `after_each`.
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0
# The story's own sizes: a drag under the floor, then a resize to a 2.5 scale.
const DRAG_TO: Vector2i = Vector2i(1000, 600)
const RESIZE_TO: Vector2i = Vector2i(1600, 900)
const RESIZE_SCALE: float = 2.5
# ADR-0011 Decision 1: the interface's CanvasLayer.
const INTERFACE_LAYER: int = 10
const KIT_CHILDREN: Array[StringName] = [&"OverWorld", &"Screens", &"Notices", &"FocusHand"]


## App's `WindowSize` adapter is Boot story 014's; this one reads the root window the same way.
class RootWindowSize:
	extends WindowSize

	var _window: Window

	func _init(window: Window) -> void:
		_window = window

	func pixels() -> Vector2i:
		return _window.size


## The stand-in `read_input` step and a step after `present`, each writing its name.
class StepRecord:
	extends RefCounted

	var order: Array[StringName] = []

	func read_input(_clocks: ClockView) -> void:
		order.append(&"read_input")

	func after_present(_clocks: ClockView) -> void:
		order.append(&"after_present")


## The real kit, writing each of its two steps into the record before running it.
class SpyKit:
	extends Kit

	var record: StepRecord = null

	func step_interface(clocks: ClockView) -> void:
		record.order.append(&"step_interface")
		super(clocks)

	func present(clocks: ClockView) -> void:
		record.order.append(&"present")
		super(clocks)


var _window: Window = null
var _saved_min: Vector2i = Vector2i.ZERO
var _saved_size: Vector2i = Vector2i.ZERO
var _sink: RecordingLogSink = null
var _services: Services = null
var _knobs: KitKnobs = null
var _units: UiUnits = null
var _record: StepRecord = null
var _kit: SpyKit = null
var _layer: CanvasLayer = null
var _loop: FrameLoop = null


func before_each() -> void:
	_window = scene_root.get_window()
	_saved_min = _window.min_size
	_saved_size = _window.size
	_sink = RecordingLogSink.new()
	_services = Services.new()
	_services.log_sink = _sink
	_services.logger = Log.new(_sink)
	var stages: BootStages = BootStages.new()
	var report: ValidationReport = stages.stage_2(_services, false)
	assert_false(report.stops_boot(), "the shipped data stops Boot")
	stages.stage_2_window(_services, _window, DisplayServer.screen_get_usable_rect())
	_knobs = _services.data.knobs(&"ui_knobs") as KitKnobs
	_record = StepRecord.new()
	_stage_10()
	_stage_12()


func after_each() -> void:
	if _kit != null:
		_kit.teardown()
	if _window != null:
		_window.min_size = _saved_min
		_window.size = _saved_size


# Boot story 014's stage 10, as far as this story needs: the units, the parts, the layer, the kit.
func _stage_10() -> void:
	_units = UiUnits.new(_knobs)
	var parts: KitParts = KitParts.new()
	parts.units = _units
	parts.logger = _services.logger
	_layer = CanvasLayer.new()
	_layer.name = &"InterfaceLayer"
	_layer.layer = INTERFACE_LAYER
	_kit = SpyKit.new()
	_kit.record = _record
	_kit.setup(parts, RootWindowSize.new(_window), RecordingModeRequests.new(), null, null,
			[] as Array[StringName])
	_layer.add_child(_kit)
	# KitPointer is story 019; a plain Node2D holds its place in the tree.
	var pointer: Node2D = Node2D.new()
	pointer.name = &"Pointer"
	_layer.add_child(pointer)
	scene_root.add_child(_layer)


# Stage 12: ADR-0011 Decision 6's order, with the stand-in `read_input` ahead of the kit.
func _stage_12() -> void:
	var view: ClockView = ClockView.new()
	var source: ManualClockSource = ManualClockSource.new(ClockWriter.new(view))
	_loop = FrameLoop.new()
	_loop.setup(_services.deferrer, source, view, _services.logger, false, null)
	_loop.add_step(&"f2_input", _record.read_input)
	_loop.add_step(&"f2_input", _kit.step_interface)
	_loop.add_step(&"f6_present", _kit.present)
	_loop.add_step(&"f6_present", _record.after_present)
	scene_root.add_child(_loop)


func _run_frame() -> void:
	_loop.run_frames(1, FRAME_TIME)


func test_kit_layers_the_floor_is_min_window_when_the_usable_rect_is_empty() -> void:
	var usable: Rect2i = DisplayServer.screen_get_usable_rect()

	assert_eq(_window.min_size, UiFormulas.window_floor(_knobs.min_window, usable))
	assert_eq(_window.min_size, _knobs.min_window, "headless usable rect %s" % usable)
	assert_eq(_sink.fault_count(), 0)


func test_kit_layers_a_drag_under_the_floor_stays_at_min_window() -> void:
	_run_frame()

	_window.size = DRAG_TO
	assert_eq(_window.size, _knobs.min_window)
	_run_frame()

	assert_eq(_units.window_px(), _knobs.min_window)
	assert_eq(_kit.size, Vector2(_knobs.min_window))
	assert_eq(_sink.fault_count(), 0)


func test_kit_layers_the_interface_layer_holds_the_kit_then_the_pointer() -> void:
	assert_eq(_layer.layer, INTERFACE_LAYER)
	var names: Array[StringName] = []
	for child: Node in _layer.get_children():
		names.append(child.name)
	assert_eq(names, [&"Kit", &"Pointer"] as Array[StringName])
	var kit_names: Array[StringName] = []
	for child: Node in _kit.get_children():
		kit_names.append(child.name)
		var piece: KitPiece = child as KitPiece
		assert_not_null(piece, "%s is not a KitPiece" % child.name)
		if piece != null:
			assert_eq(piece.anchor_to, KitPiece.AnchorTo.PARENT, "%s anchor" % child.name)
			assert_eq(piece.mouse_filter, Control.MOUSE_FILTER_IGNORE, "%s mouse" % child.name)
			assert_false(piece.takes_focus(), "%s takes focus" % child.name)
	assert_eq(kit_names, KIT_CHILDREN)
	assert_eq(_sink.fault_count(), 0)


func test_kit_layers_step_interface_runs_after_read_input_and_present_first() -> void:
	_run_frame()

	var expected: Array[StringName] = [&"read_input", &"step_interface", &"present", &"after_present"]
	assert_eq(_record.order, expected)
	assert_eq(_sink.fault_count(), 0)


func test_kit_layers_a_resize_refills_the_units_once_and_fills_the_canvas() -> void:
	_run_frame()
	_window.size = DRAG_TO
	_run_frame()
	var before: int = _units.revision()

	_window.size = RESIZE_TO
	_run_frame()

	assert_eq(_window.size, RESIZE_TO)
	assert_eq(_units.revision(), before + 1, "refills on the resize frame")
	assert_almost_eq(_units.ui_scale(), RESIZE_SCALE, 0.0005)
	assert_eq(_kit.size, Vector2(RESIZE_TO))
	for child: Node in _kit.get_children():
		var piece: KitPiece = child as KitPiece
		if child == _kit.focus().hand():
			continue  # the one hand is placed by `present` beside the focus, not over the canvas
		assert_eq(piece.place_u, Rect2(Vector2.ZERO, _units.canvas()), "%s place_u" % child.name)
		assert_eq(piece.size, Vector2(RESIZE_TO), "%s size" % child.name)
		assert_eq(piece.position, Vector2.ZERO, "%s position" % child.name)
	_run_frame()
	assert_eq(_units.revision(), before + 1, "no refill without a change")
	assert_eq(_sink.fault_count(), 0)


func test_kit_layers_set_options_only_stores_until_the_next_step() -> void:
	_run_frame()
	var before: int = _units.revision()
	var size_before: UiUnits.TextSize = _units.text_size()

	_kit.set_options(UiUnits.TextSize.LARGEST, true, true, false)

	assert_eq(_units.revision(), before, "set_options refilled the units")
	assert_eq(_units.text_size(), size_before)
	assert_false(_units.plain_lettering())
	assert_true(_units.motion_on())
	_run_frame()
	assert_eq(_units.revision(), before + 1)
	assert_eq(_units.text_size(), UiUnits.TextSize.LARGEST)
	assert_true(_units.plain_lettering())
	assert_false(_units.motion_on())
	assert_eq(_sink.fault_count(), 0)


func test_kit_layers_the_view_reads_no_top_before_the_first_record() -> void:
	var layers: KitLayers = _kit.layers()

	assert_eq(layers.top_form(), -1)
	assert_eq(layers.base_mode(), &"")
	assert_false(layers.plates_wanted())


func test_kit_layers_a_missing_ui_knobs_record_is_one_fault_and_no_floor() -> void:
	_window.min_size = Vector2i.ZERO
	var sink: RecordingLogSink = RecordingLogSink.new()
	var bare: Services = Services.new()
	bare.log_sink = sink
	bare.logger = Log.new(sink)
	bare.data = DataCatalog.new(MemoryDataSource.new(), bare.logger, false)

	BootStages.new().stage_2_window(bare, _window, DisplayServer.screen_get_usable_rect())

	assert_eq(_window.min_size, Vector2i.ZERO)
	assert_eq(sink.fault_count(), 1)


func test_kit_layers_project_pins_no_stretch_and_no_focus_look_on_pointer() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/stretch/mode"), "disabled")
	assert_almost_eq(float(ProjectSettings.get_setting("display/window/stretch/scale")), 1.0, 0.0001)
	assert_eq(int(ProjectSettings.get_setting("gui/common/show_focus_state_on_pointer_event")), 0)
