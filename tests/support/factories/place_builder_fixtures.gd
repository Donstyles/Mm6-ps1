## Builders, knobs and ground kinds for the place builder's unit tests (place pipeline stories
## 002 and 003). The figures are test fixtures, not the shipped knobs in
## `tools/place/data/place_builder_knobs.json`.
class_name PlaceBuilderFixtures
extends RefCounted

## The place colour every fixture builder is made with.
const PLACE_HAZE: Color = Color(0.6, 0.62, 0.66, 1.0)
## The worn-stone figures at the larger of the shipped rows' figures (place pipeline story 087).
const WEAR_LARGEST: Dictionary = {"riser_spread": 0.03, "riser_margin": 0.03, "going_spread": 0.04,
		"going_min": 0.45, "tread_tilt_max_deg": 2.5, "tread_dish": 0.02, "lip_wear_depth": 0.058,
		"lip_wear_back": 0.095, "lip_wear_band": 0.7, "lip_share_min": 0.85, "riser_batter_deg": 3.0, "side_batter_deg": 4.0,
		"back_tuck": 0.35, "line_wander": 0.10, "tread_short_max": 0.06, "chip_depth": 0.06, "chip_length_min": 0.08,
		"chip_length_max": 0.3, "chip_share": 0.45, "course_min": 0.5, "course_max": 1.0, "slab_min": 0.5,
		"slab_max": 1.3, "floor_roll": 0.4, "floor_roll_scale": 0.12, "floor_roll_reach": 3.0, "slab_settle": 0.03,
		"slab_tilt_max_deg": 3.0, "slab_lip_max": 0.04, "joint_width": 0.09, "joint_depth": 0.02,
		"sunk_share": 0.1, "sunk_depth": 0.06, "broken_share": 0.1, "broken_offset": 0.02, "patch_share": 0.5,
		"patch_proud": 0.01, "contact_fade": 0.6, "dirt_width_min": 0.15, "dirt_width_max": 0.45,
		"dirt_slope_max_deg": 28, "dirt_height_max": 0.11, "dirt_gap_share": 0.5, "stair_dirt": 1,
		"wear_slope_max_deg": 35}
## The climb limit the fixture knobs carry: min(`step_height` 0.4, `agent_max_climb` 0.375).
const WEAR_CLIMB_MAX: float = 0.375
## The agent height the fixture knobs carry: the smallest navigation class's, 2.0 m.
const WEAR_AGENT_HEIGHT: float = 2.0
## The walked surface's fit figures (story 087 ruling 14; ADR-0001 Amendment 2026-12-14 (e)), as the
## shipped file's top-level `proxy` block holds them.
const WEAR_PROXY: Dictionary = {"proxy_above_max": 0.015, "proxy_below_max": 0.03, "proxy_hollow_width_max": 0.10,
		"proxy_face_back_max": 0.10, "proxy_tread_tilt_max_deg": 1.0, "proxy_light_reach": 0.10}


## Returns the fixture ground kinds, standing in for `world_ground_kinds.json`.
static func ground_kinds() -> Array[StringName]:
	return [&"stone", &"grass", &"wade", &"deep_water", &"wood", &"earth", &"rock", &"dirt_road",
			&"flagstone_path"] as Array[StringName]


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


## Returns worn-stone knobs at `WEAR_LARGEST`, with `WEAR_CLIMB_MAX` as their climb limit.
static func wear_knobs() -> PlaceWearKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceWearKnobs = PlaceWearKnobs.from_dict(WEAR_LARGEST, &"largest", problems)
	knobs.climb_max = WEAR_CLIMB_MAX
	knobs.agent_height = WEAR_AGENT_HEIGHT
	PlaceWearKnobs.proxy_from_dict(WEAR_PROXY, knobs, problems)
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
