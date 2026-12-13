# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P6: a real X11 window (under Xvfb): where the close request and focus changes arrive against
# _process, and what auto_accept_quit false does. Notifications are logged with the frame count.
var frame := 0
var accept := false
class App extends Node:
	var loop_frame := 0
	var in_process := false
	func _notification(what: int) -> void:
		var names := {NOTIFICATION_WM_CLOSE_REQUEST: "WM_CLOSE_REQUEST", NOTIFICATION_APPLICATION_FOCUS_OUT: "APPLICATION_FOCUS_OUT", NOTIFICATION_APPLICATION_FOCUS_IN: "APPLICATION_FOCUS_IN", NOTIFICATION_WM_WINDOW_FOCUS_OUT: "WM_WINDOW_FOCUS_OUT", NOTIFICATION_WM_WINDOW_FOCUS_IN: "WM_WINDOW_FOCUS_IN"}
		if names.has(what):
			print("App notification %s after loop frame %d (inside _process: %s)" % [names[what], loop_frame, in_process])
class Loop extends Node:
	var app: App
	func _process(_d: float) -> void:
		app.in_process = true
		app.loop_frame += 1
		app.in_process = false
var app: App
func _initialize() -> void:
	accept = OS.get_cmdline_user_args()[0] == "true"
	auto_accept_quit = accept
	app = App.new(); root.add_child(app)
	var loop := Loop.new(); loop.app = app; app.add_child(loop)
	root.focus_exited.connect(func() -> void: print("root Window focus_exited after loop frame %d" % app.loop_frame))
	root.focus_entered.connect(func() -> void: print("root Window focus_entered after loop frame %d" % app.loop_frame))
	print("display %s, auto_accept_quit %s" % [DisplayServer.get_name(), auto_accept_quit])
func _process(_d: float) -> bool:
	frame += 1
	if frame >= 400:
		print("frame 400: still running, ending the probe"); return true
	return false
func _finalize() -> void:
	print("_finalize after loop frame %d" % app.loop_frame)
