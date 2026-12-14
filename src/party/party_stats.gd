## Heroes and party's read side and stat commands (ADR-0018 Decision 3, Key Interfaces; TR-party-014
## for the signals). Every system that reads a hero's numbers, changes modifiers or makes creature
## bearers holds this base; `HeroesAndParty` extends it. The pool commands are `PartyPools`.
## A narrow base: no state, no `_init` parameters (ADR-0005 Decision 3). The nine signals are the
## catalogue's `PartyStats` rows (ADR-0006 Decision 2, `src/app/wiring_catalogue.gd`), declared in
## rule 19's order of announcement. Test double: `FakeParty` (`tests/support/fakes/`).
## Design: design/gdd/heroes-and-party.md, rules 2, 8, 9, 12a, 13, 16, 17, 19.
@abstract
class_name PartyStats
extends RefCounted

## Rule 5: a hero's natural `attribute` rose from `old` to `new` for `reason`.
signal attribute_raised(slot: int, attribute: StringName, old: int, new: int, reason: StringName)
## Rule 19: the final value of `stat_name` on `bearer` ended different; lowest tier first.
signal stat_changed(bearer: BearerId, stat_name: StringName, old: float, new: float)
## Rule 8: the hero's health moved from `old` to `new`; `applied` is the amount really taken or
## given.
signal health_changed(slot: int, old: int, new: int, applied: int, reason: StringName)
## Rule 8: the hero's mana moved from `old` to `new`; `applied` as for health.
signal mana_changed(slot: int, old: int, new: int, applied: int, reason: StringName)
## Rule 11, formula 5: the hero's health band changed; `old` and `new` are `PartyStats.Band`
## numbers.
signal band_changed(slot: int, old: int, new: int)
## Rule 9: the hero's health reached 0 for `reason`.
signal hero_down(slot: int, reason: StringName)
## Rule 9: a Down hero is Standing again for `reason`.
signal hero_raised(slot: int, reason: StringName)
## Rule 10: nobody is Standing, counted at the end of a drawn frame (`f5_end_frame`).
signal party_down
## Rule 20: the building step ended and the party is Live.
signal party_ready

## Rule 11 and formula 5: the health bands; a Down hero is `DOWN`.
enum Band { WHOLE = 0, HURT = 1, GRAVE = 2, DOWN = 3 }
## Rule 20: the building step's states (GDD States and Transitions).
enum PartyState { NO_PARTY = 0, BUILDING = 1, LIVE = 2 }


## True only during one burst of this owner's emits (ADR-0006 Decision 6). Tests and debug asserts
## only.
@abstract func is_announcing() -> bool


## Final value (formula 1). Unknown bearer or stat: 0.0 and one fault.
@abstract func stat_value(bearer: BearerId, stat_name: StringName) -> float


## Rule 17: clears and fills `out` with the base, every modifier (counted or ignored) and the final
## value. False for an unknown bearer or stat.
@abstract func list_stat(bearer: BearerId, stat_name: StringName, out: StatListing) -> bool


## Formula 2 on the hero's final `attribute`.
@abstract func edge_of(slot: int, attribute: StringName) -> int


## Rule 5: the hero's natural value of `attribute`.
@abstract func natural_of(slot: int, attribute: StringName) -> int


## Rule 8: the hero's health, a whole number.
@abstract func health_of(slot: int) -> int


## Rule 8: the hero's mana, a whole number.
@abstract func mana_of(slot: int) -> int


## Rule 11, formula 5: the hero's health band.
@abstract func band_of(slot: int) -> PartyStats.Band


## Health 0 (rule 9). False in No party.
@abstract func is_down(slot: int) -> bool


## Rule 20: the building step's state.
@abstract func party_state() -> PartyStats.PartyState


## Rule 2's record (name, calling, portrait and voice sets), cleared and filled into `out`. False
## in No party.
@abstract func hero_of(slot: int, out: HeroRecord) -> bool


## Rule 16, R91: `changes` judged in order on a scratch copy; all made or none. Clears and fills
## `out`; returns `out.accepted`. `changes` must be built typed by the caller (Guideline 3).
@abstract func apply(changes: Array[ModifierChange], out: ChangeAnswer) -> bool


## Rule 12a. Creature behaviour is the only caller. Any party state. Nothing announced.
@abstract func add_creature_bearer(id: BearerId, bases: Dictionary[StringName, float]) -> bool


## Rule 12a. Drops every modifier on it. A hero or the party: false, `not_a_creature_bearer`.
@abstract func remove_creature_bearer(id: BearerId) -> bool
