## The kit's cart (place pipeline story 036 lead rulings 3 and 5): a two-wheeled timber cart with
## shafts, `PlaceScaleGivers.cart_length` (3.0 m) from its tail to its shafts' tips, its bed
## `cart_bed_width` (1.4 m) across and its wheels `cart_wheel_width` (1.1 m) across, never scaled.
##
## It stands in `frame`: its origin on the ground under the axle's middle, x toward the shafts, y
## up. `params`: `broken` (false when left out), and nothing else; a size is refused
## (`PlaceKitPiece.scale_refusal`). The cart rests on its wheels and its shafts' tips, so its own
## frame (`last_pose`) is pitched nose down about the axle. A bed, four boards round it, two shafts
## and an axle, each a true box of timber that collides on every face; two faceted wheels, timber
## discs with an iron tyre (`iron_tile`) round the rim. **Broken**: by seed one wheel is gone and
## the cart lies rolled onto that axle end, and one shaft is tipped outward up to `shaft_tip_max`
## degrees. The draws are made whole or broken, from `builder.seed_for(piece_name)`. Held to the
## `cart` budget row.
##
## Example:
## ```
## var carts := PlaceCart.new(props, scale, budgets)
## carts.build(builder, Transform3D(Basis(), foot), {"broken": true}, PlaceKitPiece.Detail.NEAR, &"old_cart")
## ```
class_name PlaceCart
extends PlaceKitPiece

## The budget row and the scale-giver.
const KIND: StringName = &"cart"
## What a cart sounds like struck: its ground kind.
const GROUND: StringName = &"wood"

var _knobs: PlaceKitPropKnobs = null
var _scale: PlaceScaleGivers = null
var _last_pose: Transform3D = Transform3D.IDENTITY
var _last_wheels: int = 0


## Makes carts from the figures `knobs`, at `scale`'s sizes, held to `budgets`.
func _init(knobs: PlaceKitPropKnobs, scale: PlaceScaleGivers, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs
	_scale = scale


## Returns the budget row: `cart`.
func kind() -> StringName:
	return KIND


## Returns the scale-giver: `cart`.
func scale_giver() -> StringName:
	return KIND


## Returns the last cart's own frame in the place: its origin the axle's middle, x toward the
## shafts, y out of the bed, z along the axle.
func last_pose() -> Transform3D:
	return _last_pose


## Returns how many wheels the last cart has.
func last_wheels() -> int:
	return _last_wheels


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var row: PlaceKitPropKnobs.Row = _knobs.rows[PlaceKitPropKnobs.CART]
	var broken: bool = bool(params.get("broken", false))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = builder.seed_for(piece_name)
	var gone: float = -1.0 if rng.randi() % 2 == 0 else 1.0
	var tipped: float = -1.0 if rng.randi() % 2 == 0 else 1.0
	var tip: float = deg_to_rad((0.4 + 0.6 * rng.randf()) * row.n(&"shaft_tip_max"))
	var radius: float = _scale.cart_wheel_width * 0.5
	var bed_half: float = row.n(&"bed_length") * 0.5
	var wide: float = _scale.cart_bed_width * 0.5
	var axle: float = row.n(&"axle_thick") * 0.5
	var reach: float = wide + row.n(&"axle_over")
	var nose: float = _scale.cart_length - bed_half
	var high: float = radius - row.n(&"wheel_sink")
	var wheel_z: float = reach - row.n(&"wheel_thick") * 0.5
	# Nose down about the axle until the shafts' tips (their under side) rest on the ground.
	var pitch: float = asin(clampf(high / Vector2(nose, axle).length(), 0.0, 1.0)) + atan2(axle, nose)
	var pose: Transform3D = Transform3D(Basis(), Vector3(0.0, high, 0.0)) * Transform3D(Basis(Vector3.BACK, -pitch), Vector3.ZERO)
	if broken:
		# Rolled about the wheel that is left until the bare axle end rests on the ground.
		var span: float = wheel_z + reach
		var roll: float = asin(clampf(high / span, 0.0, 1.0))
		var pivot: Vector3 = Vector3(0.0, high - radius * (1.0 - cos(roll)), -gone * wheel_z)
		pose = Transform3D(Basis(), pivot) * Transform3D(Basis(Vector3.RIGHT, gone * roll), Vector3.ZERO) \
				* Transform3D(Basis(), Vector3(0.0, 0.0, gone * wheel_z)) * Transform3D(Basis(Vector3.BACK, -pitch), Vector3.ZERO)
	var upright: Transform3D = Transform3D(Basis(Vector3.UP, atan2(-frame.basis.x.z, frame.basis.x.x)), frame.origin)
	pose = upright * pose
	_last_pose = pose
	var kept_tile: String = builder.current_tile()
	var kept_ground: StringName = builder.current_ground()
	builder.tile(row.path(&"tile"))
	builder.ground(GROUND)
	var shader: StringName = DEFAULT_SHADER
	var floor_y: float = axle + row.n(&"bed_thick")
	var top: float = floor_y + row.n(&"board_height")
	var board: float = row.n(&"board_thick")
	var made: int = PlaceKitPropShapes.box(builder, shader, pose, Vector3(-bed_half, axle, -wide), Vector3(bed_half, floor_y, wide))
	for s: float in [-1.0, 1.0]:
		made += PlaceKitPropShapes.box(builder, shader, pose, Vector3(-bed_half, floor_y, minf(s * wide, s * (wide - board))),
				Vector3(bed_half, top, maxf(s * wide, s * (wide - board))))
		made += PlaceKitPropShapes.box(builder, shader, pose, Vector3(minf(s * bed_half, s * (bed_half - board)), floor_y, -wide + board),
				Vector3(maxf(s * bed_half, s * (bed_half - board)), top, wide - board))
		var shaft: float = row.n(&"shaft_thick")
		var root: Transform3D = pose * Transform3D(Basis(), Vector3(bed_half, axle, s * (wide - shaft * 0.5)))
		if broken and s == tipped:
			root = root * Transform3D(Basis(Vector3.UP, -s * tip), Vector3.ZERO)
		made += PlaceKitPropShapes.box(builder, shader, root, Vector3(0.0, 0.0, -shaft * 0.5),
				Vector3(nose - bed_half, shaft, shaft * 0.5))
	made += PlaceKitPropShapes.box(builder, shader, pose, Vector3(-axle, -axle, -reach), Vector3(axle, axle, reach))
	_last_wheels = 0
	for s: float in [-1.0, 1.0]:
		if broken and s == gone:
			continue
		made += _wheel(builder, pose, s * wheel_z, radius, row)
		_last_wheels += 1
	builder.tile(kept_tile)
	if kept_ground != &"":
		builder.ground(kept_ground)
	return made


# One wheel about the axle at `z` along it: two timber discs fanned from the hub and an iron tyre.
func _wheel(builder: PlaceBuilder, pose: Transform3D, z: float, radius: float, row: PlaceKitPropKnobs.Row) -> int:
	var sides: int = row.whole(&"wheel_sides")
	var half: float = row.n(&"wheel_thick") * 0.5
	var near: PackedVector3Array = PlaceKitPropShapes.ring(pose, Vector3(0.0, 0.0, z - half), radius, sides)
	var far: PackedVector3Array = PlaceKitPropShapes.ring(pose, Vector3(0.0, 0.0, z + half), radius, sides)
	var hub_near: Vector3 = pose * Vector3(0.0, 0.0, z - half)
	var hub_far: Vector3 = pose * Vector3(0.0, 0.0, z + half)
	var made: int = 0
	for k: int in sides:
		var next: int = (k + 1) % sides
		made += builder.tri(DEFAULT_SHADER, hub_near, near[k], near[next], -pose.basis.z)
		made += builder.tri(DEFAULT_SHADER, hub_far, far[k], far[next], pose.basis.z)
	var timber: String = builder.current_tile()
	builder.tile(row.path(&"iron_tile"))
	for k: int in sides:
		var next: int = (k + 1) % sides
		made += builder.quad(DEFAULT_SHADER, near[k], near[next], far[next], far[k], (near[k] + near[next]) * 0.5 - hub_near)
	builder.tile(timber)
	return made
