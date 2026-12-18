## The held place for the render bridge (ADR-0008 Key Interfaces, `PlaceRenderView`; asked by
## ADR-0002). Faked by `FakePlaceRenderView`. Made here by period-rendering story 005 under that
## epic's lead ruling 14; world-structure-and-loading's stories own it and give it its ledger.
## `manifest()` (ADR-0008 Key Interfaces) was added by period-rendering story 029, its first reader.
## `suns()` is a seam story 029 added for the one `Sun` a `Place` holds (ADR-0002 Key Interfaces):
## ADR-0008 does not list it, so the real view's owner confirms it (lead ruling needed, see EPIC).
##
## Example:
## [codeblock]
## var room: int = place.room_at(feet)   # -1 in no room box
## [/codeblock]
@abstract class_name PlaceRenderView
extends RefCounted


## The room number at `point` over the held place's `PlaceCell.rooms` (ADR-0002 Decision 12's
## rule); -1 in no room box, outside every cell, or with no place held. Allocates nothing.
@abstract func room_at(point: Vector3) -> int


## The held place's `PlaceManifest` from its load's `DONE` (before `place_loaded` is announced)
## until it is freed; null when no place is held or its load is not `DONE` (ADR-0008).
@abstract func manifest() -> PlaceManifest


## The instance RIDs of piece `piece`'s meshes (ADR-0020 Decision 3; place pipeline story 076), for
## `PieceCuller`, the one code that shows and hides them (story 022; the render ban check fails the
## server call anywhere else): recorded at its cell's scene step, made
## once at its size and read-only. Empty (and read-only) before that step, for a piece with no mesh,
## for no such piece, or with no place held. Allocates nothing.
## [codeblock]
## var rids: Array[RID] = view.piece_mesh_rids(piece)   # PieceCuller hides or shows each
## [/codeblock]
@abstract func piece_mesh_rids(piece: int) -> Array[RID]


## The instance RIDs of part `part`'s picture (its index in the manifest's `parts`), every mesh of
## the picture in tree order, recorded at the part's scene step; as `piece_mesh_rids` otherwise.
@abstract func part_picture_rids(part: int) -> Array[RID]


## Every `DirectionalLight3D` the held place holds, in the tree or not: a place must hold exactly
## one (ADR-0002 Decision 4). Empty when no place is held. The base answers none; the view that
## holds a place overrides it. Allocates: ask it in the frame a place is loaded, never each frame.
func suns() -> Array[DirectionalLight3D]:
	return [] as Array[DirectionalLight3D]


## The held place's painted sky (place pipeline story 037; `PlaceManifest.sky_path`, read once by
## the load): the picture the far picture's dome shows. Null when no place is held, before its load
## is `DONE`, and for a place with no sky. The base answers null; the view that holds a place
## overrides it. Allocates nothing: the render bridge asks it each frame.
##
## Example:
## [codeblock]
## var sky: Texture2D = view.sky_texture()   # null: no sky, the clear colour shows
## [/codeblock]
func sky_texture() -> Texture2D:
	return null


## The held place's sky's `horizon_soft` (the sky shader's input); 0 whenever `sky_texture()` is
## null. Allocates nothing.
func sky_horizon_soft() -> float:
	return 0.0


## The held place's far forms (place pipeline story 038; `PlaceManifest.far_path`, taken once by
## the load): a scene of far layers the far picture stands in its own world. Null when no place is
## held, before its load is `DONE`, and for a place with none. The base answers null; the view that
## holds a place overrides it. Allocates nothing: the render bridge asks it each frame.
##
## Example:
## [codeblock]
## far.show_layers(view.far_forms())   # null: none, the far picture holds its dome only
## [/codeblock]
func far_forms() -> PackedScene:
	return null


## True when the door whose placement id is `door` (`OpeningInfo.door`) is shut, so the opening it
## closes joins no light to the room beyond (ADR-0002 Decision 12). The base answers false: ADR-0008
## does not list it, the real view's owner confirms where the door's state is read (lead ruling
## needed, period-rendering story 030). `""` (no door) is never shut.
func door_shut(_door: String) -> bool:
	return false
