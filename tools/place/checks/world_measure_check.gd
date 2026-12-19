## The world's measure, checked on a built place (party-movement-and-camera.md rule 25 and AC-27;
## ADR-0001 Decision 15; ADR-0010 Decision 7; party movement story 016). It lists every break of
## what the party's body asks of the world, one line a break, each naming the cell, the position
## and the rule broken. The bake step `PlaceWorldMeasureStep` (`world_measure_step.gd`) adds the
## lines to the bake's report and, while `fail_bake` is true in its knobs, fails the bake on any
## (AC-27: "the list is empty").
##
## **The figures.** `body_radius`, `body_height`, `step_height` and `max_slope` are Movement's own
## knobs, read from `assets/data/movement/movement_tuning.json` (the bake reads the numbers only;
## Movement's schema checks them at Boot). The rest are in `tools/place/data/place_measure_knobs.json`:
## `passage_width` and `passage_height` (1.0 by 2.0 m), `platform_body_widths` (a ridden platform
## holds this many body widths, `2 x body_radius` each: 1.6 m), `gap_width` and `gap_width_mover`
## (3.5 and 4.5 m), `riser_top` (0.8 m, two step heights: a rise above it reads as a wall or a
## parapet, not a step; the gate court's walkway meets its wall ends and parapet 0.93 to 1.27 m
## below their tops, story 016's lead ruling 6), `riser_hold_widths` (a riser's top must hold this
## many body widths: a parapet's 0.5 m top is no riser), `sample_step` (the standing grid) and
## `fail_bake`. No figure is typed here.
##
## **Where the party can go.** Ground is sampled on a `sample_step` grid over every walkable
## collision face (Decision 6: normal y above 0.5). A sample is standing ground when its face is
## no steeper than `max_slope`, its kind is not `cannot_stand`, it is not sealed inside a solid,
## and the body (a cylinder of `body_radius`, from `step_height` over the ground to `body_height`)
## fits there against the cells' collision. Parts are left out: they move, and a shut door opens.
## From each arrival point the party reaches a neighbouring sample no more than `step_height`
## higher, and any lower sample within two body radii past an edge (a fall).
## Known limit (story 016, lead ruling 3): as parts are left out, ground the party reaches only by
## riding a part is not reached here, and may be listed as a riser.
##
## **What it lists**, in this order, each group sorted by its text:
## - **Passages.** Until the layout's marks say which passages are the party's (place pipeline story
##   019), every opening between rooms: the clear width at three heights and the clear height
##   above the ground under its middle, in its own plane, against `passage_width` by `passage_height`.
##   An opening declared a window (`PlaceBuilder.OPENING_WINDOW`, place pipeline story 092) is no
##   passage and is not measured; a door, an arch or a gate is, whatever stands beside it.
## - **Risers.** Standing ground the party does not reach, higher than ground it does reach by
##   more than `step_height` and at most `riser_top`, within two body radii and one sample step
##   across, the way between clear, where that ground holds a disc `riser_hold_widths` body widths
##   across: one line a region of such ground, with its least rise.
## - **Slopes.** Faces walkable by Decision 6 but steeper than `max_slope` that touch reached
##   ground (within one sample step across and `step_height` up or down): one line a builder call.
##   A face of the terrain's `ROCK_KIND` is left out: steep terrain rock is a wall on purpose, and
##   Movement slides the party off it (place pipeline story 024, lead ruling 9).
## - **Ridden platforms.** A part whose walkable top holds the body's disc (`2 x body_radius`) is
##   ridden; it must hold `platform_body_widths` body widths (`PlaceRule25Report.largest_disc`).
## - **Gaps.** Story 013c's gap candidates (`PlaceRule25Report.gaps`), with `step_height` for
##   ground across and `gap_width`, or `gap_width_mover` where a part is a side; no gap is marked.
##   Two gaps are left out (place pipeline story 024, lead ruling 9): one whose two edges' faces
##   are both of the terrain's `ROCK_KIND`, and one whose first face below its middle (its
##   `below_face`) is of `ROCK_KIND` and too steep to walk. A gap is listed only where the party
##   can be at it (place pipeline story 026, lead rulings 9 and 12): the side its search starts
##   from (its near edge) is reached ground, a reached sample within one `sample_step` across and
##   `step_height` up or down of that edge, the way from it to the edge clear (across just over
##   the higher of the two, then down to the edge). Standing ground no arrival reaches, such as two
##   broken wall tops at a corner, is no such side. The candidates are sought from both sides
##   (`both_ways`), so a gap between reached ground and a ledge or an unreached top is found from
##   the reached side, and one line is kept a pair of sides and width. The beds and tops of kit
##   stones in their joint slots are no such side. Any other gap is listed, a kit gap among them.
##   Known limit (story 016, lead ruling 3, as for risers): ground reached only by riding a part
##   is not reached here, so a gap beside it alone is not listed.
## - **Arrivals.** An arrival point whose ground below is a part, no ground, a `cannot_stand` or
##   `wade` kind, steeper than `max_slope`, or with no room for the body.
## - **Faces with no ground kind.** Every walkable face of the cells or of a part: one line a call.
## - **The fall-out height** must be below every walkable face (Movement rule 17; TR-movement-022).
##
## Example:
## [codeblock]
## var figures := PlaceWorldMeasureCheck.read_figures(PlaceWorldMeasureCheck.MOVEMENT_FILE,
##         PlaceWorldMeasureCheck.KNOBS_FILE, problems)
## var check := PlaceWorldMeasureCheck.new(figures)
## check.run(builder, collision, placements, 64.0, space, [&"deep_water"], [&"wade"], -5.0)
## [/codeblock]
class_name PlaceWorldMeasureCheck
extends RefCounted

## The check's own figures.
const KNOBS_FILE: String = "res://tools/place/data/place_measure_knobs.json"
## Movement's tuning, which holds the body's figures.
const MOVEMENT_FILE: String = "res://assets/data/movement/movement_tuning.json"
## The ground kinds the step reads `cannot_stand` and `wade` from. The check's own copy of
## `PlaceBake.GROUND_KINDS_PATH` (a test holds them equal): naming the bake here would make a
## class-name loop with `PlaceBake.steps()`, which names this check (story 084).
const GROUND_KINDS_PATH: String = "res://assets/data/world/world_ground_kinds.json"
## The schema number the knobs file must carry.
const SCHEMA: int = 1
## The body figures read from Movement's knobs.
const BODY_FIELDS: Array[String] = ["body_radius", "body_height", "step_height", "max_slope"]
## The figures read from the check's knobs.
const KNOB_FIELDS: Array[String] = ["passage_width", "passage_height", "platform_body_widths", "gap_width",
		"gap_width_mover", "riser_top", "riser_hold_widths", "sample_step"]
## The knobs given in body widths (`2 x body_radius` each), turned into metres.
const WIDTH_FIELDS: Array[String] = ["platform_body_widths", "riser_hold_widths"]
## Decision 6's walkable ground: normal y above this.
const WALKABLE_Y: float = PlaceRule25Report.WALKABLE_Y
## A figure exactly at its limit passes: measures are compared with this slack.
const SLACK: float = 1e-3
## How far over `step_height` the standing cylinder starts.
const LIFT: float = 0.01
## A grid point this far outside a face's barycentric range is still on it (an edge's point).
const ON_EDGE: float = 1e-6
## Two samples of one grid column this near in height are one.
const SAME_LEVEL: float = 0.05
## How far over a riser's top the way across it is tested, in metres.
const OVER_TOP: float = 0.05
## An arrival's ground is sought from this far above it to this far below it; its body stands
## `ARRIVAL_LIFT` over that ground.
const ARRIVAL_ABOVE: float = 0.5
const ARRIVAL_BELOW: float = 1.0
const ARRIVAL_LIFT: float = 0.05
## The heights, over the ground, at which a passage's width is measured, as shares between
## `step_height` (above a kerb the body steps over) and `passage_height`.
const WIDTH_SHARES: Array[float] = [0.0, 0.5, 1.0]
## How far inside those ends the lowest and highest width rays run, in metres.
const WIDTH_INSET: float = 0.05
## The start of each line.
const PREFIX: String = "world measure"
## The terrain's steep ground: a face of this kind is no slope break, and a gap between two such
## faces is no gap break (place pipeline story 024, lead ruling 9).
const ROCK_KIND: StringName = PlaceTerrainMesh.ROCK


## The figures the check measures against.
class Figures:
	extends RefCounted

	## Movement's knobs (GDD Tuning Knobs).
	var body_radius: float = 0.0
	var body_height: float = 0.0
	var step_height: float = 0.0
	var max_slope: float = 0.0
	## Rule 25's figures (`place_measure_knobs.json`).
	var passage_width: float = 0.0
	var passage_height: float = 0.0
	## `platform_body_widths x 2 x body_radius`.
	var platform_width: float = 0.0
	var gap_width: float = 0.0
	var gap_width_mover: float = 0.0
	var riser_top: float = 0.0
	## `riser_hold_widths x 2 x body_radius`: the disc a riser's top must hold to count.
	var riser_hold: float = 0.0
	var sample_step: float = 0.0
	## True when a break fails the bake; false makes each a warning.
	var fail_bake: bool = true

	## Returns the figures as the report's summary quotes them.
	func text() -> String:
		return ("body_radius %s m, body_height %s m, step_height %s m, max_slope %s degrees; passages %s by %s m, "
				+ "platforms %s m, gaps %s m (%s m from a mover), risers to %s m with tops holding %s m, samples every %s m") % [
				body_radius, body_height, step_height, max_slope, passage_width, passage_height, platform_width,
				gap_width, gap_width_mover, riser_top, riser_hold, sample_step]


## The breaks, one line each, in the fixed order.
var findings: PackedStringArray = PackedStringArray()
## Lines for the report that are not breaks (what was measured).
var notes: PackedStringArray = PackedStringArray()

var _figures: Figures = null
var _cell_size: float = 0.0
# The standing grid: each sample's point, face (builder triangle index), whether it is standing
# ground, whether its face is steeper than `max_slope`, and whether the party reaches it.
var _points: PackedVector3Array = PackedVector3Array()
var _faces: PackedInt32Array = PackedInt32Array()
var _stand: PackedByteArray = PackedByteArray()
var _steep: PackedByteArray = PackedByteArray()
var _reached: PackedByteArray = PackedByteArray()
var _columns: Dictionary[Vector2i, PackedInt32Array] = {}


## Takes the figures to measure against.
func _init(figures: Figures) -> void:
	_figures = figures


## Reads Movement's knobs at `movement_path` and the check's at `knobs_path`; each fault is a line
## in `problems`, and the answer is null when there was any.
static func read_figures(movement_path: String, knobs_path: String, problems: PackedStringArray) -> Figures:
	var movement: Variant = _read_json(movement_path, problems)
	var knobs: Variant = _read_json(knobs_path, problems)
	if movement == null or knobs == null:
		return null
	var body: Variant = (movement as Dictionary).get("knobs")
	if not body is Dictionary:
		problems.append("world measure: %s has no 'knobs' object" % movement_path)
		return null
	return figures_of(body, knobs, problems)


## Builds the figures from Movement's knobs `body` (the `knobs` object of
## `movement_tuning.json`) and the check's file `top`; each missing, non-number or non-positive
## figure is a line in `problems`, and the answer is null when there was any.
static func figures_of(body: Dictionary, top: Dictionary, problems: PackedStringArray) -> Figures:
	var before: int = problems.size()
	var figures: Figures = Figures.new()
	for field: String in BODY_FIELDS:
		figures.set(field, _positive(body, field, "Movement's knobs", problems))
	if top.get("schema") != float(SCHEMA) and top.get("schema") != SCHEMA:
		problems.append("world measure: place_measure_knobs is not schema %d" % SCHEMA)
	var knobs: Variant = top.get("knobs")
	if not knobs is Dictionary:
		problems.append("world measure: place_measure_knobs has no 'knobs' object")
		knobs = {}
	for field: String in KNOB_FIELDS:
		if not WIDTH_FIELDS.has(field):
			figures.set(field, _positive(knobs, field, "place_measure_knobs", problems))
	for key: Variant in (knobs as Dictionary):
		if not KNOB_FIELDS.has(str(key)):
			problems.append("world measure: place_measure_knobs: '%s' is not a knob" % key)
	figures.platform_width = _positive(knobs, "platform_body_widths", "place_measure_knobs", problems) \
			* 2.0 * figures.body_radius
	figures.riser_hold = _positive(knobs, "riser_hold_widths", "place_measure_knobs", problems) \
			* 2.0 * figures.body_radius
	if typeof(top.get("fail_bake")) != TYPE_BOOL:
		problems.append("world measure: place_measure_knobs: 'fail_bake' is missing or not true or false")
	else:
		figures.fail_bake = top["fail_bake"]
	return figures if problems.size() == before else null


## Returns the ids of the ground kinds at `path` (`world_ground_kinds.json`) whose `field`
## (`cannot_stand` or `wade`) is true; a fault is a line in `problems`.
static func kinds_with(path: String, field: String, problems: PackedStringArray) -> Array[StringName]:
	var out: Array[StringName] = []
	var top: Variant = _read_json(path, problems)
	if top == null:
		return out
	var rows: Variant = (top as Dictionary).get("rows")
	if not rows is Array:
		problems.append("world measure: %s has no 'rows' list" % path)
		return out
	for row: Variant in rows:
		if row is Dictionary and typeof((row as Dictionary).get("id")) == TYPE_STRING \
				and (row as Dictionary).get(field) == true:
			out.append(StringName((row as Dictionary)["id"]))
	return out


## Measures the place `builder` built, with `collision`'s bodies already in `space`, its snapped
## `placements` (the arrivals), cells of `cell_size`, the kinds no body may stand on
## (`cannot_stand`) and the wading kinds (`wade`, refused under an arrival), and the manifest's
## `fall_out_height`. Fills `findings` and `notes`; call it once.
func run(builder: PlaceBuilder, collision: PlaceCollisionBake, placements: Array[PlacementInfo], cell_size: float,
		space: RID, cannot_stand: Array[StringName], wade: Array[StringName], fall_out_height: float) -> void:
	_cell_size = cell_size
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(space) if space.is_valid() else null
	if state == null:
		findings.append("%s: no physics space; nothing was measured" % PREFIX)
		return
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mask: int = PlaceCollisionBake.LAYER_CHUNK | PlaceCollisionBake.LAYER_BODY_ONLY
	var rule25: PlaceRule25Report = PlaceRule25Report.new(null)
	_sample(triangles)
	_standing(triangles, rule25, state, mask, cannot_stand)
	var seeds: int = _reach(placements, state, mask)
	var standing: int = 0
	var reached: int = 0
	for i: int in _points.size():
		standing += _stand[i]
		reached += _reached[i]
	notes.append("%s: %s" % [PREFIX, _figures.text()])
	notes.append("%s: %d ground samples, %d standing, %d reached from %d arrival points"
			% [PREFIX, _points.size(), standing, reached, seeds])
	var groups: Array[PackedStringArray] = [
		_passages(builder, state, mask),
		_risers(state, mask),
		_slopes(triangles),
		_platforms(triangles, builder.parts()),
		_gaps(triangles, collision, rule25, state, mask),
		_arrivals(placements, collision, state, cannot_stand + wade),
		_no_kind(triangles),
		_fall_out(triangles, fall_out_height),
	]
	for group: PackedStringArray in groups:
		var sorted: Array[String] = []
		sorted.assign(Array(group))
		sorted.sort()
		findings.append_array(PackedStringArray(sorted))


# --- the standing grid ---------------------------------------------------------------------------

# Samples every walkable collision face on the grid, one sample a column and level.
func _sample(triangles: Array[BuilderTriangle]) -> void:
	var step: float = _figures.sample_step
	var half: float = step * 0.5
	for t: int in triangles.size():
		var tri: BuilderTriangle = triangles[t]
		if not PlaceCollisionBake.collides(tri):
			continue
		var n: Vector3 = tri.facing()
		if n.y <= WALKABLE_Y:
			continue
		var steep: bool = n.y < cos(deg_to_rad(_figures.max_slope)) - 1e-6
		var a: Vector2 = Vector2(tri.a.x, tri.a.z)
		var b: Vector2 = Vector2(tri.b.x, tri.b.z)
		var c: Vector2 = Vector2(tri.c.x, tri.c.z)
		var x: float = floorf(minf(a.x, minf(b.x, c.x)) / step) * step + half
		var x_end: float = maxf(a.x, maxf(b.x, c.x))
		while x < x_end:
			var z: float = floorf(minf(a.y, minf(b.y, c.y)) / step) * step + half
			var z_end: float = maxf(a.y, maxf(b.y, c.y))
			while z < z_end:
				# A point on an edge (a quad's diagonal) belongs to both triangles; `_add` keeps one.
				var w: Vector3 = PlaceRule25Report.bary(Vector2(x, z), a, b, c)
				if w.x >= -ON_EDGE and w.y >= -ON_EDGE and w.z >= -ON_EDGE:
					_add(tri.a * w.x + tri.b * w.y + tri.c * w.z, t, steep)
				z += step
			x += step


func _add(point: Vector3, face: int, steep: bool) -> void:
	var key: Vector2i = _column(point)
	if not _columns.has(key):
		_columns[key] = PackedInt32Array()
	for j: int in _columns[key]:
		if absf(_points[j].y - point.y) < SAME_LEVEL:
			return
	_columns[key].append(_points.size())
	_points.append(point)
	_faces.append(face)
	_steep.append(1 if steep else 0)


func _column(point: Vector3) -> Vector2i:
	return Vector2i(floori(point.x / _figures.sample_step), floori(point.z / _figures.sample_step))


# Marks each sample that is standing ground: not steep, not a `cannot_stand` kind, not sealed in
# a solid, and the body fits over it.
func _standing(triangles: Array[BuilderTriangle], rule25: PlaceRule25Report, state: PhysicsDirectSpaceState3D,
		mask: int, cannot_stand: Array[StringName]) -> void:
	var cylinder: CylinderShape3D = CylinderShape3D.new()
	cylinder.radius = _figures.body_radius
	cylinder.height = _figures.body_height - _figures.step_height - LIFT
	var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	query.shape = cylinder
	query.collision_mask = mask
	var rise: float = _figures.step_height + LIFT + cylinder.height * 0.5
	_stand.resize(_points.size())
	for i: int in _points.size():
		_stand[i] = 0
		if _steep[i] == 1 or cannot_stand.has(triangles[_faces[i]].ground_kind):
			continue
		if rule25.under_solid(triangles, _points[i]):
			continue
		query.transform = Transform3D(Basis.IDENTITY, _points[i] + Vector3.UP * rise)
		if state.intersect_shape(query, 1).is_empty():
			_stand[i] = 1


# Floods the reached samples from the arrival points; returns how many arrivals found ground.
func _reach(placements: Array[PlacementInfo], state: PhysicsDirectSpaceState3D, mask: int) -> int:
	_reached.resize(_points.size())
	_reached.fill(0)
	var open: PackedInt32Array = PackedInt32Array()
	var seeds: int = 0
	var around: int = ceili(_figures.body_radius / _figures.sample_step)
	for placement: PlacementInfo in placements:
		if not placement.arrival:
			continue
		var at: Vector3 = placement.transform.origin
		var best: int = -1
		var least: float = INF
		for j: int in _near(_column(at), around):
			var d: float = Vector2(_points[j].x - at.x, _points[j].z - at.z).length()
			if _stand[j] == 1 and absf(_points[j].y - at.y) <= _figures.step_height + SLACK and d < least:
				least = d
				best = j
		if best >= 0:
			seeds += 1
			if _reached[best] == 0:
				_reached[best] = 1
				open.append(best)
	var fall: float = 2.0 * _figures.body_radius + _figures.sample_step
	var fall_cells: int = ceili(fall / _figures.sample_step)
	var head: int = 0
	while head < open.size():
		var i: int = open[head]
		head += 1
		var linked: PackedInt32Array = _level_links(i)
		var next: PackedInt32Array = linked.duplicate()
		if _edge(i, linked):
			for j: int in _near(_column(_points[i]), fall_cells):
				if _stand[j] == 1 and _reached[j] == 0 and _points[j].y < _points[i].y - _figures.step_height \
						and _plan(i, j) <= fall and _clear_across(state, _points[i], _points[j],
						_points[i].y + _figures.step_height + OVER_TOP, mask):
					next.append(j)
		for j: int in next:
			if _reached[j] == 0:
				_reached[j] = 1
				open.append(j)
	return seeds


# The standing samples in the 8 columns round sample `i` (and its own) no more than `step_height`
# above or below it.
func _level_links(i: int) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for j: int in _near(_column(_points[i]), 1):
		if j != i and _stand[j] == 1 and absf(_points[j].y - _points[i].y) <= _figures.step_height + SLACK:
			out.append(j)
	return out


# True when fewer than the 8 columns round sample `i` hold a sample `linked` to it: it is at an
# edge, a wall or a drop.
func _edge(i: int, linked: PackedInt32Array) -> bool:
	var key: Vector2i = _column(_points[i])
	var seen: Dictionary[Vector2i, bool] = {}
	for j: int in linked:
		var other: Vector2i = _column(_points[j])
		if other != key:
			seen[other] = true
	return seen.size() < 8


# Every sample in the columns within `cells` columns of `key`, nearest rows first.
func _near(key: Vector2i, cells: int) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for dx: int in range(-cells, cells + 1):
		for dz: int in range(-cells, cells + 1):
			var other: Vector2i = key + Vector2i(dx, dz)
			if _columns.has(other):
				out.append_array(_columns[other])
	return out


func _plan(i: int, j: int) -> float:
	return Vector2(_points[i].x - _points[j].x, _points[i].z - _points[j].z).length()


# True when nothing stands between `from` and `to` across, at height `y`.
static func _clear_across(state: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, y: float, mask: int) -> bool:
	var a: Vector3 = Vector3(from.x, y, from.z)
	var b: Vector3 = Vector3(to.x, y, to.z)
	return _cast(state, a, (b - a).normalized(), a.distance_to(b), mask) >= a.distance_to(b) - 1e-4


# --- what it lists -------------------------------------------------------------------------------

func _passages(builder: PlaceBuilder, state: PhysicsDirectSpaceState3D, mask: int) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var openings: Array[OpeningInfo] = builder.openings()
	var rooms: Array[RoomInfo] = builder.rooms()
	for o: int in openings.size():
		var opening: OpeningInfo = openings[o]
		if builder.opening_kind(o) == PlaceBuilder.OPENING_WINDOW:
			continue
		var up_u: bool = absf(opening.axis_u.y) >= absf(opening.axis_v.y)
		var half_up: float = opening.half_u if up_u else opening.half_v
		var across: Vector3 = opening.axis_v if up_u else opening.axis_u
		across = Vector3(across.x, 0.0, across.z).normalized()
		var bottom: float = opening.centre.y - half_up
		var hit: float = _cast(state, opening.centre, Vector3.DOWN, half_up + ARRIVAL_BELOW, mask)
		var ground: Vector3 = Vector3(opening.centre.x, opening.centre.y - hit, opening.centre.z) \
				if hit < half_up + ARRIVAL_BELOW else Vector3(opening.centre.x, bottom, opening.centre.z)
		var reach_up: float = _figures.passage_height * 2.0
		var height: float = _cast(state, ground + Vector3.UP * 0.01, Vector3.UP, reach_up, mask) + 0.01
		var width: float = INF
		var low: float = _figures.step_height + WIDTH_INSET
		var high: float = _figures.passage_height - WIDTH_INSET
		for share: float in WIDTH_SHARES:
			var from: Vector3 = ground + Vector3.UP * lerpf(low, high, share)
			width = minf(width, _cast(state, from, across, _figures.passage_width, mask)
					+ _cast(state, from, -across, _figures.passage_width, mask))
		if width >= _figures.passage_width - SLACK and height >= _figures.passage_height - SLACK:
			continue
		var names: Array[String] = [String(rooms[opening.room_a].name) if opening.room_a < rooms.size() else "?",
				String(rooms[opening.room_b].name) if opening.room_b < rooms.size() else "?"]
		out.append(_line(ground, "passage %.2f m wide by %.2f m high, under %s by %s m: the opening between '%s' and '%s'"
				% [minf(width, _figures.passage_width * 2.0), minf(height, reach_up), _figures.passage_width,
				_figures.passage_height, names[0], names[1]]))
	return out


# One line a region of standing ground the party does not reach that rises over reached ground by
# more than `step_height` and at most `riser_top`, at the least such rise. Each pair is sought from
# a reached sample at an edge to an unreached sample within two body radii and a sample step
# across, the way between clear, where the top holds the disc `riser_hold` (a parapet or a wall's
# thin top is no riser: nobody is meant to stand on it).
func _risers(state: PhysicsDirectSpaceState3D, mask: int) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var region: PackedInt32Array = PackedInt32Array()
	region.resize(_points.size())
	region.fill(-1)
	var holds: PackedByteArray = PackedByteArray()
	holds.resize(_points.size())
	holds.fill(0)
	var least: Dictionary[int, float] = {}
	var where: Dictionary[int, Vector3] = {}
	var reach: float = 2.0 * _figures.body_radius + _figures.sample_step
	var cells: int = ceili(reach / _figures.sample_step)
	var regions: int = 0
	for r: int in _points.size():
		if _reached[r] == 0 or not _edge(r, _level_links(r)):
			continue
		for u: int in _near(_column(_points[r]), cells):
			if _stand[u] == 0 or _reached[u] == 1:
				continue
			var rise: float = _points[u].y - _points[r].y
			if rise <= _figures.step_height + SLACK or rise > _figures.riser_top + SLACK or _plan(u, r) > reach:
				continue
			if holds[u] == 0:
				holds[u] = 2 if _holds_disc(u) else 1
			if holds[u] == 1:
				continue
			if not _clear_across(state, _points[r], _points[u], _points[u].y + OVER_TOP, mask):
				continue
			if region[u] < 0:
				_fill_region(u, regions, region)
				regions += 1
			var k: int = region[u]
			if not least.has(k) or rise < least[k] - 1e-6:
				least[k] = rise
				where[k] = _points[u]
	for k: int in least:
		out.append(_line(where[k], "riser %.2f m, over step_height %s m: ground the party does not reach"
				% [least[k], _figures.step_height]))
	return out


# True when every grid column whose middle lies within half of `riser_hold` of sample `i` holds
# standing ground no more than `step_height` above or below it: its ground holds the disc.
func _holds_disc(i: int) -> bool:
	var radius: float = _figures.riser_hold * 0.5
	var cells: int = floori(radius / _figures.sample_step + SLACK)
	var key: Vector2i = _column(_points[i])
	for dx: int in range(-cells, cells + 1):
		for dz: int in range(-cells, cells + 1):
			if Vector2(dx, dz).length() * _figures.sample_step > radius + SLACK:
				continue
			var found: bool = false
			for j: int in _columns.get(key + Vector2i(dx, dz), PackedInt32Array()):
				found = found or (_stand[j] == 1 and absf(_points[j].y - _points[i].y) <= _figures.step_height + SLACK)
			if not found:
				return false
	return true


# Gives every unreached standing sample joined to `start` (no more than `step_height` up or down
# between neighbours) the region `k`.
func _fill_region(start: int, k: int, region: PackedInt32Array) -> void:
	var open: PackedInt32Array = PackedInt32Array([start])
	region[start] = k
	var head: int = 0
	while head < open.size():
		var i: int = open[head]
		head += 1
		for j: int in _level_links(i):
			if _reached[j] == 0 and region[j] < 0:
				region[j] = k
				open.append(j)


func _slopes(triangles: Array[BuilderTriangle]) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var steepest: Dictionary[String, float] = {}
	var where: Dictionary[String, Vector3] = {}
	for i: int in _points.size():
		if _steep[i] == 0 or triangles[_faces[i]].ground_kind == ROCK_KIND:
			continue
		var touches: bool = false
		for j: int in _near(_column(_points[i]), 1):
			touches = touches or (_reached[j] == 1 and absf(_points[j].y - _points[i].y) <= _figures.step_height + SLACK)
		if not touches:
			continue
		var tri: BuilderTriangle = triangles[_faces[i]]
		var angle: float = rad_to_deg(acos(clampf(tri.facing().y, -1.0, 1.0)))
		var label: String = tri.call_label()
		if not steepest.has(label) or angle > steepest[label]:
			steepest[label] = angle
			if not where.has(label):
				where[label] = _points[i]
	for label: String in steepest:
		out.append(_line(where[label], "walked slope %.1f degrees, over max_slope %s degrees: %s"
				% [steepest[label], _figures.max_slope, label]))
	return out


func _platforms(triangles: Array[BuilderTriangle], parts: Array[PlacePart]) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var body_width: float = 2.0 * _figures.body_radius
	for p: int in parts.size():
		var tops: Array[BuilderTriangle] = []
		for tri: BuilderTriangle in triangles:
			if tri.part == p and tri.solid and not tri.is_sprite() and tri.facing().y > WALKABLE_Y:
				tops.append(tri)
		if tops.is_empty():
			continue
		var widest: float = PlaceRule25Report.largest_disc(tops)
		if widest < body_width - SLACK or widest >= _figures.platform_width - SLACK:
			continue
		out.append(_line(tops[0].middle(), "ridden platform '%s' (%s) holds at most %.2f m, under %s m"
				% [parts[p].id, tops[0].call_label(), widest, _figures.platform_width]))
	return out


func _gaps(triangles: Array[BuilderTriangle], collision: PlaceCollisionBake, rule25: PlaceRule25Report,
		state: PhysicsDirectSpaceState3D, mask: int) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if collision.bodies.is_empty():
		return out
	var on_part: Dictionary[String, bool] = {}
	for tri: BuilderTriangle in triangles:
		if tri.part >= 0:
			on_part[tri.call_label()] = true
	var listed: Dictionary[String, bool] = {}
	for row: Dictionary in rule25.gaps(triangles, collision, state, mask, _figures.step_height, _figures.gap_width,
			_figures.gap_width_mover, true):
		var below: int = row["below_face"]
		var rock_edges: bool = triangles[int(row["near_face"])].ground_kind == ROCK_KIND \
				and triangles[int(row["far_face"])].ground_kind == ROCK_KIND
		if rock_edges or (below >= 0 and triangles[below].ground_kind == ROCK_KIND):
			continue
		var width: float = row["width"]
		var mover: bool = on_part.has(String(row["near"])) or on_part.has(String(row["far"]))
		if width >= (_figures.gap_width_mover if mover else _figures.gap_width) - SLACK:
			continue
		var near: Array = row["near_edge"]
		var far: Array = row["far_edge"]
		var pair: Array[String] = [String(row["near"]), String(row["far"])]
		pair.sort()
		var key: String = "%s|%s|%.2f" % [pair[0], pair[1], width]
		if listed.has(key) or not _reached_by(near[0], near[1], state, mask):
			continue
		listed[key] = true
		var limit: String = "%s m where a mover's edge is a side" % _figures.gap_width_mover if mover \
				else "gap_width %s m" % _figures.gap_width
		out.append(_line(row["at"], "gap %.2f m wide, under %s, nothing below: %s edge %s to %s edge %s"
				% [width, limit, row["near"], PlaceRule25Report.edge_text(near[0], near[1]), row["far"],
				PlaceRule25Report.edge_text(far[0], far[1])]))
	return out


# Whether the party can be at the gap's near side, whose edge runs from `a` to `b` (story 026, lead
# rulings 9 and 12): a reached sample lies within one `sample_step` of the edge across, seen from
# above, no more than `step_height` above or below the edge's height there, and the way from it
# to the edge is clear: across `OVER_TOP` over the higher of the two, then straight down to
# `OVER_TOP` over the edge. A stone's top in a joint slot, roofed by the stone over it, is no such
# side though a wall top stands just above it; nor is standing ground nothing reaches.
func _reached_by(a: Vector3, b: Vector3, state: PhysicsDirectSpaceState3D, mask: int) -> bool:
	var across: float = _figures.sample_step + SLACK
	var lo: Vector2i = _column(Vector3(minf(a.x, b.x) - across, 0.0, minf(a.z, b.z) - across))
	var hi: Vector2i = _column(Vector3(maxf(a.x, b.x) + across, 0.0, maxf(a.z, b.z) + across))
	var flat_a: Vector2 = Vector2(a.x, a.z)
	var flat_b: Vector2 = Vector2(b.x, b.z)
	var span: float = flat_a.distance_to(flat_b)
	for x: int in range(lo.x, hi.x + 1):
		for z: int in range(lo.y, hi.y + 1):
			var key: Vector2i = Vector2i(x, z)
			if not _columns.has(key):
				continue
			for j: int in _columns[key]:
				if _reached[j] == 0:
					continue
				var flat: Vector2 = Vector2(_points[j].x, _points[j].z)
				var on: Vector2 = Geometry2D.get_closest_point_to_segment(flat, flat_a, flat_b)
				if on.distance_to(flat) > across:
					continue
				var level: float = a.y if span < SLACK else lerpf(a.y, b.y, flat_a.distance_to(on) / span)
				if absf(_points[j].y - level) > _figures.step_height + SLACK:
					continue
				var over: float = maxf(_points[j].y, level) + OVER_TOP
				var drop: float = over - level - OVER_TOP
				if _clear_across(state, _points[j], Vector3(on.x, level, on.y), over, mask) \
						and (drop < SLACK or _cast(state, Vector3(on.x, over, on.y), Vector3.DOWN, drop, mask) >= drop - 1e-4):
					return true
	return false


func _arrivals(placements: Array[PlacementInfo], collision: PlaceCollisionBake, state: PhysicsDirectSpaceState3D,
		refused: Array[StringName]) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var mask: int = PlaceCollisionBake.LAYER_CHUNK | PlaceCollisionBake.LAYER_PART | PlaceCollisionBake.LAYER_BODY_ONLY
	var cylinder: CylinderShape3D = CylinderShape3D.new()
	cylinder.radius = _figures.body_radius
	cylinder.height = _figures.body_height
	var shape: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	shape.shape = cylinder
	shape.collision_mask = mask
	for placement: PlacementInfo in placements:
		if not placement.arrival:
			continue
		var at: Vector3 = placement.transform.origin
		var label: String = "arrival '%s'" % placement.id
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(at + Vector3.UP * ARRIVAL_ABOVE,
				at + Vector3.DOWN * ARRIVAL_BELOW, mask)
		query.hit_back_faces = true
		var hit: Dictionary = state.intersect_ray(query)
		if hit.is_empty():
			out.append(_line(at, "%s is on no ground within %s m below: not on still ground" % [label, ARRIVAL_BELOW]))
			continue
		var ground: Vector3 = hit["position"]
		var rid: RID = hit["rid"]
		if PhysicsServer3D.body_get_collision_layer(rid) & PlaceCollisionBake.LAYER_PART:
			out.append(_line(ground, "%s stands on a moving part: not on still ground" % label))
			continue
		var j: int = collision.bodies.find(rid)
		var kind: StringName = collision.chunks[j].kind_of_face(int(hit["face_index"])) if j >= 0 else &""
		if refused.has(kind):
			out.append(_line(ground, "%s stands on ground kind '%s', where the party cannot stand still" % [label, kind]))
			continue
		var normal: Vector3 = hit["normal"]
		if absf(normal.y) < cos(deg_to_rad(_figures.max_slope)) - 1e-6:
			out.append(_line(ground, "%s stands on ground steeper than max_slope %s degrees" % [label, _figures.max_slope]))
			continue
		shape.transform = Transform3D(Basis.IDENTITY, ground + Vector3.UP * (ARRIVAL_LIFT + cylinder.height * 0.5))
		if not state.intersect_shape(shape, 1).is_empty():
			out.append(_line(ground, "%s has no room for the body (%s by %s m)" % [label, _figures.body_radius,
					_figures.body_height]))
	return out


func _no_kind(triangles: Array[BuilderTriangle]) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var seen: Dictionary[String, bool] = {}
	for tri: BuilderTriangle in triangles:
		if not _walkable(tri) or tri.ground_kind != &"" or seen.has(tri.call_label()):
			continue
		seen[tri.call_label()] = true
		out.append(_line(tri.middle(), "walkable face with no ground kind: %s" % tri.call_label()))
	return out


func _fall_out(triangles: Array[BuilderTriangle], fall_out_height: float) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var lowest: Vector3 = Vector3(0, INF, 0)
	for tri: BuilderTriangle in triangles:
		if not _walkable(tri):
			continue
		for corner: Vector3 in [tri.a, tri.b, tri.c]:
			if corner.y < lowest.y:
				lowest = corner
	if lowest.y < INF and fall_out_height >= lowest.y:
		out.append(_line(lowest, "fall_out_height %.3f m is not below the lowest walkable face, %.3f m"
				% [fall_out_height, lowest.y]))
	return out


# True for a walkable face of the cells' collision or of a part.
static func _walkable(tri: BuilderTriangle) -> bool:
	var collides: bool = PlaceCollisionBake.collides(tri) or (tri.part >= 0 and tri.solid and not tri.is_sprite())
	return collides and tri.facing().y > WALKABLE_Y


# One finding: the cell holding `at`, the position and the rule broken.
func _line(at: Vector3, text: String) -> String:
	var cell: Vector2i = Vector2i(floori(at.x / _cell_size), floori(at.z / _cell_size))
	return "%s: cell %s at %s: %s" % [PREFIX, PlaceCellWriter.cell_id(cell), PlaceBuilder.point_text(at), text]


# Distance along `direction` from `from` to the first collision within `reach`, or `reach`.
static func _cast(state: PhysicsDirectSpaceState3D, from: Vector3, direction: Vector3, reach: float, mask: int) -> float:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, from + direction * reach, mask)
	query.hit_back_faces = true
	var hit: Dictionary = state.intersect_ray(query)
	if hit.is_empty():
		return reach
	return from.distance_to(hit["position"])


static func _read_json(path: String, problems: PackedStringArray) -> Variant:
	if not FileAccess.file_exists(path):
		problems.append("world measure: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("world measure: %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return null
	if not json.data is Dictionary:
		problems.append("world measure: %s is not an object" % path)
		return null
	return json.data


static func _positive(values: Dictionary, field: String, source: String, problems: PackedStringArray) -> float:
	var value: Variant = values.get(field)
	if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT or float(value) <= 0.0:
		problems.append("world measure: %s: '%s' is missing or not a number above 0" % [source, field])
		return 0.0
	return float(value)
