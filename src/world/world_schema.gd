## World structure's data (ADR-0008 Key Interfaces `WorldTuning`; ADR-0007): the knobs file
## `assets/data/world/world_knobs.json`: the slice budget, the launch place and its arrival, and the bake's cell
## and navigation cell figures. Slug `world`, shared with world queries' `CollisionSchema`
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
## The longest `launch_arrival` a file may hold, in characters: a placement id's form, not a tuning
## value.
const LAUNCH_ARRIVAL_MAX: int = 128


## Declares `assets/data/world/world_knobs.json`.
func _init() -> void:
	super(&"world")
	var knobs: RowSpec = RowSpec.new()
	# 1 to start (ADR-0013 Decision 6: raised only from a benchmark file); 64 is ADR-0008's ceiling.
	knobs.whole(&"load_steps_per_slice", 1, 64) \
			.means("Main-thread steps a place load runs a slice at most (ADR-0008 Decision 4).") \
			.owned_by(_OWNER)
	knobs.ident(&"launch_place") \
			.means("The place the launch Loading builds; refused or unknown in the catalog stops Boot (ADR-0008 Decisions 4, 11).") \
			.owned_by(_OWNER)
	# A placement id (`<place>/arrival/<name>`, ADR-0001), so text rather than an ident.
	knobs.text(&"launch_arrival", 1, LAUNCH_ARRIVAL_MAX) \
			.means("The arrival placement of the launch place the party is placed at; one the place's manifest does not hold stops Boot (ADR-0008 Decision 4; world story 013c).") \
			.owned_by(_OWNER)
	# The bake's own figures (`tools/place/data/place_bake_knobs.json`, `place_nav_knobs.json`);
	# `tests/integration/world/world_knobs_match_bake_test.gd` holds them equal.
	knobs.number(&"cell_size", 8.0, 256.0, &"m") \
			.means("Side of every cell's square, as the bake cuts places (ADR-0001; ADR-0008 Decision 5).") \
			.owned_by(_OWNER)
	knobs.number(&"nav_cell_size", 0.01, 1.0, &"m") \
			.means("Navigation cell size of every class map, the bake's (ADR-0008 Decision 5).") \
			.owned_by(_OWNER)
	knobs.number(&"nav_cell_height", 0.01, 1.0, &"m") \
			.means("Navigation cell height of every class map, the bake's (ADR-0008 Decision 5).") \
			.owned_by(_OWNER)
	knobs_file(KNOBS_FILE_ID, 1, true, knobs, WorldTuning.from_row)
