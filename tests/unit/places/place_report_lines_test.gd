## Place pipeline story 081: two report lines, observations for the level designer, warnings and
## never failures.
##
## - **Route reach and job frames** (ADR-0020 amendment 2026-12-14 (b); creature-behaviour story 106
##   ruling 3): for each size class, the most pieces any one piece reaches within `route_reach_max`
##   over the class's route graph (the activity job's own search, `ActivitySearch`, every gate open),
##   the piece that reaches them, and the frames a job from it takes at `activity_settle_max`; a
##   warning past `activity_job_frames_warn`, naming the place, the class, the piece and the frames.
## - **The floor under cover** (ADR-0001 amendment 2026-12-14 (d); ADR-0002 amendment 2026-12-14
##   (fourth)): per room, over walkable ground with `s` 0, the darkest display value a full shade
##   patch can draw, `to_display(to_light(min(light x tile_mean, 1)) x shadow_keep)` per corner and
##   channel; a warning under the never-black floor of 20 in 255, naming the room and the value.
##
## Everything is in memory: route graphs and lit meshes are built by hand. The bake process's own
## report (gate court) is in the story's builder notes.
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
## The figures as the game's file and the bake's file hold them (boundary values of the story).
const REACH: float = 150.0
const SETTLE: int = 32
const FRAMES_WARN: int = 6
const FLOOR: float = 20.0
## A chain of pieces 20 m apart: a piece reaches 7 either side within 150 m.
const LINK: float = 20.0
const CHAIN: int = 20
## The covered floor's light (the sky part, s 0) and the place's shadow tone.
const DIM: Color = Color(0.30, 0.32, 0.36, 1.0)
const DARK: Color = Color(0.08, 0.09, 0.10, 1.0)
const KEEP: Color = Color(0.26, 0.31, 0.43, 1.0)
## A tile's mean, a display value, and a tile's path (none is read from disk here).
const TILE_MEAN: Color = Color(0.5, 0.6, 0.7, 1.0)
const TILE: String = "res://tests/fixtures/no_such_tile.png"
const SLACK: float = 1e-4


# --- the knobs ----------------------------------------------------------------------------------

func test_the_knobs_take_route_reach_and_settle_from_the_games_file_and_the_warn_from_the_bakes() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceReportKnobs = PlaceReportKnobs.from_rows(_report_row(), _activity_row(), problems)

	assert_eq(problems, PackedStringArray(), "no fault")
	assert_eq(knobs.route_reach_max, REACH, "route_reach_max from the game's row")
	assert_eq(knobs.activity_settle_max, SETTLE, "activity_settle_max from the game's row")
	assert_eq(knobs.activity_job_frames_warn, FRAMES_WARN, "the warn from the bake's row")
	assert_eq(knobs.never_black_floor, FLOOR, "the floor from the bake's row")
	assert_eq(PlaceReportKnobs.ACTIVITY_FILE, "res://assets/data/creatures/creatures_activity_knobs.json",
			"the game's own file, never a copy")
	assert_true(PlaceReportKnobs.FILE.begins_with("res://tools/place/data/"), "the warn is bake-only data (EPIC ruling 21)")


func test_a_settle_of_0_or_a_missing_warn_is_refused_by_name() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var activity: Dictionary = _activity_row()
	activity["activity_settle_max"] = 0
	var report_row: Dictionary = _report_row()
	report_row.erase("activity_job_frames_warn")

	var knobs: PlaceReportKnobs = PlaceReportKnobs.from_rows(report_row, activity, problems)

	assert_null(knobs, "refused")
	assert_true("\n".join(problems).contains("activity_settle_max"), "naming the settle: %s" % problems)
	assert_true("\n".join(problems).contains("activity_job_frames_warn"), "naming the warn: %s" % problems)


func test_the_shipped_files_hold_150_m_32_pieces_6_frames_and_20_in_255() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceReportKnobs = PlaceReportKnobs.read_files(PlaceReportKnobs.FILE, PlaceReportKnobs.ACTIVITY_FILE, problems)

	assert_eq(problems, PackedStringArray(), "the shipped files read")
	assert_eq(knobs.route_reach_max, REACH, "150 m")
	assert_eq(knobs.activity_job_frames_warn, FRAMES_WARN, "6 frames, 0.1 s at 60")
	assert_eq(knobs.never_black_floor, FLOOR, "the art bible's 20 in 255")
	assert_ge(knobs.activity_settle_max, 1, "a whole number above 0")


# --- route reach and job frames -------------------------------------------------------------------

func test_a_chain_20_m_apart_reaches_15_pieces_from_piece_7_and_a_job_takes_ceil_15_over_settle() -> void:
	var graph: Dictionary = _chain(CHAIN, LINK, true)
	var knobs: PlaceReportKnobs = _knobs(4, FRAMES_WARN)

	var reach: PlaceRouteReach = PlaceRouteReach.measure("chain", ["small"], CHAIN, [graph["offsets"]],
			[graph["targets"]], [graph["costs"]], knobs)

	assert_eq(reach.most[0], 15, "7 either side within 150 m, and itself")
	assert_eq(reach.piece[0], 7, "the first piece that reaches the most")
	assert_eq(reach.frames[0], 4, "ceil(15 / 4)")
	assert_true(_has(reach.lines, ["class small", "piece 7", "15 pieces", "150", "4 frames", "activity_settle_max 4"]),
			"the class's line: %s" % reach.lines)
	assert_eq(reach.warnings, PackedStringArray(), "4 frames is not past 6")


func test_a_job_past_6_frames_is_warned_naming_place_class_piece_and_frames_and_the_bake_stays_ok() -> void:
	# A fixture reaching more than 6 x activity_settle_max pieces: 15 pieces at 2 a frame is 8 frames.
	var graph: Dictionary = _chain(CHAIN, LINK, true)
	var knobs: PlaceReportKnobs = _knobs(2, FRAMES_WARN)
	var report: BakeReport = BakeReport.new()

	var reach: PlaceRouteReach = PlaceRouteReach.measure("wide_hall", ["large"], CHAIN, [graph["offsets"]],
			[graph["targets"]], [graph["costs"]], knobs)
	reach.report_into(report)

	assert_eq(reach.frames[0], 8, "ceil(15 / 2)")
	assert_eq(report.warnings.size(), 1, "one warning: %s" % report.warnings)
	assert_true(_has(report.warnings, ["wide_hall", "class large", "piece 7", "8 frames", "activity_job_frames_warn 6"]),
			"naming the place, the class, the piece and the frames: %s" % report.warnings)
	assert_false(report.failed(), "a warning, never a failure")
	assert_true(report.text().ends_with("Result: OK"), "the bake's result is still OK")


func test_exactly_6_frames_is_not_warned() -> void:
	# 12 pieces at 2 a frame: 6 frames, not past 6. A chain of 12 pieces 10 m apart reaches all 12.
	var graph: Dictionary = _chain(12, 10.0, true)

	var reach: PlaceRouteReach = PlaceRouteReach.measure("hall", ["small"], 12, [graph["offsets"]],
			[graph["targets"]], [graph["costs"]], _knobs(2, FRAMES_WARN))

	assert_eq(reach.most[0], 12, "every piece")
	assert_eq(reach.frames[0], 6, "6 frames")
	assert_eq(reach.warnings, PackedStringArray(), "6 is not past 6")


func test_the_search_runs_creature_to_party_so_a_one_way_route_counts_at_its_end() -> void:
	# Edges 0 -> 1 -> 2 only: a creature at 0 or 1 can walk to 2, so a job from piece 2 settles all 3.
	var offsets: PackedInt32Array = PackedInt32Array([0, 1, 2, 2])
	var targets: PackedInt32Array = PackedInt32Array([1, 2])
	var costs: PackedFloat32Array = PackedFloat32Array([LINK, LINK])

	var reach: PlaceRouteReach = PlaceRouteReach.measure("ramp", ["small"], 3, [offsets], [targets], [costs],
			_knobs(SETTLE, FRAMES_WARN))

	assert_eq(reach.most[0], 3, "all three reach piece 2")
	assert_eq(reach.piece[0], 2, "the job from the party's piece 2")


func test_a_class_with_no_edges_reaches_its_own_piece_only_and_a_job_takes_1_frame() -> void:
	var offsets: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])

	var reach: PlaceRouteReach = PlaceRouteReach.measure("rooms", ["huge"], 3, [offsets], [PackedInt32Array()],
			[PackedFloat32Array()], _knobs(SETTLE, FRAMES_WARN))

	assert_eq(reach.most[0], 1, "its own piece")
	assert_eq(reach.piece[0], 0, "the first piece")
	assert_eq(reach.frames[0], 1, "one frame")


func test_a_place_with_one_piece_reaches_1_in_1_frame() -> void:
	var reach: PlaceRouteReach = PlaceRouteReach.measure("hut", ["small"], 1, [PackedInt32Array([0, 0])],
			[PackedInt32Array()], [PackedFloat32Array()], _knobs(SETTLE, FRAMES_WARN))

	assert_eq(reach.most[0], 1, "one piece")
	assert_eq(reach.frames[0], 1, "one frame")


func test_a_place_with_no_pieces_says_so_and_warns_nothing() -> void:
	var reach: PlaceRouteReach = PlaceRouteReach.measure("void", ["small"], 0, [PackedInt32Array([0])],
			[PackedInt32Array()], [PackedFloat32Array()], _knobs(SETTLE, FRAMES_WARN))

	assert_true(_has(reach.lines, ["no pieces"]), "said: %s" % reach.lines)
	assert_eq(reach.warnings, PackedStringArray(), "nothing warned")


func test_a_piece_past_route_reach_max_is_not_reached() -> void:
	# Two pieces 151 m apart: neither reaches the other.
	var graph: Dictionary = _chain(2, REACH + 1.0, true)

	var reach: PlaceRouteReach = PlaceRouteReach.measure("far", ["small"], 2, [graph["offsets"]], [graph["targets"]],
			[graph["costs"]], _knobs(SETTLE, FRAMES_WARN))

	assert_eq(reach.most[0], 1, "only itself")


func test_the_all_class_line_gives_the_worst_pieces_sum_and_is_not_warned() -> void:
	# Class 0: the chain (15 at most); class 1: no edges (1 each). The worst piece's sum is 16, at
	# 2 a frame 8 frames, past 6; only class 0's own 8 frames are warned.
	var graph: Dictionary = _chain(CHAIN, LINK, true)
	var none: PackedInt32Array = PackedInt32Array()
	none.resize(CHAIN + 1)
	none.fill(0)

	var reach: PlaceRouteReach = PlaceRouteReach.measure("court", ["small", "huge"], CHAIN,
			[graph["offsets"], none], [graph["targets"], PackedInt32Array()],
			[graph["costs"], PackedFloat32Array()], _knobs(2, FRAMES_WARN))

	assert_eq(reach.all_most, 16, "15 + 1")
	assert_eq(reach.all_piece, 7, "the first piece with the most")
	assert_eq(reach.all_frames, 8, "ceil(16 / 2)")
	assert_true(_has(reach.lines, ["every class", "piece 7", "16 pieces", "8 frames"]), "the line: %s" % reach.lines)
	assert_eq(reach.warnings.size(), 1, "class small only: %s" % reach.warnings)
	assert_true(reach.warnings[0].contains("class small"), "the per-class figure is warned: %s" % reach.warnings)


func test_no_route_graph_says_so_naming_the_figures() -> void:
	var report: BakeReport = BakeReport.new()

	PlaceRouteReach.report_none(report, _knobs(SETTLE, FRAMES_WARN))

	assert_true(_has(report.lines, ["route reach", "no route graph"]), "said: %s" % report.lines)
	assert_eq(report.warnings, PackedStringArray(), "nothing warned")
	assert_false(report.failed(), "never a failure")


# --- the floor under cover ----------------------------------------------------------------------

func test_a_corners_display_is_its_light_times_shadow_keep_in_light_space() -> void:
	var display: Color = PlaceFloorUnderCover.corner_display(DIM, KEEP, Color(1, 1, 1, 1))

	for c: int in 3:
		var expected: float = PlaceSunKeep.to_display(PlaceSunKeep.to_light(DIM[c]) * KEEP[c])
		assert_almost_eq(display[c], expected, SLACK, "channel %d" % c)


func test_a_tiled_corner_takes_the_tiles_mean_under_its_light_as_the_shader_draws_it() -> void:
	var display: Color = PlaceFloorUnderCover.corner_display(DIM, KEEP, TILE_MEAN)

	for c: int in 3:
		var expected: float = PlaceSunKeep.to_display(PlaceSunKeep.to_light(minf(DIM[c] * TILE_MEAN[c], 1.0)) * KEEP[c])
		assert_almost_eq(display[c], expected, SLACK, "channel %d" % c)
	assert_true(display.r < PlaceFloorUnderCover.corner_display(DIM, KEEP, Color(1, 1, 1, 1)).r, "darker than untiled")


func test_to_display_undoes_to_light() -> void:
	for value: float in [0.0, 0.002, 0.04, 0.2, 0.5, 1.0]:
		assert_almost_eq(PlaceSunKeep.to_display(PlaceSunKeep.to_light(value)), value, SLACK, "at %s" % value)


func test_a_dark_covered_floor_is_warned_naming_the_room_and_value_and_the_bake_stays_ok() -> void:
	var lit: Dictionary = _floors([[1, DARK, 0.0, ""]])
	var report: BakeReport = BakeReport.new()

	var floor_line: PlaceFloorUnderCover = PlaceFloorUnderCover.measure(lit["mesh"], lit["triangles"], lit["rooms"],
			KEEP, {} as Dictionary[String, Color], FLOOR)
	floor_line.report_into(report)

	var value: float = _darkest(DARK, KEEP, Color(1, 1, 1, 1))
	assert_true(value < FLOOR, "the fixture is dark: %.1f" % value)
	assert_eq(report.warnings.size(), 1, "one warning: %s" % report.warnings)
	assert_true(_has(report.warnings, ["room passage", "%.1f in 255" % value, "20"]),
			"naming the room and the value: %s" % report.warnings)
	assert_false(report.failed(), "a warning, never a failure")
	assert_true(report.text().ends_with("Result: OK"), "the bake's result is still OK")


func test_each_room_gives_its_darkest_corner_its_lowest_channel_and_its_name() -> void:
	# Room 1 (passage): a dim floor; room 2 (cellar): a dark one and a dim one.
	var lit: Dictionary = _floors([[1, DIM, 0.0, ""], [2, DIM, 0.0, ""], [2, DARK, 0.0, ""]])

	var floor_line: PlaceFloorUnderCover = PlaceFloorUnderCover.measure(lit["mesh"], lit["triangles"], lit["rooms"],
			KEEP, {} as Dictionary[String, Color], FLOOR)

	assert_eq(floor_line.rooms_seen, PackedInt32Array([1, 2]), "both covered rooms, in room order")
	assert_almost_eq(floor_line.darkest[0], _darkest(DIM, KEEP, Color(1, 1, 1, 1)), 0.05, "the passage's")
	assert_almost_eq(floor_line.darkest[1], _darkest(DARK, KEEP, Color(1, 1, 1, 1)), 0.05, "the cellar's darker corner")
	assert_eq(floor_line.channel[0], "red", "red is the lowest of DIM x KEEP")
	assert_true(_has(floor_line.lines, ["room passage", "%.1f in 255" % floor_line.darkest[0], "red"]),
			"the passage's line: %s" % floor_line.lines)
	assert_true(_has(floor_line.lines, ["room cellar"]), "the cellar's line: %s" % floor_line.lines)


func test_a_tiled_covered_floor_takes_its_tiles_mean_and_an_untiled_one_takes_1() -> void:
	var lit: Dictionary = _floors([[1, DIM, 0.0, TILE], [2, DIM, 0.0, ""]])
	var means: Dictionary[String, Color] = {TILE: TILE_MEAN}

	var floor_line: PlaceFloorUnderCover = PlaceFloorUnderCover.measure(lit["mesh"], lit["triangles"], lit["rooms"],
			KEEP, means, FLOOR)

	assert_almost_eq(floor_line.darkest[0], _darkest(DIM, KEEP, TILE_MEAN), 0.05, "the tiled floor")
	assert_almost_eq(floor_line.darkest[1], _darkest(DIM, KEEP, Color(1, 1, 1, 1)), 0.05, "the untiled floor")


func test_open_ground_in_sun_only_warns_nothing_and_says_there_is_no_covered_floor() -> void:
	var lit: Dictionary = _floors([[0, DARK, 1.0, ""]])

	var floor_line: PlaceFloorUnderCover = PlaceFloorUnderCover.measure(lit["mesh"], lit["triangles"], lit["rooms"],
			KEEP, {} as Dictionary[String, Color], FLOOR)

	assert_eq(floor_line.warnings, PackedStringArray(), "no line warned")
	assert_eq(floor_line.rooms_seen.size(), 0, "no covered floor")
	assert_true(_has(floor_line.lines, ["no walkable ground with s 0"]), "said: %s" % floor_line.lines)


func test_a_wall_with_s_0_is_not_walkable_ground() -> void:
	var lit: Dictionary = _floors([[1, DARK, 0.0, ""]], true)

	var floor_line: PlaceFloorUnderCover = PlaceFloorUnderCover.measure(lit["mesh"], lit["triangles"], lit["rooms"],
			KEEP, {} as Dictionary[String, Color], FLOOR)

	assert_eq(floor_line.rooms_seen.size(), 0, "a wall is not counted")
	assert_eq(floor_line.warnings, PackedStringArray(), "nothing warned")


func test_with_no_open_ground_in_sun_the_floor_takes_shadow_keep_default() -> void:
	# The tones step's default (story 008 ruling 1) reaches the floor line: a covered floor only.
	var lit: Dictionary = _floors([[1, DIM, 0.0, ""]])
	var light_knobs: PlaceLightKnobs = PlaceLightKnobs.new()
	light_knobs.shadow_keep_default = 0.32
	light_knobs.shade_light_default = 0.3
	var tones: PlaceShadowTones = PlaceShadowTones.derive(lit["mesh"], lit["triangles"], lit["rooms"], light_knobs)

	var floor_line: PlaceFloorUnderCover = PlaceFloorUnderCover.measure(lit["mesh"], lit["triangles"], lit["rooms"],
			tones.shadow_keep, {} as Dictionary[String, Color], FLOOR)

	var grey: Color = Color(0.32, 0.32, 0.32, 1.0)
	assert_almost_eq(floor_line.darkest[0], _darkest(DIM, grey, Color(1, 1, 1, 1)), 0.05, "shadow_keep_default")
	assert_true(_has(floor_line.lines, ["shadow_keep (0.3200, 0.3200, 0.3200)"]), "the tone used is named: %s" % floor_line.lines)


func test_a_tiles_mean_is_the_mean_of_its_pixels_display_values() -> void:
	var image: Image = Image.create_empty(2, 2, false, Image.FORMAT_RGBA8)
	image.set_pixel(0, 0, Color8(0, 51, 255, 255))
	image.set_pixel(1, 0, Color8(255, 51, 255, 255))
	image.set_pixel(0, 1, Color8(0, 153, 0, 255))
	image.set_pixel(1, 1, Color8(255, 153, 0, 255))

	var mean: Color = PlaceFloorUnderCover.tile_mean_of(image)

	assert_almost_eq(mean.r, 0.5, SLACK, "red")
	assert_almost_eq(mean.g, 0.4, SLACK, "green")
	assert_almost_eq(mean.b, 0.5, SLACK, "blue")


# --- helpers ------------------------------------------------------------------------------------

func _report_row() -> Dictionary:
	return {"activity_job_frames_warn": FRAMES_WARN, "never_black_floor": FLOOR}


func _activity_row() -> Dictionary:
	return {"activity_interval": 0.25, "route_reach_max": REACH, "activity_settle_max": SETTLE}


func _knobs(settle: int, warn: int) -> PlaceReportKnobs:
	var report_row: Dictionary = _report_row()
	report_row["activity_job_frames_warn"] = warn
	var activity: Dictionary = _activity_row()
	activity["activity_settle_max"] = settle
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceReportKnobs = PlaceReportKnobs.from_rows(report_row, activity, problems)
	assert_eq(problems, PackedStringArray(), "fixture knobs")
	return knobs


# A chain of `count` pieces `link` metres apart as a CSR graph (edges leaving each piece), both ways
# when `both`: {"offsets", "targets", "costs"}.
func _chain(count: int, link: float, both: bool) -> Dictionary:
	var offsets: PackedInt32Array = PackedInt32Array([0])
	var targets: PackedInt32Array = PackedInt32Array()
	var costs: PackedFloat32Array = PackedFloat32Array()
	for piece: int in count:
		if both and piece > 0:
			targets.append(piece - 1)
			costs.append(link)
		if piece + 1 < count:
			targets.append(piece + 1)
			costs.append(link)
		offsets.append(targets.size())
	return {"offsets": offsets, "targets": targets, "costs": costs}


# A lit mesh of one 1 m floor triangle a spec `[room, light, s, tile]` (a wall facing +x when
# `walls`), with rooms 0 (open air), 1 (passage) and 2 (cellar); every corner's light is the sky
# part, with a sun part of 0.5 so `s` matters. {"mesh", "triangles", "rooms"}.
func _floors(specs: Array, walls: bool = false) -> Dictionary:
	var rooms: Array[RoomInfo] = []
	for spec: Array in [[&"outside", true], [&"passage", false], [&"cellar", false]]:
		var room: RoomInfo = RoomInfo.new()
		room.name = spec[0]
		room.open_air = spec[1]
		rooms.append(room)
	var triangles: Array[BuilderTriangle] = []
	var mesh: BakeMesh = BakeMesh.new()
	for i: int in specs.size():
		var spec: Array = specs[i]
		var tri: BuilderTriangle = BuilderTriangle.new()
		var at: Vector3 = Vector3(3.0 * i, 0, 0)
		tri.a = at
		if walls:
			tri.b = at + Vector3(0, 1, 0)
			tri.c = at + Vector3(0, 0, 1)
		else:
			tri.b = at + Vector3(1, 0, 0)
			tri.c = at + Vector3(0, 0, 1)
		tri.room = spec[0]
		tri.shader = SHADER
		tri.ground_kind = &"stone"
		tri.tile = spec[3]
		triangles.append(tri)
		for corner: Vector3 in [tri.a, tri.b, tri.c]:
			mesh.positions.append(corner)
			mesh.corners.append(mesh.positions.size() - 1)
			mesh.corner_share.append(spec[2])
			mesh.corner_sky.append(spec[1])
			mesh.corner_sun.append(Color(0.5, 0.5, 0.5, 1.0))
		mesh.sources.append(i)
	return {"mesh": mesh, "triangles": triangles, "rooms": rooms}


# The darkest channel, in 255 steps, of a covered corner of light `light`.
func _darkest(light: Color, keep: Color, tile: Color) -> float:
	var out: float = 255.0
	for c: int in 3:
		var value: float = PlaceSunKeep.to_display(PlaceSunKeep.to_light(minf(light[c] * tile[c], 1.0)) * keep[c])
		out = minf(out, value * 255.0)
	return out


# True when one of `lines` holds every one of `parts`.
func _has(lines: PackedStringArray, parts: Array) -> bool:
	for line: String in lines:
		var all: bool = true
		for part: Variant in parts:
			all = all and line.contains(str(part))
		if all:
			return true
	return false


func test_a_buried_corner_never_seen_is_left_out_and_counted() -> void:
	# The light's fill never reached it (`NEVER_FILLED`): it keeps black light and is never drawn.
	var lit: Dictionary = _floors([[1, DIM, 0.0, ""], [1, Color(0, 0, 0, 1), 0.0, ""]])
	var unseen: PackedByteArray = PackedByteArray([0, 0, 0, 1, 1, 1])

	var floor_line: PlaceFloorUnderCover = PlaceFloorUnderCover.measure(lit["mesh"], lit["triangles"], lit["rooms"],
			KEEP, {} as Dictionary[String, Color], FLOOR, unseen)

	assert_eq(floor_line.unseen_left_out, 3, "three corners left out")
	assert_almost_eq(floor_line.darkest[0], _darkest(DIM, KEEP, Color(1, 1, 1, 1)), 0.05, "the seen floor's figure")
	assert_eq(floor_line.warnings, PackedStringArray(), "nothing warned")
	assert_true(_has(floor_line.lines, ["left out as never seen: 3 buried corners"]), "said: %s" % floor_line.lines)


func test_a_corner_with_no_light_at_all_is_left_out_and_a_room_with_only_such_corners_is_warned() -> void:
	# Ground run in under paving takes no light at all: never seen. A room whose every covered corner
	# is so (a sealed room) would draw black, and is warned.
	var lit: Dictionary = _floors([[1, DIM, 0.0, ""], [1, Color(0, 0, 0, 1), 0.0, ""], [2, Color(0, 0, 0, 1), 0.0, ""]])
	var mesh: BakeMesh = lit["mesh"]

	var floor_line: PlaceFloorUnderCover = PlaceFloorUnderCover.measure(mesh, lit["triangles"], lit["rooms"],
			KEEP, {} as Dictionary[String, Color], FLOOR)

	assert_eq(floor_line.unlit_left_out, 6, "six unlit corners left out")
	assert_eq(floor_line.rooms_seen, PackedInt32Array([1]), "the passage is measured on its lit floor")
	assert_almost_eq(floor_line.darkest[0], _darkest(DIM, KEEP, Color(1, 1, 1, 1)), 0.05, "the lit floor's figure")
	assert_eq(floor_line.warnings.size(), 1, "the cellar only: %s" % floor_line.warnings)
	assert_true(_has(floor_line.warnings, ["room cellar", "no light at all"]), "named: %s" % floor_line.warnings)
