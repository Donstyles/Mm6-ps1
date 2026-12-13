## The party's push (GDD rule 15; formula 6): part of Movement's one state store (ADR-0018
## Decision 1), changed only by `MovementFormulas.push_offer` (from `PartyPushSink`) and
## `MovementFormulas.push_step` (from the `w4_bodies` step). Not a sealed record: it is state.
##
## Example:
## [codeblock]
## var push: PartyPush = PartyPush.new()
## var sink: PartyPushSink = PartyPushSink.new(push, knobs, logger)
## var moved: Vector3 = MovementFormulas.push_step(push, dt, knobs.push_decay_time)
## [/codeblock]
class_name PartyPush
extends RefCounted

## The running push's flat unit direction.
var direction: Vector3 = Vector3.ZERO
## What is left of the running push, m/s; 0 when there is none.
var left: float = 0.0
## The running push as given, after `push_speed_max`, m/s; sets the fade's rate.
var start: float = 0.0
## True when a push was offered since the last step.
var has_pending: bool = false
## The offered push's flat unit direction.
var pending_direction: Vector3 = Vector3.ZERO
## The offered push's speed, held to `push_speed_max`, m/s.
var pending_speed: float = 0.0
