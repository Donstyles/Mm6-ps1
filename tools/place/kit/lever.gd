## The kit's lever (place pipeline story 051): an iron handle on a pin beside a short post, its ring
## (the art bible's shortcut hardware, Section 3) at the handle's tip `ring_height` over the lever's
## ground in both poses (lead ruling 3). It is a trigger: its placement's settings name the parts it
## drives, its mode (`toggle` or `latch`, lead ruling 1) and its `use_spot`.
##
## The post is the place's (built in the tile current before); the handle and its ring are built as
## a part (mover style) at rest, `OFF`: `piece_name` is the part's placement id, of kind
## `PART_KIND`. At rest the handle leans back (toward -z) by half `lever_throw`; its pose `ON` turns
## it about its pin (the frame's x axis at `lever_pivot`) by `lever_throw`, so it leans forward by
## as much, and the ring stands as high. The handle stands `lever_gap` clear of the post's side, so
## it turns clear of it.
##
## It stands in `frame`: its origin on the ground at the post's foot, x across, y up, z toward the
## one who works it. Its `use_spot` is on the ground `use_reach` out along +z: where Movement's body
## stands to work it, which the bake's `triggers` step fits against the cells' collision. `params`:
## `drives` (an array of `{"part": <part id>, "pose": <pose name>}`, the pose each driven part takes
## when the lever is on; default none), `mode` (default `toggle`), `shader` (default
## `DEFAULT_SHADER`). It declares the trigger (`PlaceBuilder.trigger`) with settings
## `{"drives": ..., "mode": ..., "use_spot": <Vector3 in the place's space>}`. Every figure is a
## field of `place_kit_mechanism_knobs.json` (`PlaceKitMechanismKnobs`); the post and handle take
## `iron_tile`, and the tile current before is current after.
class_name PlaceKitLever
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"lever"
## The part's lasting-thing kind, as `ids.txt` lists it.
const PART_KIND: StringName = &"lever"
## The handle's thrown pose (its rest is off).
const ON: StringName = &"on"
## The mode a lever takes when `params` names none.
const DEFAULT_MODE: String = "toggle"

var _knobs: PlaceKitMechanismKnobs = null
var _ring: Vector3 = Vector3.ZERO
var _use_spot: Vector3 = Vector3.ZERO


## Makes a lever laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitMechanismKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Builds a lever, part `part_id`, with `builder` in `frame` sized by `params`, at NEAR: the call a
## place script makes, the id first so the part id check reads it (`PartIdScan`, lead ruling 6).
## Returns how many triangles it made.
func lever(part_id: String, builder: PlaceBuilder, frame: Transform3D, params: Dictionary) -> int:
	return build(builder, frame, params, Detail.NEAR, StringName(part_id))


## Returns the centre of the last lever's ring at rest, in the place's space.
func last_ring() -> Vector3:
	return _ring


## Returns the last lever's `use_spot`, on its ground, in the place's space.
func last_use_spot() -> Vector3:
	return _use_spot


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitMechanismKnobs = _knobs
	var shader: StringName = StringName(str(params.get("shader", DEFAULT_SHADER)))
	var half: float = k.lever_throw * 0.5
	var lean: float = deg_to_rad(half)
	var reach: float = (k.ring_height - k.lever_pivot) / cos(lean)
	var bar: float = reach - k.ring_radius
	if bar <= k.lever_bar:
		builder.add_problem("kit lever '%s': its handle is %.3f m, too short to hold its ring" % [piece_name, bar])
		return 0
	var p: float = k.lever_post * 0.5
	var kept_tile: String = builder.current_tile()
	builder.tile(k.iron_tile)
	var made: int = PlaceKitIron.block(builder, shader, frame, Vector3(-p, 0.0, -p),
			Vector3(p, k.lever_pivot + k.lever_bar, p), k.face_step)
	var pin: Vector3 = Vector3(0.0, k.lever_pivot, 0.0)
	var x0: float = p + k.lever_gap
	var x1: float = x0 + k.lever_bar
	var handle: Transform3D = frame * Transform3D(Basis(Vector3.RIGHT, -lean), pin)
	var throw: Transform3D = Transform3D(Basis.IDENTITY, pin) * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(k.lever_throw)),
			Vector3.ZERO) * Transform3D(Basis.IDENTITY, -pin)
	builder.part(String(piece_name), PART_KIND)
	builder.move_seconds(_knobs.lever_seconds)
	builder.travel(frame.basis.z.normalized() * 2.0 * reach * sin(lean))
	builder.pose(String(piece_name), ON, frame * throw * frame.affine_inverse())
	var b: float = k.lever_bar * 0.5
	made += PlaceKitIron.block(builder, shader, handle, Vector3(x0, -b, -b), Vector3(x1, bar, b), k.face_step)
	var ring_at: Vector3 = Vector3((x0 + x1) * 0.5, reach, 0.0)
	made += PlaceKitIron.ring(builder, shader, handle, ring_at, k.ring_radius, k.ring_section, roundi(k.ring_sides))
	builder.end_part()
	builder.tile(kept_tile)
	var use_spot: Vector3 = frame * Vector3(0.0, 0.0, k.use_reach)
	var drives: Variant = params.get("drives", [])
	builder.trigger(String(piece_name), PART_KIND, frame, {
		"drives": (drives as Array).duplicate(true) if drives is Array else [drives],
		"mode": str(params.get("mode", DEFAULT_MODE)),
		"use_spot": use_spot,
	})
	_ring = handle * ring_at
	_use_spot = use_spot
	return made
