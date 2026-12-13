## The one question Movement asks of the creature roster (party movement story 009; GDD rule 14):
## is this creature marked as barring the way? A barring creature is a wall to the party and is
## never pressed through. Creature roster and threat reading owns the mark; until `RosterView`
## carries the query (ADR-0018 Decision 11 has none), Movement owns this narrow base and App hands
## the roster's adapter at stage 9 (ADR-0018 Decision 13). Tests hand a `FakeBarringView`.
##
## Example:
## [codeblock]
## if barring.bars_the_way(creature):
##     pass  # a wall: never put in `clip_move`'s ignore list
## [/codeblock]
@abstract class_name BarringView
extends RefCounted


## True when `creature` is marked as barring the way; false for any other bearer.
@abstract func bars_the_way(creature: BearerId) -> bool
