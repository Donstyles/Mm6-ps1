## Place pipeline story 049: the cavity term (`PlaceCavity`, the bake step `cavity`) darkens the light
## baked in the vertices in an inner corner and at a wall's foot, leaves open flat ground, its `s` and
## `shadow_keep` as they were, gives two bakes the same bytes, says its time in the report, and at
## strength 0 changes nothing. Each test bakes its own fixture at a strength above 0 (lead ruling 2);
## the shipped places keep strength 0 (lead ruling 1).
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
## A cell so large each fixture is one piece.
const ONE_PIECE: float = 1024.0
## The sun: from the south-west, 40 degrees up.
const SUN_YAW: float = 225.0
const SUN_PITCH: float = 40.0
## The strength the term's tests run at, and a part strength for the report line.
const FULL: float = 1.0
const PART: float = 0.5
## The corner fixture: two walls `WALL_LENGTH` m long and `WALL_HEIGHT` m high meeting at the origin
## (wall A in the plane x = 0 facing +x, wall B in z = 0 facing +z), on a floor `FLOOR_SIDE` m square,
## all in `TILE` m quads, so there are vertices at the points read.
const WALL_LENGTH: float = 4.0
const WALL_HEIGHT: float = 3.0
const FLOOR_SIDE: float = 6.0
const TILE: float = 0.5
## The points read: the inner corner and wall A's middle at `READ_HEIGHT` m (1.5 m from the floor, so
## only the other wall is in the corner's reach); wall A's foot and the point 1 m above it.
const READ_HEIGHT: float = 1.5
const CORNER_AT: Vector3 = Vector3(0, 1.5, 0)
const MID_WALL_AT: Vector3 = Vector3(0, 1.5, 2)
const FOOT_AT: Vector3 = Vector3(0, 0, 2)
const ONE_UP_AT: Vector3 = Vector3(0, 1, 2)
## The open ground fixture: `OPEN_SIDE` m square in 1 m quads, nothing on it.
const OPEN_SIDE: float = 12.0
## The most a channel of open ground's light may change: one step of an 8-bit channel.
const ONE_STEP: float = 1.0 / 255.0
## How near a corner is to a point to be at it, in metres; and how near a facing to count as one.
const NEAR: float = 1e-4
const SAME_FACING: float = 0.99


# --- an inner corner and a wall's foot ----------------------------------------------------------

func test_an_inner_corner_of_two_walls_is_darker_than_mid_wall_by_at_least_cavity_min() -> void:
	# Arrange
	var builder: PlaceBuilder = _corner_place()
	var knobs: PlaceLightKnobs = _shipped()
	var before: BakeMesh = _bake_without(builder, knobs)

	# Act
	var after: BakeMesh = _bake(builder, knobs, FULL)

	# Assert: the term's own darkening, the light after over the light before, so the sky the corner
	# already loses to the other wall does not count.
	var corner: PackedFloat32Array = _kept(before, after, builder, CORNER_AT, Vector3.RIGHT)
	var corner_b: PackedFloat32Array = _kept(before, after, builder, CORNER_AT, Vector3.BACK)
	var mid: PackedFloat32Array = _kept(before, after, builder, MID_WALL_AT, Vector3.RIGHT)
	assert_true(corner.size() > 0 and corner_b.size() > 0 and mid.size() > 0,
			"the corner on both walls and mid-wall are found: %d, %d, %d" % [corner.size(), corner_b.size(), mid.size()])
	var bar: float = _least(mid) - knobs.cavity_min
	assert_le(_most(corner), bar, "wall A's corner keeps %s of its light, mid-wall %s; cavity_min %s"
			% [_most(corner), _least(mid), knobs.cavity_min])
	assert_le(_most(corner_b), bar, "wall B's corner keeps %s of its light, mid-wall %s; cavity_min %s"
			% [_most(corner_b), _least(mid), knobs.cavity_min])


func test_a_walls_foot_is_darker_than_1_m_up() -> void:
	# Arrange
	var builder: PlaceBuilder = _corner_place()
	var knobs: PlaceLightKnobs = _shipped()
	var before: BakeMesh = _bake_without(builder, knobs)

	# Act
	var after: BakeMesh = _bake(builder, knobs, FULL)

	# Assert
	var foot: PackedFloat32Array = _kept(before, after, builder, FOOT_AT, Vector3.RIGHT)
	var up: PackedFloat32Array = _kept(before, after, builder, ONE_UP_AT, Vector3.RIGHT)
	var foot_light: float = _light_at(after, builder, FOOT_AT, Vector3.RIGHT)
	var up_light: float = _light_at(after, builder, ONE_UP_AT, Vector3.RIGHT)
	assert_true(foot.size() > 0 and up.size() > 0, "the foot and 1 m up are found: %d, %d" % [foot.size(), up.size()])
	assert_true(_most(foot) < _least(up), "the foot keeps %s of its light, 1 m up %s" % [_most(foot), _least(up)])
	assert_true(foot_light < up_light, "the foot's light %s is under 1 m up's %s" % [foot_light, up_light])


# --- open flat ground ---------------------------------------------------------------------------

func test_open_flat_ground_changes_by_at_most_one_step_and_keeps_s_and_shadow_keep() -> void:
	# Arrange
	var builder: PlaceBuilder = _open_place()
	var knobs: PlaceLightKnobs = _shipped()
	var before: BakeMesh = _bake_without(builder, knobs)
	var tones_before: PlaceShadowTones = PlaceShadowTones.derive(before, builder.triangles(), builder.rooms(), knobs)

	# Act
	var after: BakeMesh = _bake(builder, knobs, FULL)
	var tones_after: PlaceShadowTones = PlaceShadowTones.derive(after, builder.triangles(), builder.rooms(), knobs)

	# Assert
	assert_eq(after.corners, before.corners, "the same mesh")
	var largest: float = 0.0
	for i: int in before.corners.size():
		for pair: Array in [[before.corner_sky[i], after.corner_sky[i]], [before.corner_sun[i], after.corner_sun[i]]]:
			var was: Color = pair[0]
			var now: Color = pair[1]
			largest = maxf(largest, maxf(absf(now.r - was.r), maxf(absf(now.g - was.g), absf(now.b - was.b))))
	assert_le(largest, ONE_STEP, "the largest change of a channel on open ground: %s" % largest)
	assert_eq(after.corner_share, before.corner_share, "s is unchanged")
	assert_eq(tones_after.shadow_keep, tones_before.shadow_keep, "shadow_keep is the same")
	assert_true(tones_before.open_samples > 0, "open ground in full sun was found: %d" % tones_before.open_samples)


# --- the same twice, and the report -------------------------------------------------------------

func test_two_bakes_of_the_same_sources_through_the_splits_are_byte_identical() -> void:
	# Arrange
	var knobs: PlaceLightKnobs = _shipped()

	# Act
	var first: String = _digest(_bytes_through_splits(_corner_place(), knobs))
	var second: String = _digest(_bytes_through_splits(_corner_place(), knobs))

	# Assert
	assert_ne(first, _digest(PackedByteArray()), "a bake")
	assert_eq(first, second, "two bakes give the same bytes")


func test_the_cavity_step_runs_after_the_light_and_before_the_splits_and_its_line_gives_its_time() -> void:
	# Arrange
	var builder: PlaceBuilder = _corner_place()
	var knobs: PlaceLightKnobs = _shipped()
	knobs.cavity_strength = PART

	# Act
	var context: BakeContext = _step_run(builder, knobs)

	# Assert
	var at: int = PlaceBake.ORDER.find(&"cavity")
	assert_true(at > 0, "cavity is in the order")
	assert_eq(PlaceBake.ORDER[at - 1], &"light", "after the light")
	assert_eq(PlaceBake.ORDER[at + 1], &"sun_split_walkable", "before the splits for s")
	# The bake is reached through its loaded script, held as Object (tests/README.md, leak traps).
	var bake: Object = load("res://tools/place/bake/place_bake.gd")
	var steps: Array[BakeStep] = bake.call("steps")
	assert_eq(PlaceBake.check_order(steps), PackedStringArray(), "the steps' order is whole")
	var names: Array[StringName] = []
	for step: BakeStep in steps:
		names.append(step.step_name())
	assert_true(names.has(&"cavity"), "the bake runs the step, so `PlaceBake.run` times it: %s" % [names])
	var pattern: RegEx = RegEx.create_from_string(
			"^cavity: strength 0\\.5 \\(light knobs\\), reach 1\\.5 m, \\d+ rays over the sphere; \\d+ samples, \\d+ rays; \\d+\\.\\d{3} s$")
	var found: String = ""
	for line: String in context.report.lines:
		if pattern.search(line) != null:
			found = line
	assert_ne(found, "", "the cavity line gives its figures and its time: %s" % [context.report.lines])


# --- strength 0 ---------------------------------------------------------------------------------

func test_at_strength_0_from_the_knobs_or_the_place_script_nothing_changes() -> void:
	# Arrange
	var knobs: PlaceLightKnobs = _shipped()
	var plain: String = _digest(_mesh_bytes(_bake_without(_corner_place(), knobs)))
	var by_script: PlaceBuilder = _corner_place()
	by_script.set_cavity_strength(0.0)
	var strong: PlaceLightKnobs = _shipped()
	strong.cavity_strength = FULL
	var turned_on: PlaceBuilder = _corner_place()
	turned_on.set_cavity_strength(FULL)

	# Act
	var off_by_knobs: BakeContext = _step_run(_corner_place(), knobs)
	var off_by_script: BakeContext = _step_run(by_script, strong)
	var on_by_script: BakeContext = _step_run(turned_on, knobs)

	# Assert
	assert_eq(knobs.cavity_strength, 0.0, "the shipped strength is 0 (lead ruling 1)")
	assert_eq(_digest(_mesh_bytes(off_by_knobs.value(&"mesh"))), plain, "knobs at 0: the same bytes")
	assert_eq(_digest(_mesh_bytes(off_by_script.value(&"mesh"))), plain, "the script's 0 over knobs at 1: the same bytes")
	assert_false((off_by_knobs.value(&"light") as PlaceLightBake).cavity_factor.is_valid(), "no term kept for later samples")
	assert_ne(_digest(_mesh_bytes(on_by_script.value(&"mesh"))), plain, "the script's 1 over knobs at 0 turns it on")
	assert_true(_has_line(off_by_knobs, "cavity: strength %s (light knobs): off, nothing changed" % 0.0),
			"the line says off: %s" % [off_by_knobs.report.lines])
	assert_true(_has_line(off_by_script, "cavity: strength %s (place script): off, nothing changed" % 0.0),
			"and whose 0: %s" % [off_by_script.report.lines])
	var refused: PlaceBuilder = _corner_place()
	refused.set_cavity_strength(FULL + PART)
	assert_eq(refused.errors().size(), 1, "a strength over 1 is refused: %s" % [refused.errors()])


# --- fixtures and helpers -----------------------------------------------------------------------

## The two walls meeting at the origin on the floor (see the constants), in one open room.
func _corner_place() -> PlaceBuilder:
	var builder: PlaceBuilder = _open_room()
	_grid(builder, Vector3.ZERO, Vector3(TILE, 0, 0), Vector3(0, 0, TILE), int(FLOOR_SIDE / TILE),
			int(FLOOR_SIDE / TILE), Vector3.UP)
	_grid(builder, Vector3.ZERO, Vector3(0, 0, TILE), Vector3(0, TILE, 0), int(WALL_LENGTH / TILE),
			int(WALL_HEIGHT / TILE), Vector3.RIGHT)
	_grid(builder, Vector3.ZERO, Vector3(TILE, 0, 0), Vector3(0, TILE, 0), int(WALL_LENGTH / TILE),
			int(WALL_HEIGHT / TILE), Vector3.BACK)
	return builder


## Open flat ground, `OPEN_SIDE` m square in 1 m quads, in one open room.
func _open_place() -> PlaceBuilder:
	var builder: PlaceBuilder = _open_room()
	_grid(builder, Vector3.ZERO, Vector3(1, 0, 0), Vector3(0, 0, 1), int(OPEN_SIDE), int(OPEN_SIDE), Vector3.UP)
	return builder


func _open_room() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-10, -5, -10), Vector3(40, 30, 40))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	return builder


# Quads from `origin`, `across` by `up` each, `count_across` by `count_up` of them, facing `toward`.
func _grid(builder: PlaceBuilder, origin: Vector3, across: Vector3, up: Vector3, count_across: int, count_up: int,
		toward: Vector3) -> void:
	for i: int in count_across:
		for j: int in count_up:
			var a: Vector3 = origin + across * i + up * j
			builder.quad(SHADER, a, a + across, a + across + up, a + up, toward)


func _shipped() -> PlaceLightKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceLightKnobs = PlaceLightKnobs.read_file(PlaceLightKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped light knobs read")
	return knobs


func _mesh_of(builder: PlaceBuilder) -> BakeMesh:
	var mesh: BakeMesh = PlaceWeld.weld(builder.triangles())
	PlaceCellCut.cut(mesh, ONE_PIECE)
	return mesh


func _light_of(builder: PlaceBuilder, knobs: PlaceLightKnobs) -> PlaceLightBake:
	var light: PlaceLightBake = PlaceLightBake.new(PlaceLightBake.sun_direction(SUN_YAW, SUN_PITCH), knobs)
	light.set_scene(builder.triangles(), builder.parts())
	return light


# The fixture's mesh lit, the term never called: the bake without it.
func _bake_without(builder: PlaceBuilder, knobs: PlaceLightKnobs) -> BakeMesh:
	var mesh: BakeMesh = _mesh_of(builder)
	_light_of(builder, knobs).bake(mesh, builder.triangles())
	return mesh


# The fixture's mesh lit and darkened by the term at `strength`.
func _bake(builder: PlaceBuilder, knobs: PlaceLightKnobs, strength: float) -> BakeMesh:
	var mesh: BakeMesh = _mesh_of(builder)
	var light: PlaceLightBake = _light_of(builder, knobs)
	light.bake(mesh, builder.triangles())
	PlaceCavity.apply(mesh, builder.triangles(), builder.parts(), light, knobs, strength)
	return mesh


# The cavity step run on the fixture, lit, with `knobs`.
func _step_run(builder: PlaceBuilder, knobs: PlaceLightKnobs) -> BakeContext:
	var mesh: BakeMesh = _mesh_of(builder)
	var light: PlaceLightBake = _light_of(builder, knobs)
	light.bake(mesh, builder.triangles())
	var context: BakeContext = BakeContext.new()
	context.light_knobs = knobs
	context.begin(_Writes.new())
	context.write(&"builder", builder)
	context.write(&"mesh", mesh)
	context.write(&"light", light)
	var step: PlaceBakeSteps.StepCavity = PlaceBakeSteps.StepCavity.new()
	context.begin(step)
	step.run(context)
	return context


# The bytes of the fixture lit, darkened at full strength, split for `s` both ways and given its tones.
func _bytes_through_splits(builder: PlaceBuilder, knobs: PlaceLightKnobs) -> PackedByteArray:
	var mesh: BakeMesh = _mesh_of(builder)
	var light: PlaceLightBake = _light_of(builder, knobs)
	light.bake(mesh, builder.triangles())
	PlaceCavity.apply(mesh, builder.triangles(), builder.parts(), light, knobs, FULL)
	for walkable: bool in [true, false]:
		PlaceSunSplit.split(mesh, builder.triangles(), light, knobs.sun_share_edge, walkable, knobs.sun_share_step,
				knobs.sun_share_least)
	var tones: PlaceShadowTones = PlaceShadowTones.derive(mesh, builder.triangles(), builder.rooms(), knobs)
	return _mesh_bytes(mesh) + var_to_bytes([tones.shadow_keep, tones.shade_light, mesh.corner_keep])


# The SHA-256 of `bytes`, so a failed comparison prints two short lines.
func _digest(bytes: PackedByteArray) -> String:
	var hashing: HashingContext = HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	if not bytes.is_empty():
		hashing.update(bytes)
	return hashing.finish().hex_encode()


func _mesh_bytes(mesh: BakeMesh) -> PackedByteArray:
	return var_to_bytes([mesh.positions, mesh.corners, mesh.sources, mesh.corner_share, mesh.corner_sky, mesh.corner_sun])


# Per corner at `at` on a face toward `facing`: the share of its light (sky plus sun times `s`) the
# term left, `after` over `before` (the same mesh).
func _kept(before: BakeMesh, after: BakeMesh, builder: PlaceBuilder, at: Vector3, facing: Vector3) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	if before.corners != after.corners:
		return out
	for i: int in _corners_at(after, builder, at, facing):
		var was: float = _light(before, i)
		if was > 0.0:
			out.append(_light(after, i) / was)
	return out


# The least light of the corners at `at` on a face toward `facing`.
func _light_at(mesh: BakeMesh, builder: PlaceBuilder, at: Vector3, facing: Vector3) -> float:
	var least: float = INF
	for i: int in _corners_at(mesh, builder, at, facing):
		least = minf(least, _light(mesh, i))
	return least


func _corners_at(mesh: BakeMesh, builder: PlaceBuilder, at: Vector3, facing: Vector3) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for i: int in mesh.corners.size():
		var tri: BuilderTriangle = builder.triangles()[mesh.sources[i / 3]]
		if mesh.positions[mesh.corners[i]].distance_to(at) < NEAR and tri.facing().dot(facing) >= SAME_FACING:
			out.append(i)
	return out


func _light(mesh: BakeMesh, i: int) -> float:
	var sky: Color = mesh.corner_sky[i]
	var sun: Color = mesh.corner_sun[i]
	return sky.r + sky.g + sky.b + (sun.r + sun.g + sun.b) * mesh.corner_share[i]


func _least(values: PackedFloat32Array) -> float:
	var least: float = INF
	for v: float in values:
		least = minf(least, v)
	return least


func _most(values: PackedFloat32Array) -> float:
	var most: float = -INF
	for v: float in values:
		most = maxf(most, v)
	return most


func _has_line(context: BakeContext, start: String) -> bool:
	for line: String in context.report.lines:
		if line.begins_with(start):
			return true
	return false


## A step that may write what the cavity step reads.
class _Writes:
	extends BakeStep

	func step_name() -> StringName:
		return &"test_writes"

	func outputs() -> Array[StringName]:
		return [&"builder", &"mesh", &"light"] as Array[StringName]
