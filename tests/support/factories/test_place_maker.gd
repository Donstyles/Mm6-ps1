## Builds the in-memory test place (ADR-0008 Decision 12; world structure story 006): two cells
## of 64 m that straddle x = 64 (`0_0` and `1_0`), two collision chunks each, one navigation mesh
## per size class (cell `1_0` has none for the second class), one part, and two rooms, one with a
## sound id. No file is written; every path names a resource in `TestPlace.resources`.
##
## The geometry, in place coordinates (cells are built in place, so origin is identity):
## - `0_0`: chunk 0 a stone floor x 0 to 32; chunk 1 a floor x 32 to 64, stone to x 48 then wade.
##   Probe straight down at (5, 0, 9), inside a triangle. Rooms shared: room 0 (`hall`, sound
##   `hall_hum`) for z 0 to 32, room 1 (`yard`, no sound) for z 40 to 64, and no box for z 32
##   to 40.
## - `1_0`: chunk 0 a grass floor x 64 to 128; chunk 1 a `body_only` wall at x 120 to 121.
##   Probe down at (85, 0, 9). One room: 1.
## - The part `test_place/part/crate`, a wood box 4 m wide and 1.5 m tall, rests at (6, 0, 9): right
##   under cell `0_0`'s probe, so the probe passes only with every part body excluded.
##
## Usage:
## [codeblock]
## var place: TestPlace = TestPlaceMaker.make()
## [/codeblock]
class_name TestPlaceMaker
extends RefCounted

const PLACE_NAME: StringName = &"test_place"
const ROOT: String = "res://assets/baked/test_place"
const CELL_SIZE: float = 64.0
const NAV_CELL_SIZE: float = 0.125
const NAV_CELL_HEIGHT: float = 0.125
## The floor's quads, in metres.
const QUAD: float = 16.0
const FALL_OUT: float = -20.0
## Each probe starts this high and is twice as long.
const PROBE_HEIGHT: float = 10.0
## Every probe's start in plan, per cell.
const PROBE_0_0: Vector2 = Vector2(5.0, 9.0)
const PROBE_1_0: Vector2 = Vector2(85.0, 9.0)
const STONE: StringName = &"stone"
const WADE: StringName = &"wade"
const GRASS: StringName = &"grass"
const WOOD: StringName = &"wood"
const PART_ID: StringName = &"test_place/part/crate"
const PART_KIND: StringName = &"crate"
const PART_AT: Vector3 = Vector3(6.0, 0.0, 9.0)
const PART_HALF: float = 2.0
const PART_TOP: float = 1.5
const HALL_SOUND: StringName = &"hall_hum"
## Room boxes run from below the floor to above every wall.
const ROOM_LOW: float = -5.0
const ROOM_HIGH: float = 30.0
## In cell `0_0`, room 0 holds z 0 to 32 and room 1 z 40 to 64.
const HALL_END_Z: float = 32.0
const YARD_START_Z: float = 40.0
const WALL_X: float = 120.0
const WALL_TOP: float = 4.0
const ARRIVAL_ID: String = "test_place/arrival/gate"
const ARRIVAL_AT: Vector3 = Vector3(16.0, 0.0, 16.0)
## Bytes of baked light per face (ADR-0001 Decision 14).
const LIGHT_BYTES: int = 12


## Makes the test place.
static func make() -> TestPlace:
	var place: TestPlace = TestPlace.new()
	place.place_name = PLACE_NAME
	place.cell_size = CELL_SIZE
	place.nav_cell_size = NAV_CELL_SIZE
	place.nav_cell_height = NAV_CELL_HEIGHT
	place.nav_classes = nav_classes()
	var manifest: PlaceManifest = PlaceManifest.new()
	manifest.sun_direction = Vector3(0.3, 1.0, 0.2).normalized()
	manifest.haze = HazeFigures.new()
	manifest.haze.reach = 100.0
	manifest.haze_colour = Color(0.5, 0.5, 0.6, 1.0)
	manifest.fall_out_height = FALL_OUT
	manifest.nav_classes = nav_classes()
	manifest.rooms = _rooms()
	manifest.cells = [_cell_0_0(place), _cell_1_0(place)] as Array[PlaceCell]
	manifest.parts = [_part(place)] as Array[PlacePart]
	var arrival: PlacementInfo = PlacementInfo.new()
	arrival.id = ARRIVAL_ID
	arrival.kind = &"arrival"
	arrival.arrival = true
	arrival.transform = Transform3D(Basis.IDENTITY, ARRIVAL_AT)
	manifest.placements = [arrival] as Array[PlacementInfo]
	place.manifest = manifest
	return place


## The two size classes the place is baked for, in order.
static func nav_classes() -> Array[NavClass]:
	var classes: Array[NavClass] = []
	for row: Array in [[&"small", 0.25, 0.75], [&"party", 0.4, 1.8]]:
		var nav_class: NavClass = NavClass.new()
		nav_class.name = row[0]
		nav_class.agent_radius = row[1]
		nav_class.agent_height = row[2]
		nav_class.agent_max_climb = 0.5
		nav_class.agent_max_slope = 45.0
		classes.append(nav_class)
	return classes


## A flat `NavigationMesh` over `square` at height 0, in place coordinates.
static func flat_nav_mesh(square: Rect2) -> NavigationMesh:
	var mesh: NavigationMesh = NavigationMesh.new()
	mesh.cell_size = NAV_CELL_SIZE
	mesh.cell_height = NAV_CELL_HEIGHT
	var a: Vector2 = square.position
	var b: Vector2 = square.end
	mesh.vertices = PackedVector3Array([Vector3(a.x, 0.0, a.y), Vector3(b.x, 0.0, a.y),
			Vector3(b.x, 0.0, b.y), Vector3(a.x, 0.0, b.y)])
	mesh.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	return mesh


## A concave shape of `faces`, two-sided as the bake writes it.
static func shape_of(faces: PackedVector3Array) -> ConcavePolygonShape3D:
	var shape: ConcavePolygonShape3D = ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	return shape


## A packed scene of one empty `Node3D` named `root_name` (meshes only; no script).
static func empty_scene(root_name: String) -> PackedScene:
	var root: Node3D = Node3D.new()
	root.name = root_name
	var scene: PackedScene = PackedScene.new()
	scene.pack(root)
	root.free()
	return scene


static func _rooms() -> Array[RoomInfo]:
	var hall: RoomInfo = RoomInfo.new()
	hall.name = &"hall"
	hall.sound = HALL_SOUND
	hall.boxes = [AABB(Vector3(0.0, ROOM_LOW, 0.0), Vector3(CELL_SIZE, ROOM_HIGH - ROOM_LOW,
			HALL_END_Z))] as Array[AABB]
	var yard: RoomInfo = RoomInfo.new()
	yard.name = &"yard"
	yard.open_air = true
	yard.boxes = [AABB(Vector3(0.0, ROOM_LOW, YARD_START_Z), Vector3(CELL_SIZE * 2.0,
			ROOM_HIGH - ROOM_LOW, CELL_SIZE - YARD_START_Z))] as Array[AABB]
	return [hall, yard] as Array[RoomInfo]


static func _cell_0_0(place: TestPlace) -> PlaceCell:
	var cell: PlaceCell = _cell_base(place, "0_0", 0)
	var left: PackedVector3Array = ScratchSpace.floor_faces(0.0, 0.0, CELL_SIZE / 2.0, CELL_SIZE, 0.0, QUAD)
	var stone_right: PackedVector3Array = ScratchSpace.floor_faces(CELL_SIZE / 2.0, 0.0,
			CELL_SIZE * 0.75, CELL_SIZE, 0.0, QUAD)
	var right: PackedVector3Array = stone_right.duplicate()
	right.append_array(ScratchSpace.floor_faces(CELL_SIZE * 0.75, 0.0, CELL_SIZE, CELL_SIZE, 0.0, QUAD))
	cell.chunks = [
		_chunk(place, cell, 0, left, [STONE] as Array[StringName],
				PackedInt32Array([left.size() / 3]), false),
		_chunk(place, cell, 1, right, [STONE, WADE] as Array[StringName],
				PackedInt32Array([stone_right.size() / 3, right.size() / 3]), false),
	] as Array[CellChunk]
	cell.probe = _probe(PROBE_0_0)
	var rooms: CellRooms = CellRooms.new()
	rooms.boxes = [place_room_box(0.0, HALL_END_Z), place_room_box(YARD_START_Z, CELL_SIZE)] as Array[AABB]
	rooms.box_rooms = PackedInt32Array([0, 1])
	cell.rooms = rooms
	_nav(place, cell, [true, true] as Array[bool])
	return cell


static func _cell_1_0(place: TestPlace) -> PlaceCell:
	var cell: PlaceCell = _cell_base(place, "1_0", 1)
	var floor_faces: PackedVector3Array = ScratchSpace.floor_faces(CELL_SIZE, 0.0, CELL_SIZE * 2.0,
			CELL_SIZE, 0.0, QUAD)
	var wall: PackedVector3Array = ScratchSpace.box_faces(Vector3(WALL_X, 0.0, 0.0),
			Vector3(WALL_X + 1.0, WALL_TOP, CELL_SIZE))
	cell.chunks = [
		_chunk(place, cell, 0, floor_faces, [GRASS] as Array[StringName],
				PackedInt32Array([floor_faces.size() / 3]), false),
		_chunk(place, cell, 1, wall, [STONE] as Array[StringName],
				PackedInt32Array([wall.size() / 3]), true),
	] as Array[CellChunk]
	cell.probe = _probe(PROBE_1_0)
	var rooms: CellRooms = CellRooms.new()
	rooms.single_room = 1
	cell.rooms = rooms
	_nav(place, cell, [true, false] as Array[bool])
	return cell


## A room box of cell `0_0` from `z0` to `z1`.
static func place_room_box(z0: float, z1: float) -> AABB:
	return AABB(Vector3(0.0, ROOM_LOW, z0), Vector3(CELL_SIZE, ROOM_HIGH - ROOM_LOW, z1 - z0))


static func _cell_base(place: TestPlace, cell_id: String, x: int) -> PlaceCell:
	var cell: PlaceCell = PlaceCell.new()
	cell.cell_id = cell_id
	cell.square = Rect2(CELL_SIZE * x, 0.0, CELL_SIZE, CELL_SIZE)
	cell.bounds = AABB(Vector3(CELL_SIZE * x, -1.0, 0.0), Vector3(CELL_SIZE, PROBE_HEIGHT + 1.0, CELL_SIZE))
	cell.scene_path = "%s/%s/cell.scn" % [ROOT, cell_id]
	place.resources[cell.scene_path] = empty_scene("cell")
	return cell


static func _chunk(place: TestPlace, cell: PlaceCell, n: int, faces: PackedVector3Array,
		kinds: Array[StringName], ends: PackedInt32Array, body_only: bool) -> CellChunk:
	var chunk: CellChunk = CellChunk.new()
	chunk.path = "%s/%s/collision_%d.res" % [ROOT, cell.cell_id, n]
	chunk.triangle_count = faces.size() / 3
	chunk.ground_kinds = kinds
	chunk.ground_face_ends = ends
	chunk.body_only = body_only
	if not body_only:
		chunk.face_light = PackedByteArray()
		chunk.face_light.resize(chunk.triangle_count * LIGHT_BYTES)
		for i: int in chunk.face_light.size():
			chunk.face_light[i] = (i + n) % 256
	place.resources[chunk.path] = shape_of(faces)
	return chunk


static func _probe(at: Vector2) -> CellProbe:
	var probe: CellProbe = CellProbe.new()
	probe.from = Vector3(at.x, PROBE_HEIGHT, at.y)
	probe.direction = Vector3.DOWN
	probe.length = PROBE_HEIGHT * 2.0
	probe.expected_hit = Vector3(at.x, 0.0, at.y)
	return probe


static func _nav(place: TestPlace, cell: PlaceCell, has_mesh: Array[bool]) -> void:
	var paths: PackedStringArray = PackedStringArray()
	var classes: Array[NavClass] = nav_classes()
	for k: int in classes.size():
		if not has_mesh[k]:
			paths.append("")
			continue
		var path: String = "%s/%s/nav_%s.res" % [ROOT, cell.cell_id, classes[k].name]
		place.resources[path] = flat_nav_mesh(cell.square)
		paths.append(path)
	cell.nav_paths = paths


static func _part(place: TestPlace) -> PlacePart:
	var part: PlacePart = PlacePart.new()
	part.id = PART_ID
	part.kind = PART_KIND
	part.style = PlacePart.Style.MOVER
	part.rest_transform = Transform3D(Basis.IDENTITY, PART_AT)
	part.start_room = 0
	part.scene_path = "%s/parts/crate/part.scn" % ROOT
	part.shape_path = "%s/parts/crate/shape.res" % ROOT
	var faces: PackedVector3Array = ScratchSpace.box_faces(Vector3(-PART_HALF, 0.0, -PART_HALF),
			Vector3(PART_HALF, PART_TOP, PART_HALF))
	part.ground_kinds = [WOOD] as Array[StringName]
	part.ground_face_ends = PackedInt32Array([faces.size() / 3])
	place.resources[part.scene_path] = empty_scene("part")
	place.resources[part.shape_path] = shape_of(faces)
	return part
