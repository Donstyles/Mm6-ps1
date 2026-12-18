## Place pipeline story 033, lead ruling 4 (and story 032's ruling 6, whose stand moved here): the
## test-only place `wood_proving` grows story 032's stand, thinned from nine to six by story 033
## ruling 9 (two of each size, a broadleaf and a birch) and story 033's firs, pines, bare trees and far forms, so the bake's `plants` and
## `overdraw` steps run on real plants. The wood builds clean and in budget with every base on the
## field's ground, the place's bake passes with both steps reporting it, and `terrain_proving`,
## which the stand left, has no plant.
##
## The bake runs once a run, to its own `user://` folder (a second engine process), and its report
## is read.
extends "res://tests/support/test_case.gd"

const LAYOUT: String = "res://assets/places/wood_proving/layout.tscn"
const SCRIPT: String = "res://tools/places/wood_proving/place.gd"
const PLACE: String = "wood_proving"
const ROOT: String = "user://wood_proving_bake"
## The place the stand left: its layout and script.
const LEFT_LAYOUT: String = "res://assets/places/terrain_proving/layout.tscn"
const LEFT_SCRIPT: String = "res://tools/places/terrain_proving/place.gd"
## The bake's hang guard, seconds (a ceiling, not a count).
const BAKE_SECONDS: String = "300"
## The wood: its plants by budget kind, as the layout plants them. Story 032's stand first.
const STAND: Dictionary[StringName, StringName] = {&"great_oak": &"broadleaf.large",
		&"tall_birch": &"birch.large", &"mid_oak": &"broadleaf.medium", &"mid_birch": &"birch.medium",
		&"young_oak": &"broadleaf.small", &"young_birch": &"birch.small",
		&"fir_a": &"fir.medium", &"fir_b": &"fir.large", &"fir_d": &"fir.small",
		&"pine_a": &"pine.large", &"pine_b": &"pine.large", &"pine_c": &"pine.medium",
		&"thorn_a": &"bare.depth5", &"thorn_b": &"bare.depth5", &"crest_thorn": &"bare.depth5", &"stag": &"bare.depth4",
		&"far_fir_a": &"fir.far", &"far_fir_b": &"fir.far", &"far_fir_c": &"fir.far", &"far_pine_a": &"pine.far",
		&"far_pine_b": &"pine.far", &"far_bare_a": &"bare.far", &"far_bare_b": &"bare.far",
		&"grass_north": &"grass_clump", &"grass_south": &"grass_clump", &"flower_patch": &"flowers",
		&"mere_reeds": &"reed_bed", &"mere_pads": &"lily_pads", &"bushes": &"bush"}
## Story 034's ground cover: each region's kind is a cover kind, a plant with no trunk. The cards
## each region stands (a pad region none, its pads counted by their faces' fans), the pond's
## surface, the lines cover stands by, the faces of a bush's mound, how many bushes the wood has,
## and the picture suite's three ground spots (`place_ground_blend_picture.gd`) with the clear
## kept about each.
const COVER_KINDS: Array[StringName] = [&"grass_clump", &"flowers", &"reed_bed", &"lily_pads", &"bush"]
const COVER_CARDS: Dictionary[StringName, int] = {&"grass_north": 174, &"grass_south": 139, &"flower_patch": 18,
		&"mere_reeds": 24, &"mere_pads": 0, &"bushes": 8}
const PAD_FACES: int = 65
const BUSHES: int = 3
const MOUND_FACES: int = 18
const MERE_SURFACE: float = -0.35
const PAD_WITHIN: float = 0.01
const GRASS_SLOPE_MAX: float = 35.0
const REED_DEPTH_MAX: float = 0.4
const PICTURE_SPOTS: Array[Vector2] = [Vector2(36.0, 30.5), Vector2(27.0, 24.7), Vector2(44.7, 29.3)]
const PICTURE_CLEAR: float = 2.5
const WOOD_CARDS: int = 616
## Story 035's props: the whole fence's posts and rails, the broken fence's posts standing, whole
## rails, hanging rails and gaps (its seed's), the headstones by style, the triangles of each tile,
## and the pond's box (`place_water_shows_picture.gd`) with the clear kept about it.
const WHOLE_FENCE: StringName = &"whole_fence"
const BROKEN_FENCE: StringName = &"broken_fence"
const WHOLE_POSTS: int = 4
const WHOLE_RAILS: int = 6
const BROKEN_POSTS: int = 5
const BROKEN_STANDING: int = 5
const BROKEN_WHOLE_RAILS: int = 6
const BROKEN_HANGING_RAILS: int = 1
const BROKEN_GAPS: int = 1
const FENCE_HEIGHT: float = 1.1
const GAP_MIN: float = 1.0
const GAP_MAX: float = 4.0
const POST_ON_GROUND: float = 0.02
const HEADSTONES: Dictionary[StringName, String] = {&"grave_a": "slab", &"grave_b": "cross", &"grave_c": "block",
		&"grave_d": "cross", &"grave_e": "block", &"grave_f": "slab"}
const OF_EACH_STYLE: int = 2
const TIMBER_TILE: String = "res://assets/art/world/tiles/weathered_timber.png"
const HEADSTONE_TILE: String = "res://assets/art/world/tiles/ground_stone.png"
const TIMBER_TRIANGLES: int = 246
const HEADSTONE_TRIANGLES: int = 124
const POND_BOX: Rect2 = Rect2(5.0, 37.8, 9.0, 7.4)
## Story 032's stand was three of each size; story 033 ruling 9 thinned the ring to two of each
## (a broadleaf and a birch) for the bake's time, and to one fir of each size.
const OF_EACH_SIZE: int = 2
## The kinds story 032's sizes are counted among, the size a far form is budgeted as, and the kind
## that carries no card.
const STAND_KINDS: Array[String] = ["broadleaf", "birch"]
const FAR: StringName = &"far"
const BARE: String = "bare."
const FAR_CARDS: int = 2
## The only warnings the place's bake may print, each with its reason (story 032 ruling 16).
const LISTED_WARNINGS: Array[String] = [
	# The ground in full shade under a tree is under the never-black floor: a level-design warning,
	# as gate court's is (story 081) and as `terrain_proving`'s was with the stand.
	"floor under cover: room outside:",
	# The place has no benchmark route (ADR-0013).
	"map: no benchmark route for 'wood_proving'",
	# The cold bake's time against its cap: it depends on the machine, so no test may assert it; the
	# wood's cost is reported in story 033's notes.
	"cold-bake budget:",
]
## The bake's cell side, as `place_bake_knobs.json` ships it, and the base's fit to the ground, metres.
const CELL: float = 64.0
## The place is one cell (story 033 ruling 8): nothing it builds crosses the cell's border.
const CELLS: int = 1
const BASE_FIT: float = 0.05
## The path's ground kind, and the tile the builder's `terrain` gives each ground kind of the wood
## from `place_ground_look.json` (story 033 ruling 12, closed by story 029 ruling 3).
const PATH_GROUND: StringName = &"dirt_road"
const GROUND_TILES: Dictionary[StringName, String] = {
	&"dirt_road": "res://assets/art/world/tiles/ground_dirt_road.png",
	&"grass": "res://assets/art/world/tiles/ground_grass.png",
	&"rock": "res://assets/art/world/tiles/ground_rock.png",
	# Story 034's pond: a bed face's kind is the water over it (what collision reads, story 027),
	# and it is drawn with that kind's own row of the look table, the mud tile (story 034 ruling 11).
	&"wade": "res://assets/art/world/tiles/ground_mud.png",
	&"deep_water": "res://assets/art/world/tiles/ground_mud.png",
}
## Story 029 ruling 14: the blended ground of the baked cell `BLEND_CELL`. Each group of kinds the
## wood's ground is drawn with, in the look table's order (base, first overlay, second overlay),
## the metres one repeat of each kind's tile covers (`place_ground_look.json`), and the blend
## shader with its three tile parameters and its own sizes for a tile a group does not set.
const BLEND_CELL: String = "0_0"
const BLEND_GROUPS: Array[Array] = [["grass"], ["grass", "dirt_road"], ["rock", "grass"],
		["rock", "grass", "dirt_road"], ["deep_water"], ["deep_water", "wade"], ["wade", "grass"],
		["deep_water", "wade", "grass"]]
const GROUND_METRES: Dictionary[StringName, float] = {&"dirt_road": 2.0, &"grass": 2.5, &"rock": 3.0,
		&"wade": 2.5, &"deep_water": 3.0}
## Story 034 ruling 12: the baked meshes of the grass cards and of the all-grass ground, the card's
## tile, how near a ground corner must stand to a card corner to be beside it (metres), the share of
## the sun a ground corner must see to stand in open light (its `s`, CUSTOM0's first figure) , and the least card corners the measure must find.
const GRASS_CARD_MESH: String = "spatial_env_cutout__grass_blades"
const GRASS_GROUND_MESH: String = "spatial_env_blend__grass"
const GRASS_CARD_TILE: String = "res://assets/art/world/foliage/grass_blades.png"
const OPEN_REACH: float = 1.5
const OPEN_SHARE: float = 0.95
const OPEN_CORNERS: int = 200
## The least any one card corner in open light may be drawn of the ground corner beside it (the two
## stand up to `OPEN_REACH` apart, on ground that rolls).
const OPEN_FLOOR: float = 0.9
## Story 027's defect (baked water never drew; fix rulings 1, 2, 3, 4 and 5): the pond's baked
## surface. Its shader and the parameter its tile is set on, the drawn tile, the bake knobs' file and
## the knobs the cover and the tile size come from, the least light a corner carries (the sum of its
## vertex colour's three channels, each light / 2), how far a corner's cover may stand from the
## figure the depth under it gives (read from the place's own height field, as the builder reads it;
## 0 at the shoreline, `water_alpha_shallow` at `water_alpha_shore_depth`, `water_alpha_deep` at
## `water_alpha_depth`: ruling 10 after the first hand-back), how far the most must stand over the
## least (the mere is 0.77 m deep at its deepest corner, short of `water_alpha_depth`), the least
## corners, and the least of them on the shoreline (no depth: cover 0 within one colour step).
const WATER_SHADER: StringName = &"spatial_env_water"
const WATER_SHADER_FILE: String = "res://src/render/shaders/spatial_env_water.gdshader"
const WATER_TEXTURE: StringName = &"water_tex"
const WATER_TILE: String = "res://assets/art/world/tiles/water.png"
const BAKE_KNOBS_FILE: String = "res://tools/place/data/place_bake_knobs.json"
const WATER_KNOBS: Array[String] = ["water_alpha_shallow", "water_alpha_deep", "water_alpha_depth", "water_tile_metres",
		"water_alpha_shore_depth"]
const WATER_LIGHT_MIN: float = 0.15
const WATER_COVER_SLACK: float = 0.01
const WATER_SPREAD_MIN: float = 0.3
const WATER_CORNERS_MIN: int = 30
const WATER_SHORE_CORNERS_MIN: int = 20
## A corner no deeper than this, metres, is on the shoreline (the builder's weld tolerance).
const WATER_SHORE_DEPTH: float = 1e-4
## One step of a vertex colour's 8 bits.
const COLOUR_STEP: float = 1.0 / 255.0 + 1e-6
const BLEND_SHADER_FILE: String = "res://src/render/shaders/spatial_env_blend.gdshader"
const BLEND_TEXTURES: Array[StringName] = [&"base_tex", &"over_tex", &"second_tex"]
const BLEND_OWN_METRES: Vector3 = Vector3(3.0, 2.0, 3.0)
## A share over this is seen, and a `UV2` may stand this far outside 0 to 1.
const SHARE_SEEN: float = 0.1
const SHARE_SLACK: float = 1e-4
## The two faults the wood's first bakes found (story 033 rulings 13 and 14), each a tree alone on
## the wood's ground under a place seed: the small fir whose root crossed open air with every corner
## buried, under the three names that drew such a root, and the great oak at its old place on the
## 26 m ring, whose branch's flat start cap inside the trunk sat at the bury test's tie.
const ROOT_FAULT_SEED: int = 2424
const ROOT_FAULT_NAMES: Array[StringName] = [&"fir_d", &"fir_small", &"little_fir"]
const ROOT_FAULT_AT: Vector2 = Vector2(26.0, 37.5)
const ROOT_FAULT_PARAMS: Dictionary = {"height": 6.0, "spread": 3.0, "tiers": 5}
## A third root case, found when the ring first stood half on the trunk's surface: the bare tree
## `thorn_a`, whose root's inner side joined two ring corners inside the trunk to a knee corner under
## the ground across the open crook between them. The ring stands wholly clear of the trunk.
const CROOK_FAULT_SEED: int = 3333
const CROOK_FAULT_NAME: StringName = &"thorn_a"
const CROOK_FAULT_AT: Vector2 = Vector2(47.5, 38.5)
const CROOK_FAULT_PARAMS: Dictionary = {"height": 9.0, "spread": 9.0, "depth": 5, "thorns": 12}
const CAP_FAULT_SEED: int = 3333
const CAP_FAULT_NAME: StringName = &"great_oak"
const CAP_FAULT_AT: Vector2 = Vector2(25.93, 6.72)
const CAP_FAULT_PARAMS: Dictionary = {"height": 17.0, "spread": 12.0, "density": 0.8}


func test_the_wood_builds_every_plant_the_layout_names_in_budget_with_every_trunk_foot_under_the_ground() -> void:
	# Arrange
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	# Act
	place.call(&"build", builder, layout)
	var field: PlaceHeightField = place.get(&"field") as PlaceHeightField
	var names: Array[StringName] = builder.plant_names()
	var kinds: Array[StringName] = builder.plant_kinds()
	var lines: PackedStringArray = PlacePlantSpec.budget_lines(builder.triangles(), names, kinds, budgets, CELL)
	# Assert
	assert_eq(problems, PackedStringArray())
	assert_eq(builder.check(), PackedStringArray(), "the fixture builds clean")
	assert_eq(lines, PackedStringArray(), "every tree and cell is in budget")
	assert_eq(names.size(), STAND.size(), "the stand's trees: %s" % [names])
	var path_triangles: int = 0
	for t: BuilderTriangle in builder.triangles():
		if t.call_name == &"terrain":
			assert_eq(t.tile, GROUND_TILES.get(t.ground_kind, "no tile listed"), "each ground kind is drawn with its own tile (at %s, %s)" % [t.a, t.ground_kind])
			path_triangles += 1 if t.ground_kind == PATH_GROUND else 0
	assert_true(path_triangles > 0, "the path has ground of its own kind: %d triangles" % path_triangles)
	for t: BuilderTriangle in builder.triangles():
		for p: Vector3 in [t.a, t.b, t.c]:
			if p.x < 0.0 or p.x > CELL or p.z < 0.0 or p.z > CELL:
				fail("%s's %s reaches %s, outside the one cell of %s m" % [names[t.plant] if t.plant >= 0 else &"the ground", t.call_name, p, CELL])
				return
	var sizes: Dictionary[StringName, int] = {}
	for i: int in names.size():
		assert_eq(kinds[i], STAND.get(names[i], &""), "%s is the kind and size the layout plants" % names[i])
		if STAND_KINDS.has(String(kinds[i]).get_slice(".", 0)):
			sizes[PlaceKitBudgets.size_of(kinds[i])] = sizes.get(PlaceKitBudgets.size_of(kinds[i]), 0) + 1
	for size: StringName in [&"small", &"medium", &"large"]:
		assert_eq(sizes.get(size, 0), OF_EACH_SIZE, "story 032's trees of size %s" % size)
	for row: PlaceLayout.MarkRow in layout.marks():
		var plant: int = names.find(row.name)
		if plant < 0 or COVER_KINDS.has(kinds[plant]):
			continue
		# The trunk is the plant's first tube: its lowest corners lie under the field, no gap.
		var at: Vector3 = row.transform.origin
		var ground: float = field.height(at.x, at.z)
		var trunk_call: int = -1
		var lowest: Vector3 = Vector3(0.0, INF, 0.0)
		var solid: int = 0
		var cards: int = 0
		var is_far: bool = PlaceKitBudgets.size_of(kinds[plant]) == FAR
		for t: BuilderTriangle in builder.triangles():
			if t.plant != plant:
				continue
			if t.call_name == &"card":
				cards += 1
				assert_false(t.solid, "%s: a card collides with nothing" % row.name)
			if t.call_name != &"tube_path":
				continue
			if trunk_call < 0:
				trunk_call = t.call_number
			if t.call_number == trunk_call:
				solid += 1 if t.solid else 0
				for p: Vector3 in [t.a, t.b, t.c]:
					if p.y < lowest.y:
						lowest = p
		if is_far:
			assert_eq(cards, FAR_CARDS * 2, "%s, a far form, is two cards" % row.name)
			assert_eq(trunk_call, -1, "%s, a far form, has no trunk" % row.name)
			continue
		assert_true(solid > 0, "%s has a trunk that collides" % row.name)
		assert_eq(cards > 0, not String(kinds[plant]).begins_with(BARE), "%s has cards unless it is a bare tree: %d" % [row.name, cards])
		assert_true(lowest.y < field.height(lowest.x, lowest.z) - BASE_FIT, "%s: its trunk's foot at %s is under the ground (%.3f)"
				% [row.name, lowest, field.height(lowest.x, lowest.z)])
		assert_true(lowest.y > ground - 2.0, "%s: its trunk starts near its own ground (%.3f), at %.3f" % [row.name, ground, lowest.y])


func test_the_woods_cover_stands_by_the_ground_and_water_under_it_clear_of_the_picture_suites_spots() -> void:
	# Arrange
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	# Act
	place.call(&"build", builder, layout)
	var names: Array[StringName] = builder.plant_names()
	var ground: PlaceCoverGround = PlaceCoverGround.new(builder.triangles())
	var cards: Dictionary[StringName, int] = {}
	var faces: Dictionary[StringName, int] = {}
	var last_call: int = -1
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "the wood builds clean")
	assert_true(ground.counts().y > 0, "the pond's surface is laid: %d faces" % ground.counts().y)
	for t: BuilderTriangle in builder.triangles():
		if t.plant < 0 or not COVER_CARDS.has(names[t.plant]):
			continue
		var region: StringName = names[t.plant]
		assert_false(t.solid, "%s: cover collides with nothing" % region)
		if t.call_name != &"card":
			faces[region] = faces.get(region, 0) + 1
			if region == &"mere_pads":
				for corner: Vector3 in [t.a, t.b, t.c]:
					assert_almost_eq(corner.y, MERE_SURFACE, PAD_WITHIN, "a pad's corner at %s against the pond's surface" % corner)
			continue
		if t.call_number == last_call:
			continue
		last_call = t.call_number
		cards[region] = cards.get(region, 0) + 1
		# A card's first triangle is its foot's left, its top's right, its foot's right.
		var foot: Vector3 = (t.a + t.c) * 0.5
		var spot: PlaceCoverGround.Spot = ground.spot(foot.x, foot.z)
		for at: Vector2 in PICTURE_SPOTS:
			assert_true(Vector2(foot.x, foot.z).distance_to(at) > PICTURE_CLEAR, "%s: the card at %s is within %s m of the picture suite's spot %s"
					% [region, foot, PICTURE_CLEAR, at])
		if region == &"mere_reeds":
			assert_true(spot.depth > 0.0 and spot.depth < REED_DEPTH_MAX, "a reed at %s stands in %.3f m of water" % [foot, spot.depth])
		else:
			assert_true(spot.kind == &"grass" and spot.slope < GRASS_SLOPE_MAX and not spot.depth > 0.0,
					"%s: the card at %s stands on '%s' of %.1f degrees" % [region, foot, spot.kind, spot.slope])
	for region: StringName in COVER_CARDS:
		assert_eq(cards.get(region, 0), COVER_CARDS[region], "%s: its cards" % region)
	assert_eq(faces.get(&"bushes", 0), BUSHES * MOUND_FACES, "the wood has %d bushes, a mound each" % BUSHES)
	var pads: int = faces.get(&"mere_pads", 0)
	for t: BuilderTriangle in builder.triangles():
		if t.plant >= 0 and names[t.plant] == &"mere_pads":
			for at: Vector2 in PICTURE_SPOTS:
				assert_true(Vector2(t.a.x, t.a.z).distance_to(at) > PICTURE_CLEAR, "a pad lies by the picture suite's spot %s" % at)
	assert_eq(pads, PAD_FACES, "the pond's pads' faces, 6 to 8 a pad")
	for spot_at: Vector2 in PICTURE_SPOTS:
		var under: PlaceCoverGround.Spot = ground.spot(spot_at.x, spot_at.y)
		assert_true(under.found and not under.wet, "the pond is not drawn over the picture suite's spot %s" % spot_at)


func test_the_wood_has_a_whole_fence_a_broken_fence_and_six_headstones_clear_of_the_picture_suites_spots() -> void:
	# Arrange
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	# Act
	place.call(&"build", builder, layout)
	var fences: Dictionary = place.get(&"fences")
	var ground: PlaceCoverGround = PlaceCoverGround.new(builder.triangles())
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "the wood builds clean with its props")
	if not assert_true(fences.has(WHOLE_FENCE) and fences.has(BROKEN_FENCE) and fences.size() == 2, "the wood's two fences: %s" % [fences.keys()]):
		return
	var whole: PlaceFence.Laid = fences[WHOLE_FENCE]
	var broken: PlaceFence.Laid = fences[BROKEN_FENCE]
	assert_eq(whole.feet.size(), WHOLE_POSTS, "the whole fence's posts")
	assert_eq(whole.rails.size(), WHOLE_RAILS, "the whole fence's rails, two a span")
	assert_true(whole.gaps.is_empty() and not whole.standing.has(0) and not whole.open.has(1), "the whole fence has no gap")
	assert_eq(broken.feet.size(), BROKEN_POSTS, "the broken fence's post places")
	assert_eq(broken.standing.count(1), BROKEN_STANDING, "the broken fence's posts standing")
	var hanging: int = 0
	for rail: PlaceFence.Rail in broken.rails:
		hanging += 1 if rail.hanging else 0
	assert_eq(broken.rails.size() - hanging, BROKEN_WHOLE_RAILS, "the broken fence's whole rails")
	assert_eq(hanging, BROKEN_HANGING_RAILS, "the broken fence's hanging rails")
	assert_eq(broken.gaps.size(), BROKEN_GAPS, "the broken fence's gaps")
	for width: float in broken.gap_widths:
		assert_true(width >= GAP_MIN and width <= GAP_MAX, "a gap of the broken fence is 1.0 to 4 m wide: %.2f" % width)
	for laid: PlaceFence.Laid in [whole, broken]:
		for i: int in laid.feet.size():
			var under: PlaceCoverGround.Spot = ground.spot(laid.feet[i].x, laid.feet[i].z)
			assert_true(under.found and absf(under.y - laid.feet[i].y) <= POST_ON_GROUND and under.kind == &"grass",
					"post %d stands on the grass: %s" % [i, laid.feet[i]])
			assert_almost_eq(laid.tops[i].distance_to(laid.feet[i]), FENCE_HEIGHT, 1e-4, "post %d is the scale-giver's 1.1 m" % i)
	var styles: Dictionary[String, int] = {}
	for row: PlaceLayout.MarkRow in layout.marks():
		if not row.meta.has("headstone"):
			continue
		assert_eq(str(row.meta["headstone"]), HEADSTONES.get(row.name, ""), "%s is the style the layout marks" % row.name)
		styles[str(row.meta["headstone"])] = styles.get(str(row.meta["headstone"]), 0) + 1
	assert_eq(styles, {"slab": OF_EACH_STYLE, "cross": OF_EACH_STYLE, "block": OF_EACH_STYLE} as Dictionary[String, int], "two headstones of each style")
	var timber: int = 0
	var stone: int = 0
	var pond: Rect2 = POND_BOX.grow(PICTURE_CLEAR)
	for t: BuilderTriangle in builder.triangles():
		if t.tile != TIMBER_TILE and t.tile != HEADSTONE_TILE:
			continue
		timber += 1 if t.tile == TIMBER_TILE else 0
		stone += 1 if t.tile == HEADSTONE_TILE else 0
		for p: Vector3 in [t.a, t.b, t.c]:
			for spot_at: Vector2 in PICTURE_SPOTS:
				if Vector2(p.x, p.z).distance_to(spot_at) < PICTURE_CLEAR:
					fail("a prop's %s at %s stands within %s m of the picture suite's spot %s" % [t.call_name, p, PICTURE_CLEAR, spot_at])
					return
			if pond.has_point(Vector2(p.x, p.z)):
				fail("a prop's %s at %s stands within %s m of the pond" % [t.call_name, p, PICTURE_CLEAR])
				return
	assert_eq(timber, TIMBER_TRIANGLES, "the fences' triangles")
	assert_eq(stone, HEADSTONE_TRIANGLES, "the six headstones' triangles")


func test_the_places_bake_passes_with_the_plants_and_overdraw_steps_reporting_the_wood() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	# Act
	var dir: String = _bake()
	if dir.is_empty():
		return
	var report: String = FileAccess.get_file_as_string(dir + "/report.txt")
	var plants: String = ""
	var overdraw: String = ""
	for line: String in report.split("\n"):
		if line.contains("plants: "):
			plants = line
		if line.contains("overdraw: "):
			overdraw = line
	# Assert
	var warnings: int = 0
	for line: String in report.split("\n"):
		if not line.begins_with("Warning: "):
			continue
		warnings += 1
		var listed: bool = false
		for head: String in LISTED_WARNINGS:
			listed = listed or line.begins_with("Warning: " + head)
		assert_true(listed, "a warning the list names with its reason: %s" % line)
	assert_true(warnings > 0, "the report's warnings were read: %d" % warnings)
	assert_true(plants.contains("plants: %d;" % STAND.size()), "the plants step counts the stand: '%s'" % plants)
	assert_true(plants.contains("; cards %d;" % WOOD_CARDS), "the plants step counts the wood's cards, the cover's among them: '%s'" % plants)
	assert_true(report.contains("Line: cells: %d cells;" % CELLS), "the place bakes to %d cell: the cut step's line and the cells step's are in\n%s"
			% [CELLS, "\n".join(Array(report.split("\n")).filter(func(line: String) -> bool: return line.contains(" cells")))])
	assert_false(report.contains("plants: none"), "the plants step no longer finds nothing")
	var deepest: RegEx = RegEx.create_from_string("overdraw: (\\d+) cards from (\\d+) eyes .*deepest ray (\\d+) ")
	var found: RegExMatch = deepest.search(overdraw)
	if not assert_not_null(found, "the overdraw step reports its deepest ray: '%s'" % overdraw):
		return
	assert_true(int(found.get_string(1)) > 0 and int(found.get_string(2)) > 0, "it cast at cards from eyes: '%s'" % overdraw)
	assert_le(int(found.get_string(3)), budgets.overdraw_depth_max(), "the deepest ray: '%s'" % overdraw)


func test_the_baked_cell_carries_each_ground_groups_shares_in_uv2_and_its_blend_material_the_groups_tiles_and_sizes() -> void:
	# Arrange
	var dir: String = _bake()
	if dir.is_empty():
		return
	# Act
	var scene: PackedScene = load("%s/%s/cell.scn" % [dir, BLEND_CELL]) as PackedScene
	if not assert_not_null(scene, "cell %s of the baked wood loads" % BLEND_CELL):
		return
	var root: Node = scene.instantiate()
	var found: Dictionary[String, MeshInstance3D] = {}
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		if node.has_meta(&"blend"):
			found["+".join(node.get_meta(&"blend") as PackedStringArray)] = node as MeshInstance3D
	# Assert
	var wanted: Array[String] = []
	for group: Array in BLEND_GROUPS:
		wanted.append("+".join(PackedStringArray(group)))
	var got: Array[String] = []
	got.assign(found.keys())
	wanted.sort()
	got.sort()
	assert_eq(got, wanted, "the cell's blended ground is drawn in these groups of kinds")
	for group: Array in BLEND_GROUPS:
		var kinds: PackedStringArray = PackedStringArray(group)
		var key: String = "+".join(kinds)
		if not found.has(key):
			continue
		var mesh: Mesh = found[key].mesh
		var material: ShaderMaterial = mesh.surface_get_material(0) as ShaderMaterial
		if not assert_not_null(material, "%s has a shader material" % key):
			continue
		assert_eq(material.shader.resource_path, BLEND_SHADER_FILE, "%s is drawn with the blend shader" % key)
		var metres: Vector3 = material.get_shader_parameter(&"tile_metres")
		for n: int in BLEND_TEXTURES.size():
			var texture: Texture2D = material.get_shader_parameter(BLEND_TEXTURES[n]) as Texture2D
			if n < kinds.size():
				assert_eq(texture.resource_path if texture != null else "", GROUND_TILES[StringName(kinds[n])],
						"%s: %s is %s's tile" % [key, BLEND_TEXTURES[n], kinds[n]])
				assert_almost_eq(metres[n], GROUND_METRES[StringName(kinds[n])], SHARE_SLACK,
						"%s: tile_metres[%d] is %s's tile size" % [key, n, kinds[n]])
			else:
				assert_null(texture, "%s: %s is not set" % [key, BLEND_TEXTURES[n]])
				assert_almost_eq(metres[n], BLEND_OWN_METRES[n], SHARE_SLACK, "%s: tile_metres[%d] is the shader's own" % [key, n])
		var uv2: PackedVector2Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]
		assert_true(uv2.size() >= 3, "%s carries UV2 at its %d corners" % [key, uv2.size()])
		var most: Vector3 = Vector3.ZERO
		var between: int = 0
		for at: Vector2 in uv2:
			if at.x < -SHARE_SLACK or at.y < -SHARE_SLACK or at.x > 1.0 + SHARE_SLACK or at.y > 1.0 + SHARE_SLACK:
				fail("%s: a UV2 of %s is outside 0 to 1" % [key, at])
				break
			var shares: Vector3 = PlaceGroundBlend.shares_of(at)
			most = most.max(shares)
			if shares.x > SHARE_SLACK and shares.x < 1.0 - SHARE_SLACK:
				between += 1
		for n: int in BLEND_TEXTURES.size():
			if n < kinds.size():
				assert_true(most[n] > SHARE_SEEN, "%s: %s has a share somewhere in the group" % [key, kinds[n]])
			else:
				assert_almost_eq(most[n], 0.0, SHARE_SLACK, "%s: no corner gives a share to tile %d, which the group has not" % [key, n])
		if kinds.size() == 1:
			assert_eq(between, 0, "%s: every corner is all %s" % [key, kinds[0]])
		else:
			assert_true(between > 0, "%s: corners between all and none carry the fall" % key)
		if kinds.size() == 2:
			assert_almost_eq(most.x, 1.0, SHARE_SLACK, "%s: the fall reaches all %s" % [key, kinds[0]])
			assert_almost_eq(most.y, 1.0, SHARE_SLACK, "%s: the fall reaches all %s" % [key, kinds[1]])
	root.free()


func test_the_baked_ponds_water_is_lit_covers_by_the_depth_under_it_and_its_material_has_its_tile_size_and_priority() -> void:
	# Arrange
	var dir: String = _bake()
	if dir.is_empty():
		return
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	place.call(&"build", builder, layout)
	var field: PlaceHeightField = place.get(&"field") as PlaceHeightField
	if not assert_not_null(field, "the wood's script keeps its height field"):
		return
	var file: Variant = JSON.parse_string(FileAccess.get_file_as_string(BAKE_KNOBS_FILE))
	var knobs: Dictionary = (file as Dictionary).get("knobs", {})
	# Act
	var scene: PackedScene = load("%s/%s/cell.scn" % [dir, BLEND_CELL]) as PackedScene
	if not assert_not_null(scene, "cell %s of the baked wood loads" % BLEND_CELL):
		return
	var root: Node = scene.instantiate()
	var waters: Array[MeshInstance3D] = []
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		if node.get_meta(&"shader", &"") == WATER_SHADER:
			waters.append(node as MeshInstance3D)
	# Assert
	assert_eq(waters.size(), 1, "the cell draws the pond's surface as one mesh")
	for name: String in WATER_KNOBS:
		assert_true(knobs.has(name), "place_bake_knobs.json has the knob '%s'" % name)
	var shallow: float = float(knobs.get("water_alpha_shallow", 0.0))
	var deep: float = float(knobs.get("water_alpha_deep", 0.0))
	var reach: float = float(knobs.get("water_alpha_depth", 1.0))
	var shore: float = float(knobs.get("water_alpha_shore_depth", 0.5))
	for water: MeshInstance3D in waters:
		var material: ShaderMaterial = water.mesh.surface_get_material(0) as ShaderMaterial
		if not assert_not_null(material, "the water has a shader material"):
			continue
		assert_eq(material.shader.resource_path, WATER_SHADER_FILE, "the water is drawn with the water shader")
		var texture: Texture2D = material.get_shader_parameter(WATER_TEXTURE) as Texture2D
		assert_eq(texture.resource_path if texture != null else "", WATER_TILE, "the material's %s is the water tile" % WATER_TEXTURE)
		assert_eq(material.get_shader_parameter(&"tile_metres"), knobs.get("water_tile_metres"),
				"the material's tile_metres is the knob water_tile_metres")
		assert_eq(material.render_priority, RenderPriorities.WATER, "the material's render priority is RenderPriorities.WATER")
		var arrays: Array = water.mesh.surface_get_arrays(0)
		var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		assert_true(at.size() >= WATER_CORNERS_MIN, "the water has %d corners, at least %d" % [at.size(), WATER_CORNERS_MIN])
		var darkest: float = INF
		var least: float = INF
		var most: float = -INF
		var worst: float = 0.0
		var worst_at: Vector3 = Vector3.ZERO
		var shore_most: float = 0.0
		var measured: int = 0
		var on_shore: int = 0
		for v: int in at.size():
			var c: Color = colours[v]
			darkest = minf(darkest, c.r + c.g + c.b)
			least = minf(least, c.a)
			most = maxf(most, c.a)
			var depth: float = at[v].y - field.height(at[v].x, at[v].z)
			measured += 1
			var want: float = lerpf(shallow, deep, clampf((depth - shore) / (reach - shore), 0.0, 1.0))
			if depth < shore:
				want = shallow * clampf(depth / shore, 0.0, 1.0)
			if depth <= WATER_SHORE_DEPTH:
				on_shore += 1
				shore_most = maxf(shore_most, c.a)
			if absf(c.a - want) > worst:
				worst = absf(c.a - want)
				worst_at = at[v]
		assert_true(darkest >= WATER_LIGHT_MIN, "every water corner carries light: the darkest vertex colour sums to %.4f, at least %s"
				% [darkest, WATER_LIGHT_MIN])
		assert_true(least >= 0.0 and most <= deep + COLOUR_STEP,
				"every corner's cover lies from 0 to water_alpha_deep %s: found %.4f to %.4f" % [deep, least, most])
		assert_true(on_shore >= WATER_SHORE_CORNERS_MIN, "%d corners lie on the shoreline (no deeper than %s m), at least %d"
				% [on_shore, WATER_SHORE_DEPTH, WATER_SHORE_CORNERS_MIN])
		assert_true(shore_most <= COLOUR_STEP, "the shoreline is clear: the most cover of a corner on it is %.4f, no more than one colour step"
				% shore_most)
		assert_true(most >= least + WATER_SPREAD_MIN, "the middle covers more than the rim: the most is %.4f, the least %.4f, at least %s apart"
				% [most, least, WATER_SPREAD_MIN])
		assert_true(measured >= WATER_CORNERS_MIN, "%d corners were measured, at least %d" % [measured, WATER_CORNERS_MIN])
		assert_le(worst, WATER_COVER_SLACK, "each corner's cover is its depth's: the worst is %.4f off at %s" % [worst, worst_at])
	root.free()


func test_a_grass_card_in_open_light_is_drawn_no_darker_than_the_ground_beside_it() -> void:
	# Arrange: story 034 ruling 12. A drawn colour is the tile's mean times the baked light (the vertex colour).
	var dir: String = _bake()
	if dir.is_empty():
		return
	var scene: PackedScene = load("%s/%s/cell.scn" % [dir, BLEND_CELL]) as PackedScene
	if not assert_not_null(scene, "cell %s of the baked wood loads" % BLEND_CELL):
		return
	var root: Node = scene.instantiate()
	var cards: MeshInstance3D = root.find_child("*%s" % GRASS_CARD_MESH, true, false) as MeshInstance3D
	var ground: MeshInstance3D = root.find_child("*%s" % GRASS_GROUND_MESH, true, false) as MeshInstance3D
	if not assert_true(cards != null and ground != null, "the cell has the grass cards' mesh and the all-grass ground's"):
		root.free()
		return
	var card_tile: float = _tile_value(GRASS_CARD_TILE)
	var ground_tile: float = _tile_value(GROUND_TILES[&"grass"])
	var ground_at: PackedVector3Array = ground.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var ground_light: PackedColorArray = ground.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var card_at: PackedVector3Array = cards.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var card_light: PackedColorArray = cards.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var ground_sun: PackedFloat32Array = ground.mesh.surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0]
	var card_sun: PackedFloat32Array = cards.mesh.surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0]
	# Act: each card corner that sees the whole sun and whose nearest ground corner does, against that corner.
	var held: int = 0
	var darkest: float = INF
	var ground_mean: float = 0.0
	var card_mean: float = 0.0
	for i: int in card_at.size():
		var near: int = -1
		var least: float = OPEN_REACH * OPEN_REACH
		for j: int in ground_at.size():
			var d: float = Vector2(ground_at[j].x - card_at[i].x, ground_at[j].z - card_at[i].z).length_squared()
			if d < least:
				least = d
				near = j
		if near < 0 or ground_sun[near * 4] < OPEN_SHARE or card_sun[i * 4] < OPEN_SHARE:
			continue
		var drawn_ground: float = (ground_light[near].r + ground_light[near].g + ground_light[near].b) * ground_tile
		var drawn_card: float = (card_light[i].r + card_light[i].g + card_light[i].b) * card_tile
		held += 1
		ground_mean += drawn_ground
		card_mean += drawn_card
		darkest = minf(darkest, drawn_card / drawn_ground)
	root.free()
	# Assert
	assert_true(card_tile > ground_tile, "the grass card's tile (%.4f) is lighter than the grass ground's (%.4f)" % [card_tile, ground_tile])
	if assert_true(held >= OPEN_CORNERS, "%d card corners stand by open ground" % held):
		assert_true(card_mean >= ground_mean, "grass cards in open light are drawn %.4f a corner, the ground beside them %.4f"
				% [card_mean / held, ground_mean / held])
		assert_true(darkest >= OPEN_FLOOR, "the darkest card in open light is drawn %.3f of the ground beside it" % darkest)


# The mean of the opaque pixels of the tile at `path`: red, green and blue summed, 0 to 3.
func _tile_value(path: String) -> float:
	var image: Image = (load(path) as Texture2D).get_image()
	if image.is_compressed():
		image.decompress()
	var sum: float = 0.0
	var count: int = 0
	for y: int in image.get_height():
		for x: int in image.get_width():
			var pixel: Color = image.get_pixel(x, y)
			if pixel.a >= 0.5:
				sum += pixel.r + pixel.g + pixel.b
				count += 1
	return sum / float(maxi(count, 1))


func test_a_small_firs_root_that_crosses_open_air_has_open_corners_and_no_face_is_left_unfilled() -> void:
	for plant_name: StringName in ROOT_FAULT_NAMES:
		# Arrange, Act
		var lines: PackedStringArray = _lone_tree_faults(ROOT_FAULT_SEED, &"fir", plant_name, ROOT_FAULT_AT, ROOT_FAULT_PARAMS)
		# Assert
		assert_eq(lines, PackedStringArray(), "the small fir '%s' with place seed %d lights every seen face" % [plant_name, ROOT_FAULT_SEED])


func test_a_bare_trees_root_ring_stands_clear_of_its_trunk_and_no_face_across_the_crook_is_left_unfilled() -> void:
	# Arrange, Act
	var lines: PackedStringArray = _lone_tree_faults(CROOK_FAULT_SEED, &"bare", CROOK_FAULT_NAME, CROOK_FAULT_AT, CROOK_FAULT_PARAMS)
	# Assert
	assert_eq(lines, PackedStringArray(), "the bare tree '%s' with place seed %d lights every seen face" % [CROOK_FAULT_NAME, CROOK_FAULT_SEED])


func test_the_great_oaks_branch_start_inside_its_trunk_is_no_unfilled_face_at_its_old_place() -> void:
	# Arrange, Act
	var lines: PackedStringArray = _lone_tree_faults(CAP_FAULT_SEED, &"broadleaf", CAP_FAULT_NAME, CAP_FAULT_AT, CAP_FAULT_PARAMS)
	# Assert
	assert_eq(lines, PackedStringArray(), "the great oak with place seed %d at %s lights every seen face" % [CAP_FAULT_SEED, CAP_FAULT_AT])


func test_terrain_proving_which_the_stand_left_has_no_plant() -> void:
	# Arrange
	var layout: PlaceLayout = PlaceLayout.read(LEFT_LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(LEFT_SCRIPT) as GDScript).new()
	# Act
	place.call(&"build", builder, layout)
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "terrain_proving builds clean")
	assert_true(builder.triangles().size() > 0)
	assert_eq(builder.plant_names(), [] as Array[StringName], "terrain_proving is back to its baseline: no plant")
	for row: PlaceLayout.MarkRow in layout.marks():
		assert_false(row.meta.has("plant"), "mark %s plants nothing" % row.name)


# The light step's unfilled faces for one tree alone on the wood's ground: the wood's layout read
# for its ground, a builder of `place_seed`, the ground laid as the place lays it and plant
# `plant_name` of `kind` at `at` with `params`, welded and lit. A line a fault; a build problem is
# a line too.
func _lone_tree_faults(place_seed: int, kind: StringName, plant_name: StringName, at: Vector2, params: Dictionary) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(place_seed, Color(0, 0, 0, 0), PlaceBuilderFixtures.ground_kinds(),
			PlaceBuilderFixtures.knobs())
	var terrain: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	var light_knobs: PlaceLightKnobs = PlaceLightKnobs.read_file(PlaceLightKnobs.FILE, problems)
	if not problems.is_empty():
		return problems
	var field: PlaceHeightField = PlaceHeightField.new(PlaceHeightField.shapes_from_layout(layout, terrain, builder.seed_for, problems),
			terrain, 0.0, builder.seed_for)
	builder.room(&"outside", [AABB(Vector3(-2.0, -10.0, -2.0), Vector3(68.0, 50.0, 68.0))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.terrain(&"spatial_env_baked", &"ground", field, Rect2(1.0, 1.0, 62.0, 62.0), budgets, CELL, [] as Array[PackedVector2Array],
			layout.knob(&"sun_yaw"))
	var spec: PlacePlantSpec = PlacePlantSpec.new(kind, plant_name, params)
	spec.ground = field.height
	PlacePlantSpec.plant(builder, Transform3D(Basis.IDENTITY, Vector3(at.x, field.height(at.x, at.y), at.y)), spec)
	if not builder.check().is_empty():
		return builder.check()
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = PlaceWeld.weld(triangles)
	var light: PlaceLightBake = PlaceLightBake.new(PlaceLightBake.sun_direction(float(layout.knob(&"sun_yaw")),
			float(layout.knob(&"sun_pitch"))), light_knobs)
	light.set_scene(triangles, builder.parts())
	light.bake(mesh, triangles)
	return light.unfilled_faults(mesh, triangles)


# The fixture baked to `ROOT` by a second engine process, once a run; "" (failing) when it failed.
func _bake() -> String:
	var dir: String = ROOT + "/" + PLACE
	if FileAccess.file_exists(dir + "/manifest.res"):
		return dir
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", PLACE, "--out", ProjectSettings.globalize_path(dir)]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0 or not FileAccess.file_exists(dir + "/manifest.res"):
		fail("the %s bake failed (%d):\n%s" % [PLACE, code, "\n".join(out)])
		return ""
	return dir
