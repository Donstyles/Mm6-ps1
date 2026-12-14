## Heroes and party's three pool commands (ADR-0018 Decision 3, Key Interfaces; GDD rule 8,
## formula 6). Hits' hero receiver and Hero actions hold it; `HeroesAndParty.party_pools()` is the
## adapter. A narrow base: no state, no `_init` parameters (ADR-0005 Decision 3). Test double:
## `FakeParty.pools()` (`tests/support/fakes/`).
@abstract
class_name PartyPools
extends RefCounted


## Rule 8 and formula 6. `amount` whole and not 0; refused in No party and Building. Clears and
## fills `out` with the amount really applied, `went_down`, or the refusal's reason.
@abstract func change_health(slot: int, amount: int, reason: StringName, out: PoolAnswer) -> void


## Rule 8 and formula 6 for mana; `out` as for `change_health` (`went_down` stays false).
@abstract func change_mana(slot: int, amount: int, reason: StringName, out: PoolAnswer) -> void


## True and taken, or refused and nothing taken (Down, too little, Building).
@abstract func spend_mana(slot: int, amount: int, reason: StringName) -> bool
