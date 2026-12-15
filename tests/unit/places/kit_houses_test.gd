## Place pipeline story 047: houses come in three sizes within 1,200, 2,500 and 4,500 triangles,
## their footprints within 0.5 m of 4 by 5, 6 by 8 and 9 by 12 m; their roofs are boards at least
## 0.05 m thick (never a one-face sheet) on rafters, with at least 0.3 m of eaves; an enterable house
## is a room ending at its inner faces with an opening at its door and every lit triangle in a room,
## and one not entered adds no room; two houses of one size with different names differ in seeded
## detail and share a footprint. Every figure read here is the shipped data's
## (`place_kit_house_knobs.json`, `place_kit_budgets.json`); the story's own figures are below.
extends "res://tests/support/test_case.gd"

## The story's figures.
const BUDGET: Dictionary = {&"small": 1200, &"medium": 2500, &"large": 4500}
const SIZE: Dictionary = {&"small": Vector2(4.0, 5.0), &"medium": Vector2(6.0, 8.0), &"large": Vector2(9.0, 12.0)}
const FOOTPRINT_TOLERANCE: float = 0.5
const BOARD_LEAST: float = 0.05
const EAVE_LEAST: float = 0.3
## Two houses share a footprint when its sides agree within this, metres (the dressed stones' and
## the faces' seeded push).
const SHARED_TOLERANCE: float = 0.1
## Triangles wholly under this height, metres, are the footprint's.
const FOOT_BAND: float = 0.5
## How near a face must lie to a room box's side to stand on it, metres.
const ON_FACE: float = 0.002
## The room check's figures (`place_light_knobs.json`: `room_box_slack`, `room_nudge`) and cell.
const SLACK: float = 0.5
const NUDGE: float = 0.05
const CELL: float = 64.0
const STREET: StringName = &"street"
const NAMES: Array[StringName] = [&"town/row/house_a", &"town/row/house_b", &"town/row/house_c"]
const COVERINGS: Array[StringName] = [&"slab", &"thatch"]


# --- budgets and footprints (criterion 1) --------------------------------------------------------

func test_each_size_with_either_roof_either_way_in_is_within_its_budget() -> void:
	for size: StringName in SIZE:
		var most: int = 0
		for covering: StringName in COVERINGS:
			for enterable: bool in [false, true]:
				for house_name: StringName in NAMES:
					var made: Dictionary = _house(size, enterable, house_name, covering)
					most = maxi(most, int(made["count"]))
					assert_eq(made["builder"].check(), PackedStringArray(),
							"%s %s %s enterable %s: built clean" % [size, covering, house_name, enterable])
		assert_le(most, int(BUDGET[size]), "%s: at most %d triangles against %d" % [size, most, BUDGET[size]])


func test_each_size_footprint_matches_its_size_within_half_a_metre() -> void:
	for size: StringName in SIZE:
		for enterable: bool in [false, true]:
			var made: Dictionary = _house(size, enterable, NAMES[0], &"slab")
			var foot: Rect2 = _footprint(made["builder"])
			var want: Vector2 = SIZE[size]
			assert_almost_eq(foot.size.x, want.x, FOOTPRINT_TOLERANCE, "%s: %.3f m across" % [size, foot.size.x])
			assert_almost_eq(foot.size.y, want.y, FOOTPRINT_TOLERANCE, "%s: %.3f m deep" % [size, foot.size.y])
			assert_almost_eq(foot.get_center().length(), 0.0, FOOTPRINT_TOLERANCE, "%s: centred on its mark" % size)


# --- the roof (criterion 2) -----------------------------------------------------------------------

func test_every_roof_board_is_at_least_5_cm_thick_with_a_top_and_an_underside() -> void:
	for size: StringName in SIZE:
		for covering: StringName in COVERINGS:
			var made: Dictionary = _house(size, false, NAMES[0], covering)
			var triangles: Array[BuilderTriangle] = made["builder"].triangles()
			var boards: Array[Dictionary] = (made["house"] as PlaceKitHouse).roof_piece().boards()
			assert_true(boards.size() > 0, "%s %s: the roof has boards" % [size, covering])
			var thinnest: float = INF
			var sheets: int = 0
			for board: Dictionary in boards:
				var normal: Vector3 = board["normal"]
				var low: float = INF
				var high: float = -INF
				var up: bool = false
				var down: bool = false
				for i: int in range(int(board["from"]), int(board["to"])):
					var t: BuilderTriangle = triangles[i]
					up = up or t.facing().dot(normal) > 0.99
					down = down or t.facing().dot(normal) < -0.99
					for p: Vector3 in [t.a, t.b, t.c]:
						low = minf(low, p.dot(normal))
						high = maxf(high, p.dot(normal))
				thinnest = minf(thinnest, high - low)
				if not (up and down):
					sheets += 1
			assert_ge(thinnest, BOARD_LEAST - 1e-5, "%s %s: the thinnest board is %.4f m" % [size, covering, thinnest])
			assert_eq(sheets, 0, "%s %s: boards with no top or no underside" % [size, covering])


func test_the_eaves_overhang_the_walls_by_at_least_0_3_m() -> void:
	for size: StringName in SIZE:
		for covering: StringName in COVERINGS:
			var made: Dictionary = _house(size, false, NAMES[1], covering)
			var foot: Rect2 = _footprint(made["builder"])
			var span: Vector2i = (made["house"] as PlaceKitHouse).roof_piece().triangle_range()
			var left: float = INF
			var right: float = -INF
			for i: int in range(span.x, span.y):
				var t: BuilderTriangle = made["builder"].triangles()[i]
				for p: Vector3 in [t.a, t.b, t.c]:
					left = minf(left, p.x)
					right = maxf(right, p.x)
			var eave: float = minf(foot.position.x - left, right - foot.end.x)
			assert_ge(eave, EAVE_LEAST, "%s %s: the eaves overhang %.3f m" % [size, covering, eave])


# --- rooms (criterion 3) -------------------------------------------------------------------------

func test_an_enterable_house_is_a_room_ending_at_its_inner_faces() -> void:
	for size: StringName in SIZE:
		var made: Dictionary = _house(size, true, NAMES[0], &"slab")
		var builder: PlaceBuilder = made["builder"]
		var index: int = _room_index(builder, (made["house"] as PlaceKitHouse).last_room())
		assert_true(index > 0, "%s: the house declared its room" % size)
		var box: AABB = builder.rooms()[index].boxes[0]
		var row: Dictionary = _knobs().size_row(size)
		var inner: Vector2 = Vector2(float(row["front"]), float(row["depth"])) * 0.5 - Vector2.ONE * float(row["thick"])
		assert_almost_eq(box.position.x, -inner.x, ON_FACE, "%s: the room's west side" % size)
		assert_almost_eq(box.end.x, inner.x, ON_FACE, "%s: the room's east side" % size)
		assert_almost_eq(box.position.z, -inner.y, ON_FACE, "%s: the room's back" % size)
		assert_almost_eq(box.end.z, inner.y, ON_FACE, "%s: the room's front" % size)
		var grown: AABB = box.grow(ON_FACE)
		var outside: int = 0
		var on_side: PackedInt32Array = PackedInt32Array([0, 0, 0, 0, 0])
		for t: BuilderTriangle in builder.triangles():
			if t.room != index:
				continue
			for p: Vector3 in [t.a, t.b, t.c]:
				if not grown.has_point(p):
					outside += 1
			var n: Vector3 = t.facing()
			var m: Vector3 = t.middle()
			if n.x > 0.99 and absf(m.x - box.position.x) < ON_FACE:
				on_side[0] += 1
			if n.x < -0.99 and absf(m.x - box.end.x) < ON_FACE:
				on_side[1] += 1
			if n.z > 0.99 and absf(m.z - box.position.z) < ON_FACE:
				on_side[2] += 1
			if n.z < -0.99 and absf(m.z - box.end.z) < ON_FACE:
				on_side[3] += 1
			if n.y < -0.99 and absf(m.y - box.end.y) < ON_FACE:
				on_side[4] += 1
		assert_eq(outside, 0, "%s: corners of the room's triangles outside its box" % size)
		for side: int in 5:
			assert_true(on_side[side] > 0, "%s: inner faces stand on side %d of the room's box" % [size, side])


func test_an_enterable_house_declares_an_opening_at_its_door() -> void:
	var knobs: PlaceKitHouseKnobs = _knobs()
	for size: StringName in SIZE:
		var made: Dictionary = _house(size, true, NAMES[2], &"thatch")
		var builder: PlaceBuilder = made["builder"]
		var house: PlaceKitHouse = made["house"]
		var door: OpeningRect = house.door_rect()
		assert_not_null(door, "%s: the house has a door" % size)
		var index: int = _room_index(builder, house.last_room())
		var found: OpeningInfo = null
		for info: OpeningInfo in builder.openings():
			if info.centre.distance_to(door.centre) < 1e-4:
				found = info
		assert_not_null(found, "%s: an opening is declared at the door" % size)
		assert_eq(found.room_a, _room_index(builder, STREET), "%s: the door opens from the street" % size)
		assert_eq(found.room_b, index, "%s: into the house" % size)
		assert_almost_eq(found.half_u * 2.0, knobs.figure(&"door", &"width"), 1e-5, "%s: as wide as the door" % size)
		assert_almost_eq(found.half_v * 2.0, knobs.figure(&"door", &"height"), 1e-5, "%s: as high as the door" % size)
		var row: Dictionary = knobs.size_row(size)
		var windows: int = int(row["front_windows"]) + int(row["back_windows"]) + 2 * int(row["side_windows"])
		assert_eq(builder.openings().size(), 1 + windows, "%s: the door's and each window's opening" % size)


func test_an_enterable_house_puts_every_lit_triangle_in_a_room() -> void:
	for size: StringName in SIZE:
		for covering: StringName in COVERINGS:
			var made: Dictionary = _house(size, true, NAMES[1], covering)
			var builder: PlaceBuilder = made["builder"]
			var errors: PackedStringArray = PackedStringArray()
			var warnings: PackedStringArray = PackedStringArray()
			PlaceRooms.check(builder.triangles(), builder.rooms(), builder.parts(), CELL, SLACK, NUDGE, errors, warnings)
			assert_eq(errors, PackedStringArray(), "%s %s: no lit triangle in another room" % [size, covering])
			assert_eq(warnings, PackedStringArray(), "%s %s: no lit triangle in no room or past its box" % [size, covering])
			var roomless: int = 0
			for t: BuilderTriangle in builder.triangles():
				if t.room < 0 and PlaceShaderTable.is_grounded(t.shader):
					roomless += 1
			assert_eq(roomless, 0, "%s %s: lit triangles with no room" % [size, covering])


func test_a_house_not_entered_adds_no_room_and_lays_every_face_in_the_open_air() -> void:
	for size: StringName in SIZE:
		var made: Dictionary = _house(size, false, NAMES[0], &"thatch")
		var builder: PlaceBuilder = made["builder"]
		assert_eq((made["house"] as PlaceKitHouse).last_room(), &"", "%s: no room named" % size)
		assert_eq(builder.rooms().size(), 1, "%s: only the street is a room" % size)
		assert_eq(builder.openings().size(), 0, "%s: no opening declared" % size)
		var elsewhere: int = 0
		for t: BuilderTriangle in builder.triangles():
			if t.room != 0:
				elsewhere += 1
		assert_eq(elsewhere, 0, "%s: triangles not in the open air" % size)
		var errors: PackedStringArray = PackedStringArray()
		var warnings: PackedStringArray = PackedStringArray()
		PlaceRooms.check(builder.triangles(), builder.rooms(), builder.parts(), CELL, SLACK, NUDGE, errors, warnings)
		assert_eq(errors, PackedStringArray(), "%s: the room check" % size)


# --- seeded detail (criterion 4) -----------------------------------------------------------------

func test_two_houses_of_one_size_with_different_names_differ_in_detail_and_share_a_footprint() -> void:
	for size: StringName in SIZE:
		var one: Dictionary = _house(size, false, NAMES[0], &"slab")
		var two: Dictionary = _house(size, false, NAMES[1], &"slab")
		var again: Dictionary = _house(size, false, NAMES[0], &"slab")
		assert_true(_differ(one["builder"], two["builder"]), "%s: two names lay different houses" % size)
		assert_false(_differ(one["builder"], again["builder"]), "%s: one name lays the same house twice" % size)
		var a: Rect2 = _footprint(one["builder"])
		var b: Rect2 = _footprint(two["builder"])
		for pair: Array in [[a.position.x, b.position.x], [a.position.y, b.position.y], [a.end.x, b.end.x],
				[a.end.y, b.end.y]]:
			assert_almost_eq(float(pair[0]), float(pair[1]), SHARED_TOLERANCE, "%s: the footprints' sides agree" % size)


# --- the door, the walls' openings and the chimneys -------------------------------------------------

func test_the_door_is_the_scale_giver_size_in_every_house_size() -> void:
	var knobs: PlaceKitHouseKnobs = _knobs()
	for size: StringName in SIZE:
		for enterable: bool in [false, true]:
			var door: OpeningRect = (_house(size, enterable, NAMES[2], &"slab")["house"] as PlaceKitHouse).door_rect()
			assert_almost_eq(door.half_u * 2.0, knobs.figure(&"door", &"width"), 1e-5, "%s: the door's width" % size)
			assert_almost_eq(door.half_v * 2.0, knobs.figure(&"door", &"height"), 1e-5, "%s: the door's height" % size)
			assert_almost_eq((door.centre - door.axis_v * door.half_v).y, 0.0, 1e-5, "%s: the door stands on the ground" % size)


func test_the_front_wall_holds_a_door_and_windows_with_piers_between() -> void:
	var pier: float = _knobs().figure(&"wall", &"pier_min")
	for size: StringName in SIZE:
		var house: PlaceKitHouse = _house(size, false, NAMES[1], &"thatch")["house"]
		var rects: Array[OpeningRect] = house.front_rects()
		assert_ge(rects.size(), 2, "%s: the front has more than one opening" % size)
		assert_true(rects.has(house.door_rect()), "%s: the door is in the front wall" % size)
		var spans: Array[Vector2] = []
		for rect: OpeningRect in rects:
			assert_almost_eq((rect.centre - rects[0].centre).dot(rects[0].normal), 0.0, 1e-5, "%s: one wall" % size)
			var u: float = (rect.centre - rects[0].centre).dot(rects[0].axis_u)
			spans.append(Vector2(u - rect.half_u, u + rect.half_u))
		spans.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x < q.x)
		for i: int in range(1, spans.size()):
			assert_ge(spans[i].x - spans[i - 1].y, pier - 1e-5, "%s: the pier between openings" % size)


func test_each_house_has_its_chimneys_rising_over_the_ridge() -> void:
	for size: StringName in SIZE:
		var made: Dictionary = _house(size, false, NAMES[0], &"slab")
		var house: PlaceKitHouse = made["house"]
		var span: Vector2i = house.roof_piece().triangle_range()
		var ridge: float = -INF
		for i: int in range(span.x, span.y):
			var t: BuilderTriangle = made["builder"].triangles()[i]
			ridge = maxf(ridge, maxf(t.a.y, maxf(t.b.y, t.c.y)))
		var tops: PackedVector3Array = house.chimney_tops()
		assert_eq(tops.size(), int(_knobs().size_row(size)["chimneys"]), "%s: its chimneys" % size)
		for top: Vector3 in tops:
			assert_true(top.y > ridge, "%s: a chimney top at %.2f m over a ridge at %.2f m" % [size, top.y, ridge])


func test_a_rubble_wall_refuses_an_opening_wider_than_a_door_and_a_pier_too_narrow() -> void:
	var knobs: PlaceKitHouseKnobs = _knobs()
	var door: float = knobs.figure(&"door", &"width")
	var cases: Array = [
		[[{"at": 3.0, "width": door + 0.2, "sill": 0.0, "head": 2.0}], "wider than a door"],
		[[{"at": 2.5, "width": 0.6, "sill": 1.0, "head": 1.7}, {"at": 3.3, "width": 0.6, "sill": 1.0, "head": 1.7}],
				"pier before"],
	]
	for case: Array in cases:
		var builder: PlaceBuilder = _builder()
		var wall: PlaceKitRubbleWall = PlaceKitRubbleWall.new(knobs, _budgets())
		var made: int = wall.build(builder, Transform3D.IDENTITY, {"length": 6.0, "height": 3.0, "thick": 0.5,
				"openings": case[0]}, PlaceKitPiece.Detail.NEAR, &"test_wall")
		assert_eq(made, 0, "refused: %s" % case[1])
		_has(builder.check(), str(case[1]))
	var builder: PlaceBuilder = _builder()
	var wall: PlaceKitRubbleWall = PlaceKitRubbleWall.new(knobs, _budgets())
	var three: Array = [{"at": 1.2, "width": 0.6, "sill": 1.0, "head": 1.7}, {"at": 3.0, "width": door, "sill": 0.0,
			"head": 2.1}, {"at": 4.8, "width": 0.6, "sill": 1.0, "head": 1.7}]
	assert_true(wall.build(builder, Transform3D.IDENTITY, {"length": 6.0, "height": 3.0, "thick": 0.5, "openings": three},
			PlaceKitPiece.Detail.NEAR, &"test_wall") > 0, "a wall with a door and two windows builds")
	assert_eq(builder.check(), PackedStringArray(), "and builds clean")
	assert_eq(wall.opening_rects().size(), 3, "with three openings")


func test_an_enterable_house_off_the_place_axes_is_refused() -> void:
	var builder: PlaceBuilder = _builder()
	var house: PlaceKitHouse = PlaceKitHouse.new(_knobs(), _budgets())
	assert_eq(house.house(builder, Vector3.ZERO, &"small", Vector3(1.0, 0.0, 1.0), true, &"tilted"), 0, "refused")
	_has(builder.check(), "faces along x or z")
	var open: PlaceBuilder = _builder()
	assert_true(house.house(open, Vector3.ZERO, &"small", Vector3(1.0, 0.0, 1.0), false, &"tilted") > 0,
			"a house not entered may face any way")
	assert_eq(open.check(), PackedStringArray(), "and builds clean")


func test_far_detail_builds_the_near_form() -> void:
	var near: PlaceBuilder = _builder()
	var far: PlaceBuilder = _builder()
	var params: Dictionary = {"size": &"medium", "enterable": false, "roof": &"slab"}
	var frame: Transform3D = Transform3D.IDENTITY
	var a: int = PlaceKitHouse.new(_knobs(), _budgets()).build(near, frame, params, PlaceKitPiece.Detail.NEAR, &"h")
	var b: int = PlaceKitHouse.new(_knobs(), _budgets()).build(far, frame, params, PlaceKitPiece.Detail.FAR, &"h")
	assert_eq(a, b, "the same count")
	assert_false(_differ(near, far), "the same triangles")


func test_the_shipped_house_knobs_read_clean_and_a_bad_field_is_refused_by_name() -> void:
	_knobs()
	var top: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceKitHouseKnobs.FILE))
	(top["slab"] as Dictionary)["thick"] = 0.0
	var problems: PackedStringArray = PackedStringArray()
	assert_true(PlaceKitHouseKnobs.from_dict(top, problems) == null, "a board with no thickness is refused")
	_has(problems, "'slab' 'thick'")


# --- helpers ----------------------------------------------------------------------------------------

func _knobs() -> PlaceKitHouseKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitHouseKnobs = PlaceKitHouseKnobs.read_file(PlaceKitHouseKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped house knobs read clean")
	return knobs


func _budgets() -> PlaceKitBudgets:
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped budgets read clean")
	return budgets


func _builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(7)
	builder.room(STREET, [AABB(Vector3(-60, -10, -60), Vector3(120, 50, 120))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	return builder


# Builds house `house_name` of `size` at the origin facing +z. Returns the builder, the house and
# its count.
func _house(size: StringName, enterable: bool, house_name: StringName, covering: StringName) -> Dictionary:
	var builder: PlaceBuilder = _builder()
	var house: PlaceKitHouse = PlaceKitHouse.new(_knobs(), _budgets())
	var count: int = house.house(builder, Vector3.ZERO, size, Vector3.BACK, enterable, house_name, covering)
	return {"builder": builder, "house": house, "count": count}


# The plan extent (x, z) of every triangle wholly under `FOOT_BAND`.
func _footprint(builder: PlaceBuilder) -> Rect2:
	var lo: Vector2 = Vector2(INF, INF)
	var hi: Vector2 = Vector2(-INF, -INF)
	for t: BuilderTriangle in builder.triangles():
		if maxf(t.a.y, maxf(t.b.y, t.c.y)) > FOOT_BAND:
			continue
		for p: Vector3 in [t.a, t.b, t.c]:
			lo = Vector2(minf(lo.x, p.x), minf(lo.y, p.z))
			hi = Vector2(maxf(hi.x, p.x), maxf(hi.y, p.z))
	return Rect2(lo, hi - lo)


# True when the two builders' triangles differ in count or in any corner by over 0.1 mm.
func _differ(a: PlaceBuilder, b: PlaceBuilder) -> bool:
	var ta: Array[BuilderTriangle] = a.triangles()
	var tb: Array[BuilderTriangle] = b.triangles()
	if ta.size() != tb.size():
		return true
	for i: int in ta.size():
		if ta[i].a.distance_to(tb[i].a) > 1e-4 or ta[i].b.distance_to(tb[i].b) > 1e-4 or ta[i].c.distance_to(tb[i].c) > 1e-4:
			return true
	return false


func _room_index(builder: PlaceBuilder, room_name: StringName) -> int:
	for i: int in builder.rooms().size():
		if builder.rooms()[i].name == room_name:
			return i
	return -1


func _has(lines: PackedStringArray, part: String) -> void:
	var found: bool = false
	for line: String in lines:
		found = found or line.contains(part)
	assert_true(found, "a line holds '%s': %s" % [part, lines])
