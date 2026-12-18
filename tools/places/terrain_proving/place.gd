## `terrain_proving` (place pipeline story 024, lead ruling 5): a test place, never reached in play,
## with no lore. It exists so the terrain mesh is proved on real bake output: a ridge across the
## place, a pass over it with graded approaches (earth underfoot), a short cliff leaning out, a crag
## of broken ledges, a dirt road across the ridge over the pass (story 025, lead ruling 6), a
## shelving pond and a river (story 027, lead ruling 5) with a wooden deck 0.5 m over the pond
## crossing its west edge line and a bridge 1.8 m over it crossing its east, and the rim closed by
## a cliff, so the outer-bound check passes. Rock masses and a cliff face with a trail along its
## ledge (story 028, lead ruling 7: the owner's reference is a rocky trail) stand west of the ridge.
## Story 038 adds four far layers east beyond the ridge, the far form of a ruined tower beyond the
## rim (the layout's `landmark` mark `ruin`), the far form of a keep beyond the rim 30 degrees or
## more of bearing from it, and an `overlook` mark on the ridge's crest that must see the tower.
## (Story 032's stand of trees grew here until story 033 moved it to `wood_proving`.)
## Story 040 asks three composition checks of it, warnings only: the road leading the eye to the
## ruin, the far layers paler with distance, and the crest's clear sight of the ruin.
## Its look is not judged. It declares itself `test_only`, so the player-facing catalogue never offers it.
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

## A layout mark or line is rock (story 028) when its `rock` setting is one of these: a mass (a mark
## with `width`, `height`, `depth` and `facets`) or a cliff (a line with `height` and `trail`, the
## name of the line its ledge's trail is drawn on, each trail point's y its height over the ground).
const ROCK_MASS: String = "mass"
const ROCK_CLIFF: String = "cliff"
## The eye the far layers are measured from (story 038 ruling 7): the arrival's place, at eye height.
const VISTA: Vector3 = Vector3(14.0, 2.0, 32.0)
## The far layers east beyond the ridge: name, profile, metres from `VISTA`, greatest height over it.
## The distances step the haze by 8 in 255 or more under `brown_fog`, and each layer tops out at a
## greater elevation than the nearer one (story 038 ruling 14).
const FAR_LAYERS: Array[Array] = [[&"east_ridge", &"ridge", 130.0, 20.0], [&"east_mesa", &"mesa", 190.0, 38.0],
		[&"east_broken", &"broken", 310.0, 72.0], [&"east_peaks", &"peaks", 620.0, 170.0]]
## The landmark at the layout's `landmark` mark (story 038 rulings 7 and 24): a ruined tower beyond
## the rim, its foot at the mark, between the mesa layer and the broken one. Only its far form is
## built, drawn with the far layers. Plan x by z metres, height to the
## roof walk, floors and crown.
const TOWER_PLAN: Vector2 = Vector2(10.05, 9.5)
const TOWER_HEIGHT: float = 18.0
const TOWER_FLOORS: int = 5
const TOWER_PROFILE: String = "broken"
## The second landmark, outside the rim: the far form of a keep past the mesa layer, its foot
## behind that layer's top line, 30 degrees or more of bearing from the ruin as the crest's overlook
## sees them (story 038 ruling 24). Where its ground's middle stands, its footprint, floors and crown.
const TWIN_NAME: StringName = &"far_keep"
const TWIN_AT: Vector3 = Vector3(255.0, 42.0, -10.0)
const TWIN_FOOTPRINT: Vector2 = Vector2(16.0, 14.0)
const TWIN_FLOORS: int = 4
const TWIN_PROFILE: String = "stepped"

## The composition checks the script asks for (story 040 ruling 6), each in its warning form so the
## place bakes whatever they say: the layout's road toward the ruin, the four far layers each paler
## than the nearer, and the crest's overlook in clear sight of the ruin.
const ROAD: StringName = &"track"
const RUIN: StringName = &"ruin"
const OVERLOOK: StringName = &"crest_overlook"


## The field the script laid, kept for tests.
var field: PlaceHeightField = null
## The cliffs laid, kept for tests: each name's line and trail as laid, on the ground.
var cliff_lines: Dictionary[StringName, PackedVector3Array] = {}
var cliff_trails: Dictionary[StringName, PackedVector3Array] = {}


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
	_rocks(builder, layout, budgets)
	for row: Array in FAR_LAYERS:
		builder.far_layer(row[0], row[1], row[2], row[3], {"from": VISTA, "toward": Vector3.RIGHT})
	_landmarks(builder, layout, budgets)
	var layer_names: Array[StringName] = []
	for row: Array in FAR_LAYERS:
		layer_names.append(row[0])
	builder.lead_path(ROAD, RUIN)
	builder.paler_layers(layer_names)
	builder.clear_overlook(OVERLOOK, RUIN)


# Declares the tower at each `landmark` mark of the layout, its foot at the mark, and the far keep
# (story 038 rulings 4, 7 and 24), each as its far form beyond the rim.
func _landmarks(builder: PlaceBuilder, layout: PlaceLayout, budgets: PlaceKitBudgets) -> void:
	var problems: PackedStringArray = PackedStringArray()
	var house: PlaceKitHouseKnobs = PlaceKitHouseKnobs.read_file(PlaceKitHouseKnobs.FILE, problems)
	var towers: PlaceKitTowerKnobs = PlaceKitTowerKnobs.read_file(PlaceKitTowerKnobs.FILE, problems)
	var stairs: PlaceKitStairKnobs = PlaceKitStairKnobs.read_file(PlaceKitStairKnobs.FILE, problems)
	for line: String in problems:
		builder.add_problem("terrain_proving: %s" % line)
	if not problems.is_empty():
		return
	for row: PlaceLayout.MarkRow in layout.marks():
		if row.kind != PlaceKitLandmark.LANDMARK_KIND:
			continue
		var at: Vector3 = row.transform.origin
		var piece: StringName = StringName(str(row.settings.get(PlaceKitLandmark.PIECE_KEY, row.name)))
		PlaceKitTower.new(house, towers, stairs, budgets).build(builder, Transform3D(Basis.IDENTITY, at), {"plan": TOWER_PLAN,
				"height": TOWER_HEIGHT, "floors": TOWER_FLOORS, "profile": TOWER_PROFILE}, PlaceKitPiece.Detail.FAR, piece)
		builder.landmark(row.name, piece)
	PlaceKitKeep.new(house, towers, stairs, budgets).build(builder, Transform3D(Basis.IDENTITY, TWIN_AT),
			{"footprint": TWIN_FOOTPRINT, "floors": TWIN_FLOORS, "profile": TWIN_PROFILE}, PlaceKitPiece.Detail.FAR, TWIN_NAME)
	builder.landmark(TWIN_NAME, TWIN_NAME)


# Lays the layout's rock masses and cliffs (story 028) on the field.
func _rocks(builder: PlaceBuilder, layout: PlaceLayout, budgets: PlaceKitBudgets) -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceRockKnobs = PlaceRockKnobs.read_file(PlaceRockKnobs.FILE, problems)
	for line: String in problems:
		builder.add_problem("terrain_proving: %s" % line)
	if knobs == null:
		return
	var rock: PlaceRock = PlaceRock.new(builder, knobs, budgets)
	for row: PlaceLayout.MarkRow in layout.marks():
		if str(row.meta.get("rock", "")) != ROCK_MASS:
			continue
		var at: Vector3 = row.transform.origin
		at.y = field.height(at.x, at.z)
		rock.rock_mass(row.name, at, Vector3(float(row.meta.get("width", 0.0)), float(row.meta.get("height", 0.0)),
				float(row.meta.get("depth", 0.0))), int(row.meta.get("facets", 0)))
	for line_name: StringName in layout.line_names():
		var meta: Dictionary = layout.line_meta(line_name)
		if str(meta.get("rock", "")) != ROCK_CLIFF:
			continue
		var line: PackedVector3Array = _on_ground(layout.line(line_name), false)
		var trail: PackedVector3Array = PackedVector3Array()
		if meta.has("trail"):
			trail = _on_ground(layout.line(StringName(str(meta["trail"]))), true)
		cliff_lines[line_name] = line
		cliff_trails[line_name] = trail
		rock.cliff_face(line_name, line, float(meta.get("height", 0.0)), trail)


# `points` set on the field's ground, each raised by its own y when `over`.
func _on_ground(points: PackedVector3Array, over: bool) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for p: Vector3 in points:
		out.append(Vector3(p.x, field.height(p.x, p.z) + (p.y if over else 0.0), p.z))
	return out
