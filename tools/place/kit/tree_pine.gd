## The pine (place pipeline story 033): a tall trunk bare to `bare_share` of its height (two thirds
## or more), then a top cluster: a few rising branches, each with a needle clump of two crossed
## cards on its tip, and a tuft on the trunk's top. No branch leaves the trunk and no card hangs
## under the bare share. The trunk and roots are `PlaceTreeParts.stem`'s; the figures are the `pine`
## row of `place_kit_tree_knobs.json` (the branches by size: `branches_small` and so on). An original
## shape: the owner's references set its mood, never its lines.
##
## `params`: `height` in metres and `spread` in metres across the cluster. Its far form
## (`pine.far`, the same params) is `build_far`. Built through `PlacePlantSpec.plant`.
##
## Example: `PlacePlantSpec.new(&"pine", &"wood_pine_1", {"height": 16.0, "spread": 6.0})`.
class_name PlaceTreePine
extends RefCounted

## The plant kind and its far form's.
const KIND: StringName = &"pine"
const KIND_FAR: StringName = &"pine.far"
## The params of the tree and of its far form.
const PARAMS: Array[String] = ["height", "spread"]
## The cards crossed in one clump.
const CLUMP_CARDS: int = 2
## The knob a size's far form takes its width from.
const FAR_WIDTH: String = "far_width_%s"


## Builds pine `plant_name` at `frame` from `params`, its base on `ground`. Returns its shape, or
## null when refused (a line in `builder.check()` naming the plant).
static func build(builder: PlaceBuilder, frame: Transform3D, plant_name: StringName, params: Dictionary,
		ground: Callable, knobs: PlaceKitTreeKnobs, wood: PlaceKitWoodKnobs, marks: PlaceMarkKnobs) -> PlaceTreeParts.Shape:
	var row: PlaceKitWoodKnobs.Row = wood.rows[KIND]
	var fault: String = PlaceTreeParts.numbers_fault(params, PARAMS)
	if fault != "":
		builder.add_problem("plant '%s' (%s): %s" % [plant_name, KIND, fault])
		return null
	var shape: PlaceTreeParts.Shape = PlaceTreeParts.stem(builder, frame, plant_name, KIND, float(params["height"]),
			ground, knobs, marks, row.path(&"trunk_tile"), row.n(&"radius_per_height"), row.n(&"taper_tip"))
	if shape == null:
		return null
	var rng: RandomNumberGenerator = shape.rng
	var spread: float = float(params["spread"])
	var count: int = row.whole(StringName("branches_%s" % shape.size))
	var clump: Vector2 = Vector2(spread * row.n(&"clump_width"), spread * row.n(&"clump_width") * row.n(&"clump_aspect"))
	var floor_y: float = shape.base.y + shape.height * row.n(&"bare_share")
	var tips: PackedVector3Array = PackedVector3Array()
	for i: int in count:
		var up_crown: float = (float(i) + rng.randf()) / float(count)
		var over: float = shape.height * lerpf(row.n(&"crown_from"), row.n(&"crown_top"), up_crown)
		var angle: float = shape.turn + PlaceTreeParts.GOLDEN_ANGLE * float(i) + rng.randf_range(-knobs.turn_jitter, knobs.turn_jitter)
		var rise: float = deg_to_rad(lerpf(row.n(&"rise_min"), row.n(&"rise_max"), up_crown))
		var length: float = (spread - clump.x) * 0.5 * rng.randf_range(row.n(&"reach_vary"), 1.0)
		var along: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * cos(rise) + Vector3.UP * sin(rise)
		var from: Vector3 = shape.axis_at(over)
		var tip: Vector3 = from + along * length
		var r0: float = shape.radius_at(over) * row.n(&"branch_radius_share")
		var line: PackedVector3Array = PackedVector3Array([from, from + along * length * 0.5 + Vector3.UP * length * row.n(&"branch_arch"), tip])
		var radii: PackedFloat32Array = PackedFloat32Array([r0, r0 * (1.0 + row.n(&"branch_tip_share")) * 0.5, r0 * row.n(&"branch_tip_share")])
		var solid: bool = r0 >= knobs.solid_radius_min
		shape.triangles += PlaceTreeParts.tube(builder, line, radii, row.whole(&"branch_sides"), solid, true, knobs.nose_share)
		shape.branches.append(line)
		shape.branch_radii.append(radii)
		shape.branch_calls.append(builder.call_count(&"tube_path"))
		shape.branch_solid.append(solid)
		shape.branch_parent.append(-1)
		tips.append(tip)
	tips.append(shape.axis_at(shape.height * row.n(&"tuft_at")))
	builder.tile(row.path(&"tile"))
	for tip: Vector3 in tips:
		var facing: float = rng.randf() * TAU
		var foot: Vector3 = Vector3(tip.x, maxf(tip.y - clump.y * row.n(&"clump_drop"), floor_y), tip.z)
		for c: int in CLUMP_CARDS:
			var yaw: float = facing + PI * float(c) / float(CLUMP_CARDS)
			var made: int = builder.card(PlaceShaderTable.CUTOUT, foot, Vector3(cos(yaw), 0.0, sin(yaw)) * clump.x * 0.5,
					Vector3.UP * clump.y)
			shape.triangles += made
			shape.cards += 1 if made > 0 else 0
	builder.tile(shape.kept_tile)
	return shape


## Builds the far form of a pine, `plant_name`, at `frame` from `params` (`height`, `spread`). Its
## width follows the size its height gives (`far_width_small`, `_medium`, `_large` of the spread:
## a taller pine carries more branches, story 033 ruling 11). Returns its shape, or null when
## refused: a bad param, or a height no pine has.
static func build_far(builder: PlaceBuilder, frame: Transform3D, plant_name: StringName, params: Dictionary,
		ground: Callable, knobs: PlaceKitTreeKnobs, wood: PlaceKitWoodKnobs, marks: PlaceMarkKnobs) -> PlaceTreeParts.Shape:
	var row: PlaceKitWoodKnobs.Row = wood.rows[KIND]
	var fault: String = PlaceTreeParts.numbers_fault(params, PARAMS)
	var size: StringName = knobs.size_for(float(params["height"])) if fault == "" else &""
	if fault == "" and size == &"":
		fault = "param 'height' is %s m; a tree is %s to %s m tall" % [params["height"],
				knobs.sizes[PlaceKitTreeKnobs.SIZES[0]].height_min, knobs.sizes[PlaceKitTreeKnobs.SIZES[-1]].height_max]
	if fault != "":
		builder.add_problem("plant '%s' (%s): %s" % [plant_name, KIND_FAR, fault])
		return null
	return PlaceTreeParts.far(builder, frame, plant_name, KIND_FAR, float(params["spread"]) * row.n(StringName(FAR_WIDTH % size)),
			float(params["height"]) * row.n(&"far_height"), row.whole(&"far_cards"), row.path(&"far_tile"), ground, marks)
