# PROTOTYPE - NOT FOR PRODUCTION
# The smallest kit screen: two plates of four pieces, a list of five rows, a text field and a modal panel.
class_name KitScreen
extends Control

var plate_a: Control      # four choices in a column
var plate_b: Control      # four keys in a row
var list: Control         # five rows
var modal: Control        # the notice panel, hidden until opened
var field: Control        # a text field: a LineEdit in way (c), a KitPiece elsewhere
var base: Control         # everything under the modal
var pieces: Array[Control] = []        # every piece of the base screen, in order
var modal_pieces: Array[Control] = []  # the modal's two choices; [0] is the safe one


func build(real_line_edit: bool) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	accessibility_name = "Spike screen"
	base = Control.new()
	base.name = "Base"
	base.set_anchors_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)

	plate_a = _plate("PlateA", Rect2(40, 40, 260, 260))
	var words_a := ["New journey", "Load", "Sound", "Quit"]
	for i in 4:
		var k := KitPiece.Kind.TOGGLE if i == 2 else KitPiece.Kind.CHOICE
		var p := _piece(plate_a, words_a[i], k, Rect2(10, 10 + i * 60, 240, 48))
		if i == 3:
			p.set_unavailable(true)
	plate_b = _plate("PlateB", Rect2(340, 40, 560, 80))
	for i in 4:
		_piece(plate_b, "Key %d" % (i + 1), KitPiece.Kind.KEY, Rect2(10 + i * 136, 10, 128, 60))
	list = _plate("List", Rect2(340, 160, 300, 320))
	for i in 5:
		_piece(list, "Row %d" % (i + 1), KitPiece.Kind.ROW, Rect2(10, 10 + i * 60, 280, 48))
	var fp := _plate("FieldPlate", Rect2(680, 160, 300, 80))
	if real_line_edit:
		var le := LineEdit.new()
		le.name = "Field"
		le.position = Vector2(10, 10)
		le.size = Vector2(280, 48)
		le.placeholder_text = "Name"
		le.accessibility_name = "Name"
		fp.add_child(le)
		field = le
		pieces.append(field)
	else:
		field = _piece(fp, "Name", KitPiece.Kind.CHOICE, Rect2(10, 10, 280, 48))

	modal = Control.new()
	modal.name = "Modal"
	modal.position = Vector2(200, 200)
	modal.size = Vector2(400, 200)
	modal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal.visible = false
	modal.accessibility_name = "Leave without saving?"
	add_child(modal)
	var bg := ColorRect.new()
	bg.color = Color(0.4, 0.3, 0.2)
	bg.size = modal.size
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal.add_child(bg)
	for i in 2:
		var p := KitPiece.new(["Keep", "Discard"][i], KitPiece.Kind.CHOICE)
		p.name = ["Keep", "Discard"][i]
		p.position = Vector2(20 + i * 190, 120)
		p.size = Vector2(170, 48)
		modal.add_child(p)
		modal_pieces.append(p)


func _plate(n: String, r: Rect2) -> Control:
	var c := Control.new()
	c.name = n
	c.position = r.position
	c.size = r.size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	base.add_child(c)
	return c


func _piece(parent: Control, w: String, k: KitPiece.Kind, r: Rect2) -> KitPiece:
	var p := KitPiece.new(w, k)
	p.name = w.replace(" ", "")
	p.position = r.position
	p.size = r.size
	parent.add_child(p)
	pieces.append(p)
	return p


## Centre of a piece in viewport coordinates (for synthetic clicks).
static func centre(c: Control) -> Vector2:
	return c.get_global_rect().get_center()


## Every piece that takes focus and is visible now (base or modal).
func live_pieces() -> Array[Control]:
	var out: Array[Control] = []
	for p in pieces + modal_pieces:
		if is_instance_valid(p) and p.is_visible_in_tree():
			out.append(p)
	return out
