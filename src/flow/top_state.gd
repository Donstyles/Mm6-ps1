## What the mode on top is, announced by `top_changed` and read through `ModeRequests.top()`.
## Made per change, never per frame.
class_name TopState
extends RefCounted

## The mode on top.
var mode_id: StringName
## The base mode under the top; equals `mode_id` when the top is a base mode.
var base_mode_id: StringName
## The top's phase, or `&""` when it has none.
var phase: StringName
## The input context in force.
var context: StringName
## Rule 11a's reasons the top is there; two at once are allowed.
var reasons: Array[StringName] = []
## The kind of notice, when Game flow owns the Notice on top; else `&""`.
var notice_kind: StringName
## That notice's choices; else empty.
var choices: Array[StringName] = []
## True when the top's present phase asks for the HUD's four plates.
var plates_wanted: bool
