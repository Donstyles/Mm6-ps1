## The overdraw estimate as a bake step (place pipeline story 031 lead rulings 4 and 5): after the
## placement checks, with the cells' collision made and the marks set on the ground. It runs
## `PlaceOverdraw` from each eye over the builder's cards and fails the bake by each of its lines.
## A place with no card logs `overdraw: none`. A low ground cover item's cards are one layer to it
## (story 034 ruling 13: `PlaceGroundCover.card_layers`, by the cover knobs' `overdraw_layers`).
##
## **The eyes.** The place's benchmark route when it has one (`PlaceManifestWriter.BENCHMARK_PATH`):
## each point, facing the next (the last as the one before it). Otherwise the anchor mark `start`
## and every placement mark, facing as the mark does. Each eye stands `eye_height` above its point.
## **The figures.** The rays, the depth and the eye's height are `place_kit_budgets.json`'s; the
## picture's height in degrees is the default of Movement's own `movement.view_fov` row, read from
## the game's data, never typed here. **Solid hits** are rays against the cells' collision chunks
## in the bake's own space, back faces too.
##
## Its own file, as `PlaceTriggerStep` is: `PlaceBake.steps()` names this class.
class_name PlaceOverdrawStep
extends BakeStep

## Movement's options, whose `FOV_ROW` row gives the picture's height in degrees.
const VIEW_OPTIONS_FILE: String = "res://assets/data/movement/movement_options.json"
## The row's id (`ViewOptions.FOV_ID`).
const FOV_ROW: String = "movement.view_fov"
## The anchor mark an eye stands on when the place has no benchmark route.
const START_MARK: StringName = &"start"


## Returns `overdraw`.
func step_name() -> StringName:
	return &"overdraw"


## Reads the layout, the builder, the cells' collision and the snapped placements.
func inputs() -> Array[StringName]:
	return [&"layout", &"builder", &"collision", &"placements"] as Array[StringName]


## Estimates the overdraw.
func run(context: BakeContext) -> void:
	var layout: PlaceLayout = context.read(&"layout")
	var builder: PlaceBuilder = context.read(&"builder")
	var collision: PlaceCollisionBake = context.read(&"collision")
	var placements: Array[PlacementInfo] = []
	placements.assign(context.read(&"placements") if context.read(&"placements") != null else [])
	if layout == null or builder == null or collision == null:
		return
	var cards: Array[PackedVector3Array] = PlaceOverdraw.cards_of(builder.triangles())
	if cards.is_empty():
		context.report.note("overdraw: none")
		return
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	var cover: PlaceKitCoverKnobs = PlaceKitCoverKnobs.read_file(PlaceKitCoverKnobs.FILE, problems)
	var fov: float = read_fov(VIEW_OPTIONS_FILE, problems)
	var route: PackedVector3Array = PlaceMapPicture.read_route(PlaceManifestWriter.BENCHMARK_PATH, context.place_name, problems)
	for line: String in problems:
		context.report.fail(line)
	if budgets == null or cover == null or fov <= 0.0 or not problems.is_empty():
		return
	if not context.space.is_valid():
		context.report.fail("overdraw: no physics space for the bake's own rays")
		return
	var eyes: Array[PlaceOverdraw.Eye] = route_eyes(route, budgets.eye_height())
	var source: String = "the benchmark route"
	if eyes.is_empty():
		eyes = mark_eyes(layout, placements, budgets.eye_height())
		source = "the start and placement marks"
	if eyes.is_empty():
		context.report.fail("overdraw: %d cards and no eye to look from: no benchmark route, no '%s' mark and no placement" % [cards.size(), START_MARK])
		return
	collision.add_bodies(context.space)
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(context.space)
	var estimate: PlaceOverdraw = PlaceOverdraw.new()
	estimate.run(eyes, cards, fov, budgets.overdraw_rays(), budgets.overdraw_depth_max(), _solid.bind(state),
			PlaceGroundCover.card_layers(builder.triangles(), builder.plant_kinds(), cover))
	for line: String in estimate.lines:
		context.report.fail(line)
	for i: int in eyes.size():
		if estimate.deepest[i] > budgets.overdraw_depth_max():
			for line: String in PlaceGroundCover.overdraw_lines(builder.triangles(), builder.plant_names(), builder.plant_kinds(),
					budgets, eyes[i].name, eyes[i].pose, fov, estimate.deepest_ray[i], _solid.bind(state)):
				context.report.fail(line)
	collision.free_bodies()
	context.report.note("overdraw: %d cards from %d eyes (%s), %d by %d rays over %s degrees; deepest ray %d (overdraw_depth_max %d)"
			% [cards.size(), eyes.size(), source, budgets.overdraw_rays().x, budgets.overdraw_rays().y, fov, estimate.worst,
			budgets.overdraw_depth_max()])


## Returns the picture's height in degrees: the `default_number` of the `FOV_ROW` row of the
## options file at `path`. A fault is a line in `problems` and answers -1.
static func read_fov(path: String, problems: PackedStringArray) -> float:
	var json: JSON = JSON.new()
	if not FileAccess.file_exists(path) or json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		problems.append("overdraw: %s is missing or does not parse as an object" % path)
		return -1.0
	var rows: Variant = (json.data as Dictionary).get("rows")
	if rows is Array:
		for row: Variant in rows:
			if row is Dictionary and str((row as Dictionary).get("id", "")) == FOV_ROW:
				var value: Variant = (row as Dictionary).get("default_number")
				if (typeof(value) == TYPE_FLOAT or typeof(value) == TYPE_INT) and float(value) > 0.0 and float(value) < 180.0:
					return float(value)
	problems.append("overdraw: %s has no '%s' row with a default_number between 0 and 180" % [path, FOV_ROW])
	return -1.0


## Returns an eye `eye_height` above each point of `route`, facing the next point over the ground
## (the last as the one before it; a point with nowhere to face looks down -z).
static func route_eyes(route: PackedVector3Array, eye_height: float) -> Array[PlaceOverdraw.Eye]:
	var out: Array[PlaceOverdraw.Eye] = []
	var basis: Basis = Basis.IDENTITY
	for i: int in route.size():
		var ahead: Vector3 = route[mini(i + 1, route.size() - 1)] - route[maxi(mini(i, route.size() - 2), 0)]
		ahead.y = 0.0
		if ahead.length_squared() > 1e-8:
			basis = Basis.looking_at(ahead.normalized(), Vector3.UP)
		out.append(PlaceOverdraw.Eye.new("route point %d" % i, Transform3D(basis, route[i] + Vector3.UP * eye_height)))
	return out


## Returns an eye `eye_height` above the anchor mark `START_MARK` of `layout`, when it has one, and
## above each of `placements` (snapped), each facing as its mark does.
static func mark_eyes(layout: PlaceLayout, placements: Array[PlacementInfo], eye_height: float) -> Array[PlaceOverdraw.Eye]:
	var out: Array[PlaceOverdraw.Eye] = []
	for row: PlaceLayout.MarkRow in layout.marks():
		if row.role == PlaceMark.Role.ANCHOR and row.name == START_MARK:
			out.append(_eye("mark '%s'" % row.name, row.transform, eye_height))
	for i: int in placements.size():
		var label: String = placements[i].id if placements[i].id != "" else "#%d" % i
		out.append(_eye("placement '%s' (%s)" % [label, placements[i].kind], placements[i].transform, eye_height))
	return out


static func _eye(eye_name: String, at: Transform3D, eye_height: float) -> PlaceOverdraw.Eye:
	return PlaceOverdraw.Eye.new(eye_name, Transform3D(at.basis.orthonormalized(), at.origin + Vector3.UP * eye_height))


# The distance from `from` of the first collision chunk on the way to `to`, or INF.
static func _solid(from: Vector3, to: Vector3, state: PhysicsDirectSpaceState3D) -> float:
	if state == null or from.is_equal_approx(to):
		return INF
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, PlaceCollisionBake.LAYER_CHUNK)
	query.hit_back_faces = true
	var hit: Dictionary = state.intersect_ray(query)
	return INF if hit.is_empty() else from.distance_to(hit["position"])
