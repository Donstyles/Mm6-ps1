## Place pipeline story 026 lead ruling 8: every kit piece, built alone with its shipped knobs, and
## the kit's walls in the joins a place uses (an L corner, an end abutting another wall's face, an
## arched opening), weld with no crack: `PlaceOpenEdges.faults` names none. Ruling 10: those joins,
## the end against a face run into the wall it meets (`abut_start`; an L corner's end is not, its
## outer face being flush with the other wall's end), also leave no seen face keeping its buried
## corners' own light (`PlaceLightBake.unfilled_faults`), so no joint shows a black patch. Ruling
## 11: the face met by an end is a bonded T (`abutted`), laying no joint where that end meets it.
## Story 028: rock masses and a cliff face with its ledge, on the ground, pass both checks too.
extends "res://tests/support/test_case.gd"

## The shader a lone roof is drawn with.
const SHADER: StringName = &"spatial_env_baked"
## The shipped knobs' row every piece is built from.
const ROW: StringName = &"kept"
## The place seed every piece is laid with.
const PLACE_SEED: int = 7
## A wall's thickness, as the walls a place lays (zone_proving's).
const THICK: float = 0.7
## Seeds the walls are laid with, since one seed could pass by luck.
const SEEDS: Array[int] = [7, 11, 404]
## The sun the light check bakes under, degrees: zone_proving's.
const SUN_YAW: float = 135.0
const SUN_PITCH: float = 30.0


func test_a_plain_wall_alone_has_no_crack() -> void:
	for place_seed: int in SEEDS:
		var builder: PlaceBuilder = _builder(place_seed)
		_wall().build(builder, Transform3D.IDENTITY, {"length": 9.0, "height": 3.0, "thick": THICK},
				PlaceKitPiece.Detail.NEAR, &"kit/wall")
		_assert_no_crack(builder, "the plain wall, seed %d" % place_seed)


func test_a_wall_with_an_arched_opening_has_no_crack() -> void:
	for place_seed: int in SEEDS:
		var builder: PlaceBuilder = _builder(place_seed)
		_wall().build(builder, Transform3D.IDENTITY, {"length": 9.0, "height": 5.6, "thick": THICK,
				"opening": {"at": 4.5, "span": 2.4, "spring": 2.2}}, PlaceKitPiece.Detail.NEAR, &"kit/wall_arched")
		_assert_no_crack(builder, "the arched wall, seed %d" % place_seed)


func test_two_walls_in_an_l_corner_have_no_crack() -> void:
	for place_seed: int in SEEDS:
		var builder: PlaceBuilder = _builder(place_seed)
		var half: float = THICK * 0.5
		_wall().build(builder, Transform3D(Basis(), Vector3(-half, 0, 0)), {"length": 8.0, "height": 3.0,
				"thick": THICK}, PlaceKitPiece.Detail.NEAR, &"kit/corner_a")
		_wall().build(builder, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(0, 0, half)),
				{"length": 6.0, "height": 3.0, "thick": THICK}, PlaceKitPiece.Detail.NEAR, &"kit/corner_b")
		_assert_no_crack(builder, "the L corner, seed %d" % place_seed)


func test_a_wall_ending_against_another_walls_face_has_no_crack() -> void:
	for place_seed: int in SEEDS:
		var builder: PlaceBuilder = _builder(place_seed)
		var half: float = THICK * 0.5
		_wall().build(builder, Transform3D(Basis(), Vector3(-4.0, 0, 0)), {"length": 8.0, "height": 3.0,
				"thick": THICK, "abutted": [{"at": 4.0, "thick": THICK}]}, PlaceKitPiece.Detail.NEAR, &"kit/face")
		_wall().build(builder, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(0, 0, half)),
				{"length": 6.0, "height": 3.0, "thick": THICK, "abut_start": true}, PlaceKitPiece.Detail.NEAR,
				&"kit/abutting")
		_assert_no_crack(builder, "the end against a face, seed %d" % place_seed)


func test_an_abutting_end_runs_into_the_wall_it_meets_to_that_walls_middle() -> void:
	var wall: AshlarWall = _wall()
	var builder: PlaceBuilder = _builder(PLACE_SEED)
	var half: float = THICK * 0.5
	wall.build(builder, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(0, 0, half)),
			{"length": 6.0, "height": 3.0, "thick": THICK, "abut_start": true}, PlaceKitPiece.Detail.NEAR,
			&"kit/abutting")
	assert_almost_eq(wall.last_layout().length, 6.0 + half, 1e-6, "the abutting start runs on half a wall in")
	var least_z: float = INF
	for t: BuilderTriangle in builder.triangles():
		least_z = minf(least_z, minf(t.a.z, minf(t.b.z, t.c.z)))
	assert_almost_eq(least_z, 0.0, 0.02, "its end stands at the middle of the wall it meets")


func test_the_wall_joins_leave_no_seen_face_with_its_buried_corners_own_light() -> void:
	for place_seed: int in SEEDS:
		var half: float = THICK * 0.5
		var corner: PlaceBuilder = _builder(place_seed)
		_wall().build(corner, Transform3D(Basis(), Vector3(-half, 0, 0)), {"length": 8.0, "height": 3.0,
				"thick": THICK}, PlaceKitPiece.Detail.NEAR, &"kit/corner_a")
		_wall().build(corner, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(0, 0, half)),
				{"length": 6.0, "height": 3.0, "thick": THICK}, PlaceKitPiece.Detail.NEAR, &"kit/corner_b")
		_assert_lit(corner, "the L corner, seed %d" % place_seed)
		var face: PlaceBuilder = _builder(place_seed)
		_wall().build(face, Transform3D(Basis(), Vector3(-4.0, 0, 0)), {"length": 8.0, "height": 3.0,
				"thick": THICK, "abutted": [{"at": 4.0, "thick": THICK}]}, PlaceKitPiece.Detail.NEAR, &"kit/face")
		_wall().build(face, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(0, 0, half)),
				{"length": 6.0, "height": 5.6, "thick": THICK, "abut_start": true}, PlaceKitPiece.Detail.NEAR,
				&"kit/abutting")
		_assert_lit(face, "the end against a face, seed %d" % place_seed)
		var arched: PlaceBuilder = _builder(place_seed)
		_wall().build(arched, Transform3D.IDENTITY, {"length": 9.0, "height": 5.6, "thick": THICK,
				"opening": {"at": 4.5, "span": 3.2, "spring": 2.2}}, PlaceKitPiece.Detail.NEAR, &"kit/wall_arched")
		_assert_lit(arched, "the arched wall, seed %d" % place_seed)


func test_an_arch_an_arcade_and_a_column_alone_have_no_crack() -> void:
	var arch_builder: PlaceBuilder = _builder(PLACE_SEED)
	PlaceKitArch.new(_arch_knobs(), _budgets()).build(arch_builder, Transform3D.IDENTITY,
			{"span": 3.0, "thick": THICK, "spring": 2.2}, PlaceKitPiece.Detail.NEAR, &"kit/arch")
	_assert_no_crack(arch_builder, "the arch")
	var arcade_builder: PlaceBuilder = _builder(PLACE_SEED)
	PlaceKitArcade.new(_arch_knobs(), _budgets()).build(arcade_builder, Transform3D.IDENTITY,
			{"line": [Vector3(0, 0, 0), Vector3(18, 0, 0)], "bays": 6, "height": 2.6, "radius": 0.3},
			PlaceKitPiece.Detail.NEAR, &"kit/arcade")
	_assert_no_crack(arcade_builder, "the arcade")
	var column_builder: PlaceBuilder = _builder(PLACE_SEED)
	PlaceKitColumn.new(_arch_knobs(), _budgets()).build(column_builder, Transform3D.IDENTITY,
			{"height": 3.0, "radius": 0.3}, PlaceKitPiece.Detail.NEAR, &"kit/column")
	_assert_no_crack(column_builder, "the column")


func test_a_stair_a_switchback_a_terrace_and_a_retaining_wall_alone_have_no_crack() -> void:
	var from: Vector3 = Vector3(2.0, 0.0, 4.0)
	var stair_builder: PlaceBuilder = _builder(PLACE_SEED)
	PlaceKitStairs.new(_stair_knobs(), _budgets()).stairs(stair_builder, from, from + Vector3(11.6, 3.6, 0.0), 1.4,
			&"kit/stair")
	_assert_no_crack(stair_builder, "the stair")
	var switchback_builder: PlaceBuilder = _builder(PLACE_SEED)
	var to: Vector3 = from + Vector3(0.0, 3.6, 3 * (1.4 + _stair_knobs().flight_gap))
	PlaceKitStairs.new(_stair_knobs(), _budgets()).switchback(switchback_builder, from, to, 1.4, 3, &"kit/switchback")
	_assert_no_crack(switchback_builder, "the switchback")
	var terrace_builder: PlaceBuilder = _builder(PLACE_SEED)
	PlaceKitTerrace.new(_stair_knobs(), _wall_knobs(), _budgets()).terrace(terrace_builder, Vector3(0, 0, 10),
			Vector3(12, 0, 10), 1.8, &"kit/terrace", {"depth": 3.2, "stairs": [{"at": 9.0, "width": 1.4}]})
	_assert_no_crack(terrace_builder, "the terrace")
	var retaining_builder: PlaceBuilder = _builder(PLACE_SEED)
	PlaceKitTerrace.new(_stair_knobs(), _wall_knobs(), _budgets()).retaining_wall(retaining_builder,
			Vector3(0, 0, 10), Vector3(8, 0, 10), 1.8, &"kit/retaining_wall")
	_assert_no_crack(retaining_builder, "the retaining wall")


func test_a_gate_frame_with_each_leaf_in_its_wall_has_no_crack() -> void:
	for leaf: String in ["frame", "gate_lattice", "portcullis", "drawbridge"]:
		var builder: PlaceBuilder = _builder(PLACE_SEED)
		builder.room(&"south", [AABB(Vector3(-40, -1, 0), Vector3(80, 9, 5))] as Array[AABB])
		builder.room(&"north", [AABB(Vector3(-40, -1, -5), Vector3(80, 9, 5))] as Array[AABB])
		builder.room(&"yard")
		var wall: AshlarWall = _wall()
		wall.build(builder, Transform3D(Basis(), Vector3(-4.5, 0.0, 0.0)), {"length": 9.0, "height": 6.0,
				"thick": THICK, "room_front": &"south", "room_back": &"north",
				"opening": {"at": 4.5, "span": 3.0, "spring": 2.2}}, PlaceKitPiece.Detail.NEAR, &"kit/gate_wall")
		var gate: PlaceKitGate = PlaceKitGate.new(_gate_knobs(), _budgets())
		gate.gate_frame(wall, 2.4)
		match leaf:
			"gate_lattice":
				gate.gate_lattice("kit/gate/north")
			"portcullis":
				gate.portcullis("kit/portcullis/inner")
			"drawbridge":
				gate.drawbridge("kit/drawbridge/moat")
		_assert_no_crack(builder, "the gate frame with its %s" % leaf)


func test_a_rubble_wall_plain_and_with_a_door_windows_and_a_recess_has_no_crack() -> void:
	var cases: Dictionary = {"plain": [], "a door and two windows": [{"at": 1.2, "width": 0.6, "sill": 1.0,
			"head": 1.7}, {"at": 3.0, "width": 1.0, "sill": 0.0, "head": 2.1}, {"at": 4.8, "width": 0.6, "sill": 1.0,
			"head": 1.7}], "a blind recess": [{"at": 3.0, "width": 0.6, "sill": 1.0, "head": 1.7, "recess": 0.15}]}
	for what: String in cases:
		var builder: PlaceBuilder = _builder(PLACE_SEED)
		PlaceKitRubbleWall.new(_house_knobs(), _budgets()).build(builder, Transform3D.IDENTITY, {"length": 6.0,
				"height": 3.0, "thick": 0.5, "openings": cases[what]}, PlaceKitPiece.Detail.NEAR, &"kit/rubble_wall")
		_assert_no_crack(builder, "the rubble wall, %s," % what)


func test_a_roof_of_each_covering_alone_has_no_crack() -> void:
	for covering: StringName in PlaceKitHouseKnobs.COVERINGS:
		var builder: PlaceBuilder = _builder(PLACE_SEED)
		PlaceKitRoof.new(_house_knobs()).build(builder, Transform3D.IDENTITY, 5.0, 6.0, 3.0, covering,
				PlaceKitDraws.new(builder.seed_for(&"kit/roof")), SHADER)
		_assert_no_crack(builder, "the %s roof" % covering)


func test_a_house_of_each_size_has_no_crack() -> void:
	for size: StringName in PlaceKitHouseKnobs.SIZES:
		for enterable: bool in [false, true]:
			var builder: PlaceBuilder = _builder(PLACE_SEED)
			PlaceKitHouse.new(_house_knobs(), _budgets()).house(builder, Vector3.ZERO, size, Vector3.BACK, enterable,
					StringName("kit/house_%s" % size))
			_assert_no_crack(builder, "the %s house%s" % [size, " entered" if enterable else ""])


func test_a_rampart_a_tower_and_a_keep_alone_have_no_crack() -> void:
	var k: PlaceKitTowerKnobs = _tower_knobs()
	var span: float = 6 * k.figure(&"rampart", &"merlon_width") + 5 * k.figure(&"rampart", &"crenel_width")
	var butt: float = span + k.figure(&"rampart", &"parapet_thick")
	var start: Vector3 = Vector3(1.0, 0.0, 14.5)
	var rampart_builder: PlaceBuilder = _builder(PLACE_SEED)
	PlaceKitRampart.new(_house_knobs(), k, _budgets()).build(rampart_builder, Transform3D.IDENTITY,
			{"line": PackedVector3Array([start, start + Vector3(span, 0, 0), start + Vector3(span, 0, -butt)]),
			"height": 5.0}, PlaceKitPiece.Detail.NEAR, &"kit/rampart")
	_assert_no_crack(rampart_builder, "the rampart")
	for profile: StringName in PlaceKitTower.PROFILES:
		var tower_builder: PlaceBuilder = _builder(PLACE_SEED)
		PlaceKitTower.new(_house_knobs(), _tower_knobs(), _stair_knobs(), _budgets()).tower(tower_builder, Vector3.ZERO,
				Vector2(10.05, 9.5), 18.0, 5, &"kit/tower", {"profile": profile})
		_assert_no_crack(tower_builder, "the %s tower" % profile)
		var keep_builder: PlaceBuilder = _builder(PLACE_SEED)
		PlaceKitKeep.new(_house_knobs(), _tower_knobs(), _stair_knobs(), _budgets()).keep(keep_builder, Vector3.ZERO,
				Vector2(16.0, 14.0), 4, &"kit/keep", {"profile": profile})
		_assert_no_crack(keep_builder, "the %s keep" % profile)


func test_rock_masses_and_a_cliff_with_its_ledge_on_the_ground_have_no_crack_and_no_buried_light() -> void:
	# Story 028: each piece is a closed convex solid, so pieces sunk into each other and into the
	# ground weld with no crack and leave no seen face with its buried corners' own light.
	for place_seed: int in SEEDS:
		var builder: PlaceBuilder = _builder(place_seed)
		_ground(builder, Rect2(-12.0, -14.0, 44.0, 28.0))
		var rock: PlaceRock = PlaceRock.new(builder, _rock_knobs(), _budgets())
		rock.rock_mass(&"kit/boulder", Vector3(-6.0, 0.0, 6.0), Vector3(6.0, 3.0, 4.5), 12)
		rock.rock_mass(&"kit/knuckle", Vector3(24.0, 0.0, 7.0), Vector3(3.0, 2.4, 2.6), 9)
		rock.rock_mass(&"kit/tor", Vector3(8.0, 0.0, -9.0), Vector3(9.0, 4.5, 6.0), 16)
		rock.cliff_face(&"kit/crags", PackedVector3Array([Vector3(0, 0, 0), Vector3(16, 0, 0)]), 5.0,
				PackedVector3Array([Vector3(0, 0.3, -0.9), Vector3(16, 2.3, -0.9)]))
		_assert_no_crack(builder, "the rocks and the cliff, seed %d" % place_seed)
		_assert_lit(builder, "the rocks and the cliff, seed %d" % place_seed)


func test_a_stone_bridge_and_a_rope_bridge_alone_have_no_crack_and_no_buried_light() -> void:
	# Story 045 lead ruling 3: kit masonry is checked by baking it; the rope bridge too.
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitBridgeKnobs = PlaceKitBridgeKnobs.read_file(PlaceKitBridgeKnobs.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped bridge knobs read clean: %s" % [problems])
	for place_seed: int in SEEDS:
		var stone_builder: PlaceBuilder = _builder(place_seed)
		PlaceKitStoneBridge.new(knobs, _arch_knobs(), _budgets()).build(stone_builder, Transform3D.IDENTITY,
				{"from": Vector3(-20, 15, 0), "to": Vector3(20, 15, 0),
				"ground": func(_x: float, _z: float) -> float: return 0.0}, PlaceKitPiece.Detail.NEAR, &"kit/bridge")
		_assert_no_crack(stone_builder, "the stone bridge, seed %d" % place_seed)
		var rope_builder: PlaceBuilder = _builder(place_seed)
		PlaceKitRopeBridge.new(knobs, _budgets()).build(rope_builder, Transform3D.IDENTITY,
				{"from": Vector3(-20, 8, 10), "to": Vector3(20, 8, 10), "sag": 3.0}, PlaceKitPiece.Detail.NEAR,
				&"kit/rope_bridge")
		_assert_no_crack(rope_builder, "the rope bridge, seed %d" % place_seed)
		if place_seed == PLACE_SEED:
			_assert_lit(stone_builder, "the stone bridge")
			_assert_lit(rope_builder, "the rope bridge")


func test_a_lift_a_door_and_a_rotating_bridge_alone_have_no_crack_and_no_buried_light() -> void:
	# Story 050 lead ruling 3: the mechanisms pass the kit's crack and light tests, parts and all.
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitMechanismKnobs = PlaceKitMechanismKnobs.read_file(PlaceKitMechanismKnobs.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped mechanism knobs read clean: %s" % [problems])
	for place_seed: int in SEEDS:
		var lift_builder: PlaceBuilder = _builder(place_seed)
		PlaceKitLift.new(knobs, _budgets()).build(lift_builder, Transform3D.IDENTITY,
				{"width": 2.0, "depth": 2.0, "rise": 4.0}, PlaceKitPiece.Detail.NEAR, &"kit/lift")
		_assert_no_crack(lift_builder, "the lift, seed %d" % place_seed)
		var door_builder: PlaceBuilder = _builder(place_seed)
		_ground(door_builder, Rect2(-4, -4, 8, 8))
		PlaceKitDoor.new(knobs, _budgets()).build(door_builder, Transform3D.IDENTITY, {"width": 1.2, "height": 2.2},
				PlaceKitPiece.Detail.NEAR, &"kit/door")
		_assert_no_crack(door_builder, "the door, seed %d" % place_seed)
		var bridge_builder: PlaceBuilder = _builder(place_seed)
		PlaceKitRotatingBridge.new(knobs, _budgets()).build(bridge_builder, Transform3D(Basis(), Vector3(0, 6, 0)),
				{"length": 8.0, "width": 2.2, "height": 6.0}, PlaceKitPiece.Detail.NEAR, &"kit/rotating_bridge")
		_assert_no_crack(bridge_builder, "the rotating bridge, seed %d" % place_seed)
		if place_seed == PLACE_SEED:
			_assert_lit(lift_builder, "the lift")
			_assert_lit(door_builder, "the door")
			_assert_lit(bridge_builder, "the rotating bridge")


func test_a_plate_a_lever_and_a_counterweight_alone_have_no_crack_and_no_buried_light() -> void:
	# Story 051 lead ruling 1: the triggers pass the kit's crack and light tests, parts and all.
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitMechanismKnobs = PlaceKitMechanismKnobs.read_file(PlaceKitMechanismKnobs.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped mechanism knobs read clean: %s" % [problems])
	for place_seed: int in SEEDS:
		var plate_builder: PlaceBuilder = _builder(place_seed)
		_ground(plate_builder, Rect2(-4, -4, 8, 8))
		PlaceKitPlate.new(knobs, _budgets()).plate("kit/plate", plate_builder, Transform3D.IDENTITY,
				{"width": 1.0, "depth": 1.0})
		_assert_no_crack(plate_builder, "the plate, seed %d" % place_seed)
		var lever_builder: PlaceBuilder = _builder(place_seed)
		_ground(lever_builder, Rect2(-4, -4, 8, 8))
		PlaceKitLever.new(knobs, _budgets()).lever("kit/lever", lever_builder, Transform3D.IDENTITY, {})
		_assert_no_crack(lever_builder, "the lever, seed %d" % place_seed)
		var weight_builder: PlaceBuilder = _builder(place_seed)
		_ground(weight_builder, Rect2(-4, -4, 8, 8))
		PlaceKitCounterweight.new(knobs, _budgets()).counterweight("kit/counterweight", weight_builder,
				Transform3D.IDENTITY, {"width": 0.8, "depth": 0.6, "height": 0.8, "drop": 4.0, "partner": "kit/lift"})
		_assert_no_crack(weight_builder, "the counterweight, seed %d" % place_seed)
		if place_seed == PLACE_SEED:
			_assert_lit(plate_builder, "the plate")
			_assert_lit(lever_builder, "the lever")
			_assert_lit(weight_builder, "the counterweight")


# Lays level ground over `area` (x, z) at height 0 in 2 m squares, as a terrain lies under rock.
func _ground(builder: PlaceBuilder, area: Rect2) -> void:
	var step: float = 2.0
	var x: float = area.position.x
	while x < area.end.x - 1e-6:
		var z: float = area.position.y
		while z < area.end.y - 1e-6:
			builder.quad(SHADER, Vector3(x, 0, z), Vector3(x + step, 0, z), Vector3(x + step, 0, z + step),
					Vector3(x, 0, z + step), Vector3.UP)
			z += step
		x += step


func _rock_knobs() -> PlaceRockKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceRockKnobs = PlaceRockKnobs.read_file(PlaceRockKnobs.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped rock knobs read clean: %s" % [problems])
	return knobs


# Welds `builder`'s triangles and fails once for each crack, naming `what`. A piece over its
# budget still builds; budgets are held by each piece's own tests, so only other refusals fail here.
func _assert_no_crack(builder: PlaceBuilder, what: String) -> void:
	var refused: PackedStringArray = PackedStringArray()
	for line: String in builder.check():
		if not line.contains("over its budget"):
			refused.append(line)
	assert_eq(refused.size(), 0, "%s is built clean: %s" % [what, refused])
	assert_true(builder.triangles().size() > 0, "%s is built" % what)
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var lines: PackedStringArray = PlaceOpenEdges.faults(PlaceWeld.weld(triangles), triangles)
	var shown: PackedStringArray = lines.slice(0, 3)
	assert_eq(lines.size(), 0, "%s has %d cracks: %s" % [what, lines.size(), "\n".join(shown)])


# Welds `builder`'s triangles, bakes their light under zone_proving's sun as the light step does,
# and fails once for each seen face left with its buried corners' own light, naming `what`.
func _assert_lit(builder: PlaceBuilder, what: String) -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceLightKnobs = PlaceLightKnobs.read_file(PlaceLightKnobs.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped light knobs read clean: %s" % [problems])
	if knobs == null:
		return
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = PlaceWeld.weld(triangles)
	var light: PlaceLightBake = PlaceLightBake.new(PlaceLightBake.sun_direction(SUN_YAW, SUN_PITCH), knobs)
	light.set_scene(triangles, builder.parts())
	light.bake(mesh, triangles)
	var lines: PackedStringArray = light.unfilled_faults(mesh, triangles)
	assert_true(light.has_state_for(mesh), "%s's light state is its mesh's" % what)
	assert_eq(lines.size(), 0, "%s has %d faces keeping buried corners' light: %s"
			% [what, lines.size(), "\n".join(lines.slice(0, 4))])


func _wall() -> AshlarWall:
	return AshlarWall.new(_wall_knobs(), _budgets(), _arch_knobs())


func _wall_knobs() -> PlaceKitWallKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitWallKnobs = PlaceKitWallKnobs.read_file(PlaceKitWallKnobs.FILE, ROW, problems)
	assert_eq(problems.size(), 0, "the shipped wall knobs read clean: %s" % [problems])
	return knobs


func _arch_knobs() -> PlaceKitArchKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitArchKnobs = PlaceKitArchKnobs.read_file(PlaceKitArchKnobs.FILE, ROW, problems)
	assert_eq(problems.size(), 0, "the shipped arch knobs read clean: %s" % [problems])
	return knobs


func _stair_knobs() -> PlaceKitStairKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitStairKnobs = PlaceKitStairKnobs.read_file(PlaceKitStairKnobs.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped stair knobs read clean: %s" % [problems])
	return knobs


func _gate_knobs() -> PlaceKitGateKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitGateKnobs = PlaceKitGateKnobs.read_file(PlaceKitGateKnobs.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped gate knobs read clean: %s" % [problems])
	return knobs


func _house_knobs() -> PlaceKitHouseKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitHouseKnobs = PlaceKitHouseKnobs.read_file(PlaceKitHouseKnobs.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped house knobs read clean: %s" % [problems])
	return knobs


func _tower_knobs() -> PlaceKitTowerKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitTowerKnobs = PlaceKitTowerKnobs.read_file(PlaceKitTowerKnobs.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped tower knobs read clean: %s" % [problems])
	return knobs


func _budgets() -> PlaceKitBudgets:
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped budgets read clean: %s" % [problems])
	return budgets


func _builder(place_seed: int) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(place_seed)
	builder.room(&"yard", [AABB(Vector3(-60, -10, -60), Vector3(120, 40, 120))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	var problems: PackedStringArray = PackedStringArray()
	builder.set_wear(PlaceWearKnobs.read_file(PlaceWearKnobs.FILE, ROW, problems))
	assert_eq(problems.size(), 0, "the shipped wear row reads clean: %s" % [problems])
	return builder
