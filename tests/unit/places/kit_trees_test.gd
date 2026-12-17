## Place pipeline story 032: the broadleaf and the birch (`PlaceTreeBroadleaf`, `PlaceTreeBirch`, their
## shared parts in `PlaceTreeParts`) built through `PlacePlantSpec.plant` at three sizes. Each is
## within its card and triangle budget; its trunk collides and its cards do not; its roots start
## inside the trunk 0.8 to 1.2 m up and end at least half buried; every card is within 1 m of a
## branch; the birch's trunk colour is paler than the broadleaf's by the table; and on a slope its
## base sits on the ground (lead rulings 1 to 5).
##
## The ground is a sloped stub: `SLOPE_X` up a metre east, `SLOPE_Z` up a metre south, `SLOPE_AT` at
## the origin. No physics server and no bake: the builder's triangles are read.
extends "res://tests/support/test_case.gd"

## The shipped budgets the story's ruling 2 names: the exact numbers are the point.
const TRIANGLES_MAX: Dictionary[StringName, int] = {&"small": 250, &"medium": 450, &"large": 700}
const CARDS_MAX: Dictionary[StringName, int] = {&"small": 12, &"medium": 24, &"large": 40}
## The story's sizes: each size's least and greatest height, metres.
const HEIGHTS: Dictionary[StringName, Vector2] = {&"small": Vector2(4.0, 7.0), &"medium": Vector2(8.0, 13.0),
		&"large": Vector2(14.0, 20.0)}
const SIZES: Array[StringName] = [&"small", &"medium", &"large"]
const KINDS: Array[StringName] = [&"broadleaf", &"birch"]
## The criteria's own figures: a root's start over the base, a card's reach to a branch, the base's
## fit to the ground, and the branch radius that collides, metres.
const ROOT_START: Vector2 = Vector2(0.8, 1.2)
const CARD_REACH: float = 1.0
const BASE_FIT: float = 0.05
const SOLID_RADIUS: float = 0.1
## The most the builder pushes a tube's ring out of round (`PlaceBuilderFixtures.knobs().tube_rough`
## is at most this), for the root-inside-the-trunk check.
const ROUGH: float = 0.12
## The sloped stub.
const SLOPE_X: float = 0.3
const SLOPE_Z: float = -0.2
const SLOPE_AT: float = 1.0
## Two banks, as rise over run east: one just over the shipped `root_slope_max`, one just under.
const BANK_STEEP: float = 1.1
const BANK_GENTLE: float = 0.9
## Where fixture trees stand, and how far over the ground their frames are left (inside the marks'
## reach of 3 m below), metres.
const AT: Vector3 = Vector3(12.0, 0.0, 9.0)
const LEFT_OVER: float = 1.0
const FAR_OVER: float = 5.0
const YARD: AABB = AABB(Vector3(-40.0, -30.0, -40.0), Vector3(120.0, 90.0, 120.0))
## A tree's spread as a share of its height, by kind, and its density, for the fixtures.
const SPREADS: Dictionary[StringName, float] = {&"broadleaf": 0.7, &"birch": 0.4}
const FULL: float = 1.0
## A small tree's triangle budget too small for any tree, for the over-budget fixture.
const TIGHT_TREES: Dictionary = {"triangles_per_tree_max": {"small": 20, "medium": 450, "large": 700}}
const PLANT_FIGURES: Dictionary = {"cards_per_plant_max": {"broadleaf": {"small": 12, "medium": 24, "large": 40}},
		"cards_per_cell_max": 2000, "overdraw_depth_max": 6, "overdraw_rays": [64, 36], "eye_height": 1.6}
const CELL: float = 64.0
const TUBE: StringName = &"tube_path"
const CARD: StringName = &"card"
const QUAD: StringName = &"quad"


# --- budgets (criterion 1) ------------------------------------------------------------------------

func test_each_kind_at_each_sizes_least_and_greatest_height_is_within_its_card_and_triangle_budget() -> void:
	# Arrange
	var budgets: PlaceKitBudgets = _shipped_budgets()
	var builder: PlaceBuilder = _yard_builder()
	var names: Array[StringName] = []
	var sized: Array[StringName] = []
	var shapes: Array[PlaceTreeParts.Shape] = []
	var at: Vector3 = Vector3.ZERO
	# Act
	for kind: StringName in KINDS:
		for size: StringName in SIZES:
			for height: float in [HEIGHTS[size].x, HEIGHTS[size].y]:
				var tree_name: StringName = StringName("%s_%s_%s" % [kind, size, height])
				at.x += 1.0
				names.append(tree_name)
				sized.append(StringName("%s.%s" % [kind, size]))
				shapes.append(PlacePlantSpec.tree(builder, Transform3D(Basis(), at), _spec(kind, tree_name, height)))
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var cards: PackedInt32Array = PlacePlantSpec.cards_per_plant(triangles, names.size())
	var made: PackedInt32Array = PlacePlantSpec.triangles_per_plant(triangles, names.size())
	var lines: PackedStringArray = PlacePlantSpec.budget_lines(triangles, builder.plant_names(), builder.plant_kinds(), budgets, CELL * 100.0)
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "every tree builds clean")
	assert_eq(builder.plant_names(), names)
	assert_eq(builder.plant_kinds(), sized, "each tree is budgeted by its kind and size")
	assert_eq(lines, PackedStringArray(), "no tree is over a budget")
	for i: int in names.size():
		var size: StringName = PlaceKitBudgets.size_of(sized[i])
		if not assert_not_null(shapes[i], "%s builds" % names[i]):
			continue
		assert_eq(shapes[i].size, size, "%s: its size follows from its height" % names[i])
		assert_eq(cards[i], CARDS_MAX[size], "%s: at full density, its size's cards" % names[i])
		assert_eq(shapes[i].cards, cards[i], "%s: the shape counts its cards" % names[i])
		assert_eq(shapes[i].triangles, made[i], "%s: the shape counts its triangles" % names[i])
		assert_le(made[i], TRIANGLES_MAX[size], "%s: %d triangles" % [names[i], made[i]])
		assert_ge(made[i], TRIANGLES_MAX[size] / 2.0, "%s: a tree, not a stick (%d triangles)" % [names[i], made[i]])
		assert_eq(budgets.plant_cards_max(sized[i]), CARDS_MAX[size], "the shipped cards for %s" % sized[i])
		assert_eq(budgets.tree_triangles_max(size), TRIANGLES_MAX[size], "the shipped triangles for %s" % size)


func test_a_tree_over_its_sizes_triangles_gives_a_line_naming_the_tree_and_both_counts() -> void:
	# Arrange
	var budgets: PlaceKitBudgets = PlaceKitBudgets.new()
	var problems: PackedStringArray = PackedStringArray()
	assert_true(budgets.set_plants(PLANT_FIGURES, problems) and budgets.set_trees(TIGHT_TREES, problems), "the tight figures read: %s" % problems)
	var builder: PlaceBuilder = _yard_builder()
	var shape: PlaceTreeParts.Shape = PlacePlantSpec.tree(builder, Transform3D(Basis(), AT), _spec(&"broadleaf", &"fat_oak", HEIGHTS[&"small"].x))
	# Act
	var lines: PackedStringArray = PlacePlantSpec.budget_lines(builder.triangles(), builder.plant_names(), builder.plant_kinds(), budgets, CELL)
	# Assert
	if not assert_not_null(shape, "the tree builds"):
		return
	if not assert_eq(lines.size(), 1, "one line, the tree's: %s" % lines):
		return
	assert_true(lines[0].contains("plant 'fat_oak' (broadleaf.small)"), "names the tree: %s" % lines[0])
	assert_true(lines[0].contains("%d triangles" % shape.triangles), "names its count: %s" % lines[0])
	assert_true(lines[0].contains("triangles_per_tree_max of 20"), "names the budget: %s" % lines[0])


func test_half_the_density_makes_half_the_cards_and_never_none() -> void:
	# Arrange
	var builder: PlaceBuilder = _yard_builder()
	var half: PlacePlantSpec = _spec(&"broadleaf", &"thin_oak", HEIGHTS[&"medium"].x)
	half.params["density"] = 0.5
	var least: PlacePlantSpec = _spec(&"birch", &"bare_birch", HEIGHTS[&"small"].x)
	least.params["density"] = 0.001
	# Act
	PlacePlantSpec.plant(builder, Transform3D(Basis(), AT), half)
	PlacePlantSpec.plant(builder, Transform3D(Basis(), AT + Vector3(20, 0, 0)), least)
	# Assert
	assert_eq(builder.check(), PackedStringArray())
	assert_eq(PlacePlantSpec.cards_per_plant(builder.triangles(), 2), PackedInt32Array([CARDS_MAX[&"medium"] / 2, 1]))


# --- collision (criterion 1, ruling 3) ---------------------------------------------------------------

func test_the_trunk_and_thick_branches_collide_and_thin_branches_roots_and_cards_do_not() -> void:
	# Arrange
	var thick_seen: int = 0
	var thin_seen: int = 0
	for kind: StringName in KINDS:
		for size: StringName in SIZES:
			var builder: PlaceBuilder = _yard_builder()
			var tree_name: StringName = StringName("%s_%s" % [kind, size])
			# Act
			var shape: PlaceTreeParts.Shape = PlacePlantSpec.tree(builder, Transform3D(Basis(), AT), _spec(kind, tree_name, HEIGHTS[size].y))
			# Assert
			if not assert_not_null(shape, "%s builds" % tree_name):
				continue
			var counts: Dictionary[String, int] = {"trunk": 0, "root": 0, "branch": 0, "card": 0}
			for t: BuilderTriangle in builder.triangles():
				if t.call_name == CARD:
					counts["card"] += 1
					assert_false(t.solid, "%s: a card collides with nothing" % tree_name)
					assert_true(t.offsets.is_empty(), "%s: a card is a fixed quad, never a sprite turned to the eye" % tree_name)
					assert_eq(t.shader, PlaceShaderTable.CUTOUT, "%s: a card is cut out" % tree_name)
				elif t.call_name == TUBE and t.call_number == shape.trunk_call:
					counts["trunk"] += 1
					assert_true(t.solid, "%s: the trunk collides" % tree_name)
				elif t.call_name == TUBE and shape.root_calls.has(t.call_number):
					counts["root"] += 1
					assert_false(t.solid, "%s: a root collides with nothing" % tree_name)
				elif t.call_name == TUBE and shape.branch_calls.has(t.call_number):
					counts["branch"] += 1
					var b: int = shape.branch_calls.find(t.call_number)
					var thick: bool = shape.branch_radii[b][0] >= SOLID_RADIUS
					assert_eq(t.solid, thick, "%s: branch %d of radius %.3f m %s" % [tree_name, b, shape.branch_radii[b][0],
							"collides" if thick else "does not collide"])
				elif t.call_name != QUAD:
					fail("%s: a triangle from '%s', none of the tree's calls" % [tree_name, t.call_label()])
			for part: String in counts:
				assert_true(counts[part] > 0, "%s has %s triangles" % [tree_name, part])
			for b: int in shape.branches.size():
				assert_eq(shape.branch_solid[b], shape.branch_radii[b][0] >= SOLID_RADIUS)
				thick_seen += 1 if shape.branch_solid[b] else 0
				thin_seen += 0 if shape.branch_solid[b] else 1
	assert_true(thick_seen > 0 and thin_seen > 0, "the fixtures hold thick branches (%d) and thin ones (%d)" % [thick_seen, thin_seen])


# --- roots (criterion 2) ----------------------------------------------------------------------------

func test_every_root_starts_inside_the_trunk_08_to_12_m_up_and_ends_at_least_half_buried_on_a_slope() -> void:
	for kind: StringName in KINDS:
		for size: StringName in SIZES:
			# Arrange
			var builder: PlaceBuilder = _yard_builder()
			var tree_name: StringName = StringName("%s_%s" % [kind, size])
			var spec: PlacePlantSpec = _spec(kind, tree_name, HEIGHTS[size].x)
			spec.ground = _slope
			# Act
			var shape: PlaceTreeParts.Shape = PlacePlantSpec.tree(builder, _over_slope(AT, LEFT_OVER), spec)
			# Assert
			if not assert_not_null(shape, "%s builds: %s" % [tree_name, builder.check()]):
				continue
			assert_true(shape.roots.size() >= 3, "%s has roots (%d)" % [tree_name, shape.roots.size()])
			for r: int in shape.roots.size():
				var line: PackedVector3Array = shape.roots[r]
				var over: float = line[0].y - shape.base.y
				assert_ge(over, ROOT_START.x, "%s root %d starts %.3f m up" % [tree_name, r, over])
				assert_le(over, ROOT_START.y, "%s root %d starts %.3f m up" % [tree_name, r, over])
				var off_axis: float = (line[0] - shape.axis_at(over)).length()
				assert_le(off_axis + shape.root_radii[r][0] * (1.0 + ROUGH), shape.radius_at(over) * (1.0 - ROUGH),
						"%s root %d starts inside the trunk" % [tree_name, r])
				var end: Vector3 = line[line.size() - 1]
				assert_le(end.y, _slope(end.x, end.z), "%s root %d ends with its middle under the ground: at least half buried" % [tree_name, r])
				assert_ge(end.y, _slope(end.x, end.z) - shape.root_radii[r][line.size() - 1], "%s root %d still breaks the ground" % [tree_name, r])
				assert_true(Vector2(end.x - shape.base.x, end.z - shape.base.z).length() > shape.radius, "%s root %d runs out past the trunk" % [tree_name, r])
				# The mesh: the root's tube is built on that line, its far cap's middle the end.
				var at_start: bool = false
				var at_end: bool = false
				for t: BuilderTriangle in builder.triangles():
					if t.call_name == TUBE and t.call_number == shape.root_calls[r]:
						for p: Vector3 in [t.a, t.b, t.c]:
							at_end = at_end or p.is_equal_approx(end)
							at_start = at_start or p.distance_to(line[0]) <= shape.root_radii[r][0] * (1.0 + ROUGH) + 1e-4
				assert_true(at_start and at_end, "%s root %d's tube runs from its start to its end" % [tree_name, r])


# --- cards (criterion 3) ----------------------------------------------------------------------------

func test_every_card_is_within_1_m_of_a_branch_and_a_tip_carries_two_crossed_at_most() -> void:
	for kind: StringName in KINDS:
		for size: StringName in SIZES:
			# Arrange
			var builder: PlaceBuilder = _yard_builder()
			var tree_name: StringName = StringName("%s_%s" % [kind, size])
			# Act
			var shape: PlaceTreeParts.Shape = PlacePlantSpec.tree(builder, Transform3D(Basis(), AT), _spec(kind, tree_name, HEIGHTS[size].y))
			if not assert_not_null(shape, "%s builds" % tree_name):
				continue
			var branch_points: PackedVector3Array = PackedVector3Array()
			var middles: PackedVector3Array = PackedVector3Array()
			var last_call: int = -1
			for t: BuilderTriangle in builder.triangles():
				if t.call_name == TUBE and shape.branch_calls.has(t.call_number):
					branch_points.append_array(PackedVector3Array([t.a, t.b, t.c]))
				elif t.call_name == CARD and t.call_number != last_call:
					last_call = t.call_number
					middles.append((t.a + t.b) * 0.5)
			# Assert
			assert_eq(middles.size(), CARDS_MAX[size], "%s: its cards" % tree_name)
			var per_tip: Dictionary[int, int] = {}
			for middle: Vector3 in middles:
				var nearest: float = INF
				for p: Vector3 in branch_points:
					nearest = minf(nearest, p.distance_to(middle))
				assert_le(nearest, CARD_REACH, "%s: a card's middle at %s is %.3f m from the nearest branch" % [tree_name, middle, nearest])
				var tip: int = -1
				for b: int in shape.branches.size():
					if tip < 0 or shape.branches[b][2].distance_to(middle) < shape.branches[tip][2].distance_to(middle):
						tip = b
				per_tip[tip] = per_tip.get(tip, 0) + 1
			for tip: int in per_tip:
				assert_le(per_tip[tip], 2, "%s: branch %d's tip carries %d cards" % [tree_name, tip, per_tip[tip]])


func test_the_birch_trunk_is_paler_than_the_broadleafs_by_the_table_and_a_table_that_is_not_is_refused() -> void:
	# Arrange
	var knobs: PlaceKitTreeKnobs = _shipped_knobs()
	var top: Dictionary = _shipped_top()
	var swapped: Dictionary = top.duplicate(true)
	swapped["kinds"]["birch"]["trunk_colour"] = top["kinds"]["broadleaf"]["trunk_colour"]
	var problems: PackedStringArray = PackedStringArray()
	var builder: PlaceBuilder = _yard_builder()
	# Act
	var gap: float = PlaceKitTreeKnobs.luminance(knobs.kinds[&"birch"].trunk_colour) - PlaceKitTreeKnobs.luminance(knobs.kinds[&"broadleaf"].trunk_colour)
	var refused: PlaceKitTreeKnobs = PlaceKitTreeKnobs.from_dict(swapped, problems)
	var oak: PlaceTreeParts.Shape = PlacePlantSpec.tree(builder, Transform3D(Basis(), AT), _spec(&"broadleaf", &"oak", HEIGHTS[&"medium"].x))
	var birch: PlaceTreeParts.Shape = PlacePlantSpec.tree(builder, Transform3D(Basis(), AT + Vector3(20, 0, 0)), _spec(&"birch", &"birch", HEIGHTS[&"medium"].x))
	# Assert
	assert_ge(gap, knobs.paler_by, "the birch's trunk colour is paler by the table's paler_by")
	assert_true(knobs.paler_by > 0.0)
	assert_null(refused, "a birch no paler than a broadleaf is refused")
	assert_eq(problems.size(), 1, "one line: %s" % problems)
	assert_true(problems[0].contains("'trunk_colour'") and problems[0].contains("paler_by"), "names the field: %s" % problems[0])
	if not assert_true(oak != null and birch != null, "both build: %s" % builder.check()):
		return
	var marks: Array[int] = [0, 0]
	for t: BuilderTriangle in builder.triangles():
		var kind: StringName = KINDS[t.plant]
		if t.call_name == TUBE:
			assert_eq(t.tile, knobs.kinds[kind].trunk_tile, "a %s's wood carries its row's trunk tile" % kind)
		elif t.call_name == CARD:
			assert_eq(t.tile, knobs.leaf_tile, "a card carries the leaf tile")
		elif t.call_name == QUAD:
			marks[t.plant] += 1
			assert_eq(t.tile, knobs.mark_tile, "a mark carries the mark tile")
			assert_false(t.solid, "a mark collides with nothing")
	assert_ne(knobs.kinds[&"birch"].trunk_tile, knobs.kinds[&"broadleaf"].trunk_tile, "the two trunks are told apart by tile")
	assert_eq(marks, [0, int(knobs.sizes[&"medium"].marks) * 2] as Array[int], "the birch alone carries marks, two triangles each")
	assert_eq(builder.current_tile(), "", "the tile current before the trees is current after")


# --- on the ground (criterion 4, ruling 4) -------------------------------------------------------------

func test_on_a_slope_the_base_sits_on_the_ground_and_the_trunk_starts_under_it_all_round() -> void:
	for kind: StringName in KINDS:
		for size: StringName in SIZES:
			# Arrange
			var builder: PlaceBuilder = _yard_builder()
			var tree_name: StringName = StringName("%s_%s" % [kind, size])
			var spec: PlacePlantSpec = _spec(kind, tree_name, HEIGHTS[size].y)
			spec.ground = _slope
			# Act
			var shape: PlaceTreeParts.Shape = PlacePlantSpec.tree(builder, _over_slope(AT, LEFT_OVER), spec)
			# Assert
			if not assert_not_null(shape, "%s builds: %s" % [tree_name, builder.check()]):
				continue
			assert_almost_eq(shape.base.y, _slope(AT.x, AT.z), BASE_FIT, "%s: its base is on the ground" % tree_name)
			assert_eq(Vector2(shape.base.x, shape.base.z), Vector2(AT.x, AT.z), "%s: snapping moves it up and down only" % tree_name)
			var lowest: float = INF
			var foot: Array[Vector3] = []
			for t: BuilderTriangle in builder.triangles():
				if t.call_name == TUBE and t.call_number == shape.trunk_call:
					for p: Vector3 in [t.a, t.b, t.c]:
						lowest = minf(lowest, p.y)
			for t: BuilderTriangle in builder.triangles():
				if t.call_name == TUBE and t.call_number == shape.trunk_call:
					for p: Vector3 in [t.a, t.b, t.c]:
						if p.y < shape.base.y - shape.radius * SLOPE_X and not foot.has(p):
							foot.append(p)
			assert_true(foot.size() >= 3, "%s: the trunk's first ring (%d corners) lies under its base" % [tree_name, foot.size()])
			for p: Vector3 in foot:
				assert_true(p.y < _slope(p.x, p.z), "%s: the trunk's foot at %s is under the ground there (%.3f): no gap" % [tree_name, p, _slope(p.x, p.z)])
			assert_true(lowest < shape.base.y, "%s: the trunk starts under its base" % tree_name)


func test_a_tree_with_no_ground_in_the_marks_reach_is_refused_by_name_and_builds_nothing() -> void:
	# Arrange
	var builder: PlaceBuilder = _yard_builder()
	var spec: PlacePlantSpec = _spec(&"birch", &"lost_birch", HEIGHTS[&"small"].x)
	spec.ground = _slope
	# Act
	var made: int = PlacePlantSpec.plant(builder, _over_slope(AT, FAR_OVER), spec)
	# Assert
	assert_eq(made, 0)
	assert_eq(builder.triangles().size(), 0, "nothing is built")
	assert_eq(builder.check().size(), 1, "one line: %s" % builder.check())
	assert_true(builder.check()[0].contains("plant 'lost_birch'") and builder.check()[0].contains("no ground within"), "names the plant: %s" % builder.check())


func test_a_tree_on_a_bank_steeper_than_its_roots_can_follow_is_refused_by_name_and_one_just_under_builds() -> void:
	# Arrange
	var knobs: PlaceKitTreeKnobs = _shipped_knobs()
	var steep: PlaceBuilder = _yard_builder()
	var gentle: PlaceBuilder = _yard_builder()
	var on_steep: PlacePlantSpec = _spec(&"birch", &"bank_birch", HEIGHTS[&"medium"].x)
	on_steep.ground = _steep_bank
	var on_gentle: PlacePlantSpec = _spec(&"birch", &"bank_birch", HEIGHTS[&"medium"].x)
	on_gentle.ground = _gentle_bank
	# Act
	var refused: int = PlacePlantSpec.plant(steep, Transform3D(Basis(), Vector3(AT.x, _steep_bank(AT.x, AT.z), AT.z)), on_steep)
	var made: int = PlacePlantSpec.plant(gentle, Transform3D(Basis(), Vector3(AT.x, _gentle_bank(AT.x, AT.z), AT.z)), on_gentle)
	# Assert
	assert_true(BANK_GENTLE < knobs.root_slope_max and knobs.root_slope_max < BANK_STEEP,
			"the banks straddle root_slope_max %s" % knobs.root_slope_max)
	assert_eq(refused, 0, "the tree on the steep bank makes nothing")
	assert_eq(steep.triangles().size(), 0, "nothing is built")
	if assert_eq(steep.check().size(), 1, "one line: %s" % steep.check()):
		assert_true(steep.check()[0].contains("plant 'bank_birch' (birch)") and steep.check()[0].contains("over root_slope_max %s" % knobs.root_slope_max)
				and steep.check()[0].contains("the ground at the end of root"), "names the plant, the root and the knob: %s" % steep.check())
	assert_true(made > 0, "the tree on the gentler bank builds")
	assert_eq(gentle.check(), PackedStringArray(), "with no line")


# --- the contract (rulings 1 and 2) --------------------------------------------------------------------

func test_one_name_builds_the_same_tree_twice_and_another_name_builds_another() -> void:
	# Arrange
	var twice: Array[PackedByteArray] = []
	# Act
	for tree_name: StringName in [&"oak_a", &"oak_a", &"oak_b"]:
		var builder: PlaceBuilder = _yard_builder()
		PlacePlantSpec.plant(builder, Transform3D(Basis(), AT), _spec(&"broadleaf", tree_name, HEIGHTS[&"large"].x))
		var points: PackedVector3Array = PackedVector3Array()
		for t: BuilderTriangle in builder.triangles():
			points.append_array(PackedVector3Array([t.a, t.b, t.c]))
		twice.append(points.to_byte_array())
	# Assert
	assert_true(twice[0].size() > 0)
	assert_eq(twice[0], twice[1], "one name, the same vertices")
	assert_ne(twice[0], twice[2], "another name, other vertices")


func test_a_height_outside_the_sizes_a_density_over_1_and_a_missing_spread_are_each_refused_by_name() -> void:
	# Arrange
	var bad: Dictionary[String, Dictionary] = {
		"height": {"height": 30.0, "spread": 5.0, "density": 1.0},
		"density": {"height": 10.0, "spread": 5.0, "density": 1.5},
		"spread": {"height": 10.0, "density": 1.0},
	}
	for field: String in bad:
		var builder: PlaceBuilder = _yard_builder()
		# Act
		var made: int = PlacePlantSpec.plant(builder, Transform3D(Basis(), AT), PlacePlantSpec.new(&"broadleaf", &"odd_oak", bad[field]))
		# Assert
		assert_eq(made, 0, "a bad %s builds nothing" % field)
		assert_eq(builder.triangles().size(), 0)
		assert_eq(builder.check().size(), 1, "one line for a bad %s: %s" % [field, builder.check()])
		assert_true(builder.check()[0].contains("plant 'odd_oak'") and builder.check()[0].contains("'%s'" % field),
				"names the plant and the param: %s" % builder.check())


func test_the_figures_file_reads_and_each_figure_outside_the_storys_bounds_is_refused_naming_it() -> void:
	# Arrange
	var top: Dictionary = _shipped_top()
	var bad: Dictionary[String, Variant] = {"root_start_min": 0.5, "root_start_max": 1.5, "root_buried_share": 0.4,
			"card_reach": 1.5, "card_jitter": 1.0, "cards_per_cluster": 3, "trunk_sides": 2, "sink": 0}
	# Act and assert
	var knobs: PlaceKitTreeKnobs = _shipped_knobs()
	assert_almost_eq(knobs.card_reach, CARD_REACH, 1e-6, "the 1 m reach")
	assert_almost_eq(knobs.solid_radius_min, SOLID_RADIUS, 1e-6, "the 0.1 m radius that collides")
	for size: StringName in SIZES:
		assert_eq(Vector2(knobs.sizes[size].height_min, knobs.sizes[size].height_max), HEIGHTS[size], "the %s heights" % size)
		assert_eq(knobs.size_for(HEIGHTS[size].x), size)
		assert_eq(knobs.size_for(HEIGHTS[size].y), size)
	assert_eq(knobs.size_for(HEIGHTS[&"small"].x - 0.1), &"", "under the smallest is no size")
	assert_eq(knobs.size_for(HEIGHTS[&"large"].y + 0.1), &"", "over the largest is no size")
	for field: String in bad:
		var changed: Dictionary = top.duplicate(true)
		changed["tree"][field] = bad[field]
		var problems: PackedStringArray = PackedStringArray()
		assert_null(PlaceKitTreeKnobs.from_dict(changed, problems), "%s = %s is refused" % [field, bad[field]])
		assert_true(problems.size() >= 1 and problems[0].contains("'%s'" % field), "names %s: %s" % [field, problems])
	var extra: Dictionary = top.duplicate(true)
	extra["tree"]["bark"] = 1.0
	(extra["kinds"] as Dictionary).erase("birch")
	var lines: PackedStringArray = PackedStringArray()
	assert_null(PlaceKitTreeKnobs.from_dict(extra, lines))
	assert_eq(lines.size(), 2, "an unknown knob and a missing kind: %s" % lines)


func test_a_tree_alone_seen_from_its_own_height_away_is_within_the_overdraw_depth() -> void:
	# Arrange
	var budgets: PlaceKitBudgets = _shipped_budgets()
	var fov: float = PlaceOverdrawStep.read_fov(PlaceOverdrawStep.VIEW_OPTIONS_FILE, PackedStringArray())
	for kind: StringName in KINDS:
		for size: StringName in SIZES:
			var builder: PlaceBuilder = _yard_builder()
			var height: float = HEIGHTS[size].y
			PlacePlantSpec.plant(builder, Transform3D(Basis(), Vector3(0.0, 0.0, -height)), _spec(kind, StringName("%s_%s" % [kind, size]), height))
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

func _spec(kind: StringName, tree_name: StringName, height: float) -> PlacePlantSpec:
	return PlacePlantSpec.new(kind, tree_name, {"height": height, "spread": height * SPREADS[kind], "density": FULL})


func _slope(x: float, z: float) -> float:
	return SLOPE_AT + SLOPE_X * x + SLOPE_Z * z


func _steep_bank(x: float, _z: float) -> float:
	return SLOPE_AT + BANK_STEEP * x


func _gentle_bank(x: float, _z: float) -> float:
	return SLOPE_AT + BANK_GENTLE * x


# A frame at `at`'s x and z, `over` metres above the slope there.
func _over_slope(at: Vector3, over: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(at.x, _slope(at.x, at.z) + over, at.z))


func _yard_builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"yard", [YARD] as Array[AABB])
	return builder


func _shipped_budgets() -> PlaceKitBudgets:
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped budgets read")
	return budgets


func _shipped_knobs() -> PlaceKitTreeKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitTreeKnobs = PlaceKitTreeKnobs.read_file(PlaceKitTreeKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped tree figures read")
	return knobs


func _shipped_top() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(PlaceKitTreeKnobs.FILE))


func _nothing_solid(_from: Vector3, _to: Vector3) -> float:
	return INF
