## `prop_proving` (place pipeline story 036, lead ruling 8): a test place, never reached in play,
## with no lore. It exists so the kit's scale-giver props are proved on real bake output: 32 by 32
## m of gently uneven grass in one cell, a dirt yard across its middle (a wide stretch of the road
## kind), and on it a well, a whole cart and a broken one, three crate stacks, a shrine pier and a
## short fence for scale. Its look is judged only as evidence of the kit. It declares itself
## `test_only`, so the player-facing catalogue never offers it.
##
## Its shapes are lines and marks in `assets/places/prop_proving/layout.tscn`, with their settings
## as metadata: a mark with a `prop` setting is a `well`, a `cart` (with `broken`), a `crate` stack
## (with `count`) or a `shrine` (the mark is a placement and carries the shrine's id); a line with
## a `fence` setting is a fence (with `broken`). Any of `PlaceKitPiece.SCALE_PARAMS` set on one is
## handed to the kit, which refuses it. The wells are built first, since each cuts its shaft in the
## terrain, then the rest on the ground as cut.
extends RefCounted

## The ground's shader (ADR-0002 Decision 5) and its name in the builder's lines.
const SHADER: StringName = &"spatial_env_baked"
const GROUND_NAME: StringName = &"ground"
## The meshed area, x and z, metres: 32 by 32 m in the middle of one 64 m cell.
const AREA: Rect2 = Rect2(16.0, 16.0, 32.0, 32.0)
## The base height every shape stands on, metres.
const BASE: float = 0.0
## The open air's box past the area, below the wells' feet and above the props.
const AIR_MARGIN: float = 2.0
const AIR_BELOW: float = 10.0
const AIR_ABOVE: float = 20.0
## The settings read.
const PROP: String = "prop"
const WELL: String = "well"
const CART: String = "cart"
const CRATE: String = "crate"
const SHRINE: String = "shrine"
const FENCE: String = "fence"
const FENCE_FORM: String = "post_and_rail"
const BROKEN: String = "broken"
const COUNT: String = "count"

## The field the script laid, kept for tests.
var field: PlaceHeightField = null
## Each well's shaft outline, foot and water height (x: foot, y: water), by its mark's name.
var shafts: Dictionary[StringName, PackedVector2Array] = {}
var shaft_levels: Dictionary[StringName, Vector2] = {}
## The frame each prop was built in (its origin on the ground), by its mark's name.
var frames: Dictionary[StringName, Transform3D] = {}


## Builds the place on `builder` from the shapes in `layout`.
func build(builder: PlaceBuilder, layout: PlaceLayout) -> void:
	builder.test_only()
	var air: AABB = AABB(Vector3(AREA.position.x - AIR_MARGIN, BASE - AIR_BELOW, AREA.position.y - AIR_MARGIN),
			Vector3(AREA.size.x + 2.0 * AIR_MARGIN, AIR_BELOW + AIR_ABOVE, AREA.size.y + 2.0 * AIR_MARGIN))
	builder.room(&"outside", [air] as Array[AABB], Color(0, 0, 0, 0), true)
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	var bake: PlaceBakeKnobs = PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, problems)
	var props: PlaceKitPropKnobs = PlaceKitPropKnobs.read_file(PlaceKitPropKnobs.FILE, problems)
	var scale: PlaceScaleGivers = PlaceScaleGivers.read_file(PlaceScaleGivers.FILE, problems)
	var shapes: Array[PlaceTerrainShape] = []
	if knobs != null:
		shapes = PlaceHeightField.shapes_from_layout(layout, knobs, builder.seed_for, problems)
	for line: String in problems:
		builder.add_problem("prop_proving: %s" % line)
	if not problems.is_empty():
		return
	field = PlaceHeightField.new(shapes, knobs, BASE, builder.seed_for)
	builder.terrain(SHADER, GROUND_NAME, field, AREA, budgets, bake.cell_size, [] as Array[PackedVector2Array],
			layout.knob(&"sun_yaw"))
	var near: PlaceKitPiece.Detail = PlaceKitPiece.Detail.NEAR
	var well: PlaceWell = PlaceWell.new(props, scale, budgets, knobs)
	for row: PlaceLayout.MarkRow in layout.marks():
		if str(row.meta.get(PROP, "")) != WELL:
			continue
		var frame: Transform3D = row.transform
		frame.origin.y = field.height(frame.origin.x, frame.origin.z)
		if well.build(builder, frame, _sizes(row.meta), near, row.name) > 0:
			shafts[row.name] = well.last_outline()
			shaft_levels[row.name] = Vector2(well.last_foot(), well.last_water())
			frames[row.name] = frame
	var ground: PlaceCoverGround = PlaceCoverGround.new(builder.triangles())
	var pieces: Dictionary[String, PlaceKitPiece] = {CART: PlaceCart.new(props, scale, budgets),
			CRATE: PlaceCrate.new(props, scale, budgets), SHRINE: PlaceShrine.new(props, scale, budgets)}
	for row: PlaceLayout.MarkRow in layout.marks():
		var prop: String = str(row.meta.get(PROP, ""))
		if prop == "" or prop == WELL:
			continue
		if not pieces.has(prop):
			builder.add_problem("prop_proving: mark '%s': prop '%s' is not a prop of the kit" % [row.name, prop])
			continue
		var frame: Transform3D = row.transform
		frame.origin.y = field.height(frame.origin.x, frame.origin.z)
		var params: Dictionary = _sizes(row.meta)
		for key: String in [BROKEN, COUNT]:
			if row.meta.has(key):
				params[key] = row.meta[key]
		if pieces[prop].build(builder, frame, params, near, row.name) > 0:
			frames[row.name] = frame
	var fence: PlaceFence = PlaceFence.new(props, scale, budgets)
	for line_name: StringName in layout.line_names():
		var meta: Dictionary = layout.line_meta(line_name)
		if not meta.has(FENCE):
			continue
		var refusal: String = PlaceKitPiece.scale_refusal(&"fence", line_name, _sizes(meta))
		if str(meta[FENCE]) != FENCE_FORM or refusal != "":
			builder.add_problem(refusal if refusal != "" else "prop_proving: line '%s': fence '%s' is not '%s'"
					% [line_name, meta[FENCE], FENCE_FORM])
			continue
		fence.fence(builder, line_name, layout.line(line_name), float(meta.get(BROKEN, 0.0)), ground)


# The settings of `meta` no scale-giver takes, for the kit to refuse by name.
func _sizes(meta: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for key: String in PlaceKitPiece.SCALE_PARAMS:
		if meta.has(key):
			out[key] = meta[key]
	return out
