## Place pipeline story 034: ground cover (`PlaceGroundCover`, `PlaceLilyPads`, read against
## `PlaceCoverGround`), built through `PlacePlantSpec.plant`. No grass card stands on a road or
## flagstone face or on ground over 35 degrees; reeds stand only where the water is between 0 and
## 0.4 m deep, and every pad lies at the surface within 0.01 m with no two closer than their radii;
## a region at its kind's greatest density passes the card and overdraw budgets, and a denser one
## fails naming the region (lead rulings 1 to 5).
##
## The fixtures are small fields laid with the builder's own `terrain` and `water`: a meadow with a
## dirt road, a flagstone path and a ridge whose flanks pass 35 degrees, and a shelving pond. No
## physics server and no bake: the builder's triangles are read, and the overdraw's solid ground is
## the level plane the flat fixture is.
extends "res://tests/support/test_case.gd"

## The story's own figures: the exact numbers are the point.
const GRASS_SLOPE_MAX: float = 35.0
const REED_DEPTH_MAX: float = 0.4
const PAD_WITHIN: float = 0.01
const GRASS_HEIGHTS: Vector2 = Vector2(0.3, 0.6)
## Flowers are low: under the shortest grass and a little.
const FLOWER_HEIGHTS: Vector2 = Vector2(0.1, 0.4)
const GRASS_CARDS: Vector2i = Vector2i(2, 3)
const FLOWER_CARDS: Vector2i = Vector2i(1, 2)
const REED_HEIGHTS: Vector2 = Vector2(1.0, 1.8)
const PAD_SIDES: Vector2i = Vector2i(6, 8)
## Each kind's most cards and triangles an item, as the budgets ship them.
const ITEM_CARDS: Dictionary[StringName, int] = {&"grass_clump": 3, &"flowers": 2, &"reed_bed": 2, &"bush": 3, &"lily_pads": 0}
const ITEM_TRIANGLES: Dictionary[StringName, int] = {&"grass_clump": 6, &"flowers": 4, &"reed_bed": 4, &"bush": 24, &"lily_pads": 8}
const CARD_KINDS: Array[StringName] = [&"grass_clump", &"flowers", &"reed_bed", &"bush"]
## The fixtures: one 64 m cell, meshed a metre in from its border.
const SEED: int = 34
const AREA: Rect2 = Rect2(1.0, 1.0, 62.0, 62.0)
const CELL: float = 64.0
const WHOLE: Rect2 = Rect2(2.0, 2.0, 60.0, 60.0)
const ROAD_WIDTH: float = 4.0
const ROAD_Z: float = 16.0
const FLAGS_Z: float = 44.0
const ROAD_FROM: float = 6.0
const ROAD_TO: float = 30.0
const RIDGE_X: float = 50.0
const RIDGE_WIDTH: float = 20.0
const RIDGE_HEIGHT: float = 5.4
const POND: Rect2 = Rect2(18.0, 20.0, 28.0, 22.0)
const POND_SURFACE: float = -0.4
const POND_DEPTH: float = 1.5
const WATER_SHADER: StringName = &"spatial_env_water"
## The densities the fixtures are planted at, a square metre (the meadow with figures of the test's
## own, so a bush is tried as thick as grass).
const MEADOW_DENSITY: float = 0.4
const POND_DENSITY: float = 0.8
## The region a kind's greatest density is tried in, and where its eye stands: on its south edge,
## looking north across it.
const FULL: Rect2 = Rect2(20.0, 20.0, 24.0, 24.0)
## The reeds' region: the pond's north-west corner and the rim either side of it.
const REED_CORNER: Rect2 = Rect2(14.0, 14.0, 16.0, 14.0)
const FULL_EYES: Array[Vector2] = [Vector2(32.0, 44.0), Vector2(32.0, 32.0)]
const POND_EYES: Array[Vector2] = [Vector2(32.0, 16.0), Vector2(12.0, 31.0)]
## The kinds whose item is one overdraw layer (`overdraw_layers` `item`), and an eye's height among
## their cards, metres.
const LOW_KINDS: Array[StringName] = [&"grass_clump", &"flowers"]
const LOW_EYE: float = 0.15
## A region far denser than any kind allows, built with figures of the test's own.
const THICK_DENSITY: float = 3.0
const THICK: Rect2 = Rect2(4.0, 4.0, 56.0, 56.0)
const ALPHA_CUT: float = 0.5
const COVER_FIT: float = 0.002
const FIT: float = 1e-4
const CARD: StringName = &"card"
const TRI: StringName = &"tri"


func test_no_grass_or_flower_card_or_bush_stands_on_a_road_or_flagstone_face_or_on_ground_over_35_degrees() -> void:
	# Arrange
	for kind: StringName in [&"grass_clump", &"flowers", &"bush"]:
		var builder: PlaceBuilder = _meadow()
		var ground: PlaceCoverGround = PlaceCoverGround.new(builder.triangles())
		var density: float = MEADOW_DENSITY
		# Act
		var laid: PlaceGroundCover.Laid = PlaceGroundCover.plant(builder, &"meadow", kind, {"region": _outline(WHOLE), "density": density},
				_loose_knobs())
		# Assert
		assert_eq(builder.check(), PackedStringArray(), "%s: the meadow builds clean" % kind)
		if not assert_not_null(laid, "%s: the region is laid" % kind):
			continue
		var feet: PackedVector3Array = _card_feet(builder)
		assert_true(feet.size() >= laid.items and laid.items > 20, "%s: %d items stand with %d cards" % [kind, laid.items, feet.size()])
		for foot: Vector3 in feet:
			var spot: PlaceCoverGround.Spot = ground.spot(foot.x, foot.z)
			if not assert_true(spot.found and (spot.kind == &"grass" or (kind == &"bush" and spot.kind == &"earth")),
					"%s: the card at %s stands on '%s'" % [kind, foot, spot.kind]):
				break
			if not assert_true(spot.slope < GRASS_SLOPE_MAX, "%s: the card at %s stands on a face of %.1f degrees" % [kind, foot, spot.slope]):
				break
			if not assert_true(absf(foot.z - ROAD_Z) > 0.5 or foot.x < ROAD_FROM or foot.x > ROAD_TO, "%s: the card at %s stands in the road's middle" % [kind, foot]):
				break
		# The fixture is no empty promise: candidates fell on each of the three and were dropped.
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = builder.seed_for(&"meadow")
		var dropped: Dictionary[String, int] = {"dirt_road": 0, "flagstone_path": 0, "steep": 0}
		var stand: int = 0
		for p: Vector2 in PlaceCoverGround.candidates(_outline(WHOLE), density, rng):
			var spot: PlaceCoverGround.Spot = ground.spot(p.x, p.y)
			if dropped.has(String(spot.kind)):
				dropped[String(spot.kind)] += 1
			elif spot.kind == &"grass" and spot.slope >= GRASS_SLOPE_MAX:
				dropped["steep"] += 1
			elif spot.kind == &"grass":
				stand += 1
		for why: String in dropped:
			assert_true(dropped[why] >= 3, "%s: %d candidates fell on %s" % [kind, dropped[why], why])
		assert_eq(laid.items, stand, "%s: every candidate on grass under the slope stands, and no other" % kind)


func test_reeds_stand_only_where_the_water_is_between_0_and_0_4_m_deep_and_1_to_1_8_m_over_it() -> void:
	# Arrange
	var builder: PlaceBuilder = _pond()
	var field: PlaceHeightField = _pond_field()
	var ground: PlaceCoverGround = PlaceCoverGround.new(builder.triangles())
	# Act
	var laid: PlaceGroundCover.Laid = PlaceGroundCover.plant(builder, &"rim", &"reed_bed", {"region": _outline(WHOLE), "density": POND_DENSITY})
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "the pond builds clean")
	if not assert_true(laid != null and laid.items >= 20, "reeds stand on the rim"):
		return
	var deep: int = 0
	var dry: int = 0
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = builder.seed_for(&"rim")
	for p: Vector2 in PlaceCoverGround.candidates(_outline(WHOLE), POND_DENSITY, rng):
		var depth: float = ground.spot(p.x, p.y).depth
		deep += 1 if depth >= REED_DEPTH_MAX else 0
		dry += 1 if depth <= 0.0 else 0
	assert_true(deep >= 20 and dry >= 20, "candidates fell in deeper water (%d) and on dry ground (%d)" % [deep, dry])
	for card: Array in _cards(builder):
		var foot: Vector3 = ((card[0] as Vector3) + (card[1] as Vector3)) * 0.5
		var depth: float = ground.spot(foot.x, foot.z).depth
		if not assert_true(depth > 0.0 and depth < REED_DEPTH_MAX, "the reed at %s stands in %.3f m of water" % [foot, depth]):
			break
		# The field itself, read with no mesh between: the same line within the mesh's own fit.
		var true_depth: float = field.water_depth(foot.x, foot.z, field.height(foot.x, foot.z))
		assert_true(true_depth > -0.05 and true_depth < REED_DEPTH_MAX + 0.05, "the reed at %s: the field's depth is %.3f" % [foot, true_depth])
		var over: float = (card[2] as Vector3).y - POND_SURFACE
		if not assert_true(over >= REED_HEIGHTS.x - FIT and over <= REED_HEIGHTS.y + FIT, "the reed at %s stands %.3f m over the water" % [foot, over]):
			break
		assert_true(foot.y < POND_SURFACE - depth + FIT, "the reed at %s is rooted on the bed" % foot)


func test_every_lily_pad_lies_at_the_surface_within_a_centimetre_and_no_two_are_closer_than_their_radii() -> void:
	# Arrange
	var builder: PlaceBuilder = _pond()
	var ground: PlaceCoverGround = PlaceCoverGround.new(builder.triangles())
	var knobs: PlaceKitCoverKnobs = _shipped_knobs()
	var density: float = knobs.rows[&"lily_pads"].n(&"density_max")
	var before: int = builder.triangles().size()
	# Act
	var laid: PlaceGroundCover.Laid = PlaceGroundCover.plant(builder, &"pads", &"lily_pads", {"region": _outline(WHOLE), "density": density})
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "the pond builds clean")
	if not assert_true(laid != null and laid.items >= 20, "pads lie on the pond"):
		return
	var all: Array[BuilderTriangle] = builder.triangles()
	var per_pad: PackedInt32Array = PackedInt32Array()
	per_pad.resize(laid.items)
	for i: int in range(before, all.size()):
		var t: BuilderTriangle = all[i]
		assert_true(t.call_name == TRI and not t.solid and t.plant == 0, "a pad is plain faces of the plant, none solid, no card")
		var on: int = -1
		for corner: Vector3 in [t.a, t.b, t.c]:
			if not assert_almost_eq(corner.y, POND_SURFACE, PAD_WITHIN, "a pad corner at %s against the surface" % corner):
				return
			for n: int in laid.items:
				if corner.distance_to(laid.points[n]) < FIT:
					on = n
		if not assert_true(on >= 0, "each pad face fans from a pad's middle"):
			return
		per_pad[on] += 1
		for corner: Vector3 in [t.a, t.b, t.c]:
			assert_true(corner.distance_to(laid.points[on]) <= laid.radii[on] + FIT, "the pad's rim is its radius out")
	for n: int in laid.items:
		assert_true(per_pad[n] >= PAD_SIDES.x and per_pad[n] <= PAD_SIDES.y, "pad %d has %d sides" % [n, per_pad[n]])
		assert_true(ground.spot(laid.points[n].x, laid.points[n].z).depth > knobs.pad_depth_min, "pad %d lies over deep enough water" % n)
		for m: int in n:
			var apart: float = Vector2(laid.points[n].x - laid.points[m].x, laid.points[n].z - laid.points[m].z).length()
			if not assert_true(apart >= laid.radii[n] + laid.radii[m], "pads %d and %d lie %.3f m apart, their radii %.3f and %.3f"
					% [m, n, apart, laid.radii[m], laid.radii[n]]):
				return
	# Some candidates over deep water were dropped for a neighbour: the spacing rule did work.
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = builder.seed_for(&"pads")
	var wet: int = 0
	for p: Vector2 in PlaceCoverGround.candidates(_outline(WHOLE), density, rng):
		wet += 1 if ground.spot(p.x, p.y).depth > knobs.pad_depth_min else 0
	assert_true(wet > laid.items, "%d candidates lay over the water and %d pads lie" % [wet, laid.items])


func test_each_kinds_items_are_its_form_in_the_item_budget_and_none_collides() -> void:
	# Arrange
	var budgets: PlaceKitBudgets = _shipped_budgets()
	var knobs: PlaceKitCoverKnobs = _shipped_knobs()
	for kind: StringName in ITEM_CARDS:
		assert_eq(budgets.cover_cards_max(kind), ITEM_CARDS[kind], "%s: cards an item" % kind)
		assert_eq(budgets.cover_triangles_max(kind), ITEM_TRIANGLES[kind], "%s: triangles an item" % kind)
		var builder: PlaceBuilder = _pond() if kind == &"reed_bed" or kind == &"lily_pads" else _flat()
		var before: int = builder.triangles().size()
		# Act
		var laid: PlaceGroundCover.Laid = PlaceGroundCover.plant(builder, &"patch", kind, {"region": _outline(WHOLE),
				"density": knobs.rows[kind].n(&"density_max")})
		# Assert
		assert_eq(builder.check(), PackedStringArray(), "%s builds clean" % kind)
		if not assert_true(laid != null and laid.items >= 10, "%s: items stand" % kind):
			continue
		var all: Array[BuilderTriangle] = builder.triangles()
		for i: int in range(before, all.size()):
			if not assert_true(not all[i].solid and all[i].plant == 0, "%s: no face collides and each is the region's" % kind):
				break
		var cards: Array[Array] = _cards(builder)
		assert_eq(cards.size(), laid.cards, "%s: the cards counted are the cards built" % kind)
		assert_eq(all.size() - before, laid.triangles, "%s: the triangles counted are the triangles built" % kind)
		assert_le(laid.cards, laid.items * ITEM_CARDS[kind], "%s: cards an item" % kind)
		assert_le(laid.triangles, laid.items * ITEM_TRIANGLES[kind], "%s: triangles an item" % kind)
		if kind == &"grass_clump" or kind == &"flowers":
			var span: Vector2i = GRASS_CARDS if kind == &"grass_clump" else FLOWER_CARDS
			assert_true(laid.cards >= laid.items * span.x and laid.cards <= laid.items * span.y and laid.cards > laid.items * span.x,
					"%s: %d cards on %d items" % [kind, laid.cards, laid.items])
			for card: Array in cards:
				var tall: float = (card[2] as Vector3).y - (card[0] as Vector3).y - knobs.rows[kind].n(&"sink")
				var range_of: Vector2 = GRASS_HEIGHTS if kind == &"grass_clump" else FLOWER_HEIGHTS
				if not assert_true(tall >= range_of.x - FIT and tall <= range_of.y + FIT, "%s: a card stands %.3f m over the ground" % [kind, tall]):
					break
		if kind == &"bush":
			assert_eq(laid.triangles - laid.cards * 2, laid.items * 18, "a bush's mound is 18 plain faces")
			assert_true(laid.cards >= laid.items * 2, "a bush carries two cards or more")
		if kind == &"lily_pads":
			assert_eq(laid.cards, 0, "a pad is no card")


func test_a_region_at_each_kinds_greatest_density_passes_the_card_and_overdraw_budgets() -> void:
	# Arrange
	var budgets: PlaceKitBudgets = _shipped_budgets()
	var knobs: PlaceKitCoverKnobs = _shipped_knobs()
	var fov: float = PlaceOverdrawStep.read_fov(PlaceOverdrawStep.VIEW_OPTIONS_FILE, PackedStringArray())
	for kind: StringName in CARD_KINDS:
		var wet: bool = kind == &"reed_bed"
		var builder: PlaceBuilder = _pond() if wet else _flat()
		var region: Rect2 = REED_CORNER if wet else FULL
		# Act
		var laid: PlaceGroundCover.Laid = PlaceGroundCover.plant(builder, &"full", kind, {"region": _outline(region),
				"density": knobs.rows[kind].n(&"density_max")})
		var lines: PackedStringArray = PlacePlantSpec.budget_lines(builder.triangles(), builder.plant_names(), builder.plant_kinds(), budgets, CELL)
		var eyes: Array[PlaceOverdraw.Eye] = []
		for at: Vector2 in (POND_EYES if wet else FULL_EYES):
			for yaw: float in [0.0, 90.0, 180.0, 270.0]:
				eyes.append(PlaceOverdraw.Eye.new("%s facing %d" % [at, int(yaw)], Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)),
						Vector3(at.x, budgets.eye_height(), at.y))))
		var estimate: PlaceOverdraw = PlaceOverdraw.new()
		estimate.run(eyes, PlaceOverdraw.cards_of(builder.triangles()), fov, budgets.overdraw_rays(), budgets.overdraw_depth_max(), _level_ground,
				PlaceGroundCover.card_layers(builder.triangles(), builder.plant_kinds(), knobs))
		# Assert
		assert_eq(builder.check(), PackedStringArray(), "%s: the region builds clean" % kind)
		assert_true(laid != null and laid.cards >= 30, "%s: the region carries cards" % kind)
		assert_eq(lines, PackedStringArray(), "%s: the cell's cards are in budget" % kind)
		assert_true(estimate.worst >= 1, "%s: the eyes see its cards" % kind)
		assert_eq(estimate.lines, PackedStringArray(), "%s: the deepest ray crosses %d cards" % [kind, estimate.worst])


func test_a_low_clumps_cards_are_one_overdraw_layer_and_a_reeds_or_a_bushs_are_one_each() -> void:
	# Arrange: an eye at a clump's own height looking level across the meadow, so a ray crosses whole clumps.
	var budgets: PlaceKitBudgets = _shipped_budgets()
	var knobs: PlaceKitCoverKnobs = _shipped_knobs()
	var fov: float = PlaceOverdrawStep.read_fov(PlaceOverdrawStep.VIEW_OPTIONS_FILE, PackedStringArray())
	var eye: Transform3D = Transform3D(Basis(), Vector3(32.0, LOW_EYE, 44.0))
	for kind: StringName in CARD_KINDS:
		var wet: bool = kind == &"reed_bed"
		var builder: PlaceBuilder = _pond() if wet else _flat()
		var laid: PlaceGroundCover.Laid = PlaceGroundCover.plant(builder, &"full", kind, {"region": _outline(REED_CORNER if wet else FULL),
				"density": knobs.rows[kind].n(&"density_max")})
		var cards: Array[PackedVector3Array] = PlaceOverdraw.cards_of(builder.triangles())
		# Act
		var layers: PackedInt32Array = PlaceGroundCover.card_layers(builder.triangles(), builder.plant_kinds(), knobs)
		var by_card: PackedInt32Array = PlaceOverdraw.ray_depths(eye, cards, fov, budgets.overdraw_rays(), _level_ground)
		var by_layer: PackedInt32Array = PlaceOverdraw.ray_depths(eye, cards, fov, budgets.overdraw_rays(), _level_ground, layers)
		# Assert
		assert_eq(layers.size(), cards.size(), "%s: one layer figure a card" % kind)
		var distinct: Dictionary[int, bool] = {}
		for layer: int in layers:
			distinct[layer] = true
		if LOW_KINDS.has(kind):
			assert_eq(distinct.size(), laid.items, "%s: as many layers as items, %d cards in them" % [kind, laid.cards])
			assert_false(distinct.has(-1), "%s: no card is a layer of its own" % kind)
			var fewer: int = 0
			for at: int in by_card.size():
				if by_layer[at] > by_card[at]:
					fail("%s: ray %d counts %d layers over its %d cards" % [kind, at, by_layer[at], by_card[at]])
					break
				fewer += 1 if by_layer[at] < by_card[at] else 0
			assert_true(fewer > 0, "%s: some ray crosses two cards of one clump and counts them once" % kind)
		else:
			assert_eq(distinct.keys(), [-1], "%s: every card is a layer of its own" % kind)
			assert_eq(by_layer, by_card, "%s: every ray counts its cards as before" % kind)


func test_a_region_over_its_kinds_density_max_fails_naming_the_region_and_builds_nothing() -> void:
	# Arrange
	var knobs: PlaceKitCoverKnobs = _shipped_knobs()
	for kind: StringName in PlaceKitCoverKnobs.KINDS:
		var builder: PlaceBuilder = _flat()
		var before: int = builder.triangles().size()
		var most: float = knobs.rows[kind].n(&"density_max")
		# Act
		var laid: PlaceGroundCover.Laid = PlaceGroundCover.plant(builder, &"too_thick", kind, {"region": _outline(FULL), "density": most * 1.01})
		# Assert
		assert_null(laid, "%s: nothing is laid" % kind)
		assert_eq(builder.triangles().size(), before, "%s: nothing is built" % kind)
		_has(builder.check(), ["'too_thick'", String(kind), "density_max of %s" % most])


func test_a_region_too_thick_for_the_cell_or_the_overdraw_fails_each_naming_the_region() -> void:
	# Arrange: figures of the test's own that let a density through no shipped kind allows.
	var budgets: PlaceKitBudgets = _shipped_budgets()
	var fov: float = PlaceOverdrawStep.read_fov(PlaceOverdrawStep.VIEW_OPTIONS_FILE, PackedStringArray())
	var loose: PlaceKitCoverKnobs = _loose_knobs()
	var builder: PlaceBuilder = _flat()
	PlacePlantSpec.plant(builder, Transform3D(Basis(), Vector3(8.0, 0.0, 8.0)), PlacePlantSpec.new(&"fir", &"lone_fir",
			{"height": 12.0, "spread": 5.0, "tiers": 7}))
	# Act
	var laid: PlaceGroundCover.Laid = PlaceGroundCover.plant(builder, &"thicket", &"grass_clump", {"region": _outline(THICK),
			"density": THICK_DENSITY}, loose)
	var lines: PackedStringArray = PlacePlantSpec.budget_lines(builder.triangles(), builder.plant_names(), builder.plant_kinds(), budgets, CELL)
	var eye: PlaceOverdraw.Eye = PlaceOverdraw.Eye.new("south", Transform3D(Basis(), Vector3(32.0, budgets.eye_height(), 58.0)))
	var estimate: PlaceOverdraw = PlaceOverdraw.new()
	estimate.run([eye] as Array[PlaceOverdraw.Eye], PlaceOverdraw.cards_of(builder.triangles()), fov, budgets.overdraw_rays(),
			budgets.overdraw_depth_max(), _level_ground)
	var named: PackedStringArray = PlaceGroundCover.overdraw_lines(builder.triangles(), builder.plant_names(), builder.plant_kinds(),
			budgets, eye.name, eye.pose, fov, estimate.deepest_ray[0], _level_ground)
	# Assert
	assert_true(laid != null and laid.cards > budgets.cards_per_cell_max(), "the thicket carries more cards than a cell may")
	assert_eq(lines.size(), 2, "the cell's line and the region's, and none for the fir: %s" % lines)
	_has(lines, ["cell (0, 0)", "over cards_per_cell_max of %d" % budgets.cards_per_cell_max()])
	_has(lines, ["cell (0, 0): region 'thicket' (grass_clump) stands %d of its" % laid.cards])
	assert_eq(estimate.lines.size(), 1, "the eye's ray is over the depth")
	assert_true(estimate.worst > budgets.overdraw_depth_max(), "the deepest ray crosses %d cards" % estimate.worst)
	assert_eq(named.size(), 1, "one region stands on the ray: %s" % named)
	_has(named, ["eye 'south'", "region 'thicket' (grass_clump) has %d of the %d cards" % [estimate.worst, estimate.worst]])


func test_the_ground_reader_gives_a_faces_kind_slope_and_water_depth_and_nothing_off_the_ground() -> void:
	# Arrange: a face rising 1 in 1 along x (45 degrees), a level road face beside it, water at 0.5.
	var triangles: Array[BuilderTriangle] = [_face(&"terrain", &"grass", Vector3(0, 0, 0), Vector3(2, 2, 0), Vector3(0, 0, 2)),
			_face(&"terrain", &"dirt_road", Vector3(4, 0.1, 0), Vector3(6, 0.1, 0), Vector3(4, 0.1, 2)),
			_face(&"water", &"wade", Vector3(-1, 0.5, -1), Vector3(9, 0.5, -1), Vector3(-1, 0.5, 9)),
			_face(&"quad", &"stone", Vector3(10, 3, 0), Vector3(12, 3, 0), Vector3(10, 3, 2))]
	# Act
	var ground: PlaceCoverGround = PlaceCoverGround.new(triangles)
	var slope: PlaceCoverGround.Spot = ground.spot(0.25, 0.5)
	var road: PlaceCoverGround.Spot = ground.spot(4.5, 0.5)
	var off: PlaceCoverGround.Spot = ground.spot(10.5, 0.5)
	# Assert
	assert_eq(ground.counts(), Vector2i(2, 1), "two terrain faces and one water face are read, and no other call's")
	assert_true(slope.found and slope.kind == &"grass", "the slope is found")
	assert_almost_eq(slope.slope, 45.0, 0.001, "its slope")
	assert_almost_eq(slope.y, 0.25, FIT, "its height at the point")
	assert_almost_eq(slope.depth, 0.25, FIT, "the water over it")
	assert_true(road.found and road.kind == &"dirt_road", "the road is found")
	assert_almost_eq(road.slope, 0.0, 0.001, "the road is level")
	assert_almost_eq(road.depth, 0.4, FIT, "the water over the road")
	assert_false(off.found, "a face no terrain laid is no ground")
	assert_eq(off.depth, -INF, "and carries no water")
	assert_false(ground.spot(1.9, 1.9).found, "a point off every face finds none")


func test_each_cover_knob_is_its_tiles_share_of_opaque_pixels() -> void:
	# Arrange
	var knobs: PlaceKitCoverKnobs = _shipped_knobs()
	for kind: StringName in CARD_KINDS:
		var row: PlaceKitCoverKnobs.Row = knobs.rows[kind]
		# Act
		var image: Image = Image.load_from_file(ProjectSettings.globalize_path(row.path(&"tile")))
		if not assert_true(image != null and not image.is_empty(), "%s reads" % row.path(&"tile")):
			continue
		var opaque: int = 0
		for y: int in image.get_height():
			for x: int in image.get_width():
				opaque += 1 if image.get_pixel(x, y).a >= ALPHA_CUT else 0
		var cover: float = float(opaque) / float(image.get_width() * image.get_height())
		# Assert
		assert_almost_eq(row.n(&"tile_cover"), cover, COVER_FIT, "%s 'tile_cover' against %s" % [kind, row.path(&"tile")])


func test_each_kind_built_twice_with_one_seed_is_the_same_bytes_and_another_name_is_not() -> void:
	# Arrange
	var knobs: PlaceKitCoverKnobs = _shipped_knobs()
	for kind: StringName in PlaceKitCoverKnobs.KINDS:
		var builds: Array[PackedByteArray] = []
		for region_name: StringName in [&"one", &"one", &"other"]:
			var builder: PlaceBuilder = _pond() if kind == &"reed_bed" or kind == &"lily_pads" else _flat()
			var before: int = builder.triangles().size()
			# Act
			PlacePlantSpec.plant(builder, Transform3D.IDENTITY, PlacePlantSpec.new(kind, region_name, {"region": _outline(WHOLE),
					"density": knobs.rows[kind].n(&"density_max")}))
			var corners: PackedVector3Array = PackedVector3Array()
			var all: Array[BuilderTriangle] = builder.triangles()
			for i: int in range(before, all.size()):
				corners.append_array(PackedVector3Array([all[i].a, all[i].b, all[i].c]))
			builds.append(var_to_bytes(corners))
			assert_eq(builder.plant_kinds(), [kind] as Array[StringName], "%s: the region is one plant of its kind" % kind)
			assert_true(builder.seed_names().has(region_name), "%s: its chance is its name's seed" % kind)
		# Assert
		assert_true(builds[0].size() > 100, "%s: something was built" % kind)
		assert_eq(builds[0], builds[1], "%s: one name, one seed, the same bytes" % kind)
		assert_ne(builds[0], builds[2], "%s: another name builds another" % kind)


func test_bad_params_and_bad_figures_are_each_refused_by_name() -> void:
	# Arrange
	var bad: Array[Array] = [[{"density": 0.2}, "param 'region'"], [{"region": PackedVector2Array([Vector2.ZERO, Vector2.ONE]), "density": 0.2}, "param 'region'"],
			[{"region": _outline(FULL)}, "param 'density'"], [{"region": _outline(FULL), "density": 0.0}, "param 'density'"]]
	for row: Array in bad:
		var builder: PlaceBuilder = _flat()
		var before: int = builder.triangles().size()
		# Act
		var made: int = PlacePlantSpec.plant(builder, Transform3D.IDENTITY, PlacePlantSpec.new(&"grass_clump", &"odd_patch", row[0]))
		# Assert
		assert_eq(made, 0, "nothing is built")
		assert_eq(builder.triangles().size(), before, "nothing is built")
		_has(builder.check(), ["'odd_patch'", row[1]])
	var top: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceKitCoverKnobs.FILE))
	var faults: Array[Array] = [["grass_clump", "tile_cover", 1.2, "grass_clump 'tile_cover' is 1.2"],
			["reed_bed", "height_min", 2.5, "reed_bed 'height_min' is over 'height_max'"], ["lily_pads", "sides_min", 2, "'sides_min' are 3 or more"],
			["lines", "pad_lift", 0.02, "'pad_lift' is 0.02, over 'pad_level_within'"], ["lines", "grass_slope_max", 90.0, "'grass_slope_max' is 90"],
			["bush", "density_max", 0, "bush 'density_max' is 0"],
			["reed_bed", "overdraw_layers", "item", "reed_bed 'overdraw_layers' is \"item\", yet its 'height_max' of 1.8 is over 'low_cover_height_max'"],
			["grass_clump", "overdraw_layers", "each", "grass_clump 'overdraw_layers' is missing or not \"item\" or \"card\""]]
	for fault: Array in faults:
		var changed: Dictionary = top.duplicate(true)
		(changed[fault[0]] as Dictionary)[fault[1]] = fault[2]
		var problems: PackedStringArray = PackedStringArray()
		# Act
		var read: PlaceKitCoverKnobs = PlaceKitCoverKnobs.from_dict(changed, problems)
		# Assert
		assert_null(read, "%s '%s' as %s is refused" % [fault[0], fault[1], fault[2]])
		_has(problems, [fault[3]])
	var cover_problems: PackedStringArray = PackedStringArray()
	assert_false(PlaceKitBudgets.new().set_cover({"grass_clump": {"triangles": 6}}, cover_problems), "a cover row with no cards is refused")
	_has(cover_problems, ["cover 'grass_clump' 'cards'"])
	assert_eq(PlaceKitBudgets.new().cover_over(&"moss", &"north", 1, 2), "plant 'north': cover kind 'moss' has no row in the budgets' 'cover'",
			"a kind with no row")
	assert_ne(_shipped_budgets().cover_over(&"grass_clump", &"north", 4, 6), "", "a clump of four cards is over its row")
	assert_ne(_shipped_budgets().cover_over(&"grass_clump", &"north", 3, 8), "", "a clump of eight triangles is over its row")


# --- fixtures -------------------------------------------------------------------------------------

# Each card of `builder` as its three corners [foot left, foot right, top left] (a `card` call's
# first triangle is p0, p2, p1 and its second p0, p3, p2).
func _cards(builder: PlaceBuilder) -> Array[Array]:
	var out: Array[Array] = []
	var last_call: int = -1
	for t: BuilderTriangle in builder.triangles():
		if t.call_name != CARD or t.call_number == last_call:
			continue
		last_call = t.call_number
		out.append([t.a, t.c, t.b - (t.c - t.a)])
	return out


# The middle of each card's foot.
func _card_feet(builder: PlaceBuilder) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for card: Array in _cards(builder):
		out.append(((card[0] as Vector3) + (card[1] as Vector3)) * 0.5)
	return out


func _outline(box: Rect2) -> PackedVector2Array:
	return PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)])


func _face(call_name: StringName, kind: StringName, a: Vector3, b: Vector3, c: Vector3) -> BuilderTriangle:
	var t: BuilderTriangle = BuilderTriangle.new()
	t.a = a
	t.b = b
	t.c = c
	t.ground_kind = kind
	t.call_name = call_name
	return t


# A level meadow, all grass.
func _flat() -> PlaceBuilder:
	return _laid(_field([]), false)


# A meadow with a dirt road and a flagstone path west to east and a ridge along its east.
func _meadow() -> PlaceBuilder:
	var shapes: Array[PlaceTerrainShape] = [
		_shape(&"hill", [Vector3(RIDGE_X, 0, -10), Vector3(RIDGE_X, 0, 74)], {"shape": "ridge", "width": RIDGE_WIDTH, "height": RIDGE_HEIGHT, "falloff": 1.0}),
		_shape(&"lane", [Vector3(ROAD_FROM, 0, ROAD_Z), Vector3(ROAD_TO, 0, ROAD_Z)], {"shape": "road", "width": ROAD_WIDTH, "ground": "dirt_road"}),
		_shape(&"flags", [Vector3(ROAD_FROM, 0, FLAGS_Z), Vector3(ROAD_TO, 0, FLAGS_Z)], {"shape": "road", "width": ROAD_WIDTH, "ground": "flagstone_path"})]
	return _laid(_field(shapes), false)


func _pond_field() -> PlaceHeightField:
	var rim: Array = [Vector3(POND.position.x, 0, POND.position.y), Vector3(POND.end.x, 0, POND.position.y),
			Vector3(POND.end.x, 0, POND.end.y), Vector3(POND.position.x, 0, POND.end.y)]
	return _field([_shape(&"mere", rim, {"shape": "pond", "surface": POND_SURFACE, "depth": POND_DEPTH})])


# A level meadow with a shelving pond in its middle.
func _pond() -> PlaceBuilder:
	return _laid(_pond_field(), true)


func _laid(field: PlaceHeightField, wet: bool) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilder.new(SEED, Color(0, 0, 0, 0), PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	builder.room(&"outside", [AABB(Vector3(-4, -20, -4), Vector3(72, 60, 72))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.terrain(&"spatial_env_baked", &"ground", field, AREA, _shipped_budgets(), CELL, [] as Array[PackedVector2Array], 135.0)
	if wet:
		builder.water(WATER_SHADER, &"water", field)
	assert_eq(builder.check(), PackedStringArray(), "the fixture's ground builds clean")
	return builder


func _seeds() -> Callable:
	return func(seed_name: StringName) -> int: return StableHash.stream_seed(SEED, seed_name)


func _terrain_knobs() -> PlaceTerrainKnobs:
	return PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, PackedStringArray())


func _field(shapes: Array) -> PlaceHeightField:
	var typed: Array[PlaceTerrainShape] = []
	typed.assign(shapes)
	return PlaceHeightField.new(typed, _terrain_knobs(), 0.0, _seeds())


func _shape(shape_name: StringName, points: Array, settings: Dictionary) -> PlaceTerrainShape:
	var problems: PackedStringArray = PackedStringArray()
	var shape: PlaceTerrainShape = PlaceTerrainShape.from_settings(shape_name, PackedVector3Array(points), settings, _terrain_knobs(),
			_seeds(), problems)
	assert_eq(problems, PackedStringArray(), "shape '%s' builds clean" % shape_name)
	return shape


func _shipped_budgets() -> PlaceKitBudgets:
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped budgets read")
	return budgets


func _shipped_knobs() -> PlaceKitCoverKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitCoverKnobs = PlaceKitCoverKnobs.read_file(PlaceKitCoverKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped cover figures read")
	return knobs


# The shipped figures with every kind let through far thicker than it ships.
func _loose_knobs() -> PlaceKitCoverKnobs:
	var top: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceKitCoverKnobs.FILE))
	for kind: StringName in PlaceKitCoverKnobs.KINDS:
		(top[String(kind)] as Dictionary)["density_max"] = THICK_DENSITY
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitCoverKnobs = PlaceKitCoverKnobs.from_dict(top, problems)
	assert_eq(problems, PackedStringArray(), "the loose figures read")
	return knobs


# The fixture's level ground as the overdraw's solid: where the ray from `from` meets y 0 on its
# way to `to`, or INF.
func _level_ground(from: Vector3, to: Vector3) -> float:
	if to.y >= 0.0 or from.y <= 0.0:
		return INF
	return from.distance_to(to) * from.y / (from.y - to.y)


func _has(lines: PackedStringArray, parts: Array) -> void:
	for line: String in lines:
		var all: bool = true
		for part: Variant in parts:
			all = all and line.contains(str(part))
		if all:
			assert_true(true)
			return
	assert_true(false, "no line with %s in %s" % [parts, lines])
