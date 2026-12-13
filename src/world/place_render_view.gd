## The held place for the render bridge (ADR-0008 Key Interfaces, `PlaceRenderView`; asked by
## ADR-0002). Faked by `FakePlaceRenderView`. Made here by period-rendering story 005 under that
## epic's lead ruling 14; world-structure-and-loading's stories own it and give it its ledger.
## Its `manifest() -> PlaceManifest` is not declared yet: `PlaceManifest` is ADR-0001's, still
## Proposed, and the bridge's first reader of it is story 029 (Blocked on ADR-0001).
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
