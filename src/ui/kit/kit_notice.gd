## The one notice piece the kit draws on its `Notices` layer (Interface foundation rule 24; ADR-0011
## Decision 6). Built in code by `Notices` from a `NoticeRequest`: a panel plate in the middle of
## the canvas, the request's words and one choice per answer, each choice's words
## `ui.notice.<choice>`. Stand-in look: the kit's `plate`, `label` and `choice` rows (no `notice`
## row exists yet; kit story 022 owns the notice look and scene).
##
## Example:
## [codeblock]
## var notice: KitNotice = KitNotice.new()
## notice.build(NoticeRequest.ok(&"sys.flow.load_failed"), parts)   # before add_child
## [/codeblock]
class_name KitNotice
extends KitPiece

## Each choice's piece id is this prefix and the choice.
const CHOICE_PREFIX: String = "notice_"
## Each choice's words are this prefix and the choice, a key of `ui.json`.
const WORDS_PREFIX: String = "ui.notice."
## The panel, in units, anchored to the sheet frame like the title's sheet.
const PANEL_U: Rect2 = Rect2(180, 130, 280, 100)
const _MESSAGE_U: Rect2 = Rect2(12, 18, 256, 24)
const _CHOICE_SIZE_U: Vector2 = Vector2(100, 20)
const _CHOICE_TOP_U: float = 62.0
const _CHOICE_GAP_U: float = 12.0

var _request: NoticeRequest = null
var _choices: Dictionary[StringName, KitPiece] = {}


## Before `add_child`: builds the panel, the words and the choices of `request` and hands `parts` to
## each. A second call does nothing.
func build(request: NoticeRequest, parts: KitParts) -> void:
	if _request != null or request == null:
		return
	_request = request
	name = &"Notice"
	piece_id = &"notice"
	anchor_to = AnchorTo.PARENT
	setup_piece(parts)
	var panel: KitPlate = KitPlate.new()
	panel.name = &"Panel"
	panel.piece_id = &"notice_panel"
	panel.place_u = PANEL_U
	panel.anchor_to = AnchorTo.SHEET
	panel.setup_piece(parts)
	add_child(panel)
	var words: KitLabel = KitLabel.new()
	words.name = &"Message"
	words.piece_id = &"notice_message"
	words.place_u = _MESSAGE_U
	words.text_key = request.message_key
	words.setup_piece(parts)
	panel.add_child(words)
	var count: int = request.choices.size()
	var row_w: float = count * _CHOICE_SIZE_U.x + (count - 1) * _CHOICE_GAP_U
	var left: float = (PANEL_U.size.x - row_w) / 2.0
	for index: int in count:
		var answer: StringName = request.choices[index]
		var piece: KitChoice = KitChoice.new()
		piece.name = StringName("Choice_%s" % answer)
		piece.piece_id = StringName(CHOICE_PREFIX + String(answer))
		piece.text_key = StringName(WORDS_PREFIX + String(answer))
		piece.place_u = Rect2(Vector2(left + index * (_CHOICE_SIZE_U.x + _CHOICE_GAP_U),
				_CHOICE_TOP_U), _CHOICE_SIZE_U)
		piece.setup_piece(parts)
		panel.add_child(piece)
		_choices[answer] = piece


## The request's words key.
func message_key() -> StringName:
	return _request.message_key if _request != null else &""


## The words shown, through `Text`: the missing-key fallback for a key with none.
func message_words() -> String:
	return _text_of(message_key())


## The piece of the safe choice, where focus starts.
func safe_piece() -> KitPiece:
	return _choices.get(_request.safe_choice, null) if _request != null else null


## The answer `piece` stands for; the safe choice for null or a piece that is not a choice.
func choice_of(piece: KitPiece) -> StringName:
	for answer: StringName in _choices:
		if _choices[answer] == piece:
			return answer
	return _request.safe_choice if _request != null else &""


## The safe choice, what `back` answers.
func safe_choice() -> StringName:
	return _request.safe_choice if _request != null else &""
