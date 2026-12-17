## The fir (place pipeline story 033): a straight tapering trunk under tiers of needle cards. Each
## tier is a ring of `cards_per_tier` cards crossed through the trunk's middle, a skirt wide at its
## foot and narrow above (the `fir_bough` tile); the rings narrow from the tree's `spread` at the
## lowest to `tip_share` of it at the top, each turned from the one below. The trunk and roots are
## `PlaceTreeParts.stem`'s; the figures are the `fir` row of `place_kit_tree_knobs.json`. An original
## shape: the owner's references set its mood (dark firs in fog), never its lines.
##
## `params`: `height` in metres, `spread` in metres across the lowest tier, `tiers` (a whole number
## from `tiers_min` to `tiers_max`). Its far form (`fir.far`: `height`, `spread`) is `build_far`.
## Built through `PlacePlantSpec.plant`.
##
## Example: `PlacePlantSpec.new(&"fir", &"wood_fir_1", {"height": 12.0, "spread": 5.0, "tiers": 7})`.
class_name PlaceTreeFir
extends RefCounted

## The plant kind and its far form's.
const KIND: StringName = &"fir"
const KIND_FAR: StringName = &"fir.far"
## The params of the tree and of its far form.
const PARAMS: Array[String] = ["height", "spread", "tiers"]
const FAR_PARAMS: Array[String] = ["height", "spread"]


## Builds fir `plant_name` at `frame` from `params`, its base on `ground`. Returns its shape, or
## null when refused (a line in `builder.check()` naming the plant).
static func build(builder: PlaceBuilder, frame: Transform3D, plant_name: StringName, params: Dictionary,
		ground: Callable, knobs: PlaceKitTreeKnobs, wood: PlaceKitWoodKnobs, marks: PlaceMarkKnobs) -> PlaceTreeParts.Shape:
	var row: PlaceKitWoodKnobs.Row = wood.rows[KIND]
	var fault: String = PlaceTreeParts.numbers_fault(params, PARAMS)
	if fault == "" and (float(params["tiers"]) != floorf(float(params["tiers"])) or float(params["tiers"]) < row.n(&"tiers_min")
			or float(params["tiers"]) > row.n(&"tiers_max")):
		fault = "param 'tiers' is %s; a whole number from %d to %d" % [params["tiers"], row.whole(&"tiers_min"), row.whole(&"tiers_max")]
	if fault != "":
		builder.add_problem("plant '%s' (%s): %s" % [plant_name, KIND, fault])
		return null
	var shape: PlaceTreeParts.Shape = PlaceTreeParts.stem(builder, frame, plant_name, KIND, float(params["height"]),
			ground, knobs, marks, row.path(&"trunk_tile"), row.n(&"radius_per_height"), row.n(&"taper_tip"))
	if shape == null:
		return null
	var tiers: int = int(params["tiers"])
	var around: int = row.whole(&"cards_per_tier")
	var spacing: float = shape.height * (1.0 - row.n(&"skirt_start")) / (float(tiers - 1) + row.n(&"tier_overlap"))
	builder.tile(row.path(&"tile"))
	for i: int in tiers:
		var up_tree: float = float(i) / float(maxi(tiers - 1, 1))
		var radius: float = float(params["spread"]) * 0.5 * lerpf(1.0, row.n(&"tip_share"), up_tree)
		var over: float = shape.height * row.n(&"skirt_start") + float(i) * spacing
		var yaw: float = shape.turn + deg_to_rad(row.n(&"tier_turn")) * float(i) \
				+ shape.rng.randf_range(-row.n(&"turn_jitter"), row.n(&"turn_jitter"))
		var middle: Vector3 = shape.axis_at(over)
		for c: int in around:
			var angle: float = yaw + PI * float(c) / float(around)
			var made: int = builder.card(PlaceShaderTable.CUTOUT, middle, Vector3(cos(angle), 0.0, sin(angle)) * radius,
					Vector3.UP * spacing * row.n(&"tier_overlap"))
			shape.triangles += made
			shape.cards += 1 if made > 0 else 0
	builder.tile(shape.kept_tile)
	return shape


## Builds the far form of a fir, `plant_name`, at `frame` from `params` (`height`, `spread`).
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
