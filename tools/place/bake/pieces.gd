## The place's pieces (ADR-0020 Decision 1; place pipeline story 068): a piece is one room's share of
## one cell. A room gets a piece in a cell when the cell's meshes draw triangles of it (ADR-0001
## Decision 6 step 9, `PlaceCellWriter`: drawn, not walked-only, not a part's), or when a sample
## point on walkable ground in that cell falls in its boxes by `RoomAt.in_cell` (an empty court over
## a cell border), so every point a body stands at has a piece.
##
## Pieces are numbered from 0 in cell order (the manifest's), then room order within the cell.
## `pieces` holds two ints a piece, cell index then room index; `piece_lookup` holds, per cell, the
## index of its first piece, and a cell's pieces run to the next cell's first (or to the count for
## the last cell), so a room maps to its piece by its offset in that run. A place may hold at most
## `place_pieces_max` pieces; past it `errors` names the count and the knob, and the bake fails.
##
## Example:
## [codeblock]
## var numbered: PlacePieces = PlacePieces.new()
## numbered.number(cells, rooms, drawn, samples, knobs.cell_size, knobs.place_pieces_max)
## manifest.pieces = numbered.pieces
## [/codeblock]
class_name PlacePieces
extends RefCounted

## How far a navigation polygon's corner is pulled toward its middle before it is sampled, as a
## share of the way: a corner on a cell border or wall face is then inside the polygon's own cell.
const CORNER_PULL: float = 0.1

## Two ints a piece: its cell index, then its room index.
var pieces: PackedInt32Array = PackedInt32Array()
## Per cell: the index of its first piece (the next cell's first when it has none).
var piece_lookup: PackedInt32Array = PackedInt32Array()
## How many pieces came from a sample alone (a room with boxes but no triangles in the cell).
var sampled_only: int = 0
## The faults; any fails the bake.
var errors: PackedStringArray = PackedStringArray()


## Numbers the pieces of `cells` (grid keys in manifest order) whose rooms are `cell_rooms` and whose
## drawn rooms are `drawn_rooms` (one list a cell, any order, -1 ignored), adding a piece for every
## sample in `samples` that lies in a cell's square and a room box there. `cell_size` is the side of
## a cell's square; past `pieces_max` pieces one line goes to `errors`.
func number(cells: Array[Vector2i], cell_rooms: Array[CellRooms], drawn_rooms: Array[PackedInt32Array],
		samples: PackedVector3Array, cell_size: float, pieces_max: int) -> void:
	pieces.clear()
	piece_lookup.clear()
	errors.clear()
	sampled_only = 0
	var index_of: Dictionary[Vector2i, int] = {}
	var rooms_in: Array[Dictionary] = []
	for c: int in cells.size():
		index_of[cells[c]] = c
		var found: Dictionary = {}
		if c < drawn_rooms.size():
			for room: int in drawn_rooms[c]:
				if room >= 0:
					found[room] = true
		rooms_in.append(found)
	for point: Vector3 in samples:
		var key: Vector2i = Vector2i(floori(point.x / cell_size), floori(point.z / cell_size))
		var c: int = index_of.get(key, -1)
		if c < 0 or c >= cell_rooms.size():
			continue
		var room: int = RoomAt.in_cell(cell_rooms[c], point)
		if room >= 0 and not rooms_in[c].has(room):
			rooms_in[c][room] = true
			sampled_only += 1
	for c: int in cells.size():
		piece_lookup.append(pieces.size() / 2)
		var order: Array = rooms_in[c].keys()
		order.sort()
		for room: int in order:
			pieces.append(c)
			pieces.append(room)
	var count: int = pieces.size() / 2
	if count > pieces_max:
		errors.append("pieces: %d pieces, over place_pieces_max %d (ADR-0020 Decision 8): split the place or merge rooms"
				% [count, pieces_max])


## Returns how many pieces were numbered.
func count() -> int:
	return pieces.size() / 2


## Returns the drawn rooms of a cell's triangles `cell_triangles` (indices into `mesh`, whose
## `sources` index `triangles`): each room with a triangle the cell writer draws in a room mesh
## (`PlaceCellWriter.draws`, not a part's), in first-found order.
static func drawn_rooms_of(mesh: BakeMesh, triangles: Array[BuilderTriangle],
		cell_triangles: PackedInt32Array) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for t: int in cell_triangles:
		var source: BuilderTriangle = triangles[mesh.sources[t]]
		if source.room < 0 or source.part >= 0 or not PlaceCellWriter.draws(source):
			continue
		if not out.has(source.room):
			out.append(source.room)
	return out


## Returns sample points on walkable ground: for every polygon of every mesh in `meshes`, its middle
## and each corner pulled `CORNER_PULL` toward the middle, raised by `lift` metres.
static func walkable_samples(meshes: Dictionary[Vector2i, NavigationMesh], lift: float) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	var up: Vector3 = Vector3(0.0, lift, 0.0)
	for key: Vector2i in meshes:
		var mesh: NavigationMesh = meshes[key]
		if mesh == null:
			continue
		var vertices: PackedVector3Array = mesh.get_vertices()
		for p: int in mesh.get_polygon_count():
			var polygon: PackedInt32Array = mesh.get_polygon(p)
			if polygon.is_empty():
				continue
			var middle: Vector3 = Vector3.ZERO
			for v: int in polygon:
				middle += vertices[v]
			middle /= float(polygon.size())
			out.append(middle + up)
			for v: int in polygon:
				out.append(vertices[v].lerp(middle, CORNER_PULL) + up)
	return out
