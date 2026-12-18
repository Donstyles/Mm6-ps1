## Place pipeline story 040 (lead rulings 1 to 5 and 7; acceptance criteria 1 to 3): the composition
## checks a place script asks for. A straight road at a landmark leads the eye; a road turning away
## is named by its stretch; a hill between hides the landmark and is named; a far layer darker than
## a nearer one is named with it; a tree on the line from an overlook is named by its plant's name,
## whether its trunk or a card's box stops the ray; each `require_` form fails the bake where the
## plain form warns; an asking that names what the place lacks fails in either form.
extends "res://tests/support/test_case.gd"

## The story's own figures: the exact numbers are the point.
const LEAD_ANGLE: float = 35.0
const LEAD_SAMPLE_METRES: float = 4.0
const LEAD_EYE_HEIGHT: float = 1.6
const LEAD_SHARE: float = 0.7
const SEED: int = 40
const STREET: StringName = &"street"
const BAKED: StringName = &"spatial_env_baked"
## The fixture: flat ground with its top at 0, and a spire 30 m high 200 m east, its outline one
## upright triangle.
const GROUND_LOW: Vector3 = Vector3(-10.0, -1.0, -80.0)
const GROUND_HIGH: Vector3 = Vector3(220.0, 0.0, 20.0)
const SPIRE: StringName = &"spire"
const SPIRE_FORM: StringName = &"spire_form"
const SPIRE_CORNERS: PackedVector3Array = [Vector3(200.0, 0.0, -3.0), Vector3(200.0, 0.0, 3.0), Vector3(200.0, 30.0, 0.0)]
## A road 100 m straight at the spire (26 samples), and one that turns south after 40 m and runs
## 60 m more (10 samples toward the spire, then 16 across it).
const STRAIGHT: StringName = &"high_road"
const STRAIGHT_LINE: PackedVector3Array = [Vector3(0.0, 0.0, 0.0), Vector3(100.0, 0.0, 0.0)]
const TURNING: StringName = &"lane"
const TURNING_LINE: PackedVector3Array = [Vector3(0.0, 0.0, 0.0), Vector3(40.0, 0.0, 0.0), Vector3(40.0, 0.0, -60.0)]
## A hill 40 m high across the straight road's sight, 120 m east: the second `box` call.
const HILL_LOW: Vector3 = Vector3(120.0, 0.0, -15.0)
const HILL_HIGH: Vector3 = Vector3(130.0, 40.0, 15.0)
const HILL_LABEL: String = "box #2"
## An overlook at the origin, and a tree 50 m east where the ray to the spire's top is 8.7 m up:
## its trunk a box across the ray, or a card 4 m wide, which collides with nothing.
const VIEW: StringName = &"west_view"
const TREE: StringName = &"oak_1"
const TREE_KIND: StringName = &"tree_broadleaf"
const TRUNK_LOW: Vector3 = Vector3(49.5, 0.0, -0.5)
const TRUNK_HIGH: Vector3 = Vector3(50.5, 12.0, 0.5)
const CARD_BASE: Vector3 = Vector3(50.0, 6.0, 0.0)
const CARD_RIGHT: Vector3 = Vector3(0.0, 0.0, 2.0)
const CARD_UP: Vector3 = Vector3(0.0, 6.0, 0.0)
## Far layers from an eye at the origin, and air that darkens with distance: bright near, black far.
const LAYERS: Array[Array] = [[&"near", &"ridge", 130.0, 20.0], [&"mid", &"mesa", 310.0, 72.0], [&"far", &"peaks", 620.0, 170.0]]
const DARK_REACH: float = 100.0
const DARK_SPAN: Vector2 = Vector2(100.0, 400.0)
const FOG_PRESET: String = "brown_fog"


func test_the_shipped_knobs_are_the_rulings_figures() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: Dictionary = PlaceKitComposition.read_knobs(PlaceKitComposition.FILE, problems)
	assert_eq(problems, PackedStringArray())
	assert_eq(knobs.get("lead_angle"), LEAD_ANGLE)
	assert_eq(knobs.get("lead_sample_metres"), LEAD_SAMPLE_METRES)
	assert_eq(knobs.get("lead_eye_height"), LEAD_EYE_HEIGHT)
	assert_eq(knobs.get("lead_share"), LEAD_SHARE)
	assert_eq(PlaceKitComposition.read_knobs("res://tools/place/data/no_such_knobs.json", problems), {})
	assert_eq(problems.size(), 1, "a missing file is one fault")


func test_a_straight_road_at_a_landmark_leads_the_eye() -> void:
	var builder: PlaceBuilder = _place()
	builder.road_line(STRAIGHT, STRAIGHT_LINE)
	builder.lead_path(STRAIGHT, SPIRE)
	var warnings: PackedStringArray = PackedStringArray()
	var notes: PackedStringArray = PackedStringArray()
	assert_eq(_check(builder, [], warnings, notes), PackedStringArray())
	assert_eq(warnings, PackedStringArray())
	assert_eq(notes, PackedStringArray(["lead_path: road 'high_road' leads the eye to landmark 'spire' at 26 of 26 samples, a share"
			+ " of 1.00 (lead_share asks 0.70), walked from (0.0, 0.0)"]))


func test_a_road_is_walked_toward_the_landmark_whichever_way_its_line_was_drawn() -> void:
	var drawn_back: PackedVector3Array = STRAIGHT_LINE.duplicate()
	drawn_back.reverse()
	assert_eq(PlaceKitComposition.walked_toward(drawn_back, SPIRE_CORNERS[2]), STRAIGHT_LINE, "the end nearer the landmark is last")
	assert_eq(PlaceKitComposition.walked_toward(STRAIGHT_LINE, SPIRE_CORNERS[2]), STRAIGHT_LINE)
	var builder: PlaceBuilder = _place()
	builder.road_line(STRAIGHT, drawn_back)
	builder.lead_path(STRAIGHT, SPIRE)
	var notes: PackedStringArray = PackedStringArray()
	assert_eq(_check(builder, [], PackedStringArray(), notes), PackedStringArray())
	assert_eq(notes.size(), 1)
	assert_true(notes[0].contains("at 26 of 26 samples"), notes[0] if notes.size() == 1 else "no note")


func test_a_road_turning_away_is_named_by_its_stretch() -> void:
	var builder: PlaceBuilder = _place()
	builder.road_line(TURNING, TURNING_LINE)
	builder.lead_path(TURNING, SPIRE)
	var warnings: PackedStringArray = PackedStringArray()
	var notes: PackedStringArray = PackedStringArray()
	assert_eq(_check(builder, [], warnings, notes), PackedStringArray(), "the plain form does not fail the bake")
	assert_eq(notes, PackedStringArray())
	assert_eq(warnings, PackedStringArray(["lead_path: road 'lane' leads the eye to landmark 'spire' at 10 of 26 samples, a share"
			+ " of 0.38 (lead_share asks 0.70), walked from (0.0, 0.0); its longest stretch that does not runs from 40.0 m to"
			+ " 100.0 m along it (16 samples: 16 turned more than 35 degrees from the landmark, 0 with it hidden)"]))


func test_a_hill_between_hides_the_landmark_and_is_named() -> void:
	var builder: PlaceBuilder = _place()
	builder.box(BAKED, HILL_LOW, HILL_HIGH, true, 0.0)
	builder.road_line(STRAIGHT, STRAIGHT_LINE)
	builder.lead_path(STRAIGHT, SPIRE)
	var warnings: PackedStringArray = PackedStringArray()
	assert_eq(_check(builder, [], warnings, PackedStringArray()), PackedStringArray())
	assert_eq(warnings, PackedStringArray(["lead_path: road 'high_road' leads the eye to landmark 'spire' at 0 of 26 samples, a share"
			+ " of 0.00 (lead_share asks 0.70), walked from (0.0, 0.0); its longest stretch that does not runs from 0.0 m to"
			+ " 100.0 m along it (26 samples: 0 turned more than 35 degrees from the landmark, 26 with it hidden, first by '%s')"
			% HILL_LABEL]))


func test_the_longest_run_of_samples_that_do_not_count_is_the_one_named() -> void:
	var found: PlaceKitComposition.Lead = PlaceKitComposition.Lead.new()
	for miss: int in [1, 0, 2, 2, 1, 0, 1, 1]:
		found.misses.append(miss)
	assert_eq(found.longest_run(), Vector2i(2, 4), "three in a row, before the two at the end")
	assert_eq(found.counted(), 2)
	assert_almost_eq(found.share(), 0.25, 1e-9)
	found.misses.fill(PlaceKitComposition.Miss.NONE)
	assert_eq(found.longest_run(), Vector2i(-1, -1), "every sample counts")


func test_a_far_layer_darker_than_a_nearer_one_is_named_with_it() -> void:
	var builder: PlaceBuilder = _place()
	var names: Array[StringName] = []
	for row: Array in LAYERS:
		builder.far_layer(row[0], row[1], row[2], row[3], {"from": Vector3.ZERO, "toward": Vector3.RIGHT})
		names.append(row[0])
	builder.paler_layers(names)
	# In the shipped fog each layer is paler than the nearer one.
	var warnings: PackedStringArray = PackedStringArray()
	var notes: PackedStringArray = PackedStringArray()
	assert_eq(_check(builder, [], warnings, notes, _fog()), PackedStringArray())
	assert_eq(warnings, PackedStringArray())
	assert_eq(notes.size(), 1)
	assert_true(notes.size() == 1 and notes[0].begins_with("paler_layers: each of 3 far layers is paler than the nearer one"
			+ " (mean haze luminance in 255, nearest first: 'near' "), ", ".join(notes))
	# In air that darkens with distance the two farther layers are each darker than the nearer.
	warnings = PackedStringArray()
	notes = PackedStringArray()
	assert_eq(_check(builder, [], warnings, notes, _dark_air()), PackedStringArray())
	assert_eq(notes, PackedStringArray())
	assert_eq(warnings.size(), 2, ", ".join(warnings))
	if warnings.size() == 2:
		assert_true(warnings[0].begins_with("paler_layers: far layer 'mid' (310 m) is not paler than the nearer layer 'near' (130 m):"
				+ " its mean haze luminance is "), warnings[0])
		assert_true(warnings[1].begins_with("paler_layers: far layer 'far' (620 m) is not paler than the nearer layer 'mid' (310 m):"
				+ " its mean haze luminance is "), warnings[1])
	# The sum itself: equal is not paler, and the figures are the far layer's own.
	var problems: PackedStringArray = PackedStringArray()
	var knobs: Dictionary = PlaceKitFarLayer.read_knobs(PlaceKitFarLayer.FILE, problems)
	var twin_a: PlaceKitFarLayer = PlaceKitFarLayer.build(&"a", &"ridge", 130.0, 20.0, Vector3.ZERO, Vector3.RIGHT, SEED, knobs, problems)
	var twin_b: PlaceKitFarLayer = PlaceKitFarLayer.build(&"b", &"ridge", 130.0, 20.0, Vector3.ZERO, Vector3.RIGHT, SEED, knobs, problems)
	assert_eq(problems, PackedStringArray())
	var figures: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = PlaceKitComposition.paler_lines([twin_a, twin_b] as Array[PlaceKitFarLayer],
			PlaceKitFarLayer.tone_of(knobs), _fog(), float(knobs["haze_end"]), figures)
	assert_eq(lines.size(), 1, "a layer as pale as the nearer one is not paler")
	assert_eq(figures, PackedStringArray(["'a' %.2f" % twin_a.mean_luminance(PlaceKitFarLayer.tone_of(knobs), _fog(),
			float(knobs["haze_end"])), "'b' %.2f" % twin_b.mean_luminance(PlaceKitFarLayer.tone_of(knobs), _fog(), float(knobs["haze_end"]))]))


func test_a_tree_on_the_line_from_an_overlook_is_named_by_its_plants_name() -> void:
	var marks: Array[PlaceLayout.MarkRow] = [_mark(VIEW, Vector3.ZERO)]
	# Nothing between: the overlook is clear, its eye 1.6 m over the ground.
	var open: PlaceBuilder = _place()
	open.clear_overlook(VIEW, SPIRE)
	var warnings: PackedStringArray = PackedStringArray()
	var notes: PackedStringArray = PackedStringArray()
	assert_eq(_check(open, marks, warnings, notes), PackedStringArray())
	assert_eq(warnings, PackedStringArray())
	assert_eq(notes.size(), 1)
	assert_true(notes.size() == 1 and notes[0].begins_with("clear_overlook: overlook 'west_view' has landmark 'spire' in clear sight"
			+ " from its eye at (0.0, 1.6, 0.0), its top "), ", ".join(notes))
	# A trunk across the ray: its triangles are the plant's.
	var trunk: PlaceBuilder = _place()
	assert_true(trunk.plant(TREE, TREE_KIND))
	trunk.box(BAKED, TRUNK_LOW, TRUNK_HIGH, true, 0.0)
	trunk.end_plant()
	trunk.clear_overlook(VIEW, SPIRE)
	warnings = PackedStringArray()
	assert_eq(_check(trunk, marks, warnings, PackedStringArray()), PackedStringArray())
	assert_eq(warnings.size(), 1)
	assert_true(warnings.size() == 1 and warnings[0].begins_with("clear_overlook: overlook 'west_view': its sight of landmark 'spire'"
			+ " is blocked by 'oak_1' 50.0 m from its eye, at (49.5, "), ", ".join(warnings))
	# A card, which is no collision: its box blocks, so foliage counts.
	var leaves: PlaceBuilder = _place()
	assert_true(leaves.plant(TREE, TREE_KIND))
	assert_eq(leaves.card(PlaceShaderTable.CUTOUT, CARD_BASE, CARD_RIGHT, CARD_UP), 2)
	leaves.end_plant()
	leaves.clear_overlook(VIEW, SPIRE)
	warnings = PackedStringArray()
	assert_eq(_check(leaves, marks, warnings, PackedStringArray()), PackedStringArray())
	assert_eq(warnings.size(), 1)
	assert_true(warnings.size() == 1 and warnings[0].begins_with("clear_overlook: overlook 'west_view': its sight of landmark 'spire'"
			+ " is blocked by 'oak_1' "), ", ".join(warnings))


func test_each_require_form_fails_the_bake_where_the_plain_form_warns() -> void:
	var marks: Array[PlaceLayout.MarkRow] = [_mark(VIEW, Vector3.ZERO)]
	for require: bool in [false, true]:
		var builder: PlaceBuilder = _place()
		builder.box(BAKED, HILL_LOW, HILL_HIGH, true, 0.0)
		builder.road_line(TURNING, TURNING_LINE)
		var names: Array[StringName] = []
		for row: Array in LAYERS:
			builder.far_layer(row[0], row[1], row[2], row[3], {"from": Vector3.ZERO, "toward": Vector3.RIGHT})
			names.append(row[0])
		if require:
			builder.require_lead_path(TURNING, SPIRE)
			builder.require_paler_layers(names)
			builder.require_clear_overlook(VIEW, SPIRE)
		else:
			builder.lead_path(TURNING, SPIRE)
			builder.paler_layers(names)
			builder.clear_overlook(VIEW, SPIRE)
		assert_eq(builder.check(), PackedStringArray(), "asking is never refused")
		assert_eq(builder.compositions().size(), 3)
		assert_eq(builder.compositions()[0], {"check": PlaceBuilder.LEAD_PATH, "require": require,
				"names": [TURNING, SPIRE] as Array[StringName]})
		var warnings: PackedStringArray = PackedStringArray()
		var notes: PackedStringArray = PackedStringArray()
		var problems: PackedStringArray = _check(builder, marks, warnings, notes, _dark_air())
		var told: PackedStringArray = problems if require else warnings
		var quiet: PackedStringArray = warnings if require else problems
		var head: String = "require_" if require else ""
		assert_eq(quiet, PackedStringArray(), "require %s" % require)
		assert_eq(notes, PackedStringArray(), "nothing holds")
		if not assert_eq(told.size(), 4, "the road, two layers and the overlook; require %s: %s" % [require, ", ".join(told)]):
			continue
		assert_true(told[0].begins_with(head + "lead_path: road 'lane' leads the eye to landmark 'spire' at "), told[0])
		assert_true(told[1].begins_with(head + "paler_layers: far layer 'mid' (310 m) is not paler than "), told[1])
		assert_true(told[2].begins_with(head + "paler_layers: far layer 'far' (620 m) is not paler than "), told[2])
		assert_true(told[3].begins_with(head + "clear_overlook: overlook 'west_view': its sight of landmark 'spire' is blocked by '%s' "
				% HILL_LABEL), told[3])


func test_an_asking_that_names_what_the_place_lacks_fails_in_either_form() -> void:
	var builder: PlaceBuilder = _place()
	builder.road_line(STRAIGHT, STRAIGHT_LINE)
	builder.lead_path(&"no_road", SPIRE)
	builder.lead_path(STRAIGHT, &"no_spire")
	builder.clear_overlook(&"no_mark", SPIRE)
	builder.paler_layers([&"no_layer", &"nor_this"] as Array[StringName])
	builder.paler_layers([] as Array[StringName])
	var warnings: PackedStringArray = PackedStringArray()
	var notes: PackedStringArray = PackedStringArray()
	assert_eq(_check(builder, [], warnings, notes), PackedStringArray(["lead_path: road 'no_road' is not one the place laid",
			"lead_path: landmark 'no_spire' is not one the place declared with its far form",
			"clear_overlook: mark 'no_mark' is not in the layout",
			"paler_layers: far layer 'no_layer' is not one the place declared",
			"paler_layers: far layer 'nor_this' is not one the place declared",
			"paler_layers: it names 0 far layers; two or more are compared"]))
	assert_eq(warnings, PackedStringArray())
	assert_eq(notes, PackedStringArray())
	# A road's line is declared once, and is a line.
	builder.road_line(STRAIGHT, STRAIGHT_LINE)
	builder.road_line(&"dot", PackedVector3Array([Vector3.ZERO]))
	assert_eq(builder.check(), PackedStringArray(["road_line #2: road 'high_road' is declared twice",
			"road_line #3: road 'dot': 1 points are not a line"]))
	# A place that asked for nothing is not read at all: no knobs file is opened.
	assert_eq(PlaceKitComposition.check([] as Array[Dictionary], PlaceKitComposition.Given.new(), warnings, notes,
			"res://tools/place/data/no_such_knobs.json"), PackedStringArray())


# The fixture place: flat ground and the spire's outline, declared a landmark.
func _place() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(SEED)
	builder.room(STREET, [AABB(Vector3(-80, -10, -80), Vector3(400, 80, 200))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	builder.box(BAKED, GROUND_LOW, GROUND_HIGH, true, 0.0)
	builder.far_form(SPIRE_FORM, SPIRE_CORNERS, false)
	builder.landmark(SPIRE, SPIRE_FORM)
	return builder


# Runs the checks `builder` was asked for as the build step does, under `haze` (the shipped fog
# when left out).
func _check(builder: PlaceBuilder, marks: Array[PlaceLayout.MarkRow], warnings: PackedStringArray, notes: PackedStringArray,
		haze: HazeFigures = null) -> PackedStringArray:
	assert_eq(builder.check(), PackedStringArray(), "the fixture builds clean")
	var given: PlaceKitComposition.Given = PlaceKitComposition.Given.new()
	given.roads = builder.road_lines()
	given.marks = marks
	given.landmarks = builder.landmarks()
	given.forms = builder.far_forms()
	given.far_layers = builder.far_layers()
	given.triangles = builder.triangles()
	given.plant_names = builder.plant_names()
	for info: PlacePart in builder.parts():
		given.part_ids.append(info.id)
	given.haze = haze if haze != null else _fog()
	given.middle = PlaceKitComposition.middle_of(given.triangles)
	return PlaceKitComposition.check(builder.compositions(), given, warnings, notes)


func _mark(mark_name: StringName, at: Vector3) -> PlaceLayout.MarkRow:
	var row: PlaceLayout.MarkRow = PlaceLayout.MarkRow.new()
	row.name = mark_name
	row.role = PlaceMark.Role.ANCHOR
	row.transform = Transform3D(Basis.IDENTITY, at)
	return row


# Air that darkens with distance: bright within `DARK_SPAN.x`, black past `DARK_SPAN.y`.
func _dark_air() -> HazeFigures:
	var haze: HazeFigures = _fog().duplicate() as HazeFigures
	haze.reach = DARK_REACH
	haze.tone_span = DARK_SPAN
	haze.near_colour = Color.WHITE
	haze.far_colour = Color.BLACK
	return haze


func _fog() -> HazeFigures:
	var problems: PackedStringArray = PackedStringArray()
	var presets: PlaceHazePresets = PlaceHazePresets.read_file(PlaceHazePresets.FILE, problems)
	var preset: PlaceHazePresets.Preset = presets.preset(FOG_PRESET, problems) if presets != null else null
	if preset == null:
		fail("the shipped presets do not read: %s" % ", ".join(problems))
		return HazeFigures.new()
	return preset.figures
