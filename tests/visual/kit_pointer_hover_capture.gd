## Interface kit story 018's picture (rule 13; ADR-0011 Decision 5): a plate holding four choices,
## built from the shipped look at the window the engine was launched with (`--resolution WxH`) with
## the real renderer. Focus opens on the first row; the free pointer then moves 3 units onto the
## third row (past `pointer_wake`), so the hit-test gives that row focus and the brass hand, the
## only hover sign. The game's own pointer (the quill) is story 019 and not drawn yet: a thin
## cross marks the pointer's pixel as a stand-in. Saves `hover.png` into the folder named by
## `--out=` (a user argument after `--`). Run under a display (xvfb): see
## `.claude/docs/run-and-observe.md`.
extends Node

const OUT_ARG: String = "--out="
const EVIDENCE: String = "res://production/qa/evidence/"
const DEFAULT_OUT: String = "interface-kit-story-018-pointer"
const INTERFACE_LAYER: int = 10
const SETTLE_FRAMES: int = 6
const ROW_WORDS: StringName = &"ui.kit_sheet.choice"
const ROWS: int = 4
const ROW_SIZE: Vector2 = Vector2(200.0, 20.0)
const ROW_STEP: float = 30.0
const ROWS_AT: Vector2 = Vector2(30.0, 30.0)
## The row the pointer rests over and the movement before it, in units.
const HOVER_ROW: int = 2
const MOVE_U: float = 3.0
const BACKDROP: Color = Color(0.12, 0.12, 0.14)


## The stand-in for the game's pointer (story 019): a thin cross at its pixel.
class PointerMark:
	extends Node2D

	func _draw() -> void:
		draw_line(Vector2(-8.0, 0.0), Vector2(8.0, 0.0), Color.WHITE, 1.0)
		draw_line(Vector2(0.0, -8.0), Vector2(0.0, 8.0), Color.WHITE, 1.0)


func _ready() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var size_px: Vector2i = get_window().size
	RenderingServer.set_default_clear_color(BACKDROP)
	var logger: Log = Log.new(RecordingLogSink.new())
	var harness: DataHarness = KitLookRows.load_files(KitLookRows.files())
	var knobs: KitKnobs = harness.catalog.knobs(&"ui_knobs") as KitKnobs
	var entries: Array[KitLookEntry] = []
	entries.assign(harness.catalog.records(&"ui_look"))
	var faces: Array[KitFace] = []
	faces.assign(harness.catalog.records(&"ui_faces"))
	var inks: Array[KitTone] = []
	inks.assign(harness.catalog.records(&"ui_inks"))
	var grounds: Array[KitTone] = []
	grounds.assign(harness.catalog.records(&"ui_grounds"))
	var parts: KitParts = KitParts.new()
	parts.units = UiUnits.new(knobs)
	parts.units.refill(size_px, UiUnits.TextSize.STANDARD, true, false, true)
	parts.text = Text.new(ResDataSource.new(), logger)
	parts.text.load_language(&"en", ValidationReport.new())
	parts.look = KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, logger)
	parts.logger = logger
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = INTERFACE_LAYER
	add_child(layer)
	var root: KitPiece = KitPiece.new()
	root.name = "Root"
	root.place_u = Rect2(Vector2.ZERO, parts.units.canvas())
	root.setup_piece(parts)
	var plate: KitPlate = KitPlate.new()
	plate.name = "Plate"
	var plate_size: Vector2 = Vector2(ROW_SIZE.x + 50.0, ROW_STEP * ROWS + 20.0)
	plate.place_u = Rect2(Vector2(20.0, 20.0), plate_size)
	plate.setup_piece(parts)
	root.add_child(plate)
	var first: KitChoice = null
	for index: int in ROWS:
		var row: KitChoice = KitChoice.new()
		row.name = "Row%d" % index
		row.piece_id = StringName("row_%d" % index)
		row.text_key = ROW_WORDS
		row.place_u = Rect2(ROWS_AT + Vector2(0.0, ROW_STEP * index), ROW_SIZE)
		row.setup_piece(parts)
		root.add_child(row)
		if first == null:
			first = row
	layer.add_child(root)
	var focus: Focus = Focus.new(knobs.nav_side_weight, parts)
	layer.add_child(focus.hand())
	root.lay_out(Vector2.ZERO)
	focus.push_layer(root, first)
	var scale: float = parts.units.ui_scale()
	var target_u: Vector2 = ROWS_AT + Vector2(ROW_SIZE.x * 0.6, ROW_STEP * HOVER_ROW + ROW_SIZE.y * 0.5)
	focus.pointer_moved(MOVE_U, knobs.pointer_wake, focus.piece_at(target_u))
	focus.place_hand()
	var mark: PointerMark = PointerMark.new()
	mark.position = (target_u * scale).round()
	layer.add_child(mark)
	var focused: KitPiece = focus.focused()
	print("kit pointer hover: window %s, ui_scale %.4f, pointer_wake %.2f, moved %.2f u, " % [
			size_px, scale, knobs.pointer_wake, MOVE_U]
			+ "pointer px %s, focus %s" % [
			mark.position, focused.piece_id if focused != null else &"none"])
	var out_dir: String = EVIDENCE + _out() + "/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	for i: int in SETTLE_FRAMES:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out_dir + "hover.png")
	focus.teardown()
	get_tree().quit()


func _out() -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(OUT_ARG):
			return arg.trim_prefix(OUT_ARG)
	return DEFAULT_OUT
