## World structure story 002: `NavMaps` makes one active navigation map per size class with async
## iterations off, keeps each cell's region per class, and frees every map at teardown (ADR-0008
## Decision 5, Guideline 8, Key Interfaces `NavMaps`; ADR-0010 Decision 12).
##
## Criterion 2 awaits real physics ticks in the tree: hand-stepped frames never sync navigation
## (ADR-0008 P5). A map left at exit prints "RID allocations of type '8NavMap3D' were leaked at
## exit" (probed on 4.7.2), which `tests/run.sh` fails on, so the engine's leak report is checked
## by every run of this suite.
##
## Measured on 4.7.2: `NavigationServer3D` setters and `free_rid` are queued and applied at the
## sync that ends a physics tick, so a map's settings read back, and a freed map leaves `get_maps()`,
## only in the next tick: two awaited physics ticks from the call (probed). The tests await `APPLY_TICKS`.
extends "res://tests/support/test_case.gd"

## The bake's navigation cell size and height (ADR-0001 Decision 15).
const CELL_SIZE: float = 0.125
const CELL_HEIGHT: float = 0.125
## Physics ticks within which a map syncs (probe Q: the next tick).
const SYNC_TICKS: int = 2
## Physics ticks after which queued server commands have been applied.
const APPLY_TICKS: int = 2
## The flat navigation mesh's half side, in metres.
const HALF: float = 4.0

var _maps: NavMaps
var _regions: Array[RID] = []


func after_each() -> void:
	for region: RID in _regions:
		NavigationServer3D.free_rid(region)
	_regions.clear()
	if _maps != null:
		_maps.teardown()
	_maps = null


func _classes() -> Array[NavClass]:
	var classes: Array[NavClass] = []
	for row: Array in [[&"small", 0.25, 0.75], [&"party", 0.4, 1.8], [&"large", 0.75, 2.5],
			[&"huge", 1.25, 4.0]]:
		var nav_class: NavClass = NavClass.new()
		nav_class.name = row[0]
		nav_class.agent_radius = row[1]
		nav_class.agent_height = row[2]
		nav_class.agent_max_climb = 0.5
		nav_class.agent_max_slope = 45.0
		classes.append(nav_class)
	return classes


func _flat_mesh() -> NavigationMesh:
	var mesh: NavigationMesh = NavigationMesh.new()
	mesh.cell_size = CELL_SIZE
	mesh.cell_height = CELL_HEIGHT
	mesh.vertices = PackedVector3Array([Vector3(-HALF, 0.0, -HALF), Vector3(HALF, 0.0, -HALF),
			Vector3(HALF, 0.0, HALF), Vector3(-HALF, 0.0, HALF)])
	mesh.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	return mesh


func _region_on(map: RID) -> RID:
	var region: RID = NavigationServer3D.region_create()
	_regions.append(region)
	NavigationServer3D.region_set_use_async_iterations(region, false)
	NavigationServer3D.region_set_navigation_mesh(region, _flat_mesh())
	NavigationServer3D.region_set_map(region, map)
	return region


func test_four_classes_make_four_distinct_active_async_off_maps() -> void:
	# Arrange and act
	_maps = NavMaps.new(_classes(), CELL_SIZE, CELL_HEIGHT)
	await physics_frames(APPLY_TICKS)
	# Assert
	assert_eq(_maps.class_count(), 4)
	var seen: Array[RID] = []
	for size_class: int in _maps.class_count():
		var map: RID = _maps.map_of(size_class)
		assert_true(map.is_valid(), "class %d valid" % size_class)
		assert_false(seen.has(map), "class %d distinct" % size_class)
		seen.append(map)
		assert_true(NavigationServer3D.get_maps().has(map), "class %d is a server map" % size_class)
		assert_true(NavigationServer3D.map_is_active(map), "class %d active" % size_class)
		assert_false(NavigationServer3D.map_get_use_async_iterations(map), "class %d async off" % size_class)
		assert_eq(NavigationServer3D.map_get_cell_size(map), CELL_SIZE, "class %d cell size" % size_class)
		assert_eq(NavigationServer3D.map_get_cell_height(map), CELL_HEIGHT, "class %d cell height" % size_class)
	assert_eq(_maps.map_of(-1), RID(), "class below range")
	assert_eq(_maps.map_of(4), RID(), "class past range")
	assert_false(ProjectSettings.get_setting("navigation/world/map_use_async_iterations"))
	assert_false(ProjectSettings.get_setting("navigation/world/region_use_async_iterations"))


func test_a_region_added_syncs_within_two_ticks_and_an_empty_map_moves_from_zero() -> void:
	# Arrange
	_maps = NavMaps.new(_classes(), CELL_SIZE, CELL_HEIGHT)
	var map: RID = _maps.map_of(0)
	var empty_map: RID = _maps.map_of(1)
	await physics_frames(SYNC_TICKS)
	var id_at_add: int = NavigationServer3D.map_get_iteration_id(map)
	# Act
	_region_on(map)
	await physics_frames(SYNC_TICKS)
	# Assert
	assert_true(NavigationServer3D.map_get_iteration_id(map) > id_at_add,
			"class 0 moved past %d" % id_at_add)
	assert_true(NavigationServer3D.map_get_iteration_id(empty_map) > 0, "empty class 1 moved from 0")


func test_regions_are_kept_per_cell_and_class_and_cleared_without_the_maps() -> void:
	# Arrange
	_maps = NavMaps.new(_classes(), CELL_SIZE, CELL_HEIGHT)
	var region_a: RID = _region_on(_maps.map_of(0))
	var region_b: RID = _region_on(_maps.map_of(0))
	# Act
	_maps.set_region("0_0", 0, region_a)
	_maps.set_region("1_0", 0, region_b)
	# Assert
	assert_eq(_maps.region_of("0_0", 0), region_a)
	assert_eq(_maps.region_of("1_0", 0), region_b)
	assert_eq(_maps.region_of("0_0", 1), RID(), "a class never set")
	assert_eq(_maps.region_of("5_5", 0), RID(), "a cell never set")
	assert_eq(_maps.region_of("0_0", 9), RID(), "a class past range")
	_maps.clear_regions()
	assert_eq(_maps.region_of("0_0", 0), RID(), "cleared 0_0")
	assert_eq(_maps.region_of("1_0", 0), RID(), "cleared 1_0")
	for size_class: int in _maps.class_count():
		assert_true(NavigationServer3D.get_maps().has(_maps.map_of(size_class)), "map %d kept" % size_class)


func test_teardown_twice_frees_every_map() -> void:
	# Arrange
	_maps = NavMaps.new(_classes(), CELL_SIZE, CELL_HEIGHT)
	var made: Array[RID] = []
	for size_class: int in _maps.class_count():
		made.append(_maps.map_of(size_class))
	_maps.set_region("0_0", 0, RID())
	# Act
	_maps.teardown()
	_maps.teardown()
	await physics_frames(APPLY_TICKS)
	# Assert
	var live: Array[RID] = NavigationServer3D.get_maps()
	for map: RID in made:
		assert_false(live.has(map), "map freed")
	for size_class: int in made.size():
		assert_eq(_maps.map_of(size_class), RID(), "map_of %d after teardown" % size_class)
	assert_eq(_maps.region_of("0_0", 0), RID(), "no region after teardown")
