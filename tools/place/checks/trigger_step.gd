## The trigger checks as a bake step (place pipeline story 051 lead rulings 2 to 4): after the
## placement checks, with the parts baked (their poses taken) and the cells' collision in
## `BakeContext.space`. It runs `PlaceTriggerCheck` on the builder's trigger placements, failing the
## bake by each line, and writes them as `triggers` for the manifest (beside the snapped placements).
## The figures are `place_kit_mechanism_knobs.json`'s and Movement's own body (`body_radius`,
## `body_height` of `movement_tuning.json`, read as the world's measure reads them).
##
## Its own file, as `PlaceWorldMeasureStep` is (story 084): `PlaceBake.steps()` names this class, and
## the check names nothing of the bake.
class_name PlaceTriggerStep
extends BakeStep


## Returns `triggers`.
func step_name() -> StringName:
	return &"triggers"


## Reads the builder, the part bake and the cells' collision.
func inputs() -> Array[StringName]:
	return [&"builder", &"part_bake", &"collision"] as Array[StringName]


## Writes the trigger placements.
func outputs() -> Array[StringName]:
	return [&"triggers"] as Array[StringName]


## Checks the triggers.
func run(context: BakeContext) -> void:
	var builder: PlaceBuilder = context.read(&"builder")
	var parts: PlacePartBake = context.read(&"part_bake")
	var collision: PlaceCollisionBake = context.read(&"collision")
	if builder == null or parts == null or collision == null:
		return
	var triggers: Array[PlacementInfo] = builder.triggers()
	context.write(&"triggers", triggers)
	if triggers.is_empty():
		context.report.note("triggers: none declared")
		return
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitMechanismKnobs = PlaceKitMechanismKnobs.read_file(PlaceKitMechanismKnobs.FILE, problems)
	var figures: PlaceWorldMeasureCheck.Figures = PlaceWorldMeasureCheck.read_figures(
			PlaceWorldMeasureCheck.MOVEMENT_FILE, PlaceWorldMeasureCheck.KNOBS_FILE, problems)
	for line: String in problems:
		context.report.fail(line)
	if knobs == null or figures == null:
		return
	if not context.space.is_valid():
		context.report.fail("triggers: no physics space for the bake's own queries")
		return
	var check: PlaceTriggerCheck = PlaceTriggerCheck.new()
	check.drives(triggers, parts.parts)
	check.pairs(triggers, parts.parts, knobs.pair_tolerance)
	collision.add_bodies(context.space)
	check.use_spots(triggers, context.space, PlaceCollisionBake.LAYER_CHUNK, figures.body_radius, figures.body_height,
			knobs.use_lift, knobs.use_ground_reach)
	collision.free_bodies()
	for line: String in check.errors:
		context.report.fail(line)
	context.report.note("triggers: %d; use_spots %d of %d hold Movement's body; widest pair spread %.4f m (pair_tolerance %s m)"
			% [triggers.size(), check.spots_clear, check.spots, check.widest_pair, knobs.pair_tolerance])
