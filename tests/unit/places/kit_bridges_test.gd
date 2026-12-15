## Place pipeline story 045 criteria 1 and 2 and lead ruling 1: the stone bridge on piers
## (`PlaceKitStoneBridge`) spans 120 m at 50 m in arch spans each within 3,000 triangles, every
## pier's foot meeting the handed-in ground (lead ruling 2) and the deck at most `bridge_grade_max`
## steep; the rope bridge (`PlaceKitRopeBridge`) of 40 m with a 3 m sag hangs 3 m at its middle,
## its plank gaps at most 0.1 m and its deck at least 1.2 m wide; the shipped knobs and budgets read
## clean with the story's figures, and each piece refuses what it cannot lay.
extends "res://tests/support/test_case.gd"

## The criteria's figures.
const SPAN_BUDGET: int = 3000
const GRADE_MOST: float = 8.0
const FOOT_TOLERANCE: float = 0.05
const ROPE_LENGTH: float = 40.0
const ROPE_SAG: float = 3.0
const SAG_SHARE: float = 0.05
const PLANK_GAP_MOST: float = 0.1
const DECK_WIDTH_LEAST: float = 1.2
## The gorge: 120 m between its rims, 50 m deep, its floor leaning across the bridge.
const GORGE_LENGTH: float = 120.0
const GORGE_HEIGHT: float = 50.0
const FLOOR_LEAN: float = 0.1
## The place seed every bridge is laid with.
const PLACE_SEED: int = 7
## The rope bridge's near end.
const ROPE_FROM: Vector3 = Vector3(0.0, 20.0, 0.0)


func test_the_shipped_bridge_knobs_and_budgets_read_clean_with_the_story_figures() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var knobs: PlaceKitBridgeKnobs = PlaceKitBridgeKnobs.read_file(PlaceKitBridgeKnobs.FILE, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	# Assert
	assert_eq(problems.size(), 0, "read clean: %s" % [problems])
	if knobs == null or budgets == null:
		return
	assert_eq(knobs.bridge_grade_max, GRADE_MOST, "a deck at most 8 degrees steep")
	assert_le(knobs.plank_gap_max, PLANK_GAP_MOST, "plank gaps at most 0.1 m")
	assert_ge(knobs.rope_width_min, DECK_WIDTH_LEAST, "a rope deck at least 1.2 m wide")
	assert_eq(budgets.triangles_per(&"bridge_arch_span"), float(SPAN_BUDGET), "3,000 triangles an arch span")
	assert_eq(budgets.per(&"bridge_arch_span"), &"span", "budgeted by the span")


func test_a_bad_bridge_row_is_refused_naming_the_field() -> void:
	# Arrange
	var row: Dictionary = _row()
	row["plank_gap"] = 0.12
	row["rope_width"] = 1.0
	row.erase("pier_sink")
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var knobs: PlaceKitBridgeKnobs = PlaceKitBridgeKnobs.from_dict(row, problems)
	# Assert
	assert_null(knobs, "refused")
	assert_true(_has(problems, "'pier_sink' is missing"), "names the missing field: %s" % [problems])
	row["pier_sink"] = 0.5
	problems.clear()
	PlaceKitBridgeKnobs.from_dict(row, problems)
	assert_true(_has(problems, "'plank_gap' 0.120 is over 'plank_gap_max'"), "names the gap: %s" % [problems])
	assert_true(_has(problems, "'rope_width' 1.00 is under 'rope_width_min'"), "names the width: %s" % [problems])


func test_a_120_m_span_at_50_m_has_arch_spans_each_within_3000_triangles() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	var bridge: PlaceKitStoneBridge = _stone()
	# Act
	var made: int = bridge.build(builder, Transform3D.IDENTITY, _gorge_params(), PlaceKitPiece.Detail.NEAR,
			&"kit/gorge_bridge")
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "built clean")
	var counts: PackedInt32Array = bridge.span_counts()
	assert_true(counts.size() >= 2, "set-up: several spans: %s" % [counts])
	var summed: int = 0
	for i: int in counts.size():
		assert_le(counts[i], SPAN_BUDGET, "span %d: %d triangles" % [i, counts[i]])
		summed += counts[i]
	assert_eq(summed, made, "every triangle is in a span")
	assert_eq(builder.triangles().size(), made, "the spans are what was laid")


func test_every_pier_foot_is_on_the_ground_within_0_05_m() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	var bridge: PlaceKitStoneBridge = _stone()
	# Act
	bridge.build(builder, Transform3D.IDENTITY, _gorge_params(), PlaceKitPiece.Detail.NEAR, &"kit/gorge_bridge")
	# Assert
	var knobs: PlaceKitBridgeKnobs = _knobs()
	assert_true(bridge.piers().size() >= 3, "set-up: piers stand in the gorge: %d" % bridge.piers().size())
	for i: int in bridge.piers().size():
		var corners: PackedVector3Array = bridge.piers()[i]
		var lowest_drawn: float = _lowest_in(builder.triangles(), corners)
		var lowest_ground: float = INF
		for corner: Vector3 in corners:
			var ground: float = _gorge(corner.x, corner.z)
			lowest_ground = minf(lowest_ground, ground)
			assert_true(lowest_drawn < ground, "pier %d's foot is under the ground at each corner (%.3f under %.3f)"
					% [i, lowest_drawn, ground])
		assert_almost_eq(lowest_ground - lowest_drawn, knobs.pier_sink, FOOT_TOLERANCE,
				"pier %d's foot is sunk its depth under the lowest ground at its corners" % i)
		assert_true(lowest_ground < bridge.spring(), "pier %d stands up to the springing" % i)


func test_the_deck_is_at_most_8_degrees_steep_and_a_steeper_one_is_refused() -> void:
	# Arrange
	var params: Dictionary = _gorge_params()
	var lift: float = GORGE_LENGTH * tan(deg_to_rad(GRADE_MOST - 0.1))
	params["to"] = Vector3(GORGE_LENGTH, GORGE_HEIGHT + lift, 0.0)
	var steep: Dictionary = _gorge_params()
	steep["to"] = Vector3(GORGE_LENGTH, GORGE_HEIGHT + GORGE_LENGTH * tan(deg_to_rad(GRADE_MOST + 0.1)), 0.0)
	var held: PlaceBuilder = _builder()
	var refused: PlaceBuilder = _builder()
	var level: PlaceKitStoneBridge = _stone()
	# Act
	level.build(held, Transform3D.IDENTITY, _gorge_params(), PlaceKitPiece.Detail.NEAR, &"kit/level")
	var level_grade: float = level.grade_deg()
	var graded: PlaceKitStoneBridge = _stone()
	graded.build(held, Transform3D.IDENTITY, params, PlaceKitPiece.Detail.NEAR, &"kit/graded")
	var made: int = _stone().build(refused, Transform3D.IDENTITY, steep, PlaceKitPiece.Detail.NEAR, &"kit/steep")
	# Assert
	assert_le(level_grade, GRADE_MOST, "the gorge deck's grade")
	assert_le(graded.grade_deg(), GRADE_MOST, "a deck just under 8 degrees is laid")
	assert_eq(held.check(), PackedStringArray(), "both built clean")
	assert_eq(made, 0, "a steeper deck lays nothing")
	assert_true(_has(refused.check(), "degrees steep, over 8.00"), "and is refused: %s" % [refused.check()])


func test_a_rope_bridge_of_40_m_sags_3_m_at_its_middle() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	var bridge: PlaceKitRopeBridge = _rope()
	# Act
	bridge.build(builder, Transform3D.IDENTITY, _rope_params(), PlaceKitPiece.Detail.NEAR, &"kit/rope")
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "built clean")
	var tops: PackedVector3Array = bridge.plank_tops()
	var planks: int = tops.size() / 2
	assert_true(planks % 2 == 1, "set-up: an odd number of planks, one at the middle: %d" % planks)
	var middle: int = planks / 2
	var mid_top: Vector3 = (tops[2 * middle] + tops[2 * middle + 1]) * 0.5
	assert_almost_eq(mid_top.x, ROPE_LENGTH * 0.5, 0.01, "set-up: the middle plank is at the middle")
	var drop: float = ROPE_FROM.y - mid_top.y
	assert_almost_eq(drop, ROPE_SAG, ROPE_SAG * SAG_SHARE, "mid-deck hangs 3 m under the ends: %.4f m" % drop)
	assert_almost_eq(tops[0].y, ROPE_FROM.y, 0.01, "the deck starts at its end")


func test_a_rope_bridges_plank_gaps_are_at_most_0_1_m_and_its_deck_at_least_1_2_m_wide() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	var bridge: PlaceKitRopeBridge = _rope()
	# Act
	bridge.build(builder, Transform3D.IDENTITY, _rope_params(), PlaceKitPiece.Detail.NEAR, &"kit/rope")
	# Assert
	var tops: PackedVector3Array = bridge.plank_tops()
	var widest: float = 0.0
	for i: int in range(1, tops.size() / 2):
		widest = maxf(widest, tops[2 * i - 1].distance_to(tops[2 * i]))
	assert_true(tops.size() > 100, "set-up: planks laid: %d" % (tops.size() / 2))
	assert_le(widest, PLANK_GAP_MOST, "the widest plank gap: %.4f m" % widest)
	var lo: float = INF
	var hi: float = -INF
	var plank: Vector3 = (tops[tops.size() / 2 + 1] + tops[tops.size() / 2 + 2]) * 0.5
	for t: BuilderTriangle in builder.triangles():
		for p: Vector3 in [t.a, t.b, t.c]:
			if absf(p.x - plank.x) < 0.15 and p.y <= plank.y + 0.001 and p.y >= plank.y - 0.2:
				lo = minf(lo, p.z)
				hi = maxf(hi, p.z)
	assert_ge(bridge.width(), DECK_WIDTH_LEAST, "the deck's width")
	assert_ge(hi - lo, DECK_WIDTH_LEAST, "the drawn planks at the middle are at least 1.2 m across")
	var narrow: PlaceBuilder = _builder()
	var params: Dictionary = _rope_params()
	params["width"] = 1.1
	assert_eq(_rope().build(narrow, Transform3D.IDENTITY, params, PlaceKitPiece.Detail.NEAR, &"kit/narrow"), 0,
			"a narrower deck lays nothing")
	assert_true(_has(narrow.check(), "1.10 m wide, under 1.20 m"), "and is refused: %s" % [narrow.check()])


func test_each_bridge_is_held_to_its_budget() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	var rope: PlaceKitRopeBridge = _rope()
	# Act
	var made: int = rope.build(builder, Transform3D.IDENTITY, _rope_params(), PlaceKitPiece.Detail.NEAR, &"kit/rope")
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "within its budget")
	assert_le(made, _budgets().limit(&"rope_bridge", ROPE_LENGTH / PlaceKitRopeBridge.UNIT), "rope bridge triangles")
	var tight: PlaceKitBudgets = PlaceKitBudgets.from_dict(_budget_rows(&"bridge_arch_span", 100.0), PackedStringArray())
	var over: PlaceBuilder = _builder()
	PlaceKitStoneBridge.new(_knobs(), _arch_knobs(), tight).build(over, Transform3D.IDENTITY, _gorge_params(),
			PlaceKitPiece.Detail.NEAR, &"kit/tight")
	assert_true(_has(over.check(), "span 1:"), "a span over its budget is named: %s" % [over.check()])


# --- helpers -------------------------------------------------------------------------------------

# The gorge's floor: 50 m down at its middle, rising to its rims at x 0 and 120, leaning across.
func _gorge(x: float, z: float) -> float:
	var off: float = clampf(absf(x - GORGE_LENGTH * 0.5) / (GORGE_LENGTH * 0.5), 0.0, 1.0)
	return GORGE_HEIGHT * off * off + FLOOR_LEAN * z


func _gorge_params() -> Dictionary:
	return {"from": Vector3(0.0, GORGE_HEIGHT, 0.0), "to": Vector3(GORGE_LENGTH, GORGE_HEIGHT, 0.0),
			"ground": _gorge}


func _rope_params() -> Dictionary:
	return {"from": ROPE_FROM, "to": Vector3(ROPE_LENGTH, ROPE_FROM.y, 0.0), "sag": ROPE_SAG}


# The lowest drawn vertex standing inside the plan of `corners` (a pier's footprint).
func _lowest_in(triangles: Array[BuilderTriangle], corners: PackedVector3Array) -> float:
	var lo: Vector2 = Vector2(INF, INF)
	var hi: Vector2 = Vector2(-INF, -INF)
	for c: Vector3 in corners:
		lo = Vector2(minf(lo.x, c.x), minf(lo.y, c.z))
		hi = Vector2(maxf(hi.x, c.x), maxf(hi.y, c.z))
	var lowest: float = INF
	for t: BuilderTriangle in triangles:
		for p: Vector3 in [t.a, t.b, t.c]:
			if p.x >= lo.x - 0.01 and p.x <= hi.x + 0.01 and p.z >= lo.y - 0.01 and p.z <= hi.y + 0.01:
				lowest = minf(lowest, p.y)
	return lowest


func _has(lines: PackedStringArray, part: String) -> bool:
	for line: String in lines:
		if line.contains(part):
			return true
	return false


func _row() -> Dictionary:
	var row: Dictionary = {}
	var knobs: PlaceKitBridgeKnobs = _knobs()
	for field: StringName in PlaceKitBridgeKnobs.fields():
		row[String(field)] = knobs.get(field)
	return row


func _budget_rows(kind: StringName, triangles: float) -> Dictionary:
	var rows: Dictionary = {}
	var budgets: PlaceKitBudgets = _budgets()
	for k: StringName in PlaceKitBudgets.KINDS:
		rows[String(k)] = {"triangles": triangles if k == kind else budgets.triangles_per(k), "per": String(budgets.per(k))}
	return rows


func _stone() -> PlaceKitStoneBridge:
	return PlaceKitStoneBridge.new(_knobs(), _arch_knobs(), _budgets())


func _rope() -> PlaceKitRopeBridge:
	return PlaceKitRopeBridge.new(_knobs(), _budgets())


func _knobs() -> PlaceKitBridgeKnobs:
	return PlaceKitBridgeKnobs.read_file(PlaceKitBridgeKnobs.FILE, PackedStringArray())


func _arch_knobs() -> PlaceKitArchKnobs:
	return PlaceKitArchKnobs.read_file(PlaceKitArchKnobs.FILE, &"kept", PackedStringArray())


func _budgets() -> PlaceKitBudgets:
	return PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, PackedStringArray())


func _builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(PLACE_SEED)
	builder.room(&"gorge", [AABB(Vector3(-40, -20, -40), Vector3(220, 120, 80))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	return builder
