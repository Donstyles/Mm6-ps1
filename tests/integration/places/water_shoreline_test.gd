## Place pipeline story 027's defect, lead ruling 9 after the first hand-back: a water's drawn surface
## is clipped to its shoreline. On both proving places, as their scripts build them, no corner of a
## water surface is left with the ground over it (the depth read from the place's own height field,
## the one the bed is cut on) beyond a weld tolerance, none lies past the water's edge, the clipped
## surface still reaches the shoreline, and it is no larger than the water's own outline allows.
extends "res://tests/support/test_case.gd"

## Each place: its name, its layout and its script.
const PLACES: Array[Array] = [
	["terrain_proving", "res://assets/places/terrain_proving/layout.tscn", "res://tools/places/terrain_proving/place.gd"],
	["wood_proving", "res://assets/places/wood_proving/layout.tscn", "res://tools/places/wood_proving/place.gd"],
]
## The builder call whose triangles are water surfaces.
const WATER_CALL: StringName = &"water"
## How far under 0 a corner's depth, or its place inside the edge, may stand, metres: the builder's
## weld tolerance (`PlaceBuilder.CUT_WELD`).
const SHORE_SLACK: float = 1e-4
## At least this many corners of a place's water lie on its shoreline (depth within `SHORE_SLACK` of 0).
const SHORE_CORNERS_MIN: int = 20
## At least this many surface triangles a place.
const TRIANGLES_MIN: int = 30


func test_no_corner_of_a_water_surface_is_left_over_dry_ground_or_past_the_waters_edge() -> void:
	for row: Array in PLACES:
		# Arrange
		var layout: PlaceLayout = PlaceLayout.read(row[1])
		var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
				PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
		var place: Object = (load(row[2]) as GDScript).new()
		place.call(&"build", builder, layout)
		var field: PlaceHeightField = place.get(&"field") as PlaceHeightField
		if not assert_not_null(field, "%s: the script keeps its height field" % row[0]):
			continue
		var triangles: int = 0
		var on_shore: int = 0
		var driest: float = INF
		var driest_at: Vector3 = Vector3.ZERO
		var outmost: float = INF
		var outmost_at: Vector3 = Vector3.ZERO
		var carried: float = INF
		# Act
		for t: BuilderTriangle in builder.triangles():
			if t.call_name != WATER_CALL:
				continue
			triangles += 1
			for d: float in t.depths:
				carried = minf(carried, d)
			for p: Vector3 in [t.a, t.b, t.c]:
				var depth: float = p.y - field.height(p.x, p.z)
				if depth < driest:
					driest = depth
					driest_at = p
				if absf(depth) <= SHORE_SLACK:
					on_shore += 1
				var inside: float = -INF
				for water: PlaceTerrainWater in field.waters():
					inside = maxf(inside, water.inward(p.x, p.z))
				if inside < outmost:
					outmost = inside
					outmost_at = p
		# Assert
		assert_true(triangles >= TRIANGLES_MIN, "%s: %d water surface triangles, at least %d" % [row[0], triangles, TRIANGLES_MIN])
		assert_true(driest >= -SHORE_SLACK, "%s: no surface corner has the ground over it: the driest is %.5f m deep at %s, not under -%s"
				% [row[0], driest, driest_at, SHORE_SLACK])
		assert_true(carried >= -SHORE_SLACK, "%s: no surface triangle carries a depth under 0: the least is %.5f m" % [row[0], carried])
		assert_true(outmost >= -SHORE_SLACK, "%s: no surface corner lies past its water's edge: the outmost is %.5f m inside at %s"
				% [row[0], outmost, outmost_at])
		assert_true(on_shore >= SHORE_CORNERS_MIN, "%s: the surface reaches the shoreline: %d corners lie at depth 0, at least %d"
				% [row[0], on_shore, SHORE_CORNERS_MIN])
