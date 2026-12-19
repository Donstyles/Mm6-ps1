## `ruin_proving` (place pipeline story 048, lead ruling 8): a test place, never reached in play,
## with no lore. It exists so the kit's growth states are proved on real bake output: 32 by 26 m of
## flat ground in one cell; side by side along its north, one ashlar wall in each state (kept,
## yielding, swallowed), the swallowed one with an arch; and to its south a kept and a swallowed
## small house, each enterable by its door, the kept one with its window (story 092), the swallowed
## one windowless with a birch through its roof. Its
## look is judged only as evidence of the kit. It declares itself `test_only`, so the player-facing catalogue never offers it.
##
## Its walls are marks in `assets/places/ruin_proving/layout.tscn` with their settings as metadata:
## a mark with a `wall` setting (the wall's state) stands at the wall's start, its x axis along the
## wall, with `length`, `height` and `thick`, and `arch_at` with `arch_span` for an arched opening.
## A mark with a `house` setting (the house's state) stands at the middle of the house's ground,
## its z axis out of the house's front, with `size` and, for a tree through the roof, `tree`.
extends RefCounted

## The ground's shader (ADR-0002 Decision 5) and its name in the builder's lines.
const SHADER: StringName = &"spatial_env_baked"
const GROUND_NAME: StringName = &"ground"
## The meshed area, x and z, metres: 32 by 26 m in the middle of one 64 m cell.
const AREA: Rect2 = Rect2(16.0, 18.0, 32.0, 26.0)
## The base height the court lies at, metres.
const BASE: float = 0.0
## The open air's box past the area, below the walls' feet and above their tops.
const AIR_MARGIN: float = 2.0
const AIR_BELOW: float = 10.0
const AIR_ABOVE: float = 20.0
## The settings read.
const WALL: String = "wall"
const HOUSE: String = "house"
## How far over the highest ground under it a house is seated, metres; the ground is probed on a
## grid of `HOUSE_PROBES` a side reaching `HOUSE_REACH` each way from the house's middle.
const HOUSE_SEAT: float = 0.02
const HOUSE_PROBES: int = 9
const HOUSE_REACH: float = 3.0

## Each wall as built, by its mark's name, kept for tests; and the frame it stands in.
var walls: Dictionary[StringName, AshlarWall] = {}
var frames: Dictionary[StringName, Transform3D] = {}
## Each house as built, by its mark's name, kept for tests.
var houses: Dictionary[StringName, PlaceKitHouse] = {}


## Builds the place on `builder` from the marks in `layout`.
func build(builder: PlaceBuilder, layout: PlaceLayout) -> void:
	builder.test_only()
	var air: AABB = AABB(Vector3(AREA.position.x - AIR_MARGIN, BASE - AIR_BELOW, AREA.position.y - AIR_MARGIN),
			Vector3(AREA.size.x + 2.0 * AIR_MARGIN, AIR_BELOW + AIR_ABOVE, AREA.size.y + 2.0 * AIR_MARGIN))
	builder.room(&"outside", [air] as Array[AABB], Color(0, 0, 0, 0), true)
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	var bake: PlaceBakeKnobs = PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, problems)
	var wall_knobs: PlaceKitWallKnobs = PlaceKitWallKnobs.read_file(PlaceKitWallKnobs.FILE, &"kept", problems)
	var arch_knobs: PlaceKitArchKnobs = PlaceKitArchKnobs.read_file(PlaceKitArchKnobs.FILE, &"kept", problems)
	var weather: PlaceKitWeathering = PlaceKitWeathering.read_file(PlaceKitWeathering.FILE, problems)
	var house_knobs: PlaceKitHouseKnobs = PlaceKitHouseKnobs.read_file(PlaceKitHouseKnobs.FILE, problems)
	var shapes: Array[PlaceTerrainShape] = []
	if knobs != null:
		shapes = PlaceHeightField.shapes_from_layout(layout, knobs, builder.seed_for, problems)
	for line: String in problems:
		builder.add_problem("ruin_proving: %s" % line)
	if not problems.is_empty():
		return
	var field: PlaceHeightField = PlaceHeightField.new(shapes, knobs, BASE, builder.seed_for)
	builder.terrain(SHADER, GROUND_NAME, field, AREA, budgets, bake.cell_size, [] as Array[PackedVector2Array],
			layout.knob(&"sun_yaw"))
	builder.ground(&"stone")
	for row: PlaceLayout.MarkRow in layout.marks():
		if not row.meta.has(WALL):
			continue
		var frame: Transform3D = row.transform
		frame.origin.y = field.height(frame.origin.x, frame.origin.z)
		var params: Dictionary = {"length": float(row.meta.get("length", 0.0)), "height": float(row.meta.get("height", 0.0)),
				"thick": float(row.meta.get("thick", 0.0)), "state": str(row.meta[WALL])}
		if row.meta.has("arch_at"):
			params["opening"] = {"at": float(row.meta["arch_at"]), "span": float(row.meta.get("arch_span", 0.0))}
		var wall: AshlarWall = AshlarWall.new(wall_knobs, budgets, arch_knobs)
		wall.set_weathering(weather)
		if wall.build(builder, frame, params, PlaceKitPiece.Detail.NEAR, row.name) > 0:
			walls[row.name] = wall
			frames[row.name] = frame
	for row: PlaceLayout.MarkRow in layout.marks():
		if not row.meta.has(HOUSE):
			continue
		var at: Vector3 = row.transform.origin
		# The house is seated just over the highest ground under it, so no ground lies in its room.
		at.y = -INF
		for i: int in HOUSE_PROBES:
			for j: int in HOUSE_PROBES:
				at.y = maxf(at.y, field.height(at.x + HOUSE_REACH * (2.0 * i / (HOUSE_PROBES - 1) - 1.0),
						at.z + HOUSE_REACH * (2.0 * j / (HOUSE_PROBES - 1) - 1.0)))
		at.y += HOUSE_SEAT
		var house: PlaceKitHouse = PlaceKitHouse.new(house_knobs, budgets)
		house.set_weathering(weather)
		var front: Vector3 = row.transform.basis.z.normalized()
		# The kept house has its windows (story 092: a window is declared a window, so world measure
		# holds the door alone to a passage's size); the ruin stays windowless, as story 048 laid it.
		var params: Dictionary = {"size": str(row.meta.get("size", "")), "enterable": true, "roof": "slab",
				"state": str(row.meta[HOUSE]), "windowless": str(row.meta[HOUSE]) != String(PlaceKitPiece.KEPT)}
		if row.meta.has("tree"):
			params["tree"] = str(row.meta["tree"])
		if house.build(builder, Transform3D(Basis(Vector3.UP.cross(front), Vector3.UP, front), at), params,
				PlaceKitPiece.Detail.NEAR, row.name) > 0:
			houses[row.name] = house
