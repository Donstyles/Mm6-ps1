## Place pipeline story 053: the bake searches every declared puzzle's states (`PlacePuzzleSolve`, a
## 0-1 breadth-first search over variables, element poses and the party's piece on the party's route
## graph) and fails one that cannot be solved, has an element trigger the party can never use, can
## leave the party stuck (with a witness: the state, the piece and the shortest way in), or visits
## more than `puzzle_states_max` states; a solvable one is reported with its shortest solution. The
## kit's door, lift and rotating bridge name their `open_poses`; the step `puzzle_solve` runs right
## after `route_classes`. Small `RouteGraph`s from `RouteGraph.make`, no bake (lead ruling 6).
extends "res://tests/support/test_case.gd"

const PUZZLE_ID: String = "fixture_court/puzzle/gate"
const LEVER_ID: String = "fixture_court/lever/a"
const LATCH_ID: String = "fixture_court/lever/bell"
const PLATE_ID: String = "fixture_court/plate/a"
const DOOR_ID: String = "fixture_court/door/gate"
const BRIDGE_ID: String = "fixture_court/bridge/span"
## The shipped search bound (`place_bake_knobs.json`).
const STATES_MAX: int = 1000000
## Every reachable state of the solvable fixture, counted by hand: the start; the lever on in piece 0;
## then in piece 1 with the plate up and with it down (the bridge turned); in piece 2 before and
## after the latch. Pinned so a change in the moves shows.
const SOLVABLE_STATES: int = 6


# --- the solvable fixture (AC 1) -----------------------------------------------------------------

func test_a_lever_opening_a_gate_and_a_plate_holding_a_bridge_pass_with_the_shortest_solution() -> void:
	# Arrange
	var solve: PlacePuzzleSolve = PlacePuzzleSolve.new(STATES_MAX)
	# Act
	_solve_solvable(solve)
	# Assert
	assert_eq(solve.errors, PackedStringArray(), "nothing fails")
	assert_eq(solve.solutions[PUZZLE_ID], PackedStringArray([
		"use lever '%s' to 'on' in piece 0" % LEVER_ID,
		"use plate '%s' to 'down' in piece 1" % PLATE_ID,
		"use lever '%s' to 'on' in piece 2" % LATCH_ID,
	]), "the shortest solution, walks implied")
	assert_eq(solve.state_counts[PUZZLE_ID], SOLVABLE_STATES, "states visited")
	assert_true(solve.lines.has("puzzle solve: '%s': %d states; solved in 3 steps" % [PUZZLE_ID, SOLVABLE_STATES]),
			"reported: %s" % [solve.lines])
	assert_true(solve.lines.has("puzzle solve: '%s' step 2: use plate '%s' to 'down' in piece 1" % [PUZZLE_ID, PLATE_ID]),
			"each step a line: %s" % [solve.lines])


func test_a_plate_lets_its_bridge_go_when_the_party_leaves_so_the_way_back_is_shut() -> void:
	# Arrange: the bridge only spans while the plate is down, so with no latch beyond it (and so no
	# goal) the party who crosses cannot come back to the start: stuck in piece 2.
	var solve: PlacePuzzleSolve = PlacePuzzleSolve.new(STATES_MAX)
	# Act
	_solve_solvable(solve, false)
	# Assert
	var line: String = _line_with(solve.errors, "stuck")
	assert_true(line.contains("party in piece 2") and line.contains("'%s'" % PUZZLE_ID), line)
	assert_true(line.contains("%s=rest" % PLATE_ID) and line.contains("%s=rest" % BRIDGE_ID), "the plate let go: " + line)


# --- a lever behind its own gate (AC 2) ----------------------------------------------------------

func test_a_lever_behind_the_gate_it_opens_fails_naming_the_puzzle_and_the_unreachable_element() -> void:
	# Arrange: piece 0 the start, the door between it and piece 1, the lever in piece 1.
	var graph: RouteGraph = RouteGraph.make(PlaceClassRoutes.RULE_25, 2, PackedInt32Array([0, 1]),
			PackedInt32Array([1, 0]), PackedFloat32Array([1.0, 1.0]), PackedInt32Array([0, 0]))
	var puzzle: PuzzleInfo = _puzzle([LEVER_ID, DOOR_ID], [["gate", ["shut", "open"]]],
			[[LEVER_ID, "on", {}, {"gate": "open"}, {DOOR_ID: "open"}]], {"gate": "open"})
	var solve: PlacePuzzleSolve = PlacePuzzleSolve.new(STATES_MAX)
	# Act
	solve.solve_all([puzzle] as Array[PuzzleInfo], graph, [StringName(DOOR_ID)] as Array[StringName], _parts(),
			_triggers({LEVER_ID: "toggle"}), {LEVER_ID: 1} as Dictionary[String, int], PackedInt32Array(), 0)
	# Assert
	var element: String = _line_with(solve.errors, "unreachable element '%s'" % LEVER_ID)
	assert_true(element.contains("'%s'" % PUZZLE_ID), "names the puzzle and the element: %s" % [solve.errors])
	assert_true(_line_with(solve.errors, "the goal (gate=open) holds in none").contains("'%s'" % PUZZLE_ID),
			"and the goal is out of reach: %s" % [solve.errors])
	assert_eq(solve.solutions[PUZZLE_ID], PackedStringArray(), "no solution")


# --- a one-way drop into a pit (AC 3) ------------------------------------------------------------

func test_a_drop_into_a_pit_with_no_way_back_fails_with_the_state_the_piece_and_the_shortest_way_in() -> void:
	# Arrange: the latch in piece 0; piece 0 walks to 1 and back; a drop from 1 into the pit, 2.
	var graph: RouteGraph = RouteGraph.make(PlaceClassRoutes.RULE_25, 3, PackedInt32Array([0, 1]),
			PackedInt32Array([1, 0]), PackedFloat32Array([1.0, 1.0]), PackedInt32Array([-1, -1]))
	var puzzle: PuzzleInfo = _puzzle([LATCH_ID], [["bell", ["still", "rung"]]],
			[[LATCH_ID, "on", {}, {"bell": "rung"}, {}]], {"bell": "rung"})
	var solve: PlacePuzzleSolve = PlacePuzzleSolve.new(STATES_MAX)
	# Act
	solve.solve_all([puzzle] as Array[PuzzleInfo], graph, [] as Array[StringName], _parts(), _triggers({LATCH_ID: "latch"}),
			{LATCH_ID: 0} as Dictionary[String, int], PackedInt32Array([1, 2]), 0)
	# Assert
	assert_eq(solve.errors.size(), 1, "one line: %s" % [solve.errors])
	var line: String = _line_with(solve.errors, "stuck")
	assert_true(line.contains("'%s'" % PUZZLE_ID), "names the puzzle: " + line)
	assert_true(line.contains("variables bell=still; poses %s=rest; party in piece 2" % LATCH_ID), "the state and zone: " + line)
	assert_true(line.contains("the shortest way there: 1. drop from piece 1 to piece 2"), "the shortest path in: " + line)
	assert_eq(solve.solutions[PUZZLE_ID], PackedStringArray(["use lever '%s' to 'on' in piece 0" % LATCH_ID]),
			"still solvable, and reported")


# --- the bound and the same report (AC 4) --------------------------------------------------------

func test_more_than_puzzle_states_max_states_fail_naming_the_puzzle_and_the_same_sources_give_the_same_report() -> void:
	# Arrange
	var small: int = SOLVABLE_STATES - 1
	var first: PlacePuzzleSolve = PlacePuzzleSolve.new(small)
	var second: PlacePuzzleSolve = PlacePuzzleSolve.new(small)
	var whole: PlacePuzzleSolve = PlacePuzzleSolve.new(STATES_MAX)
	var again: PlacePuzzleSolve = PlacePuzzleSolve.new(STATES_MAX)
	# Act
	_solve_solvable(first)
	_solve_solvable(second)
	_solve_solvable(whole)
	_solve_solvable(again)
	# Assert
	assert_eq(first.errors, PackedStringArray(["puzzle solve: '%s': more than puzzle_states_max %d states visited; narrow its states or split it"
			% [PUZZLE_ID, small]]), "fails naming the puzzle")
	assert_eq(second.errors, first.errors, "the same lines again")
	assert_eq(again.lines, whole.lines, "the same report again")
	assert_eq(again.errors, whole.errors, "and the same faults")
	assert_eq(PlacePuzzleSolve.new(SOLVABLE_STATES).state_counts.size(), 0, "a fresh search holds nothing")


func test_puzzle_states_max_is_1000000_in_the_shipped_bake_data_and_0_is_refused() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var refused: PackedStringArray = PackedStringArray()
	# Act
	var knobs: PlaceBakeKnobs = PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, problems)
	var bad: PlaceBakeKnobs = PlaceBakeKnobs.from_dict({"cell_size": 64, "collision_chunk_max": 2500,
			"place_collision_triangles_max": 1000000, "cold_bake_budget_seconds": 60, "cold_bake_warn_percent": 80,
			"ladders_traversable": false, "place_pieces_max": 4096, "puzzle_states_max": 0, "blend_width": 1.5,
			"water_alpha_shallow": 0.35, "water_alpha_deep": 0.85, "water_alpha_depth": 1.0, "water_tile_metres": 2.5, "water_alpha_shore_depth": 0.08,
			"sky_haze_gap_max": 12, "sky_dome_margin": 200.0}, refused)
	# Assert
	assert_eq(problems, PackedStringArray(), "the shipped file reads")
	if knobs != null:
		assert_eq(knobs.puzzle_states_max, STATES_MAX)
	assert_null(bad, "0 is refused")
	assert_eq(refused.size(), 1, str(refused))
	if refused.size() == 1:
		assert_true(refused[0].contains("'puzzle_states_max'"), refused[0])


# --- the step and its inputs (lead rulings 3, 4 and 9) -------------------------------------------

func test_the_step_runs_right_after_route_classes_and_reads_only_what_earlier_steps_write() -> void:
	# Arrange
	var bake: Object = load("res://tools/place/bake/place_bake.gd")
	var at: int = PlaceBake.ORDER.find(&"puzzle_solve")
	# Act
	var steps: Array[BakeStep] = bake.call("steps")
	var names: Array[StringName] = []
	for step: BakeStep in steps:
		names.append(step.step_name())
	# Assert
	assert_ge(at, 1, "puzzle_solve is in the order")
	assert_eq(PlaceBake.ORDER[at - 1], &"route_classes", "right after route_classes")
	assert_eq(names, PlaceBake.ORDER, "steps() runs every step of the order")
	assert_eq(PlaceBake.check_order(steps), PackedStringArray(), "no step reads what a later one writes")


func test_a_place_with_no_puzzle_is_noted_none_declared() -> void:
	# Arrange
	var context: BakeContext = BakeContext.new()
	context.begin(Feed.new())
	context.write(&"puzzles", [] as Array[PuzzleInfo])
	var step: PlacePuzzleSolveStep = PlacePuzzleSolveStep.new()
	context.begin(step)
	# Act
	step.run(context)
	# Assert
	assert_false(context.report.failed(), "nothing fails: %s" % [context.report.errors])
	assert_true(context.report.lines.has("puzzle solve: none declared"), "noted: %s" % [context.report.lines])


func test_the_place_inputs_take_trigger_pieces_from_use_spot_and_frame_and_drops_from_high_to_low() -> void:
	# Arrange: pieces by x, one a metre; the lever's use spot in piece 0 though its frame is in 3;
	# the drop's ends given low end first.
	var piece_at: Callable = func(point: Vector3) -> int: return floori(point.x) if point.x >= 0.0 and point.x < 3.0 else -1
	var graph: RouteGraph = RouteGraph.make(PlaceClassRoutes.RULE_25, 3, PackedInt32Array([0, 1]),
			PackedInt32Array([1, 0]), PackedFloat32Array([1.0, 1.0]), PackedInt32Array([-1, -1]))
	var triggers: Array[PlacementInfo] = _triggers({LATCH_ID: "latch"})
	triggers[0].transform = Transform3D(Basis.IDENTITY, Vector3(3.5, 0.0, 0.0))
	triggers[0].data["use_spot"] = Vector3(0.5, 0.0, 0.0)
	var drop: JoinInfo = JoinInfo.new()
	drop.kind = &"drop"
	drop.a = Vector3(2.5, -4.0, 0.0)
	drop.b = Vector3(1.5, 0.0, 0.0)
	var puzzle: PuzzleInfo = _puzzle([LATCH_ID], [["bell", ["still", "rung"]]],
			[[LATCH_ID, "on", {}, {"bell": "rung"}, {}]], {"bell": "rung"})
	# Act
	var solve: PlacePuzzleSolve = PlacePuzzleSolveStep.solve_place([puzzle] as Array[PuzzleInfo], [graph] as Array[RouteGraph],
			[] as Array[StringName], _parts(), triggers, [drop] as Array[JoinInfo], Vector3(0.5, 0.0, 0.0), piece_at, STATES_MAX)
	var no_start: PlacePuzzleSolve = PlacePuzzleSolveStep.solve_place([puzzle] as Array[PuzzleInfo], [graph] as Array[RouteGraph],
			[] as Array[StringName], _parts(), triggers, [drop] as Array[JoinInfo], null, piece_at, STATES_MAX)
	# Assert
	assert_eq(solve.solutions[PUZZLE_ID], PackedStringArray(["use lever '%s' to 'on' in piece 0" % LATCH_ID]),
			"the lever is used from its use spot's piece")
	assert_true(_line_with(solve.errors, "stuck").contains("drop from piece 1 to piece 2"), "the drop runs high to low: %s" % [solve.errors])
	assert_true(_line_with(no_start.errors, "no 'start' mark").contains("'%s'" % PUZZLE_ID), "no start fails: %s" % [no_start.errors])


# --- open poses (lead ruling 2) ------------------------------------------------------------------

func test_the_kit_door_lift_and_rotating_bridge_name_the_poses_that_leave_their_way_open() -> void:
	# Arrange
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(7)
	var knobs: PlaceKitMechanismKnobs = PlaceKitMechanismKnobs.read_file(PlaceKitMechanismKnobs.FILE, PackedStringArray())
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, PackedStringArray())
	# Act
	PlaceKitDoor.new(knobs, budgets).build(builder, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.0)),
			{"width": 1.2, "height": 2.2}, PlaceKitPiece.Detail.NEAR, &"fixture_court/door/a")
	PlaceKitLift.new(knobs, budgets).build(builder, Transform3D(Basis.IDENTITY, Vector3(20.0, 0.0, 0.0)),
			{"width": 2.0, "depth": 2.0, "rise": 4.0}, PlaceKitPiece.Detail.NEAR, &"fixture_court/lift/a")
	PlaceKitRotatingBridge.new(knobs, budgets).build(builder, Transform3D(Basis.IDENTITY, Vector3(40.0, 6.0, 0.0)),
			{"length": 8.0, "width": 2.2, "height": 6.0}, PlaceKitPiece.Detail.NEAR, &"fixture_court/bridge/a")
	builder.open_poses([&"open"] as Array[StringName])
	# Assert
	var got: Dictionary = {}
	for part: PlacePart in builder.parts():
		got[String(part.id)] = part.open_poses
	assert_eq(got.get("fixture_court/door/a"), [PlaceKitDoor.OPEN] as Array[StringName], "a door opens its way open")
	assert_eq(got.get("fixture_court/lift/a"), [PlacePart.REST, PlaceKitLift.UP] as Array[StringName], "a lift every pose")
	assert_eq(got.get("fixture_court/bridge/a"), [PlaceKitRotatingBridge.TURNED] as Array[StringName], "a bridge turned")
	assert_true(_line_with(builder.errors(), "open_poses").contains("no part is open"), "refused with no part open: %s" % [builder.errors()])


# --- helpers -------------------------------------------------------------------------------------

## A step that hands the step its inputs, as the bake's earlier steps would.
class Feed:
	extends BakeStep

	func step_name() -> StringName:
		return &"feed"

	func outputs() -> Array[StringName]:
		return [&"puzzles"] as Array[StringName]


# The solvable fixture on `solve`: piece 0 the start with the lever, the door (gate 0) to piece 1
# with the plate, the bridge (gate 1) to piece 2, held while the plate is down; the latch in piece 2
# rings the bell, the goal (the latch left out when `latch` is false, so nothing rings it).
func _solve_solvable(solve: PlacePuzzleSolve, latch: bool = true) -> void:
	var graph: RouteGraph = RouteGraph.make(PlaceClassRoutes.RULE_25, 3, PackedInt32Array([0, 1, 1, 2]),
			PackedInt32Array([1, 0, 2, 1]), PackedFloat32Array([1.0, 1.0, 1.0, 1.0]), PackedInt32Array([0, 0, 1, 1]))
	var elements: Array = [LEVER_ID, DOOR_ID, PLATE_ID, BRIDGE_ID]
	var rules: Array = [
		[LEVER_ID, "on", {}, {"gate": "open"}, {DOOR_ID: "open"}],
		[LEVER_ID, "rest", {}, {"gate": "shut"}, {DOOR_ID: "rest"}],
		[PLATE_ID, "down", {}, {}, {BRIDGE_ID: "turned"}],
		[PLATE_ID, "rest", {}, {}, {BRIDGE_ID: "rest"}],
	]
	if latch:
		elements.append(LATCH_ID)
		rules.append([LATCH_ID, "on", {}, {"bell": "rung"}, {}])
	var puzzle: PuzzleInfo = _puzzle(elements, [["gate", ["shut", "open"]], ["bell", ["still", "rung"]]], rules,
			{"bell": "rung"})
	solve.solve_all([puzzle] as Array[PuzzleInfo], graph, [StringName(DOOR_ID), StringName(BRIDGE_ID)] as Array[StringName],
			_parts(), _triggers({LEVER_ID: "toggle", PLATE_ID: "hold", LATCH_ID: "latch"}),
			{LEVER_ID: 0, PLATE_ID: 1, LATCH_ID: 2} as Dictionary[String, int], PackedInt32Array(), 0)


# A puzzle of `elements`, `states` ([name, values]), `rules` ([element, pose, if, set, move]) and `goal`.
func _puzzle(elements: Array, states: Array, rules: Array, goal: Dictionary) -> PuzzleInfo:
	var info: PuzzleInfo = PuzzleInfo.new()
	info.id = PUZZLE_ID
	for element: Variant in elements:
		info.elements.append(str(element))
	for row: Variant in states:
		var state: PuzzleState = PuzzleState.new()
		state.name = str(row[0])
		state.values = PackedStringArray(row[1])
		info.states.append(state)
	for row: Variant in rules:
		var rule: PuzzleRule = PuzzleRule.new()
		rule.element = str(row[0])
		rule.pose = str(row[1])
		rule.conditions = _settings(row[2])
		rule.sets = _settings(row[3])
		rule.moves = _settings(row[4])
		info.rules.append(rule)
	info.goal = _settings(goal)
	return info


func _settings(map: Dictionary) -> Array[PuzzleSetting]:
	var out: Array[PuzzleSetting] = []
	var keys: Array = map.keys()
	keys.sort()
	for key: Variant in keys:
		var setting: PuzzleSetting = PuzzleSetting.new()
		setting.key = str(key)
		setting.value = str(map[key])
		out.append(setting)
	return out


# The parts: two levers and a plate, a door open in `open`, a bridge open `turned`.
func _parts() -> Array[PlacePart]:
	var out: Array[PlacePart] = []
	for row: Array in [[LEVER_ID, &"lever", &"on", []], [LATCH_ID, &"lever", &"on", []], [PLATE_ID, &"plate", &"down", []],
			[DOOR_ID, &"door", &"open", [&"open"]], [BRIDGE_ID, &"bridge", &"turned", [&"turned"]]]:
		var part: PlacePart = PlacePart.new()
		part.id = StringName(row[0])
		part.kind = row[1]
		part.poses[PlacePart.REST] = Transform3D.IDENTITY
		part.poses[row[2]] = Transform3D(Basis.IDENTITY, Vector3(0.0, 1.0, 0.0))
		for pose: Variant in row[3]:
			part.open_poses.append(pose)
		out.append(part)
	return out


# The trigger placements of `modes` (id to mode), each of the kind its id names.
func _triggers(modes: Dictionary) -> Array[PlacementInfo]:
	var out: Array[PlacementInfo] = []
	for id: Variant in modes:
		var info: PlacementInfo = PlacementInfo.new()
		info.id = str(id)
		info.kind = &"plate" if str(id).contains("/plate/") else &"lever"
		info.data = {"drives": [], "mode": modes[id]}
		out.append(info)
	return out


# The first line of `lines` holding `word`; "" when none.
func _line_with(lines: PackedStringArray, word: String) -> String:
	for line: String in lines:
		if line.contains(word):
			return line
	return ""
