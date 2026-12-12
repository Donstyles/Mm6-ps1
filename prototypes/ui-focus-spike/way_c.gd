# PROTOTYPE - NOT FOR PRODUCTION
# Way (c): our FocusOwner for every piece, and the engine's focus only for a LineEdit while the player types.
class_name WayC
extends FocusOwner

var field: LineEdit
var hand: Control   # our brass hand for a piece that is not a KitPiece (the field)
var _typing := false
## Every editing_toggled the LineEdit emitted (MEASURED: it starts editing whenever it gains engine focus).
var edit_toggles: Array[bool] = []


func setup(p_screen: KitScreen) -> void:
	super.setup(p_screen)
	field = screen.field as LineEdit
	# Not FOCUS_NONE (grab_focus would fail) and not FOCUS_ALL (Tab and arrows would reach it):
	# FOCUS_CLICK lets our code and a click give it engine focus.
	field.focus_mode = Control.FOCUS_CLICK
	field.mouse_filter = Control.MOUSE_FILTER_STOP
	# The engine's focus box would be a second mark: our hand is the only one.
	field.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	field.editing_toggled.connect(func(on: bool) -> void:
		edit_toggles.append(on)
		if not on and field.has_focus() and acc_mode != "mirror":
			field.release_focus())
	hand = Control.new()
	hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hand.size = Vector2(20, 48)
	hand.visible = false
	hand.draw.connect(func() -> void:
		hand.draw_colored_polygon(PackedVector2Array([Vector2(0, 6), Vector2(16, 24), Vector2(0, 42)]), Color(1, 1, 0)))
	screen.add_child(hand)


func set_focus(p: Control) -> void:
	if p != field and typing():
		end_typing()
	super.set_focus(p)
	if current == field and not _typing and field.is_editing():
		field.unedit()   # the mirror's grab_focus(true) made it start editing by itself
	hand.visible = (current == field)
	if hand.visible:
		hand.global_position = field.global_position - Vector2(22, 0)


func typing() -> bool:
	return _typing


func start_typing() -> void:
	_typing = true
	field.grab_focus()
	field.edit()


func end_typing() -> void:
	_typing = false
	field.unedit()
	if acc_mode != "mirror":
		field.release_focus()


func confirm() -> void:
	if current == field:
		if typing():
			end_typing()
		else:
			start_typing()
		return
	super.confirm()


func pointer_button(pos: Vector2, pressed: bool) -> void:
	var p := hit(pos)
	if pressed and typing() and p != field:
		end_typing()
	super.pointer_button(pos, pressed)
	if not pressed and p == field and not typing():
		start_typing()
