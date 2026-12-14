## The held place's travelling parts' centres as `PieceCuller` reads them (ADR-0020 Decision 3, the
## part picture row; place pipeline story 022, lead ruling 5): a thin adapter over the one
## `PartMover`, which owns where parts are. It keeps only the mover's two read-only queries as
## `Callable`s (ADR-0005 adapters), never the mover, so render code holds no way to move a part.
## A part's centre is its `PlacePart.local_box` centre carried by the transform it was last moved to,
## or by its `rest_transform` before any move. Allocates nothing. Main thread only.
##
## Example:
## [codeblock]
## culler.hand_part_centres(PartMoverCentres.new(part_mover, ledger.render_view()))   # App, stage 10 (b)
## [/codeblock]
class_name PartMoverCentres
extends PartCentres

var _move_count: Callable
var _last_move_to: Callable
var _place: PlaceRenderView


## Reads `mover`'s `move_count` and `last_move_to`, and the held manifest's parts from `place`.
func _init(mover: PartMover, place: PlaceRenderView) -> void:
	_move_count = mover.move_count
	_last_move_to = mover.last_move_to
	_place = place


## `PartMover.move_count`: rises with every part move.
func move_serial() -> int:
	return _move_count.call()


## The centre of the held manifest's part `part` now; `Vector3.ZERO` with no place held or no such
## part (the culler asks only for a travelling part of the place it holds).
func centre_of(part: int) -> Vector3:
	var manifest: PlaceManifest = _place.manifest()
	if manifest == null or part < 0 or part >= manifest.parts.size():
		return Vector3.ZERO
	var info: PlacePart = manifest.parts[part]
	if info == null:
		return Vector3.ZERO
	var now: Transform3D = _last_move_to.call(info.id, info.rest_transform)
	return now * info.local_box.get_center()
