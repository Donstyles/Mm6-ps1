## The root of the second engine process that stories 012 and 013 watch (ruling 2026-12-13). It sets
## up App with shipped data in memory, a manual clock source and a printing log sink, adds it, sends App the window's
## close request, and prints one `PROBE` line per fact. Its own `_exit_tree` runs after App's.
extends Node

const _CLOSE_AT_FRAME: int = 8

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

## A built module placed beside the render bridge in `built` that prints the bridge's state when it
## is torn down (boot story 020): the one after the bridge in `built` runs just before the bridge's
## teardown, the one before it just after.
class BridgeWatch:
	extends RefCounted
	var label: String
	var bridge: RenderBridge
	var viewport: SubViewport
	func _init(name_in: String, bridge_in: RenderBridge, viewport_in: SubViewport) -> void:
		label = name_in
		bridge = bridge_in
		viewport = viewport_in
	func teardown() -> void:
		var lights_under: bool = false
		for child: Node in viewport.get_children():
			if child.name == &"Lights":
				lights_under = true
		print("PROBE bridge_watch %s pool=%s held=%d lights_under_viewport=%s bridge_in_tree=%s viewport_in_tree=%s"
				% [label, bridge.light_pool() != null, bridge.held_shaders().size(), lights_under,
				bridge.is_inside_tree(), viewport.is_inside_tree()])

var _app: App
var _services: Services
var _sink: PrintingSink
var _first: Marker
var _last: Marker
var _frame: int = 0
var _weak: Array[WeakRef] = []
var _weak_names: Array[String] = []
var _orphans_before: int = 0
var _buses_before: int = 0


func _ready() -> void:
	_orphans_before = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	_buses_before = AudioServer.bus_count
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in ["res://assets/data", Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	var modes_file: String = "res://assets/data/flow/flow_modes.json"
	var table: Dictionary = JSON.parse_string(memory.read_text(modes_file))
	var rows: Array = table["rows"]
	rows.append(FlowFactory.row_values(&"title"))
	memory.put(modes_file, JSON.stringify(table))
	_sink = PrintingSink.new()
	_services = Services.new()
	_services.log_sink = _sink
	_services.data_source = memory
	_services.clock_view = ClockView.new()
	_services.clock_writer = ClockWriter.new(_services.clock_view)
	var clocks: ManualClockSource = ManualClockSource.new(_services.clock_writer)
	# The clocks of the Title row the probe closes on (level stopped, the world not running), so
	# Movement holds as it does on Title in the game. Since world queries story 014 Movement walks the
	# real `PhysicsWorldQuery`, and walking with no place held touches closed cells (one fault each).
	clocks.set_next(0.0, 0.0, 1.0, ClockView.Level.STOPPED, false)
	_services.clock_source = clocks
	_app = App.new()
	_app.setup(_services)
	add_child(_app)
	var tree_check: Callable = _app.is_inside_tree
	_first = Marker.new("first", tree_check)
	_last = Marker.new("last", tree_check)
	_services.built.insert(0, _first)
	_services.built.append(_last)
	_watch_bridge()
	_take_weak_refs()


func _process(_delta: float) -> void:
	_frame += 1
	if _frame == _CLOSE_AT_FRAME:
		print("PROBE top=%s" % _services.game_flow.top().mode_id)
		print("PROBE close_sent frame=%d" % _frame)
		_app.notification(NOTIFICATION_WM_CLOSE_REQUEST)


func _exit_tree() -> void:
	print("PROBE quit_frame=%d" % _frame)
	print("PROBE faults=%d" % _sink.faults)
	_app.free()
	_app = null
	_services = null
	_sink = null
	_first = null
	_last = null
	for i: int in _weak.size():
		print("PROBE weak %s alive=%s" % [_weak_names[i], _weak[i].get_ref() != null])
	print("PROBE orphans before=%d after=%d" % [_orphans_before,
			int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))])
	print("PROBE buses before=%d after=%d" % [_buses_before, AudioServer.bus_count])


# Boot story 020: one `BridgeWatch` on each side of the render bridge in `built`, and a line naming
# the bridge's neighbours there (which modules are torn down just before and just after it).
func _watch_bridge() -> void:
	var bridge: RenderBridge = _services.render_bridge
	if bridge == null:
		print("PROBE bridge none")
		return
	var at: int = _services.built.find(bridge)
	var before_name: String = _class_of(_services.built[at - 1])
	var after_name: String = _class_of(_services.built[at + 1])
	print("PROBE bridge built_after=%s built_before=%s" % [before_name, after_name])
	var viewport: SubViewport = _services.world_display.world_viewport()
	_services.built.insert(at + 1, BridgeWatch.new("before_teardown", bridge, viewport))
	_services.built.insert(at, BridgeWatch.new("after_teardown", bridge, viewport))


static func _class_of(module: Object) -> String:
	var script: Script = module.get_script() as Script
	if script != null and not String(script.get_global_name()).is_empty():
		return String(script.get_global_name())
	return module.get_class()


# A WeakRef to every object field of Services and to every entry of `built`.
func _take_weak_refs() -> void:
	for property: Dictionary in _services.get_property_list():
		if property["type"] != TYPE_OBJECT or not (property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var value: Object = _services.get(property["name"])
		if value != null:
			_weak.append(weakref(value))
			_weak_names.append(property["name"])
	for i: int in _services.built.size():
		_weak.append(weakref(_services.built[i]))
		_weak_names.append("built[%d]" % i)
