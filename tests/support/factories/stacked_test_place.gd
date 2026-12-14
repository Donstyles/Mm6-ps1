## The stacked test place of place pipeline story 076: `TestPlaceMaker`'s place with a third room,
## the loft (room 2), stacked over the hall in cell `0_0`, so that cell holds two rooms on two floors
## and the yard; its pieces and `piece_lookup` as the bake numbers them (cell order, then room
## order in a cell); and cell scenes and a part picture made of `MeshInstance3D`s named and tagged
## as `PlaceCellWriter` writes them (`room_<n>_<shader>`, metadata `room`). No file is written.
##
## The pieces: 0 is `0_0` room 0 (hall), 1 is `0_0` room 1 (yard), 2 is `0_0` room 2 (loft), 3 is
## `1_0` room 1. `PIECE_MESHES` gives how many meshes each has; one mesh of `0_0` has room -1 and
## joins no piece.
##
## Example:
## [codeblock]
## var harness: PlaceHarness = PlaceHarness.new(scene_root, StackedTestPlace.make())
## [/codeblock]
class_name StackedTestPlace
extends RefCounted

## The loft's room number, and its box's floor and ceiling over the hall, m.
const LOFT_ROOM: int = 2
const LOFT_LOW: float = 30.0
const LOFT_HIGH: float = 40.0
## The metadata the cell writer tags each mesh with.
const ROOM_META: StringName = &"room"
## Per cell id, its scene's meshes in tree order: [name, room].
const CELL_MESHES: Dictionary = {
	"0_0": [["room_0_stone", 0], ["room_0_plaster", 0], ["room_1_stone", 1], ["room_2_wood", 2],
			["room_2_wood__planks", 2], ["room_-1_stone", -1]],
	"1_0": [["room_1_grass", 1], ["room_1_stone", 1]],
}
## Each piece's mesh count, by piece number.
const PIECE_MESHES: Array[int] = [2, 1, 2, 2]
## The part picture's meshes: two under its root, one under the second.
const PART_MESHES: int = 3


## The layered variant (place pipeline story 022, lead ruling 3): `make()`'s place with the loft
## shortened to end at `LOFT_END_Z` and room 3, the grating, from there to the hall's end at the
## loft's height, over the hall; the yard is the open air; a visibility table; a crowd of `CROWD`
## stand-in movers' pictures registered as parts on the hall's floor; and a lift part that travels.
const GRATING_ROOM: int = 3
const LOFT_END_Z: float = 24.0
## The layered place's pieces: cell `0_0` hall, yard, loft and grating, then cell `1_0` room 1.
const HALL: int = 0
const YARD: int = 1
const LOFT: int = 2
const GRATING: int = 3
const FAR_CELL: int = 4
## Each layered piece's mesh count, by piece number.
const LAYERED_PIECE_MESHES: Array[int] = [2, 1, 2, 1, 2]
## Each layered piece's row of the table: one byte, bit `p` for piece `p`. The hall sees the yard,
## the grating and the far cell, never the loft; the loft sees only itself and the grating; the
## grating sees the hall, the loft and itself.
const LAYERED_ROWS: Array[int] = [0b11011, 0b10011, 0b01100, 0b01101, 0b10011]
## The crowd: parts 1 to `CROWD` (part 0 is `TestPlaceMaker`'s crate, also on the hall's floor),
## `CROWD_COLUMNS` a row, one mesh each.
const CROWD: int = 24
const CROWD_COLUMNS: int = 8
const CROWD_FIRST: Vector3 = Vector3(13.0, 0.0, 6.0)
const CROWD_STEP: Vector2 = Vector2(6.0, 9.0)
## The lift: the last part, travelling, at rest on the loft's floor; its picture has one mesh.
const LIFT_PART: int = CROWD + 1
const LIFT_AT: Vector3 = Vector3(40.0, LOFT_LOW, 12.0)
## Every layered part's box in its own frame, so its centre is above the floor it stands on.
const PART_BOX: AABB = AABB(Vector3(-2.0, 0.0, -2.0), Vector3(4.0, 1.5, 4.0))
## Eye points: in the loft, over the grating, in the hall, and above the loft in no room box.
const LOFT_EYE: Vector3 = Vector3(40.0, 35.0, 12.0)
const GRATING_EYE: Vector3 = Vector3(40.0, 35.0, 28.0)
const HALL_EYE: Vector3 = Vector3(40.0, 2.0, 12.0)
const NO_PIECE_EYE: Vector3 = Vector3(40.0, 50.0, 12.0)


## The stacked place, every resource in memory.
static func make() -> TestPlace:
	var place: TestPlace = TestPlaceMaker.make()
	var manifest: PlaceManifest = place.manifest
	var loft: RoomInfo = RoomInfo.new()
	manifest.rooms.append(loft)
	var hall_cell: PlaceCell = place.cell("0_0")
	var rooms: CellRooms = CellRooms.new()
	rooms.boxes = [
		TestPlaceMaker.place_room_box(0.0, TestPlaceMaker.HALL_END_Z),
		TestPlaceMaker.place_room_box(TestPlaceMaker.YARD_START_Z, TestPlaceMaker.CELL_SIZE),
		AABB(Vector3(0.0, LOFT_LOW, 0.0), Vector3(TestPlaceMaker.CELL_SIZE, LOFT_HIGH - LOFT_LOW,
				TestPlaceMaker.HALL_END_Z)),
	] as Array[AABB]
	rooms.box_rooms = PackedInt32Array([0, 1, LOFT_ROOM])
	hall_cell.rooms = rooms
	manifest.pieces = PackedInt32Array([0, 0, 0, 1, 0, LOFT_ROOM, 1, 1])
	manifest.piece_lookup = PackedInt32Array([0, 3])
	for cell: PlaceCell in manifest.cells:
		place.resources[cell.scene_path] = _cell_scene(CELL_MESHES[cell.cell_id])
	place.resources[manifest.parts[0].scene_path] = _part_scene()
	return place


static func _cell_scene(meshes: Array) -> PackedScene:
	var root: Node3D = Node3D.new()
	root.name = "cell"
	for entry: Array in meshes:
		var mesh: MeshInstance3D = MeshInstance3D.new()
		mesh.name = entry[0]
		mesh.set_meta(ROOM_META, entry[1])
		root.add_child(mesh)
		mesh.owner = root
	return _pack(root)


static func _part_scene() -> PackedScene:
	var root: Node3D = Node3D.new()
	root.name = "part"
	var body: MeshInstance3D = MeshInstance3D.new()
	body.name = "body"
	root.add_child(body)
	body.owner = root
	var lid: MeshInstance3D = MeshInstance3D.new()
	lid.name = "lid"
	root.add_child(lid)
	lid.owner = root
	var handle: MeshInstance3D = MeshInstance3D.new()
	handle.name = "handle"
	lid.add_child(handle)
	handle.owner = root
	return _pack(root)


static func _pack(root: Node3D) -> PackedScene:
	var scene: PackedScene = PackedScene.new()
	scene.pack(root)
	root.free()
	return scene


## The layered place (story 022): see `GRATING_ROOM` and the constants after it. Every resource
## in memory; `make()` is unchanged.
static func make_layered() -> TestPlace:
	var place: TestPlace = make()
	var manifest: PlaceManifest = place.manifest
	manifest.rooms[1].open_air = true
	manifest.rooms.append(RoomInfo.new())
	var rooms: CellRooms = place.cell("0_0").rooms
	rooms.boxes = [
		TestPlaceMaker.place_room_box(0.0, TestPlaceMaker.HALL_END_Z),
		TestPlaceMaker.place_room_box(TestPlaceMaker.YARD_START_Z, TestPlaceMaker.CELL_SIZE),
		AABB(Vector3(0.0, LOFT_LOW, 0.0), Vector3(TestPlaceMaker.CELL_SIZE, LOFT_HIGH - LOFT_LOW,
				LOFT_END_Z)),
		AABB(Vector3(0.0, LOFT_LOW, LOFT_END_Z), Vector3(TestPlaceMaker.CELL_SIZE,
				LOFT_HIGH - LOFT_LOW, TestPlaceMaker.HALL_END_Z - LOFT_END_Z)),
	] as Array[AABB]
	rooms.box_rooms = PackedInt32Array([0, 1, LOFT_ROOM, GRATING_ROOM])
	manifest.pieces = PackedInt32Array([0, 0, 0, 1, 0, LOFT_ROOM, 0, GRATING_ROOM, 1, 1])
	manifest.piece_lookup = PackedInt32Array([0, 4])
	var bits: PackedByteArray = PackedByteArray()
	for row: int in LAYERED_ROWS:
		bits.append(row)
	manifest.seen_bits = bits
	var meshes: Array = CELL_MESHES["0_0"].duplicate()
	meshes.append(["room_%d_iron" % GRATING_ROOM, GRATING_ROOM])
	place.resources[place.cell("0_0").scene_path] = _cell_scene(meshes)
	manifest.parts[0].local_box = PART_BOX
	var picture: PackedScene = _one_mesh_scene("mover")
	var faces: PackedVector3Array = ScratchSpace.box_faces(PART_BOX.position, PART_BOX.end)
	var shape: ConcavePolygonShape3D = TestPlaceMaker.shape_of(faces)
	for i: int in CROWD:
		var at: Vector3 = CROWD_FIRST + Vector3(CROWD_STEP.x * (i % CROWD_COLUMNS), 0.0,
				CROWD_STEP.y * (i / CROWD_COLUMNS))
		manifest.parts.append(_layered_part(place, "mover_%02d" % i, at, 0, picture, shape, faces))
	var lift: PlacePart = _layered_part(place, "lift", LIFT_AT, LOFT_ROOM, _one_mesh_scene("lift"),
			shape, faces)
	lift.travels = true
	manifest.parts.append(lift)
	return place


# A mover part named `name_value` standing at `at` in `room`, with `picture` and `shape` entered
# under its own paths.
static func _layered_part(place: TestPlace, name_value: String, at: Vector3, room: int,
		picture: PackedScene, shape: Shape3D, faces: PackedVector3Array) -> PlacePart:
	var part: PlacePart = PlacePart.new()
	part.id = StringName("%s/part/%s" % [TestPlaceMaker.PLACE_NAME, name_value])
	part.kind = TestPlaceMaker.PART_KIND
	part.style = PlacePart.Style.MOVER
	part.rest_transform = Transform3D(Basis.IDENTITY, at)
	part.local_box = PART_BOX
	part.start_room = room
	part.scene_path = "%s/parts/%s/part.scn" % [TestPlaceMaker.ROOT, name_value]
	part.shape_path = "%s/parts/%s/shape.res" % [TestPlaceMaker.ROOT, name_value]
	part.ground_kinds = [TestPlaceMaker.WOOD] as Array[StringName]
	part.ground_face_ends = PackedInt32Array([faces.size() / 3])
	place.resources[part.scene_path] = picture
	place.resources[part.shape_path] = shape
	return part


# A part picture of one mesh under a root named `root_name`.
static func _one_mesh_scene(root_name: String) -> PackedScene:
	var root: Node3D = Node3D.new()
	root.name = root_name
	var mesh: MeshInstance3D = MeshInstance3D.new()
	mesh.name = "mesh"
	root.add_child(mesh)
	mesh.owner = root
	return _pack(root)
