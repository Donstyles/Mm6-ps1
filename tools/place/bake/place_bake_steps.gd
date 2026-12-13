## The bake's steps built so far (place pipeline story 007), each a `BakeStep`, listed in order by
## `PlaceBake.steps()`. Later stories add theirs here: light and `s` (008), rooms and light layers
## (009), the haze (010), cells (011) and the rest.
##
## Example: `PlaceBakeSteps.StepWeld.new().run(context)`.
class_name PlaceBakeSteps
extends RefCounted

## The place's haze colour until story 037's haze presets give it: a neutral grey.
const PLACE_HAZE: Color = Color(0.6, 0.62, 0.66, 1.0)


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
		var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), PLACE_HAZE, context.ground_kinds,
				context.builder_knobs)
		place.call(&"build", builder, layout)
		for line: String in builder.check():
			context.report.fail("build: %s" % line)
		for line: String in layout.errors():
			context.report.fail("layout: %s" % line)
		if String(layout.place_name()) != context.place_name and layout.errors().is_empty():
			context.report.fail("layout: its place name is '%s', not '%s'" % [layout.place_name(), context.place_name])
		context.report.note("builder triangles: %d; rooms: %d; openings: %d; parts: %d" % [
				builder.triangles().size(), builder.rooms().size(), builder.openings().size(), builder.parts().size()])
		context.write(&"layout", layout)
		context.write(&"builder", builder)
		context.write(&"triangles", builder.triangles())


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
		var present: Array[PlaceIdUse] = PlaceIdUse.from_layout(layout)
		present.append_array(PlaceIdUse.from_parts(builder.parts()))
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
