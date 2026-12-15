## Party movement story 016: the world's measure, checked on a built place (party-movement-and-camera.md
## rule 25 and AC-27; `PlaceWorldMeasureCheck`). AC-1: a fixture with one of each break lists each
## once, naming the cell, the position and the rule broken, and the same fixture fixed lists nothing.
## AC-2: each figure exactly at its limit passes, and `step_height` 0.3 (through `figures_of`, no
## file written) lists the 0.40 m riser. AC-3: the gate court baked (a second engine process, as
## the owner bakes, into `user://`) lists no break, its `fall_out_height` is below every collision
## face and every walkable face has a kind. QA: a gap whose far side is more than `step_height`
## higher is no gap; deep water is a place the party cannot stand, not a gap. Place pipeline story
## 024: lead ruling 9's rock exemptions, ruling 10's "under" ray from above the higher side, and the
## terrain proving fixture baked (a second engine process) lists no break.
##
## The fixtures build in memory (builder, weld, cut, collision) as `place_nav_test.gd` does and cast
## in a scratch `World3D` whose bodies are freed in `after_each`. The figures are the shipped ones
## (`movement_tuning.json`, `place_measure_knobs.json`), read into dictionaries.
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
## One cell holds every fixture, so each line names cell 0_0.
const CELL_SIZE: float = 64.0
const CHUNK_MAX: int = 2500
const TRIANGLES_MAX: int = 1000000
## Below every fixture's ground.
const FALL_OUT: float = -10.0
## The kinds the fixtures' arrivals may not stand on.
const CANNOT_STAND: Array[StringName] = [&"deep_water"]
const WADE: Array[StringName] = [&"wade"]
## The gate court's bake: its root, the place, the hang guard and the line the check writes.
const GATE_ROOT: String = "user://world_measure_gate_court"
const GATE_PLACE: String = "gate_court"
const BAKE_SECONDS: String = "180"
const NO_BREAKS: String = "world measure: 0 breaks of rule 25"
## Story 024's fixture, baked the same way.
const TERRAIN_ROOT: String = "user://world_measure_terrain_proving"
const TERRAIN_PLACE: String = "terrain_proving"
## The deep water's samples that would be standing ground were it not `cannot_stand`: it lies
## 0.5 m below the stone, so the body (from `step_height` up, 0.4 m across) clears the stone's
## edges over its middle 1 m only: 4 columns of 32 at `sample_step` 0.25 m.
const WATER_STANDING: int = 4 * 32
## Decision 6's walkable ground: normal y above this.
const WALKABLE_Y: float = 0.5
## Story 026 ruling 9's ledges: their height over the arrival floor (over `step_height` and
## `riser_top`, so neither is reached nor a riser), their depth, and the room under the slab over
## each, under the body's height less `step_height`, so no body stands on them.
const LEDGE_HEIGHT: float = 1.0
const LEDGE_DEPTH: float = 0.3
const LEDGE_ROOM: float = 0.6
## The joint slot's figures: the block's top over the ledge (under `step_height`), the slot's
## height, and the far ledge's drop (under `step_height`, so the gap is sought; the block's top is
## then over `step_height` above it, so no gap is sought from the top) and the room over it (too
## low for the body, and over the ledge's search ray).
const SLOT_TOP: float = 0.35
## The slot's ledge is as deep as a kit face stone's top (0.06 m), and lies between two sample
## columns' middles (7.875 and 8.125 m at `sample_step` 0.25 m), so it holds no sample of its own.
const SLOT_LEDGE: float = 0.07
const SLOT_ROOM: float = 0.03
const SLOT_FAR_DROP: float = 0.3
const SLOT_FAR_ROOM: float = 1.1
## Story 087's worn fixture: the flight's figures, the sums' tolerance and a walked riser's plumb.
const WORN_RISE: float = 4.2
const WORN_STEPS: int = 14
const WORN_GOING: float = 0.5
const WORN_SUM: float = 0.005
const WORN_PLUMB_Y: float = 1e-3

## Lead ruling 9's fixtures: a ramp between `max_slope` and Decision 6's 60 degrees, and the rise of
## a face under a gap over its 2 m run, steeper than 60 degrees (about 68).
const RAMP_DEG: float = 45.0
const STEEP_BELOW_RISE: float = 5.0
## Lead ruling 10's fixture: the far floor's rise over the near floor (under `step_height` 0.4), and
## the height of a walkable floor in the gap, above the near edge's ray start (0.25 m) and above
## the near edge's ground probe (`step_height` up), under the far side's ray start (0.35 + 0.25).
const FAR_RISE: float = 0.35
const BETWEEN_HEIGHT: float = 0.5
## The AC-1 fixture's breaks, and the same fixed (each exactly at its limit: AC-2).
const BROKEN: Dictionary = {"passage_width": 0.9, "door_height": 1.9, "riser": 0.45, "slope": 42.0,
		"platform": 1.4, "gap": 3.0, "mover_gap": 4.0, "arrival_on_part": true, "no_kind": true}
const FIXED: Dictionary = {"passage_width": 1.0, "door_height": 2.0, "riser": 0.40, "slope": 40.0,
		"platform": 1.6, "gap": 3.5, "mover_gap": 4.5, "arrival_on_part": false, "no_kind": false}
## One text a break of `BROKEN`, each to be found in exactly one line.
const BREAK_TEXTS: Array[String] = ["passage 0.90 m wide", "by 1.90 m high", "riser 0.45 m",
		"walked slope 42.0 degrees", "ridden platform 'test/lift/small'", "gap 3.00 m wide", "gap 4.00 m wide",
		"arrival 'rider' stands on a moving part", "walkable face with no ground kind"]

var _world: World3D = null
var _collision: PlaceCollisionBake = null


func after_each() -> void:
	if _collision != null:
		_collision.free_bodies()
	_collision = null
	_world = null


# --- AC-1 ----------------------------------------------------------------------------------------

func test_a_fixture_with_one_of_each_break_lists_each_once_naming_cell_position_and_rule() -> void:
	# Arrange
	var builder: PlaceBuilder = _fixture(BROKEN)
	# Act
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(), _arrivals(BROKEN))
	# Assert
	assert_eq(check.findings.size(), BREAK_TEXTS.size(), "one line a break: %s" % [check.findings])
	for text: String in BREAK_TEXTS:
		var count: int = 0
		for line: String in check.findings:
			if line.contains(text):
				count += 1
				assert_true(line.begins_with("world measure: cell 0_0 at ("), "the cell and the position: %s" % line)
		assert_eq(count, 1, "'%s' is listed once: %s" % [text, check.findings])


func test_the_same_fixture_with_each_break_fixed_lists_nothing() -> void:
	# Arrange
	var builder: PlaceBuilder = _fixture(FIXED)
	# Act
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(), _arrivals(FIXED))
	# Assert
	assert_eq(check.findings, PackedStringArray(), "nothing is listed")


# --- place pipeline story 087: worn stone at the largest figures ---------------------------------

func test_worn_stone_largest_row_seed_1_lists_nothing_and_fits_its_walked_surface() -> void:
	_worn_case(1, _largest_knobs())


func test_worn_stone_largest_row_seed_2_lists_nothing_and_fits_its_walked_surface() -> void:
	_worn_case(2, _largest_knobs())


func test_worn_stone_largest_row_seed_3_lists_nothing_and_fits_its_walked_surface() -> void:
	_worn_case(3, _largest_knobs())


func test_worn_stone_largest_row_seed_7_lists_nothing_and_fits_its_walked_surface() -> void:
	_worn_case(7, _largest_knobs())


func test_worn_stone_largest_row_seed_gate_court_lists_nothing_and_fits_its_walked_surface() -> void:
	_worn_case(_gate_court_seed(), _largest_knobs())


func test_worn_stone_kept_row_seed_1_lists_nothing_and_fits_its_walked_surface() -> void:
	_worn_case(1, _kept_knobs())


func test_worn_stone_kept_row_seed_2_lists_nothing_and_fits_its_walked_surface() -> void:
	_worn_case(2, _kept_knobs())


func test_worn_stone_kept_row_seed_3_lists_nothing_and_fits_its_walked_surface() -> void:
	_worn_case(3, _kept_knobs())


func test_worn_stone_kept_row_seed_7_lists_nothing_and_fits_its_walked_surface() -> void:
	_worn_case(7, _kept_knobs())


func test_worn_stone_kept_row_seed_gate_court_lists_nothing_and_fits_its_walked_surface() -> void:
	_worn_case(_gate_court_seed(), _kept_knobs())


## Story 087 rulings 20 and 21: the worn fixture on `place_seed` at `knobs`, read on the walked
## surface. The world's measure lists nothing; `proxy_fit` passes; every walked walkable face is at
## most `wear_slope_max_deg`; every walked riser is plumb (none overhangs the tread below); the
## risers sum to the rise and the goings to the run within 0.005 m; no riser passes the climb limit.
func _worn_case(place_seed: int, knobs: PlaceWearKnobs) -> void:
	# Arrange
	var builder: PlaceBuilder = _worn_fixture(place_seed, knobs)
	# Act
	var fit: Dictionary = PlaceProxyFit.check(builder.triangles(), knobs)
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(), _arrivals(FIXED))
	# Assert
	assert_eq(fit["faults"], PackedStringArray(), "proxy_fit passes on seed %d" % place_seed)
	assert_eq(check.findings, PackedStringArray(), "nothing is listed on seed %d" % place_seed)
	assert_ge(_standing(check), 1, "the worn place has standing ground: %s" % [check.notes])
	var risers: int = 0
	for t: BuilderTriangle in builder.triangles():
		if not t.walked_only:
			continue
		var n: Vector3 = t.facing().normalized()
		if n.y > WALKABLE_Y:
			assert_le(rad_to_deg(acos(n.y)), knobs.wear_slope_max_deg + 0.01, "a walked face at %s" % t.middle())
		elif t.call_name == &"stair" and n.dot(Vector3.LEFT) > 0.7:
			risers += 1
			assert_le(absf(n.y), WORN_PLUMB_Y, "a walked riser at %s is plumb" % t.middle())
	assert_ge(risers, WORN_STEPS, "every riser has walked faces")
	var record: Dictionary = builder.wear_record(&"flight")
	var rise: float = 0.0
	var run: float = 0.0
	for riser: float in record["risers"]:
		rise += riser
	for going: float in record["goings"]:
		run += going
	assert_almost_eq(rise, WORN_RISE, WORN_SUM, "the risers sum to the rise")
	assert_almost_eq(run, WORN_GOING * WORN_STEPS, WORN_SUM, "the goings sum to the run")
	assert_le(record["worst_riser"], knobs.riser_limit() + 1e-4, "no riser, drawn or walked, passes the limit")


# --- AC-2 ----------------------------------------------------------------------------------------

func test_a_step_height_of_0_3_in_movements_data_lists_the_0_40_m_riser() -> void:
	# Arrange
	var builder: PlaceBuilder = _fixture(FIXED)
	# Act
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(0.3), _arrivals(FIXED))
	# Assert
	var risers: int = 0
	for line: String in check.findings:
		if line.contains("riser 0.40 m, over step_height 0.3 m"):
			risers += 1
	assert_eq(risers, 1, "the 0.40 m riser is listed once: %s" % [check.findings])


func test_the_checks_own_ground_kinds_path_is_the_bakes() -> void:
	# Arrange: the check names its own path, not `PlaceBake`'s (story 084: no class-name loop).
	# Reading a constant by class name is clean (tests/README.md, leak traps).
	var check_path: String = PlaceWorldMeasureCheck.GROUND_KINDS_PATH
	var bake_path: String = PlaceBake.GROUND_KINDS_PATH

	# Act and assert
	assert_eq(check_path, bake_path, "the check and the bake read the same ground kinds file")


func test_figures_of_reads_step_height_from_movements_knobs_and_refuses_a_missing_knob() -> void:
	# Arrange
	var body: Dictionary = _json("res://assets/data/movement/movement_tuning.json")["knobs"]
	var knobs: Dictionary = _json(PlaceWorldMeasureCheck.KNOBS_FILE)
	var changed: Dictionary = body.duplicate()
	changed["step_height"] = 0.3
	var short: Dictionary = knobs.duplicate(true)
	(short["knobs"] as Dictionary).erase("riser_hold_widths")
	var problems: PackedStringArray = PackedStringArray()
	var refused: PackedStringArray = PackedStringArray()
	# Act
	var figures: PlaceWorldMeasureCheck.Figures = PlaceWorldMeasureCheck.figures_of(changed, knobs, problems)
	var none: PlaceWorldMeasureCheck.Figures = PlaceWorldMeasureCheck.figures_of(body, short, refused)
	# Assert
	assert_eq(problems, PackedStringArray(), "the shipped knobs read")
	assert_almost_eq(figures.step_height, 0.3, 1e-9, "step_height is Movement's")
	assert_almost_eq(figures.riser_hold, float(knobs["knobs"]["riser_hold_widths"]) * 2.0 * figures.body_radius, 1e-9,
			"riser_hold is in body widths")
	assert_null(none, "a missing knob gives no figures")
	assert_eq(refused.size(), 1, "one line names the missing knob: %s" % [refused])


# --- QA cases ------------------------------------------------------------------------------------

func test_a_gap_whose_far_side_is_more_than_step_height_higher_is_not_listed() -> void:
	# Arrange: a 2 m gap to ground 0.5 m higher, and nothing below
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(0, 0, 0), Vector3(8, 0, 8))
	_floor(builder, Vector3(10, 0.5, 0), Vector3(18, 0.5, 8))
	# Act
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(), [_arrival("road", Vector3(2, 0, 2))])
	var flat: PlaceWorldMeasureCheck = _run(_two_floors(0.0), _figures(), [_arrival("road", Vector3(2, 0, 2))])
	# Assert
	assert_eq(check.findings, PackedStringArray(), "the higher far side is no gap")
	assert_eq(flat.findings.size(), 1, "the same gap level is listed: %s" % [flat.findings])


func test_deep_water_is_a_place_the_party_cannot_stand_and_not_a_gap() -> void:
	# Arrange: stone, 2 m of deep water, stone
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(0, 0, 0), Vector3(8, 0, 8))
	_floor(builder, Vector3(10, 0, 0), Vector3(18, 0, 8))
	builder.ground(&"deep_water")
	_floor(builder, Vector3(8, -0.5, 0), Vector3(10, -0.5, 8))
	var arrivals: Array[PlacementInfo] = [_arrival("road", Vector3(2, 0, 2)), _arrival("swim", Vector3(9, -0.5, 4))]
	# Act
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(), arrivals)
	# Assert
	var lines: String = "\n".join(check.findings)
	assert_false(lines.contains("gap"), "the water is no gap: %s" % lines)
	assert_eq(check.findings.size(), 1, "one line, the arrival in the water: %s" % lines)
	assert_true(lines.contains("arrival 'swim' stands on ground kind 'deep_water'"), "deep water cannot be stood on: %s" % lines)
	var standing: int = _standing(check)
	_collision.free_bodies()
	_collision = null
	var all_kinds: PlaceWorldMeasureCheck = PlaceWorldMeasureCheck.new(_figures())
	_collision = _made(builder)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	all_kinds.run(builder, _collision, arrivals, CELL_SIZE, _world.space, [] as Array[StringName], WADE, FALL_OUT)
	assert_eq(standing + WATER_STANDING, _standing(all_kinds),
			"the water's samples are not standing ground: %d against %d" % [standing, _standing(all_kinds)])


# --- place pipeline story 024, lead ruling 9: steep terrain rock is a wall on purpose -------------

func test_a_rock_face_of_45_degrees_touching_reached_ground_is_not_listed() -> void:
	# Arrange
	var builder: PlaceBuilder = _floor_and_ramp(RAMP_DEG, PlaceWorldMeasureCheck.ROCK_KIND)
	# Act
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(), [_arrival("road", Vector3(2, 0, 2))])
	# Assert
	assert_eq(check.findings, PackedStringArray(), "a rock face is no slope break")


func test_a_kit_ramp_of_45_degrees_touching_reached_ground_is_still_listed() -> void:
	# Arrange
	var builder: PlaceBuilder = _floor_and_ramp(RAMP_DEG, &"stone")
	# Act
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(), [_arrival("road", Vector3(2, 0, 2))])
	# Assert
	assert_eq(check.findings.size(), 1, "one line, the ramp: %s" % [check.findings])
	assert_true("\n".join(check.findings).contains("walked slope 45.0 degrees"), "the stone ramp is listed: %s"
			% [check.findings])


func test_a_kit_gap_between_stone_floors_is_still_listed() -> void:
	# Arrange
	var builder: PlaceBuilder = _gap_floors(&"stone", &"")
	# Act
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(), [_arrival("road", Vector3(2, 0, 2))])
	# Assert
	assert_eq(check.findings.size(), 1, "one line, the gap: %s" % [check.findings])
	assert_true("\n".join(check.findings).contains("gap 2.00 m wide"), "the stone gap is listed: %s" % [check.findings])


func test_a_gap_between_two_rock_edges_is_not_listed() -> void:
	# Arrange
	var builder: PlaceBuilder = _gap_floors(PlaceWorldMeasureCheck.ROCK_KIND, &"")
	# Act
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(), [_arrival("road", Vector3(2, 0, 2))])
	# Assert
	assert_eq(check.findings, PackedStringArray(), "a gap between rock faces is no gap break")


func test_a_gap_over_rock_too_steep_to_walk_is_not_listed_and_over_stone_is() -> void:
	# Arrange
	var over_rock: PlaceBuilder = _gap_floors(&"stone", PlaceWorldMeasureCheck.ROCK_KIND)
	var over_stone: PlaceBuilder = _gap_floors(&"stone", &"stone")
	# Act
	var rock_check: PlaceWorldMeasureCheck = _run(over_rock, _figures(), [_arrival("road", Vector3(2, 0, 2))])
	var stone_check: PlaceWorldMeasureCheck = _run(over_stone, _figures(), [_arrival("road", Vector3(2, 0, 2))])
	# Assert
	assert_eq(rock_check.findings, PackedStringArray(), "a gap with rock below is no gap break")
	assert_eq(stone_check.findings.size(), 1, "the gap over a steep stone face is listed: %s" % [stone_check.findings])


# --- place pipeline story 024, lead ruling 10: the "under" ray starts above the higher side --------

func test_a_gap_to_a_higher_far_side_over_a_walkable_floor_is_not_listed_and_with_nothing_below_is() -> void:
	# Arrange
	var over_floor: PlaceBuilder = _rising_gap(true)
	var over_nothing: PlaceBuilder = _rising_gap(false)
	# Act
	var floor_check: PlaceWorldMeasureCheck = _run(over_floor, _figures(), [_arrival("road", Vector3(2, 0, 2))])
	var floor_lines: String = "\n".join(floor_check.findings)
	var open_check: PlaceWorldMeasureCheck = _run(over_nothing, _figures(), [_arrival("road", Vector3(2, 0, 2))])
	var open_lines: String = "\n".join(open_check.findings)
	# Assert
	assert_false(floor_lines.contains("gap"), "the floor in the gap is ground below: %s" % floor_lines)
	assert_true(open_lines.contains("gap 2.00 m wide"), "with nothing below the gap is listed: %s" % open_lines)


# --- place pipeline story 026, lead ruling 9: a gap is listed only where a body could stand -------

func test_a_gap_between_two_ledges_too_narrow_for_the_body_is_not_listed() -> void:
	# Arrange
	var builder: PlaceBuilder = _ledge_gap(false, false)
	# Act
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(), [_arrival("road", Vector3(1, 0, 2))])
	# Assert
	assert_false("\n".join(check.findings).contains("gap"), "no body stands at either ledge: %s" % [check.findings])


func test_a_gap_from_a_floor_to_a_narrow_ledge_east_of_it_is_listed_once_from_the_floor() -> void:
	# Arrange: the floor (quad #2) is built before the ledge (quad #3); an arrival on the floor
	# reaches it (story 026 ruling 12)
	var builder: PlaceBuilder = _ledge_gap(true, false)
	# Act
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(), [_arrival("road", Vector3(1, 0, 2)),
			_arrival("west_floor", Vector3(6, LEDGE_HEIGHT, 2))])
	# Assert
	assert_eq(_gap_lines(check), 1, "one gap line: %s" % [check.findings])
	assert_true("\n".join(check.findings).contains("gap 2.00 m wide, under gap_width 3.5 m, nothing below: quad #2 edge"),
			"found from the floor's side: %s" % [check.findings])


func test_a_gap_from_a_narrow_ledge_to_a_floor_east_of_it_is_listed_once_from_the_floor() -> void:
	# Arrange: the ledge (quad #2, its slab #3) is built before the floor (quad #4); an arrival on
	# the floor reaches it (story 026 ruling 12)
	var builder: PlaceBuilder = _ledge_gap(false, true)
	# Act
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(), [_arrival("road", Vector3(1, 0, 2)),
			_arrival("east_floor", Vector3(12, LEDGE_HEIGHT, 2))])
	# Assert
	assert_eq(_gap_lines(check), 1, "one gap line: %s" % [check.findings])
	assert_true("\n".join(check.findings).contains("gap 2.00 m wide, under gap_width 3.5 m, nothing below: quad #4 edge"),
			"found from the floor's side: %s" % [check.findings])


# --- place pipeline story 026, lead ruling 12: a gap is listed only from reached ground ---------

func test_a_gap_between_two_standing_floors_no_arrival_reaches_is_not_listed() -> void:
	# Arrange: two floors wide enough for the body, `LEDGE_HEIGHT` over the arrival floor (over
	# `riser_top`), with no way up to either
	var builder: PlaceBuilder = _ledge_gap(true, true)
	# Act
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(), [_arrival("road", Vector3(1, 0, 2))])
	# Assert
	assert_true(_standing(check) > _reached(check), "the raised floors stand, unreached: %s" % [check.notes])
	assert_false("\n".join(check.findings).contains("gap"), "neither floor is reached: %s" % [check.findings])


func test_a_gap_from_a_ledge_in_a_slot_under_a_standing_top_is_not_listed() -> void:
	# Arrange
	var builder: PlaceBuilder = _slot_gap()
	# Act
	var check: PlaceWorldMeasureCheck = _run(builder, _figures(), [_arrival("road", Vector3(1, 0, 2))])
	# Assert
	assert_false("\n".join(check.findings).contains("gap"), "the slot's ledge is roofed by the block: %s"
			% [check.findings])


func test_the_terrain_proving_fixture_baked_lists_no_break_of_rule_25() -> void:
	# Arrange / Act
	var output: String = _baked_output(TERRAIN_ROOT, TERRAIN_PLACE)
	if output.is_empty():
		return
	# Assert
	assert_true(output.contains(NO_BREAKS), "the check ran and listed nothing")
	assert_false(output.contains("world measure: cell"), "no break of rule 25")


# --- AC-3 ----------------------------------------------------------------------------------------

func test_the_gate_court_baked_lists_no_break_its_fall_out_height_is_below_every_face_and_every_walkable_face_has_a_kind() -> void:
	# Arrange
	var output: String = _gate_court_output()
	if output.is_empty():
		return
	# Act
	var manifest: PlaceManifest = ResourceLoader.load(_gate_dir() + "/manifest.res", "", ResourceLoader.CACHE_MODE_IGNORE)
	# Assert
	assert_true(output.contains(NO_BREAKS), "the check ran and listed nothing")
	assert_false(output.contains("world measure: cell"), "no break of rule 25")
	assert_true(output.contains("Result: OK"), "the bake ends OK")
	if not assert_not_null(manifest, "the manifest loads"):
		return
	var lowest: float = INF
	var unnamed: int = 0
	var walkable: int = 0
	for cell: PlaceCell in manifest.cells:
		for chunk: CellChunk in cell.chunks:
			var shape: ConcavePolygonShape3D = ResourceLoader.load(chunk.path, "", ResourceLoader.CACHE_MODE_IGNORE)
			if not assert_not_null(shape, "chunk %s loads" % chunk.path):
				continue
			var faces: PackedVector3Array = shape.get_faces()
			for f: int in faces.size() / 3:
				var a: Vector3 = faces[f * 3]
				var b: Vector3 = faces[f * 3 + 1]
				var c: Vector3 = faces[f * 3 + 2]
				lowest = minf(lowest, minf(a.y, minf(b.y, c.y)))
				if absf((b - a).cross(c - a).normalized().y) > WALKABLE_Y:
					walkable += 1
					if chunk.kind_of_face(f) == &"":
						unnamed += 1
	assert_true(walkable > 0, "the court has walkable faces")
	assert_eq(unnamed, 0, "every walkable face has a kind")
	assert_true(manifest.fall_out_height < lowest, "fall_out_height %s is below the lowest face %s"
			% [manifest.fall_out_height, lowest])


# --- helpers -------------------------------------------------------------------------------------

## The AC-1 fixture, `m` its measures. A stone floor (x 0 to 30, z 0 to 20; its east strip x 24 to
## 30 built before any kind when `no_kind`); two openings between 'yard' and 'hall' in the plane
## x 5 (one `passage_width` wide, one 1.2 m wide under a lintel at `door_height`); a closed riser
## box at x 10 to 13, z 2 to 5; a ramp of `slope` degrees at x 10 to 12 from z 8; a lift part
## `platform` wide on the floor at x 16; a floor `gap` east of the east edge; a bridge deck part
## `mover_gap` north of the floor's north edge.
func _fixture(m: Dictionary) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"yard", [AABB(Vector3(-1, -1, -1), Vector3(6, 6, 22))] as Array[AABB])
	builder.room(&"hall", [AABB(Vector3(5, -1, -1), Vector3(26, 6, 22))] as Array[AABB])
	if not m["no_kind"]:
		builder.ground(&"stone")
	_floor(builder, Vector3(24, 0, 0), Vector3(30, 0, 20))
	builder.ground(&"stone")
	_floor(builder, Vector3(0, 0, 0), Vector3(24, 0, 20))
	var half: float = float(m["passage_width"]) * 0.5
	_opening_walls(builder, 10.0, half, 3.0)
	_opening(builder, 10.0, half, 1.0)
	_opening_walls(builder, 15.0, 0.6, 3.0)
	builder.box(SHADER, Vector3(4.85, m["door_height"], 14.4), Vector3(5.15, 3, 15.6), true, 0.0)
	_opening(builder, 15.0, 0.6, float(m["door_height"]) * 0.5)
	builder.box(SHADER, Vector3(10, 0, 2), Vector3(13, m["riser"], 5), true, 0.0)
	var rise: float = 2.0 * tan(deg_to_rad(float(m["slope"])))
	builder.quad(SHADER, Vector3(10, 0, 8), Vector3(12, 0, 8), Vector3(12, rise, 10), Vector3(10, rise, 10), Vector3(0, 1, -1))
	var width: float = m["platform"]
	builder.part("test/lift/small", &"lift")
	builder.box(SHADER, Vector3(16, 0, 2), Vector3(16 + width, 0.3, 2 + width), true, 0.0)
	builder.end_part()
	var gap: float = m["gap"]
	_floor(builder, Vector3(30 + gap, 0, 8), Vector3(34 + gap, 0, 12))
	var mover: float = m["mover_gap"]
	builder.part("test/bridge/deck", &"bridge")
	builder.box(SHADER, Vector3(10, -0.5, 20 + mover), Vector3(14, 0, 24 + mover), true, 0.0)
	builder.end_part()
	assert_eq(builder.errors(), PackedStringArray(), "the fixture builds")
	return builder


## Story 087's worn place on `place_seed` at `knobs`: a rampart 4.2 m high along z 10 to 11 (x 0 to 30), its top the walk the flight meets; a worn flight of 14 risers over 4.2 m,
## goings about 0.5 m, 2 m wide, rising along +x from (20, 0, 9) with its backs run into the
## rampart; worn paving over x 0 to 30, z 0 to 10, its contacts the rampart's foot and the flight's
## footprint; and corner dirt along the rampart's foot either side of the flight. `_arrivals(FIXED)`
## (at (2, 0, 2) and (20, 0, 2)) stand on the paving.
func _worn_fixture(place_seed: int, knobs: PlaceWearKnobs) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(place_seed)
	builder.room(&"outside", [AABB(Vector3(-5, -5, -5), Vector3(40, 20, 20))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.set_wear(knobs)
	builder.ground(&"stone")
	builder.box(SHADER, Vector3(0, 0, 10), Vector3(30, WORN_RISE, 11), true, 0.0)
	builder.stair(SHADER, &"flight", Vector3(20, 0, 9), Vector3.RIGHT, WORN_RISE, WORN_STEPS, WORN_GOING, 2.0, Vector3.BACK)
	var contacts: Array[Rect2] = [Rect2(0, 10, 30, 1), Rect2(20, 8, 7, 2)]
	builder.paving(SHADER, &"court", [Rect2(0, 0, 30, 10)] as Array[Rect2], [] as Array[Rect2], contacts, 0.0)
	builder.corner_dirt(&"dirt_west", PackedVector3Array([Vector3(0, 0, 10), Vector3(19.5, 0, 10)]), Vector3.FORWARD)
	builder.corner_dirt(&"dirt_east", PackedVector3Array([Vector3(27.5, 0, 10), Vector3(30, 0, 10)]), Vector3.FORWARD)
	assert_eq(builder.errors(), PackedStringArray(), "the worn fixture builds")
	return builder


## The larger of the shipped rows' figures (`PlaceBuilderFixtures.wear_knobs()`).
func _largest_knobs() -> PlaceWearKnobs:
	return PlaceBuilderFixtures.wear_knobs()


## The shipped kept row, the gate court's (story 087 lead ruling 1).
func _kept_knobs() -> PlaceWearKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceWearKnobs = PlaceWearKnobs.read_file(PlaceWearKnobs.FILE, &"kept", problems)
	assert_eq(problems, PackedStringArray(), "the kept row reads")
	return knobs


## The gate court's own seed, from its layout.
func _gate_court_seed() -> int:
	return PlaceLayout.read("res://assets/places/gate_court/layout.tscn").place_seed()


## Two 1 m wall stubs 3 m high in the plane x 5 either side of an opening `half` wide each way of z.
func _opening_walls(builder: PlaceBuilder, z: float, half: float, height: float) -> void:
	builder.box(SHADER, Vector3(4.85, 0, z - half - 1.0), Vector3(5.15, height, z - half), true, 0.0)
	builder.box(SHADER, Vector3(4.85, 0, z + half), Vector3(5.15, height, z + half + 1.0), true, 0.0)


## The opening from 'hall' to 'yard' in the plane x 5 at `z`, `half` wide and `half_up` high each way.
func _opening(builder: PlaceBuilder, z: float, half: float, half_up: float) -> void:
	var rect: OpeningRect = OpeningRect.new()
	rect.centre = Vector3(5, half_up, z)
	rect.normal = Vector3(1, 0, 0)
	rect.axis_u = Vector3(0, 0, 1)
	rect.axis_v = Vector3(0, 1, 0)
	rect.half_u = half
	rect.half_v = half_up
	builder.opening(&"hall", &"yard", rect)


## The arrivals for measures `m`: one on the floor, and a rider on the lift or beside it.
func _arrivals(m: Dictionary) -> Array[PlacementInfo]:
	var rider: Vector3 = Vector3(16.5, 0.3, 2.5) if m["arrival_on_part"] else Vector3(20, 0, 2)
	return [_arrival("road", Vector3(2, 0, 2)), _arrival("rider", rider)] as Array[PlacementInfo]


## An 8 m stone floor (x 0 to 8, z 0 to 8) and a ramp of `kind` at `degrees`, 2 m wide and 2 m
## long in plan, rising north from the floor's north edge at x 2 to 4.
func _floor_and_ramp(degrees: float, kind: StringName) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(0, 0, 0), Vector3(8, 0, 8))
	builder.ground(kind)
	var rise: float = 2.0 * tan(deg_to_rad(degrees))
	builder.quad(SHADER, Vector3(2, 0, 8), Vector3(4, 0, 8), Vector3(4, rise, 10), Vector3(2, rise, 10), Vector3(0, 1, -1))
	assert_eq(builder.errors(), PackedStringArray(), "the ramp fixture builds")
	return builder


## Two 8 m floors of `kind` 2 m apart along x at one level; when `below` is a kind, a face of it
## under the gap too steep to walk (`STEEP_BELOW_RISE` over the 2 m between the floors).
func _gap_floors(kind: StringName, below: StringName) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(kind)
	_floor(builder, Vector3(0, 0, 0), Vector3(8, 0, 8))
	_floor(builder, Vector3(10, 0, 0), Vector3(18, 0, 8))
	if below != &"":
		builder.ground(below)
		_floor(builder, Vector3(8, -1.0 - STEEP_BELOW_RISE, 0), Vector3(10, -1.0, 8))
	assert_eq(builder.errors(), PackedStringArray(), "the gap fixture builds")
	return builder


## Two 8 m stone floors 2 m apart along x, the far one `FAR_RISE` higher; when `between`, a stone
## floor fills the gap at `BETWEEN_HEIGHT`.
func _rising_gap(between: bool) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(0, 0, 0), Vector3(8, 0, 8))
	_floor(builder, Vector3(10, FAR_RISE, 0), Vector3(18, FAR_RISE, 8))
	if between:
		_floor(builder, Vector3(8, BETWEEN_HEIGHT, 0), Vector3(10, BETWEEN_HEIGHT, 8))
	assert_eq(builder.errors(), PackedStringArray(), "the rising gap fixture builds")
	return builder


## An arrival floor at y 0, and `LEDGE_HEIGHT` up a 2 m gap along x (from x 8 to 10) with nothing
## below it; on each side a 4 m stone floor open above when `west_floor` or `east_floor`, else a
## `LEDGE_DEPTH` stone ledge under a slab `LEDGE_ROOM` over it, too low for the body. West is built
## first.
func _ledge_gap(west_floor: bool, east_floor: bool) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(0, 0, 0), Vector3(3, 0, 8))
	if west_floor:
		_floor(builder, Vector3(4, LEDGE_HEIGHT, 0), Vector3(8, LEDGE_HEIGHT, 8))
	else:
		_ledge(builder, 8.0 - LEDGE_DEPTH, 8.0)
	if east_floor:
		_floor(builder, Vector3(10, LEDGE_HEIGHT, 0), Vector3(14, LEDGE_HEIGHT, 8))
	else:
		_ledge(builder, 10.0, 10.0 + LEDGE_DEPTH)
	assert_eq(builder.errors(), PackedStringArray(), "the ledge gap fixture builds")
	return builder


## A joint slot (story 026 ruling 9, the kit walls' corners): a `SLOT_LEDGE` stone ledge at
## `LEDGE_HEIGHT`, its east edge `SLOT_ROOM` short of x 8, under a block to x 8 whose standing top is `SLOT_TOP` over the ledge (within
## `step_height`) and whose underside is `SLOT_ROOM` over it; across a 2 m gap with nothing below,
## a ledge `SLOT_FAR_DROP` lower under a slab `SLOT_FAR_ROOM` over it, where no body stands.
func _slot_gap() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(0, 0, 0), Vector3(3, 0, 8))
	_floor(builder, Vector3(8.0 - SLOT_ROOM - SLOT_LEDGE, LEDGE_HEIGHT, 0), Vector3(8.0 - SLOT_ROOM, LEDGE_HEIGHT, 8))
	builder.box(SHADER, Vector3(6, LEDGE_HEIGHT + SLOT_ROOM, 0), Vector3(8, LEDGE_HEIGHT + SLOT_TOP, 8), true, 0.0)
	var far: float = LEDGE_HEIGHT - SLOT_FAR_DROP
	_floor(builder, Vector3(10, far, 0), Vector3(10.0 + LEDGE_DEPTH, far, 8))
	var top: float = far + SLOT_FAR_ROOM
	builder.quad(SHADER, Vector3(10, top, 0), Vector3(10.0 + LEDGE_DEPTH, top, 0), Vector3(10.0 + LEDGE_DEPTH, top, 8),
			Vector3(10, top, 8), Vector3.DOWN)
	assert_eq(builder.errors(), PackedStringArray(), "the slot gap fixture builds")
	return builder


## How many of `check`'s lines are gaps.
func _gap_lines(check: PlaceWorldMeasureCheck) -> int:
	var count: int = 0
	for line: String in check.findings:
		if line.contains(": gap "):
			count += 1
	return count


## A stone ledge from `x0` to `x1` at `LEDGE_HEIGHT`, 8 m along z, under a down-facing slab
## `LEDGE_ROOM` over it.
func _ledge(builder: PlaceBuilder, x0: float, x1: float) -> void:
	_floor(builder, Vector3(x0, LEDGE_HEIGHT, 0), Vector3(x1, LEDGE_HEIGHT, 8))
	var top: float = LEDGE_HEIGHT + LEDGE_ROOM
	builder.quad(SHADER, Vector3(x0, top, 0), Vector3(x1, top, 0), Vector3(x1, top, 8), Vector3(x0, top, 8),
			Vector3.DOWN)


## Two 8 m stone floors 2 m apart, the far one `rise` higher.
func _two_floors(rise: float) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.ground(&"stone")
	_floor(builder, Vector3(0, 0, 0), Vector3(8, 0, 8))
	_floor(builder, Vector3(10, rise, 0), Vector3(18, rise, 8))
	return builder


## Runs the check on `builder` with `figures` and `arrivals` in a scratch world.
func _run(builder: PlaceBuilder, figures: PlaceWorldMeasureCheck.Figures, arrivals: Array[PlacementInfo]) -> PlaceWorldMeasureCheck:
	if _collision != null:
		_collision.free_bodies()
	_collision = _made(builder)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	var check: PlaceWorldMeasureCheck = PlaceWorldMeasureCheck.new(figures)
	check.run(builder, _collision, arrivals, CELL_SIZE, _world.space, CANNOT_STAND, WADE, FALL_OUT)
	return check


## The shipped figures, with `step_height` changed when `step_height` is above 0.
func _figures(step_height: float = 0.0) -> PlaceWorldMeasureCheck.Figures:
	var body: Dictionary = (_json("res://assets/data/movement/movement_tuning.json")["knobs"] as Dictionary).duplicate()
	if step_height > 0.0:
		body["step_height"] = step_height
	var problems: PackedStringArray = PackedStringArray()
	var figures: PlaceWorldMeasureCheck.Figures = PlaceWorldMeasureCheck.figures_of(body,
			_json(PlaceWorldMeasureCheck.KNOBS_FILE), problems)
	assert_eq(problems, PackedStringArray(), "the figures read")
	return figures


func _json(path: String) -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert_true(data is Dictionary, "%s parses" % path)
	return data if data is Dictionary else {}


func _made(builder: PlaceBuilder) -> PlaceCollisionBake:
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = PlaceWeld.weld(triangles)
	PlaceCellCut.cut(mesh, CELL_SIZE)
	var count: int = mesh.corners.size()
	mesh.corner_share.resize(count)
	mesh.corner_sky.resize(count)
	mesh.corner_sun.resize(count)
	var collision: PlaceCollisionBake = PlaceCollisionBake.new(CELL_SIZE, CHUNK_MAX, TRIANGLES_MAX,
			PlaceBuilderFixtures.ground_kinds())
	collision.build(mesh, triangles)
	return collision


## A floor from `lo` to `hi` (corners in x and z, `lo.y` and `hi.y` its two edges' heights along x).
func _floor(builder: PlaceBuilder, lo: Vector3, hi: Vector3) -> void:
	builder.quad(SHADER, Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, hi.y, hi.z),
			Vector3(lo.x, lo.y, hi.z), Vector3.UP)


func _arrival(id: String, at: Vector3) -> PlacementInfo:
	var info: PlacementInfo = PlacementInfo.new()
	info.id = id
	info.kind = &"arrival"
	info.arrival = true
	info.transform = Transform3D(Basis.IDENTITY, at)
	return info


## How many standing samples `check`'s note counts.
func _standing(check: PlaceWorldMeasureCheck) -> int:
	for line: String in check.notes:
		if line.contains(" standing, "):
			return int(line.get_slice(" standing, ", 0).get_slice(", ", 1))
	return -1


## How many reached samples `check`'s note counts.
func _reached(check: PlaceWorldMeasureCheck) -> int:
	for line: String in check.notes:
		if line.contains(" reached from "):
			return int(line.get_slice(" reached from ", 0).get_slice(" standing, ", 1))
	return -1


func _gate_dir() -> String:
	return GATE_ROOT + "/" + GATE_PLACE


## The gate court baked by a second engine process into `user://`; "" (failing) when it failed.
func _gate_court_output() -> String:
	return _baked_output(GATE_ROOT, GATE_PLACE)


## `place` baked by a second engine process into `root` under `user://`; "" (failing) when it failed.
func _baked_output(root: String, place: String) -> String:
	var dir: String = root + "/" + place
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root))
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", place, "--out", dir]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	var text: String = "\n".join(out)
	if code != 0 or not FileAccess.file_exists(dir + "/manifest.res"):
		fail("the %s bake failed (%d):\n%s" % [place, code, text])
		return ""
	return text
