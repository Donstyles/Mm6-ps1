## World structure story 010, criterion 3 (ADR-0008 Validation 13): the headless quit run. In its
## own engine it loads the test place through the place harness into Exploring, calls
## `WorldStructure.teardown()` with the place held (App's order: teardown after the last frame),
## then frees the harness and quits. The engine prints a `RID allocations of type` line at exit for
## any body, shape, region, map or space still alive; `world_teardown_test.gd` reads the output.
## Nothing here prints: the outcome is the exit code.
##
## Exit codes: 0 clean; 1 Exploring not reached; 2 the place not played; 3 RIDs live after
## teardown; 4 a class map still on the navigation server.
##
## Usage:
## [codeblock]
## godot --headless --fixed-fps 60 --path . -s res://tests/smoke/place_quit_leak_check.gd
## [/codeblock]
extends SceneTree

const PLACE: StringName = &"test_place"
## Frames the load may take before the run gives up (a hang guard only).
const FRAME_LIMIT: int = 240


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var harness: PlaceHarness = PlaceHarness.new(root, TestPlaceMaker.make())
	harness.launch([harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	var there: bool = await harness.step_until_top(&"exploring", FRAME_LIMIT)
	await harness.step(1)
	var code: int = 0
	if not there:
		code = 1
	elif not harness.world().held_played():
		code = 2
	var maps: Array[RID] = []
	for size_class: int in harness.nav_maps.class_count():
		maps.append(harness.nav_maps.map_of(size_class))
	harness.world().teardown()
	if code == 0 and harness.world().live_rid_count() != 0:
		code = 3
	# A freed map leaves get_maps() at the navigation server's next sync (4.7.2, measured).
	await physics_frame
	var listed: Array[RID] = NavigationServer3D.get_maps()
	for map: RID in maps:
		if code == 0 and listed.has(map):
			code = 4
	harness.teardown()
	quit(code)
