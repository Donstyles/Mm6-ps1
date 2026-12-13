## Hits' one-question source for rule 14's cover (ADR-0018 Decision 6, Key Interfaces): which
## heroes Hero actions has marked as covering. Hero actions makes the adapter (`cover_source()`,
## Hero actions rule 23); Hits is handed it by `bind_actors` and asks it once per blow that falls
## on `one` on the party, keeping only the Standing slots (`HitsRules.pick_hero`). A narrow base:
## no state, no `_init` parameters (ADR-0005 Decision 3). Test double: `FixedCover`.
## Design: design/gdd/hits-damage-and-defence.md, rule 14.
@abstract
class_name CoverSource
extends RefCounted


## Clears `out` and fills it with the slots of heroes whose hand is Holding a cover act, in slot
## order, Standing or not. Answered from Hero actions' state as it stands now.
@abstract func covering(out: Array[int]) -> void
