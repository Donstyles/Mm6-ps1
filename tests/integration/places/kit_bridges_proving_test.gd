## Place pipeline story 045 criteria 2 to 4, lead rulings 4 and 5: the stone and rope bridges built
## on a builder over handed-in ground, then welded, cut, given collision and navigation in this
## process as the bake runs them (as `zone_proving_test` test 3 does). A `small` path crosses the
## rope bridge between two landings; each deck's underside stops a ray from below and its top a ray
## from above; a broken bridge has a gap of its declared length with no collision across it; the
## party's real walker (`CylinderWalker`, `WalkerScenes.Runner`) crosses the plank deck end to end
## without leaving the ground, and walking off a broken deck's edge falls the drawn height within
## 0.05 m.
extends "res://tests/support/test_case.gd"

## The bake's cell and collision chunks, as the bake's knobs give them.
const CELL_SIZE: float = 64.0
const CHUNK_MAX: int = 2500
const TRIANGLES_MAX: int = 1000000
const SHADER: StringName = &"spatial_env_baked"
const PLACE_SEED: int = 7
## The rope bridge: 40 m at 8 m over the ground, sagging 3 m; its break 3 m long at its middle.
const ROPE_FROM: Vector3 = Vector3(100.0, 8.0, 0.0)
const ROPE_TO: Vector3 = Vector3(140.0, 8.0, 0.0)
const ROPE_SAG: float = 3.0
const ROPE_BREAK: float = 3.0
## The stone bridge: 72 m at 14 m over flat ground at 0, three spans; the middle one broken.
const STONE_FROM: Vector3 = Vector3(100.0, 14.0, 30.0)
const STONE_TO: Vector3 = Vector3(172.0, 14.0, 30.0)
const STONE_BROKEN: int = 1
## The criteria's tolerances: the fall against the drawn height; a gap against its declared length.
const FALL_TOLERANCE: float = 0.05
const GAP_TOLERANCE: float = 0.01
## The walker's step and pace.
const STEP: float = 1.0 / 60.0
const PACE: float = 2.5
const FALL_STEPS: int = 900

var _collision: PlaceCollisionBake = null
var _world: World3D = null


func after_each() -> void:
	if _collision != null:
		_collision.free_bodies()
		_collision = null
	_world = null


func test_a_small_path_crosses_the_rope_bridge_between_its_landings() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	_rope().build(builder, Transform3D.IDENTITY, _rope_params(), PlaceKitPiece.Detail.NEAR, &"kit/rope")
	builder.box(SHADER, Vector3(ROPE_FROM.x - 8.0, ROPE_FROM.y - 2.0, -4.0), Vector3(ROPE_FROM.x, ROPE_FROM.y, 4.0),
			true, 0.0)
	builder.box(SHADER, Vector3(ROPE_TO.x, ROPE_TO.y - 2.0, -4.0), Vector3(ROPE_TO.x + 8.0, ROPE_TO.y, 4.0),
			true, 0.0)
	assert_eq(builder.check(), PackedStringArray(), "set-up: built clean")
	# Act
	var graph: PlaceZones.NavGraph = _bake(builder)
	var start: int = _nearest(graph, Vector2(ROPE_FROM.x - 4.0, 0.0))
	var goal: int = _nearest(graph, Vector2(ROPE_TO.x + 4.0, 0.0))
	var reached: Dictionary[int, bool] = _flood(graph, start)
	# Assert
	assert_true(start >= 0 and goal >= 0, "set-up: each landing has navigation")
	assert_true(reached.has(goal), "the small flood from the near landing reaches the far one")
	var on_deck: bool = false
	for i: int in reached:
		on_deck = on_deck or absf(graph.middles[i].x - (ROPE_FROM.x + ROPE_TO.x) * 0.5) < 2.0
	assert_true(on_deck, "and runs over the deck's middle")


func test_each_deck_stops_a_ray_from_below_and_from_above() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	var stone: PlaceKitStoneBridge = _stone()
	stone.build(builder, Transform3D.IDENTITY, _stone_params(-1), PlaceKitPiece.Detail.NEAR, &"kit/stone")
	var rope: PlaceKitRopeBridge = _rope()
	rope.build(builder, Transform3D.IDENTITY, _rope_params(), PlaceKitPiece.Detail.NEAR, &"kit/rope")
	_bake(builder)
	var tops: PackedVector3Array = rope.plank_tops()
	var middle: int = tops.size() / 4
	var plank: Vector3 = (tops[2 * middle] + tops[2 * middle + 1]) * 0.5
	var span_middle: Vector3 = Vector3(STONE_FROM.x + stone.span_length() * 0.5, 0.0, STONE_FROM.z)
	# Act
	var stone_up: Dictionary = _ray(span_middle + Vector3(0, 0.5, 0), span_middle + Vector3(0, 40, 0))
	var stone_down: Dictionary = _ray(span_middle + Vector3(0, 40, 0), span_middle + Vector3(0, 0.5, 0))
	var rope_up: Dictionary = _ray(Vector3(plank.x, 0.5, 0.0), Vector3(plank.x, 30.0, 0.0))
	var rope_down: Dictionary = _ray(Vector3(plank.x, 30.0, 0.0), Vector3(plank.x, 0.5, 0.0))
	# Assert
	assert_false(stone_up.is_empty(), "a ray from under a stone span is stopped")
	if not stone_up.is_empty():
		assert_true((stone_up["position"] as Vector3).y < STONE_FROM.y, "by the bridge's underside")
	assert_false(stone_down.is_empty(), "a ray from over the stone deck is stopped")
	if not stone_down.is_empty():
		assert_almost_eq((stone_down["position"] as Vector3).y, STONE_FROM.y, 0.01, "on the deck's top")
	assert_false(rope_up.is_empty(), "a ray from under a plank is stopped")
	if not rope_up.is_empty():
		assert_almost_eq((rope_up["position"] as Vector3).y, plank.y - _knobs().plank_thick, 0.01, "by its underside")
	assert_false(rope_down.is_empty(), "a ray from over a plank is stopped")
	if not rope_down.is_empty():
		assert_almost_eq((rope_down["position"] as Vector3).y, plank.y, 0.01, "on its top")


func test_a_broken_bridge_has_a_gap_of_its_declared_length_with_no_collision_across_it() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	var stone: PlaceKitStoneBridge = _stone()
	stone.build(builder, Transform3D.IDENTITY, _stone_params(STONE_BROKEN), PlaceKitPiece.Detail.NEAR, &"kit/stone")
	var rope: PlaceKitRopeBridge = _rope()
	var params: Dictionary = _rope_params()
	params["broken"] = {"at": _arc_middle(), "length": ROPE_BREAK}
	rope.build(builder, Transform3D.IDENTITY, params, PlaceKitPiece.Detail.NEAR, &"kit/rope")
	assert_eq(builder.check(), PackedStringArray(), "set-up: built clean")
	_bake(builder)
	var stone_gap: PackedVector3Array = stone.gap()
	var rope_gap: PackedVector3Array = rope.gap()
	# Act
	var stone_hits: int = _hits_across(stone_gap, [-2.0, 0.0, 2.0], stone.spring() + 0.01)
	var rope_hits: int = _hits_across(rope_gap, [-0.8, -0.5, 0.0, 0.5, 0.8], 0.5)
	# Assert
	assert_eq(stone_gap.size(), 2, "the stone bridge declares its gap")
	assert_eq(rope_gap.size(), 2, "the rope bridge declares its gap")
	if stone_gap.size() != 2 or rope_gap.size() != 2:
		return
	assert_almost_eq(stone_gap[0].distance_to(stone_gap[1]), stone.span_length(), GAP_TOLERANCE,
			"the stone gap is its span long")
	var rope_length: float = rope_gap[0].distance_to(rope_gap[1])
	var pitch: float = _knobs().plank_width + _knobs().plank_gap
	assert_true(rope_length >= ROPE_BREAK and rope_length <= ROPE_BREAK + 2.0 * pitch,
			"the rope gap is its declared %.2f m and at most a plank each side more: %.3f m" % [ROPE_BREAK, rope_length])
	assert_eq(stone_hits, 0, "nothing collides across the stone gap above its piers' tops")
	assert_eq(rope_hits, 0, "nothing collides across the rope gap")


func test_the_walker_crosses_the_plank_deck_end_to_end_without_leaving_the_ground() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	var rope: PlaceKitRopeBridge = _rope()
	rope.build(builder, Transform3D.IDENTITY, _rope_params(), PlaceKitPiece.Detail.NEAR, &"kit/rope")
	_bake(builder)
	var tops: PackedVector3Array = rope.plank_tops()
	var start: Vector3 = (tops[4] + tops[5]) * 0.5
	var finish: float = ROPE_TO.x - 1.0
	var runner: WalkerScenes.Runner = _runner(start)
	# Act
	var steps: int = 0
	while runner.run.end.x < finish and steps < roundi((finish - start.x) / PACE / STEP) + 120:
		runner.step(Vector3(PACE, 0.0, 0.0), STEP)
		steps += 1
	runner.close()
	var run: WalkerScenes.Run = runner.run
	# Assert
	assert_true(run.end.x >= finish, "crossed the deck to x %.2f, ended at %s" % [finish, run.end])
	assert_eq(run.left_ground_at.size(), 0, "never left the ground: %s" % [run.left_ground_at])
	assert_eq(run.cannot_stand_steps.size(), 0, "no CANNOT_STAND")
	assert_true(start.y - run.path[run.path.size() / 2].y > ROPE_SAG * 0.8, "set-up: walked down into the sag")


func test_walking_off_a_broken_decks_edge_falls_the_drawn_height() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	_ground(builder, Rect2(ROPE_FROM.x - 10.0, -20.0, STONE_TO.x - ROPE_FROM.x + 20.0, 70.0))
	var stone: PlaceKitStoneBridge = _stone()
	stone.build(builder, Transform3D.IDENTITY, _stone_params(STONE_BROKEN), PlaceKitPiece.Detail.NEAR, &"kit/stone")
	var rope: PlaceKitRopeBridge = _rope()
	var params: Dictionary = _rope_params()
	params["broken"] = {"at": _arc_middle(), "length": ROPE_BREAK}
	rope.build(builder, Transform3D.IDENTITY, params, PlaceKitPiece.Detail.NEAR, &"kit/rope")
	assert_eq(builder.check(), PackedStringArray(), "set-up: built clean")
	_bake(builder)
	for edge: Vector3 in [stone.gap()[0], rope.gap()[0]]:
		var start: Vector3 = edge - Vector3(3.0, 0.0, 0.0)
		start.y = _ray(start + Vector3(0, 2, 0), start - Vector3(0, 2, 0))["position"].y
		var runner: WalkerScenes.Runner = _runner(start)
		# Act
		var steps: int = 0
		while runner.run.landed_heights.is_empty() and steps < FALL_STEPS:
			runner.step(Vector3(PACE, 0.0, 0.0), STEP)
			steps += 1
		runner.close()
		var run: WalkerScenes.Run = runner.run
		# Assert
		assert_eq(run.landed_heights.size(), 1, "walked off the edge at %s and landed" % edge)
		if run.landed_heights.is_empty():
			continue
		var at: Vector3 = run.landed_at[0]
		var below: Dictionary = _ray(Vector3(at.x, edge.y - 0.05, at.z), Vector3(at.x, -5.0, at.z))
		assert_false(below.is_empty(), "set-up: drawn ground under the landing")
		if below.is_empty():
			continue
		var drawn: float = edge.y - (below["position"] as Vector3).y
		assert_almost_eq(run.landed_heights[0], drawn, FALL_TOLERANCE,
				"the fall off %s is the drawn height %.3f m: %.3f m" % [edge, drawn, run.landed_heights[0]])


# --- helpers -------------------------------------------------------------------------------------

# Welds, cuts, gives collision (bodies in a fresh world) and navigation as the bake does; returns
# the `small` class's graph.
func _bake(builder: PlaceBuilder) -> PlaceZones.NavGraph:
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = PlaceWeld.weld(triangles)
	PlaceCellCut.cut(mesh, CELL_SIZE)
	var count: int = mesh.corners.size()
	mesh.corner_share.resize(count)
	mesh.corner_sky.resize(count)
	mesh.corner_sun.resize(count)
	_collision = PlaceCollisionBake.new(CELL_SIZE, CHUNK_MAX, TRIANGLES_MAX, PlaceBuilderFixtures.ground_kinds())
	_collision.build(mesh, triangles)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	var nav: PlaceNavBake = PlaceNavBake.read_file(PlaceNavBake.FILE, PackedStringArray())
	nav.bake(triangles, _collision, _collision.cells, CELL_SIZE, _world.space)
	var k: int = -1
	for i: int in nav.classes.size():
		if nav.classes[i].name == PlaceZones.NAV_CLASS:
			k = i
	var meshes: Dictionary = {}
	if k >= 0:
		for cell: Vector2i in _collision.cells:
			meshes[cell] = nav.mesh_of(cell, k)
	return PlaceZones.graph_from_meshes(meshes, CELL_SIZE, nav.classes[k].agent_max_climb if k >= 0 else 0.0)


# The first thing the collision meets from `from` to `to`; empty when nothing.
func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(_world.space)
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to)
	query.hit_back_faces = true
	return state.intersect_ray(query)


# How many rays straight down across `gap` (two deck points), every 0.25 m from 0.05 m inside its
# ends, at each offset across in `across`, meet anything above `floor_y`.
func _hits_across(gap: PackedVector3Array, across: Array, floor_y: float) -> int:
	if gap.size() != 2:
		return -1
	var hits: int = 0
	var along: Vector3 = gap[1] - gap[0]
	var length: float = along.length()
	var side: Vector3 = along.normalized().cross(Vector3.UP)
	var d: float = 0.05
	while d <= length - 0.05:
		var p: Vector3 = gap[0] + along.normalized() * d
		for offset: Variant in across:
			var q: Vector3 = p + side * float(offset)
			if not _ray(Vector3(q.x, q.y + 3.0, q.z), Vector3(q.x, floor_y, q.z)).is_empty():
				hits += 1
		d += 0.25
	return hits


# A runner for the party at `start` with every collision chunk entered as a body and its kinds held;
# the runner's own scene (`WALL`, round the origin) lies far from the bridges.
func _runner(start: Vector3) -> WalkerScenes.Runner:
	var runner: WalkerScenes.Runner = WalkerScenes.Runner.new(WalkerScenes.Scene.WALL, 0.0, start)
	for i: int in _collision.shapes.size():
		var body: RID = runner.add_trimesh(_collision.shapes[i].get_faces(), 1)
		runner.kinds.add_chunk(body, _collision.chunks[i])
	return runner


# The polygon of `graph` whose middle is nearest `point` in plan, within 2 m; -1 when none.
func _nearest(graph: PlaceZones.NavGraph, point: Vector2) -> int:
	var best: int = -1
	var best_d: float = 2.0
	for i: int in graph.middles.size():
		var d: float = graph.middles[i].distance_to(point)
		if d < best_d:
			best_d = d
			best = i
	return best


# Every polygon `graph` reaches from `start` by its links.
func _flood(graph: PlaceZones.NavGraph, start: int) -> Dictionary[int, bool]:
	var seen: Dictionary[int, bool] = {}
	if start < 0:
		return seen
	var todo: PackedInt32Array = PackedInt32Array([start])
	seen[start] = true
	while not todo.is_empty():
		var i: int = todo[todo.size() - 1]
		todo.remove_at(todo.size() - 1)
		for j: int in graph.links[i]:
			if not seen.has(j):
				seen[j] = true
				todo.append(j)
	return seen


# Lays level drawn ground at 0 over `area` (x, z) in 4 m squares.
func _ground(builder: PlaceBuilder, area: Rect2) -> void:
	var x: float = area.position.x
	while x < area.end.x - 1e-6:
		var z: float = area.position.y
		while z < area.end.y - 1e-6:
			builder.quad(SHADER, Vector3(x, 0, z), Vector3(x + 4, 0, z), Vector3(x + 4, 0, z + 4),
					Vector3(x, 0, z + 4), Vector3.UP)
			z += 4.0
		x += 4.0


# The rope deck's middle, metres along its curve: half the curve's length (the planks are even).
func _arc_middle() -> float:
	var probe: PlaceBuilder = _builder()
	var rope: PlaceKitRopeBridge = _rope()
	rope.build(probe, Transform3D.IDENTITY, _rope_params(), PlaceKitPiece.Detail.NEAR, &"kit/probe")
	var tops: PackedVector3Array = rope.plank_tops()
	var walked: float = 0.0
	for i: int in range(1, tops.size()):
		walked += tops[i - 1].distance_to(tops[i])
	return walked * 0.5


func _stone_params(broken: int) -> Dictionary:
	return {"from": STONE_FROM, "to": STONE_TO, "ground": func(_x: float, _z: float) -> float: return 0.0,
			"broken": broken}


func _rope_params() -> Dictionary:
	return {"from": ROPE_FROM, "to": ROPE_TO, "sag": ROPE_SAG}


func _stone() -> PlaceKitStoneBridge:
	return PlaceKitStoneBridge.new(_knobs(), PlaceKitArchKnobs.read_file(PlaceKitArchKnobs.FILE, &"kept",
			PackedStringArray()), _budgets())


func _rope() -> PlaceKitRopeBridge:
	return PlaceKitRopeBridge.new(_knobs(), _budgets())


func _knobs() -> PlaceKitBridgeKnobs:
	return PlaceKitBridgeKnobs.read_file(PlaceKitBridgeKnobs.FILE, PackedStringArray())


func _budgets() -> PlaceKitBudgets:
	return PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, PackedStringArray())


func _builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(PLACE_SEED)
	builder.room(&"gorge", [AABB(Vector3(60, -20, -40), Vector3(160, 80, 120))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	return builder
