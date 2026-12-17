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
## The params the test kind needs, each a number above 0.
const TEST_PARAMS: Array[String] = ["height", "stem_radius", "stem_sides", "cards", "card_width", "card_height"]

## The plant's kind: a key of `cards_per_plant_max` in `place_kit_budgets.json`.
var kind: StringName = &""
## The plant's name, its own in the place: its seed is `seed_for(name)`.
var name: StringName = &""
## The kind's parameters, plain values only.
var params: Dictionary = {}


## Makes the spec of plant `plant_name` of `plant_kind` with `plant_params`.
func _init(plant_kind: StringName = &"", plant_name: StringName = &"", plant_params: Dictionary = {}) -> void:
	kind = plant_kind
	name = plant_name
	params = plant_params


## Builds the plant `spec` with `builder`, placed by `frame` (its foot at the origin, growing along
## the frame's y). Returns how many triangles it made; 0 when the builder refused the plant, the
## kind is unknown or a param is bad, each a line in `builder.check()` naming the plant.
static func plant(builder: PlaceBuilder, frame: Transform3D, spec: PlacePlantSpec) -> int:
	if not builder.plant(spec.name, spec.kind):
		return 0
	var made: int = 0
	if spec.kind == KIND_TEST:
		made = _test_plant(builder, frame, spec)
	else:
		builder.add_problem("plant '%s': '%s' is not a plant kind" % [spec.name, spec.kind])
	builder.end_plant()
	return made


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
## its kind's `cards_per_plant_max`, naming the plant, and one for each cell of `cell_size` metres
## with more cards than `cards_per_cell_max`, naming the cell. Empty when every count is in budget.
static func budget_lines(triangles: Array[BuilderTriangle], names: Array[StringName], kinds: Array[StringName],
		budgets: PlaceKitBudgets, cell_size: float) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var counts: PackedInt32Array = cards_per_plant(triangles, names.size())
	for i: int in names.size():
		var line: String = budgets.plant_over(kinds[i], names[i], counts[i])
		if line != "":
			out.append(line)
	var cells: Dictionary[Vector2i, int] = cards_per_cell(triangles, cell_size)
	var keys: Array[Vector2i] = cells.keys()
	keys.sort()
	for cell: Vector2i in keys:
		if cells[cell] > budgets.cards_per_cell_max():
			out.append("cell (%d, %d): %d cards, over cards_per_cell_max of %d" % [cell.x, cell.y, cells[cell],
					budgets.cards_per_cell_max()])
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
