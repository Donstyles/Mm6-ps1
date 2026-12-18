## Place pipeline story 038, the far layer (lead rulings 2 and 3; acceptance criterion 1): four
## layers each step paler than the nearer by `layer_step` and stay within 600 triangles; layers too
## close to step are refused naming both; a layer over the budget is named; every triangle faces
## the eye and stands at the layer's distance; the top line is the seed's and the profile's own.
## After the first pass (lead rulings 12 to 14): `haze_end` is the movement view knob `view_far`; a
## recipe's `bumps` count per 90 degrees of arc and each profile keeps its own character; the two
## ends of a layer taper to its foot; a layer that does not top out above the nearer one's mean top
## is refused naming both. After the second pass (lead rulings 4 to 6; criteria 2 to 4): a tower's
## and a keep's far form is at most a tenth of the full piece's triangles with a silhouette area
## within a tenth from each main direction and the full piece's own crown; two landmarks too alike
## earn a warning naming both; an overlook whose sight of its landmark is blocked fails naming the
## anchor and the landmark, and the landmark's own stones never block it.
extends "res://tests/support/test_case.gd"

## The story's own figures: the exact numbers are the point.
const LAYER_STEP: float = 6.0
const TRIANGLES_MAX: int = 600
const COLUMNS: int = 280
## The fixture: an eye, and four layers as the proving ground declares them.
const EYE: Vector3 = Vector3(14.0, 2.0, 32.0)
const LAYERS: Array[Array] = [[&"one", &"ridge", 130.0, 20.0], [&"two", &"mesa", 190.0, 38.0],
		[&"three", &"broken", 310.0, 72.0], [&"four", &"peaks", 620.0, 170.0]]
## Lead ruling 13: the arc a 960 px frame of the shot rig spans (75 degrees up and down at 16:9),
## the rises a ridge must show across it, and the widest a mesa's flat top may be, a share of it.
const FRAME_DEGREES: float = 107.4
const RIDGE_RISES_A_FRAME: int = 6
const MESA_TOP_SHARE: float = 0.1
## A rise counts when the line falls this share of its span on both sides of it.
const RISE_DROP: float = 0.12
const VIEW_KNOBS_FILE: String = "res://assets/data/movement/movement_view.json"
const PRESETS: PackedStringArray = ["brown_fog", "lilac_valley"]
const SEED: int = 38
const EPS: float = 0.001
## Lead ruling 4's own figures: the far form's share of the full triangles and of its silhouette area.
const FAR_TRIANGLE_SHARE: float = 0.1
const FAR_AREA_SHARE: float = 0.1
## The landmark fixtures: a tower and a keep as the kit's own tests size them, the room they stand
## in, and the baked shader a blocking wall is laid on.
const TOWER_PLAN: Vector2 = Vector2(10.05, 9.5)
const TOWER_HEIGHT: float = 18.0
const TOWER_FLOORS: int = 5
const KEEP_PLAN: Vector2 = Vector2(16.0, 14.0)
const KEEP_FLOORS: int = 4
const STREET: StringName = &"street"
const BAKED: StringName = &"spatial_env_baked"
## Lead ruling 23's own figure: the least a drawn far form stands from an overlook and from the cells, metres.
const FAR_FORM_DISTANCE_MIN: float = 100.0
## Ruling 23's fixture: two cells of 64 m side by side, an overlook in the first and one out east.
const CELL_BOXES: Array[AABB] = [AABB(Vector3(0.0, -10.0, 0.0), Vector3(64.0, 50.0, 64.0)),
		AABB(Vector3(64.0, -10.0, 0.0), Vector3(64.0, 50.0, 64.0))]
const INNER_VIEW_AT: Vector3 = Vector3(32.0, 0.0, 32.0)
const OUTER_VIEW_AT: Vector3 = Vector3(300.0, 0.0, 32.0)
## Where its far forms stand (each a triangle 4 m wide): 60 m, 100 m and 102 m east of the cells.
const FORM_NEAR_AT: Vector3 = Vector3(190.0, 0.0, 32.0)
const FORM_EDGE_AT: Vector3 = Vector3(230.0, 0.0, 32.0)
const FORM_FAR_AT: Vector3 = Vector3(232.0, 0.0, 32.0)
## Where the overlook stands and the far landmark, metres, and the wall between them.
const OVERLOOK_AT: Vector3 = Vector3(-40.0, 0.0, 0.0)
const WALL_LOW: Vector3 = Vector3(-21.0, 0.0, -6.0)
const WALL_HIGH: Vector3 = Vector3(-20.0, 30.0, 6.0)


func test_four_layers_each_step_paler_than_the_nearer_by_layer_step_within_600_triangles() -> void:
	var knobs: Dictionary = _knobs()
	assert_eq(float(knobs["layer_step"]), LAYER_STEP, "layer_step is 6 in 255")
	assert_eq(int(knobs["far_layer_triangles_max"]), TRIANGLES_MAX)
	var layers: Array[PlaceKitFarLayer] = _layers(knobs, LAYERS)
	assert_eq(layers.size(), 4)
	for preset: String in PRESETS:
		var haze: HazeFigures = _haze(preset)
		assert_eq(PlaceKitFarLayer.step_lines(layers, haze, knobs), PackedStringArray(), "under %s" % preset)
		var before: float = -INF
		for layer: PlaceKitFarLayer in layers:
			assert_eq(layer.triangle_count(), 2 * COLUMNS - 2, "one strip of two triangles a column, less the two end slivers")
			assert_true(layer.triangle_count() <= TRIANGLES_MAX)
			var now: float = layer.mean_luminance(PlaceKitFarLayer.tone_of(knobs), haze, float(knobs["haze_end"]))
			assert_true(now - before >= LAYER_STEP, "%s under %s: %.2f after %.2f" % [layer.layer_name, preset, now, before])
			before = now


func test_layers_too_close_to_step_are_refused_naming_both() -> void:
	var knobs: Dictionary = _knobs()
	var layers: Array[PlaceKitFarLayer] = _layers(knobs, [[&"far_one", &"ridge", 460.0, 150.0], [&"near_one", &"peaks", 440.0, 150.0]])
	var lines: PackedStringArray = PlaceKitFarLayer.step_lines(layers, _haze("brown_fog"), knobs)
	assert_eq(lines.size(), 1)
	if lines.size() == 1:
		assert_true(lines[0].begins_with("far layer 'far_one' (460 m) is ") and lines[0].contains("the nearer layer 'near_one' (440 m)")
				and lines[0].contains("layer_step"), lines[0])


func test_a_layer_over_the_triangle_budget_is_named_with_its_count() -> void:
	var knobs: Dictionary = _knobs()
	knobs["far_layer_columns"] = 302.0
	var lines: PackedStringArray = PlaceKitFarLayer.step_lines(_layers(knobs, [LAYERS[0]]), _haze("brown_fog"), knobs)
	assert_eq(lines, PackedStringArray(["far layer 'one': 602 triangles is over far_layer_triangles_max 600"]))


func test_every_triangle_faces_the_eye_and_stands_at_the_layers_distance_on_its_arc() -> void:
	var knobs: Dictionary = _knobs()
	for layer: PlaceKitFarLayer in _layers(knobs, LAYERS):
		var highest: float = -INF
		for i: int in range(0, layer.corners.size(), 3):
			var a: Vector3 = layer.corners[i]
			var facing: Vector3 = (layer.corners[i + 2] - a).cross(layer.corners[i + 1] - a)
			assert_true(facing.dot(EYE - a) > 0.0, "%s triangle %d faces the eye" % [layer.layer_name, i / 3])
			for k: int in 3:
				var corner: Vector3 = layer.corners[i + k]
				assert_almost_eq(Vector2(corner.x - EYE.x, corner.z - EYE.z).length(), layer.distance, EPS)
				var bearing: float = absf(atan2(corner.z - EYE.z, corner.x - EYE.x))
				assert_true(bearing <= deg_to_rad(0.5 * float(knobs["far_layer_arc_degrees"])) + EPS, "within the arc about east")
				highest = maxf(highest, corner.y - EYE.y)
		assert_true(highest <= layer.height + EPS and highest > 0.5 * layer.height, "%s tops out at %.1f of %.1f m"
				% [layer.layer_name, highest, layer.height])


func test_the_top_line_is_the_seeds_and_each_profile_draws_its_own() -> void:
	var knobs: Dictionary = _knobs()
	var rows: Dictionary = knobs["profiles"]
	assert_eq(rows.keys(), ["ridge", "peaks", "mesa", "broken"])
	var lines: Dictionary = {}
	for row_name: String in rows:
		var line: PackedFloat64Array = PlaceKitFarLayer.top_line(rows[row_name], COLUMNS, SEED)
		assert_eq(line, PlaceKitFarLayer.top_line(rows[row_name], COLUMNS, SEED), "%s: the same seed, the same line" % row_name)
		assert_ne(line, PlaceKitFarLayer.top_line(rows[row_name], COLUMNS, SEED + 1), "%s: another seed, another line" % row_name)
		assert_eq(line.size(), COLUMNS + 1)
		for share: float in line:
			assert_true(share >= float(rows[row_name]["floor"]) - EPS and share <= 1.0 + EPS)
		for other: String in lines:
			assert_ne(line, lines[other], "%s and %s differ" % [row_name, other])
		lines[row_name] = line
	var flat: int = 0
	for share: float in lines["mesa"]:
		flat += 1 if share >= 1.0 - EPS else 0
	assert_true(flat >= 4, "a mesa has a flat top (%d columns at full height)" % flat)


func test_haze_end_is_the_movement_view_knob_view_far() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(VIEW_KNOBS_FILE))
	if not assert_true(parsed is Dictionary and (parsed as Dictionary).get("knobs") is Dictionary, "the view knobs read"):
		return
	var view_far: Variant = ((parsed as Dictionary)["knobs"] as Dictionary).get("view_far")
	assert_true(view_far is float and float(view_far) > 0.0, "view_far is a figure")
	assert_eq(float(_knobs()["haze_end"]), float(view_far), "the far forms' haze_end is the view's view_far")


func test_bumps_count_a_90_degrees_of_arc_and_a_ridge_shows_six_rises_a_frame() -> void:
	var knobs: Dictionary = _knobs()
	var rows: Dictionary = knobs["profiles"]
	var arc: float = float(knobs["far_layer_arc_degrees"])
	for row_name: String in rows:
		for arc_now: float in [arc, 0.5 * arc]:
			var line: PackedFloat64Array = PlaceKitFarLayer.top_line(rows[row_name], COLUMNS, SEED, arc_now)
			var asked: float = float(rows[row_name]["bumps"]) * arc_now / 90.0
			var rises: int = _rises(line, float(rows[row_name]["floor"]))
			assert_true(rises >= floori(asked) - 1 and rises <= ceili(1.6 * asked) + 1, "%s over %.0f degrees: %d rises for %.1f asked"
					% [row_name, arc_now, rises, asked])
	var frame_columns: int = roundi(COLUMNS * FRAME_DEGREES / arc)
	var ridge: PackedFloat64Array = PlaceKitFarLayer.top_line(rows["ridge"], COLUMNS, SEED, arc)
	for start: int in [0, (COLUMNS - frame_columns) / 2, COLUMNS - frame_columns]:
		var seen: int = _rises(ridge.slice(start, start + frame_columns + 1), float(rows["ridge"]["floor"]))
		assert_true(seen >= RIDGE_RISES_A_FRAME, "a ridge shows %d rises across a frame from column %d" % [seen, start])
	var mesa: PackedFloat64Array = PlaceKitFarLayer.top_line(rows["mesa"], COLUMNS, SEED, arc)
	var run: int = 0
	var widest: int = 0
	for i: int in range(1, mesa.size()):
		run = run + 1 if absf(mesa[i] - mesa[i - 1]) < EPS and mesa[i] > float(rows["mesa"]["floor"]) + 0.2 else 0
		widest = maxi(widest, run)
	assert_true(widest >= 3 and widest <= MESA_TOP_SHARE * frame_columns, "a mesa's widest flat top is %d columns of a frame's %d"
			% [widest, frame_columns])


func test_both_ends_of_a_layer_taper_to_its_foot() -> void:
	var knobs: Dictionary = _knobs()
	var half_arc: float = deg_to_rad(0.5 * float(knobs["far_layer_arc_degrees"]))
	var foot: float = EYE.y - float(knobs["far_layer_foot_drop"])
	for layer: PlaceKitFarLayer in _layers(knobs, LAYERS):
		var end_top: float = -INF
		var inner_top: float = -INF
		for corner: Vector3 in layer.corners:
			var bearing: float = absf(atan2(corner.z - EYE.z, corner.x - EYE.x))
			if bearing >= half_arc - EPS:
				end_top = maxf(end_top, corner.y)
			elif bearing <= half_arc * (1.0 - 2.0 * float(knobs["far_layer_taper_share"])) + EPS:
				inner_top = maxf(inner_top, corner.y)
		assert_almost_eq(end_top, foot, EPS, "%s: nothing stands above the foot at either end" % layer.layer_name)
		assert_almost_eq(inner_top, EYE.y + layer.height, EPS, "%s: inside the taper it reaches its height" % layer.layer_name)


func test_a_layer_that_does_not_top_out_above_the_nearer_layers_mean_top_is_refused_naming_both() -> void:
	var knobs: Dictionary = _knobs()
	var layers: Array[PlaceKitFarLayer] = _layers(knobs, [[&"near_one", &"ridge", 130.0, 40.0], [&"far_one", &"peaks", 620.0, 60.0]])
	var lines: PackedStringArray = PlaceKitFarLayer.step_lines(layers, _haze("brown_fog"), knobs)
	assert_eq(lines.size(), 1, "%s" % [lines])
	if lines.size() == 1:
		assert_true(lines[0].begins_with("far layer 'far_one' (620 m) tops out ") and lines[0].contains("the nearer layer 'near_one' (130 m)"),
				lines[0])
	assert_true(layers[1].top_elevation(true) < layers[0].top_elevation(false))
	assert_almost_eq(layers[1].top_elevation(true), rad_to_deg(atan2(60.0, 620.0)), EPS)


func test_an_unknown_profile_is_refused_naming_the_layer_and_the_profile() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var layer: PlaceKitFarLayer = PlaceKitFarLayer.build(&"odd", &"dunes", 200.0, 50.0, EYE, Vector3.RIGHT, SEED, _knobs(), problems)
	assert_null(layer)
	assert_eq(problems.size(), 1)
	if problems.size() == 1:
		assert_true(problems[0].begins_with("far layer 'odd': profile 'dunes' is not one of"), problems[0])


func test_a_tower_and_a_keep_far_form_is_a_tenth_of_the_triangles_with_silhouette_area_within_a_tenth() -> void:
	var knobs: Dictionary = _landmark_knobs()
	assert_eq(float(knobs["far_form_triangle_share"]), FAR_TRIANGLE_SHARE, "at most 10 percent of the triangles")
	assert_eq(float(knobs["far_form_area_share"]), FAR_AREA_SHARE, "silhouette area within 10 percent")
	var step: float = _tower_knobs().figure(&"profile", &"silhouette_step")
	var differ: float = _tower_knobs().figure(&"profile", &"silhouette_differ_min")
	for keep: bool in [false, true]:
		for profile: StringName in PlaceKitTower.PROFILES:
			var label: String = "%s %s" % ["keep" if keep else "tower", profile]
			var near: PlaceBuilder = _street_builder()
			var far: PlaceBuilder = _street_builder()
			var full: int = _piece(near, keep, profile, PlaceKitPiece.Detail.NEAR, Vector3.ZERO, &"fort/mark")
			var cheap: int = _piece(far, keep, profile, PlaceKitPiece.Detail.FAR, Vector3.ZERO, &"fort/mark")
			assert_eq(near.check(), PackedStringArray(), label)
			assert_eq(far.check(), PackedStringArray(), label)
			assert_true(full > 0 and cheap > 0, "%s: %d full, %d far" % [label, full, cheap])
			assert_true(float(cheap) <= FAR_TRIANGLE_SHARE * float(full), "%s: far %d of full %d triangles" % [label, cheap, full])
			assert_eq(far.triangles().size(), 0, "%s: the far form lays nothing in the place" % label)
			assert_eq(near.far_forms().size(), 0, "%s: the full piece declares no far form" % label)
			if not assert_eq(far.far_forms().size(), 1, "%s: one far form" % label):
				continue
			var form: Dictionary = far.far_forms()[0]
			assert_eq(form["name"], &"fort/mark")
			assert_true(bool(form["drawn"]))
			var corners: PackedVector3Array = form["corners"]
			assert_eq(corners.size(), 3 * cheap, "%s: the count returned is the form's" % label)
			var plan: Vector2 = KEEP_PLAN if keep else TOWER_PLAN
			var half: float = maxf(plan.x, plan.y) * 0.5 + 1.0
			var full_lines: Array[PackedFloat64Array] = PlaceKitSilhouette.profiles(near.triangles(), Vector3.ZERO, half, step)
			var far_lines: Array[PackedFloat64Array] = PlaceKitSilhouette.profiles_of(corners, Vector3.ZERO, half, step)
			var full_areas: PackedFloat64Array = PlaceKitSilhouette.areas(full_lines, step)
			var far_areas: PackedFloat64Array = PlaceKitSilhouette.areas(far_lines, step)
			for v: int in PlaceKitSilhouette.VIEWS.size():
				assert_true(full_areas[v] > 0.0 and absf(far_areas[v] / full_areas[v] - 1.0) <= FAR_AREA_SHARE,
						"%s seen along %s: far %.1f of full %.1f square metres" % [label, PlaceKitSilhouette.VIEWS[v], far_areas[v],
						full_areas[v]])
			# The crown is the full piece's: over the samples where both stand (the full piece's rubble
			# stands a little proud of the far form at its two edges), the top lines agree.
			var apart: float = 0.0
			var stood: int = 0
			for v: int in full_lines.size():
				for s: int in full_lines[v].size():
					if minf(full_lines[v][s], far_lines[v][s]) > 0.0:
						apart += absf(full_lines[v][s] - far_lines[v][s])
						stood += 1
			assert_true(stood > 0 and apart / maxi(stood, 1) < differ,
					"%s: the far crown is %.3f m from the full piece's, under silhouette_differ_min %.2f" % [label,
					apart / maxi(stood, 1), differ])
			# Every face is wound as the far layers are: clockwise seen from outside the piece.
			# (For a triangle clockwise from outside, the cross of its first two edges points inward.)
			var outer: int = 0
			var inward: int = 0
			for k: int in range(0, corners.size(), 3):
				var normal: Vector3 = (corners[k + 1] - corners[k]).cross(corners[k + 2] - corners[k])
				for side: Vector3 in PlaceKitSilhouette.VIEWS:
					var plane: float = absf(side.dot(Vector3(plan.x, 0.0, plan.y))) * 0.5
					if absf(side.dot(corners[k]) - plane) < EPS and absf(side.dot(corners[k + 1]) - plane) < EPS \
							and absf(side.dot(corners[k + 2]) - plane) < EPS:
						outer += 1
						inward += 1 if normal.dot(side) >= 0.0 else 0
			assert_true(outer >= 8, "%s: %d triangles lie on the four outer faces" % [label, outer])
			assert_eq(inward, 0, "%s: no outer face is wound to face inward" % label)


func test_two_landmarks_too_alike_warn_naming_both_and_a_tower_and_a_keep_do_not() -> void:
	var knobs: Dictionary = _landmark_knobs()
	var builder: PlaceBuilder = _street_builder()
	_piece(builder, false, &"broken", PlaceKitPiece.Detail.FAR, Vector3.ZERO, &"west_tower")
	_piece(builder, false, &"broken", PlaceKitPiece.Detail.FAR, Vector3(60.0, 4.0, 0.0), &"west_tower_again", &"west_tower")
	_piece(builder, true, &"stepped", PlaceKitPiece.Detail.FAR, Vector3(0.0, 0.0, 80.0), &"the_keep")
	assert_eq(builder.check(), PackedStringArray())
	var forms: Array[Dictionary] = builder.far_forms()
	if not assert_eq(forms.size(), 3):
		return
	var names: Array[StringName] = [&"west_tower", &"west_tower_again", &"the_keep"]
	var outlines: Array[PackedVector3Array] = [forms[0]["corners"], forms[1]["corners"], forms[2]["corners"]]
	var notes: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = PlaceKitLandmark.pair_lines(names, outlines, knobs, notes)
	assert_eq(notes.size(), 3, "every pair's gap is reported")
	assert_eq(lines.size(), 1, "only the two alike are warned of: %s" % [lines])
	if lines.size() == 1:
		assert_true(lines[0].begins_with("landmarks 'west_tower' and 'west_tower_again': ")
				and lines[0].contains("landmark_profile_gap_min"), lines[0])
	var samples: int = int(knobs["landmark_profile_samples"])
	assert_almost_eq(PlaceKitLandmark.profile_gap(outlines[0], outlines[1], samples), 0.0, EPS, "the same tower elsewhere")
	assert_true(PlaceKitLandmark.profile_gap(outlines[0], outlines[2], samples) > float(knobs["landmark_profile_gap_min"]),
			"a tower and a keep are %.3f of a width apart" % PlaceKitLandmark.profile_gap(outlines[0], outlines[2], samples))
	# Through the bake's own check the warning arrives as a warning, never a failure.
	builder.landmark(&"west_tower", &"west_tower")
	builder.landmark(&"west_tower_again", &"west_tower_again")
	builder.landmark(&"the_keep", &"the_keep")
	var warnings: PackedStringArray = PackedStringArray()
	var problems: PackedStringArray = PlaceKitLandmark.check([] as Array[PlaceLayout.MarkRow], builder.landmarks(),
			builder.far_forms(), builder.triangles(), warnings, PackedStringArray())
	assert_eq(problems, PackedStringArray())
	assert_eq(warnings, lines)


func test_an_overlook_whose_sight_of_its_landmark_is_blocked_fails_naming_anchor_and_landmark() -> void:
	var marks: Array[PlaceLayout.MarkRow] = [_mark(&"ruin", PlaceKitLandmark.LANDMARK_KIND, {"piece": "fort/ruin"}, Vector3.ZERO),
			_mark(&"west_view", PlaceKitLandmark.OVERLOOK_KIND, {"landmark": "ruin"}, OVERLOOK_AT)]
	# Clear: the full tower stands in the place, and its own stones do not hide its top.
	var clear: PlaceBuilder = _landmark_place()
	var notes: PackedStringArray = PackedStringArray()
	assert_eq(_check(marks, clear, notes), PackedStringArray(), "nothing stands between")
	var eye_height: float = float(_landmark_knobs()["overlook_eye_height"])
	assert_true("\n".join(notes).contains("overlook 'west_view': landmark 'ruin' is in clear sight from its eye at (%.1f, %.1f, %.1f)"
			% [OVERLOOK_AT.x, eye_height, OVERLOOK_AT.z]), "the report says so: %s" % [notes])
	# Blocked: a wall between the overlook and the tower, taller than the sight line.
	var blocked: PlaceBuilder = _landmark_place()
	blocked.box(BAKED, WALL_LOW, WALL_HIGH, true, 0.0)
	var lines: PackedStringArray = _check(marks, blocked, PackedStringArray())
	assert_eq(lines.size(), 1, "%s" % [lines])
	if lines.size() == 1:
		assert_true(lines[0].begins_with("overlook 'west_view': its sight of landmark 'ruin' is blocked 20.9 m from its eye,"
				+ " at (-21.0, 10.3, 0.0), ") and lines[0].contains("a landmark is never hidden from its overlook"), lines[0])
	# A wall lower than the sight line blocks nothing.
	var low: PlaceBuilder = _landmark_place()
	low.box(BAKED, WALL_LOW, Vector3(WALL_HIGH.x, 2.0, WALL_HIGH.z), true, 0.0)
	assert_eq(_check(marks, low, PackedStringArray()), PackedStringArray(), "a low wall is seen over")
	# The overlook stands on the highest ground under it: on a 28 m block it sees over the wall.
	var raised: PlaceBuilder = _landmark_place()
	raised.box(BAKED, WALL_LOW, WALL_HIGH, true, 0.0)
	raised.box(BAKED, OVERLOOK_AT - Vector3(1.0, 0.0, 1.0), OVERLOOK_AT + Vector3(1.0, 40.0, 1.0), true, 0.0)
	assert_eq(_check(marks, raised, PackedStringArray()), PackedStringArray(), "from 40 m up the wall hides nothing")
	assert_almost_eq(PlaceKitLandmark.stand_of(OVERLOOK_AT, raised.triangles()).y, 40.0, EPS)
	# An overlook naming no landmark, and a landmark mark the script declared nothing for.
	var lost: Array[PlaceLayout.MarkRow] = [_mark(&"lost_view", PlaceKitLandmark.OVERLOOK_KIND, {"landmark": "spire"}, OVERLOOK_AT),
			_mark(&"spire", PlaceKitLandmark.LANDMARK_KIND, {"piece": "fort/spire"}, Vector3(20.0, 0.0, 20.0))]
	var lost_lines: PackedStringArray = _check(lost, clear, PackedStringArray())
	assert_eq(lost_lines.size(), 2, "%s" % [lost_lines])
	if lost_lines.size() == 2:
		assert_eq(lost_lines[0], "overlook 'lost_view' names landmark 'spire', which the place does not have")
		assert_eq(lost_lines[1], "landmark mark 'spire' (piece 'fort/spire'): the place script declared no landmark by its name")


# A place with ground, the full tower `fort/ruin` at the origin, its far form undrawn, and the
# landmark `ruin` declared.
func _landmark_place() -> PlaceBuilder:
	var builder: PlaceBuilder = _street_builder()
	builder.box(BAKED, Vector3(-50.0, -1.0, -20.0), Vector3(20.0, 0.0, 20.0), true, 0.0)
	_piece(builder, false, &"broken", PlaceKitPiece.Detail.NEAR, Vector3.ZERO, &"fort/ruin")
	_piece(builder, false, &"broken", PlaceKitPiece.Detail.FAR, Vector3.ZERO, &"fort/ruin", &"", false)
	builder.landmark(&"ruin", &"fort/ruin")
	assert_eq(builder.check(), PackedStringArray())
	return builder


func test_a_drawn_far_form_nearer_than_100_m_to_an_overlook_or_the_cells_is_refused_naming_it_and_the_distance() -> void:
	var least: float = float(_landmark_knobs()["far_form_distance_min"])
	assert_almost_eq(least, FAR_FORM_DISTANCE_MIN, EPS, "the shipped knob is the ruling's 100 m")
	var inner: Array[PlaceLayout.MarkRow] = [_mark(&"ruin", PlaceKitLandmark.LANDMARK_KIND, {"piece": "fort/ruin"}, FORM_NEAR_AT),
			_mark(&"west_view", PlaceKitLandmark.OVERLOOK_KIND, {"landmark": "ruin"}, INNER_VIEW_AT)]
	# Too near the cells: its nearest corner is 2 m west of its middle, 60 m east of the second cell.
	var near: Array[Dictionary] = [_flat_form(&"near_keep", FORM_NEAR_AT, true)]
	assert_eq(PlaceKitLandmark.distance_lines(near, inner, CELL_BOXES, least), PackedStringArray([
			"far form 'near_keep' stands 60.0 m from the place's cells, nearer than far_form_distance_min 100.0 m;"
			+ " a far form stands far"]))
	# At the least and past it, it stands; and an outline that is never drawn is not held to it.
	var clear: Array[Dictionary] = [_flat_form(&"edge_keep", FORM_EDGE_AT, true), _flat_form(&"far_keep", FORM_FAR_AT, true),
			_flat_form(&"fort/ruin", INNER_VIEW_AT, false)]
	assert_eq(PlaceKitLandmark.distance_lines(clear, inner, CELL_BOXES, least), PackedStringArray())
	# Too near an overlook that stands outside the cells: 66 m, though 102 m from the cells.
	var outer: Array[PlaceLayout.MarkRow] = [_mark(&"east_view", PlaceKitLandmark.OVERLOOK_KIND, {"landmark": "ruin"}, OUTER_VIEW_AT)]
	var far: Array[Dictionary] = [_flat_form(&"far_keep", FORM_FAR_AT, true)]
	assert_eq(PlaceKitLandmark.distance_lines(far, outer, CELL_BOXES, least), PackedStringArray([
			"far form 'far_keep' stands 66.0 m from overlook 'east_view', nearer than far_form_distance_min 100.0 m;"
			+ " a far form stands far"]))
	# The bake's own call reads the knob and the manifest's cells.
	var manifest: PlaceManifest = PlaceManifest.new()
	for box: AABB in CELL_BOXES:
		var cell: PlaceCell = PlaceCell.new()
		cell.bounds = box
		manifest.cells.append(cell)
	assert_eq(PlaceKitLandmark.check_distances(near, inner, manifest), PlaceKitLandmark.distance_lines(near, inner, CELL_BOXES, least))
	assert_eq(PlaceKitLandmark.check_distances(clear, inner, manifest), PackedStringArray())


func test_a_landmark_far_form_is_toned_darker_than_a_far_layer() -> void:
	var knobs: Dictionary = _landmark_knobs()
	var layer: Color = PlaceKitFarLayer.tone_of(knobs)
	var form: Color = PlaceKitFarLayer.form_tone_of(knobs)
	assert_true(form.r < layer.r and form.g < layer.g and form.b < layer.b, "far_form_tone %s is darker than far_layer_tone %s"
			% [form, layer])


# A far form `form_name` of one upright triangle 4 m wide, its foot's middle at `at`.
func _flat_form(form_name: StringName, at: Vector3, drawn: bool) -> Dictionary:
	return {"name": form_name, "drawn": drawn, "corners": PackedVector3Array([at + Vector3(-2.0, 0.0, 0.0),
			at + Vector3(2.0, 0.0, 0.0), at + Vector3(0.0, 10.0, 0.0)])}


func _check(marks: Array[PlaceLayout.MarkRow], builder: PlaceBuilder, notes: PackedStringArray) -> PackedStringArray:
	return PlaceKitLandmark.check(marks, builder.landmarks(), builder.far_forms(), builder.triangles(), PackedStringArray(), notes)


func _mark(mark_name: StringName, kind: StringName, settings: Dictionary, at: Vector3) -> PlaceLayout.MarkRow:
	var row: PlaceLayout.MarkRow = PlaceLayout.MarkRow.new()
	row.name = mark_name
	row.role = PlaceMark.Role.ANCHOR
	row.kind = kind
	row.settings = settings
	row.transform = Transform3D(Basis.IDENTITY, at)
	return row


# Builds the fixture tower (or keep) `piece_name` at `at` and `detail` on `builder`, its crown
# `profile`; `seed_name`, when given, is the piece whose draws it takes (the same crown elsewhere).
# Returns its triangles.
func _piece(builder: PlaceBuilder, keep: bool, profile: StringName, detail: PlaceKitPiece.Detail, at: Vector3,
		piece_name: StringName, seed_name: StringName = &"", drawn: bool = true) -> int:
	var problems: PackedStringArray = PackedStringArray()
	var house: PlaceKitHouseKnobs = PlaceKitHouseKnobs.read_file(PlaceKitHouseKnobs.FILE, problems)
	var stairs: PlaceKitStairKnobs = PlaceKitStairKnobs.read_file(PlaceKitStairKnobs.FILE, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped kit knobs read clean")
	var params: Dictionary = {"profile": String(profile), "floors": KEEP_FLOORS if keep else TOWER_FLOORS, "far_drawn": drawn}
	if keep:
		params["footprint"] = KEEP_PLAN
	else:
		params["plan"] = TOWER_PLAN
		params["height"] = TOWER_HEIGHT
	var piece: PlaceKitTower = PlaceKitKeep.new(house, _tower_knobs(), stairs, budgets) if keep \
			else PlaceKitTower.new(house, _tower_knobs(), stairs, budgets)
	if seed_name == &"":
		return piece.build(builder, Transform3D(Basis.IDENTITY, at), params, detail, piece_name)
	# The same crown under another name: built as `seed_name` apart, declared here as `piece_name`.
	var twin: PlaceBuilder = _street_builder()
	var made: int = piece.build(twin, Transform3D(Basis.IDENTITY, at), params, detail, seed_name)
	if assert_eq(twin.far_forms().size(), 1):
		builder.far_form(piece_name, twin.far_forms()[0]["corners"], drawn)
	return made


func _street_builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(SEED)
	builder.room(STREET, [AABB(Vector3(-80, -10, -80), Vector3(200, 80, 200))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	var problems: PackedStringArray = PackedStringArray()
	builder.set_wear(PlaceWearKnobs.read_file(PlaceWearKnobs.FILE, &"kept", problems))
	assert_eq(problems, PackedStringArray(), "the kept wear row reads")
	return builder


func _tower_knobs() -> PlaceKitTowerKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitTowerKnobs = PlaceKitTowerKnobs.read_file(PlaceKitTowerKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped tower knobs read clean")
	return knobs


func _landmark_knobs() -> Dictionary:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: Dictionary = PlaceKitLandmark.read_knobs(PlaceKitFarLayer.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped far forms knobs read for landmarks")
	return knobs


func _layers(knobs: Dictionary, rows: Array) -> Array[PlaceKitFarLayer]:
	var out: Array[PlaceKitFarLayer] = []
	var problems: PackedStringArray = PackedStringArray()
	for row: Array in rows:
		out.append(PlaceKitFarLayer.build(row[0], row[1], row[2], row[3], EYE, Vector3.RIGHT, SEED + out.size(), knobs, problems))
	assert_eq(problems, PackedStringArray())
	return out


# How many rises `line` shows: crests the line falls `RISE_DROP` of its span (`floor` to 1) from on
# both sides.
func _rises(line: PackedFloat64Array, floor_share: float) -> int:
	var drop: float = RISE_DROP * (1.0 - floor_share)
	var count: int = 0
	var climbing: bool = false
	var mark: float = line[0]
	for share: float in line:
		if climbing:
			mark = maxf(mark, share)
			if share < mark - drop:
				count += 1
				climbing = false
				mark = share
		else:
			mark = minf(mark, share)
			if share > mark + drop:
				climbing = true
				mark = share
	return count


func _knobs() -> Dictionary:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: Dictionary = PlaceKitFarLayer.read_knobs(PlaceKitFarLayer.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped far forms knobs read")
	return knobs


func _haze(preset_name: String) -> HazeFigures:
	var problems: PackedStringArray = PackedStringArray()
	var presets: PlaceHazePresets = PlaceHazePresets.read_file(PlaceHazePresets.FILE, problems)
	var preset: PlaceHazePresets.Preset = presets.preset(preset_name, problems) if presets != null else null
	if preset == null:
		fail("the shipped presets do not read: %s" % ", ".join(problems))
		return HazeFigures.new()
	return preset.figures
