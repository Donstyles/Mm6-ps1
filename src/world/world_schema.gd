## World structure's data (ADR-0008 Key Interfaces `WorldTuning`; ADR-0007): the knobs file
## `assets/data/world/world_knobs.json`. Slug `world`, shared with world queries' `CollisionSchema`
## (one folder, each file claimed by one schema). A value outside its range is a shipped-data
## fault, so the file is refused and Boot stops (ADR-0007 Decision 5's default; no `on_bad`).
##
## Registered at Boot in `BootStages.shipped_schemas()` beside `CollisionSchema`; App reads the
## record with `data.knobs(WorldSchema.KNOBS_FILE_ID) as WorldTuning`.
##
## Usage:
## [codeblock]
## var report: ValidationReport = catalog.load_all(root, [WorldSchema.new()] as Array[Schema])
## var tuning: WorldTuning = catalog.knobs(WorldSchema.KNOBS_FILE_ID) as WorldTuning
## [/codeblock]
class_name WorldSchema
extends Schema

## The knobs file's id.
const KNOBS_FILE_ID: StringName = &"world_knobs"
const _OWNER: StringName = &"ADR-0008"


## Declares `assets/data/world/world_knobs.json`.
func _init() -> void:
	super(&"world")
	var knobs: RowSpec = RowSpec.new()
	# 1 to start (ADR-0013 Decision 6: raised only from a benchmark file); 64 is ADR-0008's ceiling.
	knobs.whole(&"load_steps_per_slice", 1, 64) \
			.means("Main-thread steps a place load runs a slice at most (ADR-0008 Decision 4).") \
			.owned_by(_OWNER)
	knobs_file(KNOBS_FILE_ID, 1, true, knobs, WorldTuning.from_row)
