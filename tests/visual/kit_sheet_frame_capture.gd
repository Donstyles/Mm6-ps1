## Interface kit stories 012 and 013's pictures (AC-04's interface half; ADR-0011 Decision 10): builds
## the kit sheet from the shipped data and text at the window the engine was launched with
## (`--resolution WxH`) with the real renderer, saves one picture named by the window's size, and at
## the size named by `--crops=WxH` (a user argument after `--`) two crops magnified four times by
## nearest pixel: a letter of the title and the sheet plate's top left corner. It prints the sheet
## frame measured on the picture: the run of the table's tone through the frame, each way. Run
## under a display (xvfb): see `.claude/docs/run-and-observe.md`.
extends Node

const OUT_DIR: String = "res://production/qa/evidence/interface-kit-story-012-sheet-frame/"
const SETTLE_FRAMES: int = 12
const SHEET_SCENE: String = "res://src/ui/screens/kit_sheet/kit_sheet.tscn"
const INTERFACE_LAYER: int = 10
const CROPS_ARG: String = "--crops="
const MAGNIFY: int = 4
## Crop sizes in screen pixels, before magnifying.
const LETTER_CROP: Vector2i = Vector2i(64, 64)
const EDGE_CROP: Vector2i = Vector2i(48, 48)
## Where the table's tone is sampled, in units inside the sheet frame (clear of the sheet plate).
const TONE_PROBE_U: Vector2 = Vector2(5.0, 5.0)


func _ready() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var window: Window = get_window()
	var size_px: Vector2i = window.size
	var services: Services = Services.new()
	services.log_sink = RecordingLogSink.new()
	services.logger = Log.new(services.log_sink)
	var stages: BootStages = BootStages.new()
	var report: ValidationReport = stages.stage_2(services, false)
	stages.stage_3(services, report)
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
	parts.units.refill(size_px, UiUnits.TextSize.STANDARD, false, false, true)
	parts.text = services.text
	parts.look = KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, services.logger)
	parts.logger = services.logger
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = INTERFACE_LAYER
	add_child(layer)
	var sheet: KitSheet = (load(SHEET_SCENE) as PackedScene).instantiate() as KitSheet
	sheet.setup(parts)
	layer.add_child(sheet)
	sheet.lay_out_sheet()
	for i: int in SETTLE_FRAMES:
		await get_tree().process_frame
	var image: Image = get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var tag: String = "%dx%d" % [size_px.x, size_px.y]
	image.save_png(OUT_DIR + "sheet-%s.png" % tag)
	var frame_px: Rect2i = _measure_frame(image, parts.units.origin_px(parts.units.sheet_frame().position + TONE_PROBE_U))
	print("kit sheet frame: window %s, picture %s, scale %s, frame measured %s, above %d, below %d, report errors %d" % [
			size_px, image.get_size(), parts.units.ui_scale(), frame_px, frame_px.position.y,
			image.get_height() - frame_px.end.y, report.entries().size()])
	if _crops_wanted(tag):
		var title: Control = sheet.get_node(^"Sheet/Title") as Control
		var letter_at: Vector2i = Vector2i(title.get_global_rect().position) + Vector2i(0, int(title.size.y / 2.0) - LETTER_CROP.y / 2)
		_save_crop(image, Rect2i(letter_at, LETTER_CROP), "crop-4x-letter-%s.png" % tag)
		var plate: Control = sheet.get_node(^"Sheet") as Control
		var corner: Vector2i = Vector2i(plate.get_global_rect().position) - EDGE_CROP / 2
		_save_crop(image, Rect2i(corner, EDGE_CROP), "crop-4x-plate-edge-%s.png" % tag)
	get_tree().quit()


func _crops_wanted(tag: String) -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(CROPS_ARG) and arg.trim_prefix(CROPS_ARG) == tag:
			return true
	return false


func _save_crop(image: Image, rect: Rect2i, file: String) -> void:
	var crop: Image = image.get_region(rect)
	crop.resize(rect.size.x * MAGNIFY, rect.size.y * MAGNIFY, Image.INTERPOLATE_NEAREST)
	crop.save_png(OUT_DIR + file)


# The run of the probe pixel's tone through it, each way: the table as drawn.
func _measure_frame(image: Image, probe: Vector2i) -> Rect2i:
	var tone: Color = image.get_pixelv(probe)
	var left: int = probe.x
	while left > 0 and image.get_pixel(left - 1, probe.y).is_equal_approx(tone):
		left -= 1
	var right: int = probe.x
	while right < image.get_width() - 1 and image.get_pixel(right + 1, probe.y).is_equal_approx(tone):
		right += 1
	var top: int = probe.y
	while top > 0 and image.get_pixel(probe.x, top - 1).is_equal_approx(tone):
		top -= 1
	var bottom: int = probe.y
	while bottom < image.get_height() - 1 and image.get_pixel(probe.x, bottom + 1).is_equal_approx(tone):
		bottom += 1
	return Rect2i(left, top, right - left + 1, bottom - top + 1)
