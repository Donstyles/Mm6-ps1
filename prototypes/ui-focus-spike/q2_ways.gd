# PROTOTYPE - NOT FOR PRODUCTION
# Question 2: the same scripted session driven through way (a), (b) or (c); checks one focus mark at every step.
class_name Q2
extends RefCounted

var m: Node
var screen: KitScreen
var way: FocusWay
var reader: SpikeReader
var wname := ""
var engine_changes: Array[String] = []
var mine_changing := false


func _init(p_main: Node) -> void:
	m = p_main


static func make_way(w: String, acc: String) -> FocusWay:
	match w:
		"a":
			return WayA.new()
		"c":
			var c := WayC.new()
			c.acc_mode = acc
			return c
		_:
			var b := FocusOwner.new()
			b.acc_mode = acc
			return b


func build(w: String, silence: String, acc := "none", screen_script: Script = null) -> void:
	wname = w
	screen = (screen_script.new() if screen_script != null else KitScreen.new()) as KitScreen
	screen.build(w == "c")
	m.add_child(screen)
	way = make_way(w, acc)
	way.setup(screen)
	reader = SpikeReader.new()
	reader.silence = silence
	reader.swallow_mouse = (w == "b")
	m.add_child(reader)
	m.move_child(reader, 0)
	reader.start(way)
	m.get_viewport().gui_focus_changed.connect(func(c: Control) -> void:
		engine_changes.append(str(c.name) if c else "null"))
	await m.frames(2)
	if way is FocusOwner:
		(way as FocusOwner).first()
	else:
		screen.pieces[0].grab_focus()
	await m.frames(1)


## Pieces showing a focus mark now: our hand on KitPieces, way (c)'s hand, and any engine focus box drawn.
func marks() -> Array[String]:
	var out: Array[String] = []
	for p in screen.pieces + screen.modal_pieces:
		if not is_instance_valid(p) or not p.is_visible_in_tree():
			continue
		if p is KitPiece and (p as KitPiece).marked:
			out.append(str(p.name))
		elif not (p is KitPiece) and p.has_focus(true):
			var sb := p.get_theme_stylebox("focus")
			if sb != null and not (sb is StyleBoxEmpty):
				out.append(str(p.name) + "(engine box)")
	if way is WayC and (way as WayC).hand.visible:
		out.append("hand@" + str((way as WayC).current.name))
	return out


func name_of(c: Control) -> String:
	return str(c.name) if c != null and is_instance_valid(c) else "null"


func after(step: String, expect: String = "") -> void:
	await m.frames(1)
	way.step()
	await m.frames(1)
	var mk := marks()
	var f := name_of(way.focused())
	var eng := name_of(m.get_viewport().gui_get_focus_owner())
	var detail := "focus=%s marks=%s engine_owner=%s engine_changes=%s acted=%s" % [f, mk, eng, engine_changes, way.acted]
	engine_changes.clear()
	m.check("Q2.%s %s: exactly one focus mark" % [wname, step], mk.size() == 1, detail)
	if way is FocusOwner and (way as FocusOwner).acc_mode == "mirror" and m.get_tree().is_accessibility_enabled():
		m.check("Q2.%s %s: reader's (engine) focus equals ours" % [wname, step], eng == f, detail)
	if expect != "":
		m.check("Q2.%s %s: focus on %s" % [wname, step, expect], f == expect, detail)


func run(w: String, silence: String, acc := "none") -> void:
	print("Q2|way=", w, "|silence=", silence, "|acc=", acc, "|acc_enabled=", m.get_tree().is_accessibility_enabled())
	await build(w, silence, acc)
	await scenario()


func scenario() -> void:
	var s := screen
	await after("01 start", "Newjourney")
	m.key(KEY_DOWN)
	await after("02 key down", "Load")
	m.joy_button(JOY_BUTTON_DPAD_DOWN)
	await after("03 dpad down", "Sound")
	m.joy_axis(JOY_AXIS_LEFT_Y, 1.0)
	m.joy_axis(JOY_AXIS_LEFT_Y, 0.0)
	await after("04 stick down onto unavailable", "Quit")
	m.key(KEY_ENTER)
	await after("05 confirm on unavailable", "Quit")
	m.check("Q2.%s 05 unavailable refused" % wname, way.acted.has("refused:Quit"), way.acted)
	m.key(KEY_RIGHT)
	await after("06 key right")
	var key3: Control = s.plate_b.get_child(2)
	m.move(KitScreen.centre(key3) + Vector2(-30, 0))
	m.move(KitScreen.centre(key3))
	await after("07 pointer moves onto Key 3", "Key3")
	var key1: Control = s.plate_b.get_child(0)
	m.click(KitScreen.centre(key1))
	await after("08 click Key 1", "Key1")
	m.check("Q2.%s 08 click acted once on Key1" % wname, way.acted.count("Key1") == 1, way.acted)
	m.move(Vector2(700, 650))
	await after("09 pointer moves to nothing", "Key1")
	m.key(KEY_TAB)
	await after("10 Tab (engine ui_focus_next)", "Key1")
	m.key(KEY_DOWN)
	var row_expect := name_of(FocusWay.nearest(key1, Vector2.DOWN, way.layer_pieces()))
	await after("11 key down from Key 1 (one step only)", row_expect)
	way.open_modal()
	await after("12 modal opens", "Keep")
	for k in [KEY_UP, KEY_LEFT, KEY_DOWN, KEY_TAB, KEY_RIGHT]:
		m.key(k)
	await after("13 keys inside modal", "Discard")
	var row2: Control = s.list.get_child(1)
	m.move(KitScreen.centre(row2) + Vector2(-40, 0))
	m.move(KitScreen.centre(row2))
	await after("14 pointer over a base piece under the modal", "Discard")
	m.click(KitScreen.centre(s.plate_b.get_child(3)))
	await after("15 click a base piece outside the modal", "Discard")
	m.check("Q2.%s 15 base piece not acted while modal open" % wname, not way.acted.has("Key4"), way.acted)
	m.key(KEY_ESCAPE)
	await after("16 back closes modal, focus returns", row_expect)
	m.click(KitScreen.centre(key1))
	await after("16b click Key 1 again", "Key1")
	key1.hide()
	await after("17 focused piece hidden", "Key2")
	if way is WayA:
		m.obs("Q2.a.17 engine owner after hide, before our repair", (way as WayA).owner_after_loss)
	var key2: Control = s.plate_b.get_child(1)
	key2.free()
	await after("18 focused piece freed", "Key3")
	if way is WayA:
		m.obs("Q2.a.18 engine owner after free, before our repair", (way as WayA).owner_after_loss)
	(key3 as KitPiece).set_unavailable(true)
	await after("19 focused piece made unavailable", "Key3")
	m.get_tree().root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await after("20 window focus out (notification)", "Key3")
	m.get_tree().root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	await after("21 window focus in (notification)", "Key3")
	# Text field: navigate to it, confirm, type.
	m.move(KitScreen.centre(s.field) + Vector2(-30, 0))
	m.move(KitScreen.centre(s.field))
	await after("22 pointer onto the text field", str(s.field.name))
	m.key(KEY_ENTER)
	await after("23 confirm on the text field", str(s.field.name))
	m.type_text("abcd")
	m.key(KEY_BACKSPACE)
	m.key(KEY_DOWN)
	var typed_expect := str(s.field.name) if s.field is LineEdit else ""
	await after("24 typing, then a down arrow", typed_expect)
	if s.field is LineEdit:
		m.check("Q2.%s 24 typed text reached the field" % wname, (s.field as LineEdit).text == "abc", (s.field as LineEdit).text)
	m.key(KEY_ENTER)
	await after("25 confirm ends typing", typed_expect)
	m.click(KitScreen.centre(s.plate_a.get_child(1)))
	await after("26 click elsewhere", "Load")
	print("Q2|acted=", way.acted, "|reader_actions=", reader.log_actions.size())


## Cost of one focus move and of one pointer hit-test, per way (5 runs of 2000 moves).
func cost() -> void:
	for w in ["a", "b"]:
		var runs_nav: Array[float] = []
		var runs_hit: Array[float] = []
		await build(w, "handled")
		for r in 5:
			var t0 := Time.get_ticks_usec()
			for i in 2000:
				way.navigate(Vector2.DOWN if i % 2 == 0 else Vector2.UP)
			runs_nav.append(float(Time.get_ticks_usec() - t0) / 2000.0)
			if way is FocusOwner:
				var fo := way as FocusOwner
				t0 = Time.get_ticks_usec()
				for i in 2000:
					fo.hit(Vector2(400 + (i % 50), 60))
				runs_hit.append(float(Time.get_ticks_usec() - t0) / 2000.0)
		runs_nav.sort()
		m.obs("COST.%s.navigate_us" % w, "median=%.2f worst=%.2f runs=%s" % [runs_nav[2], runs_nav[4], runs_nav])
		if not runs_hit.is_empty():
			runs_hit.sort()
			m.obs("COST.%s.hit_test_us" % w, "median=%.2f worst=%.2f runs=%s" % [runs_hit[2], runs_hit[4], runs_hit])
		screen.queue_free()
		reader.queue_free()
		await m.frames(2)
