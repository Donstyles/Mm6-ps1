## Place pipeline story 057: `PlaceTownGenerator.generate_town` makes a town from a street graph.
## The story's five criteria are checked over 20 seeds on each of two grounds (lead ruling 6): a
## single hill, and a ridge with a saddle (the town's centre set off the saddle). The checks read
## only the returned items, the town knobs' criteria figures and the house kit's footprints; the
## geometry is measured here, not with the generator's own helpers.
extends "res://tests/support/test_case.gd"

const FIRST_SEED: int = 5701
const SEEDS: int = 20
const GROUNDS: Array[StringName] = [&"hill", &"ridge"]
## The ridge town's centre, off the saddle.
const RIDGE_CENTRE: Vector2 = Vector2(25.0, 0.0)
## Slack on a measured distance, metres.
const SLACK: float = 1e-3
## How close two heights are to be one height, metres.
const LEVEL: float = 0.02
## The lattice the test looks for the highest ground on, and measures round the temple on, metres.
const LATTICE: float = 1.0
const FINE: float = 0.5
## Story 009's R and S, as shipped (`render_knobs.json`, `place_light_knobs.json`).
const REACH: float = 12.0
const BOX_SLACK: float = 0.5
## The cap the forced run is given, so the generator must lower `enterable`.
const FORCED_CAP: int = 3
## The most enterable houses the forced run keeps before the layers are counted.
const FORCED_MAX: int = 30

var _made: Dictionary[String, PlaceTownGenerator.Town] = {}
var _fields: Dictionary[StringName, PlaceHeightField] = {}


# --- criterion 1 ---------------------------------------------------------------------------------

func test_every_gate_is_joined_by_the_main_streets_and_the_market_sits_at_their_crossing() -> void:
	var knobs: PlaceTownKnobs = _knobs()
	var counts: Dictionary[int, bool] = {}
	for ground: StringName in GROUNDS:
		for place_seed: int in range(FIRST_SEED, FIRST_SEED + SEEDS):
			var where: String = "%s seed %d" % [ground, place_seed]
			var items: Array[PlaceLayoutItem] = _town(ground, place_seed).items
			var gates: Array[PlaceLayoutItem] = _marks(items, &"gate")
			counts[gates.size()] = true
			assert_true(gates.size() >= 2 and gates.size() <= 4, "%s: 2 to 4 gates, not %d" % [where, gates.size()])
			var wall: PackedVector2Array = _plan(_named(items, &"wall_circuit").points)
			assert_eq(wall[0], wall[wall.size() - 1], "%s: the wall circuit is closed" % where)
			var streets: PlaceStreetGraph = _graph(items, ["street_"])
			var crossing: Vector2 = streets.way_points(0)[0]
			for gate: PlaceLayoutItem in gates:
				var at: Vector2 = _flat(gate.transform.origin)
				assert_le(_line_distance(at, wall), SLACK, "%s: %s stands on the wall" % [where, gate.name])
				assert_true(is_finite(streets.route_length(at, _flat(gates[0].transform.origin))),
						"%s: %s is joined to gate_a by the main streets" % [where, gate.name])
				assert_true(is_finite(streets.route_length(at, crossing)),
						"%s: %s is joined to the crossing by the main streets" % [where, gate.name])
			for way: int in streets.way_count():
				assert_eq(streets.way_points(way)[0], crossing, "%s: %s meets the others at one crossing" % [where,
						streets.way_name(way)])
			assert_eq(streets.way_count(), gates.size(), "%s: one main street a gate" % where)
			var market: PlaceLayoutItem = _named(items, &"market")
			assert_le(_flat(market.transform.origin).distance_to(crossing), knobs.market_reach,
					"%s: the market is within %s m of the crossing" % [where, knobs.market_reach])
			assert_almost_eq(_flat(_named(items, &"start").transform.origin).distance_to(_flat(gates[0].transform.origin)),
					knobs.start_inset, SLACK, "%s: the start stands just inside the first gate" % where)
			assert_true(_marks(items, &"tower").size() >= gates.size() * 2, "%s: towers at the gates" % where)
	assert_true(counts.size() >= 2, "the seeds give more than one gate count: %s" % [counts.keys()])
	assert_almost_eq(knobs.market_reach, 5.0, 0.0, "the criterion's 5 m")


func test_the_temple_stands_within_3_m_of_the_highest_ground_inside_the_wall() -> void:
	var knobs: PlaceTownKnobs = _knobs()
	for ground: StringName in GROUNDS:
		var field: PlaceHeightField = _field(ground)
		for place_seed: int in range(FIRST_SEED, FIRST_SEED + SEEDS):
			var where: String = "%s seed %d" % [ground, place_seed]
			var items: Array[PlaceLayoutItem] = _town(ground, place_seed).items
			var wall: PackedVector2Array = _plan(_named(items, &"wall_circuit").points)
			var temple: Vector2 = _flat(_named(items, &"temple").transform.origin)
			assert_true(Geometry2D.is_point_in_polygon(temple, wall), "%s: the temple is inside the wall" % where)
			# The highest ground at least `temple_inset` inside the wall, on the test's own lattice.
			var low: Vector2 = wall[0]
			var high: Vector2 = wall[0]
			for p: Vector2 in wall:
				low = low.min(p)
				high = high.max(p)
			var top: float = -INF
			var x: float = low.x + LATTICE * 0.5
			while x < high.x:
				var z: float = low.y + LATTICE * 0.5
				while z < high.y:
					var h: float = field.height(x, z)
					if h > top and Geometry2D.is_point_in_polygon(Vector2(x, z), wall) \
							and _line_distance(Vector2(x, z), wall) >= knobs.temple_inset:
						top = h
					z += LATTICE
				x += LATTICE
			# The highest ground within the criterion's reach of the temple.
			var near: float = -INF
			var steps: int = int(knobs.temple_reach / FINE)
			for i: int in range(-steps, steps + 1):
				for j: int in range(-steps, steps + 1):
					var off: Vector2 = Vector2(float(i), float(j)) * FINE
					if off.length() <= knobs.temple_reach:
						near = maxf(near, field.height(temple.x + off.x, temple.y + off.y))
			assert_ge(near, top - LEVEL, "%s: the highest ground inside the wall (%.2f m) is within %s m of the temple (%.2f m there)"
					% [where, top, knobs.temple_reach, near])
	assert_almost_eq(knobs.temple_reach, 3.0, 0.0, "the criterion's 3 m")


# --- criterion 2 ---------------------------------------------------------------------------------

func test_each_house_fronts_a_way_within_3_m_keeps_1_5_m_from_the_next_and_overlaps_no_way() -> void:
	var knobs: PlaceTownKnobs = _knobs()
	var sizes: Dictionary[String, int] = {}
	for ground: StringName in GROUNDS:
		for place_seed: int in range(FIRST_SEED, FIRST_SEED + SEEDS):
			var where: String = "%s seed %d" % [ground, place_seed]
			var items: Array[PlaceLayoutItem] = _town(ground, place_seed).items
			var ways: PlaceStreetGraph = _graph(items, ["street_", "lane_"])
			var houses: Array[PlaceLayoutItem] = _marks(items, &"house")
			assert_true(houses.size() >= 15, "%s: a town of houses, not %d" % [where, houses.size()])
			var rects: Array[PackedVector2Array] = []
			for house: PlaceLayoutItem in houses:
				sizes[str(house.settings["size"])] = int(sizes.get(str(house.settings["size"]), 0)) + 1
				var rect: PackedVector2Array = _footprint(house)
				rects.append(rect)
				var front: float = INF
				for k: int in 9:
					front = minf(front, ways.distance_to_edge(rect[0].lerp(rect[1], float(k) / 8.0)))
				assert_le(front, knobs.frontage_reach + SLACK, "%s: %s's front is %.2f m from a way" % [where, house.name, front])
				for way: int in ways.way_count():
					var line: PackedVector2Array = ways.way_points(way)
					var least: float = INF
					for i: int in line.size() - 1:
						if line[i].distance_to(_flat(house.transform.origin)) < 20.0:
							least = minf(least, _rect_segment(rect, line[i], line[i + 1]))
					assert_ge(least, ways.way_width(way) * 0.5 - SLACK, "%s: %s overlaps %s (%.2f m from its middle)"
							% [where, house.name, ways.way_name(way), least])
			for i: int in rects.size():
				for j: int in range(i + 1, rects.size()):
					if rects[i][0].distance_to(rects[j][0]) > 40.0:
						continue
					var gap: float = _rect_rect(rects[i], rects[j])
					assert_ge(gap, knobs.footprint_gap - SLACK, "%s: %s and %s are %.2f m apart" % [where, houses[i].name,
							houses[j].name, gap])
	assert_eq(sizes.size(), 3, "small, medium and large houses are all laid: %s" % sizes)
	assert_almost_eq(knobs.frontage_reach, 3.0, 0.0, "the criterion's 3 m")
	assert_almost_eq(knobs.footprint_gap, 1.5, 0.0, "the criterion's 1.5 m")


# --- criterion 3 ---------------------------------------------------------------------------------

func test_each_gate_reaches_the_market_within_1_5_times_straight_and_no_lane_dead_ends_past_25_m_without_a_landmark() -> void:
	var knobs: PlaceTownKnobs = _knobs()
	var lanes: int = 0
	var landmarks: int = 0
	for ground: StringName in GROUNDS:
		for place_seed: int in range(FIRST_SEED, FIRST_SEED + SEEDS):
			var where: String = "%s seed %d" % [ground, place_seed]
			var items: Array[PlaceLayoutItem] = _town(ground, place_seed).items
			var ways: PlaceStreetGraph = _graph(items, ["street_", "lane_"])
			var market: Vector2 = ways.way_points(0)[0]
			var gates: Array[Vector2] = []
			for gate: PlaceLayoutItem in _marks(items, &"gate"):
				var at: Vector2 = _flat(gate.transform.origin)
				gates.append(at)
				var ratio: float = ways.route_length(at, market) / at.distance_to(market)
				assert_le(ratio, knobs.detour_limit, "%s: %s's route to the market is %.3f times the straight distance"
						% [where, gate.name, ratio])
			var temple: Vector2 = _flat(_named(items, &"temple").transform.origin)
			for dead: PlaceStreetGraph.DeadEnd in ways.dead_ends():
				if gates.has(dead.at):
					continue
				lanes += 1
				var marked: bool = dead.at.distance_to(temple) <= knobs.temple_size
				for mark: PlaceLayoutItem in _marks(items, &"landmark"):
					marked = marked or _flat(mark.transform.origin).distance_to(dead.at) <= SLACK
				landmarks += 1 if marked and dead.length > knobs.dead_end_limit else 0
				assert_true(dead.length <= knobs.dead_end_limit or marked, "%s: %s dead-ends after %.1f m with no landmark"
						% [where, dead.way, dead.length])
	assert_true(lanes >= GROUNDS.size() * SEEDS * 2, "the towns have lanes: %d" % lanes)
	assert_true(landmarks > 0, "some long lane ends in a landmark")
	assert_almost_eq(knobs.detour_limit, 1.5, 0.0, "the criterion's 1.5")
	assert_almost_eq(knobs.dead_end_limit, 25.0, 0.0, "the criterion's 25 m")


# --- criterion 4 ---------------------------------------------------------------------------------

func test_the_enterable_houses_need_at_most_18_layers_or_the_generator_lowers_enterable_and_says_so() -> void:
	var knobs: PlaceTownKnobs = _knobs()
	var entered: int = 0
	for ground: StringName in GROUNDS:
		for place_seed: int in range(FIRST_SEED, FIRST_SEED + SEEDS):
			var where: String = "%s seed %d" % [ground, place_seed]
			var town: PlaceTownGenerator.Town = _town(ground, place_seed)
			var count: int = _enterable(town.items).size()
			entered += count
			assert_eq(count, town.enterable, "%s: the town says how many houses are enterable" % where)
			assert_le(count, knobs.enterable_max, "%s: at most enterable_max enterable houses" % where)
			assert_le(_layers(town.items), PlaceRoomLayers.LAYER_COUNT, "%s: at most 18 light layers" % where)
			if town.enterable_wanted > count:
				assert_true(" ".join(town.notes).contains("enterable"), "%s: the cut is said: %s" % [where, town.notes])
			for house: PlaceLayoutItem in _enterable(town.items):
				var z: Vector3 = house.transform.basis.z
				assert_true(absf(z.x) == 1.0 or absf(z.z) == 1.0, "%s: enterable %s faces along a place axis" % [where, house.name])
	assert_true(entered > 0, "some houses are enterable")
	assert_eq(PlaceRoomLayers.LAYER_COUNT, 18, "the criterion's 18")

	# Forced over a cap: every house wishes to be enterable, and three layers are all there are.
	var forced: PlaceTownKnobs = _knobs()
	for size: StringName in PlaceKitHouseKnobs.SIZES:
		forced.set_lot(size, forced.lot_chance(size), 1.0)
	forced.enterable_max = float(FORCED_MAX)
	forced.layer_cap = float(FORCED_CAP)
	var town: PlaceTownGenerator.Town = PlaceTownGenerator.generate(FIRST_SEED, _field(&"hill"),
			{"knobs": forced, "light_reach": REACH, "box_slack": BOX_SLACK})
	assert_true(town.enterable_wanted > FORCED_MAX, "the forced town wishes for more than enterable_max: %d" % town.enterable_wanted)
	assert_true(town.enterable < FORCED_MAX, "the generator lowered enterable under the %d kept: %d" % [FORCED_MAX, town.enterable])
	assert_eq(_enterable(town.items).size(), town.enterable, "the marks agree with what the town says")
	assert_le(_layers(town.items), FORCED_CAP, "the rooms left need at most the cap's layers")
	var said: String = "\n".join(town.notes)
	assert_true(said.contains("enterable lowered from %d to %d" % [FORCED_MAX, town.enterable]) and said.contains("cap of %d" % FORCED_CAP),
			"the generator says it lowered enterable: %s" % said)
	var large: Dictionary[String, int] = {"in": 0, "out": 0}
	for house: PlaceLayoutItem in _marks(town.items, &"house"):
		var z: Vector3 = house.transform.basis.z
		if house.settings["size"] == "large" and (absf(z.x) == 1.0 or absf(z.z) == 1.0):
			large["in" if house.settings["enterable"] else "out"] += 1
		elif house.settings["enterable"]:
			assert_eq(large["out"], 0, "a smaller house is enterable only when every large one on the axes is")


# --- criterion 5 ---------------------------------------------------------------------------------

func test_the_same_seed_gives_identical_items_with_names_from_place_and_another_seed_does_not() -> void:
	for ground: StringName in GROUNDS:
		var again: PlaceTownGenerator.Town = PlaceTownGenerator.generate(FIRST_SEED, _field(ground), _params(ground))
		var first: PackedStringArray = _written(_town(ground, FIRST_SEED).items)
		assert_false(first.is_empty(), "%s: the town has items" % ground)
		assert_eq(_written(again.items), first, "%s: the same seed gives identical items" % ground)
		assert_ne(_written(_town(ground, FIRST_SEED + 1).items), first, "%s: another seed is another town" % ground)
		var seen: Dictionary[StringName, bool] = {}
		for item: PlaceLayoutItem in again.items:
			assert_false(seen.has(item.name), "%s: '%s' is named once" % [ground, item.name])
			seen[item.name] = true
			if item.what == PlaceLayoutItem.What.MARK and item.kind == &"house":
				var parts: PackedStringArray = String(item.name).split("_")
				var last: String = parts[parts.size() - 1]
				assert_true(last.length() >= 3 and (last[0] == "l" or last[0] == "r") and last.substr(1).is_valid_int(),
						"%s: '%s' ends in its side and place along its way" % [ground, item.name])
				assert_true(seen.has(StringName("street_" + parts[2])) or seen.has(StringName("_".join(parts.slice(1, parts.size() - 1)))),
						"%s: '%s' is named for its way" % [ground, item.name])


func test_a_knobs_file_out_of_the_rulings_range_is_refused_by_name() -> void:
	var top: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceTownKnobs.FILE))
	var problems: PackedStringArray = PackedStringArray()
	assert_not_null(PlaceTownKnobs.from_dict(top.duplicate(true), problems), "the shipped file reads")
	assert_eq(problems, PackedStringArray(), "the shipped file has no fault")
	var five: Dictionary = top.duplicate(true)
	five["town"]["gate_max"] = 5
	assert_null(PlaceTownKnobs.from_dict(five, problems), "five gates are refused")
	var wide: Dictionary = top.duplicate(true)
	wide["town"]["layer_cap"] = 19
	assert_null(PlaceTownKnobs.from_dict(wide, problems), "nineteen layers are refused")
	var missing: Dictionary = top.duplicate(true)
	missing["town"].erase("footprint_gap")
	missing["lots"].erase("large")
	assert_null(PlaceTownKnobs.from_dict(missing, problems), "a missing figure is refused")
	assert_eq(problems, PackedStringArray(["place_town_knobs: 'gate_min' to 'gate_max' is not within 2 to 4",
			"place_town_knobs: 'layer_cap' is over the 18 room layers there are",
			"place_town_knobs: 'footprint_gap' is missing or not a number", "place_town_knobs: lots has no 'large' row"]),
			"each fault names its field")


# --- helpers -------------------------------------------------------------------------------------

func _knobs() -> PlaceTownKnobs:
	var problems: PackedStringArray = PackedStringArray()
	return PlaceTownKnobs.read_file(PlaceTownKnobs.FILE, problems)


func _house_knobs() -> PlaceKitHouseKnobs:
	var problems: PackedStringArray = PackedStringArray()
	return PlaceKitHouseKnobs.read_file(PlaceKitHouseKnobs.FILE, problems)


func _seeds() -> Callable:
	return func(seed_name: StringName) -> int: return StableHash.stream_seed(FIRST_SEED, seed_name)


# The two grounds: a single hill, and a ridge with a saddle cut through it.
func _field(ground: StringName) -> PlaceHeightField:
	if _fields.has(ground):
		return _fields[ground]
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)
	var shapes: Array[PlaceTerrainShape] = []
	if ground == &"hill":
		shapes.append(PlaceTerrainShape.from_settings(&"hill", PackedVector3Array([Vector3(-4, 0, 0), Vector3(4, 0, 0)]),
				{"shape": "ridge", "width": 220.0, "height": 18.0, "falloff": 1.0}, knobs, _seeds(), problems))
	else:
		shapes.append(PlaceTerrainShape.from_settings(&"spine", PackedVector3Array([Vector3(-160, 0, 0),
				Vector3(160, 0, 0)]), {"shape": "ridge", "width": 150.0, "height": 16.0, "falloff": 1.0}, knobs, _seeds(), problems))
		shapes.append(PlaceTerrainShape.from_settings(&"notch", PackedVector3Array([Vector3(0, 0, -60), Vector3(0, 0, 60)]),
				{"shape": "pass", "width": 30.0, "height": 9.0, "falloff": 0.5}, knobs, _seeds(), problems))
	assert_eq(problems, PackedStringArray(), "the %s ground builds clean" % ground)
	_fields[ground] = PlaceHeightField.new(shapes, knobs, 0.0, _seeds())
	return _fields[ground]


func _params(ground: StringName) -> Dictionary:
	var params: Dictionary = {"light_reach": REACH, "box_slack": BOX_SLACK}
	if ground == &"ridge":
		params["centre"] = RIDGE_CENTRE
	return params


# The town of `place_seed` on `ground`, made once a test and kept: the generator is pure.
func _town(ground: StringName, place_seed: int) -> PlaceTownGenerator.Town:
	var key: String = "%s/%d" % [ground, place_seed]
	if not _made.has(key):
		_made[key] = PlaceTownGenerator.generate(place_seed, _field(ground), _params(ground))
		assert_eq(_made[key].problems, PackedStringArray(), "%s generates with no fault" % key)
	return _made[key]


func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _plan(points: PackedVector3Array) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for p: Vector3 in points:
		out.append(_flat(p))
	return out


func _named(items: Array[PlaceLayoutItem], item_name: StringName) -> PlaceLayoutItem:
	for item: PlaceLayoutItem in items:
		if item.name == item_name:
			return item
	fail("no item '%s'" % item_name)
	return PlaceLayoutItem.new()


func _marks(items: Array[PlaceLayoutItem], kind: StringName) -> Array[PlaceLayoutItem]:
	var out: Array[PlaceLayoutItem] = []
	for item: PlaceLayoutItem in items:
		if item.what == PlaceLayoutItem.What.MARK and item.kind == kind:
			out.append(item)
	return out


func _enterable(items: Array[PlaceLayoutItem]) -> Array[PlaceLayoutItem]:
	var out: Array[PlaceLayoutItem] = []
	for house: PlaceLayoutItem in _marks(items, &"house"):
		if house.settings["enterable"]:
			out.append(house)
	return out


# The graph of the lines whose names begin with one of `heads`, at the knobs' widths.
func _graph(items: Array[PlaceLayoutItem], heads: Array[String]) -> PlaceStreetGraph:
	var knobs: PlaceTownKnobs = _knobs()
	var graph: PlaceStreetGraph = PlaceStreetGraph.new()
	for item: PlaceLayoutItem in items:
		if item.what != PlaceLayoutItem.What.LINE:
			continue
		for head: String in heads:
			if String(item.name).begins_with(head):
				var lane: bool = head == "lane_"
				graph.add_way(item.name, _plan(item.points), knobs.lane_width if lane else knobs.street_width, lane)
	return graph


# A house mark's footprint from the kit's own figures; its first two corners are its front.
func _footprint(house: PlaceLayoutItem) -> PackedVector2Array:
	var row: Dictionary = _house_knobs_row(str(house.settings["size"]))
	var front: Vector2 = _flat(house.transform.basis.z) * float(row[&"depth"]) * 0.5
	var side: Vector2 = _flat(house.transform.basis.x) * float(row[&"front"]) * 0.5
	var at: Vector2 = _flat(house.transform.origin)
	return PackedVector2Array([at + front + side, at + front - side, at - front - side, at - front + side])


var _rows: Dictionary[String, Dictionary] = {}

func _house_knobs_row(size: String) -> Dictionary:
	if _rows.is_empty():
		var kit: PlaceKitHouseKnobs = _house_knobs()
		for each: StringName in PlaceKitHouseKnobs.SIZES:
			_rows[String(each)] = kit.size_row(each)
	return _rows[size]


func _line_distance(p: Vector2, line: PackedVector2Array) -> float:
	var least: float = INF
	for i: int in line.size() - 1:
		least = minf(least, PlaceStreetGraph.point_segment_distance(p, line[i], line[i + 1]))
	return least


# The least distance between a footprint and a segment; 0 when they cross.
func _rect_segment(rect: PackedVector2Array, a: Vector2, b: Vector2) -> float:
	if not Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([a, b]), rect).is_empty():
		return 0.0
	var loop: PackedVector2Array = rect.duplicate()
	loop.append(rect[0])
	var least: float = minf(_line_distance(a, loop), _line_distance(b, loop))
	for corner: Vector2 in rect:
		least = minf(least, PlaceStreetGraph.point_segment_distance(corner, a, b))
	return least


# The least distance between two footprints; 0 when they overlap.
func _rect_rect(a: PackedVector2Array, b: PackedVector2Array) -> float:
	if not Geometry2D.intersect_polygons(a, b).is_empty():
		return 0.0
	var loop_a: PackedVector2Array = a.duplicate()
	loop_a.append(a[0])
	var loop_b: PackedVector2Array = b.duplicate()
	loop_b.append(b[0])
	var least: float = INF
	for i: int in 4:
		least = minf(least, minf(_line_distance(a[i], loop_b), _line_distance(b[i], loop_a)))
	return least


# The light layers the enterable houses' rooms need by story 009's rule.
func _layers(items: Array[PlaceLayoutItem]) -> int:
	var rooms: Array[RoomInfo] = []
	var openings: Array[OpeningInfo] = []
	PlaceTownGenerator.rooms_of(items, _house_knobs(), rooms, openings)
	if rooms.size() < 2:
		return 0
	return PlaceRoomLayers.colour(rooms, openings, REACH, BOX_SLACK, PackedStringArray(), PackedStringArray())


# Every item written out in full, one line each.
func _written(items: Array[PlaceLayoutItem]) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for item: PlaceLayoutItem in items:
		out.append("%d %s %d %s %s %s %s %s" % [item.what, item.name, item.role, item.kind, var_to_str(item.transform),
				var_to_str(item.settings), item.needs_id, var_to_str(item.points)])
	return out
