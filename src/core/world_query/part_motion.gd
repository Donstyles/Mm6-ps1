## One part's motion this frame (ADR-0010 Decision 6, Key Interfaces): caller-owned and reused,
## every field typed, written whole by `MoverRegistry.part_motion`.
##
## Movement rides a part by `now * before.inverse() * feet`; with no move this frame `before` and
## `now` are the same transform, so riding it changes nothing.
class_name PartMotion
extends RefCounted

## True only when the part's last move was in this frame (`ClockView.frame_index`).
var moved: bool = false
## The part's transform when this frame began (`PartMover.frame_start_xform`).
var before: Transform3D = Transform3D.IDENTITY
## The part's transform now.
var now: Transform3D = Transform3D.IDENTITY
