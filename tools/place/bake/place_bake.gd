## The bake of one place (ADR-0001 Decisions 6 and 7): its steps in Decision 6's order, the check
## that no step reads what a later one writes, the run that stops at the first step that fails,
## and what the bake writes. `tools/bake_place.gd` is the process that runs it.
##
## **The order.** `ORDER` is Decision 6's numbered steps with the bake's checks between them:
## build (1), the plants' card budgets (story 031, `PlacePlantStep`), the walked surface's fit (`proxy_fit`, Amendment 2026-12-14 (e) 3), the id check (Decision 9), weld (2), the open-edge check (story 087 ruling 38), cut (3), the room check (Decision 12), light
## and `s` (4), the cavity term (story 049), the walkable `s` split (5), collision with its probes and the outer bound (made
## from the builder triangles of step 5, Decision 14; story 012), navigation per size class with the
## rule-25 report and the arrival check (Decision 15; story 013b), each part's shape from the same
## triangles (Decision 8; story 014), the marks set on the ground and the placement checks
## (Decisions 3 and 7; story 015), the overdraw estimate (story 031, `PlaceOverdrawStep`), the trigger checks (story 051, `PlaceTriggerStep`), the puzzle checks (story 052, `PlacePuzzleStep`), the world's measure (Movement rule 25 and AC-27; party movement
## story 016, `PlaceWorldMeasureCheck`), the route graph of the layers and joins (`routes`, story
## 020), the haze cuts (6), the other `s` splits (7) with the check that no seen triangle keeps a buried corner's own light, the two
## shadow tones, the haze colour (8), the cells (9), the pieces (ADR-0020 Decision 1; story 068), the route graph per size class (`route_classes`, Decision 6; story 069), the puzzle search over the party's graph (`puzzle_solve`, story 053, `PlacePuzzleSolveStep`), the report's route reach and job frames over it (story 081), the visibility table (Decision 2; story 021) and each part's scene (story 014). `steps()`
## lists the steps built so far.
##
## Example: `if PlaceBake.check_order(PlaceBake.steps()).is_empty(): PlaceBake.run(context, steps)`.
class_name PlaceBake
extends RefCounted

## The bake tool's version, written into the manifest. Held by `PlaceManifestWriter`, which writes
## it, so the writer need not name this class (story 084: no class-name loop).
const TOOL_VERSION: String = PlaceManifestWriter.TOOL_VERSION
## Every step name, in the order the bake runs them.
const ORDER: Array[StringName] = [&"build", &"plants", &"proxy_fit", &"ids", &"weld", &"open_edges", &"cut", &"rooms", &"light", &"cavity",
		&"sun_split_walkable", &"collision", &"nav", &"zones", &"part_shapes", &"snap", &"placement_checks", &"overdraw", &"triggers", &"puzzles", &"world_measure", &"routes", &"haze_cuts", &"sun_split_other", &"shadow_tones",
		&"haze_colour", &"cells", &"pieces", &"route_classes", &"puzzle_solve", &"route_reach", &"visibility", &"parts"]
## Where a place's sources live by default; `%s` is the place's name.
const LAYOUT_PATH: String = "res://assets/places/%s/layout.tscn"
const IDS_PATH: String = "res://assets/places/%s/ids.txt"
const SCRIPT_PATH: String = "res://tools/places/%s/place.gd"
## Where a place's bake is written by default.
const OUT_PATH: String = "res://assets/baked/%s"
## The ground kinds, world-queries story 013's file (ADR-0010 Decision 7). Held by
## `PlaceBakeSteps`, whose steps read it, so the steps need not name this class (story 084).
const GROUND_KINDS_PATH: String = PlaceBakeSteps.GROUND_KINDS_PATH
## The render data, which holds `room_light_reach_max` and `room_overlap_warn` (ADR-0002).
const RENDER_KNOBS_PATH: String = "res://assets/data/render/render_knobs.json"


## Returns the steps built so far, in `ORDER`.
static func steps() -> Array[BakeStep]:
	return [PlaceBakeSteps.StepBuild.new(), PlacePlantStep.new(), PlaceBakeSteps.StepProxyFit.new(), PlaceBakeSteps.StepIds.new(), PlaceBakeSteps.StepWeld.new(),
			PlaceBakeSteps.StepOpenEdges.new(), PlaceBakeSteps.StepCut.new(), PlaceBakeSteps.StepRooms.new(), PlaceBakeSteps.StepLight.new(),
			PlaceBakeSteps.StepCavity.new(), PlaceBakeSteps.StepSunSplitWalkable.new(), PlaceBakeSteps.StepCollision.new(), PlaceBakeSteps.StepNav.new(), PlaceBakeSteps.StepZones.new(),
			PlaceBakeSteps.StepPartShapes.new(), PlaceBakeSteps.StepSnap.new(), PlaceBakeSteps.StepPlacementChecks.new(), PlaceOverdrawStep.new(), PlaceTriggerStep.new(),
			PlacePuzzleStep.new(), PlaceWorldMeasureStep.new(), PlaceBakeSteps.StepRoutes.new(), PlaceBakeSteps.StepHazeCuts.new(),
			PlaceBakeSteps.StepSunSplitOther.new(), PlaceBakeSteps.StepShadowTones.new(),
			PlaceBakeSteps.StepHazeColour.new(), PlaceBakeSteps.StepCells.new(), PlaceBakeSteps.StepPieces.new(),
			PlaceBakeSteps.StepRouteClasses.new(), PlacePuzzleSolveStep.new(), PlaceBakeSteps.StepRouteReach.new(), PlaceBakeSteps.StepVisibility.new(), PlaceBakeSteps.StepParts.new()] as Array[BakeStep]


## Returns one line for each fault of the list `steps`: a name not in `ORDER`, a step out of
## `ORDER`, and a step reading a key no earlier step writes, naming the step and the key.
static func check_order(steps: Array[BakeStep]) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var written: Dictionary[StringName, bool] = {}
	var last: int = -1
	for step: BakeStep in steps:
		var at: int = ORDER.find(step.step_name())
		if at < 0:
			out.append("step '%s' is not in Decision 6's order" % step.step_name())
		elif at <= last:
			out.append("step '%s' comes after '%s' in Decision 6's order" % [step.step_name(), ORDER[last]])
		last = maxi(last, at)
		for key: StringName in step.inputs():
			if not written.has(key):
				out.append("step '%s' reads '%s', which no earlier step writes" % [step.step_name(), key])
		for key: StringName in step.outputs():
			written[key] = true
	return out


## Runs `steps` in turn on `context`, timing each into the report, and stops after the first step
## that fails the bake.
static func run(context: BakeContext, steps: Array[BakeStep]) -> void:
	for line: String in check_order(steps):
		context.report.fail(line)
	if context.report.failed():
		return
	for step: BakeStep in steps:
		var start: int = Time.get_ticks_usec()
		context.begin(step)
		step.run(context)
		context.report.add_step(step.step_name(), Time.get_ticks_usec() - start)
		if context.report.failed():
			return
	if context.bake_knobs != null:
		context.report.watch_budget(context.bake_knobs.cold_bake_budget_seconds, context.bake_knobs.cold_bake_warn_percent)


## Reads the ground kinds' ids from `path` (`{"schema": 1, "rows": [{"id": ...}, ...]}`). A
## missing file names world-queries story 013, which writes it; any fault is a line in `problems`.
static func read_ground_kinds(path: String, problems: PackedStringArray) -> Array[StringName]:
	var out: Array[StringName] = []
	if not FileAccess.file_exists(path):
		problems.append("ground kinds: no file at %s; world_ground_kinds.json is written by world-queries story 013 (production/epics/world-queries-and-navigation/story-013-ground-kinds-and-the-fall-out-height.md)" % path)
		return out
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("ground kinds: %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return out
	var rows: Variant = (json.data as Dictionary).get("rows") if json.data is Dictionary else null
	if not rows is Array:
		problems.append("ground kinds: %s has no 'rows' list" % path)
		return out
	for row: Variant in rows:
		if not row is Dictionary or typeof((row as Dictionary).get("id")) != TYPE_STRING:
			problems.append("ground kinds: %s has a row with no string 'id'" % path)
			continue
		out.append(StringName((row as Dictionary)["id"]))
	return out


## Reads `room_light_reach_max` (null gives -1), `room_overlap_warn`, `haze_blend`,
## `haze_blend_side` and `haze_fade_edge` from the render data at `path` into `context`; any fault
## is a line in `problems`. The bake reads the file's numbers
## only; the game's `RenderKnobs` checks them at Boot.
static func read_render_figures(path: String, context: BakeContext, problems: PackedStringArray) -> void:
	var json: JSON = JSON.new()
	if not FileAccess.file_exists(path) or json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("render data: %s is missing or does not parse" % path)
		return
	var knobs: Variant = (json.data as Dictionary).get("knobs") if json.data is Dictionary else null
	if not knobs is Dictionary:
		problems.append("render data: %s has no 'knobs' object" % path)
		return
	var reach: Variant = (knobs as Dictionary).get("room_light_reach_max")
	var warn: Variant = (knobs as Dictionary).get("room_overlap_warn")
	if reach != null and typeof(reach) != TYPE_FLOAT and typeof(reach) != TYPE_INT:
		problems.append("render data: 'room_light_reach_max' is not a number or null")
	if typeof(warn) != TYPE_FLOAT and typeof(warn) != TYPE_INT:
		problems.append("render data: 'room_overlap_warn' is not a number")
	context.room_light_reach_max = -1.0 if reach == null or not (typeof(reach) in [TYPE_FLOAT, TYPE_INT]) else float(reach)
	context.room_overlap_warn = float(warn) if typeof(warn) in [TYPE_FLOAT, TYPE_INT] else 0.0
	var haze: Array[float] = []
	for field: String in ["haze_blend", "haze_blend_side", "haze_fade_edge"]:
		var value: Variant = (knobs as Dictionary).get(field)
		if not (typeof(value) in [TYPE_FLOAT, TYPE_INT]) or float(value) <= 0.0:
			problems.append("render data: '%s' is not a number above 0" % field)
			value = 0.0
		haze.append(float(value))
	context.haze_blend = haze[0]
	context.haze_blend_side = haze[1]
	context.haze_fade_edge = haze[2]


## Returns the manifest of the steps run on `context` (`PlaceManifestWriter.manifest_of`, story
## 015): every field of ADR-0001's `PlaceManifest` row; the cells' and parts' paths are filled by
## `write_outputs`.
static func manifest_of(context: BakeContext) -> PlaceManifest:
	return PlaceManifestWriter.manifest_of(context)


## Writes into `out_dir` the shared materials (`materials/`), each cell's `<x>_<z>/cell.scn`,
## each part's `parts/<file>.scn` and `.shape.res` (a part left with no files is refused, story
## 014), then the manifest with each cell's and part's paths, the mesh data, the map picture
## (`map.png`, story 015), the light cache when the bake has one and kept an entry (story 080; a
## fault writing it is a warning, the data stands) and the report, which gains one line a cell giving
## its scene's bytes and the map's lines; returns one line a fault.
static func write_outputs(context: BakeContext, out_dir: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var made: Error = DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	if made != OK and made != ERR_ALREADY_EXISTS:
		out.append("cannot make %s: %s" % [out_dir, error_string(made)])
		return out
	if not context.report.failed():
		var manifest: PlaceManifest = manifest_of(context)
		out.append_array(write_cells(context, manifest, out_dir))
		var parts: PlacePartBake = context.value(&"part_scenes")
		if parts != null:
			out.append_array(parts.save(out_dir))
		out.append_array(check_part_files(manifest))
		if context.haze_preset != null and context.bake_knobs != null:
			var sky_notes: PackedStringArray = PackedStringArray()
			out.append_array(PlaceKitSky.save(context.haze_preset, manifest, context.bake_knobs.sky_dome_margin,
					out_dir, sky_notes))
			for line: String in sky_notes:
				context.report.note(line)
		var far_builder: PlaceBuilder = context.value(&"builder")
		if far_builder != null and context.bake_knobs != null:
			var far_notes: PackedStringArray = PackedStringArray()
			var far_layout: PlaceLayout = context.value(&"layout")
			if far_layout != null:
				out.append_array(PlaceKitLandmark.check_distances(far_builder.far_forms(), far_layout.marks(), manifest))
			out.append_array(PlaceKitFarLayer.save(far_builder.far_layers(), manifest, context.bake_knobs.sky_dome_margin,
					out_dir, far_notes, PlaceKitFarLayer.FILE, far_builder.far_forms()))
			for line: String in far_notes:
				context.report.note(line)
		var saved: Error = ResourceSaver.save(manifest, out_dir + "/manifest.res")
		if saved != OK:
			out.append("cannot write %s/manifest.res: %s" % [out_dir, error_string(saved)])
		var mesh: BakeMesh = context.value(&"mesh")
		if mesh != null:
			saved = ResourceSaver.save(BakeMeshData.of(mesh, context.bake_knobs.cell_size), out_dir + "/bake_mesh.res")
			if saved != OK:
				out.append("cannot write %s/bake_mesh.res: %s" % [out_dir, error_string(saved)])
		out.append_array(PlaceManifestWriter.write_map(context, manifest, out_dir))
	if context.light_cache != null:
		var fault: String = context.light_cache.save()
		if not fault.is_empty():
			context.report.warn("light cache: %s; the next bake works the light again" % fault)
	var file: FileAccess = FileAccess.open(out_dir + "/report.txt", FileAccess.WRITE)
	if file == null:
		out.append("cannot write %s/report.txt" % out_dir)
	else:
		file.store_string(context.report.text() + "\n")
		file.close()
	return out


## Saves the materials first, so each cell scene names their files, then each cell's scene at
## `<out_dir>/<x>_<z>/cell.scn`, its collision chunks at `<out_dir>/<x>_<z>/collision_<n>.res` and
## one navigation mesh a class at `<out_dir>/<x>_<z>/nav_<class>.res` (empty where the cell has no
## floor for the class; story 013b), filling the `scene_path` of `manifest`'s cell record, each
## chunk's `path` and the record's `nav_paths` in the classes' order, and adding the
## line `cell <x>_<z>: <n> bytes` to the report; returns one line a fault.
static func write_cells(context: BakeContext, manifest: PlaceManifest, out_dir: String) -> PackedStringArray:
	var store: PlaceMaterialsStore = context.value(&"materials")
	var scenes: Variant = context.value(&"cell_scenes")
	if store == null or scenes == null:
		return PackedStringArray()
	var out: PackedStringArray = store.save(out_dir)
	if not out.is_empty():
		return out
	var total: int = 0
	var shapes: Dictionary[CellChunk, ConcavePolygonShape3D] = {}
	var collision: PlaceCollisionBake = context.value(&"collision")
	if collision != null:
		for j: int in collision.chunks.size():
			shapes[collision.chunks[j]] = collision.shapes[j]
	for record: PlaceCell in manifest.cells:
		var folder: String = out_dir + "/" + record.cell_id
		var made: Error = DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		if made != OK and made != ERR_ALREADY_EXISTS:
			out.append("cannot make %s: %s" % [folder, error_string(made)])
			continue
		var cell: Vector2i = Vector2i(int(record.cell_id.get_slice("_", 0)), int(record.cell_id.get_slice("_", 1)))
		record.scene_path = folder + "/cell.scn"
		var saved: Error = ResourceSaver.save((scenes as Dictionary)[cell] as PackedScene, record.scene_path)
		if saved != OK:
			out.append("cannot write %s: %s" % [record.scene_path, error_string(saved)])
			continue
		for n: int in record.chunks.size():
			var chunk: CellChunk = record.chunks[n]
			var shape: Variant = shapes.get(chunk)
			chunk.path = folder + "/collision_%d.res" % n
			saved = ResourceSaver.save(shape as ConcavePolygonShape3D, chunk.path) if shape != null else ERR_DOES_NOT_EXIST
			if saved != OK:
				out.append("cannot write %s: %s" % [chunk.path, error_string(saved)])
		out.append_array(write_nav(context.value(&"nav"), cell, record, folder))
		var bytes: int = FileAccess.get_size(record.scene_path)
		total += bytes
		context.report.note("cell %s: %d bytes" % [record.cell_id, bytes])
	context.report.note("cells: %d bytes in all; %d shared materials in %s/" % [total, store.count(), PlaceMaterialsStore.FOLDER])
	return out


## Saves `nav`'s mesh of each class for `cell` (an empty one where it has none) at
## `<folder>/nav_<class>.res` and fills `record.nav_paths` in the classes' order; returns one line
## a fault. Does nothing when `nav` is null.
static func write_nav(nav: PlaceNavBake, cell: Vector2i, record: PlaceCell, folder: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if nav == null:
		return out
	record.nav_paths = PackedStringArray()
	for k: int in nav.classes.size():
		var mesh: NavigationMesh = nav.mesh_of(cell, k)
		if mesh == null:
			mesh = nav.empty_mesh(nav.classes[k])
		var path: String = folder + "/nav_%s.res" % nav.classes[k].name
		var saved: Error = PlaceNavBake.save_mesh(mesh, path)
		if saved != OK:
			out.append("cannot write %s: %s" % [path, error_string(saved)])
		record.nav_paths.append(path)
	return out


## Returns one line for each part of `manifest` with no scene or no shape path: the bake refuses a
## part with no files (story 014; World structure story 012 ruling 1).
static func check_part_files(manifest: PlaceManifest) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for part: PlacePart in manifest.parts:
		if part.scene_path.is_empty() or part.shape_path.is_empty():
			out.append("part '%s' has no scene or shape file; the bake refuses a part with no files (story 014)" % part.id)
	return out
