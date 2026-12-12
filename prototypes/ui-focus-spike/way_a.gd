# PROTOTYPE - NOT FOR PRODUCTION
# Way (a): the engine's keyboard focus is the one focus. Pointer hover calls grab_focus; neighbours set by us.
class_name WayA
extends FocusWay

var _press_on: Control = null
var _pending: Control = null
var _gone := false
## Engine focus owner seen right after a piece was hidden/freed, before our repair (for the report).
var owner_after_loss: String = "-"


func setup(p_screen: KitScreen) -> void:
	super.setup(p_screen)
	for p in screen.pieces + screen.modal_pieces:
		p.focus_mode = Control.FOCUS_ALL
		p.mouse_filter = Control.MOUSE_FILTER_STOP
		if p is KitPiece:
			var k := p as KitPiece
			k.focus_entered.connect(func() -> void: k.marked = true)
			k.focus_exited.connect(func() -> void: k.marked = false)
			k.mouse_entered.connect(func() -> void: _hover(k))
		p.tree_exiting.connect(_note_gone.bind(p))
		p.visibility_changed.connect(func() -> void:
			if not p.visible:
				_note_gone(p))
	_set_neighbours(screen.pieces)
	_set_neighbours(screen.modal_pieces)


## Neighbours set by us, from the same nearest-piece search way (b) uses.
func _set_neighbours(group: Array[Control]) -> void:
	for p in group:
		for pair in [[SIDE_LEFT, Vector2.LEFT], [SIDE_RIGHT, Vector2.RIGHT], [SIDE_TOP, Vector2.UP], [SIDE_BOTTOM, Vector2.DOWN]]:
			var n := FocusWay.nearest(p, pair[1], group)
			p.set_focus_neighbor(pair[0], p.get_path_to(n) if n != null else p.get_path_to(p))


func focused() -> Control:
	return vp.gui_get_focus_owner()


func navigate(dir: Vector2) -> void:
	var f := focused()
	if f == null:
		return
	var side := SIDE_LEFT
	if dir == Vector2.RIGHT: side = SIDE_RIGHT
	elif dir == Vector2.UP: side = SIDE_TOP
	elif dir == Vector2.DOWN: side = SIDE_BOTTOM
	var n := f.find_valid_focus_neighbor(side)
	if n != null:
		n.grab_focus()


func _hover(p: Control) -> void:
	if p.is_visible_in_tree() and p.get_focus_mode_with_override() != Control.FOCUS_NONE:
		p.grab_focus()


## Clicks: the engine gives focus on press (FOCUS_ALL); we act on release over the same piece.
func pointer_button(pos: Vector2, pressed: bool) -> void:
	var under := vp.gui_get_hovered_control()
	if pressed:
		_press_on = under
	else:
		if under != null and under == _press_on:
			_act(under)
		_press_on = null


func open_modal() -> void:
	remembered = focused()
	modal_open = true
	screen.modal.visible = true
	screen.base.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	screen.base.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	screen.modal_pieces[0].grab_focus()


func close_modal() -> void:
	modal_open = false
	screen.modal.visible = false
	screen.base.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	screen.base.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED
	if remembered != null and is_instance_valid(remembered):
		remembered.grab_focus()


func _note_gone(p: Control) -> void:
	if p == vp.gui_get_focus_owner() or (p is KitPiece and (p as KitPiece).marked):
		_pending = FocusWay.successor(p, layer_pieces())
		_gone = true


func step() -> void:
	if not _gone:
		return
	var f := focused()
	owner_after_loss = str(f.name) if f != null else "null"
	if f == null or not f.is_visible_in_tree():
		if _pending != null and is_instance_valid(_pending) and _pending.is_visible_in_tree():
			_pending.grab_focus()
	_gone = false
