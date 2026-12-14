## The world's measure as a bake step (ADR-0001 Decision 6; party movement story 016): after the
## placement checks, with the cells' collision in `BakeContext.space`, the snapped arrivals and
## `fall_out_height`. It runs `PlaceWorldMeasureCheck` and adds each break as a line of the report,
## failing the bake while `fail_bake` is true in the measure's knobs.
##
## Its own file, not an inner class of the check (place-pipeline story 084): `PlaceBake.steps()`
## names this class, and the check names nothing of the bake, so no class-name loop runs through
## them (tests/README.md, leak traps).
class_name PlaceWorldMeasureStep
extends BakeStep


## Returns `world_measure`.
func step_name() -> StringName:
	return &"world_measure"


## Reads the builder, the collision, the snapped placements and `fall_out_height`.
func inputs() -> Array[StringName]:
	return [&"builder", &"collision", &"placements", &"fall_out_height"] as Array[StringName]


## Measures the place.
func run(context: BakeContext) -> void:
	var builder: PlaceBuilder = context.read(&"builder")
	var collision: PlaceCollisionBake = context.read(&"collision")
	var placements: Variant = context.read(&"placements")
	var fall_out: Variant = context.read(&"fall_out_height")
	if builder == null or collision == null or placements == null or fall_out == null:
		return
	if not context.space.is_valid():
		context.report.fail("world measure: no physics space for the bake's own rays")
		return
	var problems: PackedStringArray = PackedStringArray()
	var figures: PlaceWorldMeasureCheck.Figures = PlaceWorldMeasureCheck.read_figures(
			PlaceWorldMeasureCheck.MOVEMENT_FILE, PlaceWorldMeasureCheck.KNOBS_FILE, problems)
	var cannot_stand: Array[StringName] = PlaceWorldMeasureCheck.kinds_with(PlaceWorldMeasureCheck.GROUND_KINDS_PATH,
			"cannot_stand", problems)
	var wade: Array[StringName] = PlaceWorldMeasureCheck.kinds_with(PlaceWorldMeasureCheck.GROUND_KINDS_PATH,
			"wade", problems)
	for line: String in problems:
		context.report.fail(line)
	if figures == null or not problems.is_empty():
		return
	var check: PlaceWorldMeasureCheck = PlaceWorldMeasureCheck.new(figures)
	collision.add_bodies(context.space)
	check.run(builder, collision, placements as Array[PlacementInfo], context.bake_knobs.cell_size, context.space,
			cannot_stand, wade, float(fall_out))
	collision.free_bodies()
	for line: String in check.notes:
		context.report.note(line)
	context.report.note("world measure: %d breaks of rule 25" % check.findings.size())
	for line: String in check.findings:
		if figures.fail_bake:
			context.report.fail(line)
		else:
			context.report.warn(line)
