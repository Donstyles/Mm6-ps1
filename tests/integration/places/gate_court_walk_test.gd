## Place pipeline story 017: `gate_court`, the first real place, is baked by `tools/bake_place.gd`
## from its committed sources (`assets/places/gate_court/`, `tools/places/gate_court/place.gd`),
## loaded through World structure's path (`PlaceCatalog.load_all`, `ThreadedPlaceFiles` or
## `MemoryPlaceFiles`, `LoadPlaceTask` in the place harness) and walked by the party's
## `CylinderWalker` over the harness's `PhysicsWorldQuery`: stopped by the shut gate, through it
## once the test's `PartMover` opens it, up the stair, to the walkway's end, off the walkway's
## edge, and a `small`-class path across the cell border x = 64 m.
##
## The bake runs once a run: the first test bakes to `ROOT` (a second engine process, as the owner
## bakes) and keeps its printed report beside the output; later tests read that bake. `tests/run.sh`
## points `user://` at a throwaway folder, so nothing is written to `assets/baked/`.
##
## The walk reads the layout's own marks and knobs (`PlaceLayout`), so a mark the owner moves moves
## the walk with it. No nav path query is built yet (no `ServerNavQuery`): the path is asked of the
## baked small-class map through `NavigationServer3D.map_get_path`, and REACHED is read as the
## path ending at the target's nearest mesh point.
extends "res://tests/support/test_case.gd"

## The bake's root and the place's folder in it: the catalog names the place by its folder.
const ROOT: String = "user://gate_court_walk"
const PLACE: StringName = &"gate_court"
const LAYOUT: String = "res://assets/places/gate_court/layout.tscn"
## The bake's printed report, kept beside the output.
const BAKE_OUTPUT: String = ROOT + "/bake_output.txt"
## The bake's own size classes and navigation figures (`world_nav_classes.json` is not shipped).
const NAV_KNOBS: String = "res://tools/place/data/place_nav_knobs.json"
## The bake's cell side, in metres (`place_bake_knobs.json`).
const CELL_SIZE: float = 64.0
## The cell border the court straddles, x in metres (the story's).
const BORDER_X: float = 64.0
## The bake's hang guard, in seconds (a ceiling, not a count).
const BAKE_SECONDS: String = "180"
## Loading reaches Exploring within this many frames (a hang guard, never a count).
const FRAME_LIMIT: int = 900
## The only warnings the bake may print, each named in the story's notes.
const LISTED_WARNINGS: Array[String] = [
	"shadow tones: shadow_keep: the ratio's spread over open ground",
	"map: no benchmark route for 'gate_court'",
	# Place pipeline story 081: the floor under cover on paper, a warning for the level designer;
	# story 082 checks the passage's in a picture before anything changes (ADR-0002 amendment
	# 2026-12-14 (fourth)).
	"floor under cover: room outside:",
	"floor under cover: room gate_passage:",
	# Place pipeline story 031 ruling 7: the cold-bake watch line is wall-clock time, which depends
	# on the machine (37 s one day, 55 s the next on the same commit), so a test never judges it.
	# The bake report still prints it, and story 089's unit test still proves the line is written.
	"over the 80 % watch line",
]
## The ids the manifest must hold.
const GATE_ID: StringName = &"gate_court/gate/main"
const ARRIVAL_ID: String = "gate_court/arrival/road"
const LEVER_ID: StringName = &"gate_court/lever/gate"
## The walk: one world step, the walking speed (m/s) and the steps a leg may take at most.
const STEP: float = 1.0 / 60.0
const SPEED: float = 3.0
const LEG_STEPS: int = 1800
## A leg ends when the feet are this near its target, in plan (m)...
const NEAR: float = 0.15
## ...or after this many steps of less than `STUCK_MOVE` m progress in plan.
const STUCK_STEPS: int = 30
const STUCK_MOVE: float = 0.002
## The party's radius (`WalkerBodies.RADIUS`), and the slack its feet may stop short of a face.
const RADIUS: float = 0.4
const FACE_SLACK: float = 0.1
## The opened gate is lifted this far above its own top.
const GATE_CLEAR: float = 0.3
## The fall's tolerance (the story's).
const FALL_TOLERANCE: float = 0.05
## A ray from this far above a point finds the ground under it.
const RAY_ABOVE: float = 2.0
const RAY_BELOW: float = 20.0
## Story 085's slide: it starts this far short of the face by the north corner, x may pass the
## face less the radius by `SLIDE_X_SLACK`, the corner is this far past the radius from the south
## wall's face, the paving's relief (m), and the face rays' heights and spacing.
const SLIDE_START_GAP: float = 0.05
const SLIDE_X_SLACK: float = 0.02
const SLIDE_CORNER_SLACK: float = 0.3
const SLIDE_RELIEF: float = 0.05
## Story 087 ruling 22's rampart slide runs along the rampart's court face over these x, metres.
const RAMPART_FROM_X: float = 58.0
const RAMPART_TO_X: float = 62.0
const FACE_RAY_HEIGHTS: Array[float] = [0.3, 1.0]
const FACE_RAY_STEP: float = 0.1
## The heights the face limit is read at: the paving to the top of a body lifted by `step_height`.
const FACE_LIMIT_HEIGHTS: Array[float] = [0.05, 0.6, 1.2, 1.8, 2.2]
## The shaders a threaded load must find already held (tests/README.md, known leak traps).
const HELD_SHADERS: Array[String] = [
	"res://src/render/shaders/spatial_env_baked.gdshader",
	"res://src/render/shaders/spatial_fx_glow.gdshader",
]

var _harness: PlaceHarness = null
var _loaded_heard: int = 0
var _held: Array[Resource] = []
var _kinds_seen: Dictionary[StringName, int] = {}
var _events: Array[WalkEvent] = []


func before_each() -> void:
	frame_limit = 6000


func after_each() -> void:
	if _harness != null:
		_harness.teardown()
	_harness = null
	_held.clear()
	_kinds_seen.clear()
	_events.clear()


# Criterion 1 ---------------------------------------------------------------------------------

func test_the_gate_court_bakes_with_exit_0_no_unlisted_warning_and_the_manifests_counts() -> void:
	# Arrange
	var output: String = _baked_output()
	if output.is_empty():
		return
	# Act
	var manifest: PlaceManifest = _catalog().manifest_of(PLACE)
	# Assert
	assert_true(output.contains("Result: OK"), "the bake ends OK")
	for line: String in output.split("\n"):
		if line.begins_with("Warning:") or line.begins_with("Error:"):
			assert_true(_listed(line), "a warning the story's notes list: %s" % line)
	if not assert_not_null(manifest, "the manifest loads"):
		return
	assert_eq(manifest.cells.size(), 2, "2 cells")
	var ids: Array[String] = []
	for cell: PlaceCell in manifest.cells:
		ids.append(cell.cell_id)
		assert_true(cell.chunks.size() >= 1, "%s has collision chunks" % cell.cell_id)
		assert_eq(cell.nav_paths.size(), 4, "%s: 4 nav meshes" % cell.cell_id)
		for path: String in cell.nav_paths:
			assert_true(FileAccess.file_exists(path), "%s's nav mesh %s exists" % [cell.cell_id, path])
		assert_true(cell.probe != null, "%s has a probe" % cell.cell_id)
	ids.sort()
	assert_eq(ids, ["0_0", "1_0"] as Array[String], "the cells either side of x = 64")
	assert_eq(manifest.nav_classes.size(), 4, "4 size classes")
	# Place pipeline story 054: the gate's lever on the walkway is the second part.
	assert_eq(manifest.parts.size(), 2, "2 parts")
	if manifest.parts.size() == 2:
		assert_eq(manifest.parts[0].id, GATE_ID, "the gate")
		assert_eq(manifest.parts[0].style, PlacePart.Style.MOVER, "the gate is a mover")
		assert_eq(manifest.parts[1].id, LEVER_ID, "the gate's lever")
		assert_eq(manifest.parts[1].kind, &"lever", "the lever is a lever")
	assert_eq(manifest.rooms.size(), 2, "2 rooms")
	assert_eq(manifest.openings.size(), 1, "1 opening")
	var arrivals: Array[String] = []
	for placement: PlacementInfo in manifest.placements:
		if placement.arrival:
			arrivals.append(placement.id)
	assert_eq(arrivals, [ARRIVAL_ID] as Array[String], "the arrival")


# Place pipeline story 069 -----------------------------------------------------------------------

func test_story_069_the_report_gives_route_reach_a_class_over_the_five_baked_graphs() -> void:
	# Arrange
	var output: String = _baked_output()
	if output.is_empty():
		return
	# Act
	var manifest: PlaceManifest = _catalog().manifest_of(PLACE)
	# Assert
	for name_value: String in ["small", "medium", "large", "huge", "rule_25"]:
		assert_true(output.contains("Line: route reach: class %s: piece " % name_value), "the reach line of class %s" % name_value)
	assert_true(output.contains("Line: route graphs: "), "the graphs' line")
	assert_false(output.contains("no route graph is baked yet"), "no 'no graph' line")
	if not assert_not_null(manifest, "the manifest loads"):
		return
	var names: Array[StringName] = []
	for graph: RouteGraph in manifest.route_classes:
		names.append(graph.nav_class)
		assert_eq(graph.piece_count(), manifest.pieces.size() / 2, "%s: one offset a piece" % graph.nav_class)
		assert_eq(graph.into_edge.size(), graph.to.size(), "%s: every edge reversed" % graph.nav_class)
	assert_eq(names, [&"small", &"medium", &"large", &"huge", &"rule_25"] as Array[StringName], "five graphs in class order")


# Criterion 2 ---------------------------------------------------------------------------------

func test_the_gate_court_loads_through_threaded_files_queryable_probed_nav_ready_and_announced() -> void:
	# Arrange
	if _baked_output().is_empty():
		return
	var catalog: PlaceCatalog = _catalog()
	var place: TestPlace = _place(catalog.manifest_of(PLACE), false)
	_hold_shaders()
	var threaded: ThreadedPlaceFiles = ThreadedPlaceFiles.new()
	# Act
	var done: bool = await _load(place, threaded, catalog)
	# Assert
	assert_true(done, "DONE (Exploring) within %d frames" % FRAME_LIMIT)
	assert_eq(_harness.load_task().failure_text_key(), &"", "no failure (every probe passed): %s" % [_harness.sink.entries])
	for cell: PlaceCell in place.manifest.cells:
		var centre: Vector3 = _centre(cell)
		assert_eq(_harness.cells().state_at(centre), WorldQuery.CellState.QUERYABLE, "%s is QUERYABLE" % cell.cell_id)
		for size_class: int in _harness.nav_maps.class_count():
			assert_true(_harness.cells().nav_ready_at(centre, size_class), "%s: class %d's navigation is ready" % [cell.cell_id, size_class])
	assert_eq(_harness.nav_maps.class_count(), 4, "four classes")
	assert_eq(_loaded_heard, 1, "place_loaded announced once")
	assert_eq(threaded.open_count(), 0, "every request taken")


# Criterion 3 ---------------------------------------------------------------------------------

func test_the_walker_from_the_arrival_is_stopped_by_the_shut_gate_passes_it_opened_climbs_to_the_walkways_end() -> void:
	# Arrange
	if not await _loaded():
		return
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var manifest: PlaceManifest = _harness.place.manifest
	var gate: PlacePart = manifest.parts[0]
	var leaf_face: float = gate.rest_transform.origin.x + gate.local_box.position.x
	var mouth: Vector3 = layout.anchor(&"gate").origin
	var court_sw: Vector3 = layout.anchor(&"court_sw").origin
	var court_ne: Vector3 = layout.anchor(&"court_ne").origin
	var foot: Vector3 = layout.anchor(&"stair_foot").origin
	var stair_top_x: float = foot.x + layout.knob(&"stair_steps") * layout.knob(&"stair_tread")
	var walkway: float = layout.knob(&"walkway_height")
	var mover: PartMover = _harness.registry.take_part_mover()
	var walker: CylinderWalker = WalkerBodies.walker(_harness.query, null, _harness.registry)
	var state: WalkerState = WalkerBodies.on_ground(_arrival(manifest).transform.origin)
	# Act 1: along the road to the gate and on into the passage
	for point: Vector3 in layout.line(&"road"):
		if point.x > state.feet.x and point.x < mouth.x - 1.0:
			_leg(walker, state, Vector2(point.x, point.z))
	_leg(walker, state, Vector2(mouth.x - 2.0, mouth.z))
	var reached_court: bool = _leg(walker, state, Vector2(court_sw.x + 2.0, mouth.z))
	var stopped_at: Vector3 = state.feet
	# Assert 1: the shut gate stops the walker at its leaf
	assert_false(reached_court, "the shut gate stops the walk at %s" % stopped_at)
	assert_true(stopped_at.x <= leaf_face - RADIUS + FACE_SLACK and stopped_at.x >= leaf_face - RADIUS - FACE_SLACK,
			"stopped at the leaf's face %.2f less the radius: feet %s" % [leaf_face, stopped_at])
	# Act 2: the test's mover opens the gate; the walk goes on
	var lifted: Transform3D = gate.rest_transform.translated(Vector3(0, gate.local_box.end.y + GATE_CLEAR, 0))
	mover.move_part(gate.id, lifted)
	await _harness.step(1)
	var through: bool = _leg(walker, state, Vector2(court_sw.x + 2.0, mouth.z))
	var at_foot: bool = _leg(walker, state, Vector2(foot.x - 1.0, foot.z))
	var crossed: bool = state.feet.x > BORDER_X
	var up: bool = _leg(walker, state, Vector2(stair_top_x - 0.3, foot.z))
	var stair_top: Vector3 = state.feet
	_leg(walker, state, Vector2(stair_top_x - 0.3, court_ne.z + 1.2))
	_leg(walker, state, Vector2(court_ne.x + 1.0, court_ne.z + 1.2))
	# Assert 2
	assert_true(through, "the opened gate lets the walk into the court: %s" % state.feet)
	assert_true(at_foot and crossed, "the stair's foot is reached across x = 64: %s" % state.feet)
	assert_true(up, "the stair is climbed: %s" % stair_top)
	assert_almost_eq(stair_top.y, walkway, 0.05, "the stair's head is at the walkway")
	assert_ge(state.feet.x, court_ne.x - RADIUS - 0.5, "the walkway's end is reached: %s" % state.feet)
	assert_almost_eq(state.feet.y, walkway, 0.1, "on the walkway at its end")
	assert_eq(state.where, CylinderWalker.Where.ON_GROUND, "standing")
	assert_true(_kinds_seen.has(&"earth"), "earth read on the road: %s" % [_kinds_seen])
	assert_true(_kinds_seen.has(&"stone"), "stone read in the passage, court and stair: %s" % [_kinds_seen])


# Criterion 4 ---------------------------------------------------------------------------------

func test_a_walk_off_the_walkways_inner_edge_falls_the_visible_height_within_0_05_m() -> void:
	# Arrange
	if not await _loaded():
		return
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var court_sw: Vector3 = layout.anchor(&"court_sw").origin
	var court_ne: Vector3 = layout.anchor(&"court_ne").origin
	var foot: Vector3 = layout.anchor(&"stair_foot").origin
	var walker: CylinderWalker = WalkerBodies.walker(_harness.query, null, _harness.registry)
	var start: Vector3 = Vector3((court_sw.x + foot.x) * 0.5, layout.knob(&"walkway_height") + 0.5, court_ne.z + 1.2)
	var state: WalkerState = WalkerBodies.on_ground(Vector3(start.x, _ground_y(start), start.z))
	var left_at: Vector3 = Vector3.INF
	var landed_at: Vector3 = Vector3.INF
	var fall: float = -1.0
	# Act: walk toward the court (-z) until landed
	for i: int in LEG_STEPS:
		_events.clear()
		walker.step(state, Vector3(0, 0, -SPEED), STEP, WorldQuery.MASK_BODY, _events)
		for event: WalkEvent in _events:
			if event.kind == WalkEvent.Kind.LEFT_GROUND:
				left_at = state.feet
			elif event.kind == WalkEvent.Kind.LANDED:
				landed_at = state.feet
				fall = event.height
		if landed_at != Vector3.INF:
			break
	# Assert
	if not assert_true(left_at != Vector3.INF and landed_at != Vector3.INF, "left the walkway and landed: %s" % state.feet):
		return
	var top: float = _ground_y(Vector3(left_at.x, start.y, left_at.z + RADIUS))
	var below: float = _ground_y(Vector3(landed_at.x, landed_at.y + 1.0, landed_at.z))
	var visible: float = top - below
	assert_true(visible > 2.0, "a real drop: walkway %.3f over the court %.3f" % [top, below])
	assert_almost_eq(fall, visible, FALL_TOLERANCE, "the fall measured against the visible height %.3f" % visible)


# Place pipeline story 085 ----------------------------------------------------------------------

## Story 085: a party held into the east wall at 45 degrees slides its whole court face (z 46 down
## to the south corner) without passing the face less its radius, without slowing under half its
## free z speed away from the corner, with its feet on the paving, and with no STUCK event (lead
## ruling 7: the stop rule's detector, ADR-0010 amendment of 2026-12-14, seventh).
func test_story_085_a_party_sliding_at_45_degrees_along_the_east_wall_holds_the_face() -> void:
	# Arrange
	if not await _loaded():
		return
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var court_sw: Vector3 = layout.anchor(&"court_sw").origin
	var court_ne: Vector3 = layout.anchor(&"court_ne").origin
	var face_x: float = court_ne.x
	var walker: CylinderWalker = WalkerBodies.walker(_harness.query, null, _harness.registry)
	var from_z: float = court_ne.z - RADIUS - SLIDE_CORNER_SLACK
	var start: Vector3 = Vector3(face_x - RADIUS - SLIDE_START_GAP, 0.0, from_z)
	var state: WalkerState = WalkerBodies.on_ground(Vector3(start.x, _ground_y(start + Vector3.UP * RAY_ABOVE), start.z))
	var velocity: Vector3 = Vector3(1.0, 0.0, -1.0).normalized() * SPEED
	var free_dz: float = absf(velocity.z) * STEP
	var corner_z: float = court_sw.z + RADIUS + SLIDE_CORNER_SLACK
	var overruns: PackedStringArray = PackedStringArray()
	var slows: PackedStringArray = PackedStringArray()
	var lifts: PackedStringArray = PackedStringArray()
	var stucks: PackedStringArray = PackedStringArray()
	var most_x: float = -INF
	# Act
	for i: int in LEG_STEPS:
		if state.feet.z <= corner_z:
			break
		var before: Vector3 = state.feet
		_events.clear()
		walker.step(state, velocity, STEP, WorldQuery.MASK_BODY, _events)
		for event: WalkEvent in _events:
			if event.kind == WalkEvent.Kind.STUCK:
				stucks.append("step %d feet %s" % [i, before])
		most_x = maxf(most_x, state.feet.x)
		var limit: float = _face_limit(state.feet, face_x)
		if state.feet.x > limit + SLIDE_X_SLACK:
			overruns.append("step %d feet %s limit %.3f" % [i, state.feet, limit])
			if overruns.size() > 6:
				break
		if state.feet.x >= face_x - RADIUS - SLIDE_START_GAP and before.z - state.feet.z < free_dz * 0.5 and state.feet.z > corner_z:
			slows.append("step %d z %.3f dz %.4f" % [i, state.feet.z, before.z - state.feet.z])
		if absf(state.feet.y) > SLIDE_RELIEF:
			lifts.append("step %d feet %s" % [i, state.feet])
	# Assert
	var holes: PackedStringArray = _face_holes(face_x, from_z, corner_z)
	assert_true(state.feet.z <= corner_z, "reached the corner: %s (holes in the face: %s)" % [state.feet, holes])
	assert_eq(overruns, PackedStringArray(), "x never passes the warped face less the radius by %.2f (most x %.3f; holes: %s)" % [SLIDE_X_SLACK, most_x, holes])
	assert_eq(slows, PackedStringArray(), "z speed never under half of %.4f a step away from the corner" % free_dz)
	assert_eq(lifts, PackedStringArray(), "the feet stay within %.2f of y 0" % SLIDE_RELIEF)
	assert_eq(stucks, PackedStringArray(), "no STUCK event along the route")


## Story 087 ruling 22: a party held into the rampart's court face at 45 degrees slides along it
## from x `RAMPART_FROM_X` to `RAMPART_TO_X` (the x 60 failure, where the walker once climbed the
## wall-foot dirt into the rampart) without its feet passing the warped face less its radius by more
## than `SLIDE_X_SLACK`, and with no STUCK event.
func test_story_087_a_party_sliding_at_45_degrees_along_the_rampart_at_x_58_to_62_holds_the_face() -> void:
	# Arrange
	if not await _loaded():
		return
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var face_z: float = layout.anchor(&"court_ne").origin.z
	var walker: CylinderWalker = WalkerBodies.walker(_harness.query, null, _harness.registry)
	var start: Vector3 = Vector3(RAMPART_FROM_X, 0.0, face_z - RADIUS - SLIDE_START_GAP)
	var state: WalkerState = WalkerBodies.on_ground(Vector3(start.x, _ground_y(start + Vector3.UP * RAY_ABOVE), start.z))
	var velocity: Vector3 = Vector3(1.0, 0.0, 1.0).normalized() * SPEED
	var overruns: PackedStringArray = PackedStringArray()
	var stucks: PackedStringArray = PackedStringArray()
	var most_z: float = -INF
	# Act
	for i: int in LEG_STEPS:
		if state.feet.x >= RAMPART_TO_X:
			break
		var before: Vector3 = state.feet
		_events.clear()
		walker.step(state, velocity, STEP, WorldQuery.MASK_BODY, _events)
		for event: WalkEvent in _events:
			if event.kind == WalkEvent.Kind.STUCK:
				stucks.append("step %d feet %s" % [i, before])
		most_z = maxf(most_z, state.feet.z)
		var limit: float = _north_limit(state.feet, face_z)
		if state.feet.z > limit + SLIDE_X_SLACK:
			overruns.append("step %d feet %s limit %.3f" % [i, state.feet, limit])
			if overruns.size() > 6:
				break
	# Assert
	assert_true(state.feet.x >= RAMPART_TO_X, "slid to x %.1f: %s" % [RAMPART_TO_X, state.feet])
	assert_eq(overruns, PackedStringArray(), "z never passes the warped face less the radius by %.2f (most z %.3f)" % [SLIDE_X_SLACK, most_z])
	assert_eq(stucks, PackedStringArray(), "no STUCK event along the rampart")


## The most z the party's feet at `feet` may reach against the rampart's warped court face, as
## `_face_limit` reads the east face, with rays along +z at x offsets within the radius.
func _north_limit(feet: Vector3, face_z: float) -> float:
	var space: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(_harness.world_3d.space)
	var limit: float = INF
	var offsets: int = int(RADIUS / FACE_RAY_STEP)
	for k: int in range(-offsets, offsets + 1):
		var dx: float = k * FACE_RAY_STEP
		var chord: float = sqrt(maxf(RADIUS * RADIUS - dx * dx, 0.0))
		for y: float in FACE_LIMIT_HEIGHTS:
			var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
					Vector3(feet.x + dx, y, face_z - 2.0), Vector3(feet.x + dx, y, face_z + 3.0))
			ray.hit_back_faces = true
			var hit: Dictionary = space.intersect_ray(ray)
			if hit.is_empty() or absf((hit["position"] as Vector3).z - face_z) > 0.2:
				continue
			limit = minf(limit, (hit["position"] as Vector3).z - chord)
	return limit if limit < INF else face_z - RADIUS


## The most x the party's feet at `feet` may reach against the warped east face (lead ruling 2): over
## points of the face found by rays along +x at `FACE_LIMIT_HEIGHTS` and at z offsets within the
## radius, the least of each point's x less the cylinder's half-chord at that offset. A ray that
## meets nothing within 0.2 m of `face_x` gives no limit (`_face_holes` reports it).
func _face_limit(feet: Vector3, face_x: float) -> float:
	var space: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(_harness.world_3d.space)
	var limit: float = INF
	var offsets: int = int(RADIUS / FACE_RAY_STEP)
	for k: int in range(-offsets, offsets + 1):
		var dz: float = k * FACE_RAY_STEP
		var chord: float = sqrt(maxf(RADIUS * RADIUS - dz * dz, 0.0))
		for y: float in FACE_LIMIT_HEIGHTS:
			var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
					Vector3(face_x - 2.0, y, feet.z + dz), Vector3(face_x + 3.0, y, feet.z + dz))
			ray.hit_back_faces = true
			var hit: Dictionary = space.intersect_ray(ray)
			if hit.is_empty() or absf((hit["position"] as Vector3).x - face_x) > 0.2:
				continue
			limit = minf(limit, (hit["position"] as Vector3).x - chord)
	return limit if limit < INF else face_x - RADIUS


## The z spans, from `from_z` down to `to_z`, where a ray along +x at each of `FACE_RAY_HEIGHTS`
## meets no collision within 0.2 m of `face_x`.
func _face_holes(face_x: float, from_z: float, to_z: float) -> PackedStringArray:
	var space: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(_harness.world_3d.space)
	var holes: PackedStringArray = PackedStringArray()
	for y: float in FACE_RAY_HEIGHTS:
		var z: float = from_z
		while z > to_z:
			var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
					Vector3(face_x - 2.0, y, z), Vector3(face_x + 3.0, y, z))
			ray.hit_back_faces = true
			var hit: Dictionary = space.intersect_ray(ray)
			var x: float = (hit["position"] as Vector3).x if not hit.is_empty() else INF
			if absf(x - face_x) > 0.2:
				holes.append("y %.2f z %.2f hit x %.3f" % [y, z, x])
			z -= FACE_RAY_STEP
	return holes


# Criterion 5 ---------------------------------------------------------------------------------

func test_a_small_class_path_from_the_court_across_x_64_to_the_stairs_foot_is_reached() -> void:
	# Arrange
	if not await _loaded():
		return
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var court_sw: Vector3 = layout.anchor(&"court_sw").origin
	var mouth: Vector3 = layout.anchor(&"gate").origin
	var foot: Vector3 = layout.anchor(&"stair_foot").origin
	var small: int = _class_index(&"small")
	var map: RID = _harness.nav_maps.map_of(small)
	var from: Vector3 = Vector3(court_sw.x + 4.0, 0.0, mouth.z)
	var to: Vector3 = Vector3(foot.x - 1.0, 0.0, foot.z)
	# Act
	var path: PackedVector3Array = NavigationServer3D.map_get_path(map, from, to, true)
	var nearest: Vector3 = NavigationServer3D.map_get_closest_point(map, to)
	# Assert
	assert_true(from.x < BORDER_X and to.x > BORDER_X, "the ends are either side of x = 64")
	if not assert_true(path.size() >= 2, "a path: %s" % [path]):
		return
	var end: Vector3 = path[path.size() - 1]
	assert_true(Vector2(nearest.x, nearest.z).distance_to(Vector2(to.x, to.z)) < 0.5, "the stair's foot is on the small mesh: %s" % nearest)
	assert_true(end.distance_to(nearest) < 0.05, "REACHED: the path ends at the target's mesh point %s, got %s" % [nearest, end])
	assert_true(path[0].x < BORDER_X and end.x > BORDER_X, "the path crosses x = 64: %s" % [path])


# --- helpers --------------------------------------------------------------------------------------

func _dir() -> String:
	return ROOT + "/" + String(PLACE)


## The bake's printed report, baking first when no bake is held yet; "" (with the bake's lines as
## the failure) when it failed.
func _baked_output() -> String:
	if FileAccess.file_exists(BAKE_OUTPUT) and FileAccess.file_exists(_dir() + "/manifest.res"):
		return FileAccess.get_file_as_string(BAKE_OUTPUT)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", String(PLACE), "--out", _dir()]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	var text: String = "\n".join(out)
	if code != 0 or not FileAccess.file_exists(_dir() + "/manifest.res"):
		fail("the bake failed (%d):\n%s" % [code, text])
		return ""
	var file: FileAccess = FileAccess.open(BAKE_OUTPUT, FileAccess.WRITE)
	file.store_string(text)
	file.close()
	return text


func _listed(line: String) -> bool:
	for listed: String in LISTED_WARNINGS:
		if line.contains(listed):
			return true
	return false


func _nav_classes() -> Array[NavClass]:
	var problems: PackedStringArray = PackedStringArray()
	var nav: PlaceNavBake = PlaceNavBake.read_file(NAV_KNOBS, problems)
	assert_eq(problems, PackedStringArray(), "the nav knobs read")
	return nav.classes if nav != null else ([] as Array[NavClass])


func _class_index(class_name_wanted: StringName) -> int:
	var classes: Array[NavClass] = _nav_classes()
	for i: int in classes.size():
		if classes[i].name == class_name_wanted:
			return i
	return -1


func _catalog() -> PlaceCatalog:
	var report: ValidationReport = ValidationReport.new()
	var catalog: PlaceCatalog = PlaceCatalog.new(_nav_classes(), Log.new(RecordingLogSink.new()))
	catalog.load_all(ROOT, report)
	assert_eq(report.count_of(ValidationReport.Outcome.REFUSED), 0, "no REFUSED: %s" % [report.as_lines()])
	return catalog


## The baked place as a `TestPlace`; with `read_files`, every file its manifest names read
## synchronously into `resources` (for `MemoryPlaceFiles`).
func _place(manifest: PlaceManifest, read_files: bool) -> TestPlace:
	var problems: PackedStringArray = PackedStringArray()
	var nav: PlaceNavBake = PlaceNavBake.read_file(NAV_KNOBS, problems)
	var place: TestPlace = TestPlace.new()
	place.place_name = PLACE
	place.manifest = manifest
	place.nav_classes = nav.classes
	place.cell_size = CELL_SIZE
	place.nav_cell_size = nav.cell_size
	place.nav_cell_height = nav.cell_height
	if read_files:
		var paths: PackedStringArray = PackedStringArray()
		for cell: PlaceCell in manifest.cells:
			paths.append(cell.scene_path)
			for chunk: CellChunk in cell.chunks:
				paths.append(chunk.path)
			paths.append_array(cell.nav_paths)
		for part: PlacePart in manifest.parts:
			paths.append(part.shape_path)
			paths.append(part.scene_path)
		for path: String in paths:
			if path != "":
				place.resources[path] = ResourceLoader.load(path)
	return place


func _hold_shaders() -> void:
	for path: String in HELD_SHADERS:
		_held.append(ResourceLoader.load(path))


## Bakes when needed and loads the place through memory files into Exploring; false (failed) when
## either did not happen.
func _loaded() -> bool:
	if _baked_output().is_empty():
		return false
	var catalog: PlaceCatalog = _catalog()
	var done: bool = await _load(_place(catalog.manifest_of(PLACE), true), null, catalog)
	if not done or _harness.load_task().failure_text_key() != &"":
		fail("the place did not load: %s" % [_harness.sink.entries])
		return false
	return true


## Builds a harness for `place` (with `given_files` when not null), launches its load into
## Exploring and steps until there, at most `FRAME_LIMIT` frames.
func _load(place: TestPlace, given_files: PlaceFiles, given_catalog: PlaceCatalog) -> bool:
	if _harness != null:
		_harness.teardown()
	_loaded_heard = 0
	_harness = PlaceHarness.new(scene_root, place, 1, given_files, given_catalog)
	_harness.world().place_loaded.connect(_on_place_loaded)
	_harness.launch([_harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	var reached: bool = await _harness.step_until_top(&"exploring", FRAME_LIMIT)
	return reached


func _on_place_loaded(_place_name: StringName) -> void:
	_loaded_heard += 1


func _arrival(manifest: PlaceManifest) -> PlacementInfo:
	for placement: PlacementInfo in manifest.placements:
		if placement.arrival:
			return placement
	return PlacementInfo.new()


## Walks `state` toward `target` (x, z) at `SPEED`; true when it got within `NEAR` in plan, false
## when it stopped making progress or ran out of steps. Every ground kind stood on is counted.
func _leg(walker: CylinderWalker, state: WalkerState, target: Vector2) -> bool:
	var still: int = 0
	for i: int in LEG_STEPS:
		var flat: Vector2 = target - Vector2(state.feet.x, state.feet.z)
		if flat.length() <= NEAR:
			return true
		var speed: float = minf(SPEED, flat.length() / STEP)
		var heading: Vector2 = flat.normalized() * speed
		var before: Vector2 = Vector2(state.feet.x, state.feet.z)
		walker.step(state, Vector3(heading.x, 0, heading.y), STEP, WorldQuery.MASK_BODY, _events)
		# The footfall's kind: the walker's ground hit, named by the place's `GroundKinds` (the
		# ledger's `ground_view`, handed to `PhysicsWorldQuery`); FOOTFALL events are Movement's.
		if state.ground.found:
			_kinds_seen[state.ground.ground_kind] = _kinds_seen.get(state.ground.ground_kind, 0) + 1
		still = still + 1 if before.distance_to(Vector2(state.feet.x, state.feet.z)) < STUCK_MOVE else 0
		if still >= STUCK_STEPS:
			return false
	return false


## The height of the first surface straight below `from` (a ray `RAY_BELOW` long); NAN when none.
func _ground_y(from: Vector3) -> float:
	var space: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(_harness.world_3d.space)
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * RAY_BELOW)
	ray.hit_back_faces = false
	var hit: Dictionary = space.intersect_ray(ray)
	return (hit["position"] as Vector3).y if not hit.is_empty() else NAN


func _centre(cell: PlaceCell) -> Vector3:
	return Vector3(cell.square.get_center().x, 0.0, cell.square.get_center().y)
