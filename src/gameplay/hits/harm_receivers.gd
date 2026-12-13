## Hits rule 2's receiver, one base for heroes and creatures (ADR-0018 Decision 4, Key Interfaces;
## TR-hits-001). Every method takes a `BearerId`. Heroes and party answers for heroes
## (`hero_receivers()`), the roster for creatures (`creature_receivers()`), and App's `Receivers`
## router sends each call to the one of the bearer's kind. Hits and Conditions hold the router.
## A narrow base: no state, no `_init` parameters (ADR-0005 Decision 3). Test double:
## `RecordingReceivers`. Design: design/gdd/hits-damage-and-defence.md, rules 2, 3, 16, 18, 20.
@abstract
class_name HarmReceivers
extends RefCounted


## Rule 3: `party`, `hostile`, `folk` or `world`.
@abstract func side_of(bearer: BearerId) -> StringName


## Rule 2: asked at the moment of the blow. A hero must be Standing, a creature alive.
@abstract func can_be_harmed(bearer: BearerId) -> bool


## Rule 2: an untouchable receiver is never touched by any strike.
@abstract func is_untouchable(bearer: BearerId) -> bool


## Rule 18: the receiver takes no harm of `kind_id`. Heroes are immune to nothing.
@abstract func is_immune_to_harm(bearer: BearerId, kind_id: StringName) -> bool


## Rule 2 and formula 3: the receiver's Fortune edge, a whole number.
@abstract func fortune_edge(bearer: BearerId) -> int


## Rule 20: lowers the receiver's health by `amount` (whole, above 0) for `reason`; clears `out`
## and fills it with what was really taken and whether it went down. Health is written only by
## the owner.
@abstract func take_harm(bearer: BearerId, amount: int, reason: StringName, out: HarmTaken) -> void
