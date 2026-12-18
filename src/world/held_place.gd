## What the ledger's four read views read (ADR-0008 Decision 6): the held place's name, manifest,
## node, `done` and `played` flags, and the lookup tables made as bodies are entered. One object,
## made by `LoadedPlace` with its views and shared by them, refilled for every place and never
## replaced, so a view taken at Boot answers for whichever place is held. The views hold this, not
## the ledger, so nothing holds the ledger back (no reference cycle).
##
## Written by `LoadedPlace` only; every other reader goes through a view. Not thread-safe: main
## thread only. `room_at` allocates nothing.
##
## Usage (inside `LoadedPlace` and its views only):
## [codeblock]
## var held: HeldPlace = HeldPlace.new()
## held.hold(&"gate_court", manifest, place_node)
## held.room_at(feet)   # -1 in no room box or outside every cell
## held.clear()         # the place is freed
## [/codeblock]
class_name HeldPlace
extends RefCounted

## The held place's name; `&""` when none is held.
var place_name: StringName = &""
## The held place's manifest; null when none is held.
var manifest: PlaceManifest = null
## The held `Place` node; null when none is held (or a test holds none).
var place_node: Node3D = null
## The load reached `DONE` (the store was told).
var done: bool = false
## The place was played (ADR-0008 Decision 4's played flag).
var played: bool = false
## Each chunk body of the held place to its chunk record.
var chunk_of: Dictionary[RID, CellChunk] = {}
## Each chunk body to its light, made once at entry.
var light_of: Dictionary[RID, ChunkLight] = {}
## Each part body of the held place to its part record.
var part_of_body: Dictionary[RID, PlacePart] = {}
## Per piece, the instance RIDs of its meshes: an `Array[RID]` made once at its size and made
## read-only at its cell's scene step, `no_rids` until then. Sized to the piece count by `hold`.
var piece_rids: Array[Array] = []
## Per part, in the manifest's order, the instance RIDs of its picture, the same way.
var part_rids: Array[Array] = []
## The held place's sky, read from the manifest's `sky_path` at the load's sky step (place pipeline
## story 037); null for a place with no sky and when none is held.
var sky: PlaceSky = null
## The held place's far forms, the scene the manifest's `far_path` names, taken at the load's far
## step (place pipeline story 038); null for a place with none and when none is held.
var far_forms: PackedScene = null
## The one empty, read-only array every unfilled slot and every bad index answers.
var no_rids: Array[RID] = _frozen_empty()

# Each cell's square in plan and rooms, in manifest order, made once at `hold`.
var _squares: Array[Rect2] = []
var _rooms: Array[CellRooms] = []


## Holds `manifest` as place `name_value`, its node `node` (may be null); not done, not played.
## Makes the cells' room table (allocates: called inside a place task only).
func hold(name_value: StringName, manifest_value: PlaceManifest, node: Node3D) -> void:
	_size_rids(manifest_value)
	place_name = name_value
	manifest = manifest_value
	place_node = node
	sky = null
	far_forms = null
	done = false
	played = false
	_squares.clear()
	_rooms.clear()
	if manifest == null:
		return
	for cell: PlaceCell in manifest.cells:
		if cell == null:
			continue
		_squares.append(cell.square)
		_rooms.append(cell.rooms)


## True when a place is held.
func is_held() -> bool:
	return manifest != null


## The room number at `point` by `RoomAt.in_cell` over the rooms of the cell whose square holds it
## in plan (`Rect2.has_point`: left and top edges in); -1 outside every cell or with no place held.
func room_at(point: Vector3) -> int:
	var plan: Vector2 = Vector2(point.x, point.z)
	for index: int in _squares.size():
		if _squares[index].has_point(plan):
			return RoomAt.in_cell(_rooms[index], point)
	return -1


## Forgets the place: nothing held, every table empty (the objects kept).
func clear() -> void:
	_size_rids(null)
	place_name = &""
	manifest = null
	place_node = null
	sky = null
	far_forms = null
	done = false
	played = false
	chunk_of.clear()
	light_of.clear()
	part_of_body.clear()
	_squares.clear()
	_rooms.clear()


## The `room` metadata `PlaceCellWriter` tags each cell mesh with (a copy: src does not name tools).
const ROOM_META: StringName = &"room"


## Records, from `scene` (cell `cell_id`'s scene, just instanced), the instance RIDs of each of the
## cell's pieces' meshes: every `MeshInstance3D` in it, the root included, whose `room` metadata is
## the piece's room, in tree order. A mesh with no room, or of a room with no piece in the cell,
## joins no piece (never hidden). Each piece's array is made once at its size, then read-only. Does
## nothing with no manifest, for a cell not in it, or a manifest with no pieces. Allocates (a step).
func record_cell_meshes(cell_id: String, scene: Node) -> void:
	if manifest == null or scene == null:
		return
	var cell: int = -1
	for i: int in manifest.cells.size():
		if manifest.cells[i] != null and manifest.cells[i].cell_id == cell_id:
			cell = i
			break
	if cell < 0 or cell >= manifest.piece_lookup.size():
		return
	var last: int = manifest.piece_lookup[cell + 1] if cell + 1 < manifest.piece_lookup.size() else piece_rids.size()
	var meshes: Array[MeshInstance3D] = _meshes_in(scene)
	for piece: int in range(maxi(manifest.piece_lookup[cell], 0), mini(last, piece_rids.size())):
		piece_rids[piece] = _rids_of(meshes, manifest.pieces[piece * 2 + 1], false)


## Records the instance RIDs of every `MeshInstance3D` in `picture` (the root included, tree order)
## as part `part_id`'s, made once at its size, then read-only. Does nothing for a part not in the
## manifest. Allocates (a step).
func record_part_picture(part_id: StringName, picture: Node) -> void:
	if manifest == null or picture == null:
		return
	for i: int in mini(manifest.parts.size(), part_rids.size()):
		if manifest.parts[i] != null and manifest.parts[i].id == part_id:
			part_rids[i] = _rids_of(_meshes_in(picture), 0, true)
			return


# Sizes the RID tables once for `manifest_value`'s pieces and parts, every slot `no_rids`; empty
# for null.
func _size_rids(manifest_value: PlaceManifest) -> void:
	piece_rids.clear()
	part_rids.clear()
	if manifest_value == null:
		return
	piece_rids.resize(manifest_value.pieces.size() / 2)
	piece_rids.fill(no_rids)
	part_rids.resize(manifest_value.parts.size())
	part_rids.fill(no_rids)


# The instance RIDs of `meshes` whose room is `room` (every one when `every`), in a new array made
# at its size and made read-only; `no_rids` when none.
func _rids_of(meshes: Array[MeshInstance3D], room: int, every: bool) -> Array[RID]:
	var count: int = 0
	for mesh: MeshInstance3D in meshes:
		if every or int(mesh.get_meta(ROOM_META, -1)) == room:
			count += 1
	if count == 0:
		return no_rids
	var rids: Array[RID] = []
	rids.resize(count)
	var at: int = 0
	for mesh: MeshInstance3D in meshes:
		if every or int(mesh.get_meta(ROOM_META, -1)) == room:
			rids[at] = mesh.get_instance()
			at += 1
	rids.make_read_only()
	return rids


# `root` if it is a `MeshInstance3D`, then every one under it, in tree order.
static func _meshes_in(root: Node) -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	if root is MeshInstance3D:
		found.append(root as MeshInstance3D)
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		found.append(node as MeshInstance3D)
	return found


static func _frozen_empty() -> Array[RID]:
	var none: Array[RID] = []
	none.make_read_only()
	return none
