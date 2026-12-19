## Place pipeline story 094: a place sets how finely the sun split cuts it (`sun_share_edge`,
## `sun_share_step`, `sun_share_least` in its own layout), and with `sun_relief_reach` a caster
## nearer than the reach along the sun ray casts no baked sun shadow, in the light and the split
## alike. A place naming none bakes as it did.
extends "res://tests/support/test_case.gd"

## The most the coarse figures with the reach may add, as a share of what the fine figures add.
const ADDED_SHARE_MOST: float = 0.25
const SUN_KNOBS: Dictionary = {"sun_yaw": PlaceSunSplitFixtures.SUN_YAW, "sun_pitch": PlaceSunSplitFixtures.SUN_PITCH}


func test_a_place_naming_no_sun_figure_takes_the_light_knobs_and_one_naming_them_takes_its_own() -> void:
	# Arrange
	var knobs: PlaceLightKnobs = PlaceSunSplitFixtures.knobs()
	var own: Dictionary = PlaceSunSplitFixtures.COARSE.duplicate()
	own["sun_relief_reach"] = PlaceSunSplitFixtures.RELIEF_REACH

	# Act
	var plain: PlaceSunFigures = PlaceSunFigures.of(PlaceSunSplitFixtures.layout(SUN_KNOBS), knobs)
	var named: PlaceSunFigures = PlaceSunFigures.of(PlaceSunSplitFixtures.layout(own), knobs)
	var one: PlaceSunFigures = PlaceSunFigures.of(PlaceSunSplitFixtures.layout({"sun_share_least": 0.125}), knobs)

	# Assert
	assert_eq([plain.edge, plain.step, plain.least, plain.relief_reach],
			[knobs.sun_share_edge, knobs.sun_share_step, knobs.sun_share_least, 0.0], "a place naming none")
	assert_eq(plain.named, [], "a place naming none names none")
	assert_eq([named.edge, named.step, named.least, named.relief_reach],
			[float(PlaceSunSplitFixtures.COARSE["sun_share_edge"]), float(PlaceSunSplitFixtures.COARSE["sun_share_step"]), float(PlaceSunSplitFixtures.COARSE["sun_share_least"]),
			PlaceSunSplitFixtures.RELIEF_REACH], "a place naming all four")
	assert_eq(named.named.size(), 4, "all four are named: %s" % [named.named])
	assert_eq([one.edge, one.step, one.least, one.relief_reach], [knobs.sun_share_edge, knobs.sun_share_step, 0.125, 0.0],
			"a place naming one takes the light knobs for the rest")
	assert_eq(one.named, [["sun_share_least", 0.125]], "the one it names")


func test_a_sun_figure_out_of_range_is_a_problem_by_name() -> void:
	# Arrange
	var knobs: PlaceLightKnobs = PlaceSunSplitFixtures.knobs()

	# Act
	var zero_edge: PlaceSunFigures = PlaceSunFigures.of(PlaceSunSplitFixtures.layout({"sun_share_edge": 0.0}), knobs)
	var zero_reach: PlaceSunFigures = PlaceSunFigures.of(PlaceSunSplitFixtures.layout({"sun_relief_reach": 0.0}), knobs)

	# Assert
	assert_eq(zero_edge.problems.size(), 1, "an edge of 0: %s" % [zero_edge.problems])
	assert_true(zero_edge.problems.size() == 1 and zero_edge.problems[0].contains("sun_share_edge"), "it names the knob")
	assert_eq(zero_edge.edge, knobs.sun_share_edge, "and the figure is left the light knobs'")
	assert_eq(zero_reach.problems.size(), 0, "a reach of 0 is allowed: %s" % [zero_reach.problems])


func test_the_light_inputs_hash_is_the_old_one_for_no_own_figure_and_changes_with_each_named() -> void:
	# Arrange
	var builder: PlaceBuilder = PlaceSunSplitFixtures.place()
	var knobs: PlaceLightKnobs = PlaceSunSplitFixtures.knobs()
	var mesh: BakeMesh = PlaceSunSplitFixtures.mesh_of(builder)
	var hash_of: Callable = func(own: Dictionary) -> String:
		var figures: PlaceSunFigures = PlaceSunFigures.of(PlaceSunSplitFixtures.layout(own), knobs)
		return PlaceLightCache.inputs_hash(builder.triangles(), builder.parts(), knobs, PlaceSunSplitFixtures.SUN_YAW, PlaceSunSplitFixtures.SUN_PITCH, mesh, figures.named)

	# Act
	var old: String = PlaceLightCache.inputs_hash(builder.triangles(), builder.parts(), knobs, PlaceSunSplitFixtures.SUN_YAW, PlaceSunSplitFixtures.SUN_PITCH, mesh)
	var seen: Dictionary[String, String] = {"none": hash_of.call(SUN_KNOBS)}
	for knob_name: StringName in PlaceSunFigures.NAMES:
		seen["%s 0.75" % knob_name] = hash_of.call({knob_name: 0.75})
		seen["%s 0.5" % knob_name] = hash_of.call({knob_name: 0.5})

	# Assert: naming a figure at the light knobs' own value still names it, so nine different hashes.
	assert_eq(seen["none"], old, "a place naming none hashes as before story 094")
	var different: Dictionary[String, bool] = {}
	for label: String in seen:
		different[seen[label]] = true
	assert_eq(different.size(), seen.size(), "every named figure and value has its own hash: %s" % [seen])


func test_the_sun_ray_skips_a_caster_nearer_than_the_reach_and_keeps_a_far_one_and_the_sky_light() -> void:
	# Arrange
	var builder: PlaceBuilder = PlaceSunSplitFixtures.place()
	assert_eq(builder.errors().size(), 0, "the fixture builds: %s" % [builder.errors()])
	var plain: PlaceLightBake = PlaceSunSplitFixtures.light(builder)
	var reached: PlaceLightBake = PlaceSunSplitFixtures.light(builder, PlaceSunSplitFixtures.RELIEF_REACH)
	var short: PlaceLightBake = PlaceSunSplitFixtures.light(builder, PlaceSunSplitFixtures.LEDGE_OUT * 0.25)

	# Act: one sample under a ledge on the relief wall, one on the ground in the far wall's shadow.
	var near_plain: Array = plain.sample_at(0, PlaceSunSplitFixtures.relief_shadow_point(), Vector3.RIGHT)
	var near_reached: Array = reached.sample_at(0, PlaceSunSplitFixtures.relief_shadow_point(), Vector3.RIGHT)
	var near_short: Array = short.sample_at(0, PlaceSunSplitFixtures.relief_shadow_point(), Vector3.RIGHT)
	var far_plain: Array = plain.sample_at(1, PlaceSunSplitFixtures.far_shadow_point(), Vector3.UP)
	var far_reached: Array = reached.sample_at(1, PlaceSunSplitFixtures.far_shadow_point(), Vector3.UP)

	# Assert
	assert_eq(float(near_plain[3]), 0.0, "at reach 0 the ledge shades the wall under it")
	assert_eq(float(near_reached[3]), 1.0, "with the reach past the ledge it casts no sun shadow there")
	assert_eq(float(near_reached[5]), 1.0, "nor in the solid s the split reads")
	assert_eq(float(near_short[3]), 0.0, "a reach short of the ledge leaves its shadow")
	assert_eq(float(far_plain[3]), 0.0, "the far wall shades the ground")
	assert_eq(float(far_reached[3]), 0.0, "and still does with the reach")
	assert_eq(near_reached[1], near_plain[1], "the sky and bounce light under the ledge is untouched")
	assert_eq(near_reached[2], near_plain[2], "and the sun's light on the face")
	assert_eq(far_reached[1], far_plain[1], "the ground's sky light is untouched")


func test_coarse_figures_with_the_reach_add_a_quarter_of_the_vertices_at_most_keep_the_far_edge_and_leave_the_relief_uncut() -> void:
	# Arrange
	var builder: PlaceBuilder = PlaceSunSplitFixtures.place()
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var before: Dictionary[String, int] = _counts(PlaceSunSplitFixtures.mesh_of(builder))

	# Act: the fine figures, the coarse ones alone, and the coarse ones with the reach.
	var fine: Dictionary = _split(builder, PlaceSunSplitFixtures.FINE, 0.0)
	var coarse: Dictionary = _split(builder, PlaceSunSplitFixtures.COARSE, 0.0)
	var reached: Dictionary = _split(builder, PlaceSunSplitFixtures.COARSE, PlaceSunSplitFixtures.RELIEF_REACH)

	# Assert
	var fine_counts: Dictionary[String, int] = _counts(fine["mesh"])
	var coarse_counts: Dictionary[String, int] = _counts(coarse["mesh"])
	var reached_counts: Dictionary[String, int] = _counts(reached["mesh"])
	assert_true(fine_counts["relief"] > before["relief"], "the fine split cuts the relief wall: %d of %d" % [fine_counts["relief"], before["relief"]])
	assert_true(coarse_counts["relief"] > before["relief"], "the coarse figures alone still cut it: %d of %d" % [coarse_counts["relief"], before["relief"]])
	assert_eq(reached_counts["relief"], before["relief"], "with the reach the relief wall's faces are not cut")
	assert_eq(reached_counts["ledge"], before["ledge"], "nor its ledges")
	assert_true(int(reached["added"]) > 0, "the far shadow still cuts the ground: %d vertices" % int(reached["added"]))
	assert_le(float(int(reached["added"])), float(int(fine["added"])) * ADDED_SHARE_MOST,
			"vertices added with the coarse figures and the reach, against the fine split's %d" % int(fine["added"]))
	var mesh: BakeMesh = reached["mesh"]
	var light: PlaceLightBake = reached["light"]
	var band: Vector2 = PlaceSunSplitFixtures.far_edge_band()
	var edge: float = float(PlaceSunSplitFixtures.COARSE["sun_share_edge"])
	var changes: int = 0
	var lit: int = 0
	var shaded: int = 0
	for t: int in mesh.triangle_count():
		if PlaceSunSplitFixtures.part_of(mesh.corner(t, 0), mesh.corner(t, 1), mesh.corner(t, 2)) != "ground":
			continue
		for k: int in 3:
			var i: int = t * 3 + k
			var j: int = t * 3 + (k + 1) % 3
			lit += 1 if light.solid_share[i] == 1.0 else 0
			shaded += 1 if light.solid_share[i] == 0.0 else 0
			if light.solid_share[i] == light.solid_share[j]:
				continue
			changes += 1
			var a: Vector3 = mesh.corner(t, k)
			var b: Vector3 = mesh.corner(t, (k + 1) % 3)
			assert_le(a.distance_to(b), edge + 1e-6, "an edge across the far shadow's edge")
			for p: Vector3 in [a, b]:
				assert_true(p.x >= band.x - edge and p.x <= band.y + edge,
						"an end of an edge across a change at x %s lies within %s m of the true soft edge %s" % [p.x, edge, band])
	assert_true(changes > 0 and lit > 0 and shaded > 0, "the ground has lit corners, shaded ones and edges between: %d, %d, %d" % [lit, shaded, changes])
	assert_eq(PlaceSunSplit.longest_change_edge(mesh, triangles, PlaceSunSplit.ANY, light) <= edge + 1e-6, true, "no longer edge across a change is left")


func test_the_bake_steps_split_with_the_places_own_figures_and_with_the_light_knobs_when_it_names_none() -> void:
	# Arrange
	var own: Dictionary = PlaceSunSplitFixtures.COARSE.duplicate()
	own["sun_relief_reach"] = PlaceSunSplitFixtures.RELIEF_REACH
	var direct_plain: Dictionary = _split(PlaceSunSplitFixtures.place(), PlaceSunSplitFixtures.FINE, 0.0)
	var direct_own: Dictionary = _split(PlaceSunSplitFixtures.place(), PlaceSunSplitFixtures.COARSE, PlaceSunSplitFixtures.RELIEF_REACH)

	# Act
	var plain: BakeContext = _steps_run(PlaceSunSplitFixtures.place(), {})
	var named: BakeContext = _steps_run(PlaceSunSplitFixtures.place(), own)

	# Assert
	assert_false(plain.report.failed(), "a place naming none bakes clean: %s" % plain.report.text())
	assert_false(named.report.failed(), "a place naming its own bakes clean: %s" % named.report.text())
	assert_eq(_mesh_text(_read_mesh(plain)), _mesh_text(direct_plain["mesh"]), "naming none: the mesh the light knobs' figures give")
	assert_eq(_mesh_text(_read_mesh(named)), _mesh_text(direct_own["mesh"]), "naming its own: the mesh its figures and reach give")
	assert_ne(_mesh_text(_read_mesh(named)), _mesh_text(_read_mesh(plain)), "the two differ")
	assert_true(named.report.text().contains("the place's own sun figures: sun_share_edge 1.0"),
			"the report names the place's own figures: %s" % named.report.text())
	assert_false(plain.report.text().contains("own sun figures"), "a place naming none has no such line: %s" % plain.report.text())


# Lights and splits the fixture with `figures` and the reach, walkable ground first then every other
# grounded face, as the bake does: `{"mesh", "light", "added"}`.
func _split(builder: PlaceBuilder, figures: Dictionary, reach: float) -> Dictionary:
	var mesh: BakeMesh = PlaceSunSplitFixtures.mesh_of(builder)
	var light: PlaceLightBake = PlaceSunSplitFixtures.light(builder, reach)
	light.bake(mesh, builder.triangles())
	var added: int = 0
	for walkable: bool in [true, false]:
		var more: int = PlaceSunSplit.split(mesh, builder.triangles(), light, float(figures["sun_share_edge"]), walkable,
				float(figures["sun_share_step"]), float(figures["sun_share_least"]))
		assert_true(more >= 0, "the split ends")
		added += more
	return {"mesh": mesh, "light": light, "added": added}


# How many drawn triangles each part of the fixture has.
func _counts(mesh: BakeMesh) -> Dictionary[String, int]:
	var out: Dictionary[String, int] = {"ground": 0, "relief": 0, "ledge": 0, "far": 0}
	for t: int in mesh.triangle_count():
		out[PlaceSunSplitFixtures.part_of(mesh.corner(t, 0), mesh.corner(t, 1), mesh.corner(t, 2))] += 1
	return out


# The light step and both split steps run on the fixture under a layout with the sun and `own`.
func _steps_run(builder: PlaceBuilder, own: Dictionary) -> BakeContext:
	var all: Dictionary = SUN_KNOBS.duplicate()
	all.merge(own)
	var context: BakeContext = BakeContext.new()
	context.light_knobs = PlaceSunSplitFixtures.knobs()
	context.begin(_Writes.new())
	context.write(&"layout", PlaceSunSplitFixtures.layout(all))
	context.write(&"builder", builder)
	context.write(&"mesh", PlaceSunSplitFixtures.mesh_of(builder))
	var steps: Array[BakeStep] = [PlaceBakeSteps.StepLight.new(), PlaceBakeSteps.StepSunSplitWalkable.new(),
			PlaceBakeSteps.StepSunSplitOther.new()]
	for step: BakeStep in steps:
		context.begin(step)
		step.run(context)
	context.begin(_Reads.new())
	return context


func _read_mesh(context: BakeContext) -> BakeMesh:
	return context.read(&"mesh")


# A mesh's vertices, corners and baked `s`, as text for one short comparison line.
func _mesh_text(mesh: BakeMesh) -> String:
	var hashing: HashingContext = HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(var_to_bytes([mesh.positions, mesh.corners, mesh.sources, mesh.corner_share, mesh.corner_sky, mesh.corner_sun]))
	return "%d vertices, %d triangles, %s" % [mesh.positions.size(), mesh.triangle_count(), hashing.finish().hex_encode()]


class _Writes:
	extends BakeStep

	func step_name() -> StringName:
		return &"test_writes"

	func outputs() -> Array[StringName]:
		return [&"layout", &"builder", &"mesh"] as Array[StringName]


class _Reads:
	extends BakeStep

	func step_name() -> StringName:
		return &"test_reads"

	func inputs() -> Array[StringName]:
		return [&"mesh"] as Array[StringName]
