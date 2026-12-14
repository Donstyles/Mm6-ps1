## The kit's screens (ADR-0011 Decision 6; Interface foundation rules 9, 19 to 21 and 23). `define`
## checks a definition at Boot stage 10 and returns the owner's `ScreenHandle`; a refused one gets
## one fault naming the screen and the reason and a null handle, and the caller keeps (and frees)
## its root. The kit's step hands it Game flow's recorded changes; it then adds, removes and covers
## the roots under the `Screens` layer and opens and drops their focus layers.
##
## Example:
## [codeblock]
## var handle: ScreenHandle = kit.screens().define(def, root, asker)
## if handle == null:
##     root.free()                 # refused: the fault says why
## [/codeblock]
class_name Screens
extends RefCounted

## Refusal reasons, as the fault words them.
const WHY_NO_DEF: StringName = &"no definition"
const WHY_NO_ROOT: StringName = &"no root"
const WHY_NO_ASKER: StringName = &"no asker"
const WHY_NO_ID: StringName = &"no screen id"
const WHY_ID_TAKEN: StringName = &"screen id already defined"
const WHY_UNKNOWN_MODE: StringName = &"mode unknown to Game flow"
const WHY_MODE_TAKEN: StringName = &"mode already has a screen"
const WHY_NO_FOCUS: StringName = &"no piece takes focus"
const WHY_KEY_TOO_SMALL: StringName = &"key smaller than min_target"
const WHY_NO_FIRST: StringName = &"first piece takes no focus"
const _TAG: StringName = &"kit"
const _EPSILON: float = 0.0001

var _modes: ModeRequests = null
var _known: Array[StringName] = []
var _min_target: float = 0.0
var _logger: Log = null
var _handles: Array[ScreenHandle] = []
var _shown: Array[ScreenHandle] = []


## `modes` is Game flow's requests; `mode_ids` the ids of its mode rows; `min_target` rule 9's
## target size in units (`KitKnobs.min_target`).
func _init(modes: ModeRequests, mode_ids: Array[StringName], min_target: float, logger: Log) -> void:
	_modes = modes
	_known = mode_ids.duplicate()
	_min_target = min_target
	_logger = logger


## Boot stage 10: checks `def` against `root` and seals it. Refused, with one fault and a null
## handle, for a mode Game flow does not know or that has a screen, no piece that takes focus, a
## key (a piece that takes focus or acts) under `min_target` either way, or a `first_piece` that
## takes no focus.
func define(def: ScreenDef, root: KitScreen, asker: ModeAsker) -> ScreenHandle:
	var screen_id: StringName = def.screen_id if def != null else &""
	var why: String = _check(def, root, asker)
	if why != "":
		if _logger != null:
			_logger.fault(_TAG, "screen '%s' refused: %s" % [screen_id, why])
		return null
	def.seal()
	var handle: ScreenHandle = ScreenHandle.new(def, root, asker, _modes)
	_handles.append(handle)
	return handle


## The handle of a defined screen, or null.
func handle_of(screen_id: StringName) -> ScreenHandle:
	for handle: ScreenHandle in _handles:
		if handle.def().screen_id == screen_id:
			return handle
	return null


## How many screens are defined.
func count() -> int:
	return _handles.size()


## The shown screen on top, or null.
func top() -> ScreenHandle:
	return _shown[_shown.size() - 1] if not _shown.is_empty() else null


## The shown screens, bottom first (a copy; the kit's arrival reads it after step 2).
func shown_handles() -> Array[ScreenHandle]:
	return _shown.duplicate()


## Kit only, step 2: what Game flow told an asker. A screen displaced before its mode applied is
## treated as refused (rule 20); a close from outside is marked for its removal.
func apply_told(asker: ModeAsker, mode_id: StringName, event: StringName) -> void:
	var handle: ScreenHandle = _by_mode(mode_id)
	if handle == null or not is_same(handle.asker(), asker):
		return
	if event == ScreenHandle.EVENT_DISPLACED and handle.shown() == ScreenHandle.Shown.ASKED:
		handle.mark_shown(ScreenHandle.Shown.CLOSED)
		handle.mark_event(event)


## Kit only, step 2: one recorded change of Game flow's stack, applied to `holder` (the `Screens`
## layer) and `focus`. A sheet is laid out over `canvas`.
func apply_change(change: ModeChange, holder: KitPiece, focus: Focus, canvas: Rect2) -> void:
	match change.kind:
		ModeChange.Kind.ENTERED:
			_show(change.mode_entered, holder, focus, canvas)
		ModeChange.Kind.LEFT:
			_hide(change.mode_left, holder, focus)
		ModeChange.Kind.REPLACED:
			_hide(change.mode_left, holder, focus)
			_show(change.mode_entered, holder, focus, canvas)
		ModeChange.Kind.BASE_REPLACED:
			for at: int in range(_shown.size() - 1, -1, -1):
				_hide(_shown[at].def().mode_id, holder, focus)
			_show(change.mode_entered, holder, focus, canvas)


## Kit only, step 1, on a change of the window or the options: every shown sheet's root, Covered
## ones included, is set to `canvas` (rule 10: a sheet's ground runs on to the edges of the canvas),
## the one rule `_show` uses too. A panel keeps its own `place_u`. The kit lays the roots out after.
func fit_sheets(canvas: Rect2) -> void:
	for handle: ScreenHandle in _shown:
		_fit(handle, canvas)


## Frees every kept root not in the tree (those in it go with it) and drops the handles' list.
## Safe to call twice.
func teardown() -> void:
	for handle: ScreenHandle in _handles:
		var root: KitScreen = handle.root()
		if is_instance_valid(root) and root.get_parent() == null:
			root.free()
	_handles.clear()
	_shown.clear()


func _check(def: ScreenDef, root: KitScreen, asker: ModeAsker) -> String:
	if def == null:
		return WHY_NO_DEF
	if root == null:
		return WHY_NO_ROOT
	if asker == null:
		return WHY_NO_ASKER
	if def.screen_id == &"":
		return WHY_NO_ID
	if handle_of(def.screen_id) != null:
		return WHY_ID_TAKEN
	if not _known.has(def.mode_id):
		return "%s ('%s')" % [WHY_UNKNOWN_MODE, def.mode_id]
	if _by_mode(def.mode_id) != null:
		return "%s ('%s')" % [WHY_MODE_TAKEN, def.mode_id]
	var keys: Array[KitPiece] = []
	_keys(root, keys)
	var focusable: int = 0
	for key: KitPiece in keys:
		var size: Vector2 = key.place_u.size
		if size.x < _min_target - _EPSILON or size.y < _min_target - _EPSILON:
			return "%s ('%s' is %s units, min_target %s)" % [WHY_KEY_TOO_SMALL, key.piece_id, size,
					_min_target]
		if key.takes_focus():
			focusable += 1
	if focusable == 0:
		return WHY_NO_FOCUS
	if def.first_piece != &"":
		var first: KitPiece = find_piece(root, def.first_piece)
		if first == null or not first.takes_focus():
			return "%s ('%s')" % [WHY_NO_FIRST, def.first_piece]
	return ""


## The piece of `root`'s subtree with `piece_id`, or null.
static func find_piece(root: Node, piece_id: StringName) -> KitPiece:
	for child: Node in root.get_children():
		var piece: KitPiece = child as KitPiece
		if piece != null and piece.piece_id == piece_id:
			return piece
		var below: KitPiece = find_piece(child, piece_id)
		if below != null:
			return below
	return null


# Rule 9's keys: every piece below `node` that takes focus or acts.
func _keys(node: Node, out: Array[KitPiece]) -> void:
	for child: Node in node.get_children():
		var piece: KitPiece = child as KitPiece
		if piece != null and (piece.takes_focus() or piece.act_id != &""):
			out.append(piece)
		_keys(child, out)


func _by_mode(mode_id: StringName) -> ScreenHandle:
	for handle: ScreenHandle in _handles:
		if handle.def().mode_id == mode_id:
			return handle
	return null


# Rule 20: the whole root under `Screens`, laid out, its focus layer open, on the frame its mode
# applies. The screen beneath is covered (rule 23).
func _show(mode_id: StringName, holder: KitPiece, focus: Focus, canvas: Rect2) -> void:
	var handle: ScreenHandle = _by_mode(mode_id)
	if handle == null or _shown.has(handle):
		return
	var below: ScreenHandle = top()
	if below != null:
		below.mark_shown(ScreenHandle.Shown.COVERED)
	var root: KitScreen = handle.root()
	if root.get_parent() != holder:
		holder.add_child(root)
	_fit(handle, canvas)
	root.lay_out(Vector2.ZERO)
	_shown.append(handle)
	focus.push_layer(root, find_piece(root, handle.def().first_piece))
	handle.mark_shown(ScreenHandle.Shown.OPEN)
	root._opened()


# Rule 21: removed in one frame, kept for the next opening; the screen beneath is open again.
func _hide(mode_id: StringName, holder: KitPiece, focus: Focus) -> void:
	var handle: ScreenHandle = _by_mode(mode_id)
	if handle == null or not _shown.has(handle):
		return
	var root: KitScreen = handle.root()
	focus.pop_layer(root)
	if root.get_parent() == holder:
		holder.remove_child(root)
	_shown.erase(handle)
	var from_outside: bool = not handle.take_close_asked()
	handle.mark_shown(ScreenHandle.Shown.CLOSED)
	if from_outside:
		handle.mark_event(ScreenHandle.EVENT_CLOSED_FROM_OUTSIDE)
	root._closed(from_outside)
	var now: ScreenHandle = top()
	if now != null:
		now.mark_shown(ScreenHandle.Shown.OPEN)


# Rule 10: a sheet's root is the whole canvas; a panel's root keeps the `place_u` its scene gave it.
func _fit(handle: ScreenHandle, canvas: Rect2) -> void:
	if handle.def().form == ScreenDef.Form.SHEET:
		handle.root().place_u = canvas
