## Interface kit story 020 (TR-ui-006; Interface foundation rule 15, AC-21; ADR-0011 Decision 4 and
## Validation 3): focus is never lost. At the start of each kit step `Focus.repair()` checks the
## focused piece; when it is gone or hidden, focus moves to the next row of its list, else the one
## before, else the layer's first. An empty list shows one Unavailable row with its "nothing here"
## words, and that row takes focus. It is not a choice (lead ruling 2026-12-13): its own kind,
## `empty_row`, lettered in the Unavailable ink with no stroke, and no act. With no piece left that
## takes focus, focus stays, no hand is drawn, and one fault is logged.
## Pieces are laid out against `PARENT` from the canvas origin, so their unit rects are absolute.
extends "res://tests/support/test_case.gd"

const WINDOW: Vector2i = Vector2i(1920, 1080)
const CANVAS: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const ROW_SIZE: Vector2 = Vector2(100.0, 17.0)
const LIST_U: Rect2 = Rect2(100.0, 40.0, 100.0, 100.0)
const ROW_GAP: float = 20.0
# The list's "nothing here" words, held in memory (no file read).
const NOTHING_KEY: StringName = &"ui.test.nothing_here"
const NOTHING_WORDS: String = "Nothing here yet."
const NOTE: String = "Test words (interface kit story 020)."

var _harness: DataHarness = null
var _sink: RecordingLogSink = null
var _parts: KitParts = null
var _knobs: KitKnobs = null
var _made: Array[Node] = []
var _focus: Focus = null


func before_each() -> void:
	_harness = KitLookRows.load_files(KitLookRows.files())
	_knobs = _harness.catalog.knobs(&"ui_knobs") as KitKnobs
	var units: UiUnits = UiUnits.new(_knobs)
	units.refill(WINDOW, UiUnits.TextSize.STANDARD, false, false, true)
	var entries: Array[KitLookEntry] = []
	entries.assign(_harness.catalog.records(&"ui_look"))
	var faces: Array[KitFace] = []
	faces.assign(_harness.catalog.records(&"ui_faces"))
	var inks: Array[KitTone] = []
	inks.assign(_harness.catalog.records(&"ui_inks"))
	var grounds: Array[KitTone] = []
	grounds.assign(_harness.catalog.records(&"ui_grounds"))
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	_parts = KitParts.new()
	_parts.units = units
	_parts.look = KitLook.new(entries, faces, inks, grounds, _knobs.pointer_size, logger)
	_parts.logger = logger
	_parts.text = _text(logger)
	_focus = Focus.new(_knobs.nav_side_weight, _parts)


func after_each() -> void:
	if _focus != null:
		_focus.teardown()
	_focus = null
	for node: Node in _made:
		if is_instance_valid(node):
			node.free()
	_made.clear()


# ---- builders ----

# An English `ui` file holding only the list's "nothing here" words.
func _text(logger: Log) -> Text:
	var entries: Dictionary = {}
	entries[String(NOTHING_KEY)] = {"words": NOTHING_WORDS, "note": NOTE}
	var file: Dictionary = {"schema": 1, "language": "en", "group": "ui", "entries": entries}
	var held: Dictionary = {}
	held[Text.TEXT_ROOT + "/en/ui.json"] = JSON.stringify(file)
	var made: Text = Text.new(MemoryDataSource.new(held), logger)
	made.load_language(&"en", ValidationReport.new())
	return made


func _root(id: StringName) -> KitPiece:
	var root: KitPiece = KitPiece.new()
	root.piece_id = id
	root.place_u = CANVAS
	root.setup_piece(_parts)
	_made.append(root)
	return root


func _add(parent: KitPiece, piece: KitPiece, id: StringName, place: Rect2) -> KitPiece:
	piece.piece_id = id
	piece.name = String(id)
	piece.place_u = place
	piece.anchor_to = KitPiece.AnchorTo.PARENT
	piece.setup_piece(_parts)
	parent.add_child(piece)
	return piece


func _row(list: KitList, id: StringName, index: int) -> KitChoice:
	return _add(list, KitChoice.new(), id, Rect2(Vector2(0.0, index * ROW_GAP), ROW_SIZE)) as KitChoice


# A list of rows a, b and c, its "nothing here" words `NOTHING_KEY`, laid out on its own layer.
func _abc_list(root: KitPiece) -> KitList:
	var list: KitList = KitList.new()
	list.empty_key = NOTHING_KEY
	_add(root, list, &"list", LIST_U)
	_row(list, &"a", 0)
	_row(list, &"b", 1)
	_row(list, &"c", 2)
	root.lay_out(Vector2.ZERO)
	return list


func _id() -> StringName:
	var piece: KitPiece = _focus.focused()
	return piece.piece_id if piece != null else &"<none>"


func _piece(list: KitList, id: StringName) -> KitPiece:
	for child: Node in list.get_children():
		var piece: KitPiece = child as KitPiece
		if piece != null and piece.piece_id == id:
			return piece
	return null


# The shown pieces of `list` that take focus, as `describe()` gives them.
func _shown_rows(list: KitList) -> Array[PieceState]:
	var states: Array[PieceState] = []
	list.describe(states)
	var rows: Array[PieceState] = []
	for state: PieceState in states:
		if state.focusable and state.shown:
			rows.append(state)
	return rows


# ---- AC-21 ----

func test_repair_focus_on_b_b_removed_moves_to_c_then_a_then_the_nothing_here_row() -> void:
	var root: KitPiece = _root(&"screen")
	var list: KitList = _abc_list(root)
	_focus.push_layer(root, _piece(list, &"b"))
	assert_eq(_id(), &"b", "focus starts on b")

	_piece(list, &"b").free()
	_focus.repair()
	assert_eq(_id(), &"c", "b removed: focus on the next row, c")

	_piece(list, &"c").free()
	_focus.repair()
	assert_eq(_id(), &"a", "c removed: no row after it, focus on the one before, a")

	_piece(list, &"a").free()
	_focus.repair()
	var row: KitPiece = _focus.focused()
	assert_not_null(row, "a removed: a row has focus")
	if row == null:
		return
	assert_eq(row.get_parent(), list, "the row is the list's own")
	assert_true(row.is_unavailable(), "the row is Unavailable")
	assert_eq(row.drawn_look(), KitPiece.Look.UNAVAILABLE_FOCUSED, "drawn Unavailable with focus")
	assert_eq(row.piece_kind(), KitList.EMPTY_ROW_KIND, "not a choice: its own kind")
	assert_false(row.can_act(), "nothing acts on it")
	var entry: KitLookEntry = row.entry_now()
	assert_not_null(entry, "its look row loads")
	if entry != null:
		assert_eq(entry.kind, KitList.EMPTY_ROW_KIND, "drawn from its own look row")
		assert_eq(entry.ink, &"faded_ink", "lettered in the Unavailable ink")
		assert_eq(entry.stroke, &"none", "no stroke through its words")
	_focus.place_hand()
	assert_true(_focus.hand().visible, "the brass hand beside it: it has focus")
	var rows: Array[PieceState] = _shown_rows(list)
	assert_eq(rows.size(), 1, "one row shown")
	if rows.size() == 1:
		assert_eq(rows[0].words, NOTHING_WORDS, "with the list's \"nothing here\" words")
	assert_eq(_sink.fault_count(), 0, "no fault: focus was never lost")


func test_repair_the_nothing_here_row_is_made_once_over_many_steps() -> void:
	var root: KitPiece = _root(&"screen")
	var list: KitList = _abc_list(root)
	_focus.push_layer(root, _piece(list, &"a"))
	for id: StringName in [&"a", &"b", &"c"]:
		_piece(list, id).free()
	for step: int in 5:
		_focus.repair()
	assert_eq(list.get_child_count(), 1, "one child: the nothing-here row, never a second")
	assert_eq(_shown_rows(list).size(), 1, "one row shown")
	assert_eq(_focus.focused(), list.empty_row(), "it has focus")


func test_repair_hidden_rows_count_as_gone_and_the_list_shows_its_row() -> void:
	var root: KitPiece = _root(&"screen")
	var list: KitList = _abc_list(root)
	_focus.push_layer(root, _piece(list, &"c"))
	for id: StringName in [&"a", &"b", &"c"]:
		_piece(list, id).visible = false
	_focus.repair()
	assert_eq(_focus.focused(), list.empty_row(), "every row hidden: the nothing-here row has focus")
	assert_true(list.empty_row() != null and list.empty_row().visible, "and it is shown")


func test_repair_a_row_back_in_the_list_hides_the_nothing_here_row_and_takes_focus() -> void:
	var root: KitPiece = _root(&"screen")
	var list: KitList = _abc_list(root)
	_focus.push_layer(root, _piece(list, &"a"))
	for id: StringName in [&"a", &"b", &"c"]:
		_piece(list, id).free()
	_focus.repair()
	var empty: KitPiece = list.empty_row()
	assert_eq(_focus.focused(), empty, "empty: the nothing-here row has focus")
	var d: KitChoice = _row(list, &"d", 0)
	list.lay_out(LIST_U.position)
	_focus.repair()
	assert_false(empty.visible, "a row is back: the nothing-here row is hidden")
	assert_eq(_id(), &"d", "focus moves to the row that came back")
	assert_eq(_shown_rows(list).size(), 1, "one row shown, d")
	assert_eq(d.drawn_look(), KitPiece.Look.FOCUSED, "d drawn Focused")


func test_repair_a_list_that_empties_unfocused_shows_its_row_when_laid_out() -> void:
	var root: KitPiece = _root(&"screen")
	var list: KitList = _abc_list(root)
	var button: KitChoice = _add(root, KitChoice.new(), &"button", Rect2(300.0, 40.0, 100.0, 17.0)) as KitChoice
	_focus.push_layer(root, button)
	for id: StringName in [&"a", &"b", &"c"]:
		_piece(list, id).free()
	root.lay_out(Vector2.ZERO)
	_focus.repair()
	assert_eq(_id(), &"button", "focus stays on the button")
	assert_eq(_shown_rows(list).size(), 1, "the empty list shows its one row")
	assert_true(list.empty_row() != null and list.empty_row().is_unavailable(), "Unavailable")
	assert_eq(list.empty_row().drawn_look() if list.empty_row() != null else -1,
			KitPiece.Look.UNAVAILABLE, "drawn Unavailable at Rest")
	var entry: KitLookEntry = list.empty_row().entry_now() if list.empty_row() != null else null
	assert_true(entry != null and entry.stroke == &"none" and entry.ink == &"faded_ink",
			"at Rest too: the Unavailable ink, no stroke")


func test_repair_the_nothing_here_row_stands_where_the_first_row_stood() -> void:
	var root: KitPiece = _root(&"screen")
	var list: KitList = _abc_list(root)
	var first_u: Rect2 = _piece(list, &"a").rect_u()
	_focus.push_layer(root, _piece(list, &"a"))
	for id: StringName in [&"a", &"b", &"c"]:
		_piece(list, id).free()
	_focus.repair()
	var empty: KitPiece = list.empty_row()
	assert_not_null(empty, "made")
	if empty != null:
		assert_eq(empty.rect_u(), first_u, "laid out at the first row's place and size")


# ---- ADR-0011 Decision 4: nothing left ----

func test_repair_no_piece_left_keeps_focus_draws_no_hand_and_logs_one_fault() -> void:
	var root: KitPiece = _root(&"screen")
	var only: KitChoice = _add(root, KitChoice.new(), &"only", Rect2(100.0, 40.0, 100.0, 17.0)) as KitChoice
	root.lay_out(Vector2.ZERO)
	_focus.push_layer(root, only)
	_focus.place_hand()
	assert_true(_focus.hand().visible, "the hand beside the one piece")
	only.free()
	for step: int in 3:
		_focus.repair()
	_focus.place_hand()
	assert_null(_focus.focused(), "no piece has focus")
	assert_eq(_focus.layer_count(), 1, "the layer stays")
	assert_false(_focus.hand().visible, "no hand is drawn")
	assert_eq(_sink.fault_count(), 1, "one fault, not one a step")


func test_repair_a_piece_back_after_nothing_was_left_takes_focus_and_a_later_loss_faults_again() -> void:
	var root: KitPiece = _root(&"screen")
	var only: KitChoice = _add(root, KitChoice.new(), &"only", Rect2(100.0, 40.0, 100.0, 17.0)) as KitChoice
	root.lay_out(Vector2.ZERO)
	_focus.push_layer(root, only)
	only.visible = false
	_focus.repair()
	assert_eq(_sink.fault_count(), 1, "the first loss")
	only.visible = true
	_focus.repair()
	assert_eq(_id(), &"only", "shown again: the layer's first takes focus")
	only.visible = false
	_focus.repair()
	assert_eq(_sink.fault_count(), 2, "a second loss is a second fault")


func test_repair_a_list_with_no_nothing_here_words_still_shows_its_row_and_logs_one_fault() -> void:
	var root: KitPiece = _root(&"screen")
	var list: KitList = _abc_list(root)
	list.empty_key = &""
	_focus.push_layer(root, _piece(list, &"a"))
	for id: StringName in [&"a", &"b", &"c"]:
		_piece(list, id).free()
	_focus.repair()
	_focus.repair()
	assert_eq(_focus.focused(), list.empty_row(), "focus is never lost: the row has it")
	assert_eq(_sink.fault_count(), 1, "one fault names the list without words")
