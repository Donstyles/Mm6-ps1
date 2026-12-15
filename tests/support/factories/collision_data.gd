## The world module's test data, built in memory: the collision knobs (ADR-0010 Key Interfaces'
## starting values, ADR-0013 Decision 8's counts with ADR-0020 Decision 5's Still cap and ceiling), the ground kinds (Decision 7) and the size
## classes (Decision 12), with a loader over a `MemoryDataSource`. No file is read.
class_name CollisionData
extends RefCounted

## Where the world module's files live under the data root.
const ROOT: String = "res://assets/data/world/"


## The knobs at the records' starting values, with `overrides` merged over them.
static func knobs(overrides: Dictionary = {}) -> Dictionary:
	var values: Dictionary = {
		"skin": 0.001, "rest_margin": 0.02, "ray_start_skin": 0.001, "ray_recast_offset": 0.002,
		"progress_min": 0.0001, "registry_grid": 4.0, "nav_window": 1, "path_goal_tolerance": 0.5,
		"creatures_awake_max": 24, "paths_per_frame_max": 1, "probe_rays_max": 12,
		"creatures_still_max": 24, "creatures_active_ceiling": 32,
	}
	values.merge(overrides, true)
	return values


## The starting ground kinds (ADR-0010 Decision 7: at least one `wade` kind and `deep_water` with
## `cannot_stand`), the rows of the shipped `world_ground_kinds.json`. No footfall is named yet.
static func ground_kind_rows() -> Array:
	return [
		{"id": "stone", "footfall": null, "wade": false, "cannot_stand": false},
		{"id": "earth", "footfall": null, "wade": false, "cannot_stand": false},
		{"id": "grass", "footfall": null, "wade": false, "cannot_stand": false},
		{"id": "wood", "footfall": null, "wade": false, "cannot_stand": false},
		{"id": "wade", "footfall": null, "wade": true, "cannot_stand": false},
		{"id": "deep_water", "footfall": null, "wade": false, "cannot_stand": true},
		{"id": "rock", "footfall": null, "wade": false, "cannot_stand": false},
		{"id": "dirt_road", "footfall": null, "wade": false, "cannot_stand": false},
		{"id": "flagstone_path", "footfall": null, "wade": false, "cannot_stand": false},
	]


## The four size classes of ADR-0010 Decision 12, the rows of the shipped
## `world_nav_classes.json`, in class index order.
static func nav_class_rows() -> Array:
	return [
		{"name": "small", "agent_radius": 0.375, "agent_height": 2.0, "agent_max_climb": 0.375, "agent_max_slope": 40},
		{"name": "medium", "agent_radius": 0.625, "agent_height": 2.5, "agent_max_climb": 0.375, "agent_max_slope": 40},
		{"name": "large", "agent_radius": 1.0, "agent_height": 3.5, "agent_max_climb": 0.375, "agent_max_slope": 40},
		{"name": "huge", "agent_radius": 1.5, "agent_height": 4.5, "agent_max_climb": 0.375, "agent_max_slope": 40},
	]


## The world module's files, as `path -> text`: the collision knobs from `knob_overrides`, the
## ground kinds from `kind_rows` and the size classes from `class_rows` (null: the starting rows).
static func files(knob_overrides: Dictionary = {}, kind_rows: Variant = null, class_rows: Variant = null) -> Dictionary:
	var rows: Array = ground_kind_rows() if kind_rows == null else kind_rows
	var classes: Array = nav_class_rows() if class_rows == null else class_rows
	return {
		ROOT + "world_collision_knobs.json": DataHarness.knobs_text(knobs(knob_overrides)),
		ROOT + "world_ground_kinds.json": DataHarness.rows_text(rows),
		ROOT + "world_nav_classes.json": DataHarness.rows_text(classes),
	}


## Loads the world module's files built from `knob_overrides`, `kind_rows` and `class_rows` with
## the collision schema.
static func run(knob_overrides: Dictionary = {}, kind_rows: Variant = null, class_rows: Variant = null) -> DataHarness:
	var schemas: Array[Schema] = [CollisionSchema.new()]
	return DataHarness.run(files(knob_overrides, kind_rows, class_rows), schemas)
