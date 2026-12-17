## The parts every kit tree is made of (place pipeline story 032 lead ruling 1): a tapered trunk, the
## roots at its foot, the branches of its crown and the leaf cards on their tips, built with the
## builder's `tube_path` and `card` from the figures of `PlaceKitTreeKnobs`. `PlaceTreeBroadleaf` and
## `PlaceTreeBirch` call `build`; story 033's trees reuse it.
##
## **Shape.** The tree stands plumb on its base whatever the ground's slope; `frame` gives where it
## stands and its turn about the vertical. Its size (small, medium, large) follows from `height`.
## The trunk starts `sink` under the base and tapers to its top. Each root starts on the trunk's
## middle line `root_start_min` to `root_start_max` over the base (inside the trunk), meets the
## ground at its knee and ends with `root_buried_share` of its section under the ground (art bible,
## look-test finding 16). Each branch leaves the trunk's middle line inside the crown and carries a
## cluster of at most two crossed leaf cards on its tip, each card's middle within `card_jitter` of
## the tip. Cards face where their seed turns them and never follow the eye.
##
## **On the ground** (ruling 4). `ground` is a callable `(x, z) -> y`, the place's height (a
## `PlaceHeightField.height`). The base is snapped by the marks' rule (story 015): the ground must
## lie no more than `snap_lift` above the frame's origin and no more than `snap_reach` below it, or
## the tree is refused by name. An invalid callable leaves the base at the frame's origin on level ground.
##
## **Collision** (ruling 3). The trunk collides; a branch collides when its radius where it leaves
## the trunk is `solid_radius_min` or more (`tube`'s `solid` flag, one a tube); roots, thinner
## branches and cards collide with nothing. The collision bake makes solid faces stop a body from
## both faces.
##
## **Chance** comes from `builder.seed_for(plant_name)` alone.
##
## Example:
## ```
## var shape := PlaceTreeParts.build(builder, frame, &"oak_1", &"broadleaf",
##		{"height": 12.0, "spread": 9.0, "density": 1.0}, field.height, knobs, marks)
## ```
class_name PlaceTreeParts
extends RefCounted

## The shader the trunk, roots and branches are drawn with (ADR-0002's baked environment shader).
const SHADER: StringName = &"spatial_env_baked"
## The params a tree needs: metres, metres across the crown, and the share of its leaf cards from
## above 0 to 1.
const PARAMS: Array[String] = ["height", "spread", "density"]
## The turn from one branch to the next: the golden angle, which never lines two branches up.
const GOLDEN_ANGLE: float = 2.399963229728653


## What `build` made, for the kinds' own work (a birch's marks) and for tests.
class Shape:
	extends RefCounted
	## The size the height gave.
	var size: StringName = &""
	## The base, on the ground.
	var base: Vector3 = Vector3.ZERO
	## The tree's height and its trunk's radius at the ground, metres.
	var height: float = 0.0
	var radius: float = 0.0
	## The trunk's middle line and radii, from `sink` under the base to the top, and the
	## `tube_path` call that made it.
	var trunk: PackedVector3Array = PackedVector3Array()
	var trunk_radii: PackedFloat32Array = PackedFloat32Array()
	var trunk_call: int = 0
	## Each root's middle line, radii and `tube_path` call.
	var roots: Array[PackedVector3Array] = []
	var root_radii: Array[PackedFloat32Array] = []
	var root_calls: PackedInt32Array = PackedInt32Array()
	## Each branch's middle line, radii, `tube_path` call and whether it collides.
	var branches: Array[PackedVector3Array] = []
	var branch_radii: Array[PackedFloat32Array] = []
	var branch_calls: PackedInt32Array = PackedInt32Array()
	var branch_solid: Array[bool] = []
	## How many cards and how many triangles it made.
	var cards: int = 0
	var triangles: int = 0

	## Returns the trunk's middle at `over` metres above the base.
	func axis_at(over: float) -> Vector3:
		var y: float = base.y + over
		for i: int in range(1, trunk.size()):
			if y <= trunk[i].y or i == trunk.size() - 1:
				var span: float = trunk[i].y - trunk[i - 1].y
				return trunk[i - 1].lerp(trunk[i], clampf((y - trunk[i - 1].y) / span, 0.0, 1.0))
		return base

	## Returns the trunk's radius at `over` metres above the base.
	func radius_at(over: float) -> float:
		var y: float = base.y + over
		for i: int in range(1, trunk.size()):
			if y <= trunk[i].y or i == trunk.size() - 1:
				var span: float = trunk[i].y - trunk[i - 1].y
				return lerpf(trunk_radii[i - 1], trunk_radii[i], clampf((y - trunk[i - 1].y) / span, 0.0, 1.0))
		return radius


## Builds a tube along `points` with `radii` and `sides`, its far end capped; `solid` is whether it
## collides (ruling 3: one flag a tube). `closed` caps its near end too: a root or a branch starts
## inside the trunk, and an open ring there, beside another's, is a crack to the bake's open-edge
## check. Returns how many triangles it made.
static func tube(builder: PlaceBuilder, points: PackedVector3Array, radii: PackedFloat32Array, sides: int,
		solid: bool, closed: bool = false) -> int:
	return builder.tube_path(SHADER, points, radii, sides, true, closed, solid)


## Returns "" when `params` holds a `height` inside the sizes, a `spread` above 0 and a `density`
## from above 0 to 1; otherwise what is wrong, for a line naming the plant.
static func params_fault(params: Dictionary, knobs: PlaceKitTreeKnobs) -> String:
	for field: String in PARAMS:
		var value: Variant = params.get(field)
		if (typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT) or float(value) <= 0.0:
			return "param '%s' is missing or not a number above 0" % field
	if float(params["density"]) > 1.0:
		return "param 'density' is %s, over 1" % params["density"]
	if knobs.size_for(float(params["height"])) == &"":
		return "param 'height' is %s m; a tree is %s to %s m tall" % [params["height"],
				knobs.sizes[PlaceKitTreeKnobs.SIZES[0]].height_min, knobs.sizes[PlaceKitTreeKnobs.SIZES[-1]].height_max]
	return ""


## Builds tree `plant_name` of `kind` (a key of `knobs.kinds`) at `frame` from `params` (`height`,
## `spread`, `density`), its base snapped to `ground` by `marks`' figures. Returns its shape, or
## null when it was refused: a line in `builder.check()` naming the plant.
static func build(builder: PlaceBuilder, frame: Transform3D, plant_name: StringName, kind: StringName,
		params: Dictionary, ground: Callable, knobs: PlaceKitTreeKnobs, marks: PlaceMarkKnobs) -> Shape:
	var fault: String = params_fault(params, knobs) if knobs.kinds.has(kind) else "'%s' is not a kind of tree" % kind
	if fault != "":
		builder.add_problem("plant '%s' (%s): %s" % [plant_name, kind, fault])
		return null
	var k: PlaceKitTreeKnobs.Kind = knobs.kinds[kind]
	var shape: Shape = Shape.new()
	shape.height = float(params["height"])
	shape.size = knobs.size_for(shape.height)
	var size: PlaceKitTreeKnobs.Size = knobs.sizes[shape.size]
	shape.base = frame.origin
	if ground.is_valid():
		var at: float = float(ground.call(shape.base.x, shape.base.z))
		if at > shape.base.y + marks.snap_lift or at < shape.base.y - marks.snap_reach:
			builder.add_problem("plant '%s' (%s): no ground within %s m above and %s m below its foot at %s (the ground there is at %.3f m)"
					% [plant_name, kind, marks.snap_lift, marks.snap_reach, shape.base, at])
			return null
		shape.base.y = at
	shape.radius = shape.height * k.radius_per_height
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = builder.seed_for(plant_name)
	var turn: float = frame.basis.get_euler().y + rng.randf() * TAU
	_trunk(shape, k, size, knobs, rng)
	var steep: String = _roots(shape, size, knobs, ground, turn, rng)
	if steep != "":
		builder.add_problem("plant '%s' (%s): %s" % [plant_name, kind, steep])
		return null
	var kept_tile: String = builder.current_tile()
	builder.tile(k.trunk_tile)
	shape.triangles += tube(builder, shape.trunk, shape.trunk_radii, int(knobs.trunk_sides), true)
	shape.trunk_call = builder.call_count(&"tube_path")
	for r: int in shape.roots.size():
		shape.triangles += tube(builder, shape.roots[r], shape.root_radii[r], int(knobs.root_sides), false, true)
		shape.root_calls.append(builder.call_count(&"tube_path"))
	_branches(builder, shape, k, size, knobs, float(params["spread"]), turn, rng)
	builder.tile(knobs.leaf_tile)
	_cards(builder, shape, k, size, knobs, float(params["density"]), rng)
	builder.tile(kept_tile)
	return shape


# The trunk's line: from `sink` under the base, flared, to the top, tapered and wandering off plumb.
static func _trunk(shape: Shape, k: PlaceKitTreeKnobs.Kind, size: PlaceKitTreeKnobs.Size,
		knobs: PlaceKitTreeKnobs, rng: RandomNumberGenerator) -> void:
	var rings: int = int(size.trunk_rings)
	shape.trunk.append(shape.base - Vector3.UP * knobs.sink)
	shape.trunk_radii.append(shape.radius * knobs.trunk_flare)
	var lean: float = rng.randf() * TAU
	for i: int in range(1, rings + 1):
		var share: float = pow(float(i) / float(rings), knobs.trunk_rise)
		lean += rng.randf_range(-knobs.lean_turn, knobs.lean_turn)
		var off: Vector3 = Vector3(cos(lean), 0.0, sin(lean)) * shape.radius * knobs.trunk_wander * share
		shape.trunk.append(shape.base + Vector3.UP * shape.height * share + off)
		shape.trunk_radii.append(shape.radius * lerpf(1.0, k.taper_tip, share))


# The roots' lines: each from inside the trunk to its knee on the ground and on to its end, part
# buried. Returns "" or, where the ground at a root's end rises or falls from the trunk's base by
# more than `root_slope_max` of the way out to it (a bank steeper than a root can follow: it would
# stand clear of the ground or run deep into it), what is wrong, naming the first such root
# (story 032 ruling 15).
static func _roots(shape: Shape, size: PlaceKitTreeKnobs.Size, knobs: PlaceKitTreeKnobs,
		ground: Callable, turn: float, rng: RandomNumberGenerator) -> String:
	var count: int = int(size.roots)
	var steep: String = ""
	for i: int in count:
		var angle: float = turn + TAU * (float(i) + rng.randf_range(-knobs.turn_jitter, knobs.turn_jitter)) / float(count)
		var out: Vector3 = Vector3(cos(angle), 0.0, sin(angle))
		var start: float = rng.randf_range(knobs.root_start_min, knobs.root_start_max)
		var r0: float = shape.radius * knobs.root_radius_share
		var r1: float = r0 * knobs.root_knee_share
		var r2: float = r0 * knobs.root_tip_share
		var knee: Vector3 = shape.base + out * shape.radius * knobs.root_knee
		knee.y = _ground_at(ground, knee, shape.base.y)
		var end: Vector3 = shape.base + out * shape.radius * knobs.root_reach * rng.randf_range(knobs.root_reach_vary, 1.0)
		var out_to: float = Vector2(end.x - shape.base.x, end.z - shape.base.z).length()
		var end_ground: float = _ground_at(ground, end, shape.base.y)
		if steep == "" and absf(end_ground - shape.base.y) > knobs.root_slope_max * out_to:
			steep = "the ground at the end of root %d at (%.2f, %.2f) is at %.3f m, %.3f m from its foot's %.3f m over %.3f m out: a slope of %.3f, over root_slope_max %s; move it off the bank" \
					% [i, end.x, end.z, end_ground, absf(end_ground - shape.base.y), shape.base.y, out_to,
					absf(end_ground - shape.base.y) / out_to, knobs.root_slope_max]
		end.y = end_ground - (2.0 * knobs.root_buried_share - 1.0) * r2
		var line: PackedVector3Array = PackedVector3Array([shape.axis_at(start), knee, end])
		var radii: PackedFloat32Array = PackedFloat32Array([r0, r1, r2])
		shape.roots.append(line)
		shape.root_radii.append(radii)
	return steep


# The branches: each from the trunk's middle inside the crown, bowed at its middle, fallen at its tip.
static func _branches(builder: PlaceBuilder, shape: Shape, k: PlaceKitTreeKnobs.Kind, size: PlaceKitTreeKnobs.Size,
		knobs: PlaceKitTreeKnobs, spread: float, turn: float, rng: RandomNumberGenerator) -> void:
	var count: int = int(size.branches)
	for i: int in count:
		var up_crown: float = (float(i) + rng.randf()) / float(count)
		var over: float = shape.height * lerpf(k.crown_start, knobs.crown_top, up_crown)
		var angle: float = turn + GOLDEN_ANGLE * float(i) + rng.randf_range(-knobs.turn_jitter, knobs.turn_jitter)
		var rise: float = deg_to_rad(minf(lerpf(size.angle_min, size.angle_max, up_crown) + k.branch_lift, knobs.angle_most))
		var length: float = spread * 0.5 * (1.0 - knobs.crown_narrow * up_crown * up_crown) * rng.randf_range(knobs.reach_vary, 1.0)
		var along: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * cos(rise) + Vector3.UP * sin(rise)
		var from: Vector3 = shape.axis_at(over)
		var tip: Vector3 = from + along * length - Vector3.UP * length * k.tip_droop
		tip.y = minf(tip.y, shape.base.y + shape.height)
		var middle: Vector3 = from + along * length * 0.5 + Vector3.UP * length * k.branch_arch
		var r0: float = shape.radius_at(over) * knobs.branch_radius_share
		var line: PackedVector3Array = PackedVector3Array([from, middle, tip])
		var radii: PackedFloat32Array = PackedFloat32Array([r0, r0 * knobs.branch_mid_share, r0 * knobs.branch_tip_share])
		var solid: bool = r0 >= knobs.solid_radius_min
		shape.triangles += tube(builder, line, radii, int(size.branch_sides), solid, true)
		shape.branches.append(line)
		shape.branch_radii.append(radii)
		shape.branch_calls.append(builder.call_count(&"tube_path"))
		shape.branch_solid.append(solid)


# The leaf cards: `density` of the most the branches carry, shared out a branch at a time, each
# cluster's cards crossed through one middle at one size and each card leaning as its kind's do.
# (Crossed through one middle, no corner of one card lies along an edge of the other while the
# kind's lean stays under the angle whose tangent is the card's width over its height.)
static func _cards(builder: PlaceBuilder, shape: Shape, k: PlaceKitTreeKnobs.Kind, size: PlaceKitTreeKnobs.Size,
		knobs: PlaceKitTreeKnobs, density: float, rng: RandomNumberGenerator) -> void:
	var count: int = shape.branches.size()
	var cluster: int = int(knobs.cards_per_cluster)
	var total: int = clampi(roundi(density * float(count * cluster)), 1, count * cluster)
	for i: int in count:
		@warning_ignore("integer_division")
		var here: int = total / count + (1 if i < total % count else 0)
		var facing: float = rng.randf() * TAU
		var scale: float = k.card_scale * rng.randf_range(knobs.card_vary, 1.0)
		var off: Vector3 = Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0))
		var middle: Vector3 = shape.branches[i][-1] + off.limit_length(1.0) * knobs.card_jitter
		for c: int in here:
			var yaw: float = facing + PI * float(c) / float(cluster) + deg_to_rad(rng.randf_range(-knobs.cross_jitter, knobs.cross_jitter))
			var tilt: float = deg_to_rad(rng.randf_range(k.card_tilt_min, k.card_tilt_max))
			var across: Vector3 = Vector3(cos(yaw), 0.0, sin(yaw))
			var lean: Vector3 = Vector3(-sin(yaw), 0.0, cos(yaw))
			var up: Vector3 = (Vector3.UP * cos(tilt) + lean * sin(tilt)) * size.card_height * scale
			var made: int = builder.card(PlaceShaderTable.CUTOUT, middle - up * 0.5, across * size.card_width * scale * 0.5, up)
			shape.triangles += made
			shape.cards += 1 if made > 0 else 0


# The ground's height under `at`, or `level` when no ground was handed in.
static func _ground_at(ground: Callable, at: Vector3, level: float) -> float:
	return float(ground.call(at.x, at.z)) if ground.is_valid() else level
