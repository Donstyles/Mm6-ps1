## Place pipeline story 015: marks are set on the ground by ADR-0001 Decision 3's rule (a ray down
## from `snap_lift` above, `snap_reach` below, the first up-facing face, moves over `snap_report`
## reported, nothing within reach a failure naming the mark); the manifest holds the snapped
## placements, `fall_out_height`, the ids and every field of ADR-0001's table; the report lists
## moved marks, notes, ids, retired ids, triangles before and after cuts and each cell's size and
## time; more than `creatures_awake_max` creature placements fail the bake and a `leash_range` over
## one `cell_size` warns; the map is a PNG with a lettered grid, the marks at their pixels and the
## benchmark route or a warning that there is none (ADR-0001 Decisions 3 and 7; ADR-0013 Decision 8).
##
## The snapping, the checks and the map are built in memory, the rays cast in a scratch `World3D`
## dropped in `after_each`; the bakes run in a second engine process, as `place_bake_nav_step_test.gd`
## does, into `user://` folders removed in `after_each`.
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
const OUT: String = "user://place_manifest_report"
const COURT: String = "res://tests/fixtures/places/fixture_court"
const MARKS: String = "res://tests/fixtures/places/fixture_court_marks"
const CROWD: String = "res://tests/fixtures/places/fixture_court_crowd"
const LIMIT_SECONDS: String = "180"
## ADR-0001 Decision 3's figures, as the shipped file holds them.
const LIFT: float = 0.25
const REACH: float = 3.0
const REPORT_OVER: float = 0.25
const NEAR: float = 1e-3
## The roster's first kinds (creature-roster GDD), standing in for its data.
const CREATURES: Array[StringName] = [&"darter", &"slinger", &"plodder", &"loomer"]
const CELL: float = 64.0

var _world: World3D = null


func after_each() -> void:
	_world = null
	_remove(OUT)


# --- criterion 1: snapping ------------------------------------------------------------------------

func test_a_mark_1_5_m_above_a_floor_with_snap_on_is_set_on_the_floor_and_reported() -> void:
	var snap: PlaceSnap = _snap_over_floor([_mark(&"lamp", Vector3(3, 1.5, 3), true)])

	assert_eq(snap.errors, PackedStringArray(), "no fault")
	assert_almost_eq(snap.snapped[&"lamp"].origin.y, 0.0, NEAR, "set on the floor")
	assert_eq(snap.snapped[&"lamp"].origin.x, 3.0, "x kept")
	assert_true(_holds(snap.lines, ["snap", "'lamp'", "1.50 m"]), "the move is reported: %s" % [snap.lines])


func test_a_mark_with_snap_off_stays_where_the_owner_left_it() -> void:
	var turned: Transform3D = Transform3D(Basis(Vector3.UP, 0.5), Vector3(3, 1.5, 3))
	var mark: PlaceLayout.MarkRow = _mark(&"hung", turned.origin, false)
	mark.transform = turned
	var snap: PlaceSnap = _snap_over_floor([mark])

	assert_eq(snap.errors, PackedStringArray(), "no fault")
	assert_eq(snap.snapped.get(&"hung", turned), turned, "unmoved")
	assert_false(_holds(snap.lines, ["'hung'"]), "not reported as moved: %s" % [snap.lines])


func test_a_snapped_mark_keeps_its_rotation() -> void:
	var mark: PlaceLayout.MarkRow = _mark(&"turned", Vector3(3, 1.0, 3), true)
	mark.transform = Transform3D(Basis(Vector3.UP, 0.75), Vector3(3, 1.0, 3))
	var snap: PlaceSnap = _snap_over_floor([mark])

	assert_true(snap.snapped[&"turned"].basis.is_equal_approx(Basis(Vector3.UP, 0.75)), "rotation kept")


func test_a_mark_sunk_0_1_m_into_a_deck_is_set_on_the_decks_top() -> void:
	var builder: PlaceBuilder = _floor_builder()
	builder.box(SHADER, Vector3(6, 0.8, 6), Vector3(10, 1.0, 10), true, 0.0)
	var snap: PlaceSnap = _snap(builder, [_mark(&"sunk", Vector3(8, 0.9, 8), true)])

	assert_eq(snap.errors, PackedStringArray(), "no fault")
	assert_almost_eq(snap.snapped[&"sunk"].origin.y, 1.0, NEAR, "on the deck's top")


func test_a_mark_just_under_a_deck_skips_the_decks_underside_and_lands_on_the_floor() -> void:
	var builder: PlaceBuilder = _floor_builder()
	builder.box(SHADER, Vector3(6, 1.0, 6), Vector3(10, 1.2, 10), true, 0.0)
	var snap: PlaceSnap = _snap(builder, [_mark(&"under", Vector3(8, 0.9, 8), true)])

	assert_eq(snap.errors, PackedStringArray(), "no fault")
	assert_almost_eq(snap.snapped[&"under"].origin.y, 0.0, NEAR, "the down-facing underside at 1.0 is skipped")


func test_a_mark_with_nothing_up_facing_within_3_m_below_fails_naming_it() -> void:
	var snap: PlaceSnap = _snap_over_floor([_mark(&"cloud", Vector3(3, 3.5, 3), true),
			_mark(&"off_the_floor", Vector3(40, 0, 40), true)])

	assert_eq(snap.errors.size(), 2, "two faults: %s" % [snap.errors])
	assert_true(_holds(snap.errors, ["'cloud'", "3 m"]), "the first named: %s" % [snap.errors])
	assert_true(_holds(snap.errors, ["'off_the_floor'"]), "the second named: %s" % [snap.errors])


func test_a_part_at_rest_is_ground_a_mark_snaps_onto() -> void:
	var builder: PlaceBuilder = _floor_builder()
	builder.part("test/lift/cage", &"lift_cage")
	builder.box(SHADER, Vector3(2, 0, 2), Vector3(4, 1.5, 4), true, 0.0)
	builder.end_part()
	var snap: PlaceSnap = _snap(builder, [_mark(&"rider", Vector3(3, 2.5, 3), true)])

	assert_eq(snap.errors, PackedStringArray(), "no fault")
	assert_almost_eq(snap.snapped[&"rider"].origin.y, 1.5, NEAR, "on the cage's top")


func test_the_fall_out_height_is_the_lowest_collision_vertex_less_the_margin() -> void:
	var builder: PlaceBuilder = _floor_builder()
	builder.box(SHADER, Vector3(12, -2.5, 12), Vector3(14, 0, 14), true, 0.0)
	builder.quad(SHADER, Vector3(0, -9, 0), Vector3(1, -9, 0), Vector3(1, -9, 1), Vector3(0, -9, 1), Vector3.UP, false)
	var snap: PlaceSnap = _snap(builder, [])

	assert_almost_eq(snap.fall_out_height(5.0), -7.5, NEAR, "-2.5 less 5; the non-solid quad at -9 is no collision")


func test_snapped_placements_follow_the_layouts_placements_in_order_with_their_marks_positions() -> void:
	var layout: PlaceLayout = PlaceLayout.read(MARKS + "/layout.tscn")
	var snapped: Dictionary[StringName, Transform3D] = {&"old_well": Transform3D(Basis.IDENTITY, Vector3(101, 0, 2))}

	var placements: Array[PlacementInfo] = PlaceSnap.placements_of(layout, snapped)

	assert_eq(placements.size(), layout.placements().size(), "one a placement")
	assert_eq(placements[0].id, "fixture_court/shrine/old_well", "the scene's order")
	assert_eq(placements[0].transform.origin, Vector3(101, 0, 2), "the snapped position")
	assert_eq(placements[1].transform, layout.placements()[1].transform, "a mark not snapped keeps its place")


# --- criterion 3: the placement checks ------------------------------------------------------------

func test_25_creature_placements_fail_naming_the_cap_and_the_25th_and_24_pass() -> void:
	var errors: PackedStringArray = PackedStringArray()
	var warnings: PackedStringArray = PackedStringArray()
	PlacePlacementChecks.check(_creatures(25, &"plodder") + _creatures(3, &"shrine"), CREATURES, 24, CELL, errors, warnings)
	var fewer: PackedStringArray = PackedStringArray()
	PlacePlacementChecks.check(_creatures(24, &"plodder") + _creatures(3, &"shrine"), CREATURES, 24, CELL, fewer, warnings)

	assert_eq(errors.size(), 1, "one fault: %s" % [errors])
	assert_true(_holds(errors, ["25 creature placements", "creatures_awake_max 24", "test/plodder/c25"]),
			"names the count, the cap and the placement past it: %s" % [errors])
	assert_eq(fewer, PackedStringArray(), "24 creatures and 3 shrines pass")


func test_a_leash_range_over_one_cell_size_warns_naming_the_placement_and_one_within_does_not() -> void:
	var far: Array[PlacementInfo] = _creatures(1, &"darter")
	far[0].data = {"leash_range": 80.0}
	var near: Array[PlacementInfo] = _creatures(1, &"slinger")
	near[0].id = "test/slinger/near"
	near[0].data = {"leash_range": 64.0}
	var errors: PackedStringArray = PackedStringArray()
	var warnings: PackedStringArray = PackedStringArray()

	PlacePlacementChecks.check(far + near, CREATURES, 24, CELL, errors, warnings)

	assert_eq(errors, PackedStringArray(), "no fault")
	assert_eq(warnings.size(), 1, "one warning: %s" % [warnings])
	assert_true(_holds(warnings, ["test/darter/c01", "leash_range 80", "cell_size 64"]), "named: %s" % [warnings])


# --- criterion 4: the map -------------------------------------------------------------------------

func test_the_map_draws_each_mark_at_its_pixel_in_its_roles_colour() -> void:
	var map: PlaceMapPicture = _map()
	var spots: Array[Vector3] = [Vector3(3, 0, 5), Vector3(20, 0, 30), Vector3(50, 0, 10)]
	var roles: Array[PlaceMark.Role] = [PlaceMark.Role.PLACEMENT, PlaceMark.Role.ANCHOR, PlaceMark.Role.NOTE]
	for i: int in spots.size():
		map.draw_mark(spots[i], roles[i])

	for i: int in spots.size():
		var pixel: Vector2i = map.pixel_of(spots[i])
		assert_eq(map.image.get_pixelv(pixel), PlaceMapPicture.MARK_COLOURS[roles[i]],
				"the %s at %s is drawn at %s" % [roles[i], spots[i], pixel])
	assert_eq(map.pixel_of(Vector3(0, 0, 0)), Vector2i(PlaceMapPicture.MARGIN, PlaceMapPicture.MARGIN), "the area's corner")
	assert_eq(map.pixel_of(Vector3(3, 7, 5)), Vector2i(PlaceMapPicture.MARGIN + 12, PlaceMapPicture.MARGIN + 20),
			"4 px a metre, x right, z down, height ignored")


func test_the_maps_grid_is_lettered_across_and_numbered_down() -> void:
	var map: PlaceMapPicture = _map()
	map.draw_grid()

	assert_eq(map.square_name(Vector3(3, 0, 5)), "A1", "the first square")
	assert_eq(map.square_name(Vector3(20, 0, 30)), "C4", "8 m squares")
	assert_eq(PlaceMapPicture.column_letters(25), "Z", "the 26th column")
	assert_eq(PlaceMapPicture.column_letters(26), "AA", "the 27th column")
	var a: Vector2i = map.label_at(0)
	var ink: Color = PlaceMapPicture.INK
	assert_eq(map.image.get_pixelv(a + Vector2i(1, 0) * PlaceMapPicture.GLYPH_SCALE), ink, "the top of the A is inked")
	assert_ne(map.image.get_pixelv(a), ink, "the A's top corner is not")
	var one: Vector2i = map.row_label_at(0)
	assert_eq(map.image.get_pixelv(one + Vector2i(1, 0) * PlaceMapPicture.GLYPH_SCALE), ink, "the top of the 1 is inked")
	assert_eq(map.image.get_pixelv(map.pixel_of(Vector3(8, 0, 3))), PlaceMapPicture.GRID, "a square's edge at x = 8")


func test_the_route_is_drawn_through_its_points_and_none_writes_no_route() -> void:
	var map: PlaceMapPicture = _map()
	var route: PackedVector3Array = [Vector3(4, 0, 4), Vector3(40, 0, 4), Vector3(40, 0, 40)]
	map.draw_route(route)
	var bare: PlaceMapPicture = _map()
	bare.draw_no_route()

	assert_eq(map.image.get_pixelv(map.pixel_of(Vector3(20, 0, 4))), PlaceMapPicture.ROUTE, "on the first leg")
	assert_eq(map.image.get_pixelv(map.pixel_of(Vector3(40, 0, 20))), PlaceMapPicture.ROUTE, "on the second leg")
	assert_ne(bare.image.get_pixelv(bare.pixel_of(Vector3(20, 0, 4))), PlaceMapPicture.ROUTE, "no route drawn")
	assert_true(_inked(bare.image, bare.no_route_at()), "the words NO ROUTE are written")


func test_the_route_is_read_for_its_place_and_an_absent_file_or_place_gives_none() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var path: String = OUT + "/benchmark_scenes.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"schema": 1, "rows": [
			{"id": "S1", "place": "other", "route": [[0, 0, 0], [1, 0, 1]]},
			{"id": "S2", "place": "court", "route": [[4, 0, 4], [40, 0, 4]]}]}))
	file.close()

	var found: PackedVector3Array = PlaceMapPicture.read_route(path, "court", problems)
	var none: PackedVector3Array = PlaceMapPicture.read_route(path, "elsewhere", problems)
	var absent: PackedVector3Array = PlaceMapPicture.read_route(OUT + "/missing.json", "court", problems)

	assert_eq(problems, PackedStringArray(), "no fault")
	assert_eq(found, PackedVector3Array([Vector3(4, 0, 4), Vector3(40, 0, 4)]), "the court's route")
	assert_eq(none.size(), 0, "no route for a place with no row")
	assert_eq(absent.size(), 0, "no route with no file")


func test_the_map_of_the_same_place_is_the_same_picture_twice() -> void:
	var builder: PlaceBuilder = _floor_builder()
	builder.box(SHADER, Vector3(6, 0, 6), Vector3(10, 2, 10), true, 0.0)
	var first: PlaceMapPicture = _map()
	first.draw_ground(builder.triangles())
	first.draw_grid()
	var second: PlaceMapPicture = _map()
	second.draw_ground(builder.triangles())
	second.draw_grid()

	assert_true(first.image.get_data() == second.image.get_data(), "byte-equal pixels")
	assert_ne(first.image.get_pixelv(first.pixel_of(Vector3(8, 0, 8))), first.image.get_pixelv(first.pixel_of(Vector3(3, 0, 3))),
			"the box's top is shaded apart from the floor")


# --- criteria 1, 2, 3 and 4 through the bake ------------------------------------------------------

func test_the_baked_court_holds_snapped_placements_every_manifest_field_and_a_report_of_marks_ids_notes_cells_and_map() -> void:
	var layout_bytes: PackedByteArray = FileAccess.get_file_as_bytes(MARKS + "/layout.tscn")
	var run: Dictionary = _bake("marks", MARKS)
	assert_eq(run["code"], 0, "the bake:\n" + "\n".join(run["lines"] as Array[String]))
	var manifest: PlaceManifest = _load(_out("marks") + "/manifest.res") as PlaceManifest
	if manifest == null:
		fail("no manifest")
		return

	assert_true(FileAccess.get_file_as_bytes(MARKS + "/layout.tscn") == layout_bytes, "the layout's bytes are unchanged")
	# Every field of ADR-0001's PlaceManifest row.
	assert_true(manifest.engine_version.begins_with("4.7"), "engine_version: %s" % manifest.engine_version)
	assert_eq(manifest.tool_version, PlaceBake.TOOL_VERSION, "tool_version")
	assert_eq(manifest.source_hashes, PackedStringArray([FileAccess.get_sha256(MARKS + "/layout.tscn"),
			FileAccess.get_sha256(COURT + "/place.gd"), FileAccess.get_sha256(MARKS + "/ids.txt")]), "source_hashes in order")
	assert_almost_eq(manifest.sun_direction.length(), 1.0, NEAR, "sun_direction is unit")
	assert_true(manifest.shadow_keep.a > 0.0 and manifest.shade_light.a > 0.0, "the two tones")
	assert_true(manifest.haze != null and manifest.haze.reach > 0.0, "haze figures")
	assert_true(manifest.haze_colour.a > 0.0, "haze_colour")
	assert_eq(manifest.rooms.size(), 2, "rooms")
	assert_eq(manifest.openings.size(), 1, "openings")
	assert_true(manifest.cells.size() >= 2, "cells")
	assert_eq(manifest.nav_classes.size(), 4, "nav_classes")
	assert_almost_eq(manifest.fall_out_height, -5.0, NEAR, "the court's lowest collision vertex, 0, less 5 m")
	assert_eq(manifest.parts.size(), 1, "parts")
	assert_eq(manifest.id_list.size(), 7, "every line of ids.txt")
	assert_true(_entry(manifest.ids_present, "fixture_court/plodder/far_roamer"), "ids_present has the marks' ids")
	assert_true(_entry(manifest.ids_present, "fixture_court/lift/east/cage"), "and the part's")
	assert_eq(manifest.placements.size(), 4, "every placement")
	var well: PlacementInfo = _placement(manifest, "fixture_court/shrine/old_well")
	assert_true(well != null and absf(well.transform.origin.y) < NEAR and well.transform.origin.x == 101.0,
			"the well, left 1.5 m up, is snapped onto the floor: %s" % [well.transform.origin if well != null else null])
	assert_true(well != null and well.data.get("uses") == 3, "its settings kept")
	var arrival: PlacementInfo = _placement(manifest, "fixture_court/arrival/main")
	assert_true(arrival != null and arrival.arrival, "the arrival is marked")

	var lines: Array[String] = run["lines"]
	assert_true(_holds(lines, ["Line: snap:", "'old_well'", "1.50 m"]), "the moved mark")
	assert_true(_holds(lines, ["Line: note 'bird_here'", "Something should fly over the wall here."]), "the note")
	assert_true(_holds(lines, ["Line: id fixture_court/plodder/near_roamer", "plodder"]), "an id")
	assert_true(_holds(lines, ["Line: retired id fixture_court/shrine/old_pump", "shrine"]), "the retired id")
	assert_true(_holds(lines, ["Line: cut at cell borders", "triangles before", "after"]), "triangles before and after the cut")
	assert_true(_holds(lines, ["Line: haze cuts", "vertices added"]), "and the haze cuts")
	assert_true(_holds(lines, ["Line: cell 0_0:", "bytes"]), "a cell's size")
	assert_true(_holds(lines, ["Line: cell 0_0:", "made in", "ms"]), "and its time")
	assert_true(_holds(lines, ["Warning:", "far_roamer", "leash_range 80", "cell_size 64"]), "the long leash warns")
	assert_false(_holds(lines, ["Warning:", "near_roamer"]), "the short one does not")
	assert_true(_holds(lines, ["Warning:", "no benchmark route", "fixture_court"]), "no route: a warning")
	assert_true(_holds(lines, ["Line: map:", "map.png", "8 m squares"]), "the map")
	assert_true(_holds(lines, ["Line: map: mark 'old_well'", "square"]), "each mark's square")

	var image: Image = Image.load_from_file(ProjectSettings.globalize_path(_out("marks") + "/map.png"))
	assert_true(image != null and image.get_width() > 100 and image.get_height() > 100, "map.png is a picture")


func test_25_creature_placements_fail_the_bake_naming_the_cap() -> void:
	var run: Dictionary = _bake("crowd", CROWD)

	assert_ne(run["code"], 0, "the bake fails")
	assert_true(_holds(run["lines"] as Array[String], ["Error:", "25 creature placements", "creatures_awake_max 24",
			"fixture_court/plodder/p25"]), "named:\n" + "\n".join(run["lines"] as Array[String]))


# --- helpers --------------------------------------------------------------------------------------

## A 20 by 20 m floor of grass at y 0, under one open-air room.
func _floor_builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"yard", [AABB(Vector3(-5, -12, -5), Vector3(40, 30, 40))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.ground(&"grass")
	builder.quad(SHADER, Vector3(0, 0, 0), Vector3(20, 0, 0), Vector3(20, 0, 20), Vector3(0, 0, 20), Vector3.UP)
	return builder


func _snap_over_floor(marks: Array[PlaceLayout.MarkRow]) -> PlaceSnap:
	return _snap(_floor_builder(), marks)


## Snaps `marks` against `builder`'s triangles, welded and cut as the bake does, in a scratch space.
func _snap(builder: PlaceBuilder, marks: Array[PlaceLayout.MarkRow]) -> PlaceSnap:
	var mesh: BakeMesh = PlaceWeld.weld(builder.triangles())
	PlaceCellCut.cut(mesh, CELL)
	_world = World3D.new()
	var snap: PlaceSnap = PlaceSnap.new(LIFT, REACH, REPORT_OVER)
	snap.set_collision(mesh, builder.triangles())
	snap.snap(marks, _world.space)
	return snap


func _mark(mark_name: StringName, at: Vector3, snap_on: bool) -> PlaceLayout.MarkRow:
	var row: PlaceLayout.MarkRow = PlaceLayout.MarkRow.new()
	row.name = mark_name
	row.path = String(mark_name)
	row.role = PlaceMark.Role.PLACEMENT
	row.transform = Transform3D(Basis.IDENTITY, at)
	row.snap = snap_on
	return row


func _creatures(count: int, kind: StringName) -> Array[PlacementInfo]:
	var out: Array[PlacementInfo] = []
	for n: int in count:
		var info: PlacementInfo = PlacementInfo.new()
		info.id = "test/%s/c%02d" % [kind, n + 1]
		info.kind = kind
		out.append(info)
	return out


## A map of the area 0 to 64 m in x and z at 4 px a metre, with 8 m squares.
func _map() -> PlaceMapPicture:
	return PlaceMapPicture.new(Rect2(0, 0, 64, 64), 4.0, 8.0, 4096)


func _inked(image: Image, box: Rect2i) -> bool:
	for y: int in range(box.position.y, box.end.y):
		for x: int in range(box.position.x, box.end.x):
			if image.get_pixel(x, y) == PlaceMapPicture.INK:
				return true
	return false


func _holds(lines: Variant, parts: Array) -> bool:
	for line: Variant in lines:
		var all: bool = true
		for part: Variant in parts:
			if not String(line).contains(String(part)):
				all = false
				break
		if all:
			return true
	return false


func _entry(entries: Array[IdEntry], id: String) -> bool:
	for entry: IdEntry in entries:
		if entry.id == id:
			return true
	return false


func _placement(manifest: PlaceManifest, id: String) -> PlacementInfo:
	for info: PlacementInfo in manifest.placements:
		if info.id == id:
			return info
	return null


func _out(name: String) -> String:
	return OUT + "/" + name


## Bakes the court's script on the layout and ids of `sources` to `user://place_manifest_report/<name>`;
## returns `{"code": int, "lines": Array[String]}`.
func _bake(name: String, sources: String) -> Dictionary:
	var args: Array[String] = [LIMIT_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", "fixture_court", "--source-dir", sources, "--script", COURT + "/place.gd", "--out", _out(name)]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	var lines: Array[String] = []
	for chunk: Variant in out:
		for line: String in String(chunk).split("\n"):
			lines.append(line.strip_edges(false, true))
	return {"code": code, "lines": lines}


func _load(path: String) -> Resource:
	if not FileAccess.file_exists(path):
		return null
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)


## Removes the folder at `path` and everything under it, file by file.
func _remove(path: String) -> void:
	var dir: DirAccess = DirAccess.open(path)
	if dir == null:
		return
	for sub: String in dir.get_directories():
		_remove(path + "/" + sub)
	for file_name: String in dir.get_files():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + "/" + file_name))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
