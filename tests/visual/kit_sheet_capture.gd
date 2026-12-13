## Interface kit story 007's screenshots (AC-08): builds the kit sheet from the shipped data and
## text at 1920x1080 with the real renderer, saves the picture and a greyscale copy, then quits.
## Run under a display (xvfb): see `.claude/docs/run-and-observe.md`.
extends Node

const OUT_DIR: String = "res://production/qa/evidence/interface-kit-story-007-five-states/"
const SHOT: String = "01-five-states.png"
const GREY_SHOT: String = "02-five-states-grey.png"
const WINDOW: Vector2i = Vector2i(1920, 1080)
const SETTLE_FRAMES: int = 12
const SHEET_SCENE: String = "res://src/ui/screens/kit_sheet/kit_sheet.tscn"
const INTERFACE_LAYER: int = 10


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
	parts.units.refill(window.size, UiUnits.TextSize.STANDARD, false, false, true)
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
	image.save_png(OUT_DIR + SHOT)
	for y: int in image.get_height():
		for x: int in image.get_width():
			var tone: float = image.get_pixel(x, y).get_luminance()
			image.set_pixel(x, y, Color(tone, tone, tone))
	image.save_png(OUT_DIR + GREY_SHOT)
	print("kit sheet: window %s, picture %s, scale %s, report errors %d" % [window.size, image.get_size(),
			parts.units.ui_scale(), report.entries().size()])
	get_tree().quit()
