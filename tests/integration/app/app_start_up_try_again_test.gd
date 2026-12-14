## Boot story 016 (TR-flow-020; ADR-0007 Decision 8 and Validation 15, ADR-0005 Decision 10):
## the start-up failure screen's two choices. Try again, after the broken file is mended in the
## `MemoryDataSource`, tears down what the first Boot built in reverse order (every `WeakRef` to it
## empty, the orphan node count as before) and runs Boot again from stage 1 to Title with no fault.
## Quit tears down in reverse and closes the game; the real `quit()` is watched in a second engine
## process (story 012's ruling, 2026-12-13), on `app_start_up_quit_probe.tscn`.
extends "res://tests/support/test_case.gd"

const _QUIT_PROBE: String = "res://tests/integration/app/app_start_up_quit_probe.tscn"
const _DATA_ROOT: String = "res://assets/data"
const _BROKEN_DATA: String = "res://assets/data/flow/flow_modes.json"
const _NOT_JSON: String = "{ this is not json"


## A built module that writes its name to a shared list when it is torn down.
class Marker:
	extends RefCounted
	var label: String
	var torn: Array[String]

	func _init(label_in: String, torn_in: Array[String]) -> void:
		label = label_in
		torn = torn_in

	func teardown() -> void:
		torn.append(label)


var _app: App = null


func after_each() -> void:
	if _app != null and is_instance_valid(_app):
		_app.teardown_modules()
	_app = null
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


# A memory copy of the shipped data and text, with `broken` paths replaced by text that is not JSON.
func _memory(broken: Array[String]) -> MemoryDataSource:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, _NOT_JSON if broken.has(path) else real.read_text(path))
	return memory


func _mend(memory: MemoryDataSource) -> void:
	memory.put(_BROKEN_DATA, ResDataSource.new().read_text(_BROKEN_DATA))


func _boot(memory: MemoryDataSource, sink: RecordingLogSink) -> App:
	var prefilled: Services = Services.new()
	prefilled.log_sink = sink
	prefilled.data_source = memory
	var app: App = App.new()
	app.setup(prefilled)
	scene_root.add_child(app)
	_app = app
	return app


# A WeakRef to every object field of App's record that the test did not pre-fill, to the record
# itself, and to every entry of `built`.
func _weak_refs_to_boot(app: App, kept: Array[Object]) -> Array[WeakRef]:
	var services: Services = app.services()
	var refs: Array[WeakRef] = [weakref(services)]
	for property: Dictionary in services.get_property_list():
		if property["type"] != TYPE_OBJECT or not (property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var value: Object = services.get(property["name"])
		if value != null and not kept.has(value):
			refs.append(weakref(value))
	for module: Object in services.built:
		if not kept.has(module):
			refs.append(weakref(module))
	return refs


# How many of `refs` still reach an object (read here, never in the test's own frame).
func _alive(refs: Array[WeakRef]) -> int:
	var count: int = 0
	for ref: WeakRef in refs:
		if ref.get_ref() != null:
			count += 1
	return count


func _orphans() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))


# The nodes of the screen roots the new Boot's owners keep out of the tree while another screen is
# shown (Interface foundation rule 21: a root is kept, not freed, while its mode is not on top; the
# Loading sheet's root waits out of the tree while Title is shown, interface kit story 044).
func _kept_roots_out_of_tree(services: Services) -> int:
	var count: int = 0
	for field: StringName in [&"title_owner", &"loading_owner"]:
		var owner: Object = services.get(field)
		if owner == null:
			continue
		var handle: ScreenHandle = owner.call(&"handle") as ScreenHandle
		var root: Node = handle.root() if handle != null else null
		if root != null and root.get_parent() == null:
			count += 1 + _nodes_below(root)
	return count


func _nodes_below(node: Node) -> int:
	var count: int = 0
	for child: Node in node.get_children():
		count += 1 + _nodes_below(child)
	return count


func _failure_screens_under(node: Node) -> int:
	var found: int = 0
	for child: Node in node.get_children():
		if child is StartUpFailureScreen:
			found += 1
	return found


func test_try_again_after_mending_tears_down_the_first_boot_and_boots_again_to_title() -> void:
	var broken: Array[String] = [_BROKEN_DATA]
	var memory: MemoryDataSource = _memory(broken)
	var sink: RecordingLogSink = RecordingLogSink.new()
	var orphans_before: int = _orphans()
	var app: App = _boot(memory, sink)
	assert_not_null(app.services().start_up_failure, "the first Boot stopped on the failure screen")
	if app.services().start_up_failure == null:
		return
	var torn: Array[String] = []
	app.services().built.insert(0, Marker.new("first", torn))
	app.services().built.append(Marker.new("last", torn))
	var kept: Array[Object] = [sink, memory]
	var refs: Array[WeakRef] = _weak_refs_to_boot(app, kept)
	var faults_before: int = sink.fault_count()
	await frames(1)

	_mend(memory)
	app.services().start_up_failure.try_again_button().pressed.emit()
	await frames(2)

	assert_eq(torn, ["last", "first"] as Array[String], "the first Boot torn down in reverse order")
	assert_eq(_alive(refs), 0, "every WeakRef to the first Boot is empty")
	assert_eq(_orphans(), orphans_before + _kept_roots_out_of_tree(app.services()),
			"the orphan node count as before, less the second Boot's kept screen roots not shown")
	assert_eq(_failure_screens_under(app), 0, "the failure screen is gone")
	assert_true(app.services().start_up_failure == null, "no failure screen in the new record")
	assert_true(app.services().log_sink == sink, "the pre-filled log sink is kept")
	assert_true(app.services().data_source == memory, "the pre-filled data source is kept")
	assert_not_null(app.services().frame_loop, "Boot ran again to stage 12")
	await frames(3)

	assert_not_null(app.services().game_flow)
	if app.services().game_flow == null:
		return
	assert_eq(app.services().game_flow.top().mode_id, &"title", "Boot ends on Title")
	assert_eq(sink.fault_count(), faults_before, "no fault logged by the second Boot")


func test_try_again_with_the_file_still_broken_shows_one_fresh_failure_screen() -> void:
	var broken: Array[String] = [_BROKEN_DATA]
	var sink: RecordingLogSink = RecordingLogSink.new()
	var app: App = _boot(_memory(broken), sink)
	var first_screen: WeakRef = weakref(app.services().start_up_failure)
	await frames(1)

	app.services().start_up_failure.try_again_button().pressed.emit()
	await frames(2)

	assert_true(first_screen.get_ref() == null, "the first screen was freed")
	assert_not_null(app.services().start_up_failure, "Boot stopped again on a new screen")
	assert_eq(_failure_screens_under(app), 1, "exactly one failure screen under App")
	assert_true(app.services().frame_loop == null, "no FrameLoop")
	await frames(1)
	if app.services().start_up_failure != null:
		assert_true(app.services().start_up_failure.quit_button().has_focus(), "focus on Quit again")


func test_quit_tears_down_in_reverse_then_closes_with_no_fault() -> void:
	var result: Dictionary = ProbeRun.run(_QUIT_PROBE)
	var lines: Array[String] = result["lines"]

	assert_eq(result["code"], 0, "\n".join(lines))
	assert_true(ProbeRun.index_of(lines, "PROBE screen shown") >= 0, "Boot stopped on the screen")
	var last: int = ProbeRun.index_of(lines, "PROBE teardown last in_tree=true")
	var first: int = ProbeRun.index_of(lines, "PROBE teardown first in_tree=true")
	assert_ge(last, 0, "the last-built module was torn down in the tree")
	assert_ge(first, 0, "the first-built module was torn down in the tree")
	assert_true(last < first, "reverse build order")
	assert_eq(_marker(lines, "PROBE quit_frame="), _marker(lines, "PROBE quit_pressed frame="),
			"the game closed in the frame Quit was chosen")
	assert_true(lines.has("PROBE faults=0"), "_exit_tree logged no fault")
	for line: String in lines:
		assert_false(line.contains("ObjectDB instances were leaked"), line)
		assert_false(line.begins_with("ERROR:"), line)


# The number after `prefix` on the first line that begins with it, or -1.
func _marker(lines: Array[String], prefix: String) -> int:
	var at: int = ProbeRun.index_of(lines, prefix)
	if at < 0:
		return -1
	return int(lines[at].trim_prefix(prefix))
