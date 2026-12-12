# PROTOTYPE - NOT FOR PRODUCTION
# Way (b): kit pieces take no engine focus and no mouse; one FocusOwner of ours holds, moves and draws the focus.
class_name FocusOwner
extends FocusWay

## How a screen reader is told about our focus (question 5):
##  "none"     - not told at all.
##  "mirror"   - pieces are FOCUS_ACCESSIBILITY; the engine focus is moved with ours by grab_focus(true).
##  "override" - pieces stay FOCUS_NONE; the screen root returns our piece's element from
##               _get_focused_accessibility_element() (see acc_root.gd).
##  "server"   - as "override", and the root also calls AccessibilityServer.update_set_focus.
var acc_mode: String = "none"
var current: Control = null
var _press_on: Control = null
var _pending: Control = null
## Rule 13: pointer movement summed since focus last moved by anything but the pointer.
var pointer_travel: float = 0.0
var pointer_wake: float = 8.0
var _last_pointer := Vector2(-1, -1)


func setup(p_screen: KitScreen) -> void:
	super.setup(p_screen)
	for p in screen.pieces + screen.modal_pieces:
		_configure(p)


func _configure(p: Control) -> void:
	if p is KitPiece:
		p.focus_mode = Control.FOCUS_ACCESSIBILITY if acc_mode == "mirror" else Control.FOCUS_NONE
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.tree_exiting.connect(_note_gone.bind(p))
	p.visibility_changed.connect(func() -> void:
		if not p.visible:
			_note_gone(p))


func focused() -> Control:
	return current


## The one place focus changes. Draws the mark and tells the reader.
func set_focus(p: Control) -> void:
	if p == current:
		return
	if current != null and is_instance_valid(current) and current is KitPiece:
		(current as KitPiece).marked = false
	current = p
	if p is KitPiece:
		(p as KitPiece).marked = true
	_tell_reader()


func _tell_reader() -> void:
	if current == null:
		return
	match acc_mode:
		"mirror":
			# FOCUS_ACCESSIBILITY takes focus only while a screen reader is active (else a warning).
			if current.focus_mode == Control.FOCUS_ACCESSIBILITY and not current.get_tree().is_accessibility_enabled():
				return
			if current.focus_mode != Control.FOCUS_NONE:
				current.grab_focus(true)
		"override", "server":
			var r := screen as Node
			if r.has_method("note_focus"):
				r.call("note_focus", current)


func first() -> void:
	var l := layer_pieces()
	if not l.is_empty():
		set_focus(l[0])


func navigate(dir: Vector2) -> void:
	pointer_travel = 0.0
	if current == null:
		first()
		return
	var n := FocusWay.nearest(current, dir, layer_pieces())
	if n != null:
		set_focus(n)


func hit(pos: Vector2) -> Control:
	var l := layer_pieces()
	for i in range(l.size() - 1, -1, -1):
		if l[i].get_global_rect().has_point(pos):
			return l[i]
	return null


func pointer_moved(pos: Vector2) -> void:
	if _last_pointer.x >= 0:
		pointer_travel += pos.distance_to(_last_pointer)
	_last_pointer = pos
	if pointer_travel < pointer_wake:
		return
	var p := hit(pos)
	if p != null:
		set_focus(p)


func pointer_button(pos: Vector2, pressed: bool) -> void:
	var p := hit(pos)
	if pressed:
		_press_on = p
		if p != null:
			set_focus(p)
	else:
		if p != null and p == _press_on:
			_act(p)
		_press_on = null


func open_modal() -> void:
	remembered = current
	modal_open = true
	screen.modal.visible = true
	set_focus(screen.modal_pieces[0])


func close_modal() -> void:
	modal_open = false
	screen.modal.visible = false
	if remembered != null and is_instance_valid(remembered) and remembered.is_visible_in_tree():
		set_focus(remembered)
	else:
		first()


func _note_gone(p: Control) -> void:
	if p == current:
		_pending = FocusWay.successor(p, layer_pieces())
		if p is KitPiece:
			(p as KitPiece).marked = false
		current = null


func step() -> void:
	if current == null and _pending != null:
		if is_instance_valid(_pending) and _pending.is_visible_in_tree():
			set_focus(_pending)
		else:
			first()
		_pending = null
