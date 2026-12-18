## The kit's crates (place pipeline story 036 lead rulings 3 and 5): a stack of 1 to 4 timber
## boxes, each `PlaceScaleGivers.crate_edge` (0.8 m) on every edge and never scaled.
##
## It stands in `frame`: its origin on the ground under the stack's middle, y up. `params`:
## `count` (1 to 4; drawn by seed when left out), and nothing else; a size is refused
## (`PlaceKitPiece.scale_refusal`). One or two crates stand one on the other; three and four stand
## two side by side along the frame's x with the rest on top. Each crate is turned about the
## upright by seed up to `turn_max` degrees and shifted up to `shift_max`, the lowest sunk `sink`
## into the ground. Every face collides. Each crate is held to the `crate` budget row and the stack
## to `crate_stack`. Chance comes from `builder.seed_for(piece_name)`: one seed, one stack.
##
## Example:
## ```
## var crates := PlaceCrate.new(props, scale, budgets)
## crates.build(builder, Transform3D(Basis(), foot), {"count": 3}, PlaceKitPiece.Detail.NEAR, &"yard_crates")
## ```
class_name PlaceCrate
extends PlaceKitPiece

## The budget rows: the stack's and one crate's.
const KIND: StringName = &"crate_stack"
const CRATE_KIND: StringName = &"crate"
## The most crates in a stack.
const MOST: int = 4
## What a crate sounds like struck: its ground kind.
const GROUND: StringName = &"wood"

var _knobs: PlaceKitPropKnobs = null
var _scale: PlaceScaleGivers = null
var _last_frames: Array[Transform3D] = []


## Makes crates from the figures `knobs`, at `scale`'s edge, held to `budgets`.
func _init(knobs: PlaceKitPropKnobs, scale: PlaceScaleGivers, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs
	_scale = scale


## Returns the budget row: `crate_stack`.
func kind() -> StringName:
	return KIND


## Returns the scale-giver: `crate`.
func scale_giver() -> StringName:
	return CRATE_KIND


## Returns each crate of the last stack built: the frame at its middle, its axes its edges'.
func last_frames() -> Array[Transform3D]:
	return _last_frames


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var row: PlaceKitPropKnobs.Row = _knobs.rows[PlaceKitPropKnobs.CRATE]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = builder.seed_for(piece_name)
	var drawn: int = 1 + rng.randi() % MOST
	var count: int = int(params.get("count", drawn))
	if count < 1 or count > MOST:
		builder.add_problem("kit crate '%s': count is %d, outside 1 to %d" % [piece_name, count, MOST])
		return 0
	var edge: float = _scale.crate_edge
	var half: Vector3 = Vector3.ONE * edge * 0.5
	var beside: float = (edge + row.n(&"gap")) * 0.5 if count > 2 else 0.0
	var upright: Transform3D = Transform3D(Basis(), frame.origin) * Transform3D(Basis(Vector3.UP,
			atan2(-frame.basis.x.z, frame.basis.x.x)), Vector3.ZERO)
	var kept_tile: String = builder.current_tile()
	var kept_ground: StringName = builder.current_ground()
	builder.tile(row.path(&"tile"))
	builder.ground(GROUND)
	_last_frames = []
	var made: int = 0
	for i: int in count:
		var turn: float = deg_to_rad((rng.randf() * 2.0 - 1.0) * row.n(&"turn_max"))
		var shift: Vector2 = Vector2(rng.randf() * 2.0 - 1.0, rng.randf() * 2.0 - 1.0) * row.n(&"shift_max")
		var level: int = i if count <= 2 else i / 2
		var side: float = 0.0 if count <= 2 else (-1.0 if i % 2 == 0 else 1.0)
		if count == 3 and i == 2:
			side = 0.0
		var middle: Vector3 = Vector3(side * beside + shift.x, edge * (float(level) + 0.5) - row.n(&"sink"), shift.y)
		var own: Transform3D = upright * Transform3D(Basis(Vector3.UP, turn), middle)
		var one: int = PlaceKitPropShapes.box(builder, DEFAULT_SHADER, own, -half, half)
		var line: String = _budgets.over(CRATE_KIND, StringName("%s/crate_%d" % [piece_name, i]), one, 1.0)
		if line != "":
			builder.add_problem(line)
		_last_frames.append(own)
		made += one
	builder.tile(kept_tile)
	if kept_ground != &"":
		builder.ground(kept_ground)
	return made
