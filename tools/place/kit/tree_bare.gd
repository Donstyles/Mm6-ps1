## The bare tree (place pipeline story 033): a trunk and a seeded recursion of thin tubes, no leaf
## and no card. `boughs` branches leave the trunk; each branch forks into `forks` children, the last
## at its tip, until the tree is `depth` levels deep counting the trunk (depth 5: four levels of
## branches). A child starts at its parent's radius there times `radius_share`, so every branch is
## thinner than its parent, and none is thinner than `twig_radius_min` (4 cm through) so the crown
## reads as many-branched from 10 m (ruling 7); it turns `fork_min` to `fork_max` degrees from its parent and is lifted
## a little toward the sky. `thorns` short spikes stand on the outer branches, drawn only. The trunk
## collides, a branch collides when it starts `solid_radius_min` thick or more, a thorn never
## (ruling 3). The trunk and roots are `PlaceTreeParts.stem`'s; the figures are the `bare` row of
## `place_kit_tree_knobs.json`. An original shape: the owner's brown-fog and storm-sky references
## set its mood, never its lines.
##
## `params`: `height` in metres, `spread` in metres across the boughs, `depth` (a whole number from
## `depth_min` to `depth_max`) and `thorns` (a whole number from 0 to `thorns_max`). The builder is
## given its depth as its size (`bare.depth5`), which its triangle budget is read by. Its far form
## (`bare.far`: `height`, `spread`) is `build_far`. Built through `PlacePlantSpec.plant`.
##
## Example: `PlacePlantSpec.new(&"bare", &"moor_thorn_1", {"height": 9.0, "spread": 8.0, "depth": 5, "thorns": 12})`.
class_name PlaceTreeBare
extends RefCounted

## The plant kind and its far form's.
const KIND: StringName = &"bare"
const KIND_FAR: StringName = &"bare.far"
## The params of the tree (`thorns` may be 0) and of its far form.
const PARAMS: Array[String] = ["height", "spread", "depth", "thorns"]
const FAR_PARAMS: Array[String] = ["height", "spread"]
## What a depth's size is named: `depth5`.
const DEPTH_SIZE: String = "depth%d"


## Returns "" when `params` are a bare tree's; otherwise what is wrong, for a line naming the plant.
static func params_fault(params: Dictionary, wood: PlaceKitWoodKnobs) -> String:
	var row: PlaceKitWoodKnobs.Row = wood.rows[KIND]
	var fault: String = PlaceTreeParts.numbers_fault(params, PARAMS, ["thorns"])
	if fault != "":
		return fault
	var depth: float = float(params["depth"])
	if depth != floorf(depth) or depth < row.n(&"depth_min") or depth > row.n(&"depth_max"):
		return "param 'depth' is %s; a whole number from %d to %d" % [params["depth"], row.whole(&"depth_min"), row.whole(&"depth_max")]
	var thorns: float = float(params["thorns"])
	if thorns != floorf(thorns) or thorns > row.n(&"thorns_max"):
		return "param 'thorns' is %s; a whole number from 0 to %d" % [params["thorns"], row.whole(&"thorns_max")]
	return ""


## Builds bare tree `plant_name` at `frame` from `params`, its base on `ground`. Returns its shape
## (each branch's parent in `branch_parent`), or null when refused (a line in `builder.check()`
## naming the plant).
static func build(builder: PlaceBuilder, frame: Transform3D, plant_name: StringName, params: Dictionary,
		ground: Callable, knobs: PlaceKitTreeKnobs, wood: PlaceKitWoodKnobs, marks: PlaceMarkKnobs) -> PlaceTreeParts.Shape:
	var row: PlaceKitWoodKnobs.Row = wood.rows[KIND]
	var fault: String = params_fault(params, wood)
	if fault != "":
		builder.add_problem("plant '%s' (%s): %s" % [plant_name, KIND, fault])
		return null
	var shape: PlaceTreeParts.Shape = PlaceTreeParts.stem(builder, frame, plant_name, KIND, float(params["height"]),
			ground, knobs, marks, row.path(&"trunk_tile"), row.n(&"radius_per_height"), row.n(&"taper_tip"))
	if shape == null:
		return null
	var rng: RandomNumberGenerator = shape.rng
	var depth: int = int(params["depth"])
	var boughs: int = row.whole(&"boughs")
	for i: int in boughs:
		var up_crown: float = (float(i) + rng.randf()) / float(boughs)
		var over: float = shape.height * lerpf(row.n(&"crown_start"), row.n(&"crown_top"), up_crown)
		var angle: float = shape.turn + PlaceTreeParts.GOLDEN_ANGLE * float(i) + rng.randf_range(-knobs.turn_jitter, knobs.turn_jitter)
		var rise: float = deg_to_rad(lerpf(row.n(&"rise_min"), row.n(&"rise_max"), up_crown))
		var along: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * cos(rise) + Vector3.UP * sin(rise)
		var length: float = float(params["spread"]) * 0.5 * row.n(&"bough_length_share") * rng.randf_range(row.n(&"length_vary"), 1.0)
		_limb(builder, shape, row, knobs, shape.axis_at(over), along, length,
				maxf(shape.radius_at(over) * row.n(&"bough_radius_share"), _floor(row, 1, depth) + row.n(&"twig_radius_step") * 0.5),
				1, depth, -1)
	var outer: PackedInt32Array = PackedInt32Array()
	for b: int in shape.branches.size():
		if shape.branch_parent[b] >= 0:
			outer.append(b)
	for _t: int in int(params["thorns"]) if not outer.is_empty() else 0:
		var line: PackedVector3Array = shape.branches[outer[rng.randi_range(0, outer.size() - 1)]]
		var at: Vector3 = line[0].lerp(line[-1], rng.randf())
		var out: Vector3 = _turned(line[-1] - line[0], 90.0, rng)
		shape.triangles += PlaceTreeParts.tube(builder, PackedVector3Array([at, at + out * row.n(&"thorn_length")]),
				PackedFloat32Array([row.n(&"thorn_radius"), row.n(&"thorn_radius") * 0.1]), 3, false, true, knobs.nose_share)
		shape.thorns += 1
	builder.tile(shape.kept_tile)
	return shape


## Builds the far form of a bare tree, `plant_name`, at `frame` from `params` (`height`, `spread`).
## Returns its shape, or null when refused.
static func build_far(builder: PlaceBuilder, frame: Transform3D, plant_name: StringName, params: Dictionary,
		ground: Callable, wood: PlaceKitWoodKnobs, marks: PlaceMarkKnobs) -> PlaceTreeParts.Shape:
	var row: PlaceKitWoodKnobs.Row = wood.rows[KIND]
	var fault: String = PlaceTreeParts.numbers_fault(params, FAR_PARAMS)
	if fault != "":
		builder.add_problem("plant '%s' (%s): %s" % [plant_name, KIND_FAR, fault])
		return null
	return PlaceTreeParts.far(builder, frame, plant_name, KIND_FAR, float(params["spread"]) * row.n(&"far_width"),
			float(params["height"]) * row.n(&"far_height"), row.whole(&"far_cards"), row.path(&"far_tile"), ground, marks)


# One branch from `from` along `along`, `length` long and `r0` thick at its start, at `level` of a
# tree `depth` deep, and its children. `parent` is its parent among the shape's branches, -1 for the trunk.
static func _limb(builder: PlaceBuilder, shape: PlaceTreeParts.Shape, row: PlaceKitWoodKnobs.Row, knobs: PlaceKitTreeKnobs,
		from: Vector3, along: Vector3, length: float, r0: float, level: int, depth: int, parent: int) -> void:
	var rng: RandomNumberGenerator = shape.rng
	var tip: Vector3 = from + along * length
	var r1: float = maxf(r0 * row.n(&"tip_share"), _floor(row, level, depth))
	var line: PackedVector3Array = PackedVector3Array([from, tip])
	var radii: PackedFloat32Array = PackedFloat32Array([r0, r1])
	if level <= row.whole(&"bowed_levels"):
		var bow: Vector3 = _turned(along, 90.0, rng) * length * row.n(&"bow")
		line = PackedVector3Array([from, from + along * length * 0.5 + bow, tip])
		radii = PackedFloat32Array([r0, (r0 + r1) * 0.5, r1])
	var solid: bool = r0 >= knobs.solid_radius_min
	shape.triangles += PlaceTreeParts.tube(builder, line, radii, row.whole(&"branch_sides"), solid, true, knobs.nose_share)
	var me: int = shape.branches.size()
	shape.branches.append(line)
	shape.branch_radii.append(radii)
	shape.branch_calls.append(builder.call_count(&"tube_path"))
	shape.branch_solid.append(solid)
	shape.branch_parent.append(parent)
	if level >= depth - 1:
		return
	var forks: int = row.whole(&"forks")
	for f: int in forks:
		var share: float = lerpf(row.n(&"fork_from"), 1.0, float(f + 1) / float(forks))
		var at: Vector3 = line[-2].lerp(tip, clampf((share - 0.5) * 2.0, 0.0, 1.0)) if line.size() == 3 and share >= 0.5 \
				else from.lerp(tip, share)
		var turned: Vector3 = _turned(along, rng.randf_range(row.n(&"fork_min"), row.n(&"fork_max")), rng)
		turned = (turned + Vector3.UP * row.n(&"lift")).normalized()
		_limb(builder, shape, row, knobs, at, turned, length * row.n(&"length_share") * rng.randf_range(row.n(&"length_vary"), 1.0),
				maxf(lerpf(r0, r1, share) * row.n(&"radius_share"), _floor(row, level + 1, depth) + row.n(&"twig_radius_step") * 0.5),
				level + 1, depth, me)


# The least radius of the tip of a branch at `level` of a tree `depth` deep (ruling 7): no branch
# is thinner than `twig_radius_min` anywhere, and the floor steps up `twig_radius_step` a level
# toward the trunk, a branch's start half a step over its tip's, so a branch on the floor still
# tapers and still starts thinner than its parent is where it leaves it.
static func _floor(row: PlaceKitWoodKnobs.Row, level: int, depth: int) -> float:
	return row.n(&"twig_radius_min") + row.n(&"twig_radius_step") * float(depth - 1 - level)


# `along`'s direction turned `degrees` about a seeded axis square to it.
static func _turned(along: Vector3, degrees: float, rng: RandomNumberGenerator) -> Vector3:
	var unit: Vector3 = along.normalized()
	var other: Vector3 = Vector3.UP if absf(unit.y) < 0.9 else Vector3.RIGHT
	var axis: Vector3 = unit.cross(other).normalized().rotated(unit, rng.randf() * TAU)
	return unit.rotated(axis, deg_to_rad(degrees))
