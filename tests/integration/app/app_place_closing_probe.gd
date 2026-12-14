## The root of the second engine process that world-structure story 013b watches: the real App
## through the real Boot on the shipped data, with the Title row taken out of the mode table in
## memory, so Boot goes straight to the launch Loading and loads `gate_court` (as the story 013 shot
## does). On the first Exploring frame it sends App the window's close request; `close_if_asked`
## tears every module down in reverse build order and quits. It prints one `PROBE` line per fact.
## What the engine prints at exit (`ObjectDB instances were leaked`, `resources still in use at
## exit`, `RID allocations of type`, `Shader uses global parameter ... removed`) is read by
## `app_place_closing_test.gd` from outside.
##
## Bisection switches (user args after `--`, for a hand run; the test passes none):
## `--no-warm-up` drops the bridge's warm-up from the launch tasks, `--no-arrival` drops the
## arrival placing, `--no-camera` takes the bridge's party view camera out of the tree before the
## launch, `--no-world-keep` makes the shot hold no typed World structure.
##
## Example:
## [codeblock]
## godot --headless --path . res://tests/integration/app/app_place_closing_probe.tscn
## godot --headless --path . res://tests/integration/app/app_place_closing_probe.tscn -- --no-warm-up
## [/codeblock]
extends Node

const _MODES_FILE: String = "res://assets/data/flow/flow_modes.json"
const _GUARD_FRAMES: int = 1200

var _app: App = null
var _frame: int = 0
var _close_sent: bool = false
var _sink: PrintingSink = null


## Counts faults and prints every entry to stdout.
class PrintingSink:
	extends LogSink
	var faults: int = 0
	func write(level: int, tag: StringName, text: String) -> void:
		if level == Log.Level.FAULT:
			faults += 1
		print("LOG %s %s: %s" % [level, tag, text])


func _ready() -> void:
	var prefilled: Services = Services.new()
	_sink = PrintingSink.new()
	prefilled.log_sink = _sink
	prefilled.data_source = _source_without_title()
	_app = App.new()
	_app.setup(prefilled)
	add_child(_app)
	var services: Services = _app.services()
	var world: Object = services.get(&"world")
	var bridge: Object = services.get(&"render_bridge")
	print("PROBE built world=%s bridge=%s" % [world != null, bridge != null])
	_bisect(services)


func _process(_delta: float) -> void:
	if _close_sent or _app == null:
		return
	_frame += 1
	var top: StringName = _app.services().game_flow.top().mode_id
	if top == &"exploring" or _frame >= _GUARD_FRAMES:
		var world: Object = _app.services().get(&"world")
		print("PROBE top=%s frame=%d held=%s faults=%d" % [top, _frame,
				world.call(&"held_place_name") if world != null else &"", _sink.faults])
		print("PROBE warm_up_held=%d" % _warm_up_held(_app.services()))
		_close_sent = true
		_app.notification(NOTIFICATION_WM_CLOSE_REQUEST)


func _exit_tree() -> void:
	var world: Object = _app.services().get(&"world") if _app != null else null
	print("PROBE quit rids=%d faults=%d" % [int(world.call(&"live_rid_count")) if world != null else -1,
			_sink.faults])


# How many materials the warm-up kept in Game flow's launch list holds (the launch list is kept for
# "Try again"); -1 when there is none. A material held here outlives the bridge's globals.
func _warm_up_held(services: Services) -> int:
	var tasks: Array = services.game_flow.get(&"_launch_tasks")
	for task: LoadingTask in tasks:
		if task.task_id() == &"render_warm_up":
			return int(task.call(&"materials_held"))
	return -1


func _source_without_title() -> MemoryDataSource:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [BootStages.DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	var modes: Dictionary = JSON.parse_string(memory.read_text(_MODES_FILE))
	var kept: Array = []
	for row: Dictionary in modes["rows"]:
		if row["mode_id"] != "title":
			kept.append(row)
	modes["rows"] = kept
	memory.put(_MODES_FILE, JSON.stringify(modes))
	return memory


# The hand-run switches (see the class comment). Each one prints what it did.
func _bisect(services: Services) -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var flow: Object = services.game_flow
	if flow == null:
		return
	var tasks: Array = flow.get(&"_launch_tasks")
	if args.has("--no-warm-up") or args.has("--no-arrival"):
		var kept: Array[LoadingTask] = []
		for task: LoadingTask in tasks:
			var id: StringName = task.task_id()
			if args.has("--no-warm-up") and id == &"render_warm_up":
				continue
			if args.has("--no-arrival") and id == &"place_at":
				continue
			kept.append(task)
		flow.set(&"_launch_tasks", kept)
		print("PROBE bisect launch_tasks=%s" % [kept.map(func(t: LoadingTask) -> StringName: return t.task_id())])
	if args.has("--no-camera"):
		var bridge: Object = services.get(&"render_bridge")
		var view: Node = bridge.call(&"party_view_node") as Node
		if view != null and view.get_parent() != null:
			view.get_parent().remove_child(view)
			view.queue_free()
			print("PROBE bisect camera removed")
