## Place pipeline story 006: corners from separate calls weld to one vertex within a tolerance
## relative to the largest coordinate, a vertex on another triangle's edge splits it, every
## triangle across a cell border is cut once with the same vertex on both sides, a triangle in a
## border plane goes to one cell by its middle, and the result does not depend on input order
## (ADR-0001 Decision 6, steps 2, 3 and 9).
extends "res://tests/support/test_case.gd"

const CELL: float = 64.0
## Story 006b's sprite: its shader, the floor's, and its centre in cell (1, 0).
const SPRITE_SHADER: StringName = &"spatial_env_sprite"
const BAKED_SHADER: StringName = &"spatial_env_baked"
const SPRITE_CENTRE: Vector3 = Vector3(70, 1.25, 10)


# --- the tolerance ------------------------------------------------------------------------------

func test_the_tolerance_is_the_larger_of_1e_5_and_four_float32_steps() -> void:
	assert_eq(PlaceWeld.tolerance_at(1.0), 1e-5, "small coordinates: 1e-5 m")
	assert_eq(PlaceWeld.tolerance_at(1000.0), 4.0 * pow(2.0, -14.0), "1000 m: four steps of 2^-14")
	assert_eq(PlaceWeld.tolerance_at(1024.0), 4.0 * pow(2.0, -13.0), "1024 m: the next step up")
	assert_eq(PlaceWeld.tolerance_at(-1000.0), PlaceWeld.tolerance_at(1000.0), "by size, not sign")


# --- weld ---------------------------------------------------------------------------------------

func test_two_corners_3e_5_apart_at_x_1000_weld_to_one_vertex() -> void:
	var near: float = 3e-5
	var tris: Array[BuilderTriangle] = [
		_tri(Vector3(1000, 0, 0), Vector3(1000, 0, 1), Vector3(1001, 0, 0)),
		_tri(Vector3(1001, 0, near), Vector3(1000 + near, 0, 1), Vector3(1001, 0, 1)),
	] as Array[BuilderTriangle]

	var mesh: BakeMesh = PlaceWeld.weld(tris)

	assert_eq(mesh.positions.size(), 4, "six corners, four vertices: " + str(mesh.positions))
	assert_eq(mesh.welded, 2, "two corners joined an earlier vertex")
	assert_eq(mesh.triangle_count(), 2, "both triangles kept")


func test_two_corners_3e_5_apart_near_the_origin_stay_two() -> void:
	var tris: Array[BuilderTriangle] = [
		_tri(Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(2, 0, 0)),
		_tri(Vector3(1 + 3e-5, 0, 1), Vector3(2, 0, 1), Vector3(2, 0, 2)),
	] as Array[BuilderTriangle]

	var mesh: BakeMesh = PlaceWeld.weld(tris)

	assert_eq(mesh.positions.size(), 6, "1e-5 m at 2 m: nothing welds")
	assert_eq(mesh.welded, 0, "none joined")


func test_a_vertex_that_close_to_another_triangles_edge_splits_it_and_is_counted() -> void:
	var tris: Array[BuilderTriangle] = [
		_tri(Vector3(0, 0, 0), Vector3(0, 0, 2), Vector3(2, 0, 0)),
		_tri(Vector3(0, 0, 0), Vector3(1, 0, -5e-6), Vector3(1, 0, -1)),
		_tri(Vector3(1, 0, -5e-6), Vector3(2, 0, 0), Vector3(1, 0, -1)),
	] as Array[BuilderTriangle]

	var mesh: BakeMesh = PlaceWeld.weld(tris)

	assert_eq(mesh.t_splits, 1, "one edge split at one vertex")
	assert_eq(mesh.triangle_count(), 4, "the long edge's triangle became two")
	assert_eq(_vertices_inside_edges(mesh), 0, "no vertex is left on another triangle's edge")
	assert_almost_eq(_area(mesh), 2.0 + 1.0, 1e-4, "no area lost or gained")
	assert_eq(_facing_flips(mesh, tris), 0, "every piece faces as its source")


func test_a_triangle_whose_corners_weld_together_is_dropped_and_counted() -> void:
	var tris: Array[BuilderTriangle] = [
		_tri(Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)),
		_tri(Vector3(5, 0, 5), Vector3(5, 0, 5 + 2e-6), Vector3(6, 0, 5)),
	] as Array[BuilderTriangle]

	var mesh: BakeMesh = PlaceWeld.weld(tris)

	assert_eq(mesh.collapsed, 1, "one collapsed")
	assert_eq(mesh.triangle_count(), 1, "and left out")
	assert_eq(mesh.sources, PackedInt32Array([0]), "the kept one names its source")


# --- sprites keep their triangles (story 006b) ----------------------------------------------------

func test_a_sprites_two_triangles_survive_the_weld_and_the_cut_and_land_in_the_cell_of_its_centre() -> void:
	var builder: PlaceBuilder = _sprite_yard()
	var tris: Array[BuilderTriangle] = builder.triangles()

	var mesh: BakeMesh = PlaceWeld.weld(tris)
	var after_weld: PackedInt32Array = _sprite_triangles(mesh, tris)
	PlaceCellCut.cut(mesh, CELL)
	var cells: Dictionary[Vector2i, PackedInt32Array] = PlaceCellCut.cells(mesh, CELL)

	assert_eq(mesh.collapsed, 0, "nothing collapsed: a sprite is not a collapsed triangle")
	assert_eq(after_weld.size(), 2, "both sprite triangles survive the weld")
	var kept: PackedInt32Array = _sprite_triangles(mesh, tris)
	assert_eq(kept.size(), 2, "and the cut")
	var held: int = 0
	for t: int in kept:
		for k: int in 3:
			assert_eq(mesh.corner(t, k), SPRITE_CENTRE, "every corner at the centre")
		held += 1 if (cells.get(Vector2i(1, 0), PackedInt32Array()) as PackedInt32Array).has(t) else 0
	assert_eq(held, 2, "both in cell (1, 0), which holds the centre")


func test_a_sprite_on_another_triangles_edge_is_kept_while_a_collapsed_triangle_is_dropped_and_counted() -> void:
	var on_edge: Vector3 = Vector3(0, 0, 0.5)
	var tris: Array[BuilderTriangle] = [
		_tri(Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)),
		_sprite_tri(on_edge, PackedVector2Array([Vector2(-1, -1), Vector2(1, 1), Vector2(1, -1)])),
		_sprite_tri(on_edge, PackedVector2Array([Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1)])),
		_tri(Vector3(5, 0, 5), Vector3(5, 0, 5 + 2e-6), Vector3(6, 0, 5)),
	] as Array[BuilderTriangle]

	var mesh: BakeMesh = PlaceWeld.weld(tris)

	assert_eq(mesh.collapsed, 1, "the collapsed non-sprite is still dropped and counted")
	assert_eq(mesh.t_splits, 1, "the sprite's centre on the floor's edge splits it once")
	assert_eq(_sprite_triangles(mesh, tris).size(), 2, "the sprite is kept through the T-junction split")
	assert_false(mesh.sources.has(3), "the collapsed one is left out")
	assert_eq(mesh.triangle_count(), 4, "two floor pieces and the sprite's two")


func test_a_cell_written_from_a_sprite_holds_it_with_its_uv2_offsets_in_corner_order() -> void:
	var builder: PlaceBuilder = _sprite_yard()
	var tris: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = PlaceWeld.weld(tris)
	PlaceCellCut.cut(mesh, CELL)
	var count: int = mesh.corners.size()
	mesh.corner_share.resize(count)
	mesh.corner_sky.resize(count)
	mesh.corner_sun.resize(count)
	for i: int in count:
		mesh.corner_share[i] = 1.0
		mesh.corner_sky[i] = Color(0.3, 0.3, 0.3, 1.0)
		mesh.corner_sun[i] = Color(0.5, 0.5, 0.5, 1.0)
	PlaceHazeBake.new(builder.rooms(), builder.openings(), builder.parts(), PlaceBuilderFixtures.PLACE_HAZE,
			4.0, 1.0, 0.25).colour(mesh, tris)
	var rooms: Array[RoomInfo] = builder.rooms()
	rooms[0].layer = 1
	var writer: PlaceCellWriter = PlaceCellWriter.new(mesh, tris, rooms,
			PlaceCellWriter.corner_normals(mesh, tris, null), PlaceMaterialsStore.new())

	var root: Node3D = writer.cell_node(Vector2i(1, 0), PlaceCellCut.cells(mesh, CELL)[Vector2i(1, 0)])

	assert_eq(writer.problems, PackedStringArray(), "no faults")
	var sprite: MeshInstance3D = null
	for child: Node in root.get_children():
		if child.get_meta(&"shader") == SPRITE_SHADER:
			sprite = child
	if not assert_not_null(sprite, "the cell holds a sprite mesh"):
		root.free()
		return
	var arrays: Array = sprite.mesh.surface_get_arrays(0)
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var uv2: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var sources: Array[BuilderTriangle] = []
	for t: BuilderTriangle in tris:
		if t.is_sprite():
			sources.append(t)
	assert_eq(index.size(), 6, "the sprite's two triangles")
	for j: int in mini(index.size() / 3, sources.size()):
		for k: int in 3:
			var got: Vector2 = uv2[index[j * 3 + k]]
			assert_true(got.distance_to(sources[j].offsets[k]) < 1e-4,
					"triangle %d corner %d: UV2 %s is the builder's offset %s" % [j, k, got, sources[j].offsets[k]])
	root.free()


# --- cut at cell borders ------------------------------------------------------------------------

func test_one_100_m_triangle_across_four_squares_is_cut_into_pieces_each_in_one_square() -> void:
	var tris: Array[BuilderTriangle] = [
		_tri(Vector3(20, 0, 20), Vector3(40, 0, 110), Vector3(120, 0, 30)),
	] as Array[BuilderTriangle]
	var mesh: BakeMesh = PlaceWeld.weld(tris)

	PlaceCellCut.cut(mesh, CELL)

	var cells: Dictionary[Vector2i, PackedInt32Array] = PlaceCellCut.cells(mesh, CELL)
	assert_eq(cells.keys(), [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1)],
			"four squares, in order")
	assert_eq(_pieces_outside_their_square(mesh), 0, "every piece inside its square")
	assert_eq(_border_mismatches(mesh), 0, "both sides of each border hold the same edges")
	assert_eq(_vertices_inside_edges(mesh), 0, "no vertex on another triangle's edge")
	assert_almost_eq(_area(mesh), _area_of(tris), 1e-2, "no area lost or gained")
	assert_eq(_facing_flips(mesh, tris), 0, "every piece faces as its source")
	assert_eq(mesh.positions.size(), 3 + mesh.cut_vertices, "every new vertex is a cut's")
	assert_eq(_cut_vertices_off_a_border(mesh), 0, "every cut vertex lies exactly on a border")
	assert_eq(_shared_positions(mesh), 0, "no edge was cut twice: no two vertices in one place")


func test_a_border_edge_two_triangles_share_is_cut_once_at_one_vertex() -> void:
	var tris: Array[BuilderTriangle] = [
		_tri(Vector3(20, 0, 20), Vector3(40, 0, 110), Vector3(120, 0, 30)),
		_tri(Vector3(120, 0, 30), Vector3(40, 0, 110), Vector3(130, 0, 120)),
	] as Array[BuilderTriangle]
	var mesh: BakeMesh = PlaceWeld.weld(tris)

	PlaceCellCut.cut(mesh, CELL)

	assert_eq(_vertices_inside_edges(mesh), 0, "the shared edge's cut is one vertex for both")
	assert_eq(_border_mismatches(mesh), 0, "both sides of each border hold the same edges")
	assert_eq(_pieces_outside_their_square(mesh), 0, "every piece inside its square")
	assert_almost_eq(_area(mesh), _area_of(tris), 1e-2, "no area lost or gained")


func test_a_wall_in_the_plane_x_64_goes_by_its_middle_to_one_cell_only() -> void:
	var tris: Array[BuilderTriangle] = [
		_tri(Vector3(64, 0, 10), Vector3(64, 5, 10), Vector3(64, 0, 20)),
	] as Array[BuilderTriangle]
	var mesh: BakeMesh = PlaceWeld.weld(tris)

	PlaceCellCut.cut(mesh, CELL)

	var cells: Dictionary[Vector2i, PackedInt32Array] = PlaceCellCut.cells(mesh, CELL)
	assert_eq(mesh.triangle_count(), 1, "not cut")
	assert_eq(cells.keys(), [Vector2i(1, 0)], "the half-open square [64, 128) holds it")
	assert_eq(PlaceCellCut.cell_of(mesh, 0, CELL), Vector2i(1, 0), "by its middle")


func test_a_triangle_with_a_corner_on_the_border_is_cut_into_two() -> void:
	var tris: Array[BuilderTriangle] = [
		_tri(Vector3(64, 0, 10), Vector3(60, 0, 20), Vector3(70, 0, 20)),
	] as Array[BuilderTriangle]
	var mesh: BakeMesh = PlaceWeld.weld(tris)

	PlaceCellCut.cut(mesh, CELL)

	assert_eq(mesh.triangle_count(), 2, "split at the opposite edge")
	assert_eq(mesh.cut_vertices, 1, "one new vertex")
	assert_eq(_pieces_outside_their_square(mesh), 0, "each in its square")
	assert_eq(_facing_flips(mesh, tris), 0, "every piece faces as its source")


# --- order does not matter -----------------------------------------------------------------------

func test_the_same_triangles_shuffled_give_the_same_vertex_table_and_cut_positions() -> void:
	var tris: Array[BuilderTriangle] = _mixed()
	var shuffled: Array[BuilderTriangle] = []
	for i: int in tris.size():
		shuffled.append(tris[(i * 5 + 3) % tris.size()])

	var first: BakeMesh = PlaceWeld.weld(tris)
	PlaceCellCut.cut(first, CELL)
	var second: BakeMesh = PlaceWeld.weld(shuffled)
	PlaceCellCut.cut(second, CELL)

	assert_eq(_sorted(first.positions), _sorted(second.positions), "the vertex table, sorted")
	assert_eq(_sorted(first.positions.slice(first.weld_vertex_count)),
			_sorted(second.positions.slice(second.weld_vertex_count)), "the cut positions, sorted")
	assert_eq(first.weld_vertex_count, second.weld_vertex_count, "as many welded vertices")
	assert_eq(first.t_splits, second.t_splits, "as many splits")
	assert_eq(first.cut_vertices, second.cut_vertices, "as many cuts")
	assert_eq(first.triangle_count(), second.triangle_count(), "as many pieces")
	assert_ge(first.cut_vertices, 4, "the fixture was cut")
	assert_ge(first.t_splits, 1, "and split")
	assert_ge(first.welded, 2, "and welded across calls")


# --- cell_size from bake data ------------------------------------------------------------------

func test_cell_size_is_read_from_the_bake_data_as_an_exact_binary_fraction() -> void:
	var problems: PackedStringArray = PackedStringArray()

	var knobs: PlaceBakeKnobs = PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, problems)

	assert_eq(problems, PackedStringArray(), "the shipped file reads")
	assert_not_null(knobs, "knobs")
	if knobs != null:
		assert_eq(knobs.cell_size, 64.0, "64 m to start")


func test_a_cell_size_that_is_not_an_exact_binary_fraction_or_not_above_0_is_refused() -> void:
	for bad: Variant in [0.1, 0.0, -64.0, "64"]:
		var problems: PackedStringArray = PackedStringArray()
		var knobs: PlaceBakeKnobs = PlaceBakeKnobs.from_dict({"cell_size": bad, "collision_chunk_max": 2500,
				"place_collision_triangles_max": 1000000, "cold_bake_budget_seconds": 60, "cold_bake_warn_percent": 80,
				"ladders_traversable": false, "place_pieces_max": 4096, "puzzle_states_max": 1000000, "blend_width": 1.5,
			"water_alpha_shallow": 0.35, "water_alpha_deep": 0.85, "water_alpha_depth": 1.0, "water_tile_metres": 2.5, "water_alpha_shore_depth": 0.08,
			"sky_haze_gap_max": 12, "sky_dome_margin": 200.0}, problems)
		assert_null(knobs, "refused %s" % str(bad))
		assert_eq(problems.size(), 1, str(problems))
		if problems.size() == 1:
			assert_true(problems[0].contains("'cell_size'"), problems[0])
	assert_not_null(PlaceBakeKnobs.from_dict({"cell_size": 0.5, "collision_chunk_max": 2500,
			"place_collision_triangles_max": 1000000, "cold_bake_budget_seconds": 60, "cold_bake_warn_percent": 80,
			"ladders_traversable": false, "place_pieces_max": 4096, "puzzle_states_max": 1000000, "blend_width": 1.5,
			"water_alpha_shallow": 0.35, "water_alpha_deep": 0.85, "water_alpha_depth": 1.0, "water_tile_metres": 2.5, "water_alpha_shore_depth": 0.08,
			"sky_haze_gap_max": 12, "sky_dome_margin": 200.0}, PackedStringArray()), "0.5 is exact")


# --- fixtures and measures ----------------------------------------------------------------------

func _tri(a: Vector3, b: Vector3, c: Vector3) -> BuilderTriangle:
	var tri: BuilderTriangle = BuilderTriangle.new()
	tri.a = a
	tri.b = b
	tri.c = c
	return tri


## A sprite triangle with every corner at `centre` and the view-space `offsets` at its corners.
func _sprite_tri(centre: Vector3, offsets: PackedVector2Array) -> BuilderTriangle:
	var tri: BuilderTriangle = _tri(centre, centre, centre)
	tri.offsets = offsets
	return tri


## A yard in the open air: a floor across the border x = 64 and one sprite at `SPRITE_CENTRE`.
func _sprite_yard() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"yard", [AABB(Vector3(30, -1, -5), Vector3(70, 20, 30))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	builder.quad(BAKED_SHADER, Vector3(40, 0, 0), Vector3(90, 0, 0), Vector3(90, 0, 20), Vector3(40, 0, 20), Vector3.UP)
	builder.sprite(SPRITE_SHADER, SPRITE_CENTRE, 2.0, 0.3)
	assert_eq(builder.check(), PackedStringArray(), "the yard builds")
	return builder


## The mesh's triangles whose builder triangle is a sprite.
func _sprite_triangles(mesh: BakeMesh, tris: Array[BuilderTriangle]) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for t: int in mesh.triangle_count():
		if not tris[mesh.sources[t]].offsets.is_empty():
			out.append(t)
	return out


## A floor across four squares with a near-weld, a T-junction and a wall on a border.
func _mixed() -> Array[BuilderTriangle]:
	var out: Array[BuilderTriangle] = []
	out.append(_tri(Vector3(20, 0, 20), Vector3(40, 0, 110), Vector3(120, 0, 30)))
	out.append(_tri(Vector3(120, 0, 30), Vector3(40, 0, 110), Vector3(130, 0, 120)))
	out.append(_tri(Vector3(20, 0, 20), Vector3(120, 0, 30), Vector3(70, 0, 25 + 3e-6)))
	out.append(_tri(Vector3(64, 0, 10), Vector3(64, 5, 10), Vector3(64, 0, 20)))
	out.append(_tri(Vector3(64, 5, 10), Vector3(64 + 2e-6, 5, 20), Vector3(64, 0, 20)))
	out.append(_tri(Vector3(100, 2, 100), Vector3(100, 2, 140), Vector3(140, 2, 100)))
	out.append(_tri(Vector3(100 + 3e-5, 2, 140), Vector3(140, 2, 140), Vector3(140 + 3e-5, 2, 100)))
	return out


func _area(mesh: BakeMesh) -> float:
	var total: float = 0.0
	for t: int in mesh.triangle_count():
		total += 0.5 * (mesh.corner(t, 2) - mesh.corner(t, 0)).cross(mesh.corner(t, 1) - mesh.corner(t, 0)).length()
	return total


func _area_of(tris: Array[BuilderTriangle]) -> float:
	var total: float = 0.0
	for tri: BuilderTriangle in tris:
		total += 0.5 * (tri.c - tri.a).cross(tri.b - tri.a).length()
	return total


## Pieces facing against their source triangle (skipping pieces too thin to have a facing).
func _facing_flips(mesh: BakeMesh, tris: Array[BuilderTriangle]) -> int:
	var flips: int = 0
	for t: int in mesh.triangle_count():
		var n: Vector3 = (mesh.corner(t, 2) - mesh.corner(t, 0)).cross(mesh.corner(t, 1) - mesh.corner(t, 0))
		if n.length() < 1e-6:
			continue
		if n.normalized().dot(tris[mesh.sources[t]].facing()) < 0.99:
			flips += 1
	return flips


## How many vertices of the mesh lie strictly inside some triangle's edge, within 1e-5 m.
func _vertices_inside_edges(mesh: BakeMesh) -> int:
	var found: int = 0
	for t: int in mesh.triangle_count():
		for k: int in 3:
			var i: int = mesh.corners[t * 3 + k]
			var j: int = mesh.corners[t * 3 + (k + 1) % 3]
			var a: Vector3 = mesh.positions[i]
			var ab: Vector3 = mesh.positions[j] - a
			for v: int in mesh.positions.size():
				if v == i or v == j:
					continue
				var s: float = (mesh.positions[v] - a).dot(ab) / ab.length_squared()
				if s <= 1e-9 or s >= 1.0 - 1e-9:
					continue
				if (a + ab * s).distance_to(mesh.positions[v]) < 1e-5:
					found += 1
	return found


func _cut_vertices_off_a_border(mesh: BakeMesh) -> int:
	var off: int = 0
	for v: int in range(mesh.weld_vertex_count, mesh.positions.size()):
		var p: Vector3 = mesh.positions[v]
		if fposmod(p.x, CELL) != 0.0 and fposmod(p.z, CELL) != 0.0:
			off += 1
	return off


func _shared_positions(mesh: BakeMesh) -> int:
	var seen: Dictionary[Vector3, bool] = {}
	var shared: int = 0
	for p: Vector3 in mesh.positions:
		if seen.has(p):
			shared += 1
		seen[p] = true
	return shared


func _pieces_outside_their_square(mesh: BakeMesh) -> int:
	var outside: int = 0
	for t: int in mesh.triangle_count():
		var cell: Vector2i = PlaceCellCut.cell_of(mesh, t, CELL)
		for k: int in 3:
			var p: Vector3 = mesh.corner(t, k)
			if p.x < cell.x * CELL or p.x > (cell.x + 1) * CELL or p.z < cell.y * CELL \
					or p.z > (cell.y + 1) * CELL:
				outside += 1
	return outside


## Edges lying on a border line held by the cell on one side and not the other.
func _border_mismatches(mesh: BakeMesh) -> int:
	var by_side: Dictionary[String, Dictionary] = {}
	for t: int in mesh.triangle_count():
		var cell: Vector2i = PlaceCellCut.cell_of(mesh, t, CELL)
		for k: int in 3:
			var i: int = mesh.corners[t * 3 + k]
			var j: int = mesh.corners[t * 3 + (k + 1) % 3]
			var a: Vector3 = mesh.positions[i]
			var b: Vector3 = mesh.positions[j]
			for axis: int in [0, 2]:
				if a[axis] != b[axis] or fposmod(a[axis], CELL) != 0.0:
					continue
				var line_at: int = int(a[axis] / CELL)
				var own: int = cell.x if axis == 0 else cell.y
				var side: String = "low" if own < line_at else "high"
				var key: String = "%d:%d" % [axis, line_at]
				if not by_side.has(key):
					by_side[key] = {"low": {}, "high": {}}
				by_side[key][side][Vector2i(mini(i, j), maxi(i, j))] = true
	var mismatches: int = 0
	for key: String in by_side:
		var low: Dictionary = by_side[key]["low"]
		var high: Dictionary = by_side[key]["high"]
		if low.is_empty() or high.is_empty():
			continue
		for edge: Variant in low:
			if not high.has(edge):
				mismatches += 1
		for edge: Variant in high:
			if not low.has(edge):
				mismatches += 1
	return mismatches


func _sorted(points: PackedVector3Array) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for p: Vector3 in points:
		out.append(p)
	out.sort_custom(func(p: Vector3, q: Vector3) -> bool:
		if p.x != q.x:
			return p.x < q.x
		if p.y != q.y:
			return p.y < q.y
		return p.z < q.z)
	return out
