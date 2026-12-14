## The render bridge's culling step (ADR-0020 Decision 3 and Key Interfaces; place pipeline story
## 022; ADR-0002's bridge holds it). Once a frame, in the bridge's `present`, `cull_step` takes the
## eye piece, `PieceView.piece_at` of the shown eye position (ADR-0017), and keeps the last one when
## that gives -1. When the eye piece changes it copies the new piece's row of the visibility table
## and applies only the difference from the last row: each piece entering or leaving the row has
## every mesh instance the loader recorded in `PlaceRenderView.piece_mesh_rids` shown or hidden,
## and each part picture (`part_picture_rids`) whose piece entered or left the row likewise. A frame
## in which the eye stays in its piece costs one `piece_at` and one compare and makes no server call.
##
## A part's piece is `piece_at` of its centre (`rest_transform` times its `local_box` centre) when
## the place is taken; a travelling part (`PlacePart.travels`) is asked again in a frame the handed
## `PartCentres` says a part moved, and its picture follows its new piece in that frame. A part
## whose centre is in no piece is always drawn. Bodies, motion and collision are never touched, and
## sound is never culled by the table.
##
## The culler takes a place when `PlaceRenderView.manifest()` is not null (the load is `DONE`) and
## the table's `fill_serial` or the manifest differs from the one it took: every instance of a new
## load starts drawn, so the first eye piece only hides. While no place is held it touches nothing,
## `is_drawn` is false for every piece and `far_picture_wanted` is true.
##
## It is the `DrawnPieces` `LightPool` asks and the `FarRowSource` the bridge asks (period-rendering
## stories 032 and 033). Every show and hide goes through its `Server`, the one door to the engine's
## instance visibility: the render ban check fails that server call, or `visible` set on a cell
## mesh or part picture, anywhere but this file. Tests hand a counting `Server`.
##
## Allocates when it takes a place (inside the frame that place's load is first seen done) and never
## after: no allocation in a frame with no change, nor in a crossing. Not thread-safe: main thread,
## in the frame loop's `f6_present`, as every server call.
##
## Example:
## [codeblock]
## var culler: PieceCuller = PieceCuller.new(ledger.piece_view(), ledger.render_view())   # App
## bridge.hand_piece_culler(culler)                  # the bridge steps it in `present`
## bridge.hand_far_row_source(culler)
## bridge.light_pool().hand_drawn_pieces(culler)
## culler.cull_step(eye)                             # RenderBridge.present, once a frame
## if culler.is_drawn(piece):                        # Figures, Combat presentation, LightPool
##     pass
## [/codeblock]
class_name PieceCuller
extends DrawnPieces


## The one door through which `PieceCuller` shows or hides an instance: the engine's
## `RenderingServer` call. A test hands a subclass that counts the calls (story 022, criterion 2).
## Main thread only.
##
## Example:
## [codeblock]
## var server: PieceCuller.Server = PieceCuller.Server.new()
## server.set_shown(rid, false)   # PieceCuller only
## [/codeblock]
class Server:
	extends RefCounted

	## Shows instance `rid` when `shown`, hides it otherwise. Allocates nothing.
	func set_shown(rid: RID, shown: bool) -> void:
		RenderingServer.instance_set_visible(rid, shown)


var _pieces: PieceView
var _place: PlaceRenderView
var _server: Server
var _centres: PartCentres = null
# The centres' move serial last followed; -1 asks every travelling part in the next step.
var _centres_serial: int = -1

# The taken place's manifest and the table's fill serial then; null and -1 with none taken.
var _held: PlaceManifest = null
var _held_fill: int = -1
# The eye piece whose row is applied; -1 before the first piece of the taken place.
var _eye: int = -1
var _piece_count: int = 0
# The row the instances now follow (every piece's bit set before the first eye piece), and the
# last one, both `row_byte_count()` long, made once per place and written in place.
var _row: PackedByteArray = PackedByteArray()
var _old_row: PackedByteArray = PackedByteArray()
var _row_serial: int = 0
var _far_wanted: bool = true
# Per piece, 1 when its room is the open air.
var _open_air: PackedByteArray = PackedByteArray()
# Per part, its piece (-1 in none) and 1 when its picture is drawn.
var _part_piece: PackedInt32Array = PackedInt32Array()
var _part_shown: PackedByteArray = PackedByteArray()
# The parts that travel, by index.
var _travelling: PackedInt32Array = PackedInt32Array()
# Every piece's room boxes clipped to its cell, each box's piece, and the drawn ones' indices (the
# first `_drawn_box_count` entries).
var _boxes: Array[AABB] = []
var _box_piece: PackedInt32Array = PackedInt32Array()
var _drawn_boxes: PackedInt32Array = PackedInt32Array()
var _drawn_box_count: int = 0


## A culler over the held place's `pieces` (`LoadedPlace.piece_view()`) and `place`
## (`LoadedPlace.render_view()`), showing and hiding through `server` (null: the engine's, through a
## new `Server`). Takes no place until the first `cull_step` finds one done.
func _init(pieces: PieceView, place: PlaceRenderView, server: Server = null) -> void:
	_pieces = pieces
	_place = place
	_server = server if server != null else Server.new()


## Hands what says where the travelling parts are now (null: none, every part stays at its rest
## centre's piece). Every travelling part is asked again in the next `cull_step`.
func hand_part_centres(source: PartCentres) -> void:
	_centres = source
	_centres_serial = -1


## Once a frame, from the bridge's `present`, with the shown eye position `eye_point`: takes a
## newly done place, then, when `piece_at(eye_point)` is a piece other than the eye piece, applies
## the difference of the two rows; -1 keeps the eye piece. Then follows any travelling part that
## moved. A frame with no change makes one `piece_at`, one compare and no server call. Allocates
## nothing after the frame that takes a place.
func cull_step(eye_point: Vector3) -> void:
	var manifest: PlaceManifest = _place.manifest()
	if manifest != _held or (manifest != null and _pieces.fill_serial() != _held_fill):
		_take(manifest)
	if _held == null:
		return
	var piece: int = _pieces.piece_at(eye_point)
	if piece >= 0 and piece != _eye:
		_apply(piece)
	if _centres != null and not _travelling.is_empty():
		var serial: int = _centres.move_serial()
		if serial != _centres_serial:
			_centres_serial = serial
			_follow_travellers()


## The eye piece whose row is applied; -1 with no place taken or before its first eye piece.
func eye_piece() -> int:
	return _eye


## True when `piece` is in the eye piece's row (every piece of a taken place before its first eye
## piece, when nothing is hidden yet); false for a piece the held place does not have, and for every
## piece while no place is held. Allocates nothing.
func is_drawn(piece: int) -> bool:
	if _held == null or piece < 0 or piece >= _piece_count:
		return false
	return _bit(_row, piece)


## `PieceView.piece_at` of the held place: -1 in no box, outside every cell, or with no place held.
func piece_at(point: Vector3) -> int:
	return _pieces.piece_at(point)


## A count that rises whenever the drawn row changes: a new eye piece, or a place taken or dropped.
func row_serial() -> int:
	return _row_serial


## True when the eye's row holds a far-form bit or an open-air piece (ADR-0020 Decision 3, the far
## picture row); true too before the first eye piece and with no place held, when nothing is known
## hidden. Allocates nothing.
func far_picture_wanted() -> bool:
	return _far_wanted


## How many room boxes the drawn pieces have, each clipped to its piece's cell.
func drawn_box_count() -> int:
	return _drawn_box_count


## Drawn box `index`, 0 to `drawn_box_count()` - 1; `AABB()` outside that range.
func drawn_box(index: int) -> AABB:
	if index < 0 or index >= _drawn_box_count:
		return AABB()
	return _boxes[_drawn_boxes[index]]


# Takes `manifest` (null: drops the taken place, touching nothing, since its instances are freed or
# about to be). Every instance of a newly done load is drawn, so the row starts with every piece.
func _take(manifest: PlaceManifest) -> void:
	_held = manifest
	_held_fill = _pieces.fill_serial() if manifest != null else -1
	_eye = -1
	_row_serial += 1
	_far_wanted = true
	_centres_serial = -1
	_drawn_box_count = 0
	_piece_count = 0
	_row.resize(0)
	_old_row.resize(0)
	_open_air.resize(0)
	_part_piece.resize(0)
	_part_shown.resize(0)
	_travelling.resize(0)
	_boxes.clear()
	_box_piece.resize(0)
	_drawn_boxes.resize(0)
	if manifest == null:
		return
	_piece_count = _pieces.piece_count()
	_row.resize(_pieces.row_byte_count())
	_row.fill(0)
	_old_row.resize(_row.size())
	_open_air.resize(_piece_count)
	_open_air.fill(0)
	for piece: int in _piece_count:
		_row[piece >> 3] |= 1 << (piece & 7)
		var room: int = _pieces.room_of_piece(piece)
		if room >= 0 and room < manifest.rooms.size() and manifest.rooms[room] != null \
				and manifest.rooms[room].open_air:
			_open_air[piece] = 1
		_take_boxes(manifest, piece, room)
	_drawn_boxes.resize(_boxes.size())
	_fill_drawn_boxes()
	_part_piece.resize(manifest.parts.size())
	_part_shown.resize(manifest.parts.size())
	_part_shown.fill(1)
	for part: int in manifest.parts.size():
		var info: PlacePart = manifest.parts[part]
		if info == null:
			_part_piece[part] = -1
			continue
		_part_piece[part] = _pieces.piece_at(info.rest_transform * info.local_box.get_center())
		if info.travels:
			_travelling.append(part)


# Enters `piece`'s room boxes clipped in plan to its cell's square, or a single-room cell's bounds.
func _take_boxes(manifest: PlaceManifest, piece: int, room: int) -> void:
	var cell_index: int = _pieces.cell_of_piece(piece)
	if cell_index < 0 or cell_index >= manifest.cells.size():
		return
	var cell: PlaceCell = manifest.cells[cell_index]
	if cell == null or cell.rooms == null:
		return
	if cell.rooms.single_room >= 0:
		# A cell inside one room has no room boxes (`RoomAt` answers its room anywhere in the
		# square), so its piece's box is the cell's own bounds.
		if cell.bounds.has_volume():
			_boxes.append(cell.bounds)
			_box_piece.append(piece)
		return
	var square: Rect2 = cell.square
	for i: int in mini(cell.rooms.boxes.size(), cell.rooms.box_rooms.size()):
		if cell.rooms.box_rooms[i] != room:
			continue
		var box: AABB = cell.rooms.boxes[i]
		var column: AABB = AABB(Vector3(square.position.x, box.position.y, square.position.y),
				Vector3(square.size.x, box.size.y, square.size.y))
		var clipped: AABB = box.intersection(column)
		if clipped.has_volume():
			_boxes.append(clipped)
			_box_piece.append(piece)


# Makes `piece` the eye piece: copies its row and shows or hides only what entered or left.
func _apply(piece: int) -> void:
	for b: int in _row.size():
		_old_row[b] = _row[b]
	if not _pieces.row_of(piece, _row):
		return
	_eye = piece
	for b: int in _row.size():
		if _row[b] == _old_row[b]:
			continue
		var first: int = b << 3
		for p: int in range(first, mini(first + 8, _piece_count)):
			var now: bool = _bit(_row, p)
			if now != _bit(_old_row, p):
				for rid: RID in _place.piece_mesh_rids(p):
					_server.set_shown(rid, now)
	for part: int in _part_piece.size():
		_show_part(part)
	_row_serial += 1
	_far_wanted = _row_wants_far()
	_fill_drawn_boxes()


# Asks each travelling part's piece again; a part whose centre is in no piece keeps its last.
func _follow_travellers() -> void:
	for part: int in _travelling:
		var piece: int = _pieces.piece_at(_centres.centre_of(part))
		if piece >= 0 and piece != _part_piece[part]:
			_part_piece[part] = piece
			_show_part(part)


# Shows or hides part `part`'s picture when its piece's bit differs from what it shows.
func _show_part(part: int) -> void:
	var piece: int = _part_piece[part]
	var want: bool = piece < 0 or _bit(_row, piece)
	if want == (_part_shown[part] == 1):
		return
	_part_shown[part] = 1 if want else 0
	for rid: RID in _place.part_picture_rids(part):
		_server.set_shown(rid, want)


func _row_wants_far() -> bool:
	var far_forms: int = _pieces.far_form_count()
	for i: int in far_forms:
		if _bit(_row, _piece_count + i):
			return true
	for p: int in _piece_count:
		if _open_air[p] == 1 and _bit(_row, p):
			return true
	return false


func _fill_drawn_boxes() -> void:
	_drawn_box_count = 0
	for k: int in _box_piece.size():
		if _bit(_row, _box_piece[k]):
			_drawn_boxes[_drawn_box_count] = k
			_drawn_box_count += 1


func _bit(row: PackedByteArray, index: int) -> bool:
	var byte: int = index >> 3
	return byte < row.size() and ((row[byte] >> (index & 7)) & 1) == 1
