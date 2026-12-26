## Standalone and campaign chapter share the engine input edge and frame clock.
class_name WardDriver
extends ClockSource

var writer: ClockWriter

func attach(owner: Node, step: Callable, receive: Callable, resize: Callable, pads_changed: Callable) -> void:
	var logger := Log.new(ConsoleLogSink.new())
	var clocks := ClockView.new()
	writer = ClockWriter.new(clocks)
	var loop := FrameLoop.new()
	loop.setup(Deferrer.new(128,logger),self,clocks,logger)
	loop.add_step(&"w1_heroes",step)
	var reader := InputReader.new()
	reader.setup(logger)
	reader.direct_receiver = receive
	owner.add_child(reader)
	owner.add_child(loop)
	owner.get_viewport().size_changed.connect(resize)
	if owner.get_tree().current_scene==owner and not OS.has_feature("web"):
		owner.get_tree().auto_accept_quit = false
		owner.get_window().close_requested.connect(leave.bind(owner))
	EngineInputHost.new().connection_changes().connect(pads_changed)

func advance(delta: float) -> void:
	var step := minf(delta,.1)
	writer.write(step,step,delta,1.,ClockView.Level.RUNNING,true)

# Leave the input callback before the standalone scene is removed.
static func leave(owner: Node) -> void:
	if not is_instance_valid(owner) or not owner.active: return
	owner.active = false
	_finish_leave.call_deferred(owner)

static func _finish_leave(owner: Node) -> void:
	if not is_instance_valid(owner) or not owner.is_inside_tree(): return
	var tree := owner.get_tree()
	if OS.has_feature("web"):
		if tree.reload_current_scene()!=OK:
			owner.active = true
			owner.hud.queue_redraw()
	else:
		# The mixer retires stopped streams asynchronously. Keep the tree
		# alive for the final buffers before releasing the audio server.
		owner.clips.stop(owner)
		OS.delay_msec(150)
		tree.quit()
