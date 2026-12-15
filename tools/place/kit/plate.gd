## The kit's pressure plate (place pipeline story 051): an iron slab standing proud of a low kerb,
## sinking `plate_sink` under weight until its top is flush with the kerb's. It is a trigger: its
## placement's settings name the parts it drives and its mode, `hold` (lead ruling 1).
##
## The kerb is the place's (built in the tile and ground current before); the slab is built as a part
## (mover style) at rest, up: `piece_name` is the part's placement id, of kind `PART_KIND`. It records
## its pose `DOWN` (`PlaceBuilder.pose`, story 050 lead ruling 1), `plate_sink` down the frame's y,
## and declares that as its travel. Its top is walked as `plate_ground`, never a `cannot_stand` kind
## (lead ruling 5; the builder refuses a kind not in the list, and the part bake fails a refused
## one). The slab stands `plate_gap` clear of the kerb round it and of the ground under it when down,
## so it sinks clear.
##
## It stands in `frame`: its origin on the ground under the slab's middle, x across, y up. It stands
## on the place's own ground. `params`: `width` and `depth` (the slab's top, metres), `drives` (an
## array of `{"part": <part id>, "pose": <pose name>}`, the pose each driven part takes while the plate
## is held down; default none), `shader` (default `DEFAULT_SHADER`). It declares the trigger
## (`PlaceBuilder.trigger`) with settings `{"drives": ..., "mode": "hold"}`. Every figure is a field
## of `place_kit_mechanism_knobs.json` (`PlaceKitMechanismKnobs`); the slab takes `iron_tile`, and
## the tile and ground current before are current after. Refused, by a line in `builder.check()`: no
## width or depth.
class_name PlaceKitPlate
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"plate"
## The part's lasting-thing kind, as `ids.txt` lists it.
const PART_KIND: StringName = &"plate"
## The slab's pose under weight.
const DOWN: StringName = &"down"
## The plate's one mode: the driven parts hold their pose while it is held down.
const MODE: String = "hold"

var _knobs: PlaceKitMechanismKnobs = null
var _top: float = 0.0


## Makes a plate laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitMechanismKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Builds a plate, part `part_id`, with `builder` in `frame` sized by `params`, at NEAR: the call a
## place script makes, the id first so the part id check reads it (`PartIdScan`, lead ruling 6).
## Returns how many triangles it made.
func plate(part_id: String, builder: PlaceBuilder, frame: Transform3D, params: Dictionary) -> int:
	return build(builder, frame, params, Detail.NEAR, StringName(part_id))


## Returns the last slab's top over its ground at rest, metres.
func last_top() -> float:
	return _top


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitMechanismKnobs = _knobs
	var width: float = float(params.get("width", 0.0))
	var depth: float = float(params.get("depth", 0.0))
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	if width <= 0.0 or depth <= 0.0:
		builder.add_problem("kit plate '%s': a %.2f m by %.2f m slab has no top" % [piece_name, width, depth])
		return 0
	var top: float = k.plate_thick + k.plate_sink + k.plate_gap
	var kerb_top: float = top - k.plate_sink
	var hw: float = width * 0.5 + k.plate_gap
	var hd: float = depth * 0.5 + k.plate_gap
	var c: float = k.plate_kerb
	var made: int = 0
	for z0: float in [-hd - c, hd]:
		made += PlaceKitIron.block(builder, shader, frame, Vector3(-hw - c, 0.0, z0), Vector3(hw + c, kerb_top, z0 + c),
				k.face_step)
	for x0: float in [-hw - c, hw]:
		made += PlaceKitIron.block(builder, shader, frame, Vector3(x0, 0.0, -hd), Vector3(x0 + c, kerb_top, hd), k.face_step)
	var kept_tile: String = builder.current_tile()
	var kept_ground: StringName = builder.current_ground()
	builder.part(String(piece_name), PART_KIND)
	var sink: Vector3 = -frame.basis.y.normalized() * k.plate_sink
	builder.travel(sink)
	builder.move_seconds(_knobs.plate_seconds)
	builder.pose(String(piece_name), DOWN, Transform3D(Basis.IDENTITY, sink))
	builder.tile(k.iron_tile)
	builder.ground(StringName(k.plate_ground))
	made += PlaceKitIron.block(builder, shader, frame, Vector3(-width * 0.5, top - k.plate_thick, -depth * 0.5),
			Vector3(width * 0.5, top, depth * 0.5), k.face_step)
	builder.tile(kept_tile)
	if kept_ground != &"":
		builder.ground(kept_ground)
	builder.end_part()
	builder.trigger(String(piece_name), PART_KIND, frame, {"drives": _drives(params), "mode": MODE})
	_top = top
	return made


# The `drives` of `params`, a deep copy; none when it gives none.
static func _drives(params: Dictionary) -> Array:
	var drives: Variant = params.get("drives", [])
	return (drives as Array).duplicate(true) if drives is Array else [drives]
