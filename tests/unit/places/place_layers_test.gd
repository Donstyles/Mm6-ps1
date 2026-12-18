## Place pipeline story 020: a place script stacks layers (`builder.layer`) and joins them
## (`builder.join`: stairs, shaft, lift, drop, ladder, far-side gate, shortcut); the bake builds the
## route graph from the party's rule-25 navigation (`PlaceRouteGraph`) and reports the joins, the
## loops, the one-way joins and the reach from the arrival, failing on a join end with no walkable
## floor within 0.5 m, an unreachable layer that is not sealed, and a road under a bridge with less
## than rule 25's 2.0 m (ADR-0001 Amendment 2026-12-14 (b); lead rulings 1, 2 and 4 to 8 of 2026-12-14).
##
## The navigation meshes here are made by hand (`_mesh`), so the graph is tested without a bake;
## one test bakes a road under a bridge for real to see its navigation unbroken.
extends "res://tests/support/test_case.gd"

## The cell's side, as the bake's data gives it.
const CELL: float = 64.0
## The data's safe fall (`hits_tuning.json`), handed in as the step hands it.
const SAFE_FALL: float = 3.0
## `safe_fall` as `assets/data/hits/hits_tuning.json` ships it.
const SHIPPED_SAFE_FALL: float = 3.0
## The three stacked layers of the fixture: a drop from the top to the bottom is within the safe fall.
const LOW: float = 0.0
const MID: float = 1.25
const HIGH: float = 2.5
## Rule 25's head room (party-movement-and-camera.md): the boundary the clearance check holds to.
const HEAD_ROOM: float = 2.0
## A real overhang: a floor this far under a slab (ruling 20 of story 090).
const OVERHANG: float = 1.0
## A roof over the step fixture, its ceiling this high.
const ROOF: float = 5.0
## The join end's reach to walkable floor (the story's 0.5 m), and a step either side of it.
const END_REACH: float = 0.5
const JUST_IN: float = 0.45
const JUST_OUT: float = 0.6
## The shader a ladder is drawn with in the builder tests.
const SHADER: StringName = &"spatial_env_baked"


# --- the route graph ----------------------------------------------------------------------------

func test_three_layers_joined_by_a_stair_a_lift_and_a_drop_count_one_loop_and_list_the_drop_one_way() -> void:
	var graph: PlaceRouteGraph = _graph(_three_layers(), _three_joins(), false)
	graph.check_reach(_arrivals())
	assert_eq(graph.errors, PackedStringArray(), "no fault")
	assert_eq(graph.area_count, 3, "one area a layer")
	assert_eq(graph.join_edges(), 3, "the stair, the lift and the drop are edges")
	assert_eq(graph.walk_contacts(), 0, "the stair is the walked contact between low and mid, not a second edge")
	assert_eq(graph.loops, 1, "ruling 5: low, mid, high and back to low, every join both ways, is one loop")
	assert_eq(graph.two_way_loops, 0, "two-way edges alone make no cycle")
	assert_eq(graph.one_way_joins, PackedInt32Array([2]), "the drop is listed as one way")
	assert_eq(graph.layers_reached(), PackedByteArray([1, 1, 1]), "every layer is reached from the arrival")
	var joins: Array[JoinInfo] = graph.joins()
	assert_true(joins[2].one_way, "the drop's record is one way")
	assert_almost_eq(joins[2].fall, HIGH - LOW, 1e-6, "its fall")
	assert_eq(joins[1].layer_a, &"mid", "the lift's foot is on mid")
	assert_eq(joins[1].layer_b, &"high", "its head on high")


func test_a_join_end_with_no_walkable_floor_within_half_a_metre_fails_naming_the_join_and_mark() -> void:
	var joins: Array = _three_joins()
	joins[0][3] = Vector3(19.0, MID + JUST_OUT, 2.0)
	var graph: PlaceRouteGraph = _graph(_three_layers(), joins, false)
	assert_eq(graph.errors.size(), 1, str(graph.errors))
	if graph.errors.size() == 1:
		assert_true(graph.errors[0].contains("join #1 stairs") and graph.errors[0].contains("'stair_top'")
				and graph.errors[0].contains("0.5 m") and graph.errors[0].contains("a body's radius in"), graph.errors[0])


func test_a_join_end_just_within_half_a_metre_of_floor_is_found() -> void:
	var joins: Array = _three_joins()
	joins[0][3] = Vector3(19.0, MID + JUST_IN, 2.0)
	var graph: PlaceRouteGraph = _graph(_three_layers(), joins, false)
	assert_eq(graph.errors, PackedStringArray(), "0.45 m above the floor is within reach")


func test_a_layer_with_no_route_from_the_arrival_fails_naming_it() -> void:
	var joins: Array = _three_joins()
	joins.remove_at(1)
	joins.remove_at(1)
	var graph: PlaceRouteGraph = _graph(_three_layers(), joins, false)
	graph.check_reach(_arrivals())
	assert_eq(graph.errors.size(), 1, str(graph.errors))
	if graph.errors.size() == 1:
		assert_true(graph.errors[0].contains("layer 'high'") and graph.errors[0].contains("'arrive'"), graph.errors[0])


func test_a_sealed_layer_reached_once_its_part_is_open_passes() -> void:
	var layers: Array = _three_layers()
	layers[2][2] = &"vault_door"
	var joins: Array = _three_joins()
	joins[1] = [&"far_side_gate", &"vault_in", &"vault_out", Vector3(35.0, HIGH, 8.0), Vector3(20.0, MID, 8.0), &"vault_door"]
	joins.remove_at(2)
	var graph: PlaceRouteGraph = _graph(layers, joins, false)
	graph.check_reach(_arrivals())
	assert_eq(graph.errors, PackedStringArray(), "sealed, and opened from its part")


func test_a_sealed_layer_not_reached_even_with_its_part_open_fails_naming_it() -> void:
	var layers: Array = _three_layers()
	layers[2][2] = &"vault_door"
	var joins: Array = _three_joins()
	joins.remove_at(1)
	joins.remove_at(1)
	var graph: PlaceRouteGraph = _graph(layers, joins, false)
	graph.check_reach(_arrivals())
	assert_eq(graph.errors.size(), 1, str(graph.errors))
	if graph.errors.size() == 1:
		assert_true(graph.errors[0].contains("layer 'high'") and graph.errors[0].contains("'vault_door'"), graph.errors[0])


func test_a_far_side_gate_lacks_its_edge_from_the_near_side_until_open_and_has_it_from_the_far_side() -> void:
	var joins: Array = _three_joins()
	joins[1] = [&"far_side_gate", &"gate_far", &"gate_near", Vector3(35.0, HIGH, 8.0), Vector3(20.0, MID, 8.0), &"gate_leaf"]
	joins.remove_at(2)
	var graph: PlaceRouteGraph = _graph(_three_layers(), joins, false)
	var near: int = graph.area_at(Vector3(20.0, MID, 8.0))
	var far: int = graph.area_at(Vector3(35.0, HIGH, 8.0))
	assert_true(near >= 0 and far >= 0 and near != far, "two areas")
	if near < 0 or far < 0:
		return
	var none: Array[StringName] = []
	var leaf: Array[StringName] = [&"gate_leaf"]
	assert_eq(graph.reach(PackedInt32Array([near]), none)[far], 0, "from the near side, shut: no edge")
	assert_eq(graph.reach(PackedInt32Array([near]), leaf)[far], 1, "from the near side, open: the edge")
	assert_eq(graph.reach(PackedInt32Array([far]), none)[near], 1, "from the far side: the edge")
	assert_true(graph.joins()[1].one_way, "listed one way while shut")


func test_a_ladder_is_a_route_edge_only_while_ladders_traversable_is_true() -> void:
	var joins: Array = _three_joins()
	joins[1] = [&"ladder", &"ladder_foot", &"ladder_head", Vector3(20.0, MID, 8.0), Vector3(35.0, HIGH, 8.0), &""]
	joins.remove_at(2)
	var off: PlaceRouteGraph = _graph(_three_layers(), joins, false)
	off.check_reach(_arrivals())
	assert_false(off.joins()[1].traversable, "off: not traversable")
	assert_eq(off.layers_reached()[2], 0, "off: high is not reached by the ladder")
	var on: PlaceRouteGraph = _graph(_three_layers(), joins, true)
	on.check_reach(_arrivals())
	assert_true(on.joins()[1].traversable, "on: traversable")
	assert_eq(on.errors, PackedStringArray(), "on: every layer reached")


func test_a_drop_past_the_safe_fall_fails_naming_the_join_and_its_fall() -> void:
	var graph: PlaceRouteGraph = PlaceRouteGraph.new(_layers_of(_three_layers(), _three_joins()), false, HIGH - LOW - 0.5)
	graph.build(_three_meshes(), CELL)
	assert_eq(graph.errors.size(), 1, str(graph.errors))
	if graph.errors.size() == 1:
		assert_true(graph.errors[0].contains("join #3 drop") and graph.errors[0].contains("2.50 m")
				and graph.errors[0].contains("safe_fall"), graph.errors[0])


func test_a_drop_whose_far_end_is_not_lower_fails() -> void:
	var joins: Array = _three_joins()
	joins[2] = [&"drop", &"ledge", &"pit", Vector3(5.0, LOW, 8.0), Vector3(32.0, HIGH, 5.0), &""]
	var graph: PlaceRouteGraph = _graph(_three_layers(), joins, false)
	assert_eq(graph.errors.size(), 1, str(graph.errors))
	if graph.errors.size() == 1:
		assert_true(graph.errors[0].contains("join #3 drop") and graph.errors[0].contains("not below"), graph.errors[0])


func test_a_walked_join_whose_ends_no_walkable_floor_joins_fails() -> void:
	var joins: Array = _three_joins()
	joins[1] = [&"stairs", &"false_foot", &"false_head", Vector3(20.0, MID, 8.0), Vector3(35.0, HIGH, 8.0), &""]
	var graph: PlaceRouteGraph = _graph(_three_layers(), joins, false)
	assert_eq(graph.errors.size(), 1, str(graph.errors))
	if graph.errors.size() == 1:
		assert_true(graph.errors[0].contains("join #2 stairs") and graph.errors[0].contains("no walkable floor joins"), graph.errors[0])


func test_two_stairs_between_the_same_layers_count_one_two_way_loop() -> void:
	var joins: Array = _three_joins()
	joins.append([&"stairs", &"second_foot", &"second_head", Vector3(5.0, LOW, 8.0), Vector3(19.0, MID, 8.0), &""])
	var graph: PlaceRouteGraph = _graph(_three_layers(), joins, false)
	assert_eq(graph.errors, PackedStringArray(), "no fault")
	assert_eq(graph.two_way_loops, 1, "two stairs from low to mid: one cycle")
	assert_eq(graph.loops, 2, "with the drop back from high: two")


func test_floor_meeting_across_a_cell_border_is_one_area() -> void:
	var meshes: Dictionary[Vector2i, NavigationMesh] = {
		Vector2i(0, 0): _mesh([_rect(60.0, 0.0, 64.0, 4.0, LOW)]),
		Vector2i(1, 0): _mesh([_rect(64.0, 0.0, 68.0, 1.5, LOW), _rect(64.0, 1.5, 68.0, 4.0, LOW)]),
	}
	var graph: PlaceRouteGraph = PlaceRouteGraph.new(_layers_of([], []), false, SAFE_FALL)
	graph.build(meshes, CELL)
	assert_eq(graph.area_count, 1, "the border joins them")


func test_the_report_names_the_layers_joins_loops_one_way_joins_and_reach() -> void:
	var graph: PlaceRouteGraph = _graph(_three_layers(), _three_joins(), false)
	graph.check_reach(_arrivals())
	var text: String = "\n".join(graph.lines)
	for start: String in ["layers: 3 declared", "route graph: 3 walkable areas", "join #1 stairs", "join #3 drop",
			"loops: 1, every join taken both ways (0 of two-way edges alone)", "one-way joins: #3 drop", "reach: from arrival 'arrive'"]:
		assert_true(text.contains(start), "the report holds '%s':\n%s" % [start, text])


func test_the_same_sources_give_the_same_report() -> void:
	var first: PlaceRouteGraph = _graph(_three_layers(), _three_joins(), false)
	first.check_reach(_arrivals())
	var second: PlaceRouteGraph = _graph(_three_layers(), _three_joins(), false)
	second.check_reach(_arrivals())
	assert_eq(second.lines, first.lines, "deterministic")


# --- clearance under a bridge -------------------------------------------------------------------

func test_a_road_under_a_bridge_with_less_than_two_metres_fails_naming_both() -> void:
	var errors: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = PackedStringArray()
	PlaceRouteGraph.clearance(_road_and_bridge(HEAD_ROOM - 0.2, true), _floors([LOW, HEAD_ROOM + 0.3]), errors, lines)
	assert_eq(errors.size(), 1, str(errors))
	if errors.size() == 1:
		assert_true(errors[0].contains("road #1") and errors[0].contains("bridge #1") and errors[0].contains("1.80 m"), errors[0])


func test_a_road_under_a_bridge_with_exactly_two_metres_passes() -> void:
	var errors: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = PackedStringArray()
	PlaceRouteGraph.clearance(_road_and_bridge(HEAD_ROOM, true), _floors([LOW, HEAD_ROOM + 0.5]), errors, lines)
	assert_eq(errors, PackedStringArray(), "2.0 m is enough")
	assert_eq(lines.size(), 1, str(lines))
	if lines.size() == 1:
		assert_true(lines[0].contains("least 2.00 m"), lines[0])


func test_a_bridge_with_no_underside_of_its_own_fails_naming_both() -> void:
	var errors: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = PackedStringArray()
	PlaceRouteGraph.clearance(_road_and_bridge(HEAD_ROOM + 0.5, false), _floors([LOW, HEAD_ROOM + 0.5]), errors, lines)
	assert_eq(errors.size(), 1, str(errors))
	if errors.size() == 1:
		assert_true(errors[0].contains("road #1") and errors[0].contains("bridge #1") and errors[0].contains("no underside"), errors[0])


func test_a_step_whose_two_floors_share_an_edge_line_passes() -> void:
	var errors: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = PackedStringArray()
	PlaceRouteGraph.clearance(_step(), _floors([LOW, MID]), errors, lines)
	assert_eq(errors, PackedStringArray(), "the higher floor meets the lower along one line and stands over none of it")


func test_a_step_under_a_roof_reads_the_roof_not_the_higher_floor_s_edge() -> void:
	var errors: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = PackedStringArray()
	var triangles: Array[BuilderTriangle] = _step()
	triangles.append_array(_quad(Vector3(0, ROOF, 0), Vector3(20, ROOF, 0), Vector3(20, ROOF, 4), Vector3(0, ROOF, 4), Vector3.DOWN, &"ceiling"))
	triangles.append_array(_quad(Vector3(0, ROOF + 0.5, 0), Vector3(20, ROOF + 0.5, 0), Vector3(20, ROOF + 0.5, 4), Vector3(0, ROOF + 0.5, 4), Vector3.UP, &"roof"))
	PlaceRouteGraph.clearance(triangles, _floors([LOW, MID, ROOF + 0.5]), errors, lines)
	assert_eq(errors, PackedStringArray(), "the higher floor's edge is not over the lower floor; the ceiling is")


func test_a_floor_one_metre_under_a_slab_still_fails_naming_both() -> void:
	var errors: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = PackedStringArray()
	PlaceRouteGraph.clearance(_road_and_bridge(OVERHANG, true), _floors([LOW, OVERHANG + 0.5]), errors, lines)
	assert_eq(errors.size(), 1, str(errors))
	if errors.size() == 1:
		assert_true(errors[0].contains("road #1") and errors[0].contains("bridge #1") and errors[0].contains("1.00 m"), errors[0])


func test_a_road_under_a_solid_bridge_keeps_its_navigation_unbroken() -> void:
	var nav: PlaceNavBake = PlaceNavBake.new()
	nav.cell_size = 0.25
	nav.cell_height = 0.125
	var triangles: Array[BuilderTriangle] = _road_and_bridge(HEAD_ROOM + 0.5, true)
	var mesh: NavigationMesh = nav.bake_cell(PlaceNavBake.ground_faces(triangles), Vector2i(0, 0), CELL, PlaceRule25Report.body())
	var graph: PlaceRouteGraph = PlaceRouteGraph.new(_layers_of([], []), false, SAFE_FALL)
	graph.build({Vector2i(0, 0): mesh} as Dictionary[Vector2i, NavigationMesh], CELL)
	var west: int = graph.area_at(Vector3(2.0, LOW, 2.0))
	var east: int = graph.area_at(Vector3(18.0, LOW, 2.0))
	assert_true(west >= 0, "the road's west end is walkable")
	assert_eq(east, west, "the road runs on under the bridge")


# --- the builder --------------------------------------------------------------------------------

func test_a_join_of_an_unknown_kind_is_refused_naming_it() -> void:
	var builder: PlaceBuilder = _builder()
	builder.join(&"rope", &"foot", &"head")
	assert_eq(builder.errors().size(), 1, str(builder.errors()))
	if builder.errors().size() == 1:
		assert_true(builder.errors()[0].contains("join #1") and builder.errors()[0].contains("'rope'"), builder.errors()[0])


func test_a_lift_needs_a_part_and_a_stair_takes_none() -> void:
	var builder: PlaceBuilder = _builder()
	builder.join(&"lift", &"foot", &"head")
	builder.join(&"stairs", &"foot", &"head", &"cage")
	assert_eq(builder.errors().size(), 2, str(builder.errors()))


func test_a_join_or_a_sealed_layer_naming_a_part_never_built_fails_the_check() -> void:
	var builder: PlaceBuilder = _builder()
	builder.layer(&"vault", HIGH, &"vault_door")
	builder.join(&"lift", &"foot", &"head", &"cage")
	var problems: PackedStringArray = builder.check()
	assert_eq(problems.size(), 2, str(problems))
	var text: String = "\n".join(problems)
	assert_true(text.contains("'cage'") and text.contains("'vault_door'"), text)


func test_a_layer_named_twice_is_refused() -> void:
	var builder: PlaceBuilder = _builder()
	builder.layer(&"town", LOW)
	builder.layer(&"town", MID)
	assert_eq(builder.errors().size(), 1, str(builder.errors()))


func test_a_ladder_join_is_built_as_geometry_and_a_climb_placement() -> void:
	var builder: PlaceBuilder = _builder()
	builder.room(&"outside", [AABB(Vector3(-10, -10, -10), Vector3(20, 20, 20))], Color(0, 0, 0, 0), true)
	builder.join(&"ladder", &"foot", &"head")
	assert_eq(builder.errors(), PackedStringArray(), "accepted")
	var made: int = 0
	for tri: BuilderTriangle in builder.triangles():
		if tri.call_label() == "join #1":
			made += 1
	assert_true(made > 0, "the ladder's rails and rungs are drawn")
	assert_eq(builder.climbs().size(), 1, "one climb placement")
	if builder.climbs().size() == 1:
		assert_eq(builder.climbs()[0].kind, &"climb", "its kind")
		assert_eq(builder.climbs()[0].transform.origin, _marks()[&"foot"].origin, "at the ladder's foot")
	assert_eq(builder.joins().size(), 1, "the join is recorded")


# --- the knob and the manifest ------------------------------------------------------------------

func test_ladders_traversable_is_off_in_the_shipped_bake_data() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceBakeKnobs = PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped file reads")
	if knobs != null:
		assert_false(knobs.ladders_traversable, "off until Party movement has a climb rule")


func test_a_ladders_traversable_that_is_not_true_or_false_is_refused() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var row: Dictionary = {"cell_size": 64, "collision_chunk_max": 2500, "place_collision_triangles_max": 1000000,
			"cold_bake_budget_seconds": 60, "cold_bake_warn_percent": 80, "ladders_traversable": 1, "place_pieces_max": 4096,
			"puzzle_states_max": 1000000, "blend_width": 1.5,
			"water_alpha_shallow": 0.35, "water_alpha_deep": 0.85, "water_alpha_depth": 1.0, "water_tile_metres": 2.5, "water_alpha_shore_depth": 0.08,
			"sky_haze_gap_max": 12, "sky_dome_margin": 200.0}
	assert_null(PlaceBakeKnobs.from_dict(row, problems))
	assert_eq(problems.size(), 1, str(problems))
	if problems.size() == 1:
		assert_true(problems[0].contains("'ladders_traversable'"), problems[0])


func test_the_manifest_holds_joins_typed_as_join_info() -> void:
	var manifest: PlaceManifest = PlaceManifest.new()
	assert_eq(manifest.joins.get_typed_script(), JoinInfo, "typed JoinInfo")


func test_the_manifest_writer_writes_the_joins_and_appends_the_climbs_to_the_placements() -> void:
	var graph: PlaceRouteGraph = _graph(_three_layers(), _three_joins(), false)
	var builder: PlaceBuilder = _builder()
	builder.join(&"ladder", &"foot", &"head")
	var placements: Array[PlacementInfo] = _arrivals()
	var context: BakeContext = BakeContext.new()
	var step: _Writes = _Writes.new()
	context.begin(step)
	context.write(&"placements", placements)
	context.write(&"joins", graph.joins())
	context.write(&"climbs", builder.climbs())
	var manifest: PlaceManifest = PlaceManifestWriter.manifest_of(context)
	assert_eq(manifest.joins.size(), 3, "the three joins")
	assert_eq(manifest.placements.size(), 2, "the arrival and the climb")
	if manifest.placements.size() == 2:
		assert_eq(manifest.placements[1].kind, &"climb", "the climb comes after the snapped placements")
	assert_eq(placements.size(), 1, "the snapped placements written by the step are left as they were")


# --- the bake step ------------------------------------------------------------------------------

func test_the_routes_step_runs_after_the_world_measure_and_before_the_haze_cuts() -> void:
	var at: int = PlaceBake.ORDER.find(&"routes")
	assert_eq(PlaceBake.ORDER[at - 1], &"world_measure", "after world_measure")
	assert_eq(PlaceBake.ORDER[at + 1], &"haze_cuts", "before the haze cuts (route_reach moved after route_classes: story 081 lead ruling 1, story 069)")
	assert_eq(PlaceBake.check_order(PlaceBake.steps()), PackedStringArray(), "every key it reads is written earlier")


func test_the_routes_step_reads_safe_fall_from_the_hits_data() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var fall: float = PlaceBakeSteps.StepRoutes.read_safe_fall(PlaceBakeSteps.StepRoutes.DATA_ROOT, problems)
	assert_eq(problems, PackedStringArray(), "the shipped file reads")
	assert_almost_eq(fall, SHIPPED_SAFE_FALL, 1e-6, "hits_tuning.json's safe_fall")


# --- fixtures -----------------------------------------------------------------------------------

## A step that may write what the manifest writer reads from the routes and snap steps.
class _Writes:
	extends BakeStep

	func step_name() -> StringName:
		return &"test_writes"

	func outputs() -> Array[StringName]:
		return [&"placements", &"joins", &"climbs"] as Array[StringName]


## The three layers: name, floor_y, opens_from.
func _three_layers() -> Array:
	return [[&"low", LOW, &""], [&"mid", MID, &""], [&"high", HIGH, &""]]


## The stair (low to mid), the lift (mid to high) and the drop (high back to low): kind, mark a,
## mark b, a, b, part.
func _three_joins() -> Array:
	return [
		[&"stairs", &"stair_foot", &"stair_top", Vector3(5.0, LOW, 2.0), Vector3(19.0, MID, 2.0), &""],
		[&"lift", &"lift_foot", &"lift_head", Vector3(20.0, MID, 8.0), Vector3(35.0, HIGH, 8.0), &"lift_cage"],
		[&"drop", &"ledge", &"pit", Vector3(32.0, HIGH, 5.0), Vector3(5.0, LOW, 8.0), &""],
	]


## Low floor (x 0 to 10), a ramp (x 10 to 14) up to mid (x 14 to 24), and high apart (x 30 to 40).
func _three_meshes() -> Dictionary[Vector2i, NavigationMesh]:
	var ramp: PackedVector3Array = PackedVector3Array([Vector3(10, LOW, 0), Vector3(14, MID, 0), Vector3(14, MID, 4), Vector3(10, LOW, 4)])
	return {Vector2i(0, 0): _mesh([_rect(0.0, 0.0, 10.0, 4.0, LOW), _rect(0.0, 4.0, 10.0, 10.0, LOW), ramp,
			_rect(14.0, 0.0, 24.0, 4.0, MID), _rect(14.0, 4.0, 24.0, 10.0, MID), _rect(30.0, 0.0, 40.0, 10.0, HIGH)])}


func _arrivals() -> Array[PlacementInfo]:
	var arrival: PlacementInfo = PlacementInfo.new()
	arrival.id = "arrive"
	arrival.kind = &"arrival"
	arrival.arrival = true
	arrival.transform = Transform3D(Basis(), Vector3(2.0, LOW, 2.0))
	return [arrival]


func _layers_of(layers: Array, joins: Array) -> PlaceLayers:
	var out: PlaceLayers = PlaceLayers.new()
	for row: Array in layers:
		assert_eq(out.add_layer(row[0], row[1], row[2]), "", "layer %s" % row[0])
	for row: Array in joins:
		assert_eq(out.add_join(row[0], row[1], row[2], Transform3D(Basis(), row[3]), Transform3D(Basis(), row[4]), row[5]), "",
				"join %s" % row[0])
	return out


func _graph(layers: Array, joins: Array, ladders: bool) -> PlaceRouteGraph:
	var graph: PlaceRouteGraph = PlaceRouteGraph.new(_layers_of(layers, joins), ladders, SAFE_FALL)
	graph.build(_three_meshes(), CELL)
	return graph


func _floors(values: Array) -> PackedFloat64Array:
	return PackedFloat64Array(values)


## A flat rectangle at height `y`, its corners going round.
func _rect(x0: float, z0: float, x1: float, z1: float, y: float) -> PackedVector3Array:
	return PackedVector3Array([Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)])


## A navigation mesh of `polygons`, corners at one place shared, as the engine's are.
func _mesh(polygons: Array) -> NavigationMesh:
	var mesh: NavigationMesh = NavigationMesh.new()
	var vertices: PackedVector3Array = PackedVector3Array()
	var index: Dictionary[Vector3, int] = {}
	var rows: Array[PackedInt32Array] = []
	for polygon: PackedVector3Array in polygons:
		var row: PackedInt32Array = PackedInt32Array()
		for p: Vector3 in polygon:
			if not index.has(p):
				index[p] = vertices.size()
				vertices.append(p)
			row.append(index[p])
		rows.append(row)
	mesh.set_vertices(vertices)
	for row: PackedInt32Array in rows:
		mesh.add_polygon(row)
	return mesh


## A road (x 0 to 20, z 0 to 4, at 0) under a bridge (x 8 to 12, z -2 to 6) whose underside is
## `under` high: a slab 0.5 m thick when `solid`, else only its deck, facing up.
func _road_and_bridge(under: float, solid: bool) -> Array[BuilderTriangle]:
	var out: Array[BuilderTriangle] = []
	out.append_array(_quad(Vector3(0, LOW, 0), Vector3(20, LOW, 0), Vector3(20, LOW, 4), Vector3(0, LOW, 4), Vector3.UP, &"road"))
	var top: float = under + (0.5 if solid else 0.0)
	out.append_array(_quad(Vector3(8, top, -2), Vector3(12, top, -2), Vector3(12, top, 6), Vector3(8, top, 6), Vector3.UP, &"bridge"))
	if solid:
		out.append_array(_quad(Vector3(8, under, -2), Vector3(12, under, -2), Vector3(12, under, 6), Vector3(8, under, 6), Vector3.DOWN, &"bridge"))
		out.append_array(_quad(Vector3(8, under, -2), Vector3(8, top, -2), Vector3(8, top, 6), Vector3(8, under, 6), Vector3.LEFT, &"bridge"))
		out.append_array(_quad(Vector3(12, under, -2), Vector3(12, top, -2), Vector3(12, top, 6), Vector3(12, under, 6), Vector3.RIGHT, &"bridge"))
	return out


## A step: a lower floor (x 0 to 10, z 0 to 4, at `LOW`), a riser at x 10 facing the lower floor,
## and a higher floor (x 10 to 20, at `MID`), so the two floors share the edge line x 10 in plan.
func _step() -> Array[BuilderTriangle]:
	var out: Array[BuilderTriangle] = []
	out.append_array(_quad(Vector3(0, LOW, 0), Vector3(10, LOW, 0), Vector3(10, LOW, 4), Vector3(0, LOW, 4), Vector3.UP, &"low"))
	out.append_array(_quad(Vector3(10, LOW, 0), Vector3(10, MID, 0), Vector3(10, MID, 4), Vector3(10, LOW, 4), Vector3.LEFT, &"riser"))
	out.append_array(_quad(Vector3(10, MID, 0), Vector3(20, MID, 0), Vector3(20, MID, 4), Vector3(10, MID, 4), Vector3.UP, &"high"))
	return out


## Two triangles of the quad a, b, c, d, wound so their fronts face `toward` (the builder's order),
## as call `call_name` #1 made them.
func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, toward: Vector3, call_name: StringName) -> Array[BuilderTriangle]:
	var across: Vector3 = (b - a).cross(d - a) + (d - c).cross(b - c)
	if across.dot(toward) < 0.0:
		var swap: Vector3 = b
		b = d
		d = swap
	return [_tri(a, c, b, call_name), _tri(a, d, c, call_name)]


func _tri(a: Vector3, b: Vector3, c: Vector3, call_name: StringName) -> BuilderTriangle:
	var tri: BuilderTriangle = BuilderTriangle.new()
	tri.a = a
	tri.b = b
	tri.c = c
	tri.shader = SHADER
	tri.call_name = call_name
	tri.call_number = 1
	return tri


## The marks a builder test reads: a ladder's foot and head.
func _marks() -> Dictionary[StringName, Transform3D]:
	return {&"foot": Transform3D(Basis(), Vector3(0, LOW, 0)), &"head": Transform3D(Basis(), Vector3(0, HIGH + 1.0, 0.3))}


func _builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilder.new(1, Color(0.5, 0.5, 0.5, 1.0), [&"stone"] as Array[StringName], null)
	var marks: Dictionary[StringName, Transform3D] = _marks()
	builder.set_mark_reader(func(mark_name: StringName) -> Transform3D: return marks.get(mark_name, Transform3D.IDENTITY))
	return builder
