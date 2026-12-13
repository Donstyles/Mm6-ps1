## Interface kit stories 016 and 017's pictures (formula 9, rule 42, AC-57; ADR-0011 Decision 6 step
## 4): builds the kit sheet from the shipped look at the window the engine was launched with
## (`--resolution WxH`) with the real renderer and draws its arrival frame by frame at 60 frames a
## second of interface time (t = frame / 60, not wall time), placing the content with the kit's own
## `Kit.place_arrival` and formula 9's `settle`. The clear colour stands in for the world picture
## (magenta), so a frame that shows any of it inside the canvas is counted. Saves each frame into
## the folder named by `--out=` (a user argument after `--`) and prints, per frame, t, settle in
## units, the content's offset in pixels and how many world pixels show. Run under a display
## (xvfb): see `.claude/docs/run-and-observe.md`.
extends Node

const OUT_ARG: String = "--out="
const EVIDENCE: String = "res://production/qa/evidence/"
const DEFAULT_OUT: String = "interface-kit-story-016-arrival"
const SHEET_SCENE: String = "res://src/ui/screens/kit_sheet/kit_sheet.tscn"
const INTERFACE_LAYER: int = 10
const SETTLE_FRAMES: int = 6
const FRAME_RATE: float = 60.0
## Frames drawn: 0 to 0.15 s (the art bible's limit), one past the arrival's end.
const FRAMES: int = 10
## The stand-in for the world picture behind the interface.
const WORLD: Color = Color(1.0, 0.0, 1.0)

var _parts: KitParts = null
var _sheet: KitSheet = null


func _ready() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var size_px: Vector2i = get_window().size
	RenderingServer.set_default_clear_color(WORLD)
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
	_sheet = (load(SHEET_SCENE) as PackedScene).instantiate() as KitSheet
	_sheet.setup(_parts)
	layer.add_child(_sheet)
	_sheet.lay_out_sheet()
	var content: Control = _sheet.arrival_content()
	var place: Rect2 = content.get_global_rect()
	var out_dir: String = EVIDENCE + _out() + "/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	print("kit arrival: window %s, ui_scale %.4f, settle_dist %.2f, arrive_time %.3f, content %s at %s" % [
			size_px, _parts.units.ui_scale(), knobs.settle_dist, knobs.arrive_time, content.name, place])
	print("| frame | t s | settle u | offset px | below its place | rect moved | world px |")
	for frame: int in FRAMES:
		var t: float = float(frame) / FRAME_RATE
		var settle_u: float = UiFormulas.settle(t, knobs.settle_dist, knobs.arrive_time, _parts.units.motion_on())
		Kit.place_arrival(content, settle_u, _parts.units.ui_scale())
		var image: Image = await _draw()
		image.save_png(out_dir + "arrival-%02d.png" % frame)
		var offset: Vector2 = content.offset_transform_position if content.offset_transform_enabled else Vector2.ZERO
		print("| %d | %.4f | %.2f | %.0f | %s | %s | %d |" % [frame, t, settle_u, offset.y, offset.y > 0.0,
				content.get_global_rect() != place, _world_pixels(image)])
	get_tree().quit()


func _draw() -> Image:
	for i: int in SETTLE_FRAMES:
		await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


# The canvas is the whole window: every pixel of the stand-in world colour counts.
func _world_pixels(image: Image) -> int:
	var count: int = 0
	for y: int in image.get_height():
		for x: int in image.get_width():
			var c: Color = image.get_pixel(x, y)
			if c.r > 0.98 and c.g < 0.02 and c.b > 0.98:
				count += 1
	return count


func _out() -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(OUT_ARG):
			return arg.trim_prefix(OUT_ARG)
	return DEFAULT_OUT
