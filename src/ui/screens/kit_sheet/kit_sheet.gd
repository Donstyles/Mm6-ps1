## The kit sheet (Interface foundation UI Requirements; AC-08): the developers' screen where this
## system's screenshots are taken. Story 007 shows a choice in each of rule 7's five states, a
## label and a plate on the table top. Development builds only (`allowed()`): App makes and wires
## it behind a debug key only when `OS.is_debug_build()`. Until `KitScreen` (stories 009 and 010)
## its root is a plain `KitPiece` with its own `setup`.
@tool
class_name KitSheet
extends KitPiece

## The five sample choices, in rule 7's order.
const SAMPLE_PATHS: Array[NodePath] = [^"Sheet/Rest", ^"Sheet/Focused", ^"Sheet/Pressed",
	^"Sheet/Unavailable", ^"Sheet/UnavailableFocused"]
## The look each sample is set to, by index; from `UNAVAILABLE_FROM` on it is also unavailable,
## so the piece draws the unavailable look of its own accord (rule 8).
const SAMPLE_LOOKS: Array[int] = [KitPiece.Look.REST, KitPiece.Look.FOCUSED, KitPiece.Look.PRESSED,
	KitPiece.Look.REST, KitPiece.Look.FOCUSED]
const UNAVAILABLE_FROM: int = 3
## Why the unavailable samples cannot be used (development text).
const REASON_KEY: StringName = &"ui.kit_sheet.reason"
const TABLE_PATH: NodePath = ^"Table"

var _choices: Array[KitChoice] = []
var _hands: Array[KitHand] = []


## True only in development builds: the sheet is never made in a shipped game.
static func allowed() -> bool:
	return OS.is_debug_build()


## Before `add_child`: hands the parts to itself and every piece of its scene, sets the five
## samples' states and makes one brass hand beside each.
func setup(parts: KitParts) -> void:
	setup_piece(parts)
	_setup_pieces(self, parts)
	for index: int in SAMPLE_PATHS.size():
		var choice: KitChoice = get_node(SAMPLE_PATHS[index]) as KitChoice
		choice.set_look(SAMPLE_LOOKS[index] as KitPiece.Look)
		if index >= UNAVAILABLE_FROM:
			choice.set_unavailable(true, REASON_KEY)
		var hand: KitHand = KitHand.new()
		hand.name = "Hand%s" % choice.name
		hand.piece_id = StringName("hand_%s" % choice.piece_id)
		hand.anchor_to = AnchorTo.PARENT
		hand.setup_piece(parts)
		add_child(hand)
		_choices.append(choice)
		_hands.append(hand)


## Fills the canvas with the table, lays every piece out, then puts each hand where its choice's
## drawn state says (or hides it).
func lay_out_sheet() -> void:
	if _parts == null or _parts.units == null:
		return
	var whole: Rect2 = Rect2(Vector2.ZERO, _parts.units.canvas())
	place_u = whole
	(get_node(TABLE_PATH) as KitPiece).place_u = whole
	lay_out(Vector2.ZERO)
	for index: int in _choices.size():
		var choice: KitChoice = _choices[index]
		var hand: KitHand = _hands[index]
		var place: Rect2 = choice.hand_rect_u()
		hand.visible = place.has_area()
		hand.point_from(choice.hand_side())
		hand.place_u = place
		hand.lay_out(Vector2.ZERO)


func _setup_pieces(node: Node, parts: KitParts) -> void:
	for child: Node in node.get_children():
		var piece: KitPiece = child as KitPiece
		if piece != null:
			piece.setup_piece(parts)
		_setup_pieces(child, parts)
