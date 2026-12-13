## The collision knobs' test data, built in memory (ADR-0010 Key Interfaces' starting values,
## ADR-0013 Decision 8's counts) and a loader over a `MemoryDataSource`. No file is read.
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
	}
	values.merge(overrides, true)
	return values


## The world module's collision knobs file, as `path -> text`.
static func files(knob_overrides: Dictionary = {}) -> Dictionary:
	return {ROOT + "world_collision_knobs.json": DataHarness.knobs_text(knobs(knob_overrides))}


## Loads the knobs file built from `knob_overrides` with the collision schema.
static func run(knob_overrides: Dictionary = {}) -> DataHarness:
	var schemas: Array[Schema] = [CollisionSchema.new()]
	return DataHarness.run(files(knob_overrides), schemas)
