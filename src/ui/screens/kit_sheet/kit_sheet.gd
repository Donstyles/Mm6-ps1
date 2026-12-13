## The kit sheet (Interface foundation UI Requirements; AC-08): the developers' screen where this
## system's screenshots are taken. Story 007 shows a choice in each of rule 7's five states, a
## label and a plate on the table top. Story 012: the table is the sheet frame of formula 3 (its
## scene anchors it to the frame at 640 by 360 units) and the sheet lies on it; outside the frame
## the canvas shows what is behind the interface (the world, once ADR-0002 lands). Story 013: the title is a `KitTitle` (title voice), the sheet holds a reason line and a
## text block in the reading face, so the three voices are measured on it. Story 014: the text block is
## inside formula 8's widths, and a choice (`FIT_PATH`) has room for exactly `text_growth` more than
## its English words, so a longer language ends it in an ellipsis (rule 37). Development builds only (`allowed()`): App makes and wires
## it behind a debug key only when `OS.is_debug_build()`. Its root is a `KitScreen` (story 010;
## story 007 lead ruling 5); its five hands are a sheet-only exception to `Focus`'s one hand. They
## are content, children of `Sheet` (`HAND_HOLDER`, its `arrival_path`), so they settle with their
## words (story 017 lead ruling 1, built in story 026). `Sheet/WorkingMark` is a working mark at the
## title's right, inside the sheet.
@tool
class_name KitSheet
extends KitScreen

## The five sample choices, in rule 7's order.
const SAMPLE_PATHS: Array[NodePath] = [^"Sheet/Rest", ^"Sheet/Focused", ^"Sheet/Pressed",
	^"Sheet/Unavailable", ^"Sheet/UnavailableFocused"]
## The look each sample is set to, by index; from `UNAVAILABLE_FROM` on it is also unavailable,
## so the piece draws the unavailable look of its own accord (rule 8).
const SAMPLE_LOOKS: Array[int] = [KitPiece.Look.REST, KitPiece.Look.FOCUSED, KitPiece.Look.PRESSED,
	KitPiece.Look.REST, KitPiece.Look.FOCUSED]
const UNAVAILABLE_FROM: int = 3
## The choice whose box leaves room for 40% more than its English words and no more (rule 37).
const FIT_PATH: NodePath = ^"Sheet/Fit"
## The piece the hands are children of: the sheet's arrival content.
const HAND_HOLDER: NodePath = ^"Sheet"
## Why the unavailable samples cannot be used (development text).
const REASON_KEY: StringName = &"ui.kit_sheet.reason"

var _choices: Array[KitChoice] = []
var _hands: Array[KitHand] = []


## True only in development builds: the sheet is never made in a shipped game.
static func allowed() -> bool:
	return OS.is_debug_build()


## Before `add_child`: hands the parts to itself and every piece of its scene, sets the five
## samples' states and makes one brass hand beside each, under `HAND_HOLDER`.
func setup(parts: KitParts) -> void:
	setup_pieces(parts)
	var holder: Node = get_node(HAND_HOLDER)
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
		holder.add_child(hand)
		_choices.append(choice)
		_hands.append(hand)


## Lays every piece out over the whole canvas (the table and the sheet against the sheet frame),
## then puts each hand where its choice's drawn state says (or hides it).
func lay_out_sheet() -> void:
	if _parts == null or _parts.units == null:
		return
	var whole: Rect2 = Rect2(Vector2.ZERO, _parts.units.canvas())
	place_u = whole
	lay_out(Vector2.ZERO)
	var origin_u: Vector2 = (get_node(HAND_HOLDER) as KitPiece).rect_u().position
	for index: int in _choices.size():
		var choice: KitChoice = _choices[index]
		var hand: KitHand = _hands[index]
		var place: Rect2 = choice.hand_rect_u()
		hand.visible = place.has_area()
		hand.point_from(choice.hand_side())
		hand.place_u = Rect2(place.position - origin_u, place.size)
		hand.lay_out(origin_u)

