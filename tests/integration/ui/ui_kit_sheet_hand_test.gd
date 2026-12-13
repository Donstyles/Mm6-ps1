## Interface kit story 026, items carried from story 017 (lead rulings 2026-12-13): the kit sheet's
## five sample hands are content, children of `Sheet` (its `arrival_path`), so they settle with their
## words; each sits where its choice's drawn state puts it. The sheet's working mark sits inside the
## sheet, clear of its edge by `MARK_GAP_U`, and over no other piece. Built from the shipped look at
## 1920 by 1080 (3 pixels a unit).
extends "res://tests/support/test_case.gd"

const SHEET_SCENE: String = "res://src/ui/screens/kit_sheet/kit_sheet.tscn"
const FULL_HD: Vector2i = Vector2i(1920, 1080)
const SAMPLES: int = 5
const MARK_PATH: NodePath = ^"Sheet/WorkingMark"
## The least gap, in units, between the working mark and the sheet's edge.
const MARK_GAP_U: float = 4.0

var _harness: DataHarness = null
var _parts: KitParts = null
var _sheet: KitSheet = null


func before_each() -> void:
	super.before_each()
	_harness = KitLookRows.load_files(KitLookRows.files())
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
	_parts.units.refill(FULL_HD, UiUnits.TextSize.STANDARD, true, false, true)
	_sheet = (load(SHEET_SCENE) as PackedScene).instantiate() as KitSheet
	_sheet.setup(_parts)
	scene_root.add_child(_sheet)
	_sheet.lay_out_sheet()


func after_each() -> void:
	if _sheet != null:
		_sheet.free()
	_sheet = null
	super.after_each()


func _hands(node: Node, out: Array[KitHand]) -> void:
	for child: Node in node.get_children():
		var hand: KitHand = child as KitHand
		if hand != null:
			out.append(hand)
		_hands(child, out)


func test_kit_sheet_the_sample_hands_are_content_under_sheet() -> void:
	var content: Control = _sheet.arrival_content()
	assert_eq(content.name, &"Sheet", "the sheet's arrival content")
	var hands: Array[KitHand] = []
	_hands(_sheet, hands)
	assert_eq(hands.size(), SAMPLES, "one hand a sample")
	for hand: KitHand in hands:
		assert_eq(hand.get_parent(), content, "%s is a child of Sheet" % hand.name)


func test_kit_sheet_each_hand_sits_where_its_choice_puts_it() -> void:
	var shown: int = 0
	for path: NodePath in KitSheet.SAMPLE_PATHS:
		var choice: KitChoice = _sheet.get_node(path) as KitChoice
		var hand: KitHand = _sheet.get_node(^"Sheet").get_node_or_null(NodePath("Hand%s" % choice.name)) as KitHand
		assert_not_null(hand, "the hand of %s" % choice.name)
		if hand == null:
			continue
		var place: Rect2 = choice.hand_rect_u()
		assert_eq(hand.visible, place.has_area(), "%s's hand shown as its state says" % choice.name)
		if place.has_area():
			shown += 1
			assert_eq(hand.rect_u(), place, "%s's hand beside it" % choice.name)
	assert_true(shown > 0, "some hands are shown")


func test_kit_sheet_the_working_mark_sits_inside_the_sheet_over_no_other_piece() -> void:
	var mark: KitWorkingMark = _sheet.get_node_or_null(MARK_PATH) as KitWorkingMark
	assert_not_null(mark, "the sheet's working mark")
	if mark == null:
		return
	var sheet: KitPiece = _sheet.get_node(^"Sheet") as KitPiece
	assert_true(sheet.rect_u().grow(-MARK_GAP_U).encloses(mark.rect_u()),
			"mark %s inside sheet %s by %s units" % [mark.rect_u(), sheet.rect_u(), MARK_GAP_U])
	for child: Node in sheet.get_children():
		var piece: KitPiece = child as KitPiece
		if piece == null or piece == mark or piece is KitHand or not piece.visible:
			continue
		assert_false(piece.rect_u().intersects(mark.rect_u()), "the mark is clear of %s" % piece.name)
	assert_eq(mark.piece_kind(), &"working_mark", "a kit working mark")
