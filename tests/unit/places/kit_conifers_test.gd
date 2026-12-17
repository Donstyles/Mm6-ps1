## Place pipeline story 033: the fir, the pine and the bare tree (`PlaceTreeFir`, `PlaceTreePine`,
## `PlaceTreeBare`, on `PlaceTreeParts`' stem) and their far forms, built through
## `PlacePlantSpec.plant`. A fir with 7 tiers has 7 tapering rings of needle cards in budget; a
## pine's trunk is bare to two thirds of its height; a bare tree of depth 5 has 60 branches, none thinner than 4 cm,
## each thinner than its parent, in budget; each far form is two cards at most and its covered area
## is within 15 percent of the full tree's silhouette seen side on; and each is bit-identical built
## twice with one seed (lead rulings 1 to 3 and 6).
##
## The silhouette (ruling 2) is a raster: the full tree's triangles drawn side on (looking along z)
## on a grid of `RASTER_CELL` metres, a solid triangle covering its cells and a card covering its
## tile's cover of them (`tile_cover`, a knob the tile's own alpha is held to here), cards behind
## cards covering what the ones before left. The far form's area is one card's, face on, times
## `far_cover`. No physics server and no bake: the builder's triangles are read.
extends "res://tests/support/test_case.gd"

## The story's own figures: the exact numbers are the point.
const FIR_TIERS: int = 7
const FIR_CARDS_A_TIER: int = 3
const FIR_CARDS_MAX: Dictionary[StringName, int] = {&"small": 18, &"medium": 27, &"large": 36}
const PINE_CARDS_MAX: Dictionary[StringName, int] = {&"small": 8, &"medium": 12, &"large": 16}
const PINE_BARE: float = 2.0 / 3.0
const BARE_DEPTH: int = 5
## A bare tree of depth 5 (story 033 ruling 7): four boughs, each forking in two at every level, so
## 4 x (1 + 2 + 4 + 8) branches; no branch thinner than 4 cm (a radius of 2 cm) anywhere; and the
## depth's raised triangle budget (900 before; 1086 is 20.7 % over, inside the 30 % allowed).
const BARE_BRANCHES: int = 60
const BARE_RADIUS_LEAST: float = 0.02
const BARE_TRIANGLES_MAX: int = 1086
## The other depths' raised budgets (350, 450 and 650 before).
const BARE_DEPTH_TRIANGLES: Dictionary[StringName, int] = {&"depth2": 414, &"depth3": 510, &"depth4": 702}
## A pine's far form is held closer than the others (ruling 11).
const PINE_WITHIN: float = 0.1
const FAR_CARDS_MAX: int = 2
const SILHOUETTE_WITHIN: float = 0.15
const SOLID_RADIUS: float = 0.1
## The most thorns a bare tree carries, as the knobs ship it.
const THORNS_MOST: int = 12
## The sizes' least and greatest heights, as the knobs ship them, and the most tiers each size's
## card budget holds.
const HEIGHTS: Dictionary[StringName, Vector2] = {&"small": Vector2(4.0, 7.0), &"medium": Vector2(8.0, 13.0),
		&"large": Vector2(14.0, 20.0)}
const SIZES: Array[StringName] = [&"small", &"medium", &"large"]
const TIERS_MOST: Dictionary[StringName, int] = {&"small": 6, &"medium": 9, &"large": 12}
## A crown's spread as a share of the height, a kind.
const SPREADS: Dictionary[StringName, float] = {&"fir": 0.42, &"pine": 0.4, &"bare": 0.9}
## The trees the far forms are measured against: kind, height, spread and the kind's own params.
const MEASURED: Array[Array] = [
	[&"fir", 12.0, 5.0, {"tiers": 7}], [&"fir", 17.0, 7.0, {"tiers": 10}], [&"fir", 6.0, 3.0, {"tiers": 5}],
	[&"pine", 16.0, 6.0, {}], [&"pine", 11.0, 5.0, {}], [&"pine", 6.0, 3.0, {}],
	[&"bare", 9.0, 9.0, {"depth": 5, "thorns": 0}], [&"bare", 12.0, 10.0, {"depth": 5, "thorns": 12}],
	[&"bare", 7.0, 7.0, {"depth": 5, "thorns": 0}],
]
## The raster's cell, metres, and how close a cover knob is held to its tile's alpha.
const RASTER_CELL: float = 0.04
const COVER_FIT: float = 0.002
const ALPHA_CUT: float = 0.5
## Where the trees stand, and a yard that holds them.
const AT: Vector3 = Vector3(12.0, 0.0, 9.0)
const YARD: AABB = AABB(Vector3(-40.0, -30.0, -40.0), Vector3(120.0, 90.0, 120.0))
const CELL: float = 64.0
const TUBE: StringName = &"tube_path"
const CARD: StringName = &"card"
const FIT: float = 0.001
## Every kind of the story with params that build it.
const EVERY: Dictionary[StringName, Dictionary] = {
	&"fir": {"height": 12.0, "spread": 5.0, "tiers": 7}, &"pine": {"height": 16.0, "spread": 6.0},
	&"bare": {"height": 9.0, "spread": 9.0, "depth": 5, "thorns": 12},
	&"fir.far": {"height": 12.0, "spread": 5.0}, &"pine.far": {"height": 16.0, "spread": 6.0},
	&"bare.far": {"height": 9.0, "spread": 9.0},
}


func test_a_fir_with_7_tiers_has_7_rings_of_3_cards_each_narrower_than_the_one_below_in_budget() -> void:
	# Arrange
	var builder: PlaceBuilder = _yard_builder()
	# Act
	var shape: PlaceTreeParts.Shape = PlacePlantSpec.wood(builder, Transform3D(Basis(), AT),
			PlacePlantSpec.new(&"fir", &"fir_seven", {"height": 12.0, "spread": 5.0, "tiers": FIR_TIERS}))
	# Assert
	assert_eq(builder.check(), PackedStringArray())
	if not assert_not_null(shape):
		return
	var rings: Dictionary[int, PackedFloat32Array] = {}
	for card: Array in _cards(builder):
		var foot: int = roundi(minf(card[0].y, card[1].y) / FIT)
		var widths: PackedFloat32Array = rings.get(foot, PackedFloat32Array())
		widths.append(Vector2(card[0].x - card[1].x, card[0].z - card[1].z).length())
		rings[foot] = widths
	var feet: Array[int] = rings.keys()
	feet.sort()
	assert_eq(feet.size(), FIR_TIERS, "the rings, by the height of their feet")
	var below: float = INF
	for foot: int in feet:
		assert_eq(rings[foot].size(), FIR_CARDS_A_TIER, "the cards of the ring at %.2f m" % (foot * FIT))
		for width: float in rings[foot]:
			assert_almost_eq(width, rings[foot][0], FIT, "one ring's cards are one width")
		assert_true(rings[foot][0] < below - FIT, "the ring at %.2f m is %.3f m wide, narrower than the %.3f m below it"
				% [foot * FIT, rings[foot][0], below])
		below = rings[foot][0]
	assert_eq(shape.cards, FIR_TIERS * FIR_CARDS_A_TIER)
	assert_eq(builder.plant_kinds(), [&"fir.medium"] as Array[StringName])
	assert_eq(_budget_lines(builder), PackedStringArray(), "the fir is in its card and triangle budgets")


func test_a_fir_at_each_sizes_heights_with_the_sizes_most_tiers_is_in_budget_and_one_tier_more_is_not() -> void:
	# Arrange
	var budgets: PlaceKitBudgets = _shipped_budgets()
	for size: StringName in SIZES:
		assert_eq(budgets.plant_cards_max(PlaceKitBudgets.sized_kind(&"fir", size)), FIR_CARDS_MAX[size], "fir %s cards" % size)
		for height: float in [HEIGHTS[size].x, HEIGHTS[size].y]:
			for over: int in [0, 1]:
				var builder: PlaceBuilder = _yard_builder()
				var tiers: int = TIERS_MOST[size] + over
				# Act
				PlacePlantSpec.plant(builder, Transform3D(Basis(), AT), PlacePlantSpec.new(&"fir", &"fir_sized",
						{"height": height, "spread": height * SPREADS[&"fir"], "tiers": tiers}))
				var lines: PackedStringArray = _budget_lines(builder)
				lines.append_array(builder.check())
				# Assert
				if over == 0:
					assert_eq(lines, PackedStringArray(), "fir %s %s m with %d tiers" % [size, height, tiers])
				else:
					assert_eq(lines.size(), 1, "fir %s %s m with %d tiers is refused once: %s" % [size, height, tiers, lines])
					assert_true(lines.size() == 1 and lines[0].contains("fir_sized"), "naming the fir: %s" % [lines])


func test_a_pines_trunk_is_bare_to_two_thirds_of_its_height_and_its_top_cluster_is_in_budget() -> void:
	# Arrange
	var budgets: PlaceKitBudgets = _shipped_budgets()
	for size: StringName in SIZES:
		assert_eq(budgets.plant_cards_max(PlaceKitBudgets.sized_kind(&"pine", size)), PINE_CARDS_MAX[size], "pine %s cards" % size)
		for height: float in [HEIGHTS[size].x, HEIGHTS[size].y]:
			var builder: PlaceBuilder = _yard_builder()
			# Act
			var shape: PlaceTreeParts.Shape = PlacePlantSpec.wood(builder, Transform3D(Basis(), AT),
					PlacePlantSpec.new(&"pine", &"pine_sized", {"height": height, "spread": height * SPREADS[&"pine"]}))
			# Assert
			assert_eq(builder.check(), PackedStringArray())
			if not assert_not_null(shape, "pine %s %s m builds" % [size, height]):
				continue
			var bare_to: float = shape.base.y + height * PINE_BARE
			var lowest: float = INF
			var cluster: int = 0
			var highest_trunk: float = -INF
			for t: BuilderTriangle in builder.triangles():
				var is_stem: bool = t.call_name == TUBE and (t.call_number == shape.trunk_call or shape.root_calls.has(t.call_number))
				for p: Vector3 in [t.a, t.b, t.c]:
					if is_stem:
						highest_trunk = maxf(highest_trunk, p.y)
					else:
						lowest = minf(lowest, p.y)
				cluster += 0 if is_stem else 1
			assert_true(cluster > 0 and shape.branches.size() > 0 and shape.cards > 0, "pine %s %s m has a top cluster" % [size, height])
			assert_true(lowest >= bare_to - FIT, "pine %s %s m: nothing but trunk and roots under %.3f m; the cluster's lowest point is at %.3f m"
					% [size, height, bare_to, lowest])
			assert_true(highest_trunk > bare_to, "the trunk rises past the bare two thirds, to %.3f m" % highest_trunk)
			assert_eq(_budget_lines(builder), PackedStringArray(), "pine %s %s m is in budget" % [size, height])


func test_a_bare_tree_of_depth_5_has_60_branches_none_thinner_than_4_cm_each_thinner_than_its_parent_no_card_and_is_in_budget() -> void:
	# Arrange
	var budgets: PlaceKitBudgets = _shipped_budgets()
	assert_eq(budgets.tree_triangles_max(&"depth5"), BARE_TRIANGLES_MAX)
	for depth: StringName in BARE_DEPTH_TRIANGLES:
		assert_eq(budgets.tree_triangles_max(depth), BARE_DEPTH_TRIANGLES[depth], "the budget of %s" % depth)
	for height: float in [HEIGHTS[&"small"].x, 9.0, HEIGHTS[&"large"].y]:
		var builder: PlaceBuilder = _yard_builder()
		# Act
		var shape: PlaceTreeParts.Shape = PlacePlantSpec.wood(builder, Transform3D(Basis(), AT), PlacePlantSpec.new(&"bare",
				&"bare_deep", {"height": height, "spread": height * SPREADS[&"bare"], "depth": BARE_DEPTH, "thorns": THORNS_MOST}))
		# Assert
		assert_eq(builder.check(), PackedStringArray())
		if not assert_not_null(shape, "bare %s m builds" % height):
			continue
		assert_eq(shape.branches.size(), BARE_BRANCHES, "bare %s m: its branches" % height)
		assert_eq(shape.branch_parent.size(), shape.branches.size())
		var from_trunk: int = 0
		for b: int in shape.branches.size():
			var parent: int = shape.branch_parent[b]
			var mine: float = shape.branch_radii[b][0]
			if parent < 0:
				from_trunk += 1
				var theirs: float = shape.radius_at(shape.branches[b][0].y - shape.base.y)
				assert_true(mine < theirs, "bare %s m: bough %d starts %.4f m thick, thinner than the trunk's %.4f m there" % [height, b, mine, theirs])
			else:
				assert_true(parent < b and mine < shape.branch_radii[parent][0], "bare %s m: branch %d starts %.4f m thick, thinner than its parent %d's %.4f m"
						% [height, b, mine, parent, shape.branch_radii[parent][0]])
			assert_true(shape.branch_radii[b][-1] < mine, "a branch tapers")
			assert_ge(shape.branch_radii[b][-1], BARE_RADIUS_LEAST - FIT * FIT, "bare %s m: branch %d's tip is no thinner than 4 cm" % [height, b])
		assert_true(from_trunk > 0 and from_trunk < shape.branches.size(), "bare %s m: boughs leave the trunk and branches leave boughs" % height)
		assert_eq(shape.cards, 0)
		assert_eq(_cards(builder).size(), 0, "a bare tree has no card")
		assert_eq(shape.thorns, THORNS_MOST)
		assert_eq(builder.plant_kinds(), [&"bare.depth5"] as Array[StringName])
		assert_eq(shape.triangles, builder.triangles().size(), "the shape counts its triangles")
		assert_le(shape.triangles, BARE_TRIANGLES_MAX, "bare %s m: its triangles" % height)
		assert_eq(_budget_lines(builder), PackedStringArray(), "bare %s m is in budget" % height)


func test_trunks_and_thick_branches_collide_and_thin_branches_roots_thorns_and_cards_do_not() -> void:
	for kind: StringName in [&"fir", &"pine", &"bare"]:
		# Arrange
		var builder: PlaceBuilder = _yard_builder()
		var params: Dictionary = (EVERY[kind] as Dictionary).duplicate()
		params["height"] = HEIGHTS[&"large"].y
		params["spread"] = HEIGHTS[&"large"].y * SPREADS[kind]
		# Act
		var shape: PlaceTreeParts.Shape = PlacePlantSpec.wood(builder, Transform3D(Basis(), AT), PlacePlantSpec.new(kind, &"tall", params))
		# Assert
		if not assert_not_null(shape, "%s builds: %s" % [kind, builder.check()]):
			continue
		var thick: int = 0
		var thin: int = 0
		var seen: Dictionary[int, bool] = {}
		for t: BuilderTriangle in builder.triangles():
			if t.call_name == CARD:
				assert_false(t.solid, "%s: a card collides with nothing" % kind)
			if t.call_name != TUBE:
				continue
			var branch: int = shape.branch_calls.find(t.call_number)
			if t.call_number == shape.trunk_call:
				assert_true(t.solid, "%s: the trunk collides" % kind)
			elif shape.root_calls.has(t.call_number):
				assert_false(t.solid, "%s: a root collides with nothing" % kind)
			elif branch >= 0:
				var wants: bool = shape.branch_radii[branch][0] >= SOLID_RADIUS
				assert_eq(t.solid, wants, "%s: branch %d, %.4f m thick where it starts" % [kind, branch, shape.branch_radii[branch][0]])
				if not seen.has(branch):
					seen[branch] = true
					thick += 1 if wants else 0
					thin += 0 if wants else 1
			else:
				assert_false(t.solid, "%s: a thorn collides with nothing" % kind)
		if kind == &"bare":
			assert_true(thick > 0 and thin > 0, "the tall bare tree has branches both sides of %s m: %d thick, %d thin" % [SOLID_RADIUS, thick, thin])
			assert_true(builder.call_count(TUBE) > shape.branch_calls[-1], "and thorns after its branches")


func test_each_far_form_is_two_cards_at_most_in_budget_and_covers_within_15_percent_of_the_full_trees_silhouette() -> void:
	# Arrange
	var wood: PlaceKitWoodKnobs = _shipped_wood()
	for row: Array in MEASURED:
		var kind: StringName = row[0]
		var params: Dictionary = {"height": row[1], "spread": row[2]}
		var full_params: Dictionary = params.duplicate()
		full_params.merge(row[3])
		var full: PlaceBuilder = _yard_builder()
		var far: PlaceBuilder = _yard_builder()
		var what: String = "%s %s m tall, %s m across" % [kind, row[1], row[2]]
		# Act
		PlacePlantSpec.plant(full, Transform3D(Basis(), AT), PlacePlantSpec.new(kind, &"measured", full_params))
		var shape: PlaceTreeParts.Shape = PlacePlantSpec.wood(far, Transform3D(Basis(), AT),
				PlacePlantSpec.new(StringName("%s.far" % kind), &"measured_far", params))
		# Assert
		assert_eq(full.check(), PackedStringArray())
		assert_eq(far.check(), PackedStringArray())
		if not assert_not_null(shape, "the far form of %s builds" % what):
			continue
		var cards: Array[Array] = _cards(far)
		assert_true(cards.size() >= 1 and cards.size() <= FAR_CARDS_MAX, "the far form of %s is %d cards" % [what, cards.size()])
		assert_eq(far.triangles().size(), cards.size() * 2, "and nothing else")
		assert_eq(far.plant_kinds(), [StringName("%s.far" % kind)] as Array[StringName])
		assert_eq(_budget_lines(far), PackedStringArray(), "the far form of %s is in budget" % what)
		var card_area: float = (cards[0][1] - cards[0][0]).cross(cards[0][2] - cards[0][0]).length()
		var far_area: float = card_area * wood.rows[kind].n(&"far_cover")
		var full_area: float = _silhouette(full.triangles(), wood.rows[kind].numbers.get(&"tile_cover", 1.0))
		var ratio: float = far_area / full_area
		assert_true(absf(ratio - 1.0) <= (PINE_WITHIN if kind == &"pine" else SILHOUETTE_WITHIN), "%s: the far form covers %.3f m2 and the full tree %.3f m2 side on, a ratio of %.3f"
				% [what, far_area, full_area, ratio])


func test_each_cover_knob_is_its_tiles_share_of_opaque_pixels() -> void:
	# Arrange
	var wood: PlaceKitWoodKnobs = _shipped_wood()
	for pair: Array in [[&"fir", &"tile"], [&"fir", &"far_tile"], [&"pine", &"tile"], [&"pine", &"far_tile"], [&"bare", &"far_tile"]]:
		var row: PlaceKitWoodKnobs.Row = wood.rows[pair[0]]
		var knob: StringName = &"tile_cover" if pair[1] == &"tile" else &"far_cover"
		# Act
		var image: Image = Image.load_from_file(ProjectSettings.globalize_path(row.path(pair[1])))
		if not assert_true(image != null and not image.is_empty(), "%s reads" % row.path(pair[1])):
			continue
		var opaque: int = 0
		for y: int in image.get_height():
			for x: int in image.get_width():
				opaque += 1 if image.get_pixel(x, y).a >= ALPHA_CUT else 0
		var cover: float = float(opaque) / float(image.get_width() * image.get_height())
		# Assert
		assert_almost_eq(row.n(knob), cover, COVER_FIT, "%s '%s' against %s" % [pair[0], knob, row.path(pair[1])])


func test_each_kind_built_twice_with_one_seed_is_the_same_bytes_and_another_name_is_not() -> void:
	for kind: StringName in EVERY:
		# Arrange
		var built: Array[PackedByteArray] = []
		# Act
		for tree_name: StringName in [&"wood_a", &"wood_a", &"wood_b"]:
			var builder: PlaceBuilder = _yard_builder()
			PlacePlantSpec.plant(builder, Transform3D(Basis(), AT), PlacePlantSpec.new(kind, tree_name, EVERY[kind]))
			var points: PackedVector3Array = PackedVector3Array()
			for t: BuilderTriangle in builder.triangles():
				points.append_array(PackedVector3Array([t.a, t.b, t.c]))
			built.append(points.to_byte_array())
		# Assert
		assert_true(built[0].size() > 0, "%s builds" % kind)
		assert_eq(built[0], built[1], "%s: one name, the same bytes" % kind)
		assert_ne(built[0], built[2], "%s: another name, other bytes" % kind)


func test_thorns_change_no_branch_and_each_adds_one_spike() -> void:
	# Arrange
	var shapes: Array[PlaceTreeParts.Shape] = []
	var tubes: PackedInt32Array = PackedInt32Array()
	# Act
	for thorns: int in [0, 12]:
		var builder: PlaceBuilder = _yard_builder()
		shapes.append(PlacePlantSpec.wood(builder, Transform3D(Basis(), AT), PlacePlantSpec.new(&"bare", &"thorny",
				{"height": 9.0, "spread": 9.0, "depth": BARE_DEPTH, "thorns": thorns})))
		tubes.append(builder.call_count(TUBE))
	# Assert
	if not assert_true(shapes[0] != null and shapes[1] != null):
		return
	assert_eq(shapes[0].branches, shapes[1].branches, "the branches are the same with thorns and without")
	assert_eq(tubes[1] - tubes[0], 12, "one spike a thorn")
	assert_eq(shapes[1].thorns, 12)


func test_bad_params_are_each_refused_by_name_and_build_nothing() -> void:
	# Arrange
	var bad: Array[Array] = [
		[&"fir", {"height": 12.0, "spread": 5.0, "tiers": 13}, "param 'tiers' is 13"],
		[&"fir", {"height": 12.0, "spread": 5.0, "tiers": 2.5}, "param 'tiers' is 2.5"],
		[&"fir", {"height": 30.0, "spread": 5.0, "tiers": 7}, "param 'height' is 30"],
		[&"pine", {"height": 12.0}, "param 'spread' is missing"],
		[&"bare", {"height": 9.0, "spread": 9.0, "depth": 6, "thorns": 0}, "param 'depth' is 6"],
		[&"bare", {"height": 9.0, "spread": 9.0, "depth": 5, "thorns": 13}, "param 'thorns' is 13"],
		[&"bare", {"height": 9.0, "spread": 9.0, "depth": 5}, "param 'thorns' is missing"],
		[&"pine.far", {"height": 12.0}, "param 'spread' is missing"],
	]
	for row: Array in bad:
		var builder: PlaceBuilder = _yard_builder()
		# Act
		var made: int = PlacePlantSpec.plant(builder, Transform3D(Basis(), AT), PlacePlantSpec.new(row[0], &"wrong_one", row[1]))
		var lines: PackedStringArray = builder.check()
		# Assert
		assert_eq(made, 0, "%s %s builds nothing" % [row[0], row[1]])
		assert_eq(builder.triangles().size(), 0)
		assert_true(lines.size() == 1 and lines[0].contains("wrong_one") and lines[0].contains(row[2]),
				"%s %s is refused by name with \"%s\": %s" % [row[0], row[1], row[2], lines])


func test_the_figures_read_and_a_pine_bare_under_two_thirds_or_a_child_as_thick_as_its_parent_is_refused_naming_it() -> void:
	# Arrange
	var top: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceKitTreeKnobs.FILE))
	var bad: Array[Array] = [["pine", "bare_share", 0.6, "pine 'bare_share' is 0.6"], ["bare", "radius_share", 1.0, "'radius_share'"],
			["fir", "far_cards", 3, "fir 'far_cards' is 3"], ["bare", "depth_min", 1, "bare 'depth_min'"],
			["fir", "tile_cover", 1.2, "fir 'tile_cover' is 1.2"]]
	# Act
	var clean: PackedStringArray = PackedStringArray()
	var shipped: PlaceKitWoodKnobs = PlaceKitWoodKnobs.from_dict(top, clean)
	# Assert
	assert_eq(clean, PackedStringArray())
	assert_not_null(shipped)
	for row: Array in bad:
		var changed: Dictionary = top.duplicate(true)
		changed[row[0]][row[1]] = row[2]
		var problems: PackedStringArray = PackedStringArray()
		assert_null(PlaceKitWoodKnobs.from_dict(changed, problems), "%s '%s' at %s is refused" % [row[0], row[1], row[2]])
		assert_true(problems.size() == 1 and problems[0].contains(row[3]), "naming it: %s" % [problems])
	var less: Dictionary = top.duplicate(true)
	less["pine"].erase("clump_width")
	less["pine"]["clump_wide"] = 0.5
	var lines: PackedStringArray = PackedStringArray()
	assert_null(PlaceKitWoodKnobs.from_dict(less, lines))
	assert_eq(lines.size(), 2, "a missing knob and an unknown one: %s" % [lines])


func test_a_fir_or_a_pine_alone_seen_from_its_own_height_away_is_within_the_overdraw_depth() -> void:
	# Arrange
	var budgets: PlaceKitBudgets = _shipped_budgets()
	var fov: float = PlaceOverdrawStep.read_fov(PlaceOverdrawStep.VIEW_OPTIONS_FILE, PackedStringArray())
	for kind: StringName in [&"fir", &"pine"]:
		for size: StringName in SIZES:
			var builder: PlaceBuilder = _yard_builder()
			var height: float = HEIGHTS[size].y
			var params: Dictionary = {"height": height, "spread": height * SPREADS[kind], "tiers": TIERS_MOST[size]}
			if kind == &"pine":
				params.erase("tiers")
			PlacePlantSpec.plant(builder, Transform3D(Basis(), Vector3(0.0, 0.0, -height)), PlacePlantSpec.new(kind, &"alone", params))
			var eye: Transform3D = Transform3D(Basis(), Vector3(0.0, budgets.eye_height(), 0.0)).looking_at(Vector3(0.0, height * 0.6, -height))
			# Act
			var depths: PackedInt32Array = PlaceOverdraw.ray_depths(eye, PlaceOverdraw.cards_of(builder.triangles()), fov,
					budgets.overdraw_rays(), _nothing_solid)
			var deepest: int = 0
			for depth: int in depths:
				deepest = maxi(deepest, depth)
			# Assert
			assert_true(deepest >= 1, "%s %s: the eye sees its cards" % [kind, size])
			assert_le(deepest, budgets.overdraw_depth_max(), "%s %s: its deepest ray crosses %d cards" % [kind, size, deepest])


# --- fixtures -------------------------------------------------------------------------------------

# Each card of `builder` as its three corners [foot left, foot right, top left] (a `card` call's
# first triangle is p0, p2, p1 and its second p0, p3, p2).
func _cards(builder: PlaceBuilder) -> Array[Array]:
	var out: Array[Array] = []
	var last_call: int = -1
	var first: BuilderTriangle = null
	for t: BuilderTriangle in builder.triangles():
		if t.call_name != CARD:
			continue
		if t.call_number != last_call:
			last_call = t.call_number
			first = t
		else:
			out.append([first.a, first.c, t.b])
	return out


# The area, square metres, `triangles` cover seen along z: a solid triangle covers a cell, a card
# covers `card_cover` of what the triangles before it left of the cell.
func _silhouette(triangles: Array[BuilderTriangle], card_cover: float) -> float:
	var low: Vector2 = Vector2(INF, INF)
	var high: Vector2 = Vector2(-INF, -INF)
	for t: BuilderTriangle in triangles:
		for p: Vector3 in [t.a, t.b, t.c]:
			low = low.min(Vector2(p.x, p.y))
			high = high.max(Vector2(p.x, p.y))
	var wide: int = ceili((high.x - low.x) / RASTER_CELL) + 1
	var tall: int = ceili((high.y - low.y) / RASTER_CELL) + 1
	var open: PackedFloat32Array = PackedFloat32Array()
	open.resize(wide * tall)
	open.fill(1.0)
	for t: BuilderTriangle in triangles:
		var keep: float = 1.0 - card_cover if t.call_name == CARD else 0.0
		var a: Vector2 = (Vector2(t.a.x, t.a.y) - low) / RASTER_CELL
		var b: Vector2 = (Vector2(t.b.x, t.b.y) - low) / RASTER_CELL
		var c: Vector2 = (Vector2(t.c.x, t.c.y) - low) / RASTER_CELL
		var area: float = (b - a).cross(c - a)
		if absf(area) < 1e-9:
			continue
		for y: int in range(maxi(floori(minf(a.y, minf(b.y, c.y))), 0), mini(ceili(maxf(a.y, maxf(b.y, c.y))), tall - 1) + 1):
			for x: int in range(maxi(floori(minf(a.x, minf(b.x, c.x))), 0), mini(ceili(maxf(a.x, maxf(b.x, c.x))), wide - 1) + 1):
				var p: Vector2 = Vector2(float(x) + 0.5, float(y) + 0.5)
				var w0: float = (b - a).cross(p - a) / area
				var w1: float = (c - b).cross(p - b) / area
				var w2: float = (a - c).cross(p - c) / area
				if w0 >= 0.0 and w1 >= 0.0 and w2 >= 0.0:
					open[y * wide + x] *= keep
	var covered: float = 0.0
	for value: float in open:
		covered += 1.0 - value
	return covered * RASTER_CELL * RASTER_CELL


func _budget_lines(builder: PlaceBuilder) -> PackedStringArray:
	return PlacePlantSpec.budget_lines(builder.triangles(), builder.plant_names(), builder.plant_kinds(), _shipped_budgets(), CELL)


func _yard_builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"yard", [YARD] as Array[AABB])
	return builder


func _shipped_budgets() -> PlaceKitBudgets:
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped budgets read")
	return budgets


func _shipped_wood() -> PlaceKitWoodKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var wood: PlaceKitWoodKnobs = PlaceKitWoodKnobs.read_file(PlaceKitTreeKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped wood figures read")
	return wood


func _nothing_solid(_from: Vector3, _to: Vector3) -> float:
	return INF
