## Interface kit story 012 (TR-ui-002 to TR-ui-004; Interface foundation rules 1 to 3, AC-04's
## interface half): the kit sheet's table is the sheet frame of formula 3, placed by Decision 2's
## edge rule, and the sheet lies inside it at every one of Decision 10's six windows. At 1680 by
## 1050 the frame is 1680 wide and 945 high with 52.5 above and below (edges at 53 and 998); at
## 16:9 it is the whole window; at 2560 by 1080 it stands in the middle with the canvas either side.
## The pictures are `tests/visual/kit_sheet_frame_capture.gd`'s.
extends "res://tests/support/test_case.gd"

const SHEET_SCENE: String = "res://src/ui/screens/kit_sheet/kit_sheet.tscn"
const TABLE_PATH: NodePath = ^"Table"
const PLATE_PATH: NodePath = ^"Sheet"
const WIDE_16_10: Vector2i = Vector2i(1680, 1050)
const FULL_HD: Vector2i = Vector2i(1920, 1080)
const WIDE_21_9: Vector2i = Vector2i(2560, 1080)
## Decision 10's six windows.
const WINDOWS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1680, 1050),
	Vector2i(1920, 1080), Vector2i(2560, 1080), Vector2i(3840, 2160)]
## At 1680 by 1050 (ui_scale 2.625) the frame's edges at 20 and 380 units round to 53 and 998.
const FRAME_16_10_PX: Rect2 = Rect2(0.0, 53.0, 1680.0, 945.0)
## Within one screen pixel of formula 3's 52.5 above and below.
const BAND_16_10: float = 52.5
const BAND_TOLERANCE: float = 0.5
## 2560 by 1080 (ui_scale 3): the frame's left edge at 106.67 units is pixel 320.
const FRAME_21_9_PX: Rect2 = Rect2(320.0, 0.0, 1920.0, 1080.0)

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
	_sheet = (load(SHEET_SCENE) as PackedScene).instantiate() as KitSheet
	_sheet.setup(_parts)
	scene_root.add_child(_sheet)


func after_each() -> void:
	if _sheet != null:
		_sheet.free()
	_sheet = null
	super.after_each()


func _lay_out_at(window: Vector2i) -> void:
	_parts.units.refill(window, UiUnits.TextSize.STANDARD, false, false, true)
	_sheet.lay_out_sheet()


func _table_px() -> Rect2:
	return (_sheet.get_node(TABLE_PATH) as Control).get_global_rect()


func _plate_px() -> Rect2:
	return (_sheet.get_node(PLATE_PATH) as Control).get_global_rect()


func test_sheet_frame_at_1680_by_1050_is_1680_by_945_with_52_5_above_and_below() -> void:
	_lay_out_at(WIDE_16_10)
	var table: Rect2 = _table_px()
	assert_eq(table, FRAME_16_10_PX, "the table is the sheet frame by Decision 2's edge rule")
	assert_almost_eq(table.position.y, BAND_16_10, BAND_TOLERANCE, "the band above")
	assert_almost_eq(float(WIDE_16_10.y) - table.end.y, BAND_16_10, BAND_TOLERANCE, "the band below")


func test_sheet_frame_at_1920_by_1080_is_the_whole_window() -> void:
	_lay_out_at(FULL_HD)
	assert_eq(_table_px(), Rect2(Vector2.ZERO, Vector2(FULL_HD)), "a 16:9 frame is the whole window")


func test_sheet_frame_at_2560_by_1080_stands_in_the_middle() -> void:
	_lay_out_at(WIDE_21_9)
	assert_eq(_table_px(), FRAME_21_9_PX, "the frame is centred on a 21:9 canvas")


func test_sheet_lies_inside_the_frame_at_each_of_the_six_windows() -> void:
	for window: Vector2i in WINDOWS:
		_lay_out_at(window)
		var table: Rect2 = _table_px()
		assert_eq(table, _parts.units.rect_px(_parts.units.sheet_frame()) as Rect2, "table at %s" % window)
		assert_true(table.encloses(_plate_px()), "the sheet inside the frame at %s" % window)
