## Hits' one-question source for rule 16's open (ADR-0018 Decision 6, Key Interfaces): whether
## Creature behaviour has marked a creature open. Creature behaviour makes the adapter
## (`open_source()`); Hits is handed it by `bind_actors` and asks it for each blow that rolls
## quality. Only creatures can be open: Hits refuses and reports an answer of true for a hero
## (rule 16, AC-22). A narrow base: no state, no `_init` parameters (ADR-0005 Decision 3). Test
## double: `FixedOpen`. Design: design/gdd/hits-damage-and-defence.md, rule 16.
@abstract
class_name OpenSource
extends RefCounted


## True while `creature` is open now; false for a creature whose kind is `never_open`.
@abstract func is_open(creature: BearerId) -> bool
