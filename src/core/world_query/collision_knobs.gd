## The collision knobs (`assets/data/world/world_collision_knobs.json`; ADR-0010 Decision 14 and
## Key Interfaces, with ADR-0013 Decision 8's three counts and ADR-0020 Decision 5's Still cap and
## wake ceiling), read once at Boot stage 2 and sealed
## (ADR-0007 Decision 7). Every later story of the world-queries epic reads its numbers here.
class_name CollisionKnobs
extends RefCounted

## Gap a body keeps from what stopped it, 0.001 m (Decision 3).
var skin: float:
	set(value):
		if _write_ok(&"skin"):
			skin = value
## Margin of a sweep's rest info on a hit, 0.02 m (Decision 2).
var rest_margin: float:
	set(value):
		if _write_ok(&"rest_margin"):
			rest_margin = value
## A first hit this near a ray's start falls under the start rule, 0.001 m (Decision 2).
var ray_start_skin: float:
	set(value):
		if _write_ok(&"ray_start_skin"):
			ray_start_skin = value
## How far off the surface the start rule re-casts, 0.002 m (Decision 2).
var ray_recast_offset: float:
	set(value):
		if _write_ok(&"ray_recast_offset"):
			ray_recast_offset = value
## Less flat progress than this in a piece is no progress, 0.0001 m (Decision 3).
var progress_min: float:
	set(value):
		if _write_ok(&"progress_min"):
			progress_min = value
## Side of the mover registry's grid cells, 4 m (Decision 8).
var registry_grid: float:
	set(value):
		if _write_ok(&"registry_grid"):
			registry_grid = value
## Cells round the creature's cell a path searches: 1 is the 3 x 3 (Decision 12).
var nav_window: int:
	set(value):
		if _write_ok(&"nav_window"):
			nav_window = value
## A path ending this near its goal, flat, has reached it, 0.5 m (Decision 12).
var path_goal_tolerance: float:
	set(value):
		if _write_ok(&"path_goal_tolerance"):
			path_goal_tolerance = value
## Most living creatures in the held place, 24 (ADR-0013 Decision 8).
var creatures_awake_max: int:
	set(value):
		if _write_ok(&"creatures_awake_max"):
			creatures_awake_max = value
## Paths the path queue serves a frame, 1 to 3 (ADR-0013 Decision 8).
var paths_per_frame_max: int:
	set(value):
		if _write_ok(&"paths_per_frame_max"):
			paths_per_frame_max = value
## Most ground rays a creature a frame, gap rays counted, 12 (ADR-0013 Decision 8).
var probe_rays_max: int:
	set(value):
		if _write_ok(&"probe_rays_max"):
			probe_rays_max = value
## Most Still creatures in the held place, 24; 0 is no Still tier (ADR-0020 Decision 5).
var creatures_still_max: int:
	set(value):
		if _write_ok(&"creatures_still_max"):
			creatures_still_max = value
## Most Active creatures when harm or a cry wakes past `creatures_awake_max`, 32, never under it
## (ADR-0020 Decision 7; ADR-0013's named worst frame (g)).
var creatures_active_ceiling: int:
	set(value):
		if _write_ok(&"creatures_active_ceiling"):
			creatures_active_ceiling = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("CollisionKnobs: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from the checked knobs.
static func from_row(row: Dictionary) -> CollisionKnobs:
	var record: CollisionKnobs = CollisionKnobs.new()
	record.skin = row["skin"]
	record.rest_margin = row["rest_margin"]
	record.ray_start_skin = row["ray_start_skin"]
	record.ray_recast_offset = row["ray_recast_offset"]
	record.progress_min = row["progress_min"]
	record.registry_grid = row["registry_grid"]
	record.nav_window = row["nav_window"]
	record.path_goal_tolerance = row["path_goal_tolerance"]
	record.creatures_awake_max = row["creatures_awake_max"]
	record.paths_per_frame_max = row["paths_per_frame_max"]
	record.probe_rays_max = row["probe_rays_max"]
	record.creatures_still_max = row["creatures_still_max"]
	record.creatures_active_ceiling = row["creatures_active_ceiling"]
	record._sealed = true
	return record


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("CollisionKnobs is read-only: %s" % field)
	return not _sealed
