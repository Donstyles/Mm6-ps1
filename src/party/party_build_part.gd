## One participant of the building step (ADR-0018 Decision 9, Key Interfaces): App binds the parts
## to `HeroesAndParty.bind_build_parts` at stage 9, modifier sources first, then Conditions, then
## granting systems (Guideline 9). No state, no `_init` parameters (ADR-0005 Decision 3). Test
## double: `RecordingBuildPart` (`tests/support/fakes/`).
@abstract
class_name PartyBuildPart
extends RefCounted


## Called once per build, in bind order. `store` is for reads; `from_save` is true for a build from
## a save. May call `PartyStats.apply` and `ConditionLayer.grant_immunity`.
@abstract func rebuild_party(store: WorldState, from_save: bool) -> void
