## The plants' card budgets as a bake step (place pipeline story 031 lead rulings 3 and 5): right
## after `build` and its checks. It holds each plant to its kind's `cards_per_plant_max` and each
## bake cell to `cards_per_cell_max` (`PlacePlantSpec.budget_lines`, the figures of
## `place_kit_budgets.json`), failing the bake by each line, which names the plant or the cell. A
## place with no plant and no card logs `plants: none`.
##
## Its own file, as `PlaceTriggerStep` is: `PlaceBake.steps()` names this class.
class_name PlacePlantStep
extends BakeStep


## Returns `plants`.
func step_name() -> StringName:
	return &"plants"


## Reads the builder.
func inputs() -> Array[StringName]:
	return [&"builder"] as Array[StringName]


## Counts the cards.
func run(context: BakeContext) -> void:
	var builder: PlaceBuilder = context.read(&"builder")
	if builder == null:
		return
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var names: Array[StringName] = builder.plant_names()
	var cell_size: float = context.bake_knobs.cell_size if context.bake_knobs != null else 0.0
	var cells: Dictionary[Vector2i, int] = PlacePlantSpec.cards_per_cell(triangles, cell_size) if cell_size > 0.0 else {}
	if names.is_empty() and cells.is_empty():
		context.report.note("plants: none")
		return
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	for line: String in problems:
		context.report.fail(line)
	if budgets == null:
		return
	if cell_size <= 0.0:
		context.report.fail("plants: no cell_size to count cards a cell by")
		return
	for line: String in PlacePlantSpec.budget_lines(triangles, names, builder.plant_kinds(), budgets, cell_size):
		context.report.fail("plants: %s" % line)
	var most_plant: int = 0
	for count: int in PlacePlantSpec.cards_per_plant(triangles, names.size()):
		most_plant = maxi(most_plant, count)
	var most_cell: int = 0
	var cards: int = 0
	for cell: Vector2i in cells:
		most_cell = maxi(most_cell, cells[cell])
		cards += cells[cell]
	context.report.note("plants: %d; cards %d; most cards on one plant %d; most cards in one cell %d (cards_per_cell_max %d)"
			% [names.size(), cards, most_plant, most_cell, budgets.cards_per_cell_max()])
