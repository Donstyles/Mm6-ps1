## Interface kit story 013 (TR-ui-012; Interface foundation rules 35 and 36, AC-47 and AC-65): the
## kit sheet at 1920 by 1080 (3 px a unit) from the shipped look and text, at each text size and
## with plain lettering. The face's body (ascent plus descent at the size set) is 30, 45 and 60 px
## for the reading face, 51 for the hand, 75 for the title, each to within 2; the text block's
## lines are 36, 54 and 72 apart; small capitals are 30 at every size; plain lettering letters the
## labels and choices in the reading face at 45. The look rows are the factory's with the shipped
## voices of the title, text block and reason line rows. The pictures are
## `tests/visual/kit_sheet_voices_capture.gd`'s.
extends "res://tests/support/test_case.gd"

const SHEET_SCENE: String = "res://src/ui/screens/kit_sheet/kit_sheet.tscn"
const FULL_HD: Vector2i = Vector2i(1920, 1080)
const TOLERANCE: float = 2.0
const SIZES: Array[UiUnits.TextSize] = [UiUnits.TextSize.STANDARD, UiUnits.TextSize.LARGE,
	UiUnits.TextSize.LARGEST]
const READING_PX: Array[float] = [30.0, 45.0, 60.0]
const READING_LINES_PX: Array[int] = [36, 54, 72]
const HAND_PX: float = 51.0
const HAND_LINES_PX: int = 60
const TITLE_PX: float = 75.0
const PLAIN_HAND_PX: float = 45.0
const SMALL_CAPS_PX: float = 30.0
const TITLE_PATH: NodePath = ^"Sheet/Title"
const LABEL_PATH: NodePath = ^"Sheet/Label"
const CHOICE_PATH: NodePath = ^"Sheet/Rest"
const BLOCK_PATH: NodePath = ^"Sheet/TextBlock"
const REASON_PATH: NodePath = ^"Sheet/ReasonLine"

var _harness: DataHarness = null
var _parts: KitParts = null
var _sheet: KitSheet = null


func before_each() -> void:
	super.before_each()
	_harness = KitLookRows.load_files(KitLookRows.files(_look_rows()))
	var knobs: KitKnobs = _harness.catalog.knobs(&"ui_knobs") as KitKnobs
	var entries: Array[KitLookEntry] = []
	entries.assign(_harness.catalog.records(&"ui_look"))
	var faces: Array[KitFace] = []
	faces.assign(_harness.catalog.records(&"ui_faces"))
	var inks: Array[KitTone] = []
	inks.assign(_harness.catalog.records(&"ui_inks"))
	var grounds: Array[KitTone] = []
	grounds.assign(_harness.catalog.records(&"ui_grounds"))
	_parts = KitParts.new()
	_parts.units = UiUnits.new(knobs)
	_parts.look = KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, _harness.logger)
	_parts.logger = _harness.logger
	_parts.text = Text.new(ResDataSource.new(), _harness.logger)
	_parts.text.load_language(&"en", ValidationReport.new())
	_sheet = (load(SHEET_SCENE) as PackedScene).instantiate() as KitSheet
	_sheet.setup(_parts)
	scene_root.add_child(_sheet)


# The factory's rows and the three voices' pieces on the sheet, as the shipped rows letter them.
static func _look_rows() -> Array:
	var rows: Array = KitLookRows.look_rows()
	rows.append(KitLookRows.look_row("title", "rest", {"voice": "title"}))
	rows.append(KitLookRows.look_row("text_block", "rest", {"voice": "reading"}))
	rows.append(KitLookRows.look_row("reason_line", "rest", {"voice": "reading", "ink": "note_ink"}))
	return rows


func after_each() -> void:
	if _sheet != null:
		_sheet.free()
	_sheet = null
	super.after_each()


func _lay_out(text_size: UiUnits.TextSize, plain: bool) -> void:
	_parts.units.refill(FULL_HD, text_size, true, plain, true)
	_sheet.lay_out_sheet()


func _piece(path: NodePath) -> KitLettered:
	return _sheet.get_node(path) as KitLettered


# The face's body at the size the piece sets: ascent plus descent (ADR-0011 Decision 2 rule 3).
func _body_px(piece: KitLettered) -> float:
	return piece.lettering_font().get_height(piece.font_px())


func test_voices_the_kit_sheet_has_a_title_a_text_block_and_a_reason_line() -> void:
	assert_true(_sheet.get_node(TITLE_PATH) is KitTitle)
	assert_true(_sheet.get_node(BLOCK_PATH) is KitTextBlock)
	assert_true(_sheet.get_node(REASON_PATH) is KitReasonLine)
	assert_eq(_piece(TITLE_PATH).entry_now().voice, &"title")
	assert_eq(_piece(BLOCK_PATH).entry_now().voice, &"reading")


func test_voices_reading_body_and_lines_follow_the_text_size() -> void:
	for index: int in SIZES.size():
		_lay_out(SIZES[index], false)
		var block: KitTextBlock = _piece(BLOCK_PATH) as KitTextBlock
		assert_almost_eq(_body_px(block), READING_PX[index], TOLERANCE, "reading body at size %d" % index)
		assert_eq(block.line_px(), READING_LINES_PX[index], "reading lines apart at size %d" % index)
		assert_true(block.lines_shown() >= 2, "the block shows two lines or more at size %d" % index)
		assert_almost_eq(_body_px(_piece(REASON_PATH)), READING_PX[index], TOLERANCE)


func test_voices_hand_and_title_keep_their_size_at_every_text_size() -> void:
	for text_size: UiUnits.TextSize in SIZES:
		_lay_out(text_size, false)
		assert_almost_eq(_body_px(_piece(LABEL_PATH)), HAND_PX, TOLERANCE)
		assert_almost_eq(_body_px(_piece(CHOICE_PATH)), HAND_PX, TOLERANCE)
		assert_eq(_piece(LABEL_PATH).line_px(), HAND_LINES_PX)
		assert_almost_eq(_body_px(_piece(TITLE_PATH)), TITLE_PX, TOLERANCE)


func test_voices_small_capitals_are_one_size_at_every_text_size() -> void:
	var face: Font = _parts.look.face(&"small_caps")
	for text_size: UiUnits.TextSize in SIZES:
		_lay_out(text_size, false)
		var px: int = _parts.units.font_px(UiFormulas.voice_body(&"small_caps", text_size),
				_parts.look.body_per_em(&"small_caps"))
		assert_almost_eq(face.get_height(px), SMALL_CAPS_PX, TOLERANCE)


func test_voices_plain_lettering_swaps_the_hand_for_the_reading_face_at_45_px() -> void:
	for text_size: UiUnits.TextSize in SIZES:
		_lay_out(text_size, true)
		for path: NodePath in [LABEL_PATH, CHOICE_PATH]:
			var piece: KitLettered = _piece(path)
			assert_eq(piece.lettering_voice(), &"reading")
			assert_eq(piece.lettering_font(), _parts.look.face(&"reading"))
			assert_almost_eq(_body_px(piece), PLAIN_HAND_PX, TOLERANCE)
		assert_eq(_piece(TITLE_PATH).lettering_voice(), &"title", "the title face is unchanged")
		assert_almost_eq(_body_px(_piece(TITLE_PATH)), TITLE_PX, TOLERANCE)
		assert_eq(_piece(REASON_PATH).lettering_voice(), &"reading", "the reason line stays upright")
