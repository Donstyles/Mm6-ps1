## Interface kit story 013's pictures (AC-47, AC-65; ADR-0011 Decision 10): builds the kit sheet from
## the shipped data and text at the window the engine was launched with (`--resolution WxH`) with
## the real renderer, at the text size named by `--text-size=standard|large|largest` and with plain
## lettering when `--plain` is given (user arguments after `--`). It shows the reason line's sample
## reason and, on the table under the sheet, a sample of small capitals at the kit's small-capital
## size (no kit piece letters small capitals on the sheet yet: the key tile is unbuilt). It saves the
## picture, a crop of each voice's sample magnified twice with a ruler overlay (a tick each 2 px, a
## long tick each 10, green rows at the ink's top and bottom), and prints per sample the kit's set
## size, the face's body, the lines apart and the ink measured on the picture. Run under a display
## (xvfb): see `.claude/docs/run-and-observe.md`.
extends Node

const OUT_DIR: String = "res://production/qa/evidence/interface-kit-story-013-voices/"
const SETTLE_FRAMES: int = 12
const SHEET_SCENE: String = "res://src/ui/screens/kit_sheet/kit_sheet.tscn"
const INTERFACE_LAYER: int = 10
const SIZE_ARG: String = "--text-size="
const PLAIN_ARG: String = "--plain"
const SIZE_WORDS: Array[String] = ["standard", "large", "largest"]
const MAGNIFY: int = 2
const CROP_W_MAX: int = 700
## Where the small-capital sample lies, in units inside the sheet frame (on the table, under the sheet).
const SMALL_CAPS_U: Rect2 = Rect2(44.0, 341.0, 200.0, 18.0)
const SMALL_CAPS_WORDS: String = "SMALL CAPITALS HELD"
## A pixel is ink when its colour is this far from the ground, summed over the three channels.
const INK_DIFF: float = 0.25
const SAMPLES: Array[NodePath] = [^"Sheet/Title", ^"Sheet/Label", ^"Sheet/Rest", ^"Sheet/ReasonLine",
	^"Sheet/TextBlock"]
const RULER: Color = Color(1.0, 0.0, 1.0)
const INK_EDGE: Color = Color(0.0, 0.8, 0.0)

var _parts: KitParts = null
var _caps_box: Control = null
var _caps_px: int = 0


func _ready() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var window: Window = get_window()
	var size_px: Vector2i = window.size
	var text_size: int = _text_size()
	var plain: bool = OS.get_cmdline_user_args().has(PLAIN_ARG)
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
	_parts = KitParts.new()
	_parts.units = UiUnits.new(knobs)
	_parts.units.refill(size_px, text_size as UiUnits.TextSize, true, plain, true)
	_parts.text = services.text
	_parts.look = KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, services.logger)
	_parts.logger = services.logger
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = INTERFACE_LAYER
	add_child(layer)
	var sheet: KitSheet = (load(SHEET_SCENE) as PackedScene).instantiate() as KitSheet
	sheet.setup(_parts)
	layer.add_child(sheet)
	sheet.lay_out_sheet()
	(sheet.get_node(^"Sheet/ReasonLine") as KitReasonLine).show_reason(KitSheet.REASON_KEY)
	_caps_box = Control.new()
	var caps_px: Rect2i = _parts.units.rect_px(Rect2(_parts.units.sheet_frame().position + SMALL_CAPS_U.position, SMALL_CAPS_U.size))
	_caps_box.position = Vector2(caps_px.position)
	_caps_box.size = Vector2(caps_px.size)
	_caps_px = _parts.units.font_px(UiFormulas.voice_body(&"small_caps", text_size), _parts.look.body_per_em(&"small_caps"))
	_caps_box.draw.connect(_draw_small_caps)
	layer.add_child(_caps_box)
	for i: int in SETTLE_FRAMES:
		await get_tree().process_frame
	var image: Image = get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var slug: String = "plain" if plain else SIZE_WORDS[text_size]
	image.save_png(OUT_DIR + "sheet-%s.png" % slug)
	var ground: Color = _parts.look.ground(&"vellum")
	print("kit voices: window %s, picture %s, size %s, plain %s, report errors %d" % [size_px, image.get_size(),
			SIZE_WORDS[text_size], plain, report.entries().size()])
	print("| sample | voice set in | font px | face body px | lines apart px | ink top to bottom px | ink line tops |")
	for path: NodePath in SAMPLES:
		var piece: KitLettered = sheet.get_node(path) as KitLettered
		var rect: Rect2i = Rect2i(piece.get_global_rect())
		var runs: Array[Vector2i] = _ink_runs(image, rect, ground)
		var tops: PackedStringArray = PackedStringArray()
		for run: Vector2i in runs:
			tops.append(str(run.x - rect.position.y))
		var extent: int = (runs[0].y - runs[0].x + 1) if not runs.is_empty() else 0
		print("| %s | %s | %d | %.0f | %d | %d | %s |" % [piece.piece_id, piece.lettering_voice(), piece.font_px(),
				piece.lettering_font().get_height(piece.font_px()), piece.line_px(), extent, ", ".join(tops)])
		_save_crop(image, rect, runs, "crop-%s-%s.png" % [piece.piece_id, slug])
	var caps_rect: Rect2i = Rect2i(_caps_box.get_global_rect())
	var caps_runs: Array[Vector2i] = _ink_runs(image, caps_rect, ground)
	var caps_h: int = (caps_runs[0].y - caps_runs[0].x + 1) if not caps_runs.is_empty() else 0
	print("| small_caps sample | small_caps | %d | %.0f | - | capitals %d | - |" % [_caps_px,
			_parts.look.face(&"small_caps").get_height(_caps_px), caps_h])
	_save_crop(image, caps_rect, caps_runs, "crop-small-caps-%s.png" % slug)
	get_tree().quit()


func _text_size() -> int:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(SIZE_ARG):
			return maxi(0, SIZE_WORDS.find(arg.trim_prefix(SIZE_ARG)))
	return 0


func _draw_small_caps() -> void:
	_caps_box.draw_rect(Rect2(Vector2.ZERO, _caps_box.size), _parts.look.ground(&"vellum"))
	var font: Font = _parts.look.face(&"small_caps")
	var baseline: float = (_caps_box.size.y + font.get_ascent(_caps_px) - font.get_descent(_caps_px)) * 0.5
	_caps_box.draw_string(font, Vector2(6.0, baseline), SMALL_CAPS_WORDS, HORIZONTAL_ALIGNMENT_LEFT, -1.0,
			_caps_px, _parts.look.ink(&"ink"))


# The runs of picture rows inside `rect` holding any ink (a pixel far from `ground`): (first, last).
func _ink_runs(image: Image, rect: Rect2i, ground: Color) -> Array[Vector2i]:
	var runs: Array[Vector2i] = []
	var start: int = -1
	for y: int in range(rect.position.y, rect.end.y + 1):
		var inked: bool = y < rect.end.y and _row_inked(image, y, rect.position.x, rect.end.x, ground)
		if inked and start < 0:
			start = y
		elif not inked and start >= 0:
			runs.append(Vector2i(start, y - 1))
			start = -1
	return runs


func _row_inked(image: Image, y: int, from_x: int, to_x: int, ground: Color) -> bool:
	for x: int in range(from_x, mini(to_x, image.get_width())):
		var c: Color = image.get_pixel(x, y)
		if absf(c.r - ground.r) + absf(c.g - ground.g) + absf(c.b - ground.b) > INK_DIFF:
			return true
	return false


# A crop of `rect` (its left part, at most CROP_W_MAX wide) magnified, with a ruler down its left
# edge and green rows at each ink run's top and bottom.
func _save_crop(image: Image, rect: Rect2i, runs: Array[Vector2i], file: String) -> void:
	var region: Rect2i = Rect2i(rect.position, Vector2i(mini(rect.size.x, CROP_W_MAX), rect.size.y))
	var crop: Image = image.get_region(region)
	for run: Vector2i in runs:
		for y: int in [run.x - region.position.y, run.y - region.position.y]:
			for x: int in range(12, crop.get_width()):
				if x % 4 < 2:
					crop.set_pixel(x, y, INK_EDGE)
	for y: int in crop.get_height():
		var tick: int = 10 if y % 10 == 0 else (4 if y % 2 == 0 else 0)
		for x: int in tick:
			crop.set_pixel(x, y, RULER)
	crop.resize(region.size.x * MAGNIFY, region.size.y * MAGNIFY, Image.INTERPOLATE_NEAREST)
	crop.save_png(OUT_DIR + file)
