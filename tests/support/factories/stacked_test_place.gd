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
