## The root of the second engine process boot story 017 watches. It runs the physics behaviour check
## by itself, then sets up App over the shipped data in memory with a printing log sink, and prints
## one `PROBE` line per fact: the edge removal setting the engine started with, the check's answer,
## whether Boot stopped on the start-up failure screen and the line it names, whether a FrameLoop or
## Game flow was built, and the top mode a few frames later. It then tears App down and quits, so
## any RID the check left would be reported by the engine at exit.
extends Node

const _EDGE_REMOVAL: String = "physics/jolt_physics_3d/queries/use_enhanced_internal_edge_removal"
const _QUIT_AT_FRAME: int = 4
## After the FrameLoop's `_process` in the same frame, so App is torn down between frames.
const _AFTER_THE_FRAME_LOOP: int = 100

## Counts faults and prints every entry to stdout.
class PrintingSink:
	extends LogSink
	var faults: int = 0
	func write(level: int, tag: StringName, text: String) -> void:
		if level == Log.Level.FAULT:
			faults += 1
		print("LOG %s %s: %s" % [level, tag, text])

var _app: App
var _sink: PrintingSink
var _frame: int = 0


func _ready() -> void:
	process_priority = _AFTER_THE_FRAME_LOOP
	print("PROBE edge_removal=%s" % ProjectSettings.get_setting(_EDGE_REMOVAL))
	print("PROBE check_alone=[%s]" % PhysicsBehaviourCheck.run())
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in ["res://assets/data", Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	_sink = PrintingSink.new()
	var services: Services = Services.new()
	services.log_sink = _sink
	services.data_source = memory
	_app = App.new()
	_app.setup(services)
	add_child(_app)
	var screen: StartUpFailureScreen = services.start_up_failure
	print("PROBE failure_screen=%s" % (screen != null))
	if screen != null:
		print("PROBE first_line=%s" % screen.first_stop_label().text)
	print("PROBE frame_loop=%s" % (services.frame_loop != null))
	print("PROBE game_flow=%s" % (services.game_flow != null))


func _process(_delta: float) -> void:
	_frame += 1
	if _frame != _QUIT_AT_FRAME:
		return
	var flow: GameFlow = _app.services().game_flow
	print("PROBE top=%s" % (flow.top().mode_id if flow != null else &"none"))
	_app.teardown_modules()
	get_tree().quit()


func _exit_tree() -> void:
	print("PROBE faults=%d" % _sink.faults)
	_app.free()
	_app = null
	_sink = null
