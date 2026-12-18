## One plant to build (place pipeline story 031 lead ruling 1): its `kind`, its `name` and its
## `params`. A plant builder is called as `PlacePlantSpec.plant(builder, frame, spec)`: it opens
## `builder.plant(name, kind)`, builds the kind with the builder's own shape calls and `card`, and
## closes with `builder.end_plant()`, so the builder knows which triangles and cards are the plant's.
## Its chance comes from `builder.seed_for(name)` and nowhere else, so one name under one place seed
## builds the same vertices every time and another name builds others (ruling 6).
##
## **Cards.** A plant's cards go through `builder.card` with `PlaceShaderTable.CUTOUT`, cut at a
## threshold; any other shader is refused by the builder, naming the plant (ruling 2). Never
## `MultiMesh` (ADR-0001). `budget_lines` holds each plant to its kind's `cards_per_plant_max` and
## each bake cell to `cards_per_cell_max` (`PlaceKitBudgets`, ruling 3); `PlacePlantStep` fails the
## bake by its lines.
##
## **Kinds.** This story ships one plain kind, `test`: a straight stem (a tube that collides with
## nothing) and a few cards about it. Its `params`, all required: `height` and `stem_radius` in
## metres, `stem_sides` (3 or more), `cards` (how many), `card_width` and `card_height` in metres.
## Stories 032 to 034 add the real kinds to `plant`.
##
## **Trees** (story 032). `broadleaf` and `birch` (`PlaceTreeBroadleaf`, `PlaceTreeBirch`, their
## shared parts in `PlaceTreeParts`) take `height` in metres, `spread` in metres across the crown
## and `density` from above 0 to 1. A tree's size follows from its height, and the builder is given
## its sized kind (`PlaceKitBudgets.sized_kind`, `"birch.small"`), so `budget_lines` holds its cards
## to its kind and size and its triangles, cards among them, to its size's `triangles_per_tree_max`.
## `ground`, a callable `(x, z) -> y` the place script hands in (a `PlaceHeightField.height`), is
## the ground its base is snapped to by the marks' rule; left invalid, the tree stands at its frame.
## `tree` builds one and returns its shape.
##
## **Firs, pines and bare trees** (story 033). `fir` (`height`, `spread`, `tiers`), `pine` (`height`,
## `spread`) and `bare` (`height`, `spread`, `depth`, `thorns`) are `PlaceTreeFir`, `PlaceTreePine`
## and `PlaceTreeBare`; a fir and a pine are budgeted by their height's size, a bare tree by its
## depth (`bare.depth5`). Each has a far form for distant layers, its own kind `fir.far`, `pine.far`
## or `bare.far` (`height`, `spread`): one or two crossed cards with a silhouette tile. `wood`
## builds any of them and returns its shape.
##
## **Ground cover** (story 034). `bush`, `grass_clump`, `reed_bed`, `flowers` and `lily_pads`
## (`PlaceGroundCover`, `PlaceLilyPads`) are regions, each one plant by name: `region` (a polygon in
## x and z) and `density` a square metre; the frame is not read. A region is held an item by the
## budgets' `cover` rows and not by `cards_per_plant_max`; `budget_lines` names the regions of a
## cell over `cards_per_cell_max` beside the cell's own line.
##
## Example:
## ```
## var spec := PlacePlantSpec.new(&"test", &"yard_bush_1", {"height": 1.2, "stem_radius": 0.04,
##		"stem_sides": 5, "cards": 6, "card_width": 0.5, "card_height": 0.4})
## PlacePlantSpec.plant(builder, Transform3D(Basis(), Vector3(4, 0, 9)), spec)
## ```
class_name PlacePlantSpec
extends RefCounted

## The plain kind this story ships to prove the contract.
const KIND_TEST: StringName = &"test"
## The shader the test kind's stem is drawn with (ADR-0002's baked environment shader).
const STEM_SHADER: StringName = &"spatial_env_baked"
## The builder call that makes a card: how a card's triangles are told from a mesh's.
const CARD_CALL: StringName = &"card"
## The tree kinds of story 032.
const KIND_BROADLEAF: StringName = &"broadleaf"
const KIND_BIRCH: StringName = &"birch"
## The kinds of story 033: firs, pines, bare trees and the far form of each.
const WOOD_KINDS: Array[StringName] = [&"fir", &"pine", &"bare", &"fir.far", &"pine.far", &"bare.far"]
## The params the test kind needs, each a number above 0.
const TEST_PARAMS: Array[String] = ["height", "stem_radius", "stem_sides", "cards", "card_width", "card_height"]

## The plant's kind: a key of `cards_per_plant_max` in `place_kit_budgets.json`.
var kind: StringName = &""
## The plant's name, its own in the place: its seed is `seed_for(name)`.
var name: StringName = &""
## The kind's parameters, plain values only.
var params: Dictionary = {}
## A tree's ground: a callable `(x, z) -> y` in the place's space, or invalid for none.
var ground: Callable = Callable()


## Makes the spec of plant `plant_name` of `plant_kind` with `plant_params`.
func _init(plant_kind: StringName = &"", plant_name: StringName = &"", plant_params: Dictionary = {}) -> void:
	kind = plant_kind
	name = plant_name
	params = plant_params


## Builds the plant `spec` with `builder`, placed by `frame` (its foot at the origin, growing along
## the frame's y). Returns how many triangles it made; 0 when the builder refused the plant, the
## kind is unknown or a param is bad, each a line in `builder.check()` naming the plant.
static func plant(builder: PlaceBuilder, frame: Transform3D, spec: PlacePlantSpec) -> int:
	if spec.kind == KIND_BROADLEAF or spec.kind == KIND_BIRCH:
		var shape: PlaceTreeParts.Shape = tree(builder, frame, spec)
		return shape.triangles if shape != null else 0
	if WOOD_KINDS.has(spec.kind):
		var shape: PlaceTreeParts.Shape = wood(builder, frame, spec)
		return shape.triangles if shape != null else 0
	if PlaceKitCoverKnobs.KINDS.has(spec.kind):
		var laid: PlaceGroundCover.Laid = PlaceGroundCover.plant(builder, spec.name, spec.kind, spec.params)
		return laid.triangles if laid != null else 0
	if not builder.plant(spec.name, spec.kind):
		return 0
	var made: int = 0
	if spec.kind == KIND_TEST:
		made = _test_plant(builder, frame, spec)
	else:
		builder.add_problem("plant '%s': '%s' is not a plant kind" % [spec.name, spec.kind])
	builder.end_plant()
	return made


## Builds the tree `spec` (kind `broadleaf` or `birch`) with `builder` at `frame`, inside its own
## `builder.plant` ... `end_plant` under its sized kind. Returns its shape; null when the builder
## refused the plant, a figures file is bad, the kind is no tree or a param is bad, each a line in
## `builder.check()`.
static func tree(builder: PlaceBuilder, frame: Transform3D, spec: PlacePlantSpec) -> PlaceTreeParts.Shape:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitTreeKnobs = PlaceKitTreeKnobs.read_file(PlaceKitTreeKnobs.FILE, problems)
	var marks: PlaceMarkKnobs = PlaceMarkKnobs.read_file(PlaceMarkKnobs.FILE, problems)
	for line: String in problems:
		builder.add_problem("plant '%s' (%s): %s" % [spec.name, spec.kind, line])
	var size: StringName = &""
	if knobs != null and (typeof(spec.params.get("height")) == TYPE_FLOAT or typeof(spec.params.get("height")) == TYPE_INT):
		size = knobs.size_for(float(spec.params["height"]))
	if not builder.plant(spec.name, PlaceKitBudgets.sized_kind(spec.kind, size) if size != &"" else spec.kind):
		return null
	var shape: PlaceTreeParts.Shape = null
	if knobs != null and marks != null:
		if spec.kind == KIND_BROADLEAF:
			shape = PlaceTreeBroadleaf.build(builder, frame, spec.name, spec.params, spec.ground, knobs, marks)
		elif spec.kind == KIND_BIRCH:
			shape = PlaceTreeBirch.build(builder, frame, spec.name, spec.params, spec.ground, knobs, marks)
		else:
			builder.add_problem("plant '%s': '%s' is not a kind of tree" % [spec.name, spec.kind])
	builder.end_plant()
	return shape


## Builds the fir, pine or bare tree `spec`, or the far form of one (`WOOD_KINDS`), with `builder`
## at `frame`, inside its own `builder.plant` ... `end_plant` under its budget kind: the kind and
## its height's size, a bare tree's depth, or the far kind itself. Returns its shape; null when the
## builder refused the plant, a figures file is bad or a param is bad, each a line in `builder.check()`.
static func wood(builder: PlaceBuilder, frame: Transform3D, spec: PlacePlantSpec) -> PlaceTreeParts.Shape:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitTreeKnobs = PlaceKitTreeKnobs.read_file(PlaceKitTreeKnobs.FILE, problems)
	var figures: PlaceKitWoodKnobs = PlaceKitWoodKnobs.read_file(PlaceKitTreeKnobs.FILE, problems)
	var marks: PlaceMarkKnobs = PlaceMarkKnobs.read_file(PlaceMarkKnobs.FILE, problems)
	for line: String in problems:
		builder.add_problem("plant '%s' (%s): %s" % [spec.name, spec.kind, line])
	var budget_kind: StringName = spec.kind
	var number: Variant = spec.params.get("depth" if spec.kind == PlaceTreeBare.KIND else "height")
	if knobs != null and (typeof(number) == TYPE_FLOAT or typeof(number) == TYPE_INT):
		if spec.kind == PlaceTreeBare.KIND:
			budget_kind = PlaceKitBudgets.sized_kind(spec.kind, StringName(PlaceTreeBare.DEPTH_SIZE % int(number)))
		elif (spec.kind == PlaceTreeFir.KIND or spec.kind == PlaceTreePine.KIND) and knobs.size_for(float(number)) != &"":
			budget_kind = PlaceKitBudgets.sized_kind(spec.kind, knobs.size_for(float(number)))
	if not builder.plant(spec.name, budget_kind):
		return null
	var shape: PlaceTreeParts.Shape = null
	if knobs != null and figures != null and marks != null:
		match spec.kind:
			PlaceTreeFir.KIND:
				shape = PlaceTreeFir.build(builder, frame, spec.name, spec.params, spec.ground, knobs, figures, marks)
			PlaceTreePine.KIND:
				shape = PlaceTreePine.build(builder, frame, spec.name, spec.params, spec.ground, knobs, figures, marks)
			PlaceTreeBare.KIND:
				shape = PlaceTreeBare.build(builder, frame, spec.name, spec.params, spec.ground, knobs, figures, marks)
			PlaceTreeFir.KIND_FAR:
				shape = PlaceTreeFir.build_far(builder, frame, spec.name, spec.params, spec.ground, figures, marks)
			PlaceTreePine.KIND_FAR:
				shape = PlaceTreePine.build_far(builder, frame, spec.name, spec.params, spec.ground, knobs, figures, marks)
			PlaceTreeBare.KIND_FAR:
				shape = PlaceTreeBare.build_far(builder, frame, spec.name, spec.params, spec.ground, figures, marks)
	builder.end_plant()
	return shape


## Returns how many triangles each plant of `triangles` made, cards among them, beside
## `PlaceBuilder.plant_names()` (`plants` is how many there are).
static func triangles_per_plant(triangles: Array[BuilderTriangle], plants: int) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	out.resize(plants)
	for t: BuilderTriangle in triangles:
		if t.plant >= 0 and t.plant < plants:
			out[t.plant] += 1
	return out


## Returns how many cards each plant of `triangles` made, beside `PlaceBuilder.plant_names()`
## (`plants` is how many there are): a card is one `card` call, two triangles.
static func cards_per_plant(triangles: Array[BuilderTriangle], plants: int) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	out.resize(plants)
	var last_call: int = -1
	for t: BuilderTriangle in triangles:
		if t.call_name != CARD_CALL or t.call_number == last_call:
			continue
		last_call = t.call_number
		if t.plant >= 0 and t.plant < plants:
			out[t.plant] += 1
	return out


## Returns how many cards stand in each bake cell of `cell_size` metres: every card, a plant's or
## not, counted in the cell its first triangle's middle lies in.
static func cards_per_cell(triangles: Array[BuilderTriangle], cell_size: float) -> Dictionary[Vector2i, int]:
	var out: Dictionary[Vector2i, int] = {}
	var last_call: int = -1
	for t: BuilderTriangle in triangles:
		if t.call_name != CARD_CALL or t.call_number == last_call:
			continue
		last_call = t.call_number
		var mid: Vector3 = t.middle()
		var cell: Vector2i = Vector2i(floori(mid.x / cell_size), floori(mid.z / cell_size))
		out[cell] = out.get(cell, 0) + 1
	return out


## Returns one line for each plant of `names` (its kind beside it in `kinds`) with more cards than
## its kind's `cards_per_plant_max`, naming the plant, one for each sized tree with more triangles
## than its size's `triangles_per_tree_max` (story 032), and one for each cell of `cell_size` metres
## with more cards than `cards_per_cell_max`, naming the cell. Empty when every count is in budget.
static func budget_lines(triangles: Array[BuilderTriangle], names: Array[StringName], kinds: Array[StringName],
		budgets: PlaceKitBudgets, cell_size: float) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var counts: PackedInt32Array = cards_per_plant(triangles, names.size())
	for i: int in names.size():
		if budgets.is_cover(kinds[i]):
			continue
		var line: String = budgets.plant_over(kinds[i], names[i], counts[i])
		if line != "":
			out.append(line)
	var made: PackedInt32Array = triangles_per_plant(triangles, names.size())
	for i: int in names.size():
		var line: String = budgets.tree_over(kinds[i], names[i], made[i])
		if line != "":
			out.append(line)
	var cells: Dictionary[Vector2i, int] = cards_per_cell(triangles, cell_size)
	var keys: Array[Vector2i] = cells.keys()
	keys.sort()
	for cell: Vector2i in keys:
		if cells[cell] > budgets.cards_per_cell_max():
			out.append("cell (%d, %d): %d cards, over cards_per_cell_max of %d" % [cell.x, cell.y, cells[cell],
					budgets.cards_per_cell_max()])
			out.append_array(PlaceGroundCover.cell_lines(triangles, names, kinds, budgets, cell_size, cell))
	return out


# The test kind: a stem up the frame's y and `cards` cards about it, each turned and lifted by the
# plant's own seed.
static func _test_plant(builder: PlaceBuilder, frame: Transform3D, spec: PlacePlantSpec) -> int:
	for field: String in TEST_PARAMS:
		var value: Variant = spec.params.get(field)
		if (typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT) or float(value) <= 0.0:
			builder.add_problem("plant '%s' (%s): param '%s' is missing or not a number above 0" % [spec.name, spec.kind, field])
			return 0
	var height: float = float(spec.params["height"])
	var radius: float = float(spec.params["stem_radius"])
	var half_width: float = float(spec.params["card_width"]) * 0.5
	var card_height: float = float(spec.params["card_height"])
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = builder.seed_for(spec.name)
	var made: int = builder.tube_path(STEM_SHADER, PackedVector3Array([frame.origin, frame * Vector3(0.0, height, 0.0)]),
			PackedFloat32Array([radius, radius]), int(spec.params["stem_sides"]), true, false, false)
	for i: int in int(spec.params["cards"]):
		var turn: float = rng.randf() * TAU
		var lift: float = rng.randf() * height
		var right: Vector3 = frame.basis * (Vector3(cos(turn), 0.0, sin(turn)) * half_width)
		made += builder.card(PlaceShaderTable.CUTOUT, frame * Vector3(0.0, lift, 0.0), right,
				frame.basis * Vector3(0.0, card_height, 0.0))
	return made
