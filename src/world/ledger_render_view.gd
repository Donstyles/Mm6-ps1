## The real `PlaceRenderView` (ADR-0008 Key Interfaces; ADR-0002): the held place for the render
## bridge, read from the ledger's shared state. Made once with the ledger
## (`LoadedPlace.render_view()`), handed to the render bridge at Boot stage 10 (b), and never
## replaced; what it answers changes only inside the two place tasks.
##
## `manifest()` answers only once the load is `DONE`. `room_at` answers for the held place from
## the start of its load. `suns()` finds the held `Place` node's `DirectionalLight3D` nodes, in the
## tree or not. `door_shut` stays the base's false until a door's state has an owner
## (period-rendering story 030's open ruling). Piece and part-picture instance RIDs (ADR-0020) are
## recorded by the ledger at each scene step (place-pipeline story 076). `sky_texture()` and
## `sky_horizon_soft()` answer the sky the load read (place-pipeline story 037), once `DONE`. Main
## thread only.
##
## Usage:
## [codeblock]
## var view: PlaceRenderView = ledger.render_view()     # Boot stage 7, kept
## var room: int = view.room_at(feet)                   # -1 in no room box
## var manifest: PlaceManifest = view.manifest()        # null before DONE
## [/codeblock]
class_name LedgerRenderView
extends PlaceRenderView

var _held: HeldPlace


## `held` is the ledger's shared state (`LoadedPlace` makes this view; nothing else does).
func _init(held: HeldPlace) -> void:
	_held = held


## The room number at `point` over the held place's `PlaceCell.rooms` (`RoomAt.in_cell` over the
## cell whose square holds the point); -1 in no room box, outside every cell, or with no place
## held. Allocates nothing.
func room_at(point: Vector3) -> int:
	return _held.room_at(point)


## The held place's manifest once its load is `DONE`; null when no place is held or before `DONE`.
## Allocates nothing.
func manifest() -> PlaceManifest:
	if not _held.done:
		return null
	return _held.manifest


## Every `DirectionalLight3D` under the held `Place` node, in the tree or not (a place holds one,
## its `Sun`); empty when no place is held. Allocates: ask it in the frame a place is loaded.
func suns() -> Array[DirectionalLight3D]:
	var found: Array[DirectionalLight3D] = []
	if _held.place_node == null or not is_instance_valid(_held.place_node):
		return found
	for node: Node in _held.place_node.find_children("*", "DirectionalLight3D", true, false):
		found.append(node as DirectionalLight3D)
	return found


## The held place's painted sky once its load is `DONE`; null before, with no place held, and for a
## place with no sky. Allocates nothing.
func sky_texture() -> Texture2D:
	if not _held.done or _held.sky == null:
		return null
	return _held.sky.texture


## The held place's sky's `horizon_soft` once its load is `DONE`; 0 whenever `sky_texture()` is
## null. Allocates nothing.
func sky_horizon_soft() -> float:
	if not _held.done or _held.sky == null:
		return 0.0
	return _held.sky.horizon_soft


## The held place's far forms once its load is `DONE`; null before, with no place held, and for a
## place with none. Allocates nothing.
func far_forms() -> PackedScene:
	if not _held.done:
		return null
	return _held.far_forms


## The instance RIDs of `piece`'s meshes from the ledger's record (read-only); the shared empty
## array before its cell's scene step or for no such piece. Allocates nothing.
func piece_mesh_rids(piece: int) -> Array[RID]:
	if piece < 0 or piece >= _held.piece_rids.size():
		return _held.no_rids
	return _held.piece_rids[piece]


## The instance RIDs of part `part`'s picture (read-only); the shared empty array before its scene
## step or for no such part. Allocates nothing.
func part_picture_rids(part: int) -> Array[RID]:
	if part < 0 or part >= _held.part_rids.size():
		return _held.no_rids
	return _held.part_rids[part]
