## A town's streets and lanes as a graph (place pipeline story 057): each way is a named line of
## points on the plan (x and z) with a width, and two ways are joined where they share a point.
## It answers what the town generator and its checks ask: how far a point is from the nearest
## way's edge, how long the route between two points is along the ways, and where the ways
## dead-end and how far back the nearest junction is. It holds no chance and no clock.
##
## Example:
## ```
## var graph := PlaceStreetGraph.new()
## graph.add_way(&"street_a", points, 5.0, false)
## var metres := graph.route_length(gate, market)
## ```
class_name PlaceStreetGraph
extends RefCounted

## How many node keys there are to a metre: points nearer than a centimetre are one node.
const KEYS_PER_METRE: float = 100.0

## One end of a way that joins nothing.
class DeadEnd:
	extends RefCounted
	## Where the way ends.
	var at: Vector2 = Vector2.ZERO
	## How far back along the ways the nearest junction (or other end) is, metres.
	var length: float = 0.0
	## The way that ends there.
	var way: StringName = &""

var _names: Array[StringName] = []
var _points: Array[PackedVector2Array] = []
var _widths: PackedFloat64Array = PackedFloat64Array()
var _lanes: Array[bool] = []


## Adds way `way_name` through `points` (x and z), `width` metres wide; `is_lane` marks a lane.
func add_way(way_name: StringName, points: PackedVector2Array, width: float, is_lane: bool) -> void:
	_names.append(way_name)
	_points.append(points.duplicate())
	_widths.append(width)
	_lanes.append(is_lane)


## Returns how many ways there are.
func way_count() -> int:
	return _names.size()


## Returns way `index`'s name.
func way_name(index: int) -> StringName:
	return _names[index]


## Returns way `index`'s points.
func way_points(index: int) -> PackedVector2Array:
	return _points[index]


## Returns way `index`'s width, metres.
func way_width(index: int) -> float:
	return _widths[index]


## Returns true when way `index` is a lane.
func way_is_lane(index: int) -> bool:
	return _lanes[index]


## Returns way `index`'s length, metres.
func way_length(index: int) -> float:
	return polyline_length(_points[index])


## Returns the least distance from `point` to way `index`'s middle line, metres.
func distance_to_way(index: int, point: Vector2) -> float:
	var line: PackedVector2Array = _points[index]
	var least: float = INF
	for i: int in line.size() - 1:
		least = minf(least, point_segment_distance(point, line[i], line[i + 1]))
	return least


## Returns the least distance from `point` to any way's edge (its middle line less half its
## width), metres; below 0 inside a way; INF with no ways.
func distance_to_edge(point: Vector2) -> float:
	var least: float = INF
	for index: int in _names.size():
		least = minf(least, distance_to_way(index, point) - _widths[index] * 0.5)
	return least


## Returns the length of the shortest route along the ways from the node at `from` to the node at
## `to`, metres; INF when either is not a point of a way or no route joins them.
func route_length(from: Vector2, to: Vector2) -> float:
	var links: Dictionary[Vector2i, Dictionary] = _links()
	var start: Vector2i = key_of(from)
	var goal: Vector2i = key_of(to)
	if not links.has(start) or not links.has(goal):
		return INF
	var best: Dictionary[Vector2i, float] = {start: 0.0}
	var open: Dictionary[Vector2i, bool] = {start: true}
	while not open.is_empty():
		var at: Vector2i = start
		var least: float = INF
		for key: Vector2i in open:
			if best[key] < least:
				least = best[key]
				at = key
		open.erase(at)
		if at == goal:
			return least
		var row: Dictionary = links[at]
		for next: Vector2i in row:
			var cost: float = least + float(row[next])
			if cost < float(best.get(next, INF)):
				best[next] = cost
				open[next] = true
	return INF


## Returns every end of a way that joins nothing, in the ways' order, each with the distance back
## to the nearest junction.
func dead_ends() -> Array[DeadEnd]:
	var links: Dictionary[Vector2i, Dictionary] = _links()
	var out: Array[DeadEnd] = []
	for index: int in _names.size():
		var line: PackedVector2Array = _points[index]
		for end: Vector2 in [line[0], line[line.size() - 1]]:
			var key: Vector2i = key_of(end)
			if links[key].size() != 1:
				continue
			var dead: DeadEnd = DeadEnd.new()
			dead.at = end
			dead.way = _names[index]
			var before: Vector2i = key
			var at: Vector2i = links[key].keys()[0]
			dead.length = float(links[key][at])
			while links[at].size() == 2:
				var row: Dictionary = links[at]
				var next: Vector2i = row.keys()[0] if row.keys()[0] != before else row.keys()[1]
				dead.length += float(row[next])
				before = at
				at = next
			out.append(dead)
	return out


## Returns the node key of `point`: its place to the centimetre.
static func key_of(point: Vector2) -> Vector2i:
	return Vector2i(roundi(point.x * KEYS_PER_METRE), roundi(point.y * KEYS_PER_METRE))


## Returns the length of the line through `points`, metres.
static func polyline_length(points: PackedVector2Array) -> float:
	var total: float = 0.0
	for i: int in points.size() - 1:
		total += points[i].distance_to(points[i + 1])
	return total


## Returns the least distance from `point` to the segment `a` to `b`.
static func point_segment_distance(point: Vector2, a: Vector2, b: Vector2) -> float:
	var along: Vector2 = b - a
	var length_squared: float = along.length_squared()
	if length_squared <= 0.0:
		return point.distance_to(a)
	var t: float = clampf((point - a).dot(along) / length_squared, 0.0, 1.0)
	return point.distance_to(a + along * t)


# Every node's neighbours and the metres to each.
func _links() -> Dictionary[Vector2i, Dictionary]:
	var links: Dictionary[Vector2i, Dictionary] = {}
	for line: PackedVector2Array in _points:
		for i: int in line.size():
			var key: Vector2i = key_of(line[i])
			if not links.has(key):
				links[key] = {}
			if i == 0:
				continue
			var before: Vector2i = key_of(line[i - 1])
			if before == key:
				continue
			var metres: float = line[i].distance_to(line[i - 1])
			links[key][before] = metres
			links[before][key] = metres
	return links
