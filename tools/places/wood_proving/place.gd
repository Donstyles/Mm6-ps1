## `wood_proving` (place pipeline story 033, lead ruling 4): a test place, never reached in play,
## with no lore. It exists so the kit's trees are proved on real bake output: one 64 m cell of
## gently rolling ground (a low swell to the north and a lower one to the south) with a dirt path
## (drawn with the road kind's tile from `place_ground_look.json`, blended into the grass; story 029) west to east along the dale between them, and a
## wood about a clearing. Story 032's stand grows here, moved out of `terrain_proving`: six of its
## nine, a broadleaf and a birch of each size, since story 033 ruling 9 thinned the ring; story
## 033 adds firs, pines and bare trees near the clearing and far forms of each along the east edge,
## behind the pines and the bare trees. The trees stand in a ring about the arrival (the overdraw
## step's one eye), each on its own bearing, so no crown of cards stands behind another from there.
## Story 034 adds ground cover: a small pond south of the path's west end with a reed bed on its
## south-west rim and lily pads on it, a grass region either side of the path, a flower patch and
## three bushes, each a mark with a `cover` setting.
## Story 035 adds the kit's small props: a whole post-and-rail fence along the north side of the
## path's west end, a broken one along its east end (each a line with a `fence` setting, and
## `broken` beside it), and a plot of six headstones, two of each style, under the bare tree south
## of the path (each a mark with a `headstone` setting, its style).
## Its look is judged only as evidence of the kit. It declares itself `test_only`, so the
## player-facing catalogue never offers it.
##
## Its shapes are lines and marks in `assets/places/wood_proving/layout.tscn`, with their settings
## as metadata (story 023); this script reads them into a `PlaceHeightField`, lays it with the
## builder's `terrain` over `AREA` in the open air, lays the pond's `water`, plants every mark that
## has a `plant` setting and then every region that has a `cover` setting, then every line that has
## a `fence` setting and every mark that has a `headstone` setting.
extends RefCounted

## The ground's shader (ADR-0002 Decision 5).
const SHADER: StringName = &"spatial_env_baked"
## The ground's name in the builder's lines.
const GROUND_NAME: StringName = &"ground"
## The meshed area, x and z, metres: one cell of 64 m less a metre all round, so the rim (which
## stands just outward of the area) stays in the cell.
const AREA: Rect2 = Rect2(1.0, 1.0, 62.0, 62.0)
## The base height every shape stands on, metres.
const BASE: float = 0.0
## The open air's box past the area, below the lowest ground and above the highest crown.
const AIR_MARGIN: float = 2.0
const AIR_BELOW: float = 10.0
const AIR_ABOVE: float = 40.0
## A layout mark is a plant when it has a `plant` setting, the plant's kind, with the kind's params
## beside it: those of `PLANT_PARAMS` it carries.
const PLANT: String = "plant"
const PLANT_PARAMS: Array[String] = ["height", "spread", "density", "tiers", "depth", "thorns"]

## A layout mark is a region of ground cover (story 034) when it has a `cover` setting, the cover's
## kind, with `width` (along the mark's x) and `length` (along its z) in metres and `density` a
## square metre beside it.
const COVER: String = "cover"
## The pond's shader (period-rendering's water) and its name in the builder's lines.
const WATER_SHADER: StringName = &"spatial_env_water"
const WATER_NAME: StringName = &"mere"

## What a trunk or a thick branch sounds like underfoot or struck: its ground kind.
const TRUNK_GROUND: StringName = &"wood"

## A layout line is a fence (story 035) when it has a `fence` setting (the fence's form,
## `post_and_rail`), with `broken` (0 to 1; 0 when left out) beside it.
const FENCE: String = "fence"
const FENCE_FORM: String = "post_and_rail"
const BROKEN: String = "broken"
## A layout mark is a headstone (story 035) when it has a `headstone` setting, its style.
const HEADSTONE: String = "headstone"

## The field the script laid, kept for tests.
var field: PlaceHeightField = null
## What each fence line made, by the line's name, kept for tests.
var fences: Dictionary[StringName, PlaceFence.Laid] = {}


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
		builder.add_problem("wood_proving: %s" % line)
	if not problems.is_empty():
		return
	field = PlaceHeightField.new(shapes, knobs, BASE, builder.seed_for)
	builder.terrain(SHADER, GROUND_NAME, field, AREA, budgets, bake.cell_size, [] as Array[PackedVector2Array],
			layout.knob(&"sun_yaw"))
	builder.water(WATER_SHADER, WATER_NAME, field)
	builder.ground(TRUNK_GROUND)
	for row: PlaceLayout.MarkRow in layout.marks():
		if not row.meta.has(PLANT):
			continue
		var params: Dictionary = {}
		for key: String in PLANT_PARAMS:
			if row.meta.has(key):
				params[key] = row.meta[key]
		var spec: PlacePlantSpec = PlacePlantSpec.new(StringName(str(row.meta[PLANT])), row.name, params)
		spec.ground = field.height
		var frame: Transform3D = row.transform
		frame.origin.y = field.height(frame.origin.x, frame.origin.z)
		PlacePlantSpec.plant(builder, frame, spec)
	for row: PlaceLayout.MarkRow in layout.marks():
		if not row.meta.has(COVER):
			continue
		var region: PackedVector2Array = PlaceCoverGround.rect(row.transform, float(row.meta.get("width", 0.0)),
				float(row.meta.get("length", 0.0)))
		PlacePlantSpec.plant(builder, row.transform, PlacePlantSpec.new(StringName(str(row.meta[COVER])), row.name,
				{"region": region, "density": row.meta.get("density")}))
	_props(builder, layout, budgets)


# Builds the layout's fences and headstones (story 035) on the ground laid.
func _props(builder: PlaceBuilder, layout: PlaceLayout, budgets: PlaceKitBudgets) -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitPropKnobs = PlaceKitPropKnobs.read_file(PlaceKitPropKnobs.FILE, problems)
	var scale: PlaceScaleGivers = PlaceScaleGivers.read_file(PlaceScaleGivers.FILE, problems)
	for line: String in problems:
		builder.add_problem("wood_proving: %s" % line)
	if not problems.is_empty():
		return
	var ground: PlaceCoverGround = PlaceCoverGround.new(builder.triangles())
	var fence: PlaceFence = PlaceFence.new(knobs, scale, budgets)
	for line_name: StringName in layout.line_names():
		var meta: Dictionary = layout.line_meta(line_name)
		if not meta.has(FENCE):
			continue
		if str(meta[FENCE]) != FENCE_FORM:
			builder.add_problem("wood_proving: line '%s': fence '%s' is not '%s'" % [line_name, meta[FENCE], FENCE_FORM])
			continue
		var laid: PlaceFence.Laid = fence.fence(builder, line_name, layout.line(line_name), float(meta.get(BROKEN, 0.0)), ground)
		if laid != null:
			fences[line_name] = laid
	var stone: PlaceHeadstone = PlaceHeadstone.new(knobs, budgets)
	for row: PlaceLayout.MarkRow in layout.marks():
		if not row.meta.has(HEADSTONE):
			continue
		var frame: Transform3D = row.transform
		var spot: PlaceCoverGround.Spot = ground.spot(frame.origin.x, frame.origin.z)
		if not spot.found:
			builder.add_problem("wood_proving: headstone '%s' has no ground under it" % row.name)
			continue
		frame.origin.y = spot.y
		stone.build(builder, frame, {"style": row.meta[HEADSTONE]}, PlaceKitPiece.Detail.NEAR, row.name)
