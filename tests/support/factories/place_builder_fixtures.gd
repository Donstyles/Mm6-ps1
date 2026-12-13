## Builders, knobs and ground kinds for the place builder's unit tests (place pipeline stories
## 002 and 003). The figures are test fixtures, not the shipped knobs in
## `tools/place/data/place_builder_knobs.json`.
class_name PlaceBuilderFixtures
extends RefCounted

## The place colour every fixture builder is made with.
const PLACE_HAZE: Color = Color(0.6, 0.62, 0.66, 1.0)


## Returns the fixture ground kinds, standing in for `world_ground_kinds.json`.
static func ground_kinds() -> Array[StringName]:
	return [&"stone", &"grass", &"wade", &"deep_water", &"wood"] as Array[StringName]


## Returns knobs with the look test's figures.
static func knobs() -> PlaceBuilderKnobs:
	var knobs: PlaceBuilderKnobs = PlaceBuilderKnobs.new()
	knobs.row_step = 0.5
	knobs.warp_reach = 0.34
	knobs.warp_frequency = 0.13
	knobs.grain_frequency = 1.0
	knobs.wall_top_wobble = 0.2
	knobs.wall_foot_sink = 0.6
	knobs.block_knock = 0.12
	knobs.lump_rough = 0.45
	knobs.tube_rough = 0.12
	return knobs


## Returns a builder for place seed `place_seed` with the fixture kinds and knobs.
static func builder(place_seed: int = 7) -> PlaceBuilder:
	return PlaceBuilder.new(place_seed, PLACE_HAZE, ground_kinds(), knobs())


## Returns a unit-square opening rectangle facing +z at `centre`.
static func opening_rect(centre: Vector3 = Vector3.ZERO) -> OpeningRect:
	var rect: OpeningRect = OpeningRect.new()
	rect.centre = centre
	rect.normal = Vector3(0, 0, 1)
	rect.axis_u = Vector3(1, 0, 0)
	rect.axis_v = Vector3(0, 1, 0)
	rect.half_u = 0.5
	rect.half_v = 1.0
	return rect
