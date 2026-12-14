## Each creature's record as the activity step reads it (ADR-0020 Decisions 5 and 6): where its
## feet are kept, the four parts of the quiet test that are its own (mind, hand, ground, marks; the
## fifth, the path queue, is `ActivityPaths`'), and whether it holds an act that reaches the party
## now. Read only: the activity step never writes a record, so a creature taken Dormant and back
## goes on from the record it left with (GDD rule 3). A narrow base (ADR-0018 Decision 1): Creature
## behaviour's own store (the core stories) implements it; `FakeActivityCreatures` fakes it.
## Design: design/gdd/creature-behaviour.md rule 3.
##
## Example:
## [codeblock]
## var quiet: bool = ActivityRules.is_quiet(view.is_unaware(id), view.is_hand_free(id),
##         view.is_on_ground(id), paths.is_waiting(id), view.has_running_mark(id))
## [/codeblock]
@abstract class_name ActivityCreatureView
extends RefCounted


## Where creature `id`'s feet are: its kept place while Still or Dormant.
@abstract func feet_of(id: BearerId) -> Vector3


## True when its mind is Unaware (rules 13 and 38).
@abstract func is_unaware(id: BearerId) -> bool


## True when its hand is Free (no tell, lunge, release or recovery).
@abstract func is_hand_free(id: BearerId) -> bool


## True when it is on the ground: not falling, not carried by a push or a lunge.
@abstract func is_on_ground(id: BearerId) -> bool


## True when it carries a mark with a running clock (Conditions' view).
@abstract func has_running_mark(id: BearerId) -> bool


## True when it holds an act whose reach covers the party now (an archer on a wall, a caster
## across a shaft: ADR-0020 Decision 6 step 3).
@abstract func act_reaches_party(id: BearerId) -> bool
