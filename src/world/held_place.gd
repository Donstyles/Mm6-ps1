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

# Each cell's square in plan and rooms, in manifest order, made once at `hold`.
var _squares: Array[Rect2] = []
var _rooms: Array[CellRooms] = []


## Holds `manifest` as place `name_value`, its node `node` (may be null); not done, not played.
## Makes the cells' room table (allocates: called inside a place task only).
func hold(name_value: StringName, manifest_value: PlaceManifest, node: Node3D) -> void:
	place_name = name_value
	manifest = manifest_value
	place_node = node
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
	place_name = &""
	manifest = null
	place_node = null
	done = false
	played = false
	chunk_of.clear()
	light_of.clear()
	part_of_body.clear()
	_squares.clear()
	_rooms.clear()
