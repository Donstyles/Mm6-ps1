## World structure's knobs (`assets/data/world/world_knobs.json`; ADR-0008 Key Interfaces
## `WorldTuning`, ADR-0007's form), read once at Boot stage 2 through `WorldSchema` and sealed
## (ADR-0007 Decision 7). Read by `LoadPlaceTask` (`load_steps_per_slice`) and by App at Boot
## stage 7 (`launch_place`, checked against the catalog, and `launch_arrival`, checked against its
## manifest; `cell_size`, `nav_cell_size` and `nav_cell_height` for `CellStates` and `NavMaps`) and
## stage 13 (`launch_place`, and `launch_arrival` for the placing task, world story 013c).
##
## Usage:
## [codeblock]
## var tuning: WorldTuning = data.knobs(WorldSchema.KNOBS_FILE_ID) as WorldTuning   # App, stage 2
## var budget: int = tuning.load_steps_per_slice
## var cells: CellStates = CellStates.new(tuning.cell_size, classes.size())        # App, stage 7
## var first: LoadingTask = world.load_place_task(tuning.launch_place)            # App, stage 13
## [/codeblock]
class_name WorldTuning
extends RefCounted

## Main-thread steps a `LoadPlaceTask` slice runs at most: whole, 1 to 64; starts at 1 and is
## raised only from a benchmark file (ADR-0013 Decision 6).
var load_steps_per_slice: int:
	set(value):
		if _write_ok(&"load_steps_per_slice"):
			load_steps_per_slice = value

## The place the launch Loading builds (ADR-0008 Decision 4, the combat-room launch row; world
## story 013). App checks it against the catalog at stage 7: refused or unknown is a `STOP`.
## `&""` in a record built from a row without it (tests).
var launch_place: StringName:
	set(value):
		if _write_ok(&"launch_place"):
			launch_place = value

## The arrival placement of `launch_place` the launch Loading places the party at (ADR-0008
## Decision 4's `place_at(room arrival id)`; world story 013c), a `PlacementInfo.id` such as
## `gate_court/arrival/road`. App checks it against the launch place's manifest at stage 7: one the
## manifest does not hold as an arrival is a `STOP`. `""` in a record built from a row without it.
var launch_arrival: String:
	set(value):
		if _write_ok(&"launch_arrival"):
			launch_arrival = value

## The side of every cell's square in metres, as the bake cuts places (ADR-0001; the bake's
## `place_bake_knobs.json` `cell_size`). `CellStates` is made with it at stage 7. 0 in a record
## built from a row without it (tests).
var cell_size: float:
	set(value):
		if _write_ok(&"cell_size"):
			cell_size = value

## The navigation cell size and height in metres the bake's navigation meshes are built with
## (`place_nav_knobs.json`), each class map's own (ADR-0008 Decision 5). `NavMaps` is made with them
## at stage 7. 0 in a record built from a row without them (tests).
var nav_cell_size: float:
	set(value):
		if _write_ok(&"nav_cell_size"):
			nav_cell_size = value

var nav_cell_height: float:
	set(value):
		if _write_ok(&"nav_cell_height"):
			nav_cell_height = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("WorldTuning: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from the checked knobs. Only `load_steps_per_slice` is required of a row
## (the place harness builds one with it alone); the shipped file's schema requires every knob.
static func from_row(row: Dictionary) -> WorldTuning:
	var record: WorldTuning = WorldTuning.new()
	record.load_steps_per_slice = int(row["load_steps_per_slice"])
	record.launch_place = StringName(str(row.get("launch_place", "")))
	record.launch_arrival = str(row.get("launch_arrival", ""))
	record.cell_size = float(row.get("cell_size", 0.0))
	record.nav_cell_size = float(row.get("nav_cell_size", 0.0))
	record.nav_cell_height = float(row.get("nav_cell_height", 0.0))
	record._sealed = true
	return record


## True once built by `from_row`: every field is read-only.
func is_sealed() -> bool:
	return _sealed


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("WorldTuning is read-only: %s" % field)
	return not _sealed
