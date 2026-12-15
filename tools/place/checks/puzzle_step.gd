## The puzzle checks as a bake step (place pipeline story 052 lead ruling 6): right after the
## trigger checks, with the parts baked (their poses taken) and the triggers written. It runs
## `PlacePuzzleCheck` on the builder's puzzles against the layout's mark ids, the baked parts and the
## triggers, failing the bake by each line, and writes them as `puzzles` (`Array[PuzzleInfo]`) for the
## manifest. A place with none is noted "none declared". The puzzles' ids are the `ids` step's.
##
## Its own file, as `PlaceTriggerStep` is: `PlaceBake.steps()` names this class, and the check names
## nothing of the bake.
class_name PlacePuzzleStep
extends BakeStep


## Returns `puzzles`.
func step_name() -> StringName:
	return &"puzzles"


## Reads the layout, the builder, the part bake and the trigger placements.
func inputs() -> Array[StringName]:
	return [&"layout", &"builder", &"part_bake", &"triggers"] as Array[StringName]


## Writes the puzzles as the manifest keeps them.
func outputs() -> Array[StringName]:
	return [&"puzzles"] as Array[StringName]


## Checks the puzzles.
func run(context: BakeContext) -> void:
	var layout: PlaceLayout = context.read(&"layout")
	var builder: PlaceBuilder = context.read(&"builder")
	var parts: PlacePartBake = context.read(&"part_bake")
	var written: Variant = context.read(&"triggers")
	if layout == null or builder == null or parts == null or not written is Array:
		return
	var triggers: Array[PlacementInfo] = written
	var declared: Array[PlacePuzzleDecl] = builder.puzzles()
	var infos: Array[PuzzleInfo] = []
	for decl: PlacePuzzleDecl in declared:
		infos.append(PlacePuzzleCheck.info_of(decl))
	context.write(&"puzzles", infos)
	if declared.is_empty():
		context.report.note("puzzles: none declared")
		return
	var mark_ids: PackedStringArray = PackedStringArray()
	for row: PlaceLayout.MarkRow in layout.marks():
		if not row.id.is_empty():
			mark_ids.append(row.id)
	var check: PlacePuzzleCheck = PlacePuzzleCheck.new()
	check.check(declared, mark_ids, parts.parts, triggers)
	for line: String in check.errors:
		context.report.fail(line)
	context.report.note("puzzles: %d; elements %d, states %d, rules %d" % [declared.size(), check.elements,
			check.states, check.rules])
