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
	EngineInputHost.new().connection_changes().connect(pads_changed)

func advance(delta: float) -> void:
	var step := minf(delta,.1)
	writer.write(step,step,delta,1.,ClockView.Level.RUNNING,true)
