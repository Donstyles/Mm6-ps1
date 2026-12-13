## Interface kit story 014's pictures (AC-48, AC-50; ADR-0011 Decision 10): builds the kit sheet from
## the shipped look at the window the engine was launched with (`--resolution WxH`) with the real
## renderer, in the language named by `--lang=en|long40` (`long40` is the test language in
## `tests/fixtures/text/long40/`) and at the text size named by `--text-size=standard|large|largest`
## (user arguments after `--`). The sheet's `fit` choice is drawn Focused and, when its words end in
## an ellipsis, the reason line shows them in full, as the kit's present step does for the piece
## with focus. With `--scroll` the text block holds the long reading, is scrolled with its fortieth
## line at the top, and is pictured before and after the text size changes to the next size. It
## saves the picture and prints, per one-line piece, whether it is shortened, the width of its
## words in full, its room and what it draws. Run under a display (xvfb): see
## `.claude/docs/run-and-observe.md`.
extends Node

const OUT_DIR: String = "res://production/qa/evidence/interface-kit-story-014-fitting/"
const SETTLE_FRAMES: int = 12
const SHEET_SCENE: String = "res://src/ui/screens/kit_sheet/kit_sheet.tscn"
const INTERFACE_LAYER: int = 10
const SIZE_ARG: String = "--text-size="
const LANG_ARG: String = "--lang="
const SCROLL_ARG: String = "--scroll"
const SIZE_WORDS: Array[String] = ["standard", "large", "largest"]
const LONG_READ: StringName = &"ui.kit_sheet.long_read"
## The fortieth line, counting from 0.
const TOP_LINE: int = 39

var _parts: KitParts = null
var _sheet: KitSheet = null


func _ready() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var size_px: Vector2i = get_window().size
	var text_size: int = _text_size()
	var language: StringName = _language()
	var scroll: bool = OS.get_cmdline_user_args().has(SCROLL_ARG)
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
	_parts.units.refill(size_px, text_size as UiUnits.TextSize, true, false, true)
	_parts.text = Text.new(FixtureTextSource.new(), services.logger)
	_parts.text.load_language(language, report)
	_parts.look = KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, services.logger)
	_parts.logger = services.logger
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = INTERFACE_LAYER
	add_child(layer)
	_sheet = (load(SHEET_SCENE) as PackedScene).instantiate() as KitSheet
	var block: KitTextBlock = _sheet.get_node(^"Sheet/TextBlock") as KitTextBlock
	if scroll:
		block.text_key = LONG_READ
	_sheet.setup(_parts)
	layer.add_child(_sheet)
	var fit: KitChoice = _sheet.get_node(KitSheet.FIT_PATH) as KitChoice
	fit.set_look(KitPiece.Look.FOCUSED)
	_sheet.lay_out_sheet()
	var line: KitReasonLine = _sheet.get_node(^"Sheet/ReasonLine") as KitReasonLine
	if fit.is_shortened():
		line.show_full_words(fit.full_words())
	else:
		line.show_reason(KitSheet.REASON_KEY)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var slug: String = "%s-%s" % [language, SIZE_WORDS[text_size]]
	print("kit fitting: window %s, language %s, size %s, report entries %d" % [size_px, language,
			SIZE_WORDS[text_size], report.entries().size()])
	if scroll:
		block.scroll_to_line(TOP_LINE)
		var first_char: int = block.line_start_char(TOP_LINE)
		await _save("scroll-%s-before.png" % slug)
		var next_size: int = (text_size + 1) % SIZE_WORDS.size()
		_parts.units.refill(size_px, next_size as UiUnits.TextSize, true, false, true)
		_sheet.lay_out_sheet()
		await _save("scroll-%s-after-%s.png" % [slug, SIZE_WORDS[next_size]])
		print("scroll: line %d starts at character %d ('%s'); after the change to %s the first line is %d of %d, character in view %s" % [
				TOP_LINE, first_char, _parts.text.line(LONG_READ).substr(first_char, 24), SIZE_WORDS[next_size],
				block.first_line(), block.line_count(), block.char_in_view(first_char)])
		get_tree().quit()
		return
	await _save("sheet-%s.png" % slug)
	print("| piece | shortened | words in full px | room px | drawn px | box h px | line h px |")
	for node: Node in _sheet.find_children("*", "", true, false):
		var piece: KitLettered = node as KitLettered
		if piece == null or piece is KitTextBlock:
			continue
		print("| %s | %s | %.0f | %.0f | %.0f | %.0f | %.0f |" % [piece.piece_id, piece.is_shortened(),
				piece.full_width_px(), piece.words_width_px(), piece.drawn_width_px(), piece.size.y, piece.line_height_px()])
	print("| text_block | lines %d, shown %d | width %.0f |" % [block.line_count(), block.lines_shown(), block.words_width_px()])
	print("reason line shows: %s" % line.shown_words())
	get_tree().quit()


func _save(file: String) -> void:
	for i: int in SETTLE_FRAMES:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(OUT_DIR + file)


func _text_size() -> int:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(SIZE_ARG):
			return maxi(0, SIZE_WORDS.find(arg.trim_prefix(SIZE_ARG)))
	return 0


func _language() -> StringName:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(LANG_ARG):
			return StringName(arg.trim_prefix(LANG_ARG))
	return &"en"
