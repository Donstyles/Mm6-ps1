# PROTOTYPE - NOT FOR PRODUCTION
# Question 5: drives our focus slowly through one way; atspi_watch.py records what AT-SPI (a screen reader) is told.
class_name Q5
extends RefCounted

var m: Node
var q2: Q2
var t0 := 0


func _init(p_main: Node) -> void:
	m = p_main


func wait_s(s: float) -> void:
	var end := Time.get_ticks_msec() + int(s * 1000)
	while Time.get_ticks_msec() < end:
		await m.get_tree().process_frame


func step(tag: String) -> void:
	q2.way.step()
	var f := q2.way.focused()
	var eng: Control = m.get_viewport().gui_get_focus_owner()
	print("STEP|t=%.2f|%s|our=%s|engine=%s|engine_visible=%s|marks=%s" % [
		(Time.get_ticks_msec() - t0) / 1000.0, tag, f.name if f else "null",
		eng.name if eng else "null", eng.has_focus(true) if eng else false, q2.marks()])
	await wait_s(float(m.args.get("pace", "0.8")))


func run(w: String, acc: String) -> void:
	t0 = Time.get_ticks_msec()
	q2 = Q2.new(m)
	var scr: Script = AccRoot if acc in ["override", "server"] else null
	await q2.build(w, "handled", acc, scr)
	if scr != null:
		(q2.screen as AccRoot).how = acc
		(q2.screen as AccRoot).note_focus(q2.way.focused())
	var rb := Button.new()   # a real disabled Button, to compare how "disabled" reaches AT-SPI
	rb.text = "Real disabled button"
	rb.disabled = true
	rb.focus_mode = Control.FOCUS_NONE
	rb.position = Vector2(700, 600)
	rb.size = Vector2(240, 40)
	q2.screen.add_child(rb)
	print("Q5|way=", w, "|acc=", acc, "|acc_enabled=", m.get_tree().is_accessibility_enabled())
	await wait_s(1.5)
	await step("01 first")
	m.key(KEY_DOWN)
	await step("02 key down")
	m.joy_button(JOY_BUTTON_DPAD_DOWN)
	await step("03 dpad down (toggle)")
	m.joy_axis(JOY_AXIS_LEFT_Y, 1.0)
	m.joy_axis(JOY_AXIS_LEFT_Y, 0.0)
	await step("04 stick down (unavailable)")
	var key3: Control = q2.screen.plate_b.get_child(2)
	m.move(KitScreen.centre(key3) + Vector2(-30, 0))
	m.move(KitScreen.centre(key3))
	await step("05 pointer onto Key 3")
	m.click(KitScreen.centre(q2.screen.plate_a.get_child(2)))
	await step("06 click the toggle (checks it)")
	q2.way.open_modal()
	await step("07 modal open")
	m.key(KEY_RIGHT)
	await step("08 right in modal")
	m.key(KEY_ESCAPE)
	await step("09 back closes modal")
	if w == "c":
		m.move(KitScreen.centre(q2.screen.field) + Vector2(-30, 0))
		m.move(KitScreen.centre(q2.screen.field))
		await step("10 pointer onto text field")
		m.key(KEY_ENTER)
		await step("11 confirm: typing starts")
		m.type_text("ab")
		await step("12 typed ab")
		m.key(KEY_ENTER)
		await step("13 confirm: typing ends")
	if q2.screen is AccRoot:
		var r := q2.screen as AccRoot
		m.obs("Q5.AccRoot", "focused_queries=%d updates=%d set_focus_calls=%d" % [r.focused_queries, r.updates, r.set_focus_calls])
	var acc_updates := 0
	for p in q2.screen.pieces + q2.screen.modal_pieces:
		if is_instance_valid(p) and p is KitPiece:
			acc_updates += (p as KitPiece).acc_updates
	m.obs("Q5.piece_accessibility_updates_total", acc_updates)
	print("Q5|holding for the AT-SPI tree dump")
	await wait_s(float(m.args.get("hold", "6")))
