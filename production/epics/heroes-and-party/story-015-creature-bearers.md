# Story 015: Creature bearers: `add_creature_bearer` and `remove_creature_bearer` in every party state, creature finals by the same combining rule, only `stat_changed` announced for them, and every hero call refused with `creature_bearer`

> **Epic**: Heroes and party
> **Status**: Complete
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 12a and ruling R68: two calls make and drop a creature bearer; Creature behaviour makes both (when a creature is made, when its body is removed). "Add" takes the creature's stat bases (from the kind's roster row), gives back a bearer whose finals are worked out at once, announces nothing. "Remove" drops the bearer with every modifier on it, announces nothing; any later call naming it is refused; given a hero or the party it is refused with `not_a_creature_bearer`. For a creature bearer only `stat_changed` is announced, in every party state. Calls about health, mana, Down, standing or restoring refuse a creature bearer with `creature_bearer`. ADR-0018 Decision 3 item 3: `add_creature_bearer(id, bases: Dictionary[StringName, float]) -> bool`, false with a fault when `id` is not a creature id, is in use, or a base names a stat the creature catalogue lacks; Guideline 6: Creature behaviour is the only caller (CI grep).

**GDD**: `design/gdd/heroes-and-party.md`, rules 12, 12a; Edge Cases (a creature bearer given to a hero call; a removed bearer named; a modifier on a creature bearer in No party); AC-31.
**Requirement**: `TR-party-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 3 item 3; Decision 12; Guideline 6; GDD Requirements row TR-party-009)
**ADR Decision Summary**: The two calls are typed, accepted in every party state, called only from `src/gameplay/creatures/`; `max_modifiers_per_bearer` holds per creature bearer.
**ADR Version**: ADR-0018 2026-12-13 (amendment 2026-12-14 second: a creature's record is never changed by its tier)
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Dictionary[StringName, float]` through an abstract base (4.4; ADR-0018 P1). `BearerId.for_creature(n)` is built (`src/core/ids/bearer_id.gd`).

**Control Manifest Rules (Core, Play module contracts; Creatures)**:
- Required: no `Dictionary` crosses an edge except the typed stat bases. (ADR-0018 D2)
- Forbidden: `add_creature_bearer` and `remove_creature_bearer` called outside `src/gameplay/creatures/` (CI grep). (ADR-0018 G6)

---

## Acceptance Criteria

- [x] **GIVEN** a Live party and a test creature stat `t` (tier 2, whole, lowest 1, highest 1,000), **WHEN** `add_creature_bearer(c, {t: 40})` is called, **THEN** it answers true, final `t` is 40 and nothing is announced; **WHEN** a test source puts a flat +10 on its `t`, **THEN** final `t` is 50 and only `stat_changed` (c, `t`, 40, 50) is announced. (AC-31)
- [x] **WHEN** `change_health`, `change_mana`, `spend_mana` or `restore_hero` is reached with that creature (through the hero receiver or a slot query, story 018), **THEN** each is refused with `creature_bearer` and nothing is announced; **WHEN** `remove_creature_bearer(c)` is called, **THEN** nothing is announced and a later modifier naming `c` is refused; **WHEN** it is called with slot 1's hero or the party, **THEN** false with `not_a_creature_bearer`. (AC-31)
- [x] **GIVEN** No party, **WHEN** a creature bearer is added with `t` 40, given a flat +10 and removed, **THEN** all three are accepted and `stat_changed` is announced once (40 to 50); **WHEN** the same is done while Building, **THEN** the same. (AC-31; R68)
- [x] **GIVEN** `add_creature_bearer` with a hero id, an id already in use, or a base for a stat the creature catalogue lacks, **THEN** false, one fault each, nothing made; **GIVEN** a creature stat with no base given, **THEN** its base is the row's constant (or the row's lowest when it is a `creature` base not given) and one report names it. Lead ruling needed on the last case (default as written).
- [x] **GIVEN** the CI grep of Guideline 6, **WHEN** `add_creature_bearer(` or `remove_creature_bearer(` appears in any `src/` folder but `src/gameplay/creatures/` and `src/party/`, **THEN** the check fails (watched failing once, then restored).

---

## Implementation Notes

- Creature bearers live in the same `ModifierBook`, keyed by `BearerId`; `drop_party()` and the build never touch them (rule 12a).
- The grep goes beside the existing ban greps (`tools/ci/` or the spine check the movement and hits stories used; read `tests/run.sh` and `tools/ci/` for the house's form).
- `stat_value` and `list_stat` on a creature bearer work in every state.

---

## Out of Scope

- Creature behaviour's calls and its `move_speed` stat (creature-behaviour epic); the roster's `max_health` creature stat (roster epic); the creature receiver (roster).

---

## Files

- `src/party/heroes_and_party.gd` (`add_creature_bearer`, `remove_creature_bearer`)
- `tests/unit/party/party_creature_bearer_test.gd`
- the ban grep in the house's CI check script (`tools/ci/`)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: 32 creature bearers with 8 modifiers each hold (AC-27's set-up, story 023); a creature bearer at 128 modifiers refuses the next on its own, while a hero is unaffected; removing a bearer twice: the second is false with one fault.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_creature_bearer_test.gd` passing, and the grep check watched failing once under `bash tests/run.sh`.
**Status**: [x] `tests/unit/party/party_creature_bearer_test.gd` (25 tests) and `tests/integration/party/party_call_check_test.gd` (4 tests), passing; the check watched failing (2026-12-14)

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-004-the-stat-catalogue.md`, `story-008-a-list-applied-whole-or-not-at-all.md`
- Unlocks: creature-behaviour's making story (its caller); `story-023-bounded-work-and-the-half-millisecond.md`

## Lead note (2026-12-14, from story 009)

- Story 009 tests the "removed creature bearer" listing with a creature never made. Add the made-then-removed case here.

## Builder notes (2026-12-14, gameplay-programmer)

Built: `HeroesAndParty.add_creature_bearer` and `remove_creature_bearer` (replacing the "not built yet" refusals), `_creature_ids` (the module's own sealed id per creature, which `stat_changed` carries; `_own_id` now answers it), and `apply` announcing a creature's changes in every state (while Building only the heroes' and the party's stay silent). `PartyRules`: `CREATURE_BEARER`, `NOT_A_CREATURE_BEARER`, `hero_call_refusal(bearer)` and `creature_base_refusal(bases, creature_stats)` (pure). `tools/ci/party_call_check.sh` (Guideline 6), run by `tools/ci/spine_check.sh` beside the sound, input, world query and render checks. `party_natural_test.gd`'s `ALLOWED_WRITERS` gains `add_creature_bearer` (it sets creature bases in the book's base table; a creature has no natural values).

Lead note closed: the made-then-removed listing is tested (`test_a_made_then_removed_creature_is_not_listed_...`).

Decisions made under the owner's standing approval (each may be struck):

1. **Criterion 2's hero calls**: `change_health`, `change_mana` and `spend_mana` take a slot, so today a creature cannot be named to them (its `slot` is -1, refused `bad_slot`, tested); `restore_hero` is story 016's and the hero receiver story 018's. The refusal is built as the pure rule `PartyRules.hero_call_refusal(bearer)` (`creature_bearer` for a creature, `&""` for a hero, `unknown_bearer` for the party or null) and tested for each call. **Stories 016 and 018 must route a bearer through it** (016's `restore_hero` if it takes a bearer; 018's hero receiver before it reaches a slot). The criterion is ticked on that basis.
2. **The id kept**: the module keeps a sealed copy (`BearerId.for_creature(n)`) made at add, as it keeps its own hero and party ids; `stat_changed` carries that copy, equal to the caller's (`equals`), not the same instance.
3. **Bases** (criterion 4's ruling, default as written): a `creature` stat not given takes its row's lowest, with one warning naming it (a report, not a fault: the bearer is made). A `constant` stat always takes its row's value; a base given for one is not used, with one warning naming it (my call: the catalogue row is the authority for a constant). A given base is put in the stat's step with `StatDef.to_steps` (a true half rounds up); a base outside the row's limits is kept and the final is held to the limits. A base that is not a finite number is refused with one fault, like an unknown stat (`PartyRules.creature_base_refusal`).
4. **Refusals** (each false, one fault, nothing made): announcing (ADR-0006 D6), a null id, an id that is not a creature's (a hero, the party, or a creature number below 0), an id in use, a base the creature catalogue lacks (a hero stat such as `brawn` included) or not a number. Remove: announcing, null, a hero or the party (`not_a_creature_bearer` in the fault), a creature not a bearer now (removed twice).
5. **A removed number made again** starts from its new bases with no modifier (tested). Removing drops the bases, entries and index (`ModifierBook.remove_bearer`).
6. **Building**: a list naming a hero and a creature is made whole; only the creature's `stat_changed` is announced (rule 20 for the hero, rule 12a for the creature). **No party**: a list naming a creature and a hero is refused whole at the hero's index with `no_party` (R91; story 008's order).
7. **The check** is its own script, `tools/ci/party_call_check.sh` (the story names `tools/ci/`), not new lines inside `spine_check.sh`: story 018's `change_health(` grep (Guideline 5) belongs beside it. A `func` line declaring the method passes (Movement's `MovementStatValues` stand-in overrides `PartyStats` until story 021). Its test plants a scratch tree under the run's throwaway `user://`, never in `src/`.
8. No text rows: every refusal is a log line or an answer word, nothing a player reads.

Deliberate breaks (each seen failing, then restored): the given base ignored (14 fail); remove accepting a hero (1 fails); Building silent for creatures too (2 fail); no "in use" check (1 fails); the call check excluding all of `src/gameplay/` (1 fails: the planted call under `hits/` passes). The story-010 search caught the new `set_base` writer before it was allowed (1 failed in the full run).

Test runs (2026-12-14): `bash tests/run.sh party` 351 passed, 0 failed, 20 suites; `movement` 251 passed; `hits` 359 passed; `app` 205 passed; `spine` 30 passed; `bash tools/ci/spine_check.sh .` exit 0. `godot --headless --path . --import --quit` run for the new suites' `.uid` files (no new `class_name`).

Lead ruling needed: (a) criterion 4's last case, defaulted as written (row's lowest, one warning), plus my extension that a base given for a `constant` stat is not used and is reported; (b) decision 1: stories 016 and 018 carry the `creature_bearer` routing through `PartyRules.hero_call_refusal`.

## Lead rulings (2026-12-14, after build)

1. The builder's decisions are accepted as recorded in Builder notes.
2. (015) A base given for a `constant` stat is not used and one warning names it: accepted. Criterion 2's `creature_bearer` refusal exists today as `PartyRules.hero_call_refusal`; stories 016 (`restore_hero`) and 018 (the hero receiver) must send every bearer through it.

Status: Complete.
