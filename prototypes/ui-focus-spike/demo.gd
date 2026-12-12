# PROTOTYPE - NOT FOR PRODUCTION
# The manual-check scene (question 6): one way, live devices, our own pointer, stays open until closed.
class_name Demo
extends RefCounted

var m: Node
var q2: Q2
var pointer: Control
var status: Label


func _init(p_main: Node) -> void:
	m = p_main


func run(w: String, acc: String) -> void:
	q2 = Q2.new(m)
	var scr: Script = AccRoot if acc in ["override", "server"] else null
	await q2.build(w, "handled", acc, scr)
	q2.reader.extra_key = _extra
	var layer := CanvasLayer.new()
	layer.layer = 100
	m.add_child(layer)
	status = Label.new()
	status.position = Vector2(40, 520)
	status.add_theme_font_size_override("font_size", 18)
	layer.add_child(status)
	pointer = Control.new()
	pointer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pointer.size = Vector2(24, 24)
	pointer.draw.connect(func() -> void:
		pointer.draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(18, 8), Vector2(8, 18)]), Color(0.9, 0.7, 0.1))
		pointer.draw_polyline(PackedVector2Array([Vector2(0, 0), Vector2(18, 8), Vector2(8, 18), Vector2(0, 0)]), Color(0.2, 0.1, 0), 1.5))
	layer.add_child(pointer)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	m.set_process(true)
	while true:
		await m.get_tree().process_frame
		q2.way.step()
		pointer.position = q2.reader.pointer_pos
		var f := q2.way.focused()
		status.text = "Way (%s), reader link: %s, screen reader active: %s\nFocus: %s   Arrows/D-pad/stick move, Enter/A acts, Esc/B backs, M opens the notice, H hides the focused piece, U toggles unavailable" % [
			w, acc if w != "a" else "engine focus", m.get_tree().is_accessibility_enabled(), f.accessibility_name if f else "none"]


func _extra(k: int) -> void:
	var f := q2.way.focused()
	match k:
		KEY_M:
			if not q2.way.modal_open:
				q2.way.open_modal()
		KEY_H:
			if f != null and not q2.way.modal_open:
				f.hide()
		KEY_U:
			if f is KitPiece:
				(f as KitPiece).set_unavailable(not (f as KitPiece).unavailable)
