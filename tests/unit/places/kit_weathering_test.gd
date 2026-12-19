## Place pipeline story 048 (lead ruling 9): a kit piece in three growth states. One wall and one
## seed in three states: the swallowed top profile's height variance is over
## `swallowed_variance_min`, the kept and yielding ones under it, and the yielding skyline never
## drops more than 0.1 m (criterion 1); every yielding growth card is below a third of the height
## (criterion 2); fallen masonry collides, lies within `fall_reach` and each state stays within the
## wall's budget (criterion 4); an opening is the same in all three states, with no notch over its
## ring and nothing fallen in its lane (ruling 5); a piece that is not built in the states refuses
## them by name (ruling 2); `kept` and no state lay the same wall (ruling 1); one seed lays the same
## ruin twice; and the wear rows and the weathering figures read clean (ruling 7). The house
## (ruling 6): each size in each state is within its budget and `kept` lays the house of before; a
## yielding house is the kept one with growth cards under a third of its walls' height; a swallowed
## house has the kept one's openings, a hole in its roof, side walls broken down under it, fallen
## stones that collide and lie clear of the door's lane, and its tree rising through the hole.
extends "res://tests/support/test_case.gd"

## The story's wall: 12 m long, 3 m high, 0.7 m thick; and one with an arch, tall enough for it.
const LENGTH: float = 12.0
const HEIGHT: float = 3.0
const THICK: float = 0.7
const ARCH_HEIGHT: float = 4.5
const ARCH_AT: float = 6.0
const ARCH_SPAN: float = 2.0
## The story's own figures: the exact numbers are the point.
const SKYLINE_DROP_MAX: float = 0.1
const THIRD: float = 1.0 / 3.0
## Seeds tried where one seed could pass by luck.
const SEEDS: Array[int] = [7, 11, 404, 9001, 123456]
const STATES: Array[StringName] = [&"kept", &"yielding", &"swallowed"]
## How far a fallen block's knocked corners may lie past its planned half-diagonal, metres.
const KNOCK_SLACK: float = 0.15
const FIT: float = 1e-6
## The houses tried: every size, by two names, and what each size is held to.
const HOUSE_SIZES: Array[StringName] = [&"small", &"medium", &"large"]
const HOUSE_NAMES: Array[StringName] = [&"ruin/house_a", &"ruin/house_b"]
const HOUSE_BUDGET: Dictionary = {&"small": 1200, &"medium": 2500, &"large": 4500}


func test_the_swallowed_top_varies_over_the_bound_the_kept_and_yielding_under_it_and_yielding_never_drops_a_tenth() -> void:
	var w: PlaceKitWeathering = _weather()
	var bound: float = w.n("swallowed_variance_min")
	assert_almost_eq(w.n("skyline_drop_max"), SKYLINE_DROP_MAX, FIT, "the shipped drop is the story's 0.1 m")
	for place_seed: int in SEEDS:
		var profiles: Dictionary[StringName, PackedFloat64Array] = {}
		for state: StringName in STATES:
			var laid: Dictionary = _laid(place_seed, state, {})
			profiles[state] = w.profile(PlaceKitWeathering.solid_corners(laid["builder"].triangles(), 0,
					laid["builder"].triangles().size(), Transform3D.IDENTITY), LENGTH)
		var kept: float = PlaceKitWeathering.variance(profiles[&"kept"])
		var yielding: float = PlaceKitWeathering.variance(profiles[&"yielding"])
		var swallowed: float = PlaceKitWeathering.variance(profiles[&"swallowed"])
		assert_true(swallowed > bound, "seed %d: swallowed variance %.4f is over %.4f" % [place_seed, swallowed, bound])
		assert_true(kept < bound, "seed %d: kept variance %.4f is under %.4f" % [place_seed, kept, bound])
		assert_true(yielding < bound, "seed %d: yielding variance %.4f is under %.4f" % [place_seed, yielding, bound])
		var worst: float = 0.0
		for i: int in profiles[&"kept"].size():
			worst = maxf(worst, profiles[&"kept"][i] - profiles[&"yielding"][i])
		assert_le(worst, SKYLINE_DROP_MAX, "seed %d: the yielding skyline drops at most 0.1 m: %.4f" % [place_seed, worst])


func test_every_yielding_growth_card_is_below_a_third_of_the_walls_height() -> void:
	for place_seed: int in SEEDS:
		var laid: Dictionary = _laid(place_seed, &"yielding", {})
		var wall: AshlarWall = laid["wall"]
		var triangles: Array[BuilderTriangle] = laid["builder"].triangles()
		assert_true(wall.growth_cards().size() >= 4, "seed %d: growth climbs the wall: %d cards" % [place_seed, wall.growth_cards().size()])
		var counted: int = 0
		for tri: BuilderTriangle in triangles:
			if not tri.is_card():
				continue
			counted += 1
			assert_eq(tri.tile, _weather().growth_tile, "a card is drawn with the growth tile")
			assert_false(PlaceCollisionBake.collides(tri), "a growth card collides with nothing")
			for p: Vector3 in [tri.a, tri.b, tri.c]:
				assert_true(p.y >= -FIT and p.y < HEIGHT * THIRD, "seed %d: a card corner %.3f m up, under a third of %.1f m"
						% [place_seed, p.y, HEIGHT])
		assert_eq(counted, 2 * wall.growth_cards().size(), "every card is two triangles of the wall's")


func test_fallen_masonry_collides_lies_within_fall_reach_and_each_state_stays_within_the_walls_budget() -> void:
	var w: PlaceKitWeathering = _weather()
	var reach: float = w.figure(&"swallowed", "fall_reach")
	var fallen_in_all: int = 0
	for place_seed: int in SEEDS:
		for state: StringName in STATES:
			var laid: Dictionary = _laid(place_seed, state, {})
			var wall: AshlarWall = laid["wall"]
			var limit: int = _budgets().limit(&"wall", wall.measure(laid["params"]))
			assert_eq(laid["builder"].check(), PackedStringArray(), "seed %d %s: the wall builds clean" % [place_seed, state])
			assert_true(wall.last_count() > 0 and wall.last_count() <= limit, "seed %d %s: %d triangles within %d"
					% [place_seed, state, wall.last_count(), limit])
			assert_eq(wall.last_count(), laid["builder"].triangles().size(), "every triangle laid is counted")
			if state != &"swallowed":
				assert_eq(wall.fallen().size(), 0, "nothing has fallen from a %s wall" % state)
				continue
			var triangles: Array[BuilderTriangle] = laid["builder"].triangles()
			for fall: Dictionary in wall.fallen():
				fallen_in_all += 1
				assert_eq(int(fall["to"]) - int(fall["from"]), 12, "a fallen stone is a closed block")
				for i: int in range(int(fall["from"]), int(fall["to"])):
					assert_true(PlaceCollisionBake.collides(triangles[i]), "seed %d: fallen masonry collides" % place_seed)
					for p: Vector3 in [triangles[i].a, triangles[i].b, triangles[i].c]:
						var off: float = absf(p.z) - THICK * 0.5
						assert_true(off > 0.0 and off <= reach + KNOCK_SLACK, "seed %d: a fallen corner %.3f m off the face, within %.2f m"
								% [place_seed, off, reach])
	assert_true(fallen_in_all >= SEEDS.size(), "stones fell: %d" % fallen_in_all)


func test_an_opening_is_the_same_in_all_three_states_with_no_notch_over_its_ring_and_nothing_in_its_lane() -> void:
	var w: PlaceKitWeathering = _weather()
	var notched: int = 0
	for place_seed: int in SEEDS:
		var rects: Array[String] = []
		for state: StringName in STATES:
			var laid: Dictionary = _laid(place_seed, state, {"height": ARCH_HEIGHT, "opening": {"at": ARCH_AT, "span": ARCH_SPAN}})
			var wall: AshlarWall = laid["wall"]
			assert_eq(laid["builder"].check(), PackedStringArray(), "seed %d %s: the arched wall builds clean" % [place_seed, state])
			var rect: OpeningRect = wall.opening_rect()
			if not assert_not_null(rect, "the wall has its opening"):
				return
			rects.append(var_to_str(inst_to_dict(rect)))
			if state == &"kept":
				continue
			var ring: PlaceKitArch.Ring = wall.last_layout().ring
			var lane: Vector2 = w.lane(state, ARCH_AT, 2.0 * ring.outer())
			var depth: float = w.figure(state, "door_clear_depth")
			for spans: PackedFloat64Array in wall.notch_spans():
				for i: int in range(0, spans.size() - 1, 2):
					notched += 1
					assert_true(spans[i + 1] <= lane.x + FIT or spans[i] >= lane.y - FIT,
							"seed %d: notch %.2f to %.2f keeps off the ring and the stones over it (%.2f to %.2f)"
							% [place_seed, spans[i], spans[i + 1], lane.x, lane.y])
			var triangles: Array[BuilderTriangle] = laid["builder"].triangles()
			var added: Array[Dictionary] = wall.fallen()
			added.append_array(wall.growth_cards())
			for item: Dictionary in added:
				for i: int in range(int(item["from"]), int(item["to"])):
					for p: Vector3 in [triangles[i].a, triangles[i].b, triangles[i].c]:
						assert_false(p.x > lane.x and p.x < lane.y and absf(p.z) <= THICK * 0.5 + depth,
								"seed %d %s: nothing lies in the opening's lane: %s" % [place_seed, state, p])
		assert_eq(rects[1], rects[0], "seed %d: the yielding wall's opening is the kept one" % place_seed)
		assert_eq(rects[2], rects[0], "seed %d: the swallowed wall's opening is the kept one" % place_seed)
	assert_true(notched > 0, "the swallowed arched walls were notched: %d" % notched)


func test_a_piece_not_built_in_the_states_refuses_yielding_and_swallowed_by_name_and_builds_nothing() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var house_knobs: PlaceKitHouseKnobs = PlaceKitHouseKnobs.read_file(PlaceKitHouseKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped house knobs read clean")
	for state: StringName in [&"yielding", &"swallowed"]:
		var builder: PlaceBuilder = _builder(7)
		var rubble: PlaceKitRubbleWall = PlaceKitRubbleWall.new(house_knobs, _budgets())
		var made: int = rubble.build(builder, Transform3D.IDENTITY, {"length": 6.0, "height": 3.0, "thick": 0.5, "state": state},
				PlaceKitPiece.Detail.NEAR, &"byre_wall")
		assert_eq(made, 0, "nothing of it is built")
		assert_eq(builder.triangles().size(), 0, "no triangle is laid")
		assert_eq(builder.check().size(), 1, "one line refuses it")
		if builder.check().size() == 1:
			assert_true(builder.check()[0].contains("'byre_wall'") and builder.check()[0].contains("state '%s'" % state),
					"the line names the piece and the state: %s" % builder.check()[0])
	var odd: PlaceBuilder = _builder(7)
	assert_eq(_wall().build(odd, Transform3D.IDENTITY, _params(&"ruined", {}), PlaceKitPiece.Detail.NEAR, &"odd_wall"), 0,
			"a state that is none of the three is refused")
	assert_true(odd.check().size() == 1 and odd.check()[0].contains("state 'ruined' is not one of"), "by name: %s" % odd.check())
	var bare: PlaceBuilder = _builder(7)
	var no_figures: AshlarWall = AshlarWall.new(_wall_knobs(), _budgets(), _arch_knobs())
	assert_eq(no_figures.build(bare, Transform3D.IDENTITY, _params(&"swallowed", {}), PlaceKitPiece.Detail.NEAR, &"bare_wall"), 0,
			"a swallowed wall with no weathering figures is refused")
	assert_eq(bare.check().size(), 1, "by one line")


func test_kept_and_no_state_lay_the_same_wall_with_or_without_the_weathering_figures() -> void:
	for place_seed: int in SEEDS:
		var plain_builder: PlaceBuilder = _builder(place_seed)
		var plain: AshlarWall = AshlarWall.new(_wall_knobs(), _budgets(), _arch_knobs())
		var params: Dictionary = {"length": LENGTH, "height": HEIGHT, "thick": THICK}
		var count: int = plain.build(plain_builder, Transform3D.IDENTITY, params, PlaceKitPiece.Detail.NEAR, &"test_wall")
		var want: PackedInt64Array = _digest(plain_builder)
		assert_true(count > 0, "the plain wall is built")
		var unnamed: Dictionary = _laid(place_seed, &"", {})
		var kept: Dictionary = _laid(place_seed, &"kept", {})
		assert_eq(_digest(unnamed["builder"]), want, "seed %d: no state lays the wall of before" % place_seed)
		assert_eq(_digest(kept["builder"]), want, "seed %d: `kept` lays the wall of before" % place_seed)
		assert_eq(plain_builder.seed_names(), (kept["builder"] as PlaceBuilder).seed_names(), "and draws the same streams")
		assert_ne(_digest(_laid(place_seed, &"yielding", {})["builder"]), want, "seed %d: yielding lays another" % place_seed)


func test_one_seed_lays_the_same_ruin_twice_and_another_seed_another() -> void:
	var wall: AshlarWall = _wall()
	var digests: Array[PackedInt64Array] = []
	for place_seed: int in [404, 404, 405]:
		var builder: PlaceBuilder = _builder(place_seed)
		wall.build(builder, Transform3D.IDENTITY, _params(&"swallowed", {}), PlaceKitPiece.Detail.NEAR, &"test_wall")
		assert_eq(builder.check(), PackedStringArray(), "the ruin builds clean")
		digests.append(_digest(builder))
	assert_eq(digests[1], digests[0], "one seed lays the same ruin twice, from the same piece")
	assert_ne(digests[2], digests[0], "another seed lays another ruin")
	assert_eq(_digest(_laid(404, &"swallowed", {})["builder"]), digests[0], "and a fresh piece lays the same ruin")


func test_the_wear_rows_of_the_three_states_read_clean_each_more_worn_than_the_last() -> void:
	var rows: Array[PlaceWearKnobs] = []
	for state: StringName in STATES:
		var problems: PackedStringArray = PackedStringArray()
		rows.append(PlaceWearKnobs.read_file(PlaceWearKnobs.FILE, state, problems))
		assert_eq(problems, PackedStringArray(), "the wear row '%s' passes the reader's own limits" % state)
	if rows.has(null):
		return
	for i: int in [1, 2]:
		for field: StringName in [&"tread_tilt_max_deg", &"tread_dish", &"lip_wear_depth", &"chip_depth", &"chip_share",
				&"slab_settle", &"slab_tilt_max_deg", &"joint_width", &"sunk_share", &"broken_share"]:
			assert_true(float(rows[i].get(field)) > float(rows[i - 1].get(field)), "'%s' of %s is over %s's: %s and %s"
					% [field, STATES[i], STATES[i - 1], rows[i].get(field), rows[i - 1].get(field)])


func test_the_shipped_weathering_figures_read_clean_and_a_joint_that_closes_or_a_missing_row_is_refused() -> void:
	var file: FileAccess = FileAccess.open(PlaceKitWeathering.FILE, FileAccess.READ)
	var top: Dictionary = JSON.parse_string(file.get_as_text())
	var problems: PackedStringArray = PackedStringArray()
	assert_not_null(PlaceKitWeathering.from_dict(top, problems), "the shipped figures read")
	assert_eq(problems, PackedStringArray(), "clean")
	assert_true(_weather().figure(&"yielding", "card_share_max") < THIRD, "a yielding card's share is under a third")
	var closed: Dictionary = top.duplicate(true)
	closed["rows"]["yielding"]["joint_open"] = 0.5
	assert_null(PlaceKitWeathering.from_dict(closed, problems), "a joint opened by under 1 is refused")
	assert_true(problems.size() == 1 and problems[0].contains("'joint_open'"), "by name: %s" % problems)
	var short: Dictionary = top.duplicate(true)
	short["rows"].erase("swallowed")
	problems = PackedStringArray()
	assert_null(PlaceKitWeathering.from_dict(short, problems), "a missing row is refused")
	assert_true(problems.size() == 1 and problems[0].contains("'swallowed'"), "by name: %s" % problems)


# --- helpers ----------------------------------------------------------------------------------------

# Builds the story's wall in `state` ("" for none named) with `more` set over its params, on its own
# builder. Returns `{"builder", "wall", "params"}`.
func test_each_house_size_in_each_state_is_within_its_budget_and_kept_lays_the_house_of_before() -> void:
	for size: StringName in HOUSE_SIZES:
		for house_name: StringName in HOUSE_NAMES:
			for enterable: bool in [false, true]:
				# Arrange: the house of before, with no state and no weathering figures.
				var plain_builder: PlaceBuilder = _builder(SEEDS[0])
				var plain: PlaceKitHouse = PlaceKitHouse.new(_house_knobs(), _budgets())
				var plain_count: int = plain.house(plain_builder, Vector3.ZERO, size, Vector3.BACK, enterable, house_name)
				var want: PackedInt64Array = _digest(plain_builder)
				var what: String = "%s '%s' enterable %s" % [size, house_name, enterable]
				for state: StringName in STATES:
					# Act
					var laid: Dictionary = _house(size, enterable, house_name, state, &"")
					# Assert
					assert_eq((laid["builder"] as PlaceBuilder).check(), PackedStringArray(), "%s %s builds clean" % [what, state])
					assert_true(int(laid["count"]) > 0 and int(laid["count"]) <= int(HOUSE_BUDGET[size]),
							"%s %s: %d triangles within %d (kept %d)" % [what, state, laid["count"], HOUSE_BUDGET[size], plain_count])
					if state == &"kept":
						assert_eq(_digest(laid["builder"]), want, "%s: `kept` lays the house of before" % what)
						assert_eq((laid["builder"] as PlaceBuilder).seed_names(), plain_builder.seed_names(), "and draws the same streams")
					else:
						assert_ne(_digest(laid["builder"]), want, "%s: %s lays another" % [what, state])


func test_a_yielding_house_is_the_kept_one_with_growth_cards_under_a_third_of_its_walls_height() -> void:
	for size: StringName in HOUSE_SIZES:
		# Arrange
		var kept: Dictionary = _house(size, true, HOUSE_NAMES[0], &"kept", &"")
		var height: float = float(_house_knobs().size_row(size)["wall_height"])
		# Act
		var laid: Dictionary = _house(size, true, HOUSE_NAMES[0], &"yielding", &"")
		# Assert
		var house: PlaceKitHouse = laid["house"]
		var masonry: PackedInt64Array = PackedInt64Array()
		var cards: int = 0
		for tri: BuilderTriangle in (laid["builder"] as PlaceBuilder).triangles():
			if not tri.is_card():
				masonry.append([tri.a, tri.b, tri.c, tri.tile, tri.shader, tri.solid, tri.room].hash())
				continue
			cards += 1
			assert_false(PlaceCollisionBake.collides(tri), "a growth card collides with nothing")
			for p: Vector3 in [tri.a, tri.b, tri.c]:
				assert_true(p.y >= -FIT and p.y < height * THIRD, "%s: a card corner %.3f m up, under a third of %.2f m" % [size, p.y, height])
		assert_eq(masonry, _digest(kept["builder"]), "%s: everything but the cards is the kept house, skyline and all" % size)
		assert_true(cards >= 8 and cards == 2 * house.growth_cards().size(), "%s: growth climbs the walls: %d card triangles" % [size, cards])
		assert_eq(house.roof_hole(), Vector2.ZERO, "%s: a yielding roof is whole" % size)


func test_a_swallowed_house_keeps_its_openings_breaks_its_roof_and_side_walls_and_drops_nothing_in_the_doors_lane() -> void:
	var w: PlaceKitWeathering = _weather()
	for size: StringName in HOUSE_SIZES:
		for house_name: StringName in HOUSE_NAMES:
			# Arrange
			var kept: Dictionary = _house(size, true, house_name, &"kept", &"")
			var row: Dictionary = _house_knobs().size_row(size)
			var what: String = "%s '%s'" % [size, house_name]
			# Act
			var laid: Dictionary = _house(size, true, house_name, &"swallowed", &"birch")
			# Assert: the openings.
			var house: PlaceKitHouse = laid["house"]
			var builder: PlaceBuilder = laid["builder"]
			var was: Array[OpeningRect] = (kept["house"] as PlaceKitHouse).opening_rects()
			var now: Array[OpeningRect] = house.opening_rects()
			if not assert_eq(now.size(), was.size(), "%s: as many openings swallowed as kept" % what):
				continue
			for i: int in was.size():
				assert_true(now[i].centre.is_equal_approx(was[i].centre) and now[i].normal.is_equal_approx(was[i].normal)
						and is_equal_approx(now[i].half_u, was[i].half_u) and is_equal_approx(now[i].half_v, was[i].half_v),
						"%s: opening %d is unchanged" % [what, i])
			# The roof's hole, clear of both gables, and the side walls under it broken down.
			var hole: Vector2 = house.roof_hole()
			var hd: float = float(row["depth"]) * 0.5
			var hw: float = float(row["front"]) * 0.5
			assert_true(hole.y - hole.x >= w.n("roof_gone_min") * float(row["depth"]) - FIT or hole.y - hole.x >= 2.0 * hd - 2.0 * w.n("roof_keep_end") - FIT,
					"%s: at least the least share of the roof is gone: %s" % [what, hole])
			assert_true(hole.x >= -hd + w.n("roof_keep_end") - FIT and hole.y <= hd - w.n("roof_keep_end") + FIT, "%s: the hole %s keeps both gables' roof" % [what, hole])
			var over_hole: float = -INF
			var side_top_in_hole: float = -INF
			for tri: BuilderTriangle in builder.triangles():
				if tri.is_card() or tri.plant >= 0:
					continue
				var middle: Vector3 = (tri.a + tri.b + tri.c) / 3.0
				if middle.z > hole.x + 0.1 and middle.z < hole.y - 0.1 and absf(middle.x) < hw - float(row["thick"]) - 0.1 \
						and middle.y > maxf(float(row["wall_height"]) - 0.5, _house_knobs().figure(&"door", &"height")):
					over_hole = maxf(over_hole, maxf(tri.a.y, maxf(tri.b.y, tri.c.y)))
				if middle.z > hole.x + 0.1 and middle.z < hole.y - 0.1 and absf(middle.x) > hw - float(row["thick"]) and absf(middle.x) < hw + 0.2:
					side_top_in_hole = maxf(side_top_in_hole, maxf(tri.a.y, maxf(tri.b.y, tri.c.y)))
			assert_eq(over_hole, -INF, "%s: no ceiling, rafter or board lies over the hole between the walls" % what)
			assert_true(side_top_in_hole < float(row["wall_height"]) - 0.3,
					"%s: the side walls are broken down under the hole: highest %.2f of %.2f m" % [what, side_top_in_hole, row["wall_height"]])
			# The fallen stones: solid, outside, clear of the door's lane.
			var door: OpeningRect = house.door_rect()
			var lane: Vector2 = w.lane(&"swallowed", door.centre.x, 2.0 * door.half_u)
			var depth: float = w.figure(&"swallowed", "door_clear_depth")
			assert_true(house.fallen().size() >= 2, "%s: stones lie fallen: %d" % [what, house.fallen().size()])
			for fall: Dictionary in house.fallen():
				var at: Vector3 = fall["at"]
				var radius: float = fall["radius"]
				assert_true(absf(at.x) - radius >= hw - FIT and absf(at.x) <= hw + w.figure(&"swallowed", "fall_reach") + FIT,
						"%s: a stone at %s lies outside a side wall within fall_reach" % [what, at])
				assert_false(PlaceKitWeathering.in_lane(at.x, radius, [lane] as Array[Vector2]) and at.z > hd - float(row["thick"]) - depth - radius,
						"%s: a stone at %s lies in the door's lane" % [what, at])
				for i: int in range(int(fall["from"]), int(fall["to"])):
					assert_true(PlaceCollisionBake.collides(builder.triangles()[i]), "%s: fallen masonry collides" % what)
			# The tree: through the hole, over the ridge, clear of the door's lane.
			var tree: PlaceTreeParts.Shape = house.tree_shape()
			if assert_not_null(tree, "%s: a birch stands in the house" % what):
				assert_true(tree.base.z > hole.x and tree.base.z < hole.y and absf(tree.base.x) < FIT, "%s: the tree stands under the hole" % what)
				assert_true(tree.base.y + tree.height > house.roof_piece().ridge_top() + 1.0, "%s: the tree rises over the ridge" % what)
				assert_true(tree.base.z + tree.radius <= hd - float(row["thick"]) - depth + FIT, "%s: the tree at z %.2f is clear of the door's lane" % [what, tree.base.z])


func test_a_tree_in_a_house_that_is_not_swallowed_and_a_state_with_no_figures_are_refused_by_name() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(SEEDS[0])
	var house: PlaceKitHouse = PlaceKitHouse.new(_house_knobs(), _budgets())
	# Act
	var bare: int = house.house(builder, Vector3.ZERO, &"small", Vector3.BACK, false, &"ruin/no_figures", &"", &"swallowed")
	house.set_weathering(_weather())
	var treed: int = house.house(builder, Vector3.ZERO, &"small", Vector3.BACK, false, &"ruin/kept_tree", &"", &"kept", &"birch")
	# Assert
	var lines: String = "\n".join(builder.check())
	assert_eq(bare + treed, 0, "neither is built")
	assert_true(lines.contains("kit house 'ruin/no_figures': state 'swallowed' and no weathering figures"), lines)
	assert_true(lines.contains("kit house 'ruin/kept_tree': tree 'birch': only a swallowed house holds a tree"), lines)


# Builds house `house_name` of `size` at the origin facing +z in `state` (with `tree` through its
# roof when named). Returns the builder, the house and its count.
func _house(size: StringName, enterable: bool, house_name: StringName, state: StringName, tree: StringName) -> Dictionary:
	var builder: PlaceBuilder = _builder(SEEDS[0])
	var house: PlaceKitHouse = PlaceKitHouse.new(_house_knobs(), _budgets())
	house.set_weathering(_weather())
	var count: int = house.house(builder, Vector3.ZERO, size, Vector3.BACK, enterable, house_name, &"", state, tree)
	return {"builder": builder, "house": house, "count": count}


func _house_knobs() -> PlaceKitHouseKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitHouseKnobs = PlaceKitHouseKnobs.read_file(PlaceKitHouseKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped house knobs read clean")
	return knobs


func _laid(place_seed: int, state: StringName, more: Dictionary) -> Dictionary:
	var builder: PlaceBuilder = _builder(place_seed)
	var wall: AshlarWall = _wall()
	var params: Dictionary = _params(state, more)
	wall.build(builder, Transform3D.IDENTITY, params, PlaceKitPiece.Detail.NEAR, &"test_wall")
	return {"builder": builder, "wall": wall, "params": params}


func _params(state: StringName, more: Dictionary) -> Dictionary:
	var params: Dictionary = {"length": LENGTH, "height": HEIGHT, "thick": THICK}
	if state != &"":
		params["state"] = String(state)
	params.merge(more, true)
	return params


func _wall() -> AshlarWall:
	var wall: AshlarWall = AshlarWall.new(_wall_knobs(), _budgets(), _arch_knobs())
	wall.set_weathering(_weather())
	return wall


func _weather() -> PlaceKitWeathering:
	var problems: PackedStringArray = PackedStringArray()
	var weather: PlaceKitWeathering = PlaceKitWeathering.read_file(PlaceKitWeathering.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped weathering figures read clean")
	return weather


func _wall_knobs() -> PlaceKitWallKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitWallKnobs = PlaceKitWallKnobs.read_file(PlaceKitWallKnobs.FILE, &"kept", problems)
	assert_eq(problems, PackedStringArray(), "the shipped wall knobs read clean")
	return knobs


func _arch_knobs() -> PlaceKitArchKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitArchKnobs = PlaceKitArchKnobs.read_file(PlaceKitArchKnobs.FILE, &"kept", problems)
	assert_eq(problems, PackedStringArray(), "the shipped arch knobs read clean")
	return knobs


func _budgets() -> PlaceKitBudgets:
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped budgets read clean")
	return budgets


func _builder(place_seed: int) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(place_seed)
	builder.room(&"yard", [AABB(Vector3(-50, -10, -50), Vector3(100, 40, 100))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	return builder


# One number for each triangle `builder` holds, in order: its corners, tile, shader and whether it
# is solid.
func _digest(builder: PlaceBuilder) -> PackedInt64Array:
	var out: PackedInt64Array = PackedInt64Array()
	for tri: BuilderTriangle in builder.triangles():
		out.append([tri.a, tri.b, tri.c, tri.tile, tri.shader, tri.solid, tri.room].hash())
	return out
