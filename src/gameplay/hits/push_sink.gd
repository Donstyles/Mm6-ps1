## Where Hits sends a push (Hits rule 22; ADR-0010 Decision 11; ADR-0018 Decision 6): a directed
## tell, recorded by the owner and applied at its next `w4_bodies` step. Movement implements it for
## the party, Creature behaviour for creatures; Hits is handed both by `bind_actors`. A narrow base:
## no state, no `_init` parameters (ADR-0005 Decision 3). Test double: `RecordingPushSink`.
@abstract
class_name PushSink
extends RefCounted


## Records a push of `bearer` along `direction` (flat, unit length) at `speed` m/s.
@abstract func push(bearer: BearerId, direction: Vector3, speed: float) -> void
