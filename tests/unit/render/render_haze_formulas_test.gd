## Period rendering story 002 (ADR-0002 Key Interfaces, `HazeFormulas`): the longest edge the bake
## may leave beside or above an opening. The expected figures are the record's own (boundary
## values, where the exact number is the point): 0.760 m at (4, 4), 0.461 m at (4, 2) and 0.255 m
## at (4, 1), as story 002's Implementation Notes worked them out.
extends "res://tests/support/test_case.gd"

const BLEND: float = 4.0
const TOLERANCE: float = 0.005
const BOUND_AT_SIDE_4: float = 0.76
const BOUND_AT_SIDE_2: float = 0.46
const BOUND_AT_SIDE_1: float = 0.255
## ADR-0002 Decision 7: an edge of 0.7 m at hb = hs = 4 m stays within Criterion 21's 2 in 255.
const EDGE_THAT_PASSES_AT_4_4: float = 0.7
const CALLS: int = 10000
## Constructs that allocate on the heap in GDScript: a container or packed array, a string, a
## call that makes an object or a string.
const ALLOCATING: Array[String] = ["[", "{", "\"", "'", "%", ".new(", "str(", "Array",
		"Dictionary", "Packed", "String", "load(", "preload("]


func test_bound_at_blend_4_side_4_is_0_76() -> void:
	assert_almost_eq(HazeFormulas.fade_edge_bound(BLEND, 4.0), BOUND_AT_SIDE_4, TOLERANCE)


func test_bound_at_blend_4_side_2_is_0_46() -> void:
	assert_almost_eq(HazeFormulas.fade_edge_bound(BLEND, 2.0), BOUND_AT_SIDE_2, TOLERANCE)


func test_bound_at_blend_4_side_1_is_0_255() -> void:
	assert_almost_eq(HazeFormulas.fade_edge_bound(BLEND, 1.0), BOUND_AT_SIDE_1, TOLERANCE)


func test_an_edge_of_0_7_passes_at_4_by_4() -> void:
	assert_le(EDGE_THAT_PASSES_AT_4_4, HazeFormulas.fade_edge_bound(BLEND, 4.0))


func test_a_wider_side_never_gives_a_shorter_bound() -> void:
	var narrow: float = HazeFormulas.fade_edge_bound(BLEND, 1.0)
	var middle: float = HazeFormulas.fade_edge_bound(BLEND, 2.0)
	var wide: float = HazeFormulas.fade_edge_bound(BLEND, 4.0)
	assert_true(narrow < middle and middle < wide, "%f, %f, %f not rising" % [narrow, middle, wide])


func test_a_blend_or_side_at_or_below_zero_answers_zero() -> void:
	assert_eq(HazeFormulas.fade_edge_bound(0.0, 1.0), 0.0)
	assert_eq(HazeFormulas.fade_edge_bound(BLEND, 0.0), 0.0)
	assert_eq(HazeFormulas.fade_edge_bound(-1.0, 1.0), 0.0)
	assert_eq(HazeFormulas.fade_edge_bound(BLEND, -2.0), 0.0)


func test_many_calls_allocate_nothing_and_make_no_object() -> void:
	var memory_before: int = OS.get_static_memory_usage()
	var objects_before: float = Performance.get_monitor(Performance.OBJECT_COUNT)
	var total: float = 0.0
	for i: int in CALLS:
		total += HazeFormulas.fade_edge_bound(BLEND, 1.0 + float(i % 4))
	assert_eq(OS.get_static_memory_usage() - memory_before, 0, "bytes allocated")
	assert_eq(Performance.get_monitor(Performance.OBJECT_COUNT) - objects_before, 0.0, "objects made")
	assert_true(total > 0.0)


## A short-lived allocation is freed before any memory reading, so the function's own source is
## checked too: read from the loaded script (no file access), from its `static func` line to the
## end of its body, comment lines dropped.
func test_the_function_body_has_no_allocating_construct() -> void:
	var source: String = (HazeFormulas as Script).source_code
	var start: int = source.find("static func fade_edge_bound(")
	assert_true(start >= 0, "fade_edge_bound not found in its script")
	if start < 0:
		return
	var body_lines: PackedStringArray = []
	var lines: PackedStringArray = source.substr(start).split("\n")
	for n: int in lines.size():
		var line: String = lines[n]
		if n > 0 and not line.begins_with("\t") and not line.strip_edges().is_empty():
			break
		if n == 0:
			line = line.substr(line.find(")"))
		if not line.strip_edges().begins_with("#"):
			body_lines.append(line)
	var body: String = "\n".join(body_lines)
	for construct: String in ALLOCATING:
		assert_false(body.contains(construct), "fade_edge_bound's body holds %s" % construct)
