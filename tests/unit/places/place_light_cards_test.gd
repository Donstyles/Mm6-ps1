## Place pipeline story 032 ruling 8: a cut-out card is not masonry to the light bake's bury test. A
## branch inside a cluster of leaf cards is not buried, so it takes its own light, while the cards
## still shade the ground under them.
extends "res://tests/support/test_case.gd"

const CELL: float = 64.0
const SUN_YAW: float = 270.0
const SUN_PITCH: float = 40.0
const SHADER: StringName = &"spatial_env_baked"
## The paving under the cluster, in whole metres of x.
const PAVING_X: Vector2i = Vector2i(0, 10)
const PAVING_Z: Vector2i = Vector2i(-5, 5)
## The cluster's middle, its half length along the branch and its half width across it.
const CLUSTER: Vector3 = Vector3(5.0, 2.0, 0.0)
const CLUSTER_HALF_LENGTH: float = 1.5
const CLUSTER_HALF_WIDTH: float = 0.6
## The branch through the cluster: its half length, radius and sides.
const BRANCH_HALF_LENGTH: float = 1.0
const BRANCH_RADIUS: float = 0.08
const BRANCH_SIDES: int = 4
## How far beside the branch's middle line the open point asked about lies.
const BESIDE: float = 0.3
## The closed block that must stay buried inside, cards or no cards.
const BLOCK_LO: Vector3 = Vector3(0.5, -0.5, -3.5)
const BLOCK_HI: Vector3 = Vector3(2.5, 3.0, -1.5)
## The open paving point that must stay lit by the whole sun, clear of the cluster's shade.
const OPEN_GROUND: Vector3 = Vector3(8.5, 0.0, 4.5)


func test_a_branch_inside_a_crossed_card_cluster_is_not_buried_and_keeps_no_buried_light() -> void:
	var builder: PlaceBuilder = _cluster_place()
	var mesh: BakeMesh = _cut(builder)
	var light: PlaceLightBake = _light(builder)

	light.bake(mesh, builder.triangles())

	var branch: int = 0
	for i: int in mesh.corners.size():
		if builder.triangles()[mesh.sources[i / 3]].call_name != &"tube_path":
			continue
		branch += 1
		assert_eq(light.raw_buried[i], 0, "the branch corner at %s is not buried" % mesh.positions[mesh.corners[i]])
		assert_eq(light.fill_round[i], 0, "the branch corner at %s keeps its own light" % mesh.positions[mesh.corners[i]])
	assert_true(branch > 0, "branch corners: %d" % branch)
	assert_false(light.is_buried(CLUSTER + Vector3(0.0, BESIDE, BESIDE)), "a point inside the cluster beside the branch is not buried")
	assert_eq(light.unfilled_faults(mesh, builder.triangles()).size(), 0,
			"no unfilled fault: %s" % [light.unfilled_faults(mesh, builder.triangles())])


func test_the_cards_still_shade_the_ground_under_them_and_a_closed_block_still_buries() -> void:
	var builder: PlaceBuilder = _cluster_place()
	var mesh: BakeMesh = _cut(builder)
	var light: PlaceLightBake = _light(builder)
	var lift: Vector3 = Vector3.UP * _knobs().ray_lift

	light.bake(mesh, builder.triangles())

	var under: Vector3 = Vector3(CLUSTER.x, 0.0, CLUSTER.z) + lift
	assert_true(light.hits(under, under + Vector3.UP * (CLUSTER.y - CLUSTER_HALF_WIDTH * 0.5)),
			"the up ray from the ground under the cluster meets its lowest card")
	var toward_sun: Vector3 = PlaceLightBake.sun_direction(SUN_YAW, SUN_PITCH)
	var foot: Vector3 = CLUSTER - toward_sun * (CLUSTER.y / toward_sun.y)
	var shaded: Array = light.sample_at(-1, Vector3(foot.x, 0.0, foot.z), Vector3.UP)
	var open: Array = light.sample_at(-2, OPEN_GROUND, Vector3.UP)
	assert_true(float(shaded[3]) < float(open[3]), "the ground the cluster's shadow falls on takes less sun (s %.3f) than open ground (s %.3f)"
			% [float(shaded[3]), float(open[3])])
	assert_eq(float(open[3]), 1.0, "open ground takes the whole sun")
	assert_true(light.is_buried((BLOCK_LO + BLOCK_HI) * 0.5), "inside the closed block is still buried")
	assert_false(light.is_buried(OPEN_GROUND + lift), "open ground is not")


func test_a_cards_shadow_edge_cuts_no_ground_while_a_solid_slabs_does_and_the_ground_still_takes_the_cards_shade() -> void:
	# Arrange: open paving under one flat leaf card, and the same paving under a solid slab its size.
	var carded: PlaceBuilder = _roofed_place(true)
	var slabbed: PlaceBuilder = _roofed_place(false)
	var card_mesh: BakeMesh = _cut(carded)
	var slab_mesh: BakeMesh = _cut(slabbed)
	var card_light: PlaceLightBake = _light(carded)
	var slab_light: PlaceLightBake = _light(slabbed)
	var knobs: PlaceLightKnobs = _knobs()

	# Act
	var card_added: int = PlaceSunSplit.split(card_mesh, carded.triangles(), card_light, knobs.sun_share_edge, true,
			knobs.sun_share_step, knobs.sun_share_least)
	var slab_added: int = PlaceSunSplit.split(slab_mesh, slabbed.triangles(), slab_light, knobs.sun_share_edge, true,
			knobs.sun_share_step, knobs.sun_share_least)

	# Assert
	assert_eq(card_added, 0, "the card's shadow edge adds no vertex to the ground (story 032 ruling 13)")
	assert_true(slab_added > 0, "the solid slab's shadow edge still splits the ground: %d vertices" % slab_added)
	assert_eq(card_light.solid_share.size(), card_mesh.corners.size(), "one solid share a corner")
	var least: float = 1.0
	var paving: int = 0
	for i: int in card_mesh.corners.size():
		if card_mesh.positions[card_mesh.corners[i]].y != 0.0:
			continue
		paving += 1
		least = minf(least, card_mesh.corner_share[i])
		assert_eq(card_light.solid_share[i], 1.0, "the solid faces alone leave every paving corner in the whole sun")
	assert_true(paving > 0, "paving corners: %d" % paving)
	assert_true(least < 1.0, "a paving vertex under the card still takes less sun (least s %.3f)" % least)
	assert_eq(PlaceSunSplit.longest_change_edge(card_mesh, carded.triangles(), PlaceSunSplit.WALKABLE, card_light), 0.0,
			"read as the split reads it, no edge is across a change")
	assert_true(PlaceSunSplit.longest_change_edge(card_mesh, carded.triangles(), PlaceSunSplit.WALKABLE) > knobs.sun_share_edge,
			"while the baked s does change across a whole paving edge")


func test_a_plants_own_triangle_is_never_a_split_target_and_the_same_triangle_of_no_plant_is() -> void:
	# Arrange
	var triangle: BuilderTriangle = BuilderTriangle.new()
	triangle.shader = SHADER
	triangle.a = Vector3(0, 0, 0)
	triangle.b = Vector3(0, 0, 1)
	triangle.c = Vector3(1, 0, 0)

	# Act
	var bare: bool = PlaceSunSplit.Edges.target(triangle, false)
	var bare_walkable: bool = PlaceSunSplit.Edges.target(triangle, triangle.facing().y > 0.5)
	triangle.plant = 0
	var planted: bool = PlaceSunSplit.Edges.target(triangle, false)

	# Assert
	assert_true(bare and bare_walkable, "a grounded triangle of no plant is a target")
	assert_false(planted, "the same triangle of a plant is not (story 032 ruling 13)")


## Open paving under a flat roof 2 m square at `CLUSTER`'s height: a leaf card when `card`, else a
## closed slab.
func _roofed_place(card: bool) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-5, -5, -25), Vector3(50, 30, 50))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	for i: int in range(PAVING_X.x, PAVING_X.y):
		for k: int in range(PAVING_Z.x, PAVING_Z.y):
			builder.quad(SHADER, Vector3(i, 0, k), Vector3(i + 1, 0, k), Vector3(i + 1, 0, k + 1), Vector3(i, 0, k + 1),
					Vector3.UP)
	if card:
		builder.card(PlaceShaderTable.CUTOUT, CLUSTER + Vector3(-1, 0, -1), Vector3(2, 0, 0), Vector3(0, 0, 2))
	else:
		builder.box(SHADER, CLUSTER + Vector3(-1, 0, -1), CLUSTER + Vector3(1, 0.2, 1), true, 0.0)
	return builder


func _knobs() -> PlaceLightKnobs:
	return PlaceLightKnobs.from_dict({"light_ray_length": 90.0, "ray_lift": 0.06, "sun_rays": 10, "sun_spread_degrees": 5.0,
			"sky_rays": 20, "smooth_degrees": 50.0, "sky_red": 0.30, "sky_green": 0.33, "sky_blue": 0.38,
			"bounce_albedo": 0.0, "sun_red": 0.80, "sun_green": 0.76, "sun_blue": 0.66, "sun_share_edge": 0.5,
			"sun_share_step": 0.5, "sun_share_least": 0.0625, "shadow_keep_default": 0.32, "shade_light_default": 0.3,
			"room_box_slack": 0.5, "room_nudge": 0.05}, PackedStringArray())


func _light(builder: PlaceBuilder) -> PlaceLightBake:
	var light: PlaceLightBake = PlaceLightBake.new(PlaceLightBake.sun_direction(SUN_YAW, SUN_PITCH), _knobs())
	light.set_scene(builder.triangles(), builder.parts())
	return light


func _cut(builder: PlaceBuilder) -> BakeMesh:
	var mesh: BakeMesh = PlaceWeld.weld(builder.triangles())
	PlaceCellCut.cut(mesh, CELL)
	return mesh


## Open paving, a closed block on it, and over it a branch (a capped tube) through a cluster of leaf
## cards: two crossed along the branch and six round them facing out, as a crown's outer leaves do.
func _cluster_place() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"outside", [AABB(Vector3(-5, -5, -25), Vector3(50, 30, 50))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	for i: int in range(PAVING_X.x, PAVING_X.y):
		for k: int in range(PAVING_Z.x, PAVING_Z.y):
			builder.quad(SHADER, Vector3(i, 0, k), Vector3(i + 1, 0, k), Vector3(i + 1, 0, k + 1), Vector3(i, 0, k + 1),
					Vector3.UP)
	builder.box(SHADER, BLOCK_LO, BLOCK_HI, true, 0.0)
	var along: Vector3 = Vector3.RIGHT * BRANCH_HALF_LENGTH
	builder.tube_path(SHADER, PackedVector3Array([CLUSTER - along, CLUSTER + along]),
			PackedFloat32Array([BRANCH_RADIUS, BRANCH_RADIUS]), BRANCH_SIDES, true, true, false)
	var cut: StringName = PlaceShaderTable.CUTOUT
	var l: float = CLUSTER_HALF_LENGTH
	var w: float = CLUSTER_HALF_WIDTH
	# The crossed pair, through the branch's middle line.
	builder.card(cut, CLUSTER + Vector3(0, -w, 0), Vector3(l, 0, 0), Vector3(0, 2.0 * w, 0))
	builder.card(cut, CLUSTER + Vector3(0, 0, -w), Vector3(l, 0, 0), Vector3(0, 0, 2.0 * w))
	# The outer leaves: top, bottom, two sides and two ends, each facing out.
	builder.card(cut, CLUSTER + Vector3(0, w, -w), Vector3(-l, 0, 0), Vector3(0, 0, 2.0 * w))
	builder.card(cut, CLUSTER + Vector3(0, -w, -w), Vector3(l, 0, 0), Vector3(0, 0, 2.0 * w))
	builder.card(cut, CLUSTER + Vector3(0, -w, w), Vector3(l, 0, 0), Vector3(0, 2.0 * w, 0))
	builder.card(cut, CLUSTER + Vector3(0, -w, -w), Vector3(-l, 0, 0), Vector3(0, 2.0 * w, 0))
	builder.card(cut, CLUSTER + Vector3(l, -w, 0), Vector3(0, 0, -w), Vector3(0, 2.0 * w, 0))
	builder.card(cut, CLUSTER + Vector3(-l, -w, 0), Vector3(0, 0, w), Vector3(0, 2.0 * w, 0))
	return builder
