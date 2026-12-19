## The bake's steps built so far (place pipeline stories 007 to 015), each a `BakeStep`, listed in order by
## `PlaceBake.steps()`. Later stories add theirs here: light and `s` (008), rooms and light layers
## (009), the haze (010), cells (011), parts (014) and the rest.
##
## Example: `PlaceBakeSteps.StepWeld.new().run(context)`.
class_name PlaceBakeSteps
extends RefCounted

## The place's haze colour until story 037's haze presets give it: a neutral grey. Held by
## `PlaceManifestWriter` beside the other stand-in haze figures (story 084: no class-name loop).
const PLACE_HAZE: Color = PlaceManifestWriter.PLACE_HAZE
## The ground kinds, world-queries story 013's file (ADR-0010 Decision 7); `PlaceBake.GROUND_KINDS_PATH`
## reads it from here, so the steps need not name the bake (story 084).
const GROUND_KINDS_PATH: String = "res://assets/data/world/world_ground_kinds.json"


## Step 1 (Decision 6): the place script builds the builder's triangles on the layout. Fails on
## a layout that does not read, a script that is missing or has no `build`, a refused builder
## call, a lit triangle with no room, a part never ended, a mark or knob the script asked for and
## the layout lacks, and a layout whose place name is not the one baked.
class StepBuild:
	extends BakeStep

	## Returns `build`.
	func step_name() -> StringName:
		return &"build"

	## Returns the layout, the builder and its triangles.
	func outputs() -> Array[StringName]:
		return [&"layout", &"builder", &"triangles"] as Array[StringName]

	## Runs the place script.
	func run(context: BakeContext) -> void:
		var layout: PlaceLayout = PlaceLayout.read(context.layout_path)
		if not ResourceLoader.exists(context.script_path):
			context.report.fail("build: no place script at %s" % context.script_path)
			return
		var script: GDScript = ResourceLoader.load(context.script_path) as GDScript
		var place: Object = script.new() if script != null and script.can_instantiate() else null
		if place == null or not place.has_method(&"build"):
			context.report.fail("build: %s has no build(builder, layout)" % context.script_path)
			return
		if not Shared.take_haze_preset(context, layout):
			return
		var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), context.place_haze(PLACE_HAZE), context.ground_kinds,
				context.builder_knobs)
		builder.set_mark_reader(layout.anchor)
		place.call(&"build", builder, layout)
		for line: String in builder.check():
			context.report.fail("build: %s" % line)
		for line: String in builder.warnings():
			context.report.warn("build: %s" % line)
		var landmark_warnings: PackedStringArray = PackedStringArray()
		var landmark_notes: PackedStringArray = PackedStringArray()
		for line: String in PlaceKitLandmark.check(layout.marks(), builder.landmarks(), builder.far_forms(), builder.triangles(),
				landmark_warnings, landmark_notes):
			context.report.fail("landmark: %s" % line)
		for line: String in landmark_warnings:
			context.report.warn("landmark: %s" % line)
		for line: String in landmark_notes:
			context.report.note(line)
		var given: PlaceKitComposition.Given = PlaceKitComposition.Given.new()
		given.roads = builder.road_lines()
		given.marks = layout.marks()
		given.landmarks = builder.landmarks()
		given.forms = builder.far_forms()
		given.far_layers = builder.far_layers()
		given.triangles = builder.triangles()
		given.plant_names = builder.plant_names()
		for info: PlacePart in builder.parts():
			given.part_ids.append(info.id)
		given.haze = context.haze_preset.figures if context.haze_preset != null else PlaceManifestWriter.stand_in_haze()
		given.middle = PlaceKitComposition.middle_of(given.triangles)
		var composition_warnings: PackedStringArray = PackedStringArray()
		var composition_notes: PackedStringArray = PackedStringArray()
		for line: String in PlaceKitComposition.check(builder.compositions(), given, composition_warnings, composition_notes):
			context.report.fail("composition: %s" % line)
		for line: String in composition_warnings:
			context.report.warn("composition: %s" % line)
		for line: String in composition_notes:
			context.report.note("composition: %s" % line)
		for line: String in layout.errors():
			context.report.fail("layout: %s" % line)
		if String(layout.place_name()) != context.place_name and layout.errors().is_empty():
			context.report.fail("layout: its place name is '%s', not '%s'" % [layout.place_name(), context.place_name])
		context.report.note("builder triangles: %d; rooms: %d; openings: %d; parts: %d" % [
				builder.triangles().size(), builder.rooms().size(), builder.openings().size(), builder.parts().size()])
		context.write(&"layout", layout)
		context.write(&"builder", builder)
		context.write(&"triangles", builder.triangles())


## The walked surface's fit (ADR-0001 Amendment 2026-12-14 (e) 3; place pipeline story 087 ruling
## 20): after the build and before collision, every call that made walked-only collision is checked
## against its drawn stone by `PlaceProxyFit`, failing the bake on (a), (b), (d) or (e) by call,
## position and distance; the report gives each call's largest above, below and face-back.
class StepProxyFit:
	extends BakeStep

	## Returns `proxy_fit`.
	func step_name() -> StringName:
		return &"proxy_fit"

	## Reads the builder.
	func inputs() -> Array[StringName]:
		return [&"builder"] as Array[StringName]

	## Writes the fit's lines.
	func outputs() -> Array[StringName]:
		return [&"proxy_fit"] as Array[StringName]

	## Checks the fit and reports it.
	func run(context: BakeContext) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		if builder == null:
			return
		var fit: Dictionary = PlaceProxyFit.check(builder.triangles(), builder.wear_knobs())
		for line: String in fit["faults"]:
			context.report.fail(line)
		for line: String in fit["lines"]:
			context.report.note(line)
		if (fit["lines"] as PackedStringArray).is_empty():
			context.report.note("proxy fit: no walked-only surface")
		context.write(&"proxy_fit", fit)


## Decision 9's check: every mark and part id against `ids.txt`, failing on each of its faults.
class StepIds:
	extends BakeStep

	## Returns `ids`.
	func step_name() -> StringName:
		return &"ids"

	## Reads the layout and the builder.
	func inputs() -> Array[StringName]:
		return [&"layout", &"builder"] as Array[StringName]

	## Writes the list and the ids present, as the manifest keeps them.
	func outputs() -> Array[StringName]:
		return [&"id_list", &"ids_present"] as Array[StringName]

	## Checks the ids.
	func run(context: BakeContext) -> void:
		var layout: PlaceLayout = context.read(&"layout")
		var builder: PlaceBuilder = context.read(&"builder")
		if layout == null or builder == null:
			return
		var problems: PackedStringArray = PackedStringArray()
		var listed: Array[IdEntry] = PlaceIdList.read_file(context.ids_path, problems)
		var present: Array[PlaceIdUse] = PlaceIdList.uses_from_layout(layout)
		present.append_array(PlaceIdList.uses_from_parts(builder.parts()))
		present.append_array(PlaceIdList.uses_from_puzzles(builder.puzzles()))
		problems.append_array(PlaceIdList.check(context.place_name, listed, present))
		for line: String in problems:
			context.report.fail("ids: %s" % line)
		var found: Array[IdEntry] = []
		for use: PlaceIdUse in present:
			var entry: IdEntry = IdEntry.new()
			entry.id = use.id
			entry.kind = use.kind
			found.append(entry)
		context.report.note("ids listed: %d; ids present: %d" % [listed.size(), found.size()])
		for line: String in PlaceManifestWriter.id_lines(listed, found):
			context.report.note(line)
		context.write(&"id_list", listed)
		context.write(&"ids_present", found)


## Step 2 (Decision 6): weld the builder's triangles into one vertex table, splitting T-junctions.
class StepWeld:
	extends BakeStep

	## Returns `weld`.
	func step_name() -> StringName:
		return &"weld"

	## Reads the builder's triangles.
	func inputs() -> Array[StringName]:
		return [&"triangles"] as Array[StringName]

	## Writes the welded mesh.
	func outputs() -> Array[StringName]:
		return [&"mesh"] as Array[StringName]

	## Welds.
	func run(context: BakeContext) -> void:
		var triangles: Variant = context.read(&"triangles")
		if triangles == null:
			return
		var mesh: BakeMesh = PlaceWeld.weld(triangles as Array[BuilderTriangle])
		context.report.note("weld: %d triangles in, %d out; %d vertices; %d corners welded; %d T-junction splits; %d collapsed"
				% [(triangles as Array).size(), mesh.triangle_count(), mesh.positions.size(), mesh.welded,
				mesh.t_splits, mesh.collapsed])
		context.write(&"mesh", mesh)


## The open-edge check after the weld (story 087 ruling 38): fails on a crack in the drawn
## surface, a drawn edge used by one triangle beside which another drawn face's vertex lies unshared
## (`PlaceOpenEdges`), one line a crack.
class StepOpenEdges:
	extends BakeStep

	## Returns `open_edges`.
	func step_name() -> StringName:
		return &"open_edges"

	## Reads the builder's triangles and the welded mesh.
	func inputs() -> Array[StringName]:
		return [&"triangles", &"mesh"] as Array[StringName]

	## Checks.
	func run(context: BakeContext) -> void:
		var triangles: Variant = context.read(&"triangles")
		var mesh: BakeMesh = context.read(&"mesh")
		if triangles == null or mesh == null:
			return
		var lines: PackedStringArray = PlaceOpenEdges.faults(mesh, triangles as Array[BuilderTriangle])
		for line: String in lines:
			context.report.fail(line)
		context.report.note("open edges: %d cracks" % lines.size())


## Step 3 (Decision 6): cut every triangle that crosses a cell border, and find each cell's triangles.
class StepCut:
	extends BakeStep

	## Returns `cut`.
	func step_name() -> StringName:
		return &"cut"

	## Reads the welded mesh, which it cuts in place.
	func inputs() -> Array[StringName]:
		return [&"mesh"] as Array[StringName]

	## Writes each cell's triangles, by cell.
	func outputs() -> Array[StringName]:
		return [&"cells"] as Array[StringName]

	## Cuts.
	func run(context: BakeContext) -> void:
		var mesh: BakeMesh = context.read(&"mesh")
		if mesh == null:
			return
		var before: int = mesh.triangle_count()
		PlaceCellCut.cut(mesh, context.bake_knobs.cell_size)
		var cells: Dictionary[Vector2i, PackedInt32Array] = PlaceCellCut.cells(mesh, context.bake_knobs.cell_size)
		context.report.note("cut at cell borders (%s m): %d triangles before, %d after; %d vertices made; %d cells"
				% [context.bake_knobs.cell_size, before, mesh.triangle_count(), mesh.cut_vertices, cells.size()])
		context.write(&"cells", cells)


## Decision 12's room check after the cut: every lit triangle against `RoomAt`, every lit vertex
## against its room's boxes grown by `room_box_slack`, overlaps over `room_overlap_warn`, the
## light layers by ADR-0002's sharing rule (story 009), and each cell's room extents.
class StepRooms:
	extends BakeStep

	## Returns `rooms`.
	func step_name() -> StringName:
		return &"rooms"

	## Reads the builder and the cells.
	func inputs() -> Array[StringName]:
		return [&"builder", &"cells"] as Array[StringName]

	## Writes each cell's room extents, by cell.
	func outputs() -> Array[StringName]:
		return [&"cell_rooms"] as Array[StringName]

	## Checks the rooms and gives their layers.
	func run(context: BakeContext) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		var cells: Variant = context.read(&"cells")
		if builder == null or cells == null:
			return
		var size: float = context.bake_knobs.cell_size
		var knobs: PlaceLightKnobs = context.light_knobs
		var errors: PackedStringArray = PackedStringArray()
		var warnings: PackedStringArray = PackedStringArray()
		PlaceRooms.check(builder.triangles(), builder.rooms(), builder.parts(), size, knobs.room_box_slack,
				knobs.room_nudge, errors, warnings)
		warnings.append_array(PlaceRooms.overlaps(builder.rooms(), context.room_overlap_warn))
		var problems: PackedStringArray = PackedStringArray()
		var lines: PackedStringArray = PackedStringArray()
		PlaceRoomLayers.colour(builder.rooms(), builder.openings(), context.room_light_reach_max,
				knobs.room_box_slack, problems, lines)
		for line: String in errors + problems:
			context.report.fail(line)
		for line: String in warnings:
			context.report.warn(line)
		for line: String in lines:
			context.report.note(line)
		var extents: Dictionary[Vector2i, CellRooms] = {}
		for cell: Vector2i in (cells as Dictionary):
			extents[cell] = PlaceRooms.cell_rooms(builder.rooms(), Rect2(cell.x * size, cell.y * size, size, size))
		context.write(&"cell_rooms", extents)


## Step 4 (Decision 6): light and `s` at every corner, over the whole place, the sun from the
## layout knobs `sun_yaw` and `sun_pitch` (story 008).
class StepLight:
	extends BakeStep

	## Returns `light`.
	func step_name() -> StringName:
		return &"light"

	## Reads the layout, the builder and the cut mesh, which it lights in place.
	func inputs() -> Array[StringName]:
		return [&"layout", &"builder", &"mesh"] as Array[StringName]

	## Writes the light bake (for the splits), the sun's direction, the hash of the light's inputs
	## (story 080, for the splits' reuse) and the sun figures the place bakes with (story 094).
	func outputs() -> Array[StringName]:
		return [&"light", &"sun_direction", &"light_hash", &"sun_figures"] as Array[StringName]

	## Bakes.
	func run(context: BakeContext) -> void:
		var layout: PlaceLayout = context.read(&"layout")
		var builder: PlaceBuilder = context.read(&"builder")
		var mesh: BakeMesh = context.read(&"mesh")
		if layout == null or builder == null or mesh == null:
			return
		var before: int = layout.errors().size()
		var yaw: float = layout.knob(&"sun_yaw")
		var pitch: float = layout.knob(&"sun_pitch")
		var figures: PlaceSunFigures = PlaceSunFigures.of(layout, context.light_knobs)
		var faults: PackedStringArray = layout.errors()
		for i: int in range(before, faults.size()):
			context.report.fail("light: layout: %s" % faults[i])
		for line: String in figures.problems:
			context.report.fail("light: %s" % line)
		if faults.size() > before or not figures.problems.is_empty():
			return
		var sun: Vector3 = PlaceLightBake.sun_direction(yaw, pitch)
		var light: PlaceLightBake = PlaceLightBake.new(sun, context.light_knobs)
		light.sun_relief_reach = figures.relief_reach
		light.set_scene(builder.triangles(), builder.parts())
		var inputs: String = PlaceLightCache.inputs_hash(builder.triangles(), builder.parts(), context.light_knobs,
				yaw, pitch, mesh, figures.named)
		if not figures.named.is_empty():
			context.report.note("light: %s" % figures.line())
		var why: PackedStringArray = PackedStringArray()
		var kept: Dictionary = Shared.cached(context, &"light", inputs, why)
		if not kept.is_empty() and PlaceLightCache.take(kept, mesh, light):
			context.report.note("light: reused from the light cache; inputs hash %s" % inputs)
		else:
			if not kept.is_empty():
				why.append("the cached light is damaged")
			light.bake(mesh, builder.triangles())
			context.report.note("light: worked (%s); inputs hash %s" % ["; ".join(why), inputs])
			if context.light_cache != null:
				context.light_cache.keep(&"light", inputs, PlaceLightCache.entry_of(mesh, light, {}))
		context.report.note("light: sun yaw %s, pitch %s, toward %s; %d samples, %d rays of %s m; %d corners buried, %d took their open neighbours' light, %d took their own face's light in the last round"
				% [yaw, pitch, sun, light.samples, light.rays, context.light_knobs.light_ray_length,
				light.buried_corners, light.filled_corners, light.last_corners])
		context.write(&"light", light)
		context.write(&"sun_direction", sun)
		context.write(&"light_hash", inputs)
		context.write(&"sun_figures", figures)


## The cavity term (story 049), after the light and before the splits for `s`: light in the
## vertices darkened in recesses and where things meet the ground (`PlaceCavity`). Its strength is
## the light knobs' `cavity_strength` unless the place script set its own
## (`PlaceBuilder.set_cavity_strength`); at 0 it changes nothing and casts no ray. Its line in the
## report gives its figures and its time.
class StepCavity:
	extends BakeStep

	## Returns `cavity`.
	func step_name() -> StringName:
		return &"cavity"

	## Reads the builder, the mesh and the light bake, whose light it darkens in place.
	func inputs() -> Array[StringName]:
		return [&"builder", &"mesh", &"light"] as Array[StringName]

	## Darkens.
	func run(context: BakeContext) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		var mesh: BakeMesh = context.read(&"mesh")
		var light: PlaceLightBake = context.read(&"light")
		if builder == null or mesh == null or light == null or context.light_knobs == null:
			return
		var start: int = Time.get_ticks_usec()
		var knobs: PlaceLightKnobs = context.light_knobs
		var own: float = builder.cavity_strength(-1.0)
		var strength: float = own if own >= 0.0 else knobs.cavity_strength
		var source: String = "place script" if own >= 0.0 else "light knobs"
		var cavity: PlaceCavity = PlaceCavity.apply(mesh, builder.triangles(), builder.parts(), light, knobs, strength)
		var seconds: float = (Time.get_ticks_usec() - start) / 1000000.0
		if cavity == null:
			context.report.note("cavity: strength %s (%s): off, nothing changed; %.3f s" % [strength, source, seconds])
			return
		context.report.note("cavity: strength %s (%s), reach %s m, %d rays over the sphere; %d samples, %d rays; %.3f s"
				% [strength, source, knobs.cavity_reach, knobs.cavity_rays, cavity.samples, cavity.rays, seconds])


## Step 5 (Decision 6): walkable edges across which `s` changes split to `sun_share_edge`. The
## mesh is changed in place; the cut's triangle lists by cell are rebuilt by step 9.
class StepSunSplitWalkable:
	extends BakeStep

	## Returns `sun_split_walkable`.
	func step_name() -> StringName:
		return &"sun_split_walkable"

	## Reads the builder, the mesh, the light bake, the light's inputs hash (story 080, its reuse key)
	## and the place's sun figures (story 094).
	func inputs() -> Array[StringName]:
		return [&"builder", &"mesh", &"light", &"light_hash", &"sun_figures"] as Array[StringName]

	## Splits.
	func run(context: BakeContext) -> void:
		Shared.split_by_share(context, true)


## Step 7 (Decision 6): every other grounded edge across which `s` changes split the same way.
class StepSunSplitOther:
	extends BakeStep

	## Returns `sun_split_other`.
	func step_name() -> StringName:
		return &"sun_split_other"

	## Reads the builder, the mesh, the light bake, the light's inputs hash (story 080, its reuse key)
	## and the place's sun figures (story 094).
	func inputs() -> Array[StringName]:
		return [&"builder", &"mesh", &"light", &"light_hash", &"sun_figures"] as Array[StringName]

	## Splits, then fails a seen triangle left with its buried corners' own light (story 087
	## rulings 37 and 38, `PlaceLightBake.unfilled_faults`), when the light's corner state is the mesh's.
	func run(context: BakeContext) -> void:
		Shared.split_by_share(context, false)
		var builder: PlaceBuilder = context.read(&"builder")
		var mesh: BakeMesh = context.read(&"mesh")
		var light: PlaceLightBake = context.read(&"light")
		if builder == null or mesh == null or light == null or not light.has_state_for(mesh):
			return
		for line: String in light.unfilled_faults(mesh, builder.triangles()):
			context.report.fail(line)


## Collision (Decision 14; story 012), made from the builder triangles after step 5 and from
## nothing later: each cell's chunks, their kinds and `face_light`, each cell's probe, and the
## outer bound. The bake's own rays are cast in `BakeContext.space`, every body freed after.
class StepCollision:
	extends BakeStep

	## Returns `collision`.
	func step_name() -> StringName:
		return &"collision"

	## Reads the builder, the mesh and the light bake (so every corner has its light).
	func inputs() -> Array[StringName]:
		return [&"builder", &"mesh", &"light"] as Array[StringName]

	## Writes the place's collision.
	func outputs() -> Array[StringName]:
		return [&"collision"] as Array[StringName]

	## Builds the chunks, chooses the probes and checks the outer bound.
	func run(context: BakeContext) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		var mesh: BakeMesh = context.read(&"mesh")
		if builder == null or mesh == null or context.read(&"light") == null:
			return
		if not context.space.is_valid():
			context.report.fail("collision: no physics space for the bake's own rays")
			return
		var knobs: PlaceBakeKnobs = context.bake_knobs
		var collision: PlaceCollisionBake = PlaceCollisionBake.new(knobs.cell_size, knobs.collision_chunk_max,
				knobs.place_collision_triangles_max, context.ground_kinds)
		var wear: PlaceWearKnobs = builder.wear_knobs()
		var walked_faults: PackedStringArray = PackedStringArray()
		var walked: int = PlaceWalkedLight.fill(mesh, builder.triangles(), wear.proxy_light_reach if wear != null else 0.0,
				wear.proxy_face_back_max if wear != null else 0.0, walked_faults)
		for line: String in walked_faults:
			context.report.fail(line)
		if walked > 0:
			context.report.note("walked light: %d walked-only corners took the drawn surface's light (ADR-0001 Amendment 2026-12-14 (e))" % walked)
		collision.build(mesh, builder.triangles())
		var walls: PackedVector3Array = builder.edge_walls()
		collision.add_body_only(walls, PlaceTerrainWater.DEEP)
		if not walls.is_empty():
			context.report.note("collision: %d edge-wall triangles on deep water's edge, body only (ADR-0010 Decision 7)"
					% (walls.size() / 3))
		if collision.errors.is_empty():
			collision.add_bodies(context.space)
			collision.choose_probes(context.space)
			collision.check_outer_bound(context.space)
			collision.free_bodies()
		for line: String in collision.errors:
			context.report.fail(line)
		var largest: int = 0
		for chunk: CellChunk in collision.chunks:
			largest = maxi(largest, chunk.triangle_count)
		context.report.note("collision: %d triangles in %d chunks over %d cells; largest chunk %d (collision_chunk_max %d); %d probes"
				% [collision.triangle_count, collision.chunks.size(), collision.cells.size(), largest,
				knobs.collision_chunk_max, collision.probes.size()])
		context.write(&"collision", collision)


## Navigation (Decision 15; stories 013 and 013b): one mesh per cell and class from the collision
## builder triangles by the border rule, sealed floor dropped, every polygon's floor checked
## against the chunks; the rule-25 report; and each arrival checked, `cannot_stand` and `wade`
## refused. The bodies are added to `BakeContext.space` and freed after.
class StepNav:
	extends BakeStep

	## Returns `nav`.
	func step_name() -> StringName:
		return &"nav"

	## Reads the layout (its arrivals), the builder and the collision.
	func inputs() -> Array[StringName]:
		return [&"layout", &"builder", &"collision"] as Array[StringName]

	## Writes the navigation bake and the rule-25 report.
	func outputs() -> Array[StringName]:
		return [&"nav", &"rule25"] as Array[StringName]

	## Bakes the meshes, reports rule 25 and checks the arrivals.
	func run(context: BakeContext) -> void:
		var layout: PlaceLayout = context.read(&"layout")
		var builder: PlaceBuilder = context.read(&"builder")
		var collision: PlaceCollisionBake = context.read(&"collision")
		if layout == null or builder == null or collision == null:
			return
		if not context.space.is_valid():
			context.report.fail("navigation: no physics space for the bake's own rays")
			return
		var problems: PackedStringArray = PackedStringArray()
		var nav: PlaceNavBake = PlaceNavBake.read_file(PlaceNavBake.FILE, problems)
		var refused: Array[StringName] = PlaceNavBake.refused_kinds(GROUND_KINDS_PATH, problems)
		var left_out: Array[StringName] = PlaceWorldMeasureCheck.kinds_with(GROUND_KINDS_PATH, "cannot_stand", problems)
		for line: String in problems:
			context.report.fail(line)
		if nav == null or not problems.is_empty():
			return
		nav.left_out = left_out
		var cells: Array[Vector2i] = collision.place_cells.keys()
		cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
		var size: float = context.bake_knobs.cell_size
		collision.add_bodies(context.space)
		nav.bake(builder.triangles(), collision, cells, size, context.space)
		var rule25: PlaceRule25Report = PlaceRule25Report.new(nav)
		var arrivals: PackedStringArray = PackedStringArray()
		if nav.errors.is_empty():
			rule25.run(builder.triangles(), collision, cells, size, context.space, builder.parts())
			arrivals = rule25.check_arrivals(layout.placements(), collision, refused, context.space)
		collision.free_bodies()
		for line: String in nav.errors:
			context.report.fail(line)
		for line: String in arrivals:
			context.report.fail(line)
		for line: String in nav.lines:
			context.report.note(line)
		for line: String in rule25.lines:
			context.report.note(line)
		context.write(&"nav", nav)
		context.write(&"rule25", rule25)


## The zones and their boundaries (place pipeline story 026 lead rulings 1 to 4), after
## navigation: every shared border's cover and every threshold's width (`PlaceZones.check_borders`),
## then the flood over the `small` class's meshes (`PlaceZones.check_flood`), each fault failing the
## bake by name; the report lists every zone, its area and its thresholds. A place that declares no
## zone skips the work with one line. The knobs are `place_zone_knobs.json`.
class StepZones:
	extends BakeStep

	## Returns `zones`.
	func step_name() -> StringName:
		return &"zones"

	## Reads the builder (its zones) and the navigation.
	func inputs() -> Array[StringName]:
		return [&"builder", &"nav"] as Array[StringName]

	## Writes nothing: faults and report lines.
	func outputs() -> Array[StringName]:
		return [] as Array[StringName]

	## Checks the zones and reports them.
	func run(context: BakeContext) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		var nav: PlaceNavBake = context.read(&"nav")
		if builder == null or nav == null:
			return
		var zones: PlaceZones = builder.zones()
		if zones.is_empty():
			context.report.note("zones: none declared, so no zone is checked")
			return
		var problems: PackedStringArray = PackedStringArray()
		var knobs: PlaceZones.Knobs = PlaceZones.Knobs.read_file(PlaceZones.FILE, problems)
		var k: int = -1
		for i: int in nav.classes.size():
			if nav.classes[i].name == PlaceZones.NAV_CLASS:
				k = i
		if k < 0:
			problems.append("zones: no navigation class '%s' to flood" % PlaceZones.NAV_CLASS)
		for line: String in problems:
			context.report.fail(line)
		if not problems.is_empty():
			return
		var meshes: Dictionary = {}
		for cell: Vector2i in nav.meshes:
			meshes[cell] = nav.mesh_of(cell, k)
		var graph: PlaceZones.NavGraph = PlaceZones.graph_from_meshes(meshes, context.bake_knobs.cell_size,
				nav.classes[k].agent_max_climb)
		zones.errors.clear()
		zones.check_borders(knobs)
		zones.check_flood(graph, knobs)
		for line: String in zones.errors:
			context.report.fail(line)
		for line: String in zones.report_lines(graph.middles.size()):
			context.report.note(line)


## Each part's shape (Decision 8; story 014), made from the builder triangles after step 5 as the
## cells' collision is: its frame, box, kind runs and `ConcavePolygonShape3D`; a part face of a
## `cannot_stand` or `wade` kind, a part with nothing that collides and two ids giving one file
## name fail the bake; a simpler shape offered is checked in `BakeContext.space`. Each part's poses
## are taken from the builder (story 050), and a part with poses is swept between them against the
## cell collision (`PlacePartSweep`, with the `sweep_*` figures of `place_kit_mechanism_knobs.json`);
## a contact fails the bake naming the part, its poses and the point.
class StepPartShapes:
	extends BakeStep

	## Returns `part_shapes`.
	func step_name() -> StringName:
		return &"part_shapes"

	## Reads the builder, the mesh after step 5 and the cells' collision.
	func inputs() -> Array[StringName]:
		return [&"builder", &"mesh", &"collision"] as Array[StringName]

	## Writes the part bake.
	func outputs() -> Array[StringName]:
		return [&"part_bake"] as Array[StringName]

	## Makes the shapes.
	func run(context: BakeContext) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		var mesh: BakeMesh = context.read(&"mesh")
		if builder == null or mesh == null:
			return
		var problems: PackedStringArray = PackedStringArray()
		var refused: Array[StringName] = PlaceNavBake.refused_kinds(GROUND_KINDS_PATH, problems)
		for line: String in problems:
			context.report.fail(line)
		var parts: PlacePartBake = PlacePartBake.new(context.place_name, builder.parts(), builder.triangles(),
				context.ground_kinds, refused)
		parts.build_shapes(mesh)
		parts.take_poses(builder.pose_moves())
		if parts.errors.is_empty() and not parts.simpler.is_empty():
			parts.check_simpler_shapes(context.space)
		for line: String in parts.errors:
			context.report.fail(line)
		context.report.note("part shapes: %d parts; %d collision faces" % [parts.parts.size(), parts.collision_faces])
		if parts.errors.is_empty() and not builder.pose_moves().is_empty():
			_sweep(context, parts)
		context.write(&"part_bake", parts)


	# Sweeps every part with poses against the cells' collision in `BakeContext.space` (story 050
	# lead ruling 2), the bodies added for it and freed after.
	func _sweep(context: BakeContext, parts: PlacePartBake) -> void:
		var problems: PackedStringArray = PackedStringArray()
		var knobs: PlaceKitMechanismKnobs = PlaceKitMechanismKnobs.read_file(PlaceKitMechanismKnobs.FILE, problems)
		for line: String in problems:
			context.report.fail(line)
		var collision: PlaceCollisionBake = context.read(&"collision")
		if knobs == null or collision == null:
			return
		if not context.space.is_valid():
			context.report.fail("part sweep: no physics space for the bake's own queries")
			return
		var sweep: PlacePartSweep = PlacePartSweep.new(knobs.sweep_step, knobs.sweep_clearance)
		collision.add_bodies(context.space)
		var lines: PackedStringArray = sweep.check(parts.parts, parts.shapes, context.space, PlaceCollisionBake.LAYER_CHUNK)
		collision.free_bodies()
		for line: String in lines:
			context.report.fail(line)
		context.report.note("part sweep: %d steps, none over %.3f m; deepest contact %.3f m (sweep_clearance %s m)"
				% [sweep.steps, sweep.longest_step, sweep.deepest, knobs.sweep_clearance])


## Decision 3's snapping (story 015): every mark with `snap` on set on the first up-facing face
## within `snap_reach` below it, against the collision of step 5 (cells and parts at rest), in
## `BakeContext.space`; nothing within reach fails naming the mark. Also `fall_out_height` (the
## lowest collision vertex less `fall_out_margin`), the snapped placements for the manifest, and a
## line for every note. The layout is never written.
class StepSnap:
	extends BakeStep

	## Returns `snap`.
	func step_name() -> StringName:
		return &"snap"

	## Reads the layout, the builder and the mesh after step 5.
	func inputs() -> Array[StringName]:
		return [&"layout", &"builder", &"mesh"] as Array[StringName]

	## Writes the snapper, the figures it used, the snapped placements and `fall_out_height`.
	func outputs() -> Array[StringName]:
		return [&"snap", &"mark_knobs", &"placements", &"fall_out_height"] as Array[StringName]

	## Snaps the marks.
	func run(context: BakeContext) -> void:
		var layout: PlaceLayout = context.read(&"layout")
		var builder: PlaceBuilder = context.read(&"builder")
		var mesh: BakeMesh = context.read(&"mesh")
		if layout == null or builder == null or mesh == null:
			return
		var problems: PackedStringArray = PackedStringArray()
		var knobs: PlaceMarkKnobs = PlaceMarkKnobs.read_file(PlaceMarkKnobs.FILE, problems)
		for line: String in problems:
			context.report.fail(line)
		if knobs == null:
			return
		if not context.space.is_valid():
			context.report.fail("snap: no physics space for the bake's own rays")
			return
		var snap: PlaceSnap = PlaceSnap.new(knobs.snap_lift, knobs.snap_reach, knobs.snap_report)
		snap.set_collision(mesh, builder.triangles())
		snap.snap(layout.marks(), context.space)
		for line: String in snap.errors:
			context.report.fail(line)
		context.report.note("snap: %d marks with snap on; %d moved over snap_report %s m (ray from %s m above to %s m below)"
				% [snap.snapped_count, snap.moved_count, knobs.snap_report, knobs.snap_lift, knobs.snap_reach])
		for line: String in snap.lines:
			context.report.note(line)
		var fall_out: float = snap.fall_out_height(knobs.fall_out_margin)
		context.report.note("fall_out_height: %.3f m (lowest collision vertex %.3f m less fall_out_margin %s m)"
				% [fall_out, snap.lowest if snap.lowest != INF else 0.0, knobs.fall_out_margin])
		var notes: PackedStringArray = PlaceManifestWriter.note_lines(layout)
		context.report.note("notes: %d" % notes.size())
		for line: String in notes:
			context.report.note(line)
		context.write(&"snap", snap)
		context.write(&"mark_knobs", knobs)
		context.write(&"placements", PlaceSnap.placements_of(layout, snap.snapped))
		context.write(&"fall_out_height", fall_out)


## Decision 7's placement checks (story 015): more creature placements than `creatures_awake_max`
## fail the bake naming each past the cap; a `leash_range` over one `cell_size` warns.
class StepPlacementChecks:
	extends BakeStep

	## Returns `placement_checks`.
	func step_name() -> StringName:
		return &"placement_checks"

	## Reads the snapped placements and the figures.
	func inputs() -> Array[StringName]:
		return [&"placements", &"mark_knobs"] as Array[StringName]

	## Checks them.
	func run(context: BakeContext) -> void:
		var placements: Variant = context.read(&"placements")
		var knobs: PlaceMarkKnobs = context.read(&"mark_knobs")
		if placements == null or knobs == null:
			return
		var problems: PackedStringArray = PackedStringArray()
		var cap: int = PlacePlacementChecks.read_creatures_max(PlacePlacementChecks.COLLISION_KNOBS_PATH, problems)
		var warnings: PackedStringArray = PackedStringArray()
		var count: int = PlacePlacementChecks.check(placements as Array[PlacementInfo], knobs.creature_kinds, cap,
				context.bake_knobs.cell_size, problems, warnings)
		for line: String in problems:
			context.report.fail(line)
		for line: String in warnings:
			context.report.warn(line)
		context.report.note("placements: %d; creatures %d of creatures_awake_max %d"
				% [(placements as Array).size(), count, cap])


## Each part's scene (Decision 8; story 014), from the finished mesh in the cells' vertex format
## and shared materials: a mover casts, a baked part does not, a travelling part takes the
## instance-uniform variant. `PlaceBake.write_outputs` saves them with the shapes.
class StepParts:
	extends BakeStep

	## Returns `parts`.
	func step_name() -> StringName:
		return &"parts"

	## Reads the builder, the mesh, the light bake (for normals), the haze colours, the cells'
	## materials and the part bake.
	func inputs() -> Array[StringName]:
		return [&"builder", &"mesh", &"light", &"haze_colours", &"materials", &"part_bake"] as Array[StringName]

	## Writes the part bake with its scenes.
	func outputs() -> Array[StringName]:
		return [&"part_scenes"] as Array[StringName]

	## Makes the scenes.
	func run(context: BakeContext) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		var mesh: BakeMesh = context.read(&"mesh")
		var light: PlaceLightBake = context.read(&"light")
		var store: PlaceMaterialsStore = context.read(&"materials")
		var parts: PlacePartBake = context.read(&"part_bake")
		if builder == null or mesh == null or light == null or store == null or parts == null \
				or context.read(&"haze_colours") == null:
			return
		var before: int = parts.errors.size()
		parts.build_pictures(mesh, PlaceCellWriter.corner_normals(mesh, builder.triangles(), light), builder.rooms(), store)
		for i: int in range(before, parts.errors.size()):
			context.report.fail(parts.errors[i])
		context.report.note("parts: %d scenes; %d triangles drawn" % [parts.scenes.size(), parts.drawn])
		context.report.add_output_triangles("parts", parts.drawn)
		context.write(&"part_scenes", parts)


## The route graph of the place's layers and joins (place pipeline story 020; ADR-0001 Amendment
## 2026-12-14 (b), "Layers and joins"): `PlaceRouteGraph` over the rule-25 navigation meshes, the
## reach from the snapped arrivals and the clearance where one layer's floor stands over another's;
## a fault in any fails the bake by name. Writes the joins for the manifest and the `climb`
## placements the ladders left. A place that declares no layer and no join skips the work with one
## line. `safe_fall` comes from Hits' `hits_tuning.json` through the data catalog (ADR-0007).
class StepRoutes:
	extends BakeStep

	## Hits' data folder, read for `safe_fall` (the catalog checks it against Hits' schema).
	const DATA_ROOT: String = "res://assets/data"

	## Returns `routes`.
	func step_name() -> StringName:
		return &"routes"

	## Reads the builder, the rule-25 report (its meshes) and the snapped placements (the arrivals).
	func inputs() -> Array[StringName]:
		return [&"builder", &"rule25", &"placements"] as Array[StringName]

	## Writes the joins and the climb placements.
	func outputs() -> Array[StringName]:
		return [&"joins", &"climbs"] as Array[StringName]

	## Builds the graph, checks the reach and the clearance, and reports.
	func run(context: BakeContext) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		var rule25: PlaceRule25Report = context.read(&"rule25")
		var placements: Variant = context.read(&"placements")
		if builder == null or rule25 == null or placements == null:
			return
		var place_layers: PlaceLayers = builder.layers()
		context.write(&"joins", place_layers.joins)
		context.write(&"climbs", builder.climbs())
		if place_layers.count() == 0 and place_layers.joins.is_empty():
			context.report.note("routes: no layers or joins declared, so no route graph is built")
			return
		var problems: PackedStringArray = PackedStringArray()
		var safe_fall: float = read_safe_fall(DATA_ROOT, problems)
		for line: String in problems:
			context.report.fail("routes: %s" % line)
		if not problems.is_empty():
			return
		var graph: PlaceRouteGraph = PlaceRouteGraph.new(place_layers, context.bake_knobs.ladders_traversable, safe_fall)
		graph.build(rule25.meshes, context.bake_knobs.cell_size)
		graph.check_reach(placements as Array[PlacementInfo])
		PlaceRouteGraph.clearance(builder.triangles(), place_layers.floors, graph.errors, graph.lines)
		for line: String in graph.errors:
			context.report.fail(line)
		for line: String in graph.lines:
			context.report.note(line)

	## Returns Hits' `safe_fall` in metres, read from `hits_tuning.json` under `root` by the data
	## catalog with Hits' schema, so it is held to the schema's range. A fault the catalog finds in
	## that file (anything but a warning) is appended to `problems`, and 0 returned.
	static func read_safe_fall(root: String, problems: PackedStringArray) -> float:
		var catalog: DataCatalog = DataCatalog.new(ResDataSource.new(), NullLog.new(), false)
		var schema: HitsSchema = HitsSchema.new()
		var report: ValidationReport = catalog.load_all(root, [schema] as Array[Schema])
		var path: String = "%s/hits/hits_tuning.json" % root.trim_suffix("/")
		var before: int = problems.size()
		for entry: ReportEntry in report.entries():
			if entry.file == path and entry.outcome != ValidationReport.Outcome.WARNING:
				problems.append("%s: %s: expected %s, found %s" % [entry.file, entry.key_path, entry.expected, entry.found])
		var tuning: HitsTuning = catalog.knobs(&"hits_tuning") as HitsTuning
		if tuning == null and problems.size() == before:
			problems.append("%s: no hits_tuning knobs were read" % path)
		return tuning.safe_fall if tuning != null and problems.size() == before else 0.0


## The report's route reach and job frames (story 081; ADR-0020 amendment 2026-12-14 (b)): for each
## size class, the most pieces any piece reaches within `route_reach_max` over the baked route graph
## (story 069) and the frames an activity job from it takes, warned past `activity_job_frames_warn`;
## `PlaceRouteReach`, every gate open. Runs after `route_classes` (story 081 lead ruling 1).
class StepRouteReach:
	extends BakeStep

	## Returns `route_reach`.
	func step_name() -> StringName:
		return &"route_reach"

	## Reads the pieces and the route graphs.
	func inputs() -> Array[StringName]:
		return [&"pieces", &"route_classes"] as Array[StringName]

	## Writes nothing: a report line.
	func outputs() -> Array[StringName]:
		return [] as Array[StringName]

	## Reports the reach of each class, or that no route graph is baked.
	func run(context: BakeContext) -> void:
		if context.report_knobs == null:
			context.report.note("route reach: no report knobs were read, so the line is left out")
			return
		var pieces: Variant = context.read(&"pieces")
		var graphs: Variant = context.read(&"route_classes")
		if pieces == null or graphs == null:
			PlaceRouteReach.report_none(context.report, context.report_knobs)
			return
		var names: PackedStringArray = PackedStringArray()
		var offsets: Array[PackedInt32Array] = []
		var targets: Array[PackedInt32Array] = []
		var costs: Array[PackedFloat32Array] = []
		for graph: RouteGraph in (graphs as Array[RouteGraph]):
			names.append(String(graph.nav_class))
			offsets.append(graph.offsets)
			targets.append(graph.to)
			costs.append(graph.cost)
		var reach: PlaceRouteReach = PlaceRouteReach.measure(context.place_name, names,
				(pieces as PackedInt32Array).size() / 2, offsets, targets, costs, context.report_knobs)
		reach.report_into(context.report)


## The route graph of each size class (ADR-0020 Decision 6; place pipeline story 069): the four
## navigation classes and then the party's rule-25 class, nodes the pieces, edges where the class's
## polygons of two pieces share an edge, gated by the parts whose swept volume crosses it, with the
## lift and ladder joins; `PlaceClassRoutes`. Written into the manifest as `route_classes` and
## `gate_parts` on every bake.
class StepRouteClasses:
	extends BakeStep

	## Returns `route_classes`.
	func step_name() -> StringName:
		return &"route_classes"

	## Reads the builder (its parts), the part bake (their boxes), the navigation and the rule-25
	## report (the meshes), the joins, the cell records and the pieces.
	func inputs() -> Array[StringName]:
		return [&"builder", &"part_bake", &"nav", &"rule25", &"joins", &"place_cells", &"pieces", &"piece_lookup"] as Array[StringName]

	## Writes the manifest's `route_classes` and `gate_parts`.
	func outputs() -> Array[StringName]:
		return [&"route_classes", &"gate_parts"] as Array[StringName]

	## Builds and reports the graphs.
	func run(context: BakeContext) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		var nav: PlaceNavBake = context.read(&"nav")
		var rule25: PlaceRule25Report = context.read(&"rule25")
		var joins: Variant = context.read(&"joins")
		var records: Variant = context.read(&"place_cells")
		var pieces: Variant = context.read(&"pieces")
		var lookup: Variant = context.read(&"piece_lookup")
		var _boxes_set: Variant = context.read(&"part_bake")
		if builder == null or nav == null or rule25 == null or joins == null or records == null \
				or pieces == null or lookup == null:
			return
		var scratch: PlaceManifest = PlaceManifest.new()
		scratch.cells = records as Array[PlaceCell]
		scratch.pieces = pieces as PackedInt32Array
		scratch.piece_lookup = lookup as PackedInt32Array
		var table: PieceTable = PieceTable.new()
		table.refill(scratch)
		var names: PackedStringArray = PackedStringArray()
		var climbs: PackedFloat64Array = PackedFloat64Array()
		var meshes: Array[Dictionary] = []
		for k: int in nav.classes.size():
			names.append(String(nav.classes[k].name))
			climbs.append(nav.classes[k].agent_max_climb)
			var by_cell: Dictionary[Vector2i, NavigationMesh] = {}
			for cell: Vector2i in nav.meshes:
				by_cell[cell] = nav.mesh_of(cell, k)
			meshes.append(by_cell)
		names.append(String(PlaceClassRoutes.RULE_25))
		climbs.append(PlaceRule25Report.CLIMB)
		meshes.append(rule25.meshes)
		var routes: PlaceClassRoutes = PlaceClassRoutes.new(builder.parts(), joins as Array[JoinInfo],
				context.bake_knobs.ladders_traversable)
		routes.build(names, climbs, meshes, context.bake_knobs.cell_size, table, PlaceNavBake.ground_faces(builder.triangles()))
		table.refill(null)
		for line: String in routes.errors:
			context.report.fail(line)
		for line: String in routes.lines:
			context.report.note(line)
		context.write(&"route_classes", routes.graphs)
		context.write(&"gate_parts", routes.gate_parts)


## Step 6 (Decision 6, Decision 13; story 010): triangles near openings cut for the haze fade and
## halved beside and above to `haze_fade_edge`, light and `s` baked at the new vertices, and the
## warning for an opening whose rooms' colours differ by over 166 in 255.
class StepHazeCuts:
	extends BakeStep

	## Returns `haze_cuts`.
	func step_name() -> StringName:
		return &"haze_cuts"

	## Reads the builder, the mesh and the light bake.
	func inputs() -> Array[StringName]:
		return [&"builder", &"mesh", &"light"] as Array[StringName]

	## Cuts.
	func run(context: BakeContext) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		var mesh: BakeMesh = context.read(&"mesh")
		var light: PlaceLightBake = context.read(&"light")
		if builder == null or mesh == null or light == null:
			return
		var haze: PlaceHazeBake = Shared.haze_of(context, builder)
		for line: String in haze.warnings():
			context.report.warn(line)
		var added: int = haze.cut(mesh, builder.triangles())
		var longest: float = haze.longest_beside(mesh, builder.triangles())
		if added < 0:
			context.report.fail("haze cuts: %d rounds left an edge of %.3f m beside an opening, over haze_fade_edge %s m"
					% [PlaceHazeBake.MAX_ROUNDS, longest, context.haze_fade_edge])
			return
		light.bake(mesh, builder.triangles())
		context.report.note("haze cuts: %d fades; %d vertices added; longest edge beside or above an opening %.3f m (haze_fade_edge %s m)"
				% [haze.fades().size(), added, longest, context.haze_fade_edge])


## Step 8 (Decision 6, Decision 13; story 010): every corner's haze colour from `HazeFade`.
class StepHazeColour:
	extends BakeStep

	## Returns `haze_colour`.
	func step_name() -> StringName:
		return &"haze_colour"

	## Reads the builder and the mesh.
	func inputs() -> Array[StringName]:
		return [&"builder", &"mesh"] as Array[StringName]

	## Writes the corners' haze colours (also on the mesh, `BakeMesh.corner_haze`).
	func outputs() -> Array[StringName]:
		return [&"haze_colours"] as Array[StringName]

	## Colours.
	func run(context: BakeContext) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		var mesh: BakeMesh = context.read(&"mesh")
		if builder == null or mesh == null:
			return
		Shared.haze_of(context, builder).colour(mesh, builder.triangles())
		context.report.note("haze colour: %d corners" % mesh.corner_haze.size())
		context.write(&"haze_colours", mesh.corner_haze)


## Step 9 (Decision 6; story 011): each cell's triangles, listed again with `PlaceCellCut.cells`
## because the splits after the cut changed the mesh (story 008 ruling 4), written as a scene of
## meshes only by `PlaceCellWriter`, one mesh a room and shader, with materials from one
## `PlaceMaterialsStore`. `PlaceBake.write_outputs` saves them.
class StepCells:
	extends BakeStep

	## Returns `cells`.
	func step_name() -> StringName:
		return &"cells"

	## Reads the builder, the mesh, the light bake (for normals), the rooms by cell, the haze and
	## the collision (each cell's chunks and probe).
	func inputs() -> Array[StringName]:
		return [&"builder", &"mesh", &"light", &"cell_rooms", &"haze_colours", &"collision"] as Array[StringName]

	## Writes each cell's scene by cell, the manifest's cell records and the materials.
	func outputs() -> Array[StringName]:
		return [&"cell_scenes", &"place_cells", &"materials"] as Array[StringName]

	## Writes the cells.
	func run(context: BakeContext) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		var mesh: BakeMesh = context.read(&"mesh")
		var light: PlaceLightBake = context.read(&"light")
		var extents: Variant = context.read(&"cell_rooms")
		var collision: PlaceCollisionBake = context.read(&"collision")
		if collision == null or context.read(&"haze_colours") == null or builder == null or mesh == null or light == null or extents == null:
			return
		var size: float = context.bake_knobs.cell_size
		var lists: Dictionary[Vector2i, PackedInt32Array] = PlaceCellCut.cells(mesh, size)
		var store: PlaceMaterialsStore = PlaceMaterialsStore.new()
		store.water_tile_metres = context.bake_knobs.water_tile_metres
		var has_fall: bool = false
		for tri: BuilderTriangle in builder.triangles():
			has_fall = has_fall or tri.is_fall()
		if has_fall:
			var fall_problems: PackedStringArray = PackedStringArray()
			var fall: PlaceKitFallKnobs = PlaceKitFallKnobs.read_file(PlaceKitFallKnobs.FILE, fall_problems)
			for line: String in fall_problems:
				context.report.fail("cells: %s" % line)
			if fall != null:
				store.fall_tile_metres = fall.tile_metres()
				store.fall_scroll_speed = fall.n("fall_scroll_speed")
		var writer: PlaceCellWriter = PlaceCellWriter.new(mesh, builder.triangles(), builder.rooms(),
				PlaceCellWriter.corner_normals(mesh, builder.triangles(), light), store)
		writer.water_knobs = context.bake_knobs
		var scenes: Dictionary[Vector2i, PackedScene] = {}
		var records: Array[PlaceCell] = []
		for cell: Vector2i in lists:
			var start: int = Time.get_ticks_usec()
			scenes[cell] = writer.cell_scene(cell, lists[cell])
			context.report.note("cell %s: %d triangles; made in %.3f ms" % [PlaceCellWriter.cell_id(cell), lists[cell].size(),
					(Time.get_ticks_usec() - start) / 1000.0])
			var record: PlaceCell = PlaceCell.new()
			record.cell_id = PlaceCellWriter.cell_id(cell)
			record.square = Rect2(cell.x * size, cell.y * size, size, size)
			record.bounds = writer.bounds_of(lists[cell])
			record.rooms = (extents as Dictionary).get(cell,
					PlaceRooms.cell_rooms(builder.rooms(), record.square)) as CellRooms
			for j: int in collision.chunks_of(cell):
				record.chunks.append(collision.chunks[j])
			record.probe = collision.probes.get(cell)
			records.append(record)
		for line: String in writer.problems:
			context.report.fail("cells: %s" % line)
		context.report.note("cells: %d cells; %d meshes; %d triangles drawn; %d part triangles left out (baked as parts); %d materials; light over 2 clamped at %d corners; packing flags %d"
				% [scenes.size(), writer.meshes, writer.drawn, writer.parts_left, store.count(), writer.clipped,
				PlaceCellWriter.PACK_FLAGS])
		context.report.add_output_triangles("cells", writer.drawn)
		context.write(&"cell_scenes", scenes)
		context.write(&"place_cells", records)
		context.write(&"materials", store)


## The pieces (ADR-0020 Decision 1; place pipeline story 068): each cell's drawn rooms, as the cell
## writer groups them, and each room whose boxes in a cell hold walkable ground of the rule-25 mesh
## (`PlacePieces.walkable_samples`, `PlaceRule25Report.LIFT` above it), numbered in the manifest's
## cell order, then room order; past `place_pieces_max` the bake fails naming the count.
class StepPieces:
	extends BakeStep

	## Returns `pieces`.
	func step_name() -> StringName:
		return &"pieces"

	## Reads the builder, the mesh, the manifest's cell records and the rule-25 report (its meshes).
	func inputs() -> Array[StringName]:
		return [&"builder", &"mesh", &"place_cells", &"rule25"] as Array[StringName]

	## Writes the manifest's `pieces` and `piece_lookup`.
	func outputs() -> Array[StringName]:
		return [&"pieces", &"piece_lookup"] as Array[StringName]

	## Numbers the pieces.
	func run(context: BakeContext) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		var mesh: BakeMesh = context.read(&"mesh")
		var records: Variant = context.read(&"place_cells")
		var rule25: PlaceRule25Report = context.read(&"rule25")
		if builder == null or mesh == null or records == null or rule25 == null:
			return
		var size: float = context.bake_knobs.cell_size
		var lists: Dictionary[Vector2i, PackedInt32Array] = PlaceCellCut.cells(mesh, size)
		var cells: Array[Vector2i] = []
		var rooms: Array[CellRooms] = []
		var drawn: Array[PackedInt32Array] = []
		for record: PlaceCell in (records as Array[PlaceCell]):
			var key: Vector2i = Vector2i(roundi(record.square.position.x / size), roundi(record.square.position.y / size))
			cells.append(key)
			rooms.append(record.rooms)
			drawn.append(PlacePieces.drawn_rooms_of(mesh, builder.triangles(), lists.get(key, PackedInt32Array())))
		var numbered: PlacePieces = PlacePieces.new()
		numbered.number(cells, rooms, drawn, PlacePieces.walkable_samples(rule25.meshes, PlaceRule25Report.LIFT),
				size, context.bake_knobs.place_pieces_max)
		for line: String in numbered.errors:
			context.report.fail(line)
		context.report.note("pieces: %d in %d cells (%d from walkable ground alone); place_pieces_max %d"
				% [numbered.count(), cells.size(), numbered.sampled_only, context.bake_knobs.place_pieces_max])
		context.write(&"pieces", numbered.pieces)
		context.write(&"piece_lookup", numbered.piece_lookup)


## The visibility table (ADR-0020 Decision 2; place pipeline story 021): for every piece, the pieces
## and far forms seen from anywhere in it, by rays from the walkable eye samples (`PlaceVisibilityBake`).
## Reused from the light cache while its inputs hash is unchanged (lead ruling 5). The rays are cast in
## a scratch physics space of this step's own, activated for the cast and freed with every RID after.
## No far forms until story 070, so `far_reach` is 0 (lead ruling 7).
class StepVisibility:
	extends BakeStep

	## The far reach in metres until story 070 brings far forms (lead ruling 7).
	const FAR_REACH: float = 0.0

	## Returns `visibility`.
	func step_name() -> StringName:
		return &"visibility"

	## Reads the layout (the place's seed), the builder, the mesh, the cell records, the rule-25
	## report (its meshes) and the pieces.
	func inputs() -> Array[StringName]:
		return [&"layout", &"builder", &"mesh", &"place_cells", &"rule25", &"pieces", &"piece_lookup"] as Array[StringName]

	## Writes the manifest's `seen_bits` and `visibility_hash`.
	func outputs() -> Array[StringName]:
		return [&"seen_bits", &"visibility_hash"] as Array[StringName]

	## Bakes or reuses the table and reports it.
	func run(context: BakeContext) -> void:
		var layout: PlaceLayout = context.read(&"layout")
		var builder: PlaceBuilder = context.read(&"builder")
		var mesh: BakeMesh = context.read(&"mesh")
		var records: Variant = context.read(&"place_cells")
		var rule25: PlaceRule25Report = context.read(&"rule25")
		var pieces: Variant = context.read(&"pieces")
		var lookup: Variant = context.read(&"piece_lookup")
		if layout == null or builder == null or mesh == null or records == null or rule25 == null \
				or pieces == null or lookup == null or context.light_knobs == null:
			return
		var problems: PackedStringArray = PackedStringArray()
		var knobs: PlaceVisibilityKnobs = PlaceVisibilityKnobs.read_file(PlaceVisibilityKnobs.FILE, problems)
		for line: String in problems:
			context.report.fail("visibility: %s" % line)
		if knobs == null or not problems.is_empty():
			return
		var vis: PlaceVisibilityBake = PlaceVisibilityBake.new(knobs, layout.place_seed(), FAR_REACH)
		vis.set_place(records as Array[PlaceCell], builder.rooms(), pieces as PackedInt32Array,
				lookup as PackedInt32Array, context.light_knobs.room_box_slack)
		vis.take_mesh(mesh, builder.triangles(), PlaceCellCut.cells(mesh, context.bake_knobs.cell_size))
		vis.set_openings(builder.openings())
		vis.set_nav(rule25.meshes)
		var space: RID = PhysicsServer3D.space_create()
		PhysicsServer3D.space_set_active(space, true)
		var lines: PackedStringArray = PackedStringArray()
		var table: PackedByteArray = vis.table_with(context.light_cache, space, lines)
		vis.free_bodies()
		PhysicsServer3D.space_set_active(space, false)
		PhysicsServer3D.free_rid(space)
		for line: String in lines:
			context.report.note(line)
		for line: String in vis.errors:
			context.report.fail(line)
		context.write(&"seen_bits", table)
		context.write(&"visibility_hash", vis.inputs_hash().hex_encode())


## The two tones (Decision 6, "Two tones from the bake"; stories 008 and 079): every corner's
## `sun_keep` (into the mesh's `corner_keep`, for the cell and part writers' `CUSTOM1`), and the
## place's `shadow_keep` and `shade_light`; then the report's floor under cover (story 081), which
## needs `shadow_keep`.
class StepShadowTones:
	extends BakeStep

	## Returns `shadow_tones`.
	func step_name() -> StringName:
		return &"shadow_tones"

	## Reads the builder and the lit mesh.
	func inputs() -> Array[StringName]:
		return [&"builder", &"mesh", &"light"] as Array[StringName]

	## Writes the two tones (and fills the mesh's `corner_keep`).
	func outputs() -> Array[StringName]:
		return [&"shadow_keep", &"shade_light"] as Array[StringName]

	## Derives them.
	func run(context: BakeContext) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		var mesh: BakeMesh = context.read(&"mesh")
		if builder == null or mesh == null:
			return
		var tones: PlaceShadowTones = PlaceShadowTones.derive(mesh, builder.triangles(), builder.rooms(),
				context.light_knobs)
		for line: String in tones.lines:
			context.report.note("shadow tones: %s" % line)
		for line: String in tones.warnings:
			context.report.warn("shadow tones: %s" % line)
		context.write(&"shadow_keep", tones.shadow_keep)
		context.write(&"shade_light", tones.shade_light)
		Shared.floor_under_cover(context, mesh, builder, context.read(&"light"), tones.shadow_keep)


## The helpers the steps share (story 084): a sibling inner class, so a step calls
## `Shared.x()` and no inner class names `PlaceBakeSteps`, its outer class, as a value
## (tests/README.md, leak traps).
class Shared:
	extends RefCounted

	## Adds the floor under cover's lines to the report (story 081; ADR-0001 amendment 2026-12-14
	## (d)): per room, the darkest a full shade patch draws on walkable ground with `s` 0 under
	## `shadow_keep`, warned under the never-black floor. Warnings, never failures.
	## A buried corner the light's fill never reached is left out (never seen; `light`'s corner state).
	static func floor_under_cover(context: BakeContext, mesh: BakeMesh, builder: PlaceBuilder, light: PlaceLightBake,
			shadow_keep: Color) -> void:
		if context.report_knobs == null:
			context.report.note("floor under cover: no report knobs were read, so the line is left out")
			return
		var unseen: PackedByteArray = PackedByteArray()
		if light != null and light.has_state_for(mesh) and light.fill_round.size() == mesh.corners.size():
			unseen.resize(mesh.corners.size())
			for i: int in mesh.corners.size():
				unseen[i] = 1 if light.fill_round[i] == PlaceLightBake.NEVER_FILLED else 0
		else:
			context.report.note("floor under cover: the light's corner state is not this mesh's, so no buried corner is left out")
		var unread: PackedStringArray = PackedStringArray()
		var means: Dictionary[String, Color] = PlaceFloorUnderCover.tile_means(builder.triangles(), unread)
		for line: String in unread:
			context.report.warn(line)
		var floor_line: PlaceFloorUnderCover = PlaceFloorUnderCover.measure(mesh, builder.triangles(), builder.rooms(),
				shadow_keep, means, context.report_knobs.never_black_floor, unseen)
		floor_line.report_into(context.report)

	## Returns the haze bake of the built place with the render data's haze figures.
	static func haze_of(context: BakeContext, builder: PlaceBuilder) -> PlaceHazeBake:
		return PlaceHazeBake.new(builder.rooms(), builder.openings(), builder.parts(), context.place_haze(PLACE_HAZE),
				context.haze_blend, context.haze_blend_side, context.haze_fade_edge)

	## Sets `context.haze_preset` from `--haze-preset` or the layout root's `haze_preset` (story 037,
	## lead rulings 2, 5 and 6): none leaves it null (the place bakes as before the presets); an
	## unknown one fails the bake naming it and the known ones, and answers false. Warns when the
	## preset's sky does not meet its haze within `sky_haze_gap_max`.
	static func take_haze_preset(context: BakeContext, layout: PlaceLayout) -> bool:
		var asked: String = context.haze_preset_override
		if asked.is_empty():
			asked = str(layout.root_meta().get(PlaceHazePresets.KNOB, ""))
		if asked.is_empty():
			return true
		var problems: PackedStringArray = PackedStringArray()
		var presets: PlaceHazePresets = PlaceHazePresets.read_file(context.haze_presets_path, problems)
		var preset: PlaceHazePresets.Preset = presets.preset(asked, problems) if presets != null else null
		for line: String in problems:
			context.report.fail("build: %s" % line)
		if preset == null:
			return false
		context.haze_preset = preset
		var warning: String = preset.sky_haze_warning(context.bake_knobs.sky_haze_gap_max) if context.bake_knobs != null else ""
		if not warning.is_empty():
			context.report.warn(warning)
		context.report.note("haze preset: %s; reach %s m, curve %s, most %s; near #%s, far #%s; sky horizon #%s" % [
				preset.name, preset.figures.reach, preset.figures.curve, preset.figures.most,
				preset.figures.near_colour.to_html(false), preset.figures.far_colour.to_html(false),
				preset.sky_horizon.to_html(false)])
		return true

	## Returns the light cache's entry for `step` under `key`, or an empty one with the reason in `why`
	## (story 080). With no cache on `context`, says so.
	static func cached(context: BakeContext, step: StringName, key: String, why: PackedStringArray) -> Dictionary:
		if context.light_cache == null:
			why.append("no light cache for this bake")
			return {}
		return context.light_cache.entry(step, key, why)

	## Splits the mesh's edges across a change of `s` (walkable ones when `walkable`) and reports the
	## vertices added and the longest edge across a change left.
	##
	## **Reuse** (story 080): the split's entry in the light cache is keyed by the light's inputs hash
	## and the mesh the split starts from (`PlaceLightCache.step_key`). On a whole entry under that key
	## the mesh and the light are put back as the split left them and the report gives the figures it
	## kept, saying it was reused and the key; otherwise the split runs, says why, and keeps its entry.
	static func split_by_share(context: BakeContext, walkable: bool) -> void:
		var builder: PlaceBuilder = context.read(&"builder")
		var mesh: BakeMesh = context.read(&"mesh")
		var light: PlaceLightBake = context.read(&"light")
		var inputs: Variant = context.read(&"light_hash")
		var own: PlaceSunFigures = context.read(&"sun_figures")
		if builder == null or mesh == null or light == null or not inputs is String or own == null:
			return
		var edge: float = own.edge
		var step: float = own.step
		var least: float = own.least
		var label: String = "walkable" if walkable else "grounded"
		var step_name: StringName = &"sun_split_walkable" if walkable else &"sun_split_other"
		var key: String = PlaceLightCache.step_key(inputs, mesh)
		var why: PackedStringArray = PackedStringArray()
		var kept: Dictionary = cached(context, step_name, key, why)
		if not kept.is_empty():
			var figures: Variant = kept.get("figures")
			if split_figures_whole(figures) and PlaceLightCache.take(kept, mesh, light):
				context.report.note(split_line(label, "reused from the light cache; key %s" % key, figures, edge, step, least))
				return
			why.append("the cached %s is damaged" % step_name)
		var added: int = PlaceSunSplit.split(mesh, builder.triangles(), light, edge, walkable, step, least)
		var which: int = PlaceSunSplit.WALKABLE if walkable else PlaceSunSplit.ANY
		var longest: float = PlaceSunSplit.longest_change_edge(mesh, builder.triangles(), which, light)
		var jump: float = PlaceSunSplit.largest_jump(mesh, builder.triangles(), which, least, light)
		if added < 0:
			context.report.fail("sun split: %d rounds left a %s edge across a change of s of %.3f m, over sun_share_edge %s m"
					% [PlaceSunSplit.MAX_ROUNDS, label, longest, edge])
			return
		var worked: Dictionary = {"added": added, "longest": longest, "jump": jump}
		context.report.note(split_line(label, "worked (%s); key %s" % ["; ".join(why), key], worked, edge, step, least))
		if context.light_cache != null:
			context.light_cache.keep(step_name, key, PlaceLightCache.entry_of(mesh, light, worked))

	## Returns true when `figures` (a split's kept report figures) holds `added` (an int, 0 or more),
	## `longest` and `jump` (floats).
	static func split_figures_whole(figures: Variant) -> bool:
		if not figures is Dictionary:
			return false
		var held: Dictionary = figures
		return typeof(held.get("added")) == TYPE_INT and int(held["added"]) >= 0 \
				and typeof(held.get("longest")) == TYPE_FLOAT and typeof(held.get("jump")) == TYPE_FLOAT

	## Returns the report line of a sun split over `label` ground (`walkable`, `grounded`): how it was
	## had (`how`: worked or reused, with the key), then `figures`' vertices added, longest edge across a
	## change and largest change of `s`, beside the knobs `edge`, `step` and `least`.
	static func split_line(label: String, how: String, figures: Dictionary, edge: float, step: float, least: float) -> String:
		return "sun split (%s): %s; %d vertices added; longest %s edge across a change of s %.3f m (sun_share_edge %s m); largest change of s across an open edge over %s m %.3f (sun_share_step %s)" \
				% [label, how, int(figures["added"]), label, float(figures["longest"]), edge, least, float(figures["jump"]), step]
