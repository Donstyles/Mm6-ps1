## One active `NavigationServer3D` map per size class, async iterations off, made at Boot with the
## bake's navigation cell size and height (ADR-0008 Decision 5, Guideline 8; ADR-0010 Decision
## 12). Also keeps the held place's region of each cell per class, for a path's included regions.
##
## `NavMaps` frees the maps only. Regions belong to the ledger (`LoadedPlace`), which frees them
## in `free_held`; `clear_regions()` forgets them here. `map_force_update` is never called: a region
## is ready once `map_get_iteration_id(map_of(class))` has moved past the id recorded at its add,
## the next physics tick (probe Q; a map never made active never syncs).
##
## Not thread-safe: main thread only (ADR-0008 Guidelines: server calls on the main thread).
## `region_of` and `map_of` allocate nothing.
##
## Usage:
## [codeblock]
## var maps: NavMaps = NavMaps.new(classes, 0.125, 0.125)   # Boot stage 7, the data file's list
## var region: RID = NavigationServer3D.region_create()     # World structure, at a cell's load
## NavigationServer3D.region_set_map(region, maps.map_of(0))
## maps.set_region("0_0", 0, region)
## query.included_regions = [maps.region_of("0_0", 0)]     # ServerNavQuery
## maps.clear_regions()                                    # free_held, after the ledger freed them
## maps.teardown()                                         # WorldStructure.teardown(); safe twice
## [/codeblock]
class_name NavMaps
extends RefCounted

var _maps: Array[RID] = []
var _class_count: int = 0
# Cell id -> row in `_regions`; a row is `_class_count` RIDs, class-ordered.
var _rows: Dictionary[String, int] = {}
var _regions: Array[RID] = []


## Makes one map per entry of `classes` (the data file's list, in its order), each made active with
## async iterations off and the bake's `cell_size` and `cell_height`. Server calls: main thread.
func _init(classes: Array[NavClass], cell_size: float, cell_height: float) -> void:
	_class_count = classes.size()
	for size_class: int in _class_count:
		var map: RID = NavigationServer3D.map_create()
		NavigationServer3D.map_set_cell_size(map, cell_size)
		NavigationServer3D.map_set_cell_height(map, cell_height)
		NavigationServer3D.map_set_use_async_iterations(map, false)
		NavigationServer3D.map_set_active(map, true)
		_maps.append(map)


## The map of `size_class`; `RID()` for a class out of range or after `teardown()`.
func map_of(size_class: int) -> RID:
	if size_class < 0 or size_class >= _maps.size():
		return RID()
	return _maps[size_class]


## The number of size classes, one map each. Kept after `teardown()`.
func class_count() -> int:
	return _class_count


## The held place's region of `cell_id` for `size_class`; `RID()` when not set, out of range, or
## cleared. Every region stays on its class's one map (ADR-0010 Decision 12).
func region_of(cell_id: String, size_class: int) -> RID:
	if size_class < 0 or size_class >= _class_count:
		return RID()
	var row: int = _rows.get(cell_id, -1)
	if row < 0:
		return RID()
	return _regions[row * _class_count + size_class]


## World structure only: enters `region` as `cell_id`'s for `size_class`, in the call that makes it.
## Does nothing for a class out of range or after `teardown()`.
func set_region(cell_id: String, size_class: int, region: RID) -> void:
	if size_class < 0 or size_class >= _maps.size():
		return
	var row: int = _rows.get(cell_id, -1)
	if row < 0:
		row = _rows.size()
		_rows[cell_id] = row
		for i: int in _class_count:
			_regions.append(RID())
	_regions[row * _class_count + size_class] = region


## Forgets every region (the ledger frees them); the maps stay. Called by `free_held`.
func clear_regions() -> void:
	_rows.clear()
	_regions.clear()


## Frees every map and forgets every region. Safe to call twice. Free the regions on the maps
## first (the ledger's `free_held`): `NavMaps` does not own them.
func teardown() -> void:
	clear_regions()
	for map: RID in _maps:
		NavigationServer3D.free_rid(map)
	_maps.clear()
