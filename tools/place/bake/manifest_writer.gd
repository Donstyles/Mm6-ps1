## What the bake writes about the place as a whole (ADR-0001 Decision 7 and Key Interfaces; place
## pipeline story 015): the manifest with every field of the `PlaceManifest` row, and the map
## picture with its lines in the report.
##
## **The manifest.** Versions and source hashes; the sun and the two tones; the haze figures and
## colour; rooms with their layers, openings, cells, navigation classes and parts; the id list and
## the ids present; the snapped placements and `fall_out_height` from the `snap` step; the puzzles
## from the `puzzles` step (story 052). The haze
## figures are the place's haze preset's and the haze colour its `near_colour` (story 037); a
## layout with no `haze_preset` keeps the look test's `env_haze` values (`STAND_IN_HAZE_*`) and
## `PLACE_HAZE`.
##
## **The map** (`map.png` beside the manifest): `PlaceMapPicture` of the cells' squares and every
## mark, the solid upward faces, the grid, the place's benchmark route from `BENCHMARK_PATH` (or a
## warning and the words NO ROUTE), and each mark at its snapped place. The report names the map,
## its size and squares, and each mark's square.
##
## Example: `var manifest := PlaceManifestWriter.manifest_of(context)`.
class_name PlaceManifestWriter
extends RefCounted

## The bake tool's version, written into the manifest (`PlaceBake.TOOL_VERSION` reads it from here,
## so this class need not name the bake: story 084).
const TOOL_VERSION: String = "place-bake 1"
## The benchmark scenes, which give each place's route (ADR-0013 Decision 9).
const BENCHMARK_PATH: String = "res://assets/data/benchmark/benchmark_scenes.json"
## The map's file name in the bake's folder.
const MAP_FILE: String = "map.png"
## The look test's `env_haze` figures (period rendering's pictures use the same), standing in for
## story 037's haze presets, but for the curve: 1.35, not the look test's 1.15, so the haze takes at
## most 15 percent under 30 m (art bible Section 2, the Near row; place pipeline story 018: 1.15 took
## 17.6 percent at 30 m).
const STAND_IN_HAZE_REACH: float = 125.0
const STAND_IN_HAZE_CURVE: float = 1.35
const STAND_IN_HAZE_MOST: float = 0.93
const STAND_IN_HAZE_TONE_SPAN: Vector2 = Vector2(20.0, 260.0)
const STAND_IN_HAZE_NEAR: Color = Color(0.69, 0.715, 0.655, 1.0)
const STAND_IN_HAZE_FAR: Color = Color(0.83, 0.845, 0.79, 1.0)
## The place's haze colour until story 037's haze presets give it: a neutral grey
## (`PlaceBakeSteps.PLACE_HAZE` reads it from here, so this class need not name the steps).
const PLACE_HAZE: Color = Color(0.6, 0.62, 0.66, 1.0)


## Returns the manifest of the steps run on `context`: every field the steps have written. The
## cells' and parts' paths are filled when they are written (`PlaceBake.write_outputs`).
static func manifest_of(context: BakeContext) -> PlaceManifest:
	var manifest: PlaceManifest = PlaceManifest.new()
	manifest.engine_version = str(Engine.get_version_info().get("string", ""))
	manifest.tool_version = TOOL_VERSION
	manifest.source_hashes = context.report.source_hashes.duplicate()
	manifest.haze = stand_in_haze()
	manifest.haze_colour = PLACE_HAZE
	if context.haze_preset != null:
		manifest.haze = context.haze_preset.figures.duplicate() as HazeFigures
		manifest.haze_colour = context.haze_preset.figures.near_colour
	var builder: PlaceBuilder = context.value(&"builder")
	if builder != null:
		manifest.rooms = builder.rooms()
		manifest.openings = builder.openings()
		manifest.parts = builder.parts()
		manifest.test_only = builder.is_test_only()
	if context.has_value(&"sun_direction"):
		manifest.sun_direction = context.value(&"sun_direction")
	if context.has_value(&"shadow_keep"):
		manifest.shadow_keep = context.value(&"shadow_keep")
		manifest.shade_light = context.value(&"shade_light")
	if context.has_value(&"id_list"):
		manifest.id_list = context.value(&"id_list")
		manifest.ids_present = context.value(&"ids_present")
	if context.has_value(&"place_cells"):
		manifest.cells = context.value(&"place_cells")
	var nav: PlaceNavBake = context.value(&"nav")
	if nav != null:
		manifest.nav_classes = nav.classes.duplicate()
	if context.has_value(&"placements"):
		var placements: Array[PlacementInfo] = context.value(&"placements")
		manifest.placements = placements.duplicate()
	if context.has_value(&"climbs"):
		var climbs: Array[PlacementInfo] = context.value(&"climbs")
		manifest.placements.append_array(climbs)
	if context.has_value(&"triggers"):
		var triggers: Array[PlacementInfo] = context.value(&"triggers")
		manifest.placements.append_array(triggers)
	if context.has_value(&"puzzles"):
		var puzzles: Array[PuzzleInfo] = context.value(&"puzzles")
		manifest.puzzles = puzzles.duplicate()
	if context.has_value(&"joins"):
		manifest.joins = context.value(&"joins")
	if context.has_value(&"pieces"):
		manifest.pieces = context.value(&"pieces")
		manifest.piece_lookup = context.value(&"piece_lookup")
	if context.has_value(&"route_classes"):
		manifest.route_classes = context.value(&"route_classes")
		manifest.gate_parts = context.value(&"gate_parts")
	if context.has_value(&"seen_bits"):
		manifest.seen_bits = context.value(&"seen_bits")
		manifest.visibility_hash = context.value(&"visibility_hash")
	if context.has_value(&"fall_out_height"):
		manifest.fall_out_height = context.value(&"fall_out_height")
	return manifest


## Returns the stand-in haze figures (the look test's `env_haze`) until story 037.
static func stand_in_haze() -> HazeFigures:
	var haze: HazeFigures = HazeFigures.new()
	haze.reach = STAND_IN_HAZE_REACH
	haze.curve = STAND_IN_HAZE_CURVE
	haze.most = STAND_IN_HAZE_MOST
	haze.tone_span = STAND_IN_HAZE_TONE_SPAN
	haze.near_colour = STAND_IN_HAZE_NEAR
	haze.far_colour = STAND_IN_HAZE_FAR
	return haze


## Returns the report's lines for the ids: one a present id with its kind, in the order found,
## then one a retired id of the list (ADR-0001 Decision 9).
static func id_lines(id_list: Array[IdEntry], ids_present: Array[IdEntry]) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for entry: IdEntry in ids_present:
		out.append("id %s (%s)" % [entry.id, entry.kind])
	for entry: IdEntry in id_list:
		if entry.status == &"retired":
			out.append("retired id %s (%s)" % [entry.id, entry.kind])
	return out


## Returns the report's line for each note of `layout`, in its order: name, place and words, the
## words on one line.
static func note_lines(layout: PlaceLayout) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for note: PlaceNote in layout.notes():
		out.append("note '%s' at %s: %s" % [note.name, PlaceBuilder.point_text(note.transform.origin),
				note.text.strip_edges().replace("\n", " / ")])
	return out


## Draws and saves the map of `context`'s place at `<out_dir>/map.png` (the cells of `manifest`,
## the builder's triangles, every mark at its snapped place, the route), adding its lines and the
## no-route warning to the report; returns one line a fault. Does nothing before the steps ran.
static func write_map(context: BakeContext, manifest: PlaceManifest, out_dir: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var layout: PlaceLayout = context.value(&"layout")
	var builder: PlaceBuilder = context.value(&"builder")
	var knobs: PlaceMarkKnobs = context.value(&"mark_knobs")
	if layout == null or builder == null or knobs == null:
		return out
	var snapped: Dictionary[StringName, Transform3D] = {}
	var snap: PlaceSnap = context.value(&"snap")
	if snap != null:
		snapped = snap.snapped
	var marks: Array[PlaceLayout.MarkRow] = layout.marks()
	var spots: PackedVector3Array = PackedVector3Array()
	for row: PlaceLayout.MarkRow in marks:
		spots.append(snapped.get(row.name, row.transform).origin)
	var problems: PackedStringArray = PackedStringArray()
	var route: PackedVector3Array = PlaceMapPicture.read_route(BENCHMARK_PATH, context.place_name, problems)
	for line: String in problems:
		context.report.warn(line)
	var squares: Array[Rect2] = []
	for cell: PlaceCell in manifest.cells:
		squares.append(cell.square)
	var map: PlaceMapPicture = PlaceMapPicture.new(PlaceMapPicture.area_of(squares, spots + route),
			knobs.map_pixels_per_metre, knobs.map_square, knobs.map_pixels_max)
	map.draw_ground(builder.triangles())
	map.draw_grid()
	if route.is_empty():
		map.draw_no_route()
		context.report.warn("map: no benchmark route for '%s' in %s (ADR-0013); NO ROUTE is written on the map"
				% [context.place_name, BENCHMARK_PATH])
	else:
		map.draw_route(route)
	for i: int in marks.size():
		map.draw_mark(spots[i], marks[i].role)
	var path: String = out_dir + "/" + MAP_FILE
	var saved: Error = map.save_png(path)
	if saved != OK:
		out.append("cannot write %s: %s" % [path, error_string(saved)])
		return out
	context.report.note("map: %s, %d by %d px, %s m squares, %s px a metre, A1 from (%s, %s); columns A to %s, rows 1 to %d; %s"
			% [path, map.image.get_width(), map.image.get_height(), _num(map.square), _num(map.pixels_per_metre),
			_num(map.area.position.x), _num(map.area.position.y), PlaceMapPicture.column_letters(map.columns - 1),
			map.rows, "route drawn" if not route.is_empty() else "no route"])
	var roles: Array[String] = ["anchor", "placement", "note"]
	for i: int in marks.size():
		context.report.note("map: mark '%s' (%s) at square %s, %s" % [marks[i].name, roles[marks[i].role],
				map.square_name(spots[i]), PlaceBuilder.point_text(spots[i])])
	return out


static func _num(value: float) -> String:
	return str(int(value)) if value == floorf(value) else str(value)
