## `terrain_proving` (place pipeline story 024, lead ruling 5): a test place, never reached in play,
## with no lore. It exists so the terrain mesh is proved on real bake output: a ridge across the
## place, a pass over it with graded approaches (earth underfoot), a short cliff leaning out, a crag
## of broken ledges, a dirt road across the ridge over the pass (story 025, lead ruling 6), a
## shelving pond and a river (story 027, lead ruling 5) with a wooden deck 0.5 m over the pond
## crossing its west edge line and a bridge 1.8 m over it crossing its east, and the rim closed by
## a cliff, so the outer-bound check passes. Its look is not judged. It declares itself `test_only`, so the player-facing catalogue never offers it.
##
## Its shapes are lines and a mark in `assets/places/terrain_proving/layout.tscn`, with their
## settings as metadata (story 023); this script reads them into a `PlaceHeightField` and lays it
## with the builder's `terrain` over `AREA`, two 64 m cells, in the open air, the layout's `sun_yaw`
## handed in so the road is held off the sun's line.
extends RefCounted

## The ground's shader (ADR-0002 Decision 5).
const SHADER: StringName = &"spatial_env_baked"
## The ground's name in the builder's lines.
const GROUND_NAME: StringName = &"ground"
## The meshed area, x and z, metres: two cells of 64 m less a metre all round, so the rim (which
## stands just outward of the area) stays in those two cells and the ground's edge is within the
## outer-bound check's reach of the cells' outer borders.
const AREA: Rect2 = Rect2(1.0, 1.0, 126.0, 62.0)
## The water's shader (ADR-0002 Decision 5; its look is period-rendering's) and its name.
const WATER_SHADER: StringName = &"spatial_env_water"
const WATER_NAME: StringName = &"water"
## The decks over the pond (story 027): plan rectangles (x, z), how far their undersides stand above
## the pond's surface, and their thickness, metres. The low deck crosses the west edge line (x 97),
## the bridge the east (x 113).
const DECK_PLANS: Array[Rect2] = [Rect2(93.5, 12.0, 7.0, 2.0), Rect2(109.5, 12.0, 7.0, 2.0)]
const DECK_ABOVE: Array[float] = [0.5, 1.8]
const DECK_THICK: float = 0.1
## The pond the decks stand over: its layout line's name.
const POND: StringName = &"mere"
## The base height every shape stands on, metres.
const BASE: float = 0.0
## The open air's box past the area, below the lowest ground and above the highest rim.
const AIR_MARGIN: float = 2.0
const AIR_BELOW: float = 10.0
const AIR_ABOVE: float = 40.0

## The field the script laid, kept for tests.
var field: PlaceHeightField = null


## Builds the place on `builder` from the shapes in `layout`.
func build(builder: PlaceBuilder, layout: PlaceLayout) -> void:
	builder.test_only()
	var air: AABB = AABB(Vector3(AREA.position.x - AIR_MARGIN, BASE - AIR_BELOW, AREA.position.y - AIR_MARGIN),
			Vector3(AREA.size.x + 2.0 * AIR_MARGIN, AIR_BELOW + AIR_ABOVE, AREA.size.y + 2.0 * AIR_MARGIN))
	builder.room(&"outside", [air] as Array[AABB], Color(0, 0, 0, 0), true)
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	var bake: PlaceBakeKnobs = PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, problems)
	var shapes: Array[PlaceTerrainShape] = []
	if knobs != null:
		shapes = PlaceHeightField.shapes_from_layout(layout, knobs, builder.seed_for, problems)
	for line: String in problems:
		builder.add_problem("terrain_proving: %s" % line)
	if not problems.is_empty():
		return
	field = PlaceHeightField.new(shapes, knobs, BASE, builder.seed_for)
	builder.terrain(SHADER, GROUND_NAME, field, AREA, budgets, bake.cell_size, [] as Array[PackedVector2Array],
			layout.knob(&"sun_yaw"))
	builder.water(WATER_SHADER, WATER_NAME, field)
	var surface: float = NAN
	for shape: PlaceTerrainShape in shapes:
		if shape.shape_name == POND:
			surface = shape.surface
	if is_nan(surface):
		builder.add_problem("terrain_proving: no pond '%s' for the decks" % POND)
		return
	builder.ground(&"wood")
	for k: int in DECK_PLANS.size():
		var plan: Rect2 = DECK_PLANS[k]
		var under: float = surface + DECK_ABOVE[k]
		builder.box(SHADER, Vector3(plan.position.x, under, plan.position.y),
				Vector3(plan.end.x, under + DECK_THICK, plan.end.y), true, 0.0)
