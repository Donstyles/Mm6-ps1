## Party movement story 016: the world's measure, checked on a built place (party-movement-and-camera.md
## rule 25 and AC-27; `PlaceWorldMeasureCheck`). AC-1: a fixture with one of each break lists each
## once, naming the cell, the position and the rule broken, and the same fixture fixed lists nothing.
## AC-2: each figure exactly at its limit passes, and `step_height` 0.3 (through `figures_of`, no
## file written) lists the 0.40 m riser. AC-3: the gate court baked (a second engine process, as
## the owner bakes, into `user://`) lists no break, its `fall_out_height` is below every collision
## face and every walkable face has a kind. QA: a gap whose far side is more than `step_height`
## higher is no gap; deep water is a place the party cannot stand, not a gap.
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
## The deep water's samples that would be standing ground were it not `cannot_stand`: it lies
## 0.5 m below the stone, so the body (from `step_height` up, 0.4 m across) clears the stone's
## edges over its middle 1 m only: 4 columns of 32 at `sample_step` 0.25 m.
const WATER_STANDING: int = 4 * 32
## Decision 6's walkable ground: normal y above this.
const WALKABLE_Y: float = 0.5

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


func _gate_dir() -> String:
	return GATE_ROOT + "/" + GATE_PLACE


## The gate court baked by a second engine process into `user://`; "" (failing) when it failed.
func _gate_court_output() -> String:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(GATE_ROOT))
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", GATE_PLACE, "--out", _gate_dir()]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	var text: String = "\n".join(out)
	if code != 0 or not FileAccess.file_exists(_gate_dir() + "/manifest.res"):
		fail("the gate court bake failed (%d):\n%s" % [code, text])
		return ""
	return text
