## The puzzle search as a bake step (place pipeline story 053 lead ruling 9): right after
## `route_classes`, with the party's route graph and its gate parts written. It finds the piece each
## trigger is used from (a lever's `use_spot`, a plate's frame), the place's `drop` joins as one-way
## edges from the upper end's piece to the lower end's (ruling 3, for this search only), and the
## piece of the layout's `start` mark, and runs `PlacePuzzleSolve` on the puzzles, failing the bake
## by each of its lines and noting each solution. A place with none is noted "none declared".
##
## Its own file, as `PlacePuzzleStep` is: `PlaceBake.steps()` names this class, and the search names
## nothing of the bake.
class_name PlacePuzzleSolveStep
extends BakeStep

## The mark the party starts at: its name in the layout.
const START_MARK: StringName = &"start"


## Returns `puzzle_solve`.
func step_name() -> StringName:
	return &"puzzle_solve"


## Reads the layout, the puzzles, the trigger placements, the part bake, the joins, the cells and
## pieces, and the route graphs with their gate parts.
func inputs() -> Array[StringName]:
	return [&"layout", &"puzzles", &"triggers", &"part_bake", &"joins", &"place_cells", &"pieces", &"piece_lookup",
			&"route_classes", &"gate_parts"] as Array[StringName]


## Writes nothing: report lines.
func outputs() -> Array[StringName]:
	return [] as Array[StringName]


## Searches the puzzles.
func run(context: BakeContext) -> void:
	var written: Variant = context.read(&"puzzles")
	if not written is Array or (written as Array).is_empty():
		context.report.note("puzzle solve: none declared")
		return
	var layout: PlaceLayout = context.read(&"layout")
	var triggers: Variant = context.read(&"triggers")
	var parts: PlacePartBake = context.read(&"part_bake")
	var joins: Variant = context.read(&"joins")
	var records: Variant = context.read(&"place_cells")
	var pieces: Variant = context.read(&"pieces")
	var lookup: Variant = context.read(&"piece_lookup")
	var graphs: Variant = context.read(&"route_classes")
	var gates: Variant = context.read(&"gate_parts")
	if layout == null or parts == null or not triggers is Array or not joins is Array or records == null \
			or pieces == null or lookup == null or not graphs is Array or not gates is Array:
		return
	var scratch: PlaceManifest = PlaceManifest.new()
	scratch.cells = records as Array[PlaceCell]
	scratch.pieces = pieces as PackedInt32Array
	scratch.piece_lookup = lookup as PackedInt32Array
	var table: PieceTable = PieceTable.new()
	table.refill(scratch)
	var start: Variant = null
	for row: PlaceLayout.MarkRow in layout.marks():
		if row.name == START_MARK:
			start = row.transform.origin
			break
	var solve: PlacePuzzleSolve = solve_place(written as Array[PuzzleInfo], graphs as Array[RouteGraph],
			gates as Array[StringName], parts.parts, triggers as Array[PlacementInfo], joins as Array[JoinInfo], start,
			table.piece_at, context.bake_knobs.puzzle_states_max)
	table.refill(null)
	for line: String in solve.errors:
		context.report.fail(line)
	for line: String in solve.lines:
		context.report.note(line)


## Runs the search on a place: `graphs` are the route graphs (the party's is `PlaceClassRoutes.RULE_25`),
## `gate_parts` their gates' parts, `start` the start mark's point (null when the layout has none,
## which fails every puzzle), and `piece_at` answers the piece holding a point (-1 for none). Returns
## the search, its `errors` and `lines` filled.
static func solve_place(puzzles: Array[PuzzleInfo], graphs: Array[RouteGraph], gate_parts: Array[StringName],
		parts: Array[PlacePart], triggers: Array[PlacementInfo], joins: Array[JoinInfo], start: Variant,
		piece_at: Callable, states_max: int) -> PlacePuzzleSolve:
	var solve: PlacePuzzleSolve = PlacePuzzleSolve.new(states_max)
	var up: Vector3 = Vector3(0.0, PlaceClassRoutes.LIFT, 0.0)
	var graph: RouteGraph = null
	for each: RouteGraph in graphs:
		if each.nav_class == PlaceClassRoutes.RULE_25:
			graph = each
	if not start is Vector3:
		for puzzle: PuzzleInfo in puzzles:
			solve.errors.append("%s: '%s': the layout has no '%s' mark for the party to start at"
					% [PlacePuzzleSolve.PREFIX, puzzle.id, START_MARK])
		return solve
	var start_piece: int = piece_at.call((start as Vector3) + up)
	var trigger_pieces: Dictionary[String, int] = {}
	for info: PlacementInfo in triggers:
		var spot: Variant = info.data.get("use_spot")
		var point: Vector3 = (spot as Vector3) if spot is Vector3 else info.transform.origin
		trigger_pieces[info.id] = piece_at.call(point + up)
	var drops: PackedInt32Array = PackedInt32Array()
	for join: JoinInfo in joins:
		if join.kind != &"drop":
			continue
		var high: Vector3 = join.a if join.a.y >= join.b.y else join.b
		var low: Vector3 = join.b if join.a.y >= join.b.y else join.a
		var from: int = piece_at.call(high + up)
		var to: int = piece_at.call(low + up)
		if from >= 0 and to >= 0 and from != to:
			drops.append_array([from, to])
	if start_piece < 0:
		for puzzle: PuzzleInfo in puzzles:
			solve.errors.append("%s: '%s': the '%s' mark is in no piece" % [PlacePuzzleSolve.PREFIX, puzzle.id, START_MARK])
		return solve
	solve.solve_all(puzzles, graph, gate_parts, parts, triggers, trigger_pieces, drops, start_piece)
	return solve
