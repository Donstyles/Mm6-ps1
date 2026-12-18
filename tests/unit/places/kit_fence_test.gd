## Place pipeline story 035: the kit's post-and-rail fence (`PlaceFence`) and headstone
## (`PlaceHeadstone`). Over uneven ground every post stands on the ground within 0.02 m and the
## rails join the post tops' sides within 0.05 m; a broken fence has gaps of 1.0 m or more, none
## over 4 m, one in every 12 m of line, and a whole fence has none; a headstone leans at most 12
## degrees, its base lies 0.15 m under the ground, it is within its budget, and one seed builds one
## stone (lead rulings 1 to 5).
##
## The fixture is one 64 m cell laid with the builder's own `terrain`: a ridge north to south
## across its middle, level ground either side. No physics server and no bake: the builder's
## triangles are read.
extends "res://tests/support/test_case.gd"

## The story's own figures: the exact numbers are the point.
const GROUND_WITHIN: float = 0.02
const JOIN_WITHIN: float = 0.05
const POST_SPACING: float = 2.4
const POST_LEAN_MAX: float = 4.0
const POST_SINK: float = 0.3
const GAP_MIN: float = 1.0
const GAP_MAX: float = 4.0
const GAP_EVERY: float = 12.0
const STONE_LEAN_MAX: float = 12.0
const STONE_SINK: float = 0.15
## The scale-giver table, as the lead confirmed it (ruling 1).
const SCALE: Dictionary[StringName, float] = {&"door_width": 1.2, &"door_height": 2.3, &"stair_riser": 0.18,
		&"stair_tread": 0.32, &"fence_height": 1.1, &"cart_length": 3.0, &"well_ring_width": 1.4}
## The budgets as they ship: triangles a post, a rail, a headstone; and what each piece makes.
const POST_BUDGET: int = 10
const RAIL_BUDGET: int = 12
const STONE_BUDGET: int = 24
const POST_TRIANGLES: int = 10
const RAIL_TRIANGLES: int = 12
const STONE_TRIANGLES: Dictionary[StringName, int] = {&"slab": 22, &"cross": 22, &"block": 18}
## A cross's bar: the triangles of it that collide with nothing.
const CROSS_BAR_TRIANGLES: int = 12
## The figures of the shipped knobs the measures need, metres.
const POST_WIDTH: float = 0.12
const RAIL_HEIGHT: float = 0.09
const RAIL_THICK: float = 0.04
const TIMBER: String = "res://assets/art/world/tiles/weathered_timber.png"
const STONE: String = "res://assets/art/world/tiles/ground_stone.png"
## The fixture: one 64 m cell, meshed a metre in from its border, a ridge along x = 32.
const SEED: int = 35
const AREA: Rect2 = Rect2(1.0, 1.0, 62.0, 62.0)
const CELL: float = 64.0
const RIDGE_X: float = 32.0
const RIDGE_WIDTH: float = 24.0
const RIDGE_HEIGHT: float = 4.0
## A fence over the ridge: 36 m west to east, then 9.6 m turned north-east down its far flank.
const OVER: Array[Vector3] = [Vector3(14.0, 0.0, 20.0), Vector3(50.0, 0.0, 20.0), Vector3(56.788, 0.0, 13.212)]
const OVER_POSTS: int = 20
## The least the ridge fence's feet differ in height for the ground to be uneven, metres.
const UNEVEN: float = 1.0
## Level lines, 48 m north to south, one a fence name; and the shares they are broken by.
const LEVEL_X: float = 4.0
const LEVEL_FROM: float = 6.0
const LEVEL_LENGTH: float = 48.0
const LEVEL_NAMES: Array[StringName] = [&"a", &"b", &"c", &"d", &"e", &"f", &"g", &"h"]
const BROKEN: float = 0.5
const BARELY: float = 0.05
## A line of points 1.5 m apart, so two spans together are under 4 m and a post may go.
const SHORT_SPAN: float = 1.5
const SHORT_SPANS: int = 16
## The step the 12 m window is moved by, metres.
const WINDOW_STEP: float = 0.1
## Where the headstones stand: the ridge's flank and the level ground.
const STONE_FEET: Array[Vector2] = [Vector2(26.0, 40.0), Vector2(8.0, 40.0)]
const STONE_NAMES: Array[StringName] = [&"s0", &"s1", &"s2", &"s3", &"s4", &"s5"]
const FIT: float = 1e-4


func test_shipped_tables_read_and_the_scale_givers_are_the_confirmed_figures() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var scale: PlaceScaleGivers = PlaceScaleGivers.read_file(PlaceScaleGivers.FILE, problems)
	var props: PlaceKitPropKnobs = PlaceKitPropKnobs.read_file(PlaceKitPropKnobs.FILE, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	# Assert
	assert_eq(problems, PackedStringArray(), "the shipped files read clean")
	if not assert_true(scale != null and props != null and budgets != null, "each table reads"):
		return
	for field: StringName in SCALE:
		assert_almost_eq(float(scale.get(field)), SCALE[field], FIT, "scale-giver %s" % field)
	assert_almost_eq(props.fence().n(&"post_spacing"), POST_SPACING, FIT, "posts stand every 2.4 m")
	assert_almost_eq(props.fence().n(&"post_lean_max"), POST_LEAN_MAX, FIT, "a post leans at most 4 degrees")
	assert_almost_eq(props.fence().n(&"post_sink"), POST_SINK, FIT, "a post is sunk 0.3 m")
	assert_almost_eq(props.fence().n(&"gap_min"), GAP_MIN, FIT, "a gap is 1.0 m or more")
	assert_almost_eq(props.fence().n(&"gap_max"), GAP_MAX, FIT, "no gap is over 4 m")
	assert_almost_eq(props.fence().n(&"gap_every"), GAP_EVERY, FIT, "a gap in every 12 m")
	assert_almost_eq(props.headstone().n(&"lean_max"), STONE_LEAN_MAX, FIT, "a headstone leans at most 12 degrees")
	assert_almost_eq(props.headstone().n(&"sink"), STONE_SINK, FIT, "a headstone is sunk 0.15 m")
	assert_eq(budgets.limit(&"fence_post", 1.0), POST_BUDGET, "a post's budget")
	assert_eq(budgets.limit(&"fence_rail", 1.0), RAIL_BUDGET, "a rail's budget")
	assert_eq(budgets.limit(&"headstone", 1.0), STONE_BUDGET, "a headstone's budget")


func test_a_table_with_a_bad_field_is_refused_naming_it() -> void:
	# Arrange
	var scale_rows: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceScaleGivers.FILE))
	var prop_rows: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceKitPropKnobs.FILE))
	(scale_rows["fence"] as Dictionary).erase("height")
	(prop_rows["fence"] as Dictionary)["gap_max"] = 0.5
	(prop_rows["headstone"] as Dictionary)["lean_max"] = 50.0
	var scale_lines: PackedStringArray = PackedStringArray()
	var prop_lines: PackedStringArray = PackedStringArray()
	# Act
	var scale: PlaceScaleGivers = PlaceScaleGivers.from_dict(scale_rows, scale_lines)
	var props: PlaceKitPropKnobs = PlaceKitPropKnobs.from_dict(prop_rows, prop_lines)
	# Assert
	assert_null(scale, "a table with no fence height is refused")
	assert_true(scale_lines.size() == 1 and scale_lines[0].contains("fence 'height'"), "naming the field: %s" % [scale_lines])
	assert_null(props, "knobs whose rules fail are refused")
	assert_true("\n".join(prop_lines).contains("'gap_min' is over 'gap_max'"), "naming the gap rule: %s" % [prop_lines])
	assert_true("\n".join(prop_lines).contains("headstone 'lean_max' is 50"), "naming the lean: %s" % [prop_lines])


func test_fence_over_uneven_ground_stands_every_post_on_the_ground_within_two_centimetres() -> void:
	# Arrange
	var builder: PlaceBuilder = _ground()
	var ground: PlaceCoverGround = PlaceCoverGround.new(builder.triangles())
	var before: int = builder.triangles().size()
	# Act
	var laid: PlaceFence.Laid = _fences().fence(builder, &"over", PackedVector3Array(OVER), 0.0)
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "the fence builds clean and in budget")
	if not assert_true(laid != null and laid.feet.size() == OVER_POSTS, "a post every 2.4 m and at each point of the line: %d"
			% (laid.feet.size() if laid != null else -1)):
		return
	var lowest: float = INF
	var highest: float = -INF
	var leans: float = 0.0
	var all: Array[BuilderTriangle] = builder.triangles()
	for i: int in laid.feet.size():
		var foot: Vector3 = laid.feet[i]
		var spot: PlaceCoverGround.Spot = ground.spot(foot.x, foot.z)
		assert_true(spot.found and absf(foot.y - spot.y) <= GROUND_WITHIN, "post %d stands on the ground: %.4f against %.4f"
				% [i, foot.y, spot.y])
		lowest = minf(lowest, foot.y)
		highest = maxf(highest, foot.y)
		if i > 0:
			assert_almost_eq(laid.along[i] - laid.along[i - 1], POST_SPACING, 1e-3, "post %d is 2.4 m on" % i)
		var lean: float = rad_to_deg(acos(clampf(laid.axes[i].y, -1.0, 1.0)))
		assert_le(lean, POST_LEAN_MAX + FIT, "post %d leans at most 4 degrees" % i)
		leans = maxf(leans, lean)
		assert_almost_eq(laid.tops[i].distance_to(foot), SCALE[&"fence_height"], FIT, "post %d is the scale-giver's height" % i)
		# The post's own faces, as built: ten triangles from the fence's first, in the posts' order.
		var base_y: float = INF
		var top_y: float = -INF
		for n: int in POST_TRIANGLES:
			var t: BuilderTriangle = all[before + i * POST_TRIANGLES + n]
			assert_true(t.solid and t.tile == TIMBER and t.ground_kind == &"wood", "post %d is solid timber" % i)
			for p: Vector3 in [t.a, t.b, t.c]:
				base_y = minf(base_y, p.y)
				top_y = maxf(top_y, p.y)
				var off: Vector3 = p - foot
				var radial: float = (off - laid.axes[i] * off.dot(laid.axes[i])).length()
				assert_le(radial, POST_WIDTH * 0.5 * sqrt(2.0) + FIT, "post %d's faces lie about its axis" % i)
		assert_almost_eq(base_y, foot.y - POST_SINK, 0.01, "post %d is sunk 0.3 m" % i)
		assert_almost_eq(top_y, laid.tops[i].y, 0.01, "post %d's faces end at its top" % i)
	assert_true(highest - lowest >= UNEVEN, "the ground under the fence is uneven: %.2f m" % (highest - lowest))
	assert_true(leans > 0.5, "some post leans: the most is %.2f degrees" % leans)


func test_fence_rails_join_the_post_tops_sides_within_five_centimetres_and_collide() -> void:
	# Arrange
	var builder: PlaceBuilder = _ground()
	var fences: PlaceFence = _fences()
	var before: int = builder.triangles().size()
	# Act
	var laid: PlaceFence.Laid = fences.fence(builder, &"over", PackedVector3Array(OVER), 0.0)
	# Assert
	if not assert_true(laid != null and laid.rails.size() == (OVER_POSTS - 1) * 2, "two rails a span"):
		return
	for rail: PlaceFence.Rail in laid.rails:
		assert_false(rail.hanging, "a whole fence hangs no rail")
		var ends: Array = [[rail.from_post, rail.a], [rail.to_post, rail.b]]
		for end: Array in ends:
			var post: int = end[0]
			var off: Vector3 = (end[1] as Vector3) - laid.feet[post]
			var up: float = off.dot(laid.axes[post])
			var radial: float = (off - laid.axes[post] * up).length()
			var from_face: float = radial - fences.half_width(laid, post, up) - RAIL_THICK * 0.5
			assert_true(from_face >= -FIT and from_face <= JOIN_WITHIN, "span %d's rail lies against post %d's side: %.4f m off it"
					% [rail.span, post, from_face])
			if rail.level == PlaceFence.UPPER:
				var under_top: float = SCALE[&"fence_height"] - up - RAIL_HEIGHT * 0.5
				assert_true(under_top >= -FIT and under_top <= JOIN_WITHIN, "span %d's upper rail joins post %d's top: %.4f m under it"
						% [rail.span, post, under_top])
			else:
				assert_true(up > 0.2 and up < SCALE[&"fence_height"] * 0.6, "span %d's lower rail is low on post %d: %.3f" % [rail.span, post, up])
	var made: int = builder.triangles().size() - before
	assert_eq(made, OVER_POSTS * POST_TRIANGLES + laid.rails.size() * RAIL_TRIANGLES, "the fence's triangles: posts and rails")
	assert_eq(laid.triangles, made, "the fence counts what it made")
	assert_true(laid.post_triangles <= POST_BUDGET and laid.rail_triangles <= RAIL_BUDGET, "a post and a rail are within budget: %d, %d"
			% [laid.post_triangles, laid.rail_triangles])
	for n: int in made:
		assert_true(builder.triangles()[before + n].solid, "a whole fence collides, every face")
	assert_eq(laid.gaps.size(), 0, "a whole fence has no gap")
	assert_false(laid.open.has(1), "a whole fence has no open span")
	assert_false(laid.standing.has(0), "a whole fence has every post")


func test_fence_over_its_budget_fails_the_check_naming_the_post() -> void:
	# Arrange
	var builder: PlaceBuilder = _ground()
	var rows: Dictionary = {}
	for kind: StringName in PlaceKitBudgets.KINDS:
		rows[String(kind)] = {"triangles": 1000, "per": "piece"}
	rows["fence_post"] = {"triangles": POST_TRIANGLES - 1, "per": "piece"}
	var tight: PlaceKitBudgets = PlaceKitBudgets.from_dict(rows, PackedStringArray())
	# Act
	PlaceFence.new(_props(), _scale(), tight).fence(builder, &"tight", PackedVector3Array([Vector3(4, 0, 4), Vector3(4, 0, 8.8)]), 0.0)
	# Assert
	var lines: PackedStringArray = builder.check()
	assert_true(lines.size() == 3 and lines[0].contains("kit fence_post 'tight/post_0': 10 triangles, over its budget of 9"),
			"each post over its budget is named: %s" % [lines])


func test_broken_fence_has_gaps_of_a_metre_or_more_none_over_four_and_one_in_every_twelve_metres() -> void:
	# Arrange
	var builder: PlaceBuilder = _ground()
	var fences: PlaceFence = _fences()
	var ground: PlaceCoverGround = PlaceCoverGround.new(builder.triangles())
	var hung: int = 0
	var gaps: int = 0
	for share: float in [BROKEN, BARELY, 1.0]:
		for n: int in LEVEL_NAMES.size():
			var x: float = LEVEL_X + 2.0 * float(n)
			var fence_name: StringName = StringName("%s_%s" % [LEVEL_NAMES[n], share])
			var before: int = builder.triangles().size()
			# Act
			var laid: PlaceFence.Laid = fences.fence(builder, fence_name, PackedVector3Array([Vector3(x, 0, LEVEL_FROM),
					Vector3(x, 0, LEVEL_FROM + LEVEL_LENGTH)]), share)
			# Assert
			if not assert_true(laid != null and laid.gaps.size() > 0, "%s: a broken fence has a gap" % fence_name):
				continue
			gaps += laid.gaps.size()
			for g: int in laid.gaps.size():
				assert_ge(laid.gap_widths[g], GAP_MIN, "%s: gap %d is a metre wide or more" % [fence_name, g])
				assert_le(laid.gap_widths[g], GAP_MAX, "%s: gap %d is not over 4 m" % [fence_name, g])
			var first: float = laid.along[laid.standing.find(1)]
			var last: float = laid.along[laid.standing.rfind(1)]
			var at: float = first
			while at + GAP_EVERY <= last + FIT:
				var open: float = 0.0
				for gap: Vector2 in laid.gaps:
					open += maxf(minf(gap.y, at + GAP_EVERY) - maxf(gap.x, at), 0.0)
				if not assert_ge(open, GAP_MIN, "%s: the 12 m from %.1f m hold a metre of gap" % [fence_name, at]):
					break
				at += WINDOW_STEP
			# No face that collides stands in a gap; a hanging rail collides with nothing.
			for k: int in range(before, builder.triangles().size()):
				var t: BuilderTriangle = builder.triangles()[k]
				for gap: Vector2 in laid.gaps:
					var inside: bool = false
					for p: Vector3 in [t.a, t.b, t.c]:
						inside = inside or (p.z - LEVEL_FROM > gap.x + POST_WIDTH * 2.0 and p.z - LEVEL_FROM < gap.y - POST_WIDTH * 2.0)
					assert_false(inside and t.solid, "%s: a face that collides stands in the gap from %.1f m" % [fence_name, gap.x])
			for rail: PlaceFence.Rail in laid.rails:
				assert_eq(laid.open[rail.span] == 1, rail.hanging, "%s: span %d's rail is whole in a whole span, hanging in an open one"
						% [fence_name, rail.span])
				if rail.hanging:
					hung += 1
					assert_almost_eq(rail.b.y, ground.spot(rail.b.x, rail.b.z).y + RAIL_HEIGHT * 0.5, GROUND_WITHIN,
							"%s: span %d's hanging rail rests on the ground" % [fence_name, rail.span])
			if is_equal_approx(share, 1.0):
				assert_false(laid.open.has(0), "%s: wholly broken, every span is open" % fence_name)
	assert_true(hung > 0, "some rail hangs by one end: %d" % hung)
	assert_true(gaps > LEVEL_NAMES.size() * 3, "the fences have gaps: %d" % gaps)
	assert_eq(builder.check(), PackedStringArray(), "the broken fences build clean and in budget")


func test_broken_fence_of_short_spans_takes_posts_out_and_leaves_no_gap_over_four_metres() -> void:
	# Arrange
	var builder: PlaceBuilder = _ground()
	var line: PackedVector3Array = PackedVector3Array()
	for n: int in SHORT_SPANS + 1:
		line.append(Vector3(LEVEL_X, 0, LEVEL_FROM + SHORT_SPAN * float(n)))
	var gone: int = 0
	for fence_name: StringName in LEVEL_NAMES:
		# Act
		var laid: PlaceFence.Laid = _fences().fence(builder, fence_name, line, 1.0)
		# Assert
		if not assert_true(laid != null and laid.feet.size() == SHORT_SPANS + 1, "%s: a post at every point" % fence_name):
			continue
		gone += laid.standing.count(0)
		for g: int in laid.gaps.size():
			assert_le(laid.gap_widths[g], GAP_MAX, "%s: gap %d is not over 4 m with posts out" % [fence_name, g])
			assert_ge(laid.gap_widths[g], GAP_MIN, "%s: gap %d is a metre or more" % [fence_name, g])
	assert_true(gone > 0, "posts between open spans are taken out: %d" % gone)


func test_fence_built_twice_with_one_seed_is_identical_and_its_leans_hold_whole_or_broken() -> void:
	# Arrange
	var builder: PlaceBuilder = _ground()
	var line: PackedVector3Array = PackedVector3Array(OVER)
	var start: int = builder.triangles().size()
	# Act
	var once: PlaceFence.Laid = _fences().fence(builder, &"twin", line, BROKEN)
	var middle: int = builder.triangles().size()
	var twice: PlaceFence.Laid = _fences().fence(builder, &"twin", line, BROKEN)
	var whole: PlaceFence.Laid = _fences().fence(builder, &"twin", line, 0.0)
	var other: PlaceFence.Laid = _fences().fence(builder, &"other", line, BROKEN)
	# Assert
	assert_eq(_corners(builder, middle, middle + (middle - start)), _corners(builder, start, middle), "one seed, one fence")
	assert_eq(once.open, twice.open, "the same spans are open")
	assert_eq(whole.axes, once.axes, "a fence's leans are the same whole or broken")
	assert_ne(other.axes, once.axes, "another name leans its own way")
	assert_true(_fences().fence(builder, &"bad", line, 1.5) == null and "\n".join(builder.check()).contains("kit fence 'bad': broken is 1.5"),
			"a broken share outside 0 to 1 is refused by name")
	assert_true(_fences().fence(builder, &"off", PackedVector3Array([Vector3(60, 0, 60), Vector3(70, 0, 60)]), 0.0) == null
			and "\n".join(builder.check()).contains("kit fence 'off': no ground under its post"), "a post off the ground is refused by name")


func test_headstone_leans_at_most_twelve_degrees_sinks_fifteen_centimetres_and_is_within_budget() -> void:
	# Arrange
	var builder: PlaceBuilder = _ground()
	var ground: PlaceCoverGround = PlaceCoverGround.new(builder.triangles())
	var stones: PlaceHeadstone = PlaceHeadstone.new(_props(), _budgets())
	var most_lean: float = 0.0
	var tile_before: String = builder.current_tile()
	for style: StringName in PlaceHeadstone.STYLES:
		for at: Vector2 in STONE_FEET:
			for stone_name: StringName in STONE_NAMES:
				var foot: Vector3 = Vector3(at.x, ground.spot(at.x, at.y).y, at.y)
				var before: int = builder.triangles().size()
				# Act
				var made: int = stones.build(builder, Transform3D(Basis.IDENTITY, foot), {"style": style}, PlaceKitPiece.Detail.NEAR, stone_name)
				# Assert
				var what: String = "%s '%s' at %s" % [style, stone_name, at]
				assert_le(stones.last_lean(), STONE_LEAN_MAX + FIT, "%s leans at most 12 degrees" % what)
				most_lean = maxf(most_lean, stones.last_lean())
				assert_almost_eq(stones.last_base().y, foot.y - STONE_SINK, FIT, "%s: its base lies 0.15 m under the ground" % what)
				assert_almost_eq(Vector2(stones.last_base().x - foot.x, stones.last_base().z - foot.z).length(), 0.0, STONE_SINK * 0.25,
						"%s: its base lies under its foot" % what)
				assert_eq(made, STONE_TRIANGLES[style], "%s: its triangles" % what)
				assert_le(made, STONE_BUDGET, "%s is within the budget" % what)
				assert_eq(builder.triangles().size() - before, made, "%s counts what it made" % what)
				var low: float = INF
				var high: float = -INF
				var loose: int = 0
				for k: int in range(before, builder.triangles().size()):
					var t: BuilderTriangle = builder.triangles()[k]
					assert_true(t.tile == STONE and t.ground_kind == &"stone", "%s is stone" % what)
					loose += 0 if t.solid else 1
					for p: Vector3 in [t.a, t.b, t.c]:
						low = minf(low, (p - foot).dot(stones.last_axis()))
						high = maxf(high, (p - foot).dot(stones.last_axis()))
				assert_almost_eq(low, -STONE_SINK / stones.last_axis().y, FIT, "%s: its faces start at its base" % what)
				assert_almost_eq(high, stones.last_height(), FIT, "%s: its faces end at its height" % what)
				assert_eq(loose, CROSS_BAR_TRIANGLES if style == PlaceHeadstone.CROSS else 0, "%s collides as its one main piece" % what)
	assert_true(most_lean > STONE_LEAN_MAX * 0.5, "some stone leans well over: the most is %.2f degrees" % most_lean)
	assert_eq(builder.check(), PackedStringArray(), "the stones build clean and in budget")
	assert_eq(builder.current_tile(), tile_before, "the tile current before a stone is current after it")


func test_headstone_built_twice_with_one_seed_is_identical_and_an_unknown_style_is_refused() -> void:
	# Arrange
	var builder: PlaceBuilder = _ground()
	var stones: PlaceHeadstone = PlaceHeadstone.new(_props(), _budgets())
	var frame: Transform3D = Transform3D(Basis.IDENTITY, Vector3(8.0, 0.0, 40.0))
	for style: StringName in PlaceHeadstone.STYLES:
		var start: int = builder.triangles().size()
		# Act
		stones.build(builder, frame, {"style": style}, PlaceKitPiece.Detail.NEAR, &"twin")
		var middle: int = builder.triangles().size()
		stones.build(builder, frame, {"style": style}, PlaceKitPiece.Detail.NEAR, &"twin")
		var end: int = builder.triangles().size()
		stones.build(builder, frame, {"style": style}, PlaceKitPiece.Detail.NEAR, &"other")
		# Assert
		assert_eq(_corners(builder, middle, end), _corners(builder, start, middle), "%s: one seed, one stone" % style)
		assert_ne(_corners(builder, end, builder.triangles().size()), _corners(builder, start, middle), "%s: another name leans its own way" % style)
	assert_eq(builder.check(), PackedStringArray(), "the stones build clean")
	# Act
	var made: int = stones.build(builder, frame, {"style": "obelisk"}, PlaceKitPiece.Detail.NEAR, &"odd")
	# Assert
	assert_eq(made, 0, "an unknown style builds nothing")
	assert_true("\n".join(builder.check()).contains("kit headstone 'odd': style 'obelisk'"), "and is refused by name: %s" % [builder.check()])


# --- helpers ----------------------------------------------------------------------------------

# Every corner of the builder's triangles from `from` to `to`, in order.
func _corners(builder: PlaceBuilder, from: int, to: int) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for k: int in range(from, to):
		var t: BuilderTriangle = builder.triangles()[k]
		out.append_array([t.a, t.b, t.c])
	return out


func _fences() -> PlaceFence:
	return PlaceFence.new(_props(), _scale(), _budgets())


func _props() -> PlaceKitPropKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var props: PlaceKitPropKnobs = PlaceKitPropKnobs.read_file(PlaceKitPropKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped prop knobs read")
	return props


func _scale() -> PlaceScaleGivers:
	var problems: PackedStringArray = PackedStringArray()
	var scale: PlaceScaleGivers = PlaceScaleGivers.read_file(PlaceScaleGivers.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped scale-givers read")
	return scale


func _budgets() -> PlaceKitBudgets:
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped budgets read")
	return budgets


# One cell of level ground with a ridge north to south across its middle.
func _ground() -> PlaceBuilder:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)
	var seeds: Callable = func(seed_name: StringName) -> int: return StableHash.stream_seed(SEED, seed_name)
	var ridge: PlaceTerrainShape = PlaceTerrainShape.from_settings(&"hill", PackedVector3Array([Vector3(RIDGE_X, 0, -10),
			Vector3(RIDGE_X, 0, 74)]), {"shape": "ridge", "width": RIDGE_WIDTH, "height": RIDGE_HEIGHT, "falloff": 1.0}, knobs, seeds, problems)
	assert_eq(problems, PackedStringArray(), "the fixture's ridge builds clean")
	var field: PlaceHeightField = PlaceHeightField.new([ridge] as Array[PlaceTerrainShape], knobs, 0.0, seeds)
	var builder: PlaceBuilder = PlaceBuilder.new(SEED, Color(0, 0, 0, 0), PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	builder.room(&"outside", [AABB(Vector3(-4, -20, -4), Vector3(72, 60, 72))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.terrain(&"spatial_env_baked", &"ground", field, AREA, _budgets(), CELL, [] as Array[PackedVector2Array], 135.0)
	assert_eq(builder.check(), PackedStringArray(), "the fixture's ground builds clean")
	return builder
