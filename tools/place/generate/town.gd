## Makes a walled hill town's layout from a seed and the ground (place pipeline story 057): marks
## and lines for `PlaceLayoutWriter` to write. Pure: the same seed, ground and figures give the
## same items; chance is drawn from named seeded streams (`town/...` under the seed) and nothing
## reads the clock or the global generator. Every figure is in `place_town_knobs.json`
## (`PlaceTownKnobs`); a house's footprint is read from the house kit's knobs.
##
## The order of work (lead ruling 3):
## 1. **The wall circuit.** Rays from the town's centre; on each the wall stands where the ground
##    is nearest one level (the mean height at a drawn radius), between the least and most radius,
##    then smoothed: a closed loop that follows the hill's contour, not a circle. 2 to 4 gates
##    stand at wall points, spread round it with drawn jitter.
## 2. **The temple** on the highest ground at least `temple_inset` inside the wall.
## 3. **Main streets** from each gate to one crossing, which stands `crossing_from_temple` from the
##    temple toward the middle of the town. Each is one bend, the push aside chosen for the least
##    climb, clear of the temple and inside the detour limit.
## 4. **The market** square at the crossing, and a way from it up to the temple.
## 5. **Lanes** square off the main streets at drawn spacings, alternate sides, each stopped short
##    of the wall, the gates, the squares and other ways; one longer than the dead-end limit ends
##    in a landmark.
## 6. **House lots** along every way, both sides, large first, then medium, then small: a lot is
##    kept when it stands inside the wall, on ground level enough, clear of every way and of
##    every footprint by the gap, with its front within reach of its street.
## 7. **Towers** either side of each gate and along the wall.
##
## **Names** (ruling 4) come from role and place: `gate_a`, `street_a`, `lane_a_02` (the lane's
## place along its street), `house_main_a_l17` (way, side, metres along it), `tower_wall_08` (wall
## point). Deleting one never renames another.
##
## **Enterable houses** (ruling 5). An enterable house is a room on the place's axes (story 047), so
## a lot that draws the wish to be enterable is laid facing the axis nearest its street. The
## wishes are kept largest first up to `enterable_max`; then the rooms' light layers are counted by
## story 009's rule (`PlaceRoomLayers`, with the open air as one room and each walled side that has
## an opening counted whole), and while they need more than `layer_cap` the smallest is dropped.
## Each cut is said in `Town.notes`.
##
## A house mark's z axis points out of its front, toward its street; a gate's points out of town.
##
## Example:
## ```
## var items := PlaceTownGenerator.generate_town(1709, field, {})
## var town := PlaceTownGenerator.generate(1709, field, {"centre": Vector2(20, -5)})
## ```
class_name PlaceTownGenerator
extends RefCounted

## The render data, which holds `room_light_reach_max` (ADR-0002).
const RENDER_FILE: String = "res://assets/data/render/render_knobs.json"
## The letters gates and their streets are named by.
const LETTERS: String = "abcd"
## The sides of a way a lot stands on, and their letters in a house's name.
const SIDES: Array[float] = [1.0, -1.0]
const SIDE_LETTERS: Array[String] = ["l", "r"]
## A lane may come no nearer its own street than this share of its run so far, so it leaves square.
const PARENT_SHARE: float = 0.7
## How many pieces a lot's front edge is measured to its street in, and the fewest a street's bend
## is tried in.
const FRONT_SAMPLES: int = 4
const CURVE_PIECES_LEAST: int = 8
## The sizes lots are laid in, biggest first.
const SIZE_ORDER: Array[StringName] = [&"large", &"medium", &"small"]

## What one run made.
class Town:
	extends RefCounted
	## The marks and lines, in a fixed order.
	var items: Array[PlaceLayoutItem] = []
	## One line for each thing the generator cut and says so (ruling 5).
	var notes: PackedStringArray = PackedStringArray()
	## One line for each fault; when not empty there are no items.
	var problems: PackedStringArray = PackedStringArray()
	## How many houses drew the wish to be enterable, how many are, and the layers they need.
	var enterable_wanted: int = 0
	var enterable: int = 0
	var layers: int = 0

# One house lot.
class Lot:
	extends RefCounted
	var name: StringName = &""
	var size: StringName = &""
	var centre: Vector2 = Vector2.ZERO
	var facing: Vector2 = Vector2.ZERO
	var corners: PackedVector2Array = PackedVector2Array()
	var radius: float = 0.0
	var wish: bool = false
	var enterable: bool = false

var _seed: int = 0
var _field: PlaceHeightField = null
var _knobs: PlaceTownKnobs = null
var _houses: PlaceKitHouseKnobs = null
var _centre: Vector2 = Vector2.ZERO
var _wall: PackedVector2Array = PackedVector2Array()
var _gates: PackedInt32Array = PackedInt32Array()
var _temple: Vector2 = Vector2.ZERO
var _cross: Vector2 = Vector2.ZERO
var _graph: PlaceStreetGraph = PlaceStreetGraph.new()
var _tags: PackedStringArray = PackedStringArray()
var _blocks: Array[PackedVector2Array] = []
var _landmarks: PackedVector2Array = PackedVector2Array()
var _lots: Array[Lot] = []


## Returns the town's marks and lines for `place_seed` on the ground `terrain_field`. `params` may
## carry `centre` (a Vector2, x and z; the origin without), `knobs` (a `PlaceTownKnobs`),
## `house_knobs` (a `PlaceKitHouseKnobs`), and `light_reach` and `box_slack` (story 009's R and S);
## what is absent is read from the shipped files. Empty on a fault; `generate` says which.
static func generate_town(place_seed: int, terrain_field: PlaceHeightField,
		params: Dictionary = {}) -> Array[PlaceLayoutItem]:
	return generate(place_seed, terrain_field, params).items


## As `generate_town`, and returns beside the items the lines saying what was cut and why.
static func generate(place_seed: int, terrain_field: PlaceHeightField, params: Dictionary = {}) -> Town:
	var town: Town = Town.new()
	var run: PlaceTownGenerator = new()
	run._seed = place_seed
	run._field = terrain_field
	run._knobs = params.get("knobs") as PlaceTownKnobs
	if run._knobs == null:
		run._knobs = PlaceTownKnobs.read_file(PlaceTownKnobs.FILE, town.problems)
	run._houses = params.get("house_knobs") as PlaceKitHouseKnobs
	if run._houses == null:
		run._houses = PlaceKitHouseKnobs.read_file(PlaceKitHouseKnobs.FILE, town.problems)
	var figures: Vector2 = Vector2(float(params.get("light_reach", 0.0)), float(params.get("box_slack", 0.0)))
	if not params.has("light_reach") or not params.has("box_slack"):
		figures = light_figures(town.problems)
	if terrain_field == null:
		town.problems.append("town: no height field")
	if not town.problems.is_empty():
		return town
	run._centre = params.get("centre", Vector2.ZERO)
	run._lay_wall()
	run._place_gates()
	run._find_temple()
	run._place_crossing()
	run._lay_streets()
	run._lay_lanes()
	run._lay_lots()
	run._write_items(town)
	run._cap_enterable(town, figures.x, figures.y)
	return town


## Returns story 009's R (`room_light_reach_max`, -1 when null) and S (`room_box_slack`) from the
## shipped render and light data; a fault is a line in `problems`.
static func light_figures(problems: PackedStringArray) -> Vector2:
	var json: JSON = JSON.new()
	var reach: float = -1.0
	if not FileAccess.file_exists(RENDER_FILE) or json.parse(FileAccess.get_file_as_string(RENDER_FILE)) != OK \
			or not json.data is Dictionary or not (json.data as Dictionary).get("knobs") is Dictionary:
		problems.append("town: %s is missing or has no 'knobs' object" % RENDER_FILE)
	else:
		var value: Variant = ((json.data as Dictionary)["knobs"] as Dictionary).get("room_light_reach_max")
		if typeof(value) in [TYPE_FLOAT, TYPE_INT]:
			reach = float(value)
	var light: PlaceLightKnobs = PlaceLightKnobs.read_file(PlaceLightKnobs.FILE, problems)
	return Vector2(reach, light.room_box_slack if light != null else 0.0)


## Fills `rooms` and `openings` with what the enterable houses among `items` declare, as story 009
## counts them: the open air first (one box round every item), then each enterable house's room,
## a box ending at its walls' inner faces, with one opening for each wall that has a door or a
## window, counted as the whole wall.
static func rooms_of(items: Array[PlaceLayoutItem], house_knobs: PlaceKitHouseKnobs, rooms: Array[RoomInfo],
		openings: Array[OpeningInfo]) -> void:
	var least: Vector3 = Vector3(INF, INF, INF)
	var most: Vector3 = Vector3(-INF, -INF, -INF)
	var tallest: float = 0.0
	for item: PlaceLayoutItem in items:
		var points: PackedVector3Array = item.points if item.what == PlaceLayoutItem.What.LINE \
				else PackedVector3Array([item.transform.origin])
		for point: Vector3 in points:
			least = least.min(point)
			most = most.max(point)
	for size: StringName in PlaceKitHouseKnobs.SIZES:
		tallest = maxf(tallest, float(house_knobs.size_row(size)[&"wall_height"]))
	var air: RoomInfo = RoomInfo.new()
	air.name = &"open_air"
	air.open_air = true
	air.boxes = [AABB(least, most - least).grow(tallest)]
	rooms.append(air)
	for item: PlaceLayoutItem in items:
		if item.what != PlaceLayoutItem.What.MARK or item.kind != &"house" or not item.settings.get("enterable", false):
			continue
		var row: Dictionary = house_knobs.size_row(StringName(str(item.settings["size"])))
		var thick: float = float(row[&"thick"])
		var high: float = float(row[&"wall_height"])
		var front: Vector3 = item.transform.basis.z
		var right: Vector3 = item.transform.basis.x
		var half_front: float = float(row[&"front"]) * 0.5
		var half_depth: float = float(row[&"depth"]) * 0.5
		var reach: Vector3 = (front * (half_depth - thick)).abs() + (right * (half_front - thick)).abs()
		var at: Vector3 = item.transform.origin
		var room: RoomInfo = RoomInfo.new()
		room.name = item.name
		room.boxes = [AABB(at - reach, reach * 2.0 + Vector3.UP * (high - house_knobs.figure(&"roof", &"ceiling_thick")))]
		var number: int = rooms.size()
		rooms.append(room)
		var walls: Array = [[front, right, half_depth, half_front]]
		if float(row[&"side_windows"]) > 0.0:
			walls.append([right, front, half_front, half_depth])
			walls.append([-right, front, half_front, half_depth])
		if float(row[&"back_windows"]) > 0.0:
			walls.append([-front, right, half_depth, half_front])
		for wall: Array in walls:
			var opening: OpeningInfo = OpeningInfo.new()
			opening.room_a = number
			opening.room_b = 0
			opening.normal = -(wall[0] as Vector3)
			opening.axis_u = wall[1] as Vector3
			opening.axis_v = Vector3.UP
			opening.centre = at + (wall[0] as Vector3) * (float(wall[2]) - thick * 0.5) + Vector3.UP * high * 0.5
			opening.half_u = float(wall[3]) - thick
			opening.half_v = high * 0.5
			openings.append(opening)


## Returns the corners of a footprint on the plan: `centre`, unit `facing` out of its front, half
## its front and half its depth. The first two corners are its front edge.
static func footprint(centre: Vector2, facing: Vector2, half_front: float, half_depth: float) -> PackedVector2Array:
	var right: Vector2 = Vector2(facing.y, -facing.x)
	return PackedVector2Array([centre + facing * half_depth + right * half_front,
			centre + facing * half_depth - right * half_front, centre - facing * half_depth - right * half_front,
			centre - facing * half_depth + right * half_front])


## Returns the least distance between two footprints (four corners each, in order); 0 when they
## touch or overlap.
static func footprint_distance(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var apart: bool = false
	for axis: Vector2 in [a[1] - a[0], a[2] - a[1], b[1] - b[0], b[2] - b[1]]:
		var a_low: float = INF
		var a_high: float = -INF
		var b_low: float = INF
		var b_high: float = -INF
		for i: int in 4:
			a_low = minf(a_low, a[i].dot(axis))
			a_high = maxf(a_high, a[i].dot(axis))
			b_low = minf(b_low, b[i].dot(axis))
			b_high = maxf(b_high, b[i].dot(axis))
		if a_high < b_low or b_high < a_low:
			apart = true
			break
	if not apart:
		return 0.0
	var least: float = INF
	for i: int in 4:
		for j: int in 4:
			least = minf(least, PlaceStreetGraph.point_segment_distance(a[i], b[j], b[(j + 1) % 4]))
			least = minf(least, PlaceStreetGraph.point_segment_distance(b[i], a[j], a[(j + 1) % 4]))
	return least


## Returns the least distance between a footprint and the segment `a` to `b`; 0 when they touch.
static func footprint_segment_distance(rect: PackedVector2Array, a: Vector2, b: Vector2) -> float:
	if Geometry2D.is_point_in_polygon(a, rect) or Geometry2D.is_point_in_polygon(b, rect):
		return 0.0
	var least: float = INF
	for i: int in 4:
		var c: Vector2 = rect[i]
		var d: Vector2 = rect[(i + 1) % 4]
		if Geometry2D.segment_intersects_segment(a, b, c, d) != null:
			return 0.0
		least = minf(least, PlaceStreetGraph.point_segment_distance(c, a, b))
		least = minf(least, PlaceStreetGraph.point_segment_distance(a, c, d))
		least = minf(least, PlaceStreetGraph.point_segment_distance(b, c, d))
	return least


# --- the steps -----------------------------------------------------------------------------------

func _draws(stream: String) -> PlaceKitDraws:
	return PlaceKitDraws.new(StableHash.stream_seed(_seed, StringName("town/" + stream)))


func _height(p: Vector2) -> float:
	return _field.height(p.x, p.y)


func _on_ground(p: Vector2) -> Vector3:
	return Vector3(p.x, _height(p), p.y)


func _lay_wall() -> void:
	var count: int = int(_knobs.wall_points)
	var draws: PlaceKitDraws = _draws("wall")
	var phase: float = draws.between(0.0, TAU / float(count))
	var base: float = draws.between(_knobs.wall_radius_min, _knobs.wall_radius_max)
	var rays: PackedVector2Array = PackedVector2Array()
	var level: float = 0.0
	for k: int in count:
		rays.append(Vector2.from_angle(phase + TAU * float(k) / float(count)))
		level += _height(_centre + rays[k] * base) / float(count)
	var radii: PackedFloat64Array = PackedFloat64Array()
	for k: int in count:
		var best: float = _knobs.wall_radius_min
		var off: float = INF
		var radius: float = _knobs.wall_radius_min
		while radius <= _knobs.wall_radius_max:
			var miss: float = absf(_height(_centre + rays[k] * radius) - level)
			if miss < off:
				off = miss
				best = radius
			radius += _knobs.wall_scan_step
		radii.append(best)
	for pass_number: int in int(_knobs.wall_smooth_passes):
		var smooth: PackedFloat64Array = PackedFloat64Array()
		for k: int in count:
			smooth.append((radii[(k + count - 1) % count] + 2.0 * radii[k] + radii[(k + 1) % count]) * 0.25)
		radii = smooth
	for k: int in count:
		_wall.append(_centre + rays[k] * radii[k])


func _place_gates() -> void:
	var count: int = _wall.size()
	var draws: PlaceKitDraws = _draws("gates")
	var spread: int = int(_knobs.gate_max) - int(_knobs.gate_min) + 1
	var gates: int = int(_knobs.gate_min) + mini(int(draws.next() * float(spread)), spread - 1)
	var first: float = draws.between(0.0, TAU)
	var jitter: float = deg_to_rad(_knobs.gate_jitter_deg)
	for g: int in gates:
		var bearing: float = first + TAU * float(g) / float(gates) + draws.between(-jitter, jitter)
		var index: int = posmod(roundi(bearing / (TAU / float(count))), count)
		while _gates.has(index):
			index = (index + 1) % count
		_gates.append(index)


# How far `p` is from the wall's line.
func _wall_distance(p: Vector2) -> float:
	var least: float = INF
	for k: int in _wall.size():
		least = minf(least, PlaceStreetGraph.point_segment_distance(p, _wall[k], _wall[(k + 1) % _wall.size()]))
	return least


func _inside(p: Vector2, margin: float) -> bool:
	return Geometry2D.is_point_in_polygon(p, _wall) and _wall_distance(p) >= margin


func _find_temple() -> void:
	var low: Vector2 = _wall[0]
	var high: Vector2 = _wall[0]
	for p: Vector2 in _wall:
		low = low.min(p)
		high = high.max(p)
	var step: float = _knobs.temple_scan_step
	var across: int = int((high.x - low.x) / step) + 1
	var down: int = int((high.y - low.y) / step) + 1
	var heights: PackedFloat64Array = _field.sample_grid(low.x, low.y, step, across, down)
	var best: float = -INF
	_temple = _centre
	for j: int in down:
		for i: int in across:
			if heights[j * across + i] <= best:
				continue
			var p: Vector2 = low + Vector2(float(i), float(j)) * step
			if _inside(p, _knobs.temple_inset):
				best = heights[j * across + i]
				_temple = p


func _place_crossing() -> void:
	var middle: Vector2 = Vector2.ZERO
	for p: Vector2 in _wall:
		middle += p / float(_wall.size())
	var toward: Vector2 = middle - _temple
	if toward.length() < 1.0:
		toward = Vector2.from_angle(_draws("crossing").between(0.0, TAU))
	toward = toward.normalized()
	var margin: float = _knobs.market_size + _knobs.wall_clear
	_cross = middle
	for turn: int in _wall.size():
		var swing: float = TAU / float(_wall.size()) * float((turn + 1) >> 1) * (1.0 if turn % 2 == 0 else -1.0)
		var spot: Vector2 = _temple + toward.rotated(swing) * _knobs.crossing_from_temple
		if _inside(spot, margin):
			_cross = spot
			break
	var out: Vector2 = (_wall[_gates[0]] - _cross).normalized()
	_blocks.append(footprint(_cross, out, _knobs.market_size * 0.5, _knobs.market_size * 0.5))
	_blocks.append(footprint(_temple, Vector2.DOWN, _knobs.temple_size * 0.5, _knobs.temple_size * 0.5))


# One main street's line from the crossing out to gate `gate`, bent for the least climb.
func _street(gate: Vector2) -> PackedVector2Array:
	var run: Vector2 = _cross - gate
	var straight: float = run.length()
	var aside: Vector2 = run.orthogonal().normalized()
	var pieces: int = maxi(CURVE_PIECES_LEAST, int(ceilf(straight / _knobs.street_step)) * 2)
	var keep_off: float = _knobs.temple_size * 0.5 * sqrt(2.0) + _knobs.street_width * 0.5 + _knobs.temple_clear
	var steps: int = int(_knobs.bend_steps)
	var best: PackedVector2Array = PackedVector2Array([gate, _cross])
	var best_cost: float = INF
	for push: int in range(-steps, steps + 1):
		var offset: float = float(push) / float(steps) * _knobs.bend_share * straight
		var control: Vector2 = gate + run * 0.5 + aside * offset
		var curve: PackedVector2Array = PackedVector2Array()
		var cost: float = _knobs.bend_weight * absf(offset)
		for i: int in pieces + 1:
			var t: float = float(i) / float(pieces)
			var p: Vector2 = gate.lerp(control, t).lerp(control.lerp(_cross, t), t)
			if i > 0:
				cost += absf(_height(p) - _height(curve[i - 1]))
			if p.distance_to(_temple) < keep_off or (i > 1 and not Geometry2D.is_point_in_polygon(p, _wall)):
				cost = INF
			curve.append(p)
		if PlaceStreetGraph.polyline_length(curve) > straight * _knobs.detour_limit:
			cost = INF
		if cost < best_cost:
			best_cost = cost
			best = curve
	best[0] = gate
	best[best.size() - 1] = _cross
	return _resample(best, _knobs.street_step, true)


# `line` as points one even step of about `step` apart along it; reversed when `turn` is true.
func _resample(line: PackedVector2Array, step: float, turn: bool) -> PackedVector2Array:
	var total: float = PlaceStreetGraph.polyline_length(line)
	var count: int = maxi(1, roundi(total / step))
	var out: PackedVector2Array = PackedVector2Array([line[0]])
	var at: int = 0
	var passed: float = 0.0
	for k: int in range(1, count):
		var want: float = total * float(k) / float(count)
		while passed + line[at].distance_to(line[at + 1]) < want:
			passed += line[at].distance_to(line[at + 1])
			at += 1
		out.append(line[at].lerp(line[at + 1], (want - passed) / line[at].distance_to(line[at + 1])))
	out.append(line[line.size() - 1])
	if turn:
		out.reverse()
	return out


func _lay_streets() -> void:
	for g: int in _gates.size():
		_graph.add_way(StringName("street_" + LETTERS[g]), _street(_wall[_gates[g]]), _knobs.street_width, false)
		_tags.append("main_" + LETTERS[g])
	var up: Vector2 = (_temple - _cross).normalized()
	var top: Vector2 = _temple - up * _knobs.temple_size * 0.5
	_graph.add_way(&"lane_temple", _resample(PackedVector2Array([_cross, top]), _knobs.street_step, false),
			_knobs.lane_width, true)
	_tags.append("temple")


func _lay_lanes() -> void:
	for g: int in _gates.size():
		var street: PackedVector2Array = _graph.way_points(g)
		var length: float = _graph.way_length(g)
		var pitch: float = length / float(street.size() - 1)
		var first_side: float = 1.0 if _draws("lanes/" + LETTERS[g]).next() < 0.5 else -1.0
		var number: int = 0
		while _knobs.lane_first + float(number) * _knobs.lane_spacing < length - _knobs.gate_clear:
			var tag: String = "lane_%s_%02d" % [LETTERS[g], number]
			var draws: PlaceKitDraws = _draws(tag)
			var along: float = _knobs.lane_first + float(number) * _knobs.lane_spacing \
					+ draws.between(-1.0, 1.0) * _knobs.lane_jitter
			var wanted: float = draws.between(_knobs.lane_length_min, _knobs.lane_length_max)
			var index: int = clampi(roundi(along / pitch), 1, street.size() - 2)
			var side: float = first_side * (1.0 if number % 2 == 0 else -1.0)
			number += 1
			var heading: Vector2 = (street[index + 1] - street[index - 1]).normalized().orthogonal() * side
			var lane: PackedVector2Array = PackedVector2Array([street[index]])
			var step: float = _knobs.street_step
			while float(lane.size()) * step <= wanted and _lane_may_reach(street[index] + heading * float(lane.size()) * step,
					g, float(lane.size()) * step):
				lane.append(street[index] + heading * float(lane.size()) * step)
			if float(lane.size() - 1) * step < _knobs.lane_length_min:
				continue
			_graph.add_way(StringName(tag), lane, _knobs.lane_width, true)
			_tags.append(tag)
			if float(lane.size() - 1) * step > _knobs.dead_end_limit:
				_landmarks.append(lane[lane.size() - 1])


# True when a lane off street `parent` may run on to `p`, `run` metres from its street.
func _lane_may_reach(p: Vector2, parent: int, run: float) -> bool:
	if not _inside(p, _knobs.wall_clear + _knobs.lane_width * 0.5):
		return false
	for index: int in _graph.way_count():
		var keep: float = _knobs.lane_clear if index != parent else minf(run * PARENT_SHARE, _knobs.lane_clear)
		if _graph.distance_to_way(index, p) < keep:
			return false
	for block: PackedVector2Array in _blocks:
		if footprint_segment_distance(block, p, p) < _knobs.lane_clear:
			return false
	for gate: int in _gates:
		if p.distance_to(_wall[gate]) < _knobs.gate_clear:
			return false
	return true


func _lay_lots() -> void:
	for size: StringName in SIZE_ORDER:
		var row: Dictionary = _houses.size_row(size)
		var half_front: float = float(row[&"front"]) * 0.5
		var half_depth: float = float(row[&"depth"]) * 0.5
		for way: int in _graph.way_count():
			var line: PackedVector2Array = _graph.way_points(way)
			var pitch: float = _graph.way_length(way) / float(line.size() - 1)
			var slots: int = int(_graph.way_length(way) / _knobs.lot_step)
			for side: int in SIDES.size():
				for slot: int in range(1, slots):
					var name: String = "house_%s_%s%02d" % [_tags[way], SIDE_LETTERS[side], slot]
					var draws: PlaceKitDraws = _draws("lot/%s/%s" % [name, size])
					if draws.next() >= _knobs.lot_chance(size):
						continue
					var wish: bool = draws.next() < _knobs.enterable_chance(size)
					var along: float = float(slot) * _knobs.lot_step / pitch
					var index: int = mini(int(along), line.size() - 2)
					var at: Vector2 = line[index].lerp(line[index + 1], along - float(index))
					var away: Vector2 = (line[index + 1] - line[index]).normalized().orthogonal() * SIDES[side]
					var lot: Lot = null
					if wish:
						lot = _lot(way, at, away, _to_axis(-away), half_front, half_depth)
					if lot == null:
						wish = false
						lot = _lot(way, at, away, -away, half_front, half_depth)
					if lot == null:
						continue
					lot.name = StringName(name)
					lot.size = size
					lot.wish = wish
					_lots.append(lot)


# The place axis nearest `facing`.
func _to_axis(facing: Vector2) -> Vector2:
	if absf(facing.x) >= absf(facing.y):
		return Vector2(signf(facing.x), 0.0)
	return Vector2(0.0, signf(facing.y))


# A lot off way `way` at `at`, standing `away` from it and facing `facing`; null when it does not
# fit there.
func _lot(way: int, at: Vector2, away: Vector2, facing: Vector2, half_front: float, half_depth: float) -> Lot:
	var right: Vector2 = Vector2(facing.y, -facing.x)
	var reach: float = absf(away.dot(facing)) * half_depth + absf(away.dot(right)) * half_front
	var lot: Lot = Lot.new()
	lot.centre = at + away * (_graph.way_width(way) * 0.5 + _knobs.lot_setback + reach)
	lot.facing = facing
	lot.corners = footprint(lot.centre, facing, half_front, half_depth)
	lot.radius = Vector2(half_front, half_depth).length()
	if not Geometry2D.is_point_in_polygon(lot.centre, _wall):
		return null
	var low: float = INF
	var high: float = -INF
	for corner: Vector2 in lot.corners:
		if not _inside(corner, _knobs.wall_clear):
			return null
		low = minf(low, _height(corner))
		high = maxf(high, _height(corner))
	if high - low > _knobs.lot_rise_max:
		return null
	for gate: int in _gates:
		if _wall[gate].distance_to(lot.centre) < _knobs.gate_clear + lot.radius:
			return null
	for mark: Vector2 in _landmarks:
		if footprint_segment_distance(lot.corners, mark, mark) < _knobs.landmark_clear:
			return null
	for block: PackedVector2Array in _blocks:
		if footprint_distance(lot.corners, block) < _knobs.footprint_gap:
			return null
	for other: Lot in _lots:
		if other.centre.distance_to(lot.centre) < other.radius + lot.radius + _knobs.footprint_gap \
				and footprint_distance(lot.corners, other.corners) < _knobs.footprint_gap:
			return null
	var front: float = INF
	for index: int in _graph.way_count():
		var line: PackedVector2Array = _graph.way_points(index)
		var keep: float = _graph.way_width(index) * 0.5 + _knobs.street_clear
		var near: float = keep + lot.radius + _knobs.street_step
		for i: int in line.size() - 1:
			if line[i].distance_to(lot.centre) > near:
				continue
			if footprint_segment_distance(lot.corners, line[i], line[i + 1]) < keep:
				return null
			if index == way:
				for k: int in FRONT_SAMPLES + 1:
					front = minf(front, PlaceStreetGraph.point_segment_distance(
							lot.corners[0].lerp(lot.corners[1], float(k) / float(FRONT_SAMPLES)), line[i], line[i + 1]))
	if front - _graph.way_width(way) * 0.5 > _knobs.frontage_reach:
		return null
	return lot


# A mark's stand at `p` on the ground, its z axis along `facing`.
func _stand(p: Vector2, facing: Vector2) -> Transform3D:
	var z: Vector3 = Vector3(facing.x, 0.0, facing.y)
	return Transform3D(Basis(Vector3(z.z, 0.0, -z.x), Vector3.UP, z), _on_ground(p))


func _line(line_name: StringName, points: PackedVector2Array) -> PlaceLayoutItem:
	var out: PackedVector3Array = PackedVector3Array()
	for p: Vector2 in points:
		out.append(_on_ground(p))
	return PlaceLayoutItem.line(line_name, out)


func _write_items(town: Town) -> void:
	var items: Array[PlaceLayoutItem] = town.items
	var count: int = _wall.size()
	var loop: PackedVector2Array = _wall.duplicate()
	loop.append(_wall[0])
	items.append(_line(&"wall_circuit", loop))
	var gate_towers: PackedVector2Array = PackedVector2Array()
	for g: int in _gates.size():
		var at: Vector2 = _wall[_gates[g]]
		var out: Vector2 = (at - _centre).normalized()
		items.append(PlaceLayoutItem.mark(StringName("gate_" + LETTERS[g]), PlaceMark.Role.PLACEMENT, &"gate",
				_stand(at, out), {"width": _knobs.street_width}))
		var beside: Array[Vector2] = [_wall[(_gates[g] + 1) % count], _wall[(_gates[g] + count - 1) % count]]
		for side: int in 2:
			var tower: Vector2 = at + (beside[side] - at).normalized() * _knobs.gate_tower_offset
			gate_towers.append(tower)
			items.append(PlaceLayoutItem.mark(StringName("tower_gate_%s_%s" % [LETTERS[g], SIDE_LETTERS[side]]),
					PlaceMark.Role.PLACEMENT, &"tower", _stand(tower, out)))
	for k: int in range(0, count, int(_knobs.tower_every)):
		var clear: bool = true
		for tower: Vector2 in gate_towers:
			clear = clear and tower.distance_to(_wall[k]) >= _knobs.tower_clear
		if clear:
			items.append(PlaceLayoutItem.mark(StringName("tower_wall_%02d" % k), PlaceMark.Role.PLACEMENT, &"tower",
					_stand(_wall[k], (_wall[k] - _centre).normalized())))
	var first: Vector2 = _wall[_gates[0]]
	var inward: Vector2 = (_graph.way_points(0)[_graph.way_points(0).size() - 2] - first).normalized()
	items.append(PlaceLayoutItem.mark(&"start", PlaceMark.Role.ANCHOR, &"start",
			_stand(first + inward * _knobs.start_inset, inward)))
	items.append(PlaceLayoutItem.mark(&"temple", PlaceMark.Role.PLACEMENT, &"temple",
			_stand(_temple, Vector2.DOWN), {"size": _knobs.temple_size}))
	items.append(PlaceLayoutItem.mark(&"market", PlaceMark.Role.ANCHOR, &"market",
			_stand(_cross, (_wall[_gates[0]] - _cross).normalized()), {"size": _knobs.market_size}))
	for way: int in _graph.way_count():
		items.append(_line(_graph.way_name(way), _graph.way_points(way)))
	for way: int in _graph.way_count():
		var end: Vector2 = _graph.way_points(way)[_graph.way_points(way).size() - 1]
		if _landmarks.has(end):
			items.append(PlaceLayoutItem.mark(StringName("landmark_" + _tags[way]), PlaceMark.Role.PLACEMENT,
					&"landmark", _stand(end, (_graph.way_points(way)[0] - end).normalized())))
	for lot: Lot in _lots:
		items.append(PlaceLayoutItem.mark(lot.name, PlaceMark.Role.PLACEMENT, &"house", _stand(lot.centre, lot.facing),
				{"size": String(lot.size), "enterable": false}))


# Keeps the wishes largest first up to `enterable_max`, then drops the smallest while the rooms
# need more light layers than `layer_cap` by story 009's rule, and says each cut.
func _cap_enterable(town: Town, reach: float, slack: float) -> void:
	var wished: Array[PlaceLayoutItem] = []
	for i: int in _lots.size():
		if _lots[i].wish:
			wished.append(town.items[town.items.size() - _lots.size() + i])
	town.enterable_wanted = wished.size()
	var keep: int = mini(wished.size(), int(_knobs.enterable_max))
	if keep < wished.size():
		town.notes.append("town: %d houses asked to be enterable; enterable_max keeps the %d largest" % [wished.size(), keep])
	if reach < 0.0 and keep > 0:
		town.notes.append("town: enterable lowered from %d to 0: room_light_reach_max is null, so rooms cannot share light layers" % keep)
		keep = 0
	for i: int in keep:
		wished[i].settings["enterable"] = true
	var asked: int = keep
	town.layers = _layers(town.items, reach, slack)
	var over: int = town.layers
	while town.layers > int(_knobs.layer_cap) and keep > 0:
		keep -= 1
		wished[keep].settings["enterable"] = false
		town.layers = _layers(town.items, reach, slack)
	if keep < asked:
		town.notes.append("town: enterable lowered from %d to %d: their rooms need %d light layers by story 009's rule, over the cap of %d"
				% [asked, keep, over, int(_knobs.layer_cap)])
	town.enterable = keep


func _layers(items: Array[PlaceLayoutItem], reach: float, slack: float) -> int:
	var rooms: Array[RoomInfo] = []
	var openings: Array[OpeningInfo] = []
	rooms_of(items, _houses, rooms, openings)
	if rooms.size() < 2:
		return 0
	return PlaceRoomLayers.colour(rooms, openings, reach, slack, PackedStringArray(), PackedStringArray())
