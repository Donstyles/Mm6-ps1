# PROTOTYPE - NOT FOR PRODUCTION
# Question 4: what the accessibility layer reports in this run, focus modes under a "screen reader", hand-set focus.
class_name Q4
extends RefCounted

var m: Node


func _init(p_main: Node) -> void:
	m = p_main


func run() -> void:
	var t: SceneTree = m.get_tree()
	m.obs("Q4.display", DisplayServer.get_name())
	m.obs("Q4.setting.accessibility_support", ProjectSettings.get_setting("accessibility/general/accessibility_support"))
	m.obs("Q4.DisplayServer.has_feature(SCREEN_READER)", DisplayServer.has_feature(DisplayServer.FEATURE_ACCESSIBILITY_SCREEN_READER))
	m.obs("Q4.DisplayServer.accessibility_screen_reader_active()", DisplayServer.accessibility_screen_reader_active())
	m.obs("Q4.AccessibilityServer.is_supported()", AccessibilityServer.is_supported())
	m.obs("Q4.SceneTree.is_accessibility_supported()", t.is_accessibility_supported())
	m.obs("Q4.SceneTree.is_accessibility_enabled()", t.is_accessibility_enabled())
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_child(root)
	# For the AT-SPI dump: how "disabled" reaches a reader, engine Button against our flag.
	var db := Button.new()
	db.text = "Disabled engine button"
	db.disabled = true
	db.position = Vector2(400, 100)
	db.size = Vector2(240, 40)
	root.add_child(db)
	var dk := KitPiece.new("Unavailable kit piece", KitPiece.Kind.CHOICE)
	dk.position = Vector2(400, 200)
	dk.size = Vector2(240, 40)
	root.add_child(dk)
	dk.set_unavailable(true)
	var p := KitPiece.new("Probe", KitPiece.Kind.TOGGLE)
	p.position = Vector2(100, 100)
	p.size = Vector2(200, 50)
	root.add_child(p)
	var b := Button.new()
	b.text = "AccButton"
	b.focus_mode = Control.FOCUS_ACCESSIBILITY
	b.position = Vector2(100, 200)
	b.size = Vector2(200, 50)
	var pressed := [0]
	b.pressed.connect(func() -> void: pressed[0] += 1)
	root.add_child(b)
	var b2 := Button.new()
	b2.text = "AllButton"
	b2.position = Vector2(100, 300)
	b2.size = Vector2(200, 50)
	root.add_child(b2)
	await m.frames(10)
	m.obs("Q4.KitPiece.get_accessibility_element().is_valid()", p.get_accessibility_element().is_valid())
	m.obs("Q4.KitPiece NOTIFICATION_ACCESSIBILITY_UPDATE count after 10 frames", p.acc_updates)
	var before := p.acc_updates
	p.set_checked(true)   # calls queue_accessibility_update()
	await m.frames(3)
	m.obs("Q4.KitPiece updates after queue_accessibility_update", p.acc_updates - before)
	var enabled := t.is_accessibility_enabled()
	m.check("Q4 update notification reaches a Control exactly when accessibility is enabled", (p.acc_updates > 0) == enabled, "updates=%d enabled=%s" % [p.acc_updates, enabled])

	# FOCUS_ACCESSIBILITY under this run's reader state
	var vp: Viewport = m.get_viewport()
	b2.grab_focus()
	b.grab_focus()
	m.obs("Q4.FOCUS_ACCESSIBILITY grab_focus()", "has_focus=%s visible=%s" % [b.has_focus(), b.has_focus(true)])
	b.grab_focus(true)
	m.obs("Q4.FOCUS_ACCESSIBILITY grab_focus(true)", "has_focus=%s visible=%s" % [b.has_focus(), b.has_focus(true)])
	if b.has_focus():
		m.key(KEY_ENTER)
		await m.frames(1)
		m.obs("Q4.Enter (ui_accept) on focused FOCUS_ACCESSIBILITY button presses it", pressed[0])
	b2.grab_focus()
	var walk := []
	for i in 4:
		m.key(KEY_TAB)
		await m.frames(1)
		walk.append(str(vp.gui_get_focus_owner().name) if vp.gui_get_focus_owner() else "null")
	m.obs("Q4.tab_walk_from_AllButton", walk)
	m.key(KEY_M, false, true)   # ui_focus_mode
	await m.frames(1)
	b2.grab_focus()
	walk = []
	for i in 4:
		m.key(KEY_TAB)
		await m.frames(1)
		walk.append(str(vp.gui_get_focus_owner().name) if vp.gui_get_focus_owner() else "null")
	m.obs("Q4.tab_walk_after_ui_focus_mode", walk)
	m.key(KEY_M, false, true)
	await m.frames(1)

	# Setting the accessibility focus by hand, outside an update notification.
	var e := p.get_accessibility_element()
	if e.is_valid():
		AccessibilityServer.update_set_focus(e)
		m.obs("Q4.update_set_focus outside the update notification", "called (see engine output for errors)")
	else:
		m.obs("Q4.update_set_focus outside the update notification", "skipped: no element (accessibility off)")
	await m.frames(2)
	var hold := float(m.args.get("hold", "0"))
	var end := Time.get_ticks_msec() + int(hold * 1000)
	while Time.get_ticks_msec() < end:
		await m.get_tree().process_frame
	root.queue_free()
	await m.frames(1)
