## Where the held place's travelling parts are now, for `PieceCuller` (ADR-0020 Decision 3, the part
## picture row: "its piece (`piece_at` of its centre; a travelling part re-asked when it moves)",
## "with the parts' owner's positions"; place pipeline story 022). The parts' owner (system 14)
## implements it and App hands it with `PieceCuller.hand_part_centres`; until that owner exists
## nothing is handed and every part is placed once, by its rest centre. A test hands a
## `FakePartCentres`. Read-only: it never moves a part. Every method allocates nothing. Main thread
## only.
##
## Example:
## [codeblock]
## culler.hand_part_centres(parts_owner.centres())   # App, once the owner exists
## [/codeblock]
@abstract class_name PartCentres
extends RefCounted


## A count, from 0, that rises whenever any travelling part moves. `PieceCuller` asks the travelling
## parts again only in a frame this changed.
@abstract func move_serial() -> int


## The centre of part `part` (its index in the held manifest's `parts`) now, in the place's space.
## Asked only for a part whose `PlacePart.travels` is true.
@abstract func centre_of(part: int) -> Vector3
