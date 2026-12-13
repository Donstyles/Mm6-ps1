# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P5: what quit() does to the frame it is called in; what a close-request notification does
# with auto_accept_quit false and true (simulated by propagate_notification, not by a real window).
var frame := 0
class App extends Node:
	var close_flag := false
	var notes: PackedStringArray = []
	func _notification(what: int) -> void:
		if what == NOTIFICATION_WM_CLOSE_REQUEST:
			close_flag = true; notes.append("App got NOTIFICATION_WM_CLOSE_REQUEST")
		if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
			notes.append("App got NOTIFICATION_APPLICATION_FOCUS_OUT")
		if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			notes.append("App got NOTIFICATION_WM_WINDOW_FOCUS_OUT")
class Loop extends Node:
	var app: App
	var n := 0
	func _process(_d: float) -> void:
		n += 1
		print("Loop frame %d F0 (close flag %s)" % [n, app.close_flag])
		if app.close_flag and n >= 1:
			print("  F0 sees the flag: calling get_tree().quit()")
			get_tree().quit()
		print("Loop frame %d F2..F7 ran after F0" % n)
var app: App
func _initialize() -> void:
	var mode := OS.get_cmdline_user_args()[0]
	auto_accept_quit = mode != "accept_true"
	app = App.new(); root.add_child(app)
	var loop := Loop.new(); loop.app = app; app.add_child(loop)
	print("auto_accept_quit = %s; display server: %s" % [auto_accept_quit, DisplayServer.get_name()])
func _process(_d: float) -> bool:
	frame += 1
	if frame == 3:
		print("main loop: root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST) and FOCUS_OUT notifications at frame 3, after the nodes' _process")
		root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
		root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		for s in app.notes: print("  ", s)
		app.set_process(true)
	if frame == 3 and not auto_accept_quit:
		pass
	if frame >= 8:
		print("frame 8 reached: no quit happened"); return true
	return false
func _finalize() -> void:
	print("_finalize at main-loop frame %d" % frame)
