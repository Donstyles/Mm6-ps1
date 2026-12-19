## Place pipeline story 093 ruling 8: the light bake's last fill round. A corner no round filled, on
## a face with an open point, takes the light worked at the nearest open point of that face (a rail
## sunk in a post at both ends); a face with no open point is left alone, and `unfilled_faults`
## still fails a seen face whose corners keep their buried light.
extends "res://tests/support/test_case.gd"

const CELL: float = 64.0


func test_a_rails_corners_sunk_in_posts_take_the_light_of_the_open_face_and_the_bake_raises_no_fault() -> void:
	# Arrange
	var builder: PlaceBuilder = PlaceBuryFixtures.rail_place()
	assert_eq(builder.errors().size(), 0, "the fixture builds: %s" % [builder.errors()])
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = _cut(builder)
	var light: PlaceLightBake = PlaceBuryFixtures.light(builder)

	# Act
	light.bake(mesh, triangles)

	# Assert
	var long_corners: int = 0
	var probe: int = 0
	for t: int in mesh.triangle_count():
		var tri: BuilderTriangle = triangles[mesh.sources[t]]
		var p: Array[Vector3] = [mesh.corner(t, 0), mesh.corner(t, 1), mesh.corner(t, 2)]
		if PlaceBuryFixtures.rail_part(tri, p[0], p[1], p[2]) != "long":
			continue
		for k: int in 3:
			var i: int = t * 3 + k
			long_corners += 1
			assert_eq(light.raw_buried[i], 1, "the rail corner at %s starts buried in its post" % p[k])
			assert_eq(light.fill_round[i], PlaceLightBake.LAST_ROUND, "the rail corner at %s is filled by the last round" % p[k])
			# The nearest open middle of the two edges at the corner: the light it must hold.
			var near: Vector3 = Vector3.INF
			for other: int in [(k + 1) % 3, (k + 2) % 3]:
				var middle: Vector3 = (p[k] + p[other]) * 0.5
				if PlaceBuryFixtures.rail_open(middle) and p[k].distance_to(middle) < p[k].distance_to(near):
					near = middle
			assert_true(near != Vector3.INF, "the rail corner at %s has an open edge middle beside it" % p[k])
			probe -= 1
			var open: Array = light.sample_at(probe, near, tri.facing())
			assert_false(open[4], "the rail's edge middle at %s is not buried" % near)
			assert_true((open[1] as Color).r > 0.0, "the open rail at %s is lit by the sky: %s" % [near, open[1]])
			assert_eq(mesh.corner_sky[i], open[1], "the rail corner at %s holds the sky light worked at %s" % [p[k], near])
			assert_eq(mesh.corner_sun[i], open[2], "the rail corner at %s holds the sun light worked at %s" % [p[k], near])
			assert_eq(mesh.corner_share[i], float(open[3]), "the rail corner at %s holds the s worked at %s" % [p[k], near])
			assert_eq(light.solid_share[i], float(open[5]), "the rail corner at %s holds the solid s worked at %s" % [p[k], near])
	assert_true(long_corners > 0, "rail corners on its long faces: %d" % long_corners)
	assert_eq(light.last_corners, long_corners, "the report counts the last round's corners")
	assert_eq(light.unfilled_faults(mesh, triangles).size(), 0, "no unfilled fault: %s" % [light.unfilled_faults(mesh, triangles)])


func test_a_face_with_no_open_point_keeps_its_buried_corners_and_a_seen_face_left_unfilled_is_still_faulted() -> void:
	# Arrange
	var builder: PlaceBuilder = PlaceBuryFixtures.rail_place()
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = _cut(builder)
	var light: PlaceLightBake = PlaceBuryFixtures.light(builder)
	light.bake(mesh, triangles)

	# Assert: the end caps, inside the posts whole, are not filled and raise no fault.
	var cap_corners: int = 0
	var rounds: PackedByteArray = light.fill_round.duplicate()
	var long_faces: int = 0
	for t: int in mesh.triangle_count():
		var part: String = PlaceBuryFixtures.rail_part(triangles[mesh.sources[t]], mesh.corner(t, 0), mesh.corner(t, 1), mesh.corner(t, 2))
		for k: int in 3:
			if part == "cap":
				cap_corners += 1
				assert_eq(light.fill_round[t * 3 + k], PlaceLightBake.NEVER_FILLED,
						"the end cap's corner at %s, its face inside the post whole, keeps its own light" % mesh.corner(t, k))
			elif part == "long":
				rounds[t * 3 + k] = PlaceLightBake.NEVER_FILLED
		long_faces += 1 if part == "long" else 0
	assert_true(cap_corners > 0, "end cap corners: %d" % cap_corners)
	assert_eq(light.unfilled_faults(mesh, triangles).size(), 0, "the caps raise no fault")

	# Act: the corner state of a bake whose last round did not reach the rail's long faces.
	light.keep_state(mesh, light.raw_share, light.raw_sky, light.raw_sun, light.raw_buried, rounds, light.solid_share)

	# Assert
	assert_eq(light.unfilled_faults(mesh, triangles).size(), long_faces,
			"each long face left with its buried corners' own light is faulted: %s" % [light.unfilled_faults(mesh, triangles)])


func test_the_sun_split_leaves_the_rail_as_a_whole_bake_of_the_split_mesh_does_and_the_cavity_term_reaches_the_last_round() -> void:
	# Arrange: a board's shadow edge along the rail's top, so the split cuts the top and not its sides.
	var builder: PlaceBuilder = PlaceBuryFixtures.rail_place(true)
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var knobs: PlaceLightKnobs = PlaceBuryFixtures.knobs()
	var mesh: BakeMesh = _cut(builder)
	var light: PlaceLightBake = PlaceBuryFixtures.light(builder)
	light.bake(mesh, triangles)
	var plain_sky: PackedColorArray = mesh.corner_sky.duplicate()
	var rail_before: int = _long_triangles(mesh, triangles)
	var rays_before: int = light.rays

	# Act: the cavity term at a half, then the split of every grounded face.
	light.apply_cavity(mesh, triangles, func(_p: Vector3, _n: Vector3) -> float: return 0.5)
	var rays_after: int = light.rays
	var halved_sky: PackedColorArray = mesh.corner_sky.duplicate()
	var added: int = PlaceSunSplit.split(mesh, triangles, light, knobs.sun_share_edge, false, knobs.sun_share_step, knobs.sun_share_least)
	var whole_mesh: BakeMesh = BakeMesh.new()
	whole_mesh.positions = mesh.positions.duplicate()
	whole_mesh.corners = mesh.corners.duplicate()
	whole_mesh.sources = mesh.sources.duplicate()
	var whole: PlaceLightBake = PlaceBuryFixtures.light(builder)
	whole.cavity_factor = light.cavity_factor
	whole.bake(whole_mesh, triangles)

	# Assert
	assert_eq(rays_after, rays_before, "the cavity term casts no ray, the last round's samples kept")
	var last: int = 0
	for i: int in plain_sky.size():
		assert_almost_eq(halved_sky[i].r, plain_sky[i].r * 0.5, 1e-6, "corner %d's sky light takes the cavity term" % i)
	assert_true(added > 0, "the split cuts the place: %d vertices added" % added)
	assert_eq(mesh.corner_sky, whole_mesh.corner_sky, "the split's sky light is the whole bake's")
	assert_eq(mesh.corner_sun, whole_mesh.corner_sun, "the split's sun light is the whole bake's")
	assert_eq(mesh.corner_share, whole_mesh.corner_share, "the split's s is the whole bake's")
	assert_eq(light.solid_share, whole.solid_share, "the split's solid s is the whole bake's")
	assert_eq(light.fill_round, whole.fill_round, "the split's fill rounds are the whole bake's")
	for r: int in light.fill_round:
		last += 1 if r == PlaceLightBake.LAST_ROUND else 0
	assert_true(last > 0, "corners of the last round after the split: %d" % last)
	assert_true(_long_triangles(mesh, triangles) > rail_before, "the split cut the rail: %d triangles on its long faces, %d before"
			% [_long_triangles(mesh, triangles), rail_before])
	assert_eq(light.unfilled_faults(mesh, triangles).size(), 0, "no unfilled fault after the split: %s" % [light.unfilled_faults(mesh, triangles)])


func test_the_light_cache_puts_the_last_rounds_samples_and_rounds_back() -> void:
	# Arrange
	var builder: PlaceBuilder = PlaceBuryFixtures.rail_place()
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = _cut(builder)
	var light: PlaceLightBake = PlaceBuryFixtures.light(builder)
	light.bake(mesh, triangles)
	var bytes: PackedByteArray = PlaceLightCache.encode({"format": PlaceLightCache.FORMAT,
			"entries": {"light": PlaceLightCache.entry_of(mesh, light, {})}})

	# Act
	var why: PackedStringArray = PackedStringArray()
	var data: Dictionary = PlaceLightCache.decode(bytes, why)
	var back_mesh: BakeMesh = BakeMesh.new()
	var back: PlaceLightBake = PlaceBuryFixtures.light(builder)
	var taken: bool = PlaceLightCache.take(data["entries"]["light"], back_mesh, back)
	var rays_before: int = back.rays
	back.bake(back_mesh, triangles)

	# Assert
	assert_eq(why.size(), 0, "the cache decodes: %s" % [why])
	assert_true(taken, "the entry is whole")
	assert_true(light.last_corners > 0 and back.last_corners == light.last_corners, "last round corners: %d put back, %d baked"
			% [back.last_corners, light.last_corners])
	assert_eq(back.rays, rays_before, "baking again from the samples put back casts no ray")
	assert_eq(back.fill_round, light.fill_round, "the fill rounds are put back")
	assert_eq(back_mesh.corner_sky, mesh.corner_sky, "the light baked from the samples put back is the first bake's")
	assert_eq(back_mesh.corner_share, mesh.corner_share, "and its s")
	var short: Dictionary = (data["entries"]["light"] as Dictionary).duplicate(true)
	(short["samples"] as Dictionary).erase("face_point")
	assert_false(PlaceLightCache.take(short, BakeMesh.new(), PlaceBuryFixtures.light(builder)),
			"an entry without the last round's samples is refused")


func _long_triangles(mesh: BakeMesh, triangles: Array[BuilderTriangle]) -> int:
	var count: int = 0
	for t: int in mesh.triangle_count():
		if PlaceBuryFixtures.rail_part(triangles[mesh.sources[t]], mesh.corner(t, 0), mesh.corner(t, 1), mesh.corner(t, 2)) == "long":
			count += 1
	return count


func _cut(builder: PlaceBuilder) -> BakeMesh:
	var mesh: BakeMesh = PlaceWeld.weld(builder.triangles())
	PlaceCellCut.cut(mesh, CELL)
	return mesh
