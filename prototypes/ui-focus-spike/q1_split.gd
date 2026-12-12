# PROTOTYPE - NOT FOR PRODUCTION
# Question 1: what the engine does with its split focus when the mouse clicks one control while the keys focus another.
class_name Q1
extends RefCounted

var m: Node
var log: Array[String] = []
var root: Control


func _init(p_main: Node) -> void:
	m = p_main


func _btn(n: String, pos: Vector2, fm := Control.FOCUS_ALL) -> Button:
	var b := Button.new()
	b.name = n
	b.text = n
	b.position = pos
	b.size = Vector2(200, 50)
	b.focus_mode = fm
	var fs := StyleBoxFlat.new()   # focus box: pure magenta border, counted in screenshots
	fs.draw_center = false
	fs.border_color = Color(1, 0, 1)
	fs.set_border_width_all(4)
	b.add_theme_stylebox_override("focus", fs)
	var hv := StyleBoxFlat.new()   # hover: pure cyan fill
	hv.bg_color = Color(0, 1, 1)
	b.add_theme_stylebox_override("hover", hv)
	b.focus_entered.connect(func() -> void: log.append(n + ".focus_entered"))
	b.focus_exited.connect(func() -> void: log.append(n + ".focus_exited"))
	b.mouse_entered.connect(func() -> void: log.append(n + ".mouse_entered"))
	b.mouse_exited.connect(func() -> void: log.append(n + ".mouse_exited"))
	b.pressed.connect(func() -> void: log.append(n + ".pressed"))
	root.add_child(b)
	return b


func _state(tag: String, bs: Array) -> String:
	var vp: Viewport = m.get_viewport()
	var o := vp.gui_get_focus_owner()
	var s := "owner=%s hovered=%s" % [o.name if o else "null", vp.gui_get_hovered_control().name if vp.gui_get_hovered_control() else "null"]
	for b in bs:
		s += " | %s has_focus=%s visible_focus=%s hovered=%s" % [b.name, b.has_focus(), b.has_focus(true), b.is_hovered()]
	s += " | signals=" + ",".join(log)
	log.clear()
	m.obs("Q1." + tag, s)
	return s


func _focus_px(img: Image, b: Control) -> int:
	if img == null:
		return -1
	return m.count_col(img, Rect2i(b.get_global_rect().grow(4)), Color(1, 0, 1))


func run() -> void:
	var vp: Viewport = m.get_viewport()
	var gfc := [0]
	vp.gui_focus_changed.connect(func(_c: Control) -> void: gfc[0] += 1)
	for setting in [1, 0, 2]:
		ProjectSettings.set_setting("gui/common/show_focus_state_on_pointer_event", setting)
		root = Control.new()
		root.set_anchors_preset(Control.PRESET_FULL_RECT)
		root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.add_child(root)
		var A := _btn("A", Vector2(100, 100))
		var B := _btn("B", Vector2(100, 200))
		var C := _btn("C", Vector2(100, 300))
		var tag := "s%d" % setting
		await m.frames(2)
		log.clear()
		A.grab_focus()
		await m.frames(1)
		_state(tag + ".1_keys_on_A", [A, B])
		var img: Image = await m.shot("q1_%s_1_keys_on_A" % tag)
		m.obs("Q1.%s.1.focus_px" % tag, "A=%d B=%d" % [_focus_px(img, A), _focus_px(img, B)])
		m.move(B.get_global_rect().get_center())
		await m.frames(1)
		_state(tag + ".2_mouse_over_B", [A, B])
		m.button(B.get_global_rect().get_center(), true)
		await m.frames(1)
		_state(tag + ".3_mouse_down_B", [A, B])
		m.button(B.get_global_rect().get_center(), false)
		await m.frames(1)
		var s3 := _state(tag + ".4_mouse_up_B", [A, B])
		img = await m.shot("q1_%s_4_clicked_B" % tag)
		m.obs("Q1.%s.4.focus_px" % tag, "A=%d B=%d" % [_focus_px(img, A), _focus_px(img, B)])
		if setting == 1:
			m.check("Q1 a click moves the one engine focus owner to the clicked control", vp.gui_get_focus_owner() == B, s3)
			m.check("Q1 after a click A no longer has focus (no second focus owner)", not A.has_focus())
			m.check("Q1 click focus is hidden by default (has_focus(true) false on B)", B.has_focus() and not B.has_focus(true))
		m.move(Vector2(700, 600))   # pointer off every button
		await m.frames(1)
		m.key(KEY_DOWN)
		await m.frames(1)
		_state(tag + ".5_key_down_after_click", [B, C])
		img = await m.shot("q1_%s_5_key_down" % tag)
		m.obs("Q1.%s.5.focus_px" % tag, "B=%d C=%d" % [_focus_px(img, B), _focus_px(img, C)])
		if setting == 1:
			m.check("Q1 a key press after a click moves focus from the clicked control and shows it", C.has_focus(true))
		A.grab_focus(true)
		await m.frames(1)
		_state(tag + ".6_grab_focus_hidden_A", [A, C])
		root.queue_free()
		await m.frames(2)

	ProjectSettings.set_setting("gui/common/show_focus_state_on_pointer_event", 1)
	await _extras(vp, gfc)


func _extras(vp: Viewport, gfc: Array) -> void:
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(root)
	var A := _btn("A", Vector2(100, 100))
	var B := _btn("B", Vector2(100, 200))
	var K := _btn("Kclick", Vector2(100, 300), Control.FOCUS_CLICK)
	var R := _btn("Racc", Vector2(100, 400), Control.FOCUS_ACCESSIBILITY)
	var N := _btn("Nnone", Vector2(100, 500), Control.FOCUS_NONE)
	await m.frames(2)
	vp.gui_release_focus()
	log.clear()
	# Nothing focused: do keys move anything?
	for k in [KEY_DOWN, KEY_TAB, KEY_UP]:
		m.key(k)
		await m.frames(1)
		var o := vp.gui_get_focus_owner()
		m.obs("Q1.x.no_owner_key_" + OS.get_keycode_string(k), o.name if o else "null")
		vp.gui_release_focus()
	m.joy_button(JOY_BUTTON_DPAD_DOWN)
	await m.frames(1)
	m.obs("Q1.x.no_owner_dpad_down", vp.gui_get_focus_owner().name if vp.gui_get_focus_owner() else "null")
	vp.gui_release_focus()
	# Tab walk from A: which focus modes are reached by the keys?
	A.grab_focus()
	var walk := ["A"]
	for i in 6:
		m.key(KEY_TAB)
		await m.frames(1)
		walk.append(vp.gui_get_focus_owner().name if vp.gui_get_focus_owner() else "null")
	m.obs("Q1.x.tab_walk_from_A", walk)
	# Down-arrow walk (no neighbours set: engine's own geometry search)
	A.grab_focus()
	walk = ["A"]
	for i in 5:
		m.key(KEY_DOWN)
		await m.frames(1)
		walk.append(vp.gui_get_focus_owner().name if vp.gui_get_focus_owner() else "null")
	m.obs("Q1.x.down_walk_from_A", walk)
	# ui_focus_mode (Ctrl+M) then Tab walk again
	A.grab_focus()
	m.key(KEY_M, false, true)
	await m.frames(1)
	walk = ["A"]
	for i in 6:
		m.key(KEY_TAB)
		await m.frames(1)
		walk.append(vp.gui_get_focus_owner().name if vp.gui_get_focus_owner() else "null")
	m.obs("Q1.x.tab_walk_after_ctrl_m", walk)
	m.key(KEY_M, false, true)
	await m.frames(1)
	# Clicks on each focus mode
	for b in [K, R, N]:
		A.grab_focus()
		m.click(b.get_global_rect().get_center())
		await m.frames(1)
		m.obs("Q1.x.click_" + b.name, "owner=%s visible=%s" % [vp.gui_get_focus_owner().name if vp.gui_get_focus_owner() else "null", b.has_focus(true)])
	# grab_focus by code on each mode
	for b in [K, R, N]:
		vp.gui_release_focus()
		b.grab_focus()
		m.obs("Q1.x.grab_focus_" + b.name, "has_focus=%s visible=%s" % [b.has_focus(), b.has_focus(true)])
	# ui_accept on a FOCUS_ACCESSIBILITY button presses it?
	R.grab_focus()
	log.clear()
	m.key(KEY_ENTER)
	await m.frames(1)
	m.obs("Q1.x.enter_on_Racc", ",".join(log))
	# Disabled, hidden, freed while focused
	B.grab_focus()
	B.disabled = true
	await m.frames(1)
	m.obs("Q1.x.disable_focused", "owner=%s" % [vp.gui_get_focus_owner().name if vp.gui_get_focus_owner() else "null"])
	A.grab_focus()
	m.key(KEY_DOWN)
	await m.frames(1)
	m.obs("Q1.x.down_from_A_over_disabled_B", vp.gui_get_focus_owner().name if vp.gui_get_focus_owner() else "null")
	B.disabled = false
	B.grab_focus()
	m.obs("Q1.x.grab_focus_disabled_then_enabled", B.has_focus())
	B.disabled = true
	vp.gui_release_focus()
	B.grab_focus()
	m.obs("Q1.x.grab_focus_on_disabled", B.has_focus())
	B.disabled = false
	A.grab_focus()
	A.hide()
	await m.frames(1)
	m.obs("Q1.x.hide_focused", "owner=%s signals=%s" % [vp.gui_get_focus_owner().name if vp.gui_get_focus_owner() else "null", ",".join(log)])
	log.clear()
	A.show()
	B.grab_focus()
	B.free()
	await m.frames(1)
	m.obs("Q1.x.free_focused", "owner=%s" % [vp.gui_get_focus_owner().name if vp.gui_get_focus_owner() else "null"])
	# Window focus out/in as notifications to the root window (an approximation of the OS event)
	A.grab_focus()
	m.get_tree().root.propagate_notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	m.get_tree().root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await m.frames(1)
	var after_out := vp.gui_get_focus_owner()
	m.get_tree().root.propagate_notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_IN)
	m.get_tree().root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	await m.frames(1)
	m.obs("Q1.x.window_focus_notifications", "after_out=%s after_in=%s visible=%s" % [after_out.name if after_out else "null", vp.gui_get_focus_owner().name if vp.gui_get_focus_owner() else "null", A.has_focus(true)])
	# A real second OS window taking focus (only with a display).
	if DisplayServer.get_name() != "headless":
		m.get_tree().root.gui_embed_subwindows = false
		var w := Window.new()
		w.size = Vector2i(200, 100)
		w.position = Vector2i(600, 100)
		m.add_child(w)
		w.show()
		await m.frames(3)
		w.grab_focus()
		await m.frames(5)
		m.obs("Q1.x.second_window", "root_has_focus=%s w_has_focus=%s owner=%s A.visible_focus=%s" % [m.get_tree().root.has_focus(), w.has_focus(), vp.gui_get_focus_owner().name if vp.gui_get_focus_owner() else "null", A.has_focus(true)])
		m.get_tree().root.grab_focus()
		await m.frames(5)
		m.obs("Q1.x.second_window_back", "root_has_focus=%s owner=%s" % [m.get_tree().root.has_focus(), vp.gui_get_focus_owner().name if vp.gui_get_focus_owner() else "null"])
		w.queue_free()
	m.obs("Q1.x.gui_focus_changed_count", gfc[0])
	root.queue_free()
	await m.frames(1)


## Real X11 window focus loss and return (run under xrun_acc.sh, which has xdotool and no window manager).
func win() -> void:
	var vp: Viewport = m.get_viewport()
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(root)
	var A := _btn("A", Vector2(100, 100))
	var notes: Array[String] = []
	var watcher := NotifWatch.new()
	watcher.sink = notes
	m.add_child(watcher)
	await m.frames(5)
	A.grab_focus()
	m.get_tree().root.gui_embed_subwindows = false
	var w := Window.new()
	w.title = "other-window"
	w.size = Vector2i(200, 100)
	w.position = Vector2i(800, 100)
	m.add_child(w)
	w.show()
	await m.frames(10)
	var out := []
	OS.execute("bash", ["-c", "xdotool search --name other-window | head -1 | xargs -r xdotool windowfocus --sync"], out, true)
	await m.frames(10)
	m.obs("Q1.win.after_focus_other", "root_has_focus=%s owner=%s A.visible_focus=%s notes=%s" % [m.get_tree().root.has_focus(), vp.gui_get_focus_owner().name if vp.gui_get_focus_owner() else "null", A.has_focus(true), notes])
	notes.clear()
	OS.execute("bash", ["-c", "xdotool search --name ui-focus-spike | head -1 | xargs -r xdotool windowfocus --sync"], out, true)
	await m.frames(10)
	m.obs("Q1.win.after_focus_back", "root_has_focus=%s owner=%s A.visible_focus=%s notes=%s" % [m.get_tree().root.has_focus(), vp.gui_get_focus_owner().name if vp.gui_get_focus_owner() else "null", A.has_focus(true), notes])
	m.check("Q1 engine focus owner survives a real window focus loss and return", vp.gui_get_focus_owner() == A)
	w.queue_free()
	root.queue_free()
	await m.frames(2)
