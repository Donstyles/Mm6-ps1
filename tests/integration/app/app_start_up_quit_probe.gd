## The root of the second engine process that boot story 016 watches for Quit (story 012's ruling,
## 2026-12-13). It sets up App over the shipped data in memory with the mode table broken, so Boot
## stops on the start-up failure screen, and a printing log sink; it puts a marker module first and
## last in `built`, chooses Quit by the button's own `pressed` signal, and prints one `PROBE` line
## per fact. Its own `_exit_tree` runs after App's.
extends Node

const _PRESS_AT_FRAME: int = 4
const _BROKEN_DATA: String = "res://assets/data/flow/flow_modes.json"

## Counts faults and prints every entry to stdout.
class PrintingSink:
	extends LogSink
	var faults: int = 0
	func write(level: int, tag: StringName, text: String) -> void:
		if level == Log.Level.FAULT:
			faults += 1
		print("LOG %s %s: %s" % [level, tag, text])


## A built module that prints when it is torn down.
class Marker:
	extends RefCounted
	var label: String
	var in_tree: Callable
	func _init(name_in: String, in_tree_in: Callable) -> void:
		label = name_in
		in_tree = in_tree_in
	func teardown() -> void:
		print("PROBE teardown %s in_tree=%s" % [label, in_tree.call()])

var _app: App
var _sink: PrintingSink
var _frame: int = 0


func _ready() -> void:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in ["res://assets/data", Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	memory.put(_BROKEN_DATA, "{ this is not json")
	_sink = PrintingSink.new()
	var services: Services = Services.new()
	services.log_sink = _sink
	services.data_source = memory
	_app = App.new()
	_app.setup(services)
	add_child(_app)
	if services.start_up_failure != null:
		print("PROBE screen shown")
	var tree_check: Callable = _app.is_inside_tree
	services.built.insert(0, Marker.new("first", tree_check))
	services.built.append(Marker.new("last", tree_check))


func _process(_delta: float) -> void:
	_frame += 1
	if _frame == _PRESS_AT_FRAME:
		var screen: StartUpFailureScreen = _app.services().start_up_failure
		print("PROBE quit_pressed frame=%d" % _frame)
		if screen != null:
			screen.quit_button().pressed.emit()


func _exit_tree() -> void:
	print("PROBE quit_frame=%d" % _frame)
	print("PROBE faults=%d" % _sink.faults)
	_app.free()
	_app = null
	_sink = null
