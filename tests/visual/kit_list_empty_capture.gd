## Interface kit story 020's pictures (rule 15, AC-21): a plate holding a list of rows a, b and c
## with focus on b, drawn from the shipped look at the window the engine was launched with
## (`--resolution WxH`) with the real renderer. b, then c, then a are freed, `Focus.repair()` runs
## after each as the kit's step would, and the one brass hand is placed. Saves `step-0.png` (start)
## to `step-3.png` (the list empty: its one Unavailable "nothing here" row has focus) into the
## folder named by `--out=` (a user argument after `--`), and prints the focused piece at each.
## The words are test words held in memory. Run under a display: see
## `.claude/docs/run-and-observe.md`.
extends Node

const OUT_ARG: String = "--out="
const EVIDENCE: String = "res://production/qa/evidence/"
const DEFAULT_OUT: String = "interface-kit-story-020-nothing-here"
const INTERFACE_LAYER: int = 10
const SETTLE_FRAMES: int = 6
const PLATE_U: Rect2 = Rect2(200.0, 100.0, 240.0, 120.0)
const LIST_U: Rect2 = Rect2(30.0, 20.0, 180.0, 80.0)
const ROW_SIZE_U: Vector2 = Vector2(180.0, 20.0)
const ROW_GAP_U: float = 24.0
const NOTHING_KEY: StringName = &"ui.test.nothing_here"
const ROW_WORDS: Dictionary = {
	&"ui.test.row_a": "Row a: a rope",
	&"ui.test.row_b": "Row b: a lantern",
	&"ui.test.row_c": "Row c: a loaf",
	&"ui.test.nothing_here": "Nothing here yet.",
}
const NOTE: String = "Test words (interface kit story 020 capture)."

var _parts: KitParts = null


func _ready() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var size_px: Vector2i = get_window().size
	var services: Services = Services.new()
	services.log_sink = RecordingLogSink.new()
	services.logger = Log.new(services.log_sink)
	BootStages.new().stage_2(services, false)
	var knobs: KitKnobs = services.data.knobs(&"ui_knobs") as KitKnobs
	var entries: Array[KitLookEntry] = []
	entries.assign(services.data.records(&"ui_look"))
	var faces: Array[KitFace] = []
	faces.assign(services.data.records(&"ui_faces"))
	var inks: Array[KitTone] = []
	inks.assign(services.data.records(&"ui_inks"))
	var grounds: Array[KitTone] = []
	grounds.assign(services.data.records(&"ui_grounds"))
	_parts = KitParts.new()
	_parts.units = UiUnits.new(knobs)
	_parts.units.refill(size_px, UiUnits.TextSize.STANDARD, true, false, true)
	_parts.text = _text(services.logger)
	_parts.look = KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, services.logger)
	_parts.logger = services.logger
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = INTERFACE_LAYER
	add_child(layer)
	var root: KitPiece = KitPiece.new()
	root.piece_id = &"screen"
	root.place_u = Rect2(Vector2.ZERO, _parts.units.canvas())
	root.setup_piece(_parts)
	var plate: KitPlate = KitPlate.new()
	plate.piece_id = &"plate"
	plate.place_u = PLATE_U
	plate.anchor_to = KitPiece.AnchorTo.SHEET
	plate.setup_piece(_parts)
	root.add_child(plate)
	var list: KitList = KitList.new()
	list.piece_id = &"list"
	list.place_u = LIST_U
	list.empty_key = NOTHING_KEY
	list.setup_piece(_parts)
	plate.add_child(list)
	var ids: Array[StringName] = [&"a", &"b", &"c"]
	for index: int in ids.size():
		var row: KitChoice = KitChoice.new()
		row.piece_id = ids[index]
		row.name = String(ids[index])
		row.text_key = StringName("ui.test.row_%s" % ids[index])
		row.place_u = Rect2(Vector2(0.0, index * ROW_GAP_U), ROW_SIZE_U)
		row.setup_piece(_parts)
		list.add_child(row)
	layer.add_child(root)
	var focus: Focus = Focus.new(knobs.nav_side_weight, _parts)
	root.add_child(focus.hand())
	root.lay_out(Vector2.ZERO)
	focus.push_layer(root, list.get_node(^"b") as KitPiece)
	var out_dir: String = EVIDENCE + _out() + "/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	print("nothing here: window %s, ui_scale %.4f" % [size_px, _parts.units.ui_scale()])
	print("| step | removed | focus | unavailable | words |")
	var removed: Array[StringName] = [&"", &"b", &"c", &"a"]
	for step: int in removed.size():
		if removed[step] != &"":
			list.get_node(NodePath(String(removed[step]))).free()
		focus.repair()
		focus.place_hand()
		var image: Image = await _draw()
		image.save_png(out_dir + "step-%d.png" % step)
		var piece: KitPiece = focus.focused()
		var states: Array[PieceState] = []
		if piece != null:
			piece.describe(states)
		print("| %d | %s | %s | %s | %s |" % [step, removed[step], piece.piece_id if piece != null else &"",
				piece.is_unavailable() if piece != null else false, states[0].words if not states.is_empty() else ""])
	print("faults: %d" % (services.log_sink as RecordingLogSink).fault_count())
	focus.teardown()
	get_tree().quit()


func _text(logger: Log) -> Text:
	var entries: Dictionary = {}
	for key: StringName in ROW_WORDS:
		entries[String(key)] = {"words": ROW_WORDS[key], "note": NOTE}
	var file: Dictionary = {"schema": 1, "language": "en", "group": "ui", "entries": entries}
	var held: Dictionary = {}
	held[Text.TEXT_ROOT + "/en/ui.json"] = JSON.stringify(file)
	var made: Text = Text.new(MemoryDataSource.new(held), logger)
	made.load_language(&"en", ValidationReport.new())
	return made


func _draw() -> Image:
	for i: int in SETTLE_FRAMES:
		await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


func _out() -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(OUT_ARG):
			return arg.trim_prefix(OUT_ARG)
	return DEFAULT_OUT
