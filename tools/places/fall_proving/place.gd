## `fall_proving` (place pipeline story 030, lead ruling 8): a test place, never reached in play,
## with no lore. It exists so the kit's waterfall is proved on real bake output: 32 by 32 m in one
## cell, a rock cliff about 14 m high across it with a notch worn in its lip, a stream above
## running to the notch, a fall about 4 m wide dropping into a deep plunge pool about 10 m across
## that reaches in under the cliff, rocks at the lip and round the pool, and a few reeds in the
## pool's shallows. Its look is judged only as evidence of the kit. It declares itself `test_only`,
## so the player-facing catalogue never offers it.
##
## Its shapes are lines and marks in `assets/places/fall_proving/layout.tscn`, with their settings
## as metadata: terrain shapes (`shape`), rock masses (a mark with `rock` = `mass`, and `width`,
## `height`, `depth`, `facets`), reed beds (a mark with `cover`, and `width`, `length`, `density`)
## and the fall (a line with a `fall` setting, the fall's name, and `width`, with `bow` when the
## kit's is not wanted). The fall's line runs with the water, its last point on the lip; the script
## sets its first point at the stream's surface there and each later one at the ground's height or
## the point before's, whichever is lower, so the water never rises, and drops the fall to the
## surface of the pond `POOL`.
extends RefCounted

## The ground's shader (ADR-0002 Decision 5) and its name in the builder's lines.
const SHADER: StringName = &"spatial_env_baked"
const GROUND_NAME: StringName = &"ground"
## The water's shader and its name.
const WATER_SHADER: StringName = &"spatial_env_water"
const WATER_NAME: StringName = &"water"
## The meshed area, x and z, metres: 32 by 32 m in the middle of one 64 m cell.
const AREA: Rect2 = Rect2(16.0, 16.0, 32.0, 32.0)
## The base height every shape stands on, metres.
const BASE: float = 0.0
## The open air's box past the area, below the pool's bed and above the cliff's rocks.
const AIR_MARGIN: float = 2.0
const AIR_BELOW: float = 10.0
const AIR_ABOVE: float = 30.0
## The tile the rock masses are drawn with: the cliff's own rock.
const ROCK_TILE: String = "res://assets/art/world/tiles/ground_rock.png"
## The pond the fall drops into: its layout line's name.
const POOL: StringName = &"plunge"
## The settings read.
const ROCK: String = "rock"
const ROCK_MASS: String = "mass"
const COVER: String = "cover"
const FALL: String = "fall"
const FALL_PARAMS: Array[String] = ["bow", "rows", "mist"]
## How far over the ground the fall's water lies where no stream's surface is under its line, metres.
const WATER_OVER_GROUND: float = 0.05

## The field the script laid, kept for tests.
var field: PlaceHeightField = null
## The pool's surface height, metres, kept for tests.
var pool_surface: float = NAN
## Each fall's line as handed to the builder and its drop, by the fall's name, kept for tests.
var fall_lines: Dictionary[StringName, PackedVector3Array] = {}
var fall_drops: Dictionary[StringName, float] = {}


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
	var rock_knobs: PlaceRockKnobs = PlaceRockKnobs.read_file(PlaceRockKnobs.FILE, problems)
	var shapes: Array[PlaceTerrainShape] = []
	if knobs != null:
		shapes = PlaceHeightField.shapes_from_layout(layout, knobs, builder.seed_for, problems)
	for line: String in problems:
		builder.add_problem("fall_proving: %s" % line)
	if not problems.is_empty():
		return
	field = PlaceHeightField.new(shapes, knobs, BASE, builder.seed_for)
	builder.terrain(SHADER, GROUND_NAME, field, AREA, budgets, bake.cell_size, [] as Array[PackedVector2Array],
			layout.knob(&"sun_yaw"))
	builder.water(WATER_SHADER, WATER_NAME, field)
	for shape: PlaceTerrainShape in shapes:
		if shape.shape_name == POOL:
			pool_surface = shape.surface
	var rock: PlaceRock = PlaceRock.new(builder, rock_knobs, budgets)
	builder.tile(ROCK_TILE)
	for row: PlaceLayout.MarkRow in layout.marks():
		if str(row.meta.get(ROCK, "")) != ROCK_MASS:
			continue
		var at: Vector3 = row.transform.origin
		at.y = field.height(at.x, at.z)
		rock.rock_mass(row.name, at, Vector3(float(row.meta.get("width", 0.0)), float(row.meta.get("height", 0.0)),
				float(row.meta.get("depth", 0.0))), int(row.meta.get("facets", 0)))
	builder.tile("")
	for row: PlaceLayout.MarkRow in layout.marks():
		if not row.meta.has(COVER):
			continue
		var region: PackedVector2Array = PlaceCoverGround.rect(row.transform, float(row.meta.get("width", 0.0)),
				float(row.meta.get("length", 0.0)))
		PlacePlantSpec.plant(builder, row.transform, PlacePlantSpec.new(StringName(str(row.meta[COVER])), row.name,
				{"region": region, "density": row.meta.get("density")}))
	if is_nan(pool_surface):
		builder.add_problem("fall_proving: no pond '%s' for the fall to drop into" % POOL)
		return
	for line_name: StringName in layout.line_names():
		var meta: Dictionary = layout.line_meta(line_name)
		if not meta.has(FALL):
			continue
		var fall_name: StringName = StringName(str(meta[FALL]))
		var line: PackedVector3Array = _with_the_water(layout.line(line_name))
		var params: Dictionary = {}
		for key: String in FALL_PARAMS:
			if meta.has(key):
				params[key] = meta[key]
		var drop: float = line[line.size() - 1].y - pool_surface
		fall_lines[fall_name] = line
		fall_drops[fall_name] = drop
		builder.waterfall(fall_name, line, drop, float(meta.get("width", 0.0)), params)


# `points` set at the water's height: the first at the stream's surface there (a little over the
# ground where there is no stream), each later one at the ground's or the point before's,
# whichever is lower.
func _with_the_water(points: PackedVector3Array) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for i: int in points.size():
		var p: Vector3 = points[i]
		var ground: float = field.height(p.x, p.z) + WATER_OVER_GROUND
		if i == 0:
			var surface: float = field.water_depth(p.x, p.z, 0.0)
			p.y = surface if surface > -INF else ground
		else:
			p.y = minf(ground, out[i - 1].y)
		out.append(p)
	return out
