## Interface kit story 017's pictures (rule 43, GDD Visual/Audio Marks; lead ruling 2026-12-13):
## builds the kit sheet from the shipped look at the window the engine was launched with
## (`--resolution WxH`) with the real renderer, adds a working mark to its content, and draws it at
## each tick of interface time, t = tick x `working_step` (not wall time), turned by the kit's own
## formula (`UiFormulas.working_position`). Saves `mark-0.png` to `mark-7.png` and a crop of the
## mark at each into the folder named by `--out=` (a user argument after `--`), and prints t and the
## position drawn. Run under a display (xvfb): see `.claude/docs/run-and-observe.md`.
extends Node

const OUT_ARG: String = "--out="
const EVIDENCE: String = "res://production/qa/evidence/"
const DEFAULT_OUT: String = "interface-kit-story-017-working-mark"
const SHEET_SCENE: String = "res://src/ui/screens/kit_sheet/kit_sheet.tscn"
const INTERFACE_LAYER: int = 10
const SETTLE_FRAMES: int = 6
## Where the mark sits on the sheet, in units (top right of the sheet's content), and how far round
## it the crop reaches.
const MARK_U: Rect2 = Rect2(600.0, 12.0, 12.0, 12.0)
const CROP_MARGIN_U: float = 4.0

var _parts: KitParts = null


func _ready() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var size_px: Vector2i = get_window().size
	var services: Services = Services.new()
	services.log_sink = RecordingLogSink.new()
	services.logger = Log.new(services.log_sink)
	var report: ValidationReport = BootStages.new().stage_2(services, false)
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
	_parts.text = Text.new(FixtureTextSource.new(), services.logger)
	_parts.text.load_language(&"en", report)
	_parts.look = KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, services.logger)
	_parts.logger = services.logger
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = INTERFACE_LAYER
	add_child(layer)
	var sheet: KitSheet = (load(SHEET_SCENE) as PackedScene).instantiate() as KitSheet
	var mark: KitWorkingMark = KitWorkingMark.new()
	mark.name = &"WorkingMark"
	mark.piece_id = &"working_mark"
	mark.place_u = MARK_U
	mark.anchor_to = KitPiece.AnchorTo.SHEET
	sheet.arrival_content().add_child(mark)
	sheet.setup(_parts)
	layer.add_child(sheet)
	sheet.lay_out_sheet()
	var out_dir: String = EVIDENCE + _out() + "/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	var scale: float = _parts.units.ui_scale()
	var crop: Rect2i = Rect2i(mark.get_global_rect().grow(CROP_MARGIN_U * scale))
	print("working mark: window %s, ui_scale %.4f, working_step %.3f, mark at %s px, row %s" % [
			size_px, scale, knobs.working_step, mark.get_global_rect(), mark.entry_now() != null])
	print("| tick | t s | position |")
	for tick: int in KitWorkingMark.POSITIONS:
		var t: float = float(tick) * knobs.working_step
		mark.turn_to(UiFormulas.working_position(t, knobs.working_step, KitWorkingMark.POSITIONS))
		var image: Image = await _draw()
		image.save_png(out_dir + "mark-%d.png" % tick)
		image.get_region(crop).save_png(out_dir + "mark-%d-crop.png" % tick)
		print("| %d | %.3f | %d |" % [tick, t, mark.position()])
	get_tree().quit()


func _draw() -> Image:
	for i: int in SETTLE_FRAMES:
		await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


func _out() -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(OUT_ARG):
			return arg.trim_prefix(OUT_ARG)
	return DEFAULT_OUT
