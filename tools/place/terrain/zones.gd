## An area's parts as zones with declared boundaries (place pipeline story 026; ADR-0001). A place
## script declares each zone with `PlaceBuilder.zone` (a closed layout line, its plan polygon) and
## each stretch of a border two zones share with `PlaceBuilder.boundary` (a layout line along it and
## its treatment). This class holds them and checks them; it draws nothing (the treatment's look is
## the kit's).
##
## **The border check** (`check_borders`). Every edge of each zone is walked every
## `border_tolerance`; a point within `border_tolerance` of a later zone's outline lies on the border
## the two share. Each such point must lie within `border_tolerance` of exactly one of that pair's
## boundary lines: a run of points on none fails naming the two zones and where the run starts and
## ends (a run no longer than `border_tolerance`, where two zones touch at a corner, is passed
## over); a point inside two lines' stretches (more than `border_tolerance` from both lines' ends)
## fails as covered twice. A zone's edge on no other zone (the area's own edge) needs nothing. A
## boundary line that leaves the border of its two zones fails naming it and where; a `threshold`
## whose line is shorter than `threshold_width` fails naming it and its width.
##
## **The flood** (`check_flood`). Over the `small` class's navigation (a `NavGraph`: one entry a
## polygon, its middle in plan, its outline in plan and the polygons it shares an edge with), each
## zone is flooded from the polygon whose middle, inside the zone, is nearest the zone's centre:
## first with every polygon a threshold line crosses shut, failing naming the zone if any reached
## middle lies outside it by more than `border_tolerance`; then opened, failing unless the zones
## whose inside holds a reached middle are exactly the zone and those its thresholds join it to,
## one threshold after another. `cliff_lip`, `wall`, `tree_line` and `water` are proved by this
## flood, never by their names.
##
## **The report** (`report_lines`): every zone, its area in square metres, and its thresholds
## (name, width, the zone across).
##
## Example:
## [codeblock]
## var zones := builder.zones()
## zones.check_borders(knobs)
## zones.check_flood(PlaceZones.graph_from_meshes(meshes, 64.0, 0.375), knobs)
## [/codeblock]
class_name PlaceZones
extends RefCounted

## The shipped knob file.
const FILE: String = "res://tools/place/data/place_zone_knobs.json"
## The schema number the knob file must carry.
const SCHEMA: int = 1
## The treatments a boundary may take (story 026; the art bible's threshold shapes).
const TREATMENTS: Array[StringName] = [&"cliff_lip", &"wall", &"tree_line", &"water", &"threshold"]
## The treatment that is a way through.
const THRESHOLD: StringName = &"threshold"
## The navigation class the flood walks (story 026 lead ruling 3).
const NAV_CLASS: StringName = &"small"
## Two polygon edges on one cell border line join when their ends lie within this of it and they
## overlap along it by more than `BORDER_OVERLAP` (`PlaceClassRoutes`' figures).
const BORDER_ON: float = 0.01
const BORDER_OVERLAP: float = 0.05


## The figures of `place_zone_knobs.json`: `{"schema": 1, "knobs": {"border_tolerance",
## "threshold_width"}}`, both metres and above 0.
class Knobs:
	extends RefCounted

	## How far a boundary line, a border point or a flooded middle may lie off the line it is held
	## to; also the border walk's step.
	var border_tolerance: float = 0.0
	## A threshold's least width: its line's length (the art bible's threshold shapes: 3 m).
	var threshold_width: float = 0.0

	## Reads the knobs from the file at `path`, one line of `problems` a fault; null on any.
	static func read_file(path: String, problems: PackedStringArray) -> Knobs:
		if not FileAccess.file_exists(path):
			problems.append("place_zone_knobs: no file at %s" % path)
			return null
		var json: JSON = JSON.new()
		if json.parse(FileAccess.get_file_as_string(path)) != OK:
			problems.append("place_zone_knobs: %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
			return null
		var top: Variant = json.data
		if typeof(top) != TYPE_DICTIONARY or typeof((top as Dictionary).get("knobs")) != TYPE_DICTIONARY:
			problems.append("place_zone_knobs: %s has no 'knobs' object" % path)
			return null
		var schema: Variant = (top as Dictionary).get("schema")
		if (typeof(schema) != TYPE_FLOAT and typeof(schema) != TYPE_INT) or int(schema) != SCHEMA:
			problems.append("place_zone_knobs: %s is not schema %d" % [path, SCHEMA])
			return null
		return from_dict((top as Dictionary)["knobs"], problems)

	## Builds the knobs from `row`, one line of `problems` a missing, non-number or non-positive
	## field; null on any.
	static func from_dict(row: Dictionary, problems: PackedStringArray) -> Knobs:
		var before: int = problems.size()
		var out: Knobs = Knobs.new()
		for field: String in ["border_tolerance", "threshold_width"]:
			var value: Variant = row.get(field)
			if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
				problems.append("place_zone_knobs: '%s' is missing or not a number" % field)
			elif float(value) <= 0.0:
				problems.append("place_zone_knobs: '%s' is %s; it must be above 0" % [field, value])
			else:
				out.set(field, float(value))
		return out if problems.size() == before else null


## One zone: its name and its outline in plan (x, z).
class Zone:
	extends RefCounted

	## The zone's name.
	var name: StringName = &""
	## The outline in plan, closed (the last point joins the first).
	var polygon: PackedVector2Array = PackedVector2Array()


## One boundary: a stretch of the border two zones share and its treatment.
class Boundary:
	extends RefCounted

	## The boundary's name (the layout line's, when the script gives it).
	var name: StringName = &""
	## The two zones.
	var zone_a: StringName = &""
	var zone_b: StringName = &""
	## One of `TREATMENTS`.
	var treatment: StringName = &""
	## The line in plan (x, z), open.
	var line: PackedVector2Array = PackedVector2Array()

	## Returns the line's length in metres (a threshold's width).
	func length() -> float:
		var out: float = 0.0
		for i: int in range(1, line.size()):
			out += line[i - 1].distance_to(line[i])
		return out


## The navigation the flood walks: one entry a polygon.
class NavGraph:
	extends RefCounted

	## Each polygon's middle in plan (x, z): the mean of its corners.
	var middles: PackedVector2Array = PackedVector2Array()
	## Each polygon's outline in plan.
	var outlines: Array[PackedVector2Array] = []
	## Each polygon's neighbours: the polygons it shares an edge with.
	var links: Array[PackedInt32Array] = []

	## Adds a polygon with outline `outline` (plan) and returns its index; its middle is the mean.
	func add(outline: PackedVector2Array) -> int:
		var middle: Vector2 = Vector2.ZERO
		for p: Vector2 in outline:
			middle += p
		middles.append(middle / maxf(1.0, float(outline.size())))
		outlines.append(outline)
		links.append(PackedInt32Array())
		return middles.size() - 1

	## Joins polygons `a` and `b` both ways, once.
	func join(a: int, b: int) -> void:
		if a == b or links[a].has(b):
			return
		links[a].append(b)
		links[b].append(a)


## The zones in the script's order.
var zones: Array[Zone] = []
## The boundaries in the script's order.
var boundaries: Array[Boundary] = []
## One line a fault the checks found; the bake fails on any.
var errors: PackedStringArray = PackedStringArray()

# The border tolerance of the pair being checked.
var _tol: float = 0.0


## Adds the zone `zone_name` with outline `outline` (its points' x and z). Returns "" or why it is
## refused: no name, a name already given, or fewer than 3 points.
func add_zone(zone_name: StringName, outline: PackedVector3Array) -> String:
	if zone_name == &"":
		return "a zone with no name"
	if zone_of(zone_name) != null:
		return "zone '%s' is declared twice" % zone_name
	var plan: PackedVector2Array = _plan(outline)
	if plan.size() > 3 and plan[0].distance_to(plan[plan.size() - 1]) < 1e-6:
		plan.remove_at(plan.size() - 1)
	if plan.size() < 3:
		return "zone '%s' has %d points; a zone's outline needs at least 3" % [zone_name, plan.size()]
	var zone: Zone = Zone.new()
	zone.name = zone_name
	zone.polygon = plan
	zones.append(zone)
	return ""


## Adds a boundary named `boundary_name` between zones `a` and `b` along `line` with `treatment`.
## Returns "" or why it is refused: a zone not declared, one zone on both sides, a treatment not in
## `TREATMENTS`, or a line of fewer than 2 points.
func add_boundary(a: StringName, b: StringName, treatment: StringName, line: PackedVector3Array,
		boundary_name: StringName) -> String:
	for zone_name: StringName in [a, b]:
		if zone_of(zone_name) == null:
			return "boundary '%s': no zone '%s' is declared before it" % [boundary_name, zone_name]
	if a == b:
		return "boundary '%s': zone '%s' is on both its sides" % [boundary_name, a]
	if not TREATMENTS.has(treatment):
		return "boundary '%s': treatment '%s' is not one of %s" % [boundary_name, treatment, ", ".join(PackedStringArray(TREATMENTS))]
	if line.size() < 2:
		return "boundary '%s': its line has %d points; it needs at least 2" % [boundary_name, line.size()]
	var boundary: Boundary = Boundary.new()
	boundary.name = boundary_name
	boundary.zone_a = a
	boundary.zone_b = b
	boundary.treatment = treatment
	boundary.line = _plan(line)
	boundaries.append(boundary)
	return ""


## Returns the zone named `zone_name`, or null.
func zone_of(zone_name: StringName) -> Zone:
	for zone: Zone in zones:
		if zone.name == zone_name:
			return zone
	return null


## Returns true when no zone is declared.
func is_empty() -> bool:
	return zones.is_empty()


## Checks every shared border's cover, every boundary's line and every threshold's width, appending
## one line to `errors` a fault (see the class notes).
func check_borders(knobs: Knobs) -> void:
	var tol: float = knobs.border_tolerance
	for boundary: Boundary in boundaries:
		var a: Zone = zone_of(boundary.zone_a)
		var b: Zone = zone_of(boundary.zone_b)
		for p: Vector2 in _walk(boundary.line, false, tol):
			if _to_outline(p, a.polygon) > tol or _to_outline(p, b.polygon) > tol:
				errors.append("boundary '%s' (%s) leaves the border of zones '%s' and '%s' at %s" % [boundary.name,
						boundary.treatment, a.name, b.name, _text(p)])
				break
		if boundary.treatment == THRESHOLD and boundary.length() < knobs.threshold_width - 1e-6:
			errors.append("threshold '%s' between zones '%s' and '%s' is %.2f m wide, under threshold_width %.2f m" % [
					boundary.name, a.name, b.name, boundary.length(), knobs.threshold_width])
	for i: int in zones.size():
		for j: int in range(i + 1, zones.size()):
			_check_pair(zones[i], zones[j], tol)


## Floods `graph` from each zone's centre, shut and then open (see the class notes), appending one
## line to `errors` a fault.
func check_flood(graph: NavGraph, knobs: Knobs) -> void:
	var tol: float = knobs.border_tolerance
	var shut: Dictionary[int, bool] = {}
	for boundary: Boundary in boundaries:
		if boundary.treatment != THRESHOLD:
			continue
		for k: int in graph.outlines.size():
			if _crosses(boundary.line, graph.outlines[k]):
				shut[k] = true
	for zone: Zone in zones:
		var start: int = _start(zone, graph, shut)
		if start < 0:
			errors.append("zone '%s': no %s navigation polygon has its middle inside it" % [zone.name, NAV_CLASS])
			continue
		var outside: PackedInt32Array = PackedInt32Array()
		for k: int in _flood(graph, start, shut):
			if not _inside(graph.middles[k], zone.polygon) and _to_outline(graph.middles[k], zone.polygon) > tol:
				outside.append(k)
		if not outside.is_empty():
			var first: Vector2 = graph.middles[outside[0]]
			var into: Zone = _zone_holding(first)
			errors.append("zone '%s': the %s flood from its centre with every threshold shut leaves it: %d polygons outside, the first at %s%s" % [
					zone.name, NAV_CLASS, outside.size(), _text(first), (" in zone '%s'" % into.name) if into != null else ""])
		var reached: Dictionary[StringName, bool] = {}
		var none_shut: Dictionary[int, bool] = {}
		for k: int in _flood(graph, start, none_shut):
			var holder: Zone = _zone_holding(graph.middles[k])
			if holder != null:
				reached[holder.name] = true
		var expected: Dictionary[StringName, bool] = joined(zone.name)
		for other: Zone in zones:
			if reached.has(other.name) and not expected.has(other.name):
				errors.append("zone '%s': opened, the %s flood reaches zone '%s', which no threshold joins it to" % [zone.name, NAV_CLASS, other.name])
			elif expected.has(other.name) and not reached.has(other.name):
				errors.append("zone '%s': opened, the %s flood does not reach zone '%s', which its thresholds join it to" % [zone.name, NAV_CLASS, other.name])


## Returns the zones the thresholds join `zone_name` to, one after another, with itself.
func joined(zone_name: StringName) -> Dictionary[StringName, bool]:
	var out: Dictionary[StringName, bool] = {zone_name: true}
	var grew: bool = true
	while grew:
		grew = false
		for boundary: Boundary in boundaries:
			if boundary.treatment != THRESHOLD:
				continue
			if out.has(boundary.zone_a) != out.has(boundary.zone_b):
				out[boundary.zone_a] = true
				out[boundary.zone_b] = true
				grew = true
	return out


## Returns the report's lines: a summary, then one line a zone with its area and its thresholds.
func report_lines(polygon_count: int) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var thresholds: int = 0
	for boundary: Boundary in boundaries:
		thresholds += 1 if boundary.treatment == THRESHOLD else 0
	out.append("zones: %d zones, %d boundaries (%d thresholds); the %s flood over %d polygons" % [zones.size(),
			boundaries.size(), thresholds, NAV_CLASS, polygon_count])
	for zone: Zone in zones:
		var ways: PackedStringArray = PackedStringArray()
		for boundary: Boundary in boundaries:
			if boundary.treatment != THRESHOLD or (boundary.zone_a != zone.name and boundary.zone_b != zone.name):
				continue
			var across: StringName = boundary.zone_b if boundary.zone_a == zone.name else boundary.zone_a
			ways.append("'%s' %.2f m to '%s'" % [boundary.name, boundary.length(), across])
		out.append("zone '%s': %.2f m2; thresholds: %s" % [zone.name, absf(_area(zone.polygon)),
				", ".join(ways) if not ways.is_empty() else "none"])
	return out


## Builds the flood's graph from one class's meshes by cell (`cell -> NavigationMesh`, null where a
## cell has none): polygons sharing two corners of one cell's mesh are joined, and so are two
## polygons of different cells whose edges lie on one cell border line (ends within `BORDER_ON`),
## overlap along it by more than `BORDER_OVERLAP` and differ in height by at most `climb`.
static func graph_from_meshes(meshes: Dictionary, cell_size: float, climb: float) -> NavGraph:
	var graph: NavGraph = NavGraph.new()
	# Border edges by line key: each entry [polygon, along0, along1, height].
	var on_border: Dictionary[String, Array] = {}
	var cells: Array = meshes.keys()
	cells.sort()
	for cell: Variant in cells:
		var mesh: NavigationMesh = meshes[cell] as NavigationMesh
		if mesh == null:
			continue
		var vertices: PackedVector3Array = mesh.get_vertices()
		var by_edge: Dictionary[Vector2i, int] = {}
		for i: int in mesh.get_polygon_count():
			var corners: PackedInt32Array = mesh.get_polygon(i)
			var outline: PackedVector2Array = PackedVector2Array()
			for c: int in corners:
				outline.append(Vector2(vertices[c].x, vertices[c].z))
			var k: int = graph.add(outline)
			for e: int in corners.size():
				var u: int = corners[e]
				var v: int = corners[(e + 1) % corners.size()]
				var key: Vector2i = Vector2i(mini(u, v), maxi(u, v))
				if by_edge.has(key):
					graph.join(k, by_edge[key])
				else:
					by_edge[key] = k
				_note_border(on_border, k, cell, vertices[u], vertices[v], cell_size)
	for key: String in on_border:
		var list: Array = on_border[key]
		for i: int in list.size():
			for j: int in range(i + 1, list.size()):
				var p: Array = list[i]
				var q: Array = list[j]
				if p[4] == q[4]:
					continue
				var overlap: float = minf(p[2], q[2]) - maxf(p[1], q[1])
				if overlap > BORDER_OVERLAP and absf(float(p[3]) - float(q[3])) <= climb:
					graph.join(p[0], q[0])
	return graph


# --- inside -------------------------------------------------------------------------------------

# Records the edge `a`-`b` of polygon `k` of `cell` when both ends lie on one cell border line.
static func _note_border(on_border: Dictionary[String, Array], k: int, cell: Variant, a: Vector3, b: Vector3,
		cell_size: float) -> void:
	for axis: int in [0, 2]:
		var line_at: float = roundf(a[axis] / cell_size) * cell_size
		if absf(a[axis] - line_at) > BORDER_ON or absf(b[axis] - line_at) > BORDER_ON:
			continue
		var other: int = 2 - axis
		var key: String = "%d:%d" % [axis, int(roundf(line_at / cell_size))]
		if not on_border.has(key):
			on_border[key] = []
		on_border[key].append([k, minf(a[other], b[other]), maxf(a[other], b[other]), (a.y + b.y) * 0.5, str(cell)])


# Checks the border zones `a` and `b` share against their boundaries.
func _check_pair(a: Zone, b: Zone, tol: float) -> void:
	_tol = tol
	var lines: Array[Boundary] = []
	for boundary: Boundary in boundaries:
		if (boundary.zone_a == a.name and boundary.zone_b == b.name) or (boundary.zone_a == b.name and boundary.zone_b == a.name):
			lines.append(boundary)
	var run_start: Vector2 = Vector2.INF
	var run_end: Vector2 = Vector2.INF
	var twice: bool = false
	for p: Vector2 in _walk(a.polygon, true, tol):
		var uncovered: bool = false
		if _to_outline(p, b.polygon) <= tol:
			var near: Array[Boundary] = []
			var inner: int = 0
			for boundary: Boundary in lines:
				if _to_line(p, boundary.line) <= tol:
					near.append(boundary)
					if p.distance_to(boundary.line[0]) > tol and p.distance_to(boundary.line[boundary.line.size() - 1]) > tol:
						inner += 1
			uncovered = near.is_empty()
			if inner >= 2 and not twice:
				twice = true
				errors.append("zones '%s' and '%s': the border at %s is covered by two boundaries, '%s' and '%s'" % [
						a.name, b.name, _text(p), near[0].name, near[1].name])
		if uncovered:
			if run_start == Vector2.INF:
				run_start = p
			run_end = p
		elif run_start != Vector2.INF:
			_no_cover(a, b, run_start, run_end)
			run_start = Vector2.INF
	if run_start != Vector2.INF:
		_no_cover(a, b, run_start, run_end)


# A run no longer than `_tol` is where two zones touch at a corner, and is passed over.
func _no_cover(a: Zone, b: Zone, from: Vector2, to: Vector2) -> void:
	if from.distance_to(to) <= _tol + 1e-6:
		return
	errors.append("zones '%s' and '%s': the border from %s to %s has no boundary" % [a.name, b.name, _text(from), _text(to)])


# The polygon whose middle, inside `zone`, is nearest its centre; shut polygons are passed over.
func _start(zone: Zone, graph: NavGraph, shut: Dictionary[int, bool]) -> int:
	var centre: Vector2 = _centre(zone.polygon)
	var best: int = -1
	var best_d: float = INF
	for k: int in graph.middles.size():
		if shut.has(k) or not _inside(graph.middles[k], zone.polygon):
			continue
		var d: float = graph.middles[k].distance_squared_to(centre)
		if d < best_d:
			best_d = d
			best = k
	return best


func _zone_holding(p: Vector2) -> Zone:
	for zone: Zone in zones:
		if _inside(p, zone.polygon):
			return zone
	return null


static func _flood(graph: NavGraph, start: int, shut: Dictionary[int, bool]) -> PackedInt32Array:
	var seen: Dictionary[int, bool] = {start: true}
	var out: PackedInt32Array = PackedInt32Array([start])
	var at: int = 0
	while at < out.size():
		for n: int in graph.links[out[at]]:
			if not seen.has(n) and not shut.has(n):
				seen[n] = true
				out.append(n)
		at += 1
	return out


# True when the open `line` crosses or enters the closed `outline`.
static func _crosses(line: PackedVector2Array, outline: PackedVector2Array) -> bool:
	for p: Vector2 in line:
		if _inside(p, outline):
			return true
	for i: int in range(1, line.size()):
		for e: int in outline.size():
			if Geometry2D.segment_intersects_segment(line[i - 1], line[i], outline[e], outline[(e + 1) % outline.size()]) != null:
				return true
	return false


# Points every `step` along `points` (closed when `closed`), each segment's ends included.
static func _walk(points: PackedVector2Array, closed: bool, step: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var count: int = points.size() if closed else points.size() - 1
	for i: int in count:
		var a: Vector2 = points[i]
		var b: Vector2 = points[(i + 1) % points.size()]
		var n: int = maxi(1, ceili(a.distance_to(b) / step))
		for s: int in n:
			out.append(a.lerp(b, float(s) / float(n)))
	if not closed and not points.is_empty():
		out.append(points[points.size() - 1])
	return out


static func _to_outline(p: Vector2, polygon: PackedVector2Array) -> float:
	var best: float = INF
	for e: int in polygon.size():
		var q: Vector2 = Geometry2D.get_closest_point_to_segment(p, polygon[e], polygon[(e + 1) % polygon.size()])
		best = minf(best, p.distance_to(q))
	return best


static func _to_line(p: Vector2, line: PackedVector2Array) -> float:
	var best: float = INF
	for i: int in range(1, line.size()):
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[i - 1], line[i])))
	return best


static func _inside(p: Vector2, polygon: PackedVector2Array) -> bool:
	return Geometry2D.is_point_in_polygon(p, polygon)


static func _area(polygon: PackedVector2Array) -> float:
	var twice: float = 0.0
	for e: int in polygon.size():
		twice += polygon[e].cross(polygon[(e + 1) % polygon.size()])
	return twice * 0.5


# The area-weighted centre of `polygon`, or its corners' mean when it has no area.
static func _centre(polygon: PackedVector2Array) -> Vector2:
	var area: float = _area(polygon)
	var sum: Vector2 = Vector2.ZERO
	if absf(area) < 1e-9:
		for p: Vector2 in polygon:
			sum += p
		return sum / float(polygon.size())
	for e: int in polygon.size():
		var p: Vector2 = polygon[e]
		var q: Vector2 = polygon[(e + 1) % polygon.size()]
		sum += (p + q) * p.cross(q)
	return sum / (6.0 * area)


static func _plan(points: PackedVector3Array) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for p: Vector3 in points:
		out.append(Vector2(p.x, p.z))
	return out


static func _text(p: Vector2) -> String:
	return "(%.2f, %.2f)" % [p.x, p.y]
