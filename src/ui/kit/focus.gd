## The one focus (Interface foundation rules 11, 12 and 15; ADR-0011 Decision 4, the focus spike's
## way (b)). A stack of focus layers, one per open screen and one for the notice; only the top takes
## input, so a layer is the trap. `Focus` is the only writer of focus: it sets the Focused look on
## the piece that has it and Rest on the one that had it, and places the one brass hand beside it.
## `navigate` goes to a named neighbour, else formula 4's lowest score over the top layer's shown
## pieces that take focus, else a list or a grid wraps, only on a fire with `repeat` false. Steppers
## and sliders take left and right. The engine's own focus is never used for movement.
##
## Example:
## [codeblock]
## var focus: Focus = Focus.new(knobs.nav_side_weight, parts)
## kit.add_child(focus.hand())            # a child of the canvas origin, above the layers
## focus.push_layer(screen_root, first_piece)
## focus.read_input(input)                # the kit's step, after read_input
## if not focus.navigated():              # the kit's step 4: navigate wins over the pointer
##     focus.pointer_moved(moved_u, knobs.pointer_wake, focus.piece_at(pointer_u))
## focus.place_hand()                     # the kit's present step
## [/codeblock]
class_name Focus
extends RefCounted

## The hand's piece id.
const HAND_ID: StringName = &"focus_hand"
# Scores closer than this are a tie (formula 4's tie rules then decide).
const _TIE: float = 0.0001


# One open layer: its root, its first piece and the piece that has its focus, with that piece's
# parent and index kept for rule 15 (a freed piece has neither), and whether the loss of every
# piece was already logged.
class _Layer:
	extends RefCounted

	var root: KitPiece = null
	var first: KitPiece = null
	var focus: KitPiece = null
	var holder: Node = null
	var index: int = -1
	var lost_told: bool = false


var _side_weight: float = 2.0
var _layers: Array[_Layer] = []
var _hand: KitHand = null
var _logger: Log = null
var _events: Array[ActionEvent] = []
var _last_by_pointer: bool = false
# Rule 13: pointer movement in units summed since the top layer opened or focus last moved by
# anything but the pointer; reset too when `UiUnits` is refilled (ADR-0011 Decision 5).
var _wake_sum: float = 0.0
var _taking_by_pointer: bool = false
var _navigated: bool = false
var _shown_scratch: Array[KitPiece] = []


## `side_weight` is formula 4's `nav_side_weight` from the kit's knobs; `parts` is handed to the
## one hand, which `Focus` makes here and frees in `teardown`; its logger takes rule 15's fault.
func _init(side_weight: float, parts: KitParts) -> void:
	_side_weight = side_weight
	_logger = parts.logger if parts != null else null
	_hand = KitHand.new()
	_hand.name = "FocusHand"
	_hand.piece_id = HAND_ID
	_hand.anchor_to = KitPiece.AnchorTo.PARENT
	_hand.visible = false
	_hand.setup_piece(parts)


## The one brass hand. Its owner adds it as a child whose parent's origin is the canvas origin.
func hand() -> KitHand:
	return _hand


## Opens a layer over the others; its focus starts on `first`, or else its first piece that takes
## focus (rule 14). The layer below keeps its focus, drawn at Rest (rule 23).
func push_layer(root: KitPiece, first: KitPiece) -> void:
	if root == null:
		return
	var below: _Layer = _top()
	if below != null and _valid(below.focus):
		below.focus.set_look(KitPiece.Look.REST)
	var layer: _Layer = _Layer.new()
	layer.root = root
	layer.first = first
	_layers.append(layer)
	_wake_sum = 0.0
	var start: KitPiece = first if _shown_in(layer, first) else _first_shown(layer)
	if start != null:
		_take(layer, start)


## Closes the layer of `root`; when it was the top, focus returns to the piece the layer below had.
func pop_layer(root: KitPiece) -> void:
	for at: int in range(_layers.size() - 1, -1, -1):
		var layer: _Layer = _layers[at]
		if layer.root != root:
			continue
		var was_top: bool = at == _layers.size() - 1
		if _valid(layer.focus):
			layer.focus.set_look(KitPiece.Look.REST)
		_layers.remove_at(at)
		if was_top:
			_wake_sum = 0.0
		var now: _Layer = _top()
		if was_top and now != null:
			repair()
			if _valid(now.focus):
				now.focus.set_look(KitPiece.Look.FOCUSED)
		return


## The number of open layers.
func layer_count() -> int:
	return _layers.size()


## The piece with focus on the top layer; null with no layer open (exploring) or none left.
func focused() -> KitPiece:
	var layer: _Layer = _top()
	if layer == null or not _valid(layer.focus):
		return null
	return layer.focus


## The only writer of focus. A piece outside the top layer, hidden, or taking no focus is refused.
## `by_pointer` only keeps the bookkeeping `pointer_wake` needs: a move by anything but the pointer
## starts the movement sum again (rule 13).
func move_to(piece: KitPiece, by_pointer: bool) -> void:
	var layer: _Layer = _top()
	if layer == null or not _shown_in(layer, piece):
		return
	_last_by_pointer = by_pointer
	_taking_by_pointer = by_pointer
	_take(layer, piece)
	_taking_by_pointer = false


## True when focus was last moved by the pointer.
func moved_by_pointer() -> bool:
	return _last_by_pointer


## Rule 13 (ADR-0011 Decision 5): `distance_u` units of pointer movement this frame. Added to the
## sum kept since the top layer opened or focus last moved otherwise; once the sum is at least
## `wake_u` (`pointer_wake`), focus moves to `under`, the piece under the pointer. Movement onto
## nothing (`under` null) leaves focus where it is.
func pointer_moved(distance_u: float, wake_u: float, under: KitPiece) -> void:
	if _top() == null or distance_u <= 0.0:
		return
	_wake_sum += distance_u
	if _wake_sum >= wake_u and under != null:
		move_to(under, true)


## Sets the pointer's movement sum to 0: the kit calls it when `UiUnits` is refilled, so a resize
## under a resting pointer is no movement.
func reset_wake() -> void:
	_wake_sum = 0.0


## The pointer's movement sum now, in units.
func wake_sum() -> float:
	return _wake_sum


## True when this step's `read_input` took a `navigate` fire: the pointer moves no focus in that
## frame (rule 13: `navigate` wins).
func navigated() -> bool:
	return _navigated


## The hit-test (ADR-0011 Decision 5): the top layer's shown piece that takes focus whose laid-out
## rect (where it settles, not the arrival's drawing) holds `point_u`, front to back; null for none.
func piece_at(point_u: Vector2) -> KitPiece:
	var layer: _Layer = _top()
	if layer == null or not _valid(layer.root):
		return null
	_shown_scratch.clear()
	_collect(layer.root, _shown_scratch)
	for at: int in range(_shown_scratch.size() - 1, -1, -1):
		var piece: KitPiece = _shown_scratch[at]
		if piece.rect_u().has_point(point_u):
			_shown_scratch.clear()
			return piece
	_shown_scratch.clear()
	return null


## Rule 12: one move in `dir`. Left and right go to a stepper or slider first; then a named
## neighbour; then formula 4; then, only when `repeat` is false, a list or grid wraps.
func navigate(dir: ActionEvent.Dir, repeat: bool) -> void:
	var layer: _Layer = _top()
	var from: KitPiece = focused()
	if from == null or dir == ActionEvent.Dir.NONE:
		return
	if dir == ActionEvent.Dir.LEFT and from.side_step(-1):
		return
	if dir == ActionEvent.Dir.RIGHT and from.side_step(1):
		return
	var shown: Array[KitPiece] = []
	_collect(layer.root, shown)
	var named: StringName = from.neighbour(dir)
	if named != &"":
		for piece: KitPiece in shown:
			if piece.piece_id == named and piece != from:
				_take(layer, piece)
				return
	var best: KitPiece = _nearest(from, dir, shown)
	if best != null:
		_take(layer, best)
		return
	if repeat:
		return
	var holder: Node = from.get_parent()
	while holder != null and holder != layer.root.get_parent():
		var kit_holder: KitPiece = holder as KitPiece
		if kit_holder != null:
			var wrapped: KitPiece = kit_holder.wrap_from(from, dir)
			if wrapped != null:
				if wrapped != from:
					_take(layer, wrapped)
				return
		if holder == layer.root:
			return
		holder = holder.get_parent()


## The kit's step: takes this frame's `navigate` fire from Input and makes its one move (one step a
## frame, Input formula 8).
func read_input(input: InputActions) -> void:
	_navigated = false
	input.events(_events)
	for event: ActionEvent in _events:
		if event.action == &"navigate" and event.kind == ActionEvent.Kind.PRESSED \
				and event.dir != ActionEvent.Dir.NONE:
			_navigated = true
			navigate(event.dir, event.repeat)
			return


## Rule 15, at the start of each kit step: when the focused piece is gone or hidden, focus moves to
## the next piece of its holder, else the one before, else the layer's first. Unavailable keeps
## focus (rule 8). A list left with no row shows its "nothing here" row, which takes focus; a list
## whose row is back hides it again (`KitList.fill_empty`). With no piece left that takes focus,
## focus stays, no hand is drawn (`place_hand`) and one fault is logged for that loss.
func repair() -> void:
	var layer: _Layer = _top()
	if layer == null:
		return
	var shown: bool = _shown_in(layer, layer.focus)
	var list: KitList = null
	if _valid(layer.holder):
		list = layer.holder as KitList
	if list != null and (not shown or layer.focus == list.empty_row()):
		list.fill_empty()
		shown = _shown_in(layer, layer.focus)
	if shown:
		layer.lost_told = false
		return
	var next: KitPiece = _successor(layer)
	if next != null:
		_take(layer, next)
		return
	if not layer.lost_told:
		layer.lost_told = true
		if _logger != null:
			_logger.fault(&"kit", "focus lost: no piece that takes focus is left on layer '%s'"
					% (layer.root.piece_id if _valid(layer.root) else &"<gone>"))


## The kit's present step: the one hand beside the focused piece where its look row puts one, only
## while that piece is shown; hidden otherwise, and with no layer (rule 11).
func place_hand() -> void:
	if not _valid(_hand):
		return
	var layer: _Layer = _top()
	var choice: KitChoice = focused() as KitChoice
	if layer == null or choice == null or not _shown_in(layer, choice):
		_hand.visible = false
		return
	var rect: Rect2 = choice.hand_rect_u()
	if not rect.has_area():
		_hand.visible = false
		return
	_hand.point_from(choice.hand_side())
	_hand.place_u = rect
	_hand.lay_out(Vector2.ZERO)
	_hand.visible = true


## Drops the layers and frees the hand. Safe to call twice.
func teardown() -> void:
	_layers.clear()
	if _valid(_hand):
		_hand.free()
	_hand = null


func _top() -> _Layer:
	return _layers[_layers.size() - 1] if not _layers.is_empty() else null


# Takes a Variant: a freed piece passed to a typed argument is a script error.
func _valid(piece: Variant) -> bool:
	return piece != null and is_instance_valid(piece)


# Every focus change but the pointer's starts rule 13's movement sum again.
func _take(layer: _Layer, piece: KitPiece) -> void:
	if layer.focus == piece:
		piece.set_look(KitPiece.Look.FOCUSED)
		return
	if not _taking_by_pointer:
		_wake_sum = 0.0
	if _valid(layer.focus):
		layer.focus.set_look(KitPiece.Look.REST)
	layer.focus = piece
	layer.holder = piece.get_parent()
	layer.index = piece.get_index()
	layer.lost_told = false
	piece.set_look(KitPiece.Look.FOCUSED)


# True when `piece` takes focus and it and every holder up to the layer's root are visible.
func _shown_in(layer: _Layer, maybe_piece: Variant) -> bool:
	if not _valid(maybe_piece):
		return false
	var piece: KitPiece = maybe_piece as KitPiece
	if piece == null or not piece.takes_focus():
		return false
	var node: Node = piece
	while node != null:
		var control: Control = node as Control
		if control != null and not control.visible:
			return false
		if node == layer.root:
			return true
		node = node.get_parent()
	return false


# Every shown piece of `node`'s subtree that takes focus, in tree order.
func _collect(node: Node, out: Array[KitPiece]) -> void:
	for child: Node in node.get_children():
		var piece: KitPiece = child as KitPiece
		if piece == null or not piece.visible:
			continue
		if piece.takes_focus():
			out.append(piece)
		_collect(piece, out)


func _first_shown(layer: _Layer) -> KitPiece:
	var shown: Array[KitPiece] = []
	_collect(layer.root, shown)
	return shown[0] if not shown.is_empty() else null


# Formula 4: the lowest score beyond `from`; ties to the smaller side, the upper, then the left.
func _nearest(from: KitPiece, dir: ActionEvent.Dir, shown: Array[KitPiece]) -> KitPiece:
	var from_u: Rect2 = from.rect_u()
	var best: KitPiece = null
	var best_score: float = INF
	var best_side: float = INF
	for piece: KitPiece in shown:
		if piece == from:
			continue
		var cand_u: Rect2 = piece.rect_u()
		if not UiFormulas.nav_beyond(from_u, cand_u, dir):
			continue
		var score: float = UiFormulas.nav_score(from_u, cand_u, dir, _side_weight)
		var side: float = UiFormulas.nav_side(from_u, cand_u, dir)
		if best == null or score < best_score - _TIE \
				or (absf(score - best_score) <= _TIE and _before(cand_u, side, best.rect_u(), best_side)):
			best = piece
			best_score = score
			best_side = side
	return best


func _before(cand_u: Rect2, side: float, best_u: Rect2, best_side: float) -> bool:
	if absf(side - best_side) > _TIE:
		return side < best_side
	if absf(cand_u.position.y - best_u.position.y) > _TIE:
		return cand_u.position.y < best_u.position.y
	return cand_u.position.x < best_u.position.x


# Rule 15's successor: the next shown piece of the gone piece's holder (a freed piece's next has
# taken its index), else the one before, else the layer's first.
func _successor(layer: _Layer) -> KitPiece:
	if _valid(layer.holder):
		var after: KitPiece = null
		var before: KitPiece = null
		for child: Node in layer.holder.get_children():
			var piece: KitPiece = child as KitPiece
			if piece == null or piece == layer.focus or not _shown_in(layer, piece):
				continue
			if piece.get_index() >= layer.index:
				if after == null:
					after = piece
			else:
				before = piece
		if after != null:
			return after
		if before != null:
			return before
	if _shown_in(layer, layer.first):
		return layer.first
	return _first_shown(layer)
