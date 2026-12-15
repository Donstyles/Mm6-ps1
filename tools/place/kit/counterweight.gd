## The kit's counterweight (place pipeline story 051): an iron block in a three-walled shaft,
## falling as its partner (a lift) rises. It is a trigger: its placement's settings name its partner
## and pair its poses with the partner's (lead ruling 4), and the bake checks that each pair's
## heights sum to the same within `pair_tolerance`.
##
## The shaft is the place's (built in the tile current before); the block is built as a part (mover
## style) at rest, up: `piece_name` is the part's placement id, of kind `PART_KIND`. It records its
## pose `DOWN` (`PlaceBuilder.pose`, story 050 lead ruling 1), `drop` down the frame's y, and
## declares that as its travel. Its rest pairs with the partner's `rest`, its `DOWN` with the
## partner's `partner_pose`, so a drop equal to the partner's climb keeps the sums equal. The shaft
## leaves `weight_gap` clear round the block on its three walled sides and under it when down; its
## front is open.
##
## It stands in `frame`: its origin on the ground under the block's middle, x across, y up, z out
## through its open front. It stands on the place's own ground. `params`: `width`, `depth` and
## `height` (the block, metres), `drop` (metres), `partner` (the partner's part id), `partner_pose`
## (default `up`), `shader` (default `DEFAULT_SHADER`). It declares the trigger
## (`PlaceBuilder.trigger`) with settings `{"drives": [{"part": partner, "pose": partner_pose}],
## "mode": "follow", "partner": partner, "pairs": {"rest": "rest", "down": partner_pose}}`. Every
## figure is a field of `place_kit_mechanism_knobs.json` (`PlaceKitMechanismKnobs`); the block takes
## `iron_tile`, and the tile current before is current after. Refused, by a line in
## `builder.check()`: no block, no drop or no partner.
class_name PlaceKitCounterweight
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"counterweight"
## The part's lasting-thing kind, as `ids.txt` lists it.
const PART_KIND: StringName = &"counterweight"
## The block's fallen pose.
const DOWN: StringName = &"down"
## The counterweight's one mode: it follows its partner.
const MODE: String = "follow"
## The partner's pose a counterweight pairs with its `DOWN` when `params` names none.
const DEFAULT_PARTNER_POSE: String = "up"

var _knobs: PlaceKitMechanismKnobs = null


## Makes a counterweight laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitMechanismKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Builds a counterweight, part `part_id`, with `builder` in `frame` sized by `params`, at NEAR: the
## call a place script makes, the id first so the part id check reads it (`PartIdScan`, lead ruling
## 6). Returns how many triangles it made.
func counterweight(part_id: String, builder: PlaceBuilder, frame: Transform3D, params: Dictionary) -> int:
	return build(builder, frame, params, Detail.NEAR, StringName(part_id))


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitMechanismKnobs = _knobs
	var width: float = float(params.get("width", 0.0))
	var depth: float = float(params.get("depth", 0.0))
	var height: float = float(params.get("height", 0.0))
	var drop: float = float(params.get("drop", 0.0))
	var partner: String = str(params.get("partner", ""))
	var partner_pose: String = str(params.get("partner_pose", DEFAULT_PARTNER_POSE))
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	if width <= 0.0 or depth <= 0.0 or height <= 0.0 or drop <= 0.0 or partner.is_empty():
		builder.add_problem("kit counterweight '%s': a %.2f by %.2f by %.2f m block dropping %.2f m with partner '%s' cannot be laid"
				% [piece_name, width, depth, height, drop, partner])
		return 0
	var g: float = k.weight_gap
	var s: float = k.shaft_wall
	var hw: float = width * 0.5 + g
	var hd: float = depth * 0.5 + g
	var bottom: float = g + drop
	var top: float = bottom + height + k.weight_head
	var made: int = 0
	made += PlaceKitIron.block(builder, shader, frame, Vector3(-hw - s, 0.0, -hd - s), Vector3(hw + s, top, -hd), k.face_step)
	for x0: float in [-hw - s, hw]:
		made += PlaceKitIron.block(builder, shader, frame, Vector3(x0, 0.0, -hd), Vector3(x0 + s, top, hd), k.face_step)
	var kept_tile: String = builder.current_tile()
	builder.part(String(piece_name), PART_KIND)
	var fall: Vector3 = -frame.basis.y.normalized() * drop
	builder.travel(fall)
	builder.move_seconds(_knobs.weight_seconds)
	builder.pose(String(piece_name), DOWN, Transform3D(Basis.IDENTITY, fall))
	builder.tile(k.iron_tile)
	made += PlaceKitIron.block(builder, shader, frame, Vector3(-width * 0.5, bottom, -depth * 0.5),
			Vector3(width * 0.5, bottom + height, depth * 0.5), k.face_step)
	builder.tile(kept_tile)
	builder.end_part()
	builder.trigger(String(piece_name), PART_KIND, frame, {
		"drives": [{"part": partner, "pose": partner_pose}],
		"mode": MODE,
		"partner": partner,
		"pairs": {String(PlacePart.REST): String(PlacePart.REST), String(DOWN): partner_pose},
	})
	return made
