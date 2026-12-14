# Story 021: App builds Heroes and party at Boot stage 8, registers every module's stat rows and closes the catalogue at stage 9, hands it to Movement as `PartyStats` in place of `MovementStatValues`, registers `end_frame` in `f5_end_frame`, and wires `party_down` to Game flow

> **Epic**: Heroes and party
> **Status**: Done
> **Layer**: Core (`src/party/`, `src/app/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2 (Movement reads `party_walk_speed` from the real `PartyStats`)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

ADR-0005 Decision 9: stage 8 builds `heroes` (the stat catalogue opens); stage 9 calls `heroes.register_stats(rows)` once per module's stats file, then `close_catalogue()`, then builds the play modules in ADR-0018's order, each handed `heroes` as `PartyStats` (and `heroes.party_pools()` to Conditions; `heroes.hero_receivers()` to the router). ADR-0004: `HeroesAndParty.end_frame` is the `f5_end_frame` step. ADR-0006: Game flow hears `party_down` (D) through `wire_game_flow`; the catalogue's `NOT_YET_WIRED` holds `[party_down, Game flow]`. ADR-0005 G13: adding a module is a `Services` field, its stage line, append to `built`, `wire_<module>`, and its writer. Party-movement story 015's lead ruling 3 keeps `MovementStatValues` as Movement's stand-in "until Heroes and party builds `PartyStats`".

**GDD**: `design/gdd/heroes-and-party.md`, rules 10, 12 (start-up registration); Interactions rows 2 (Movement adds `party_walk_speed`, reads its final value) and 6 (Game flow hears "party down").
**Requirement**: `TR-party-008` (registered at start-up, closed after), `TR-party-006` (the F5 step); serves `TR-movement-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0005: State and dependency injection (Decision 9, stages 8 and 9; G13); ADR-0004 (step registration, `f5_end_frame`); ADR-0006 (Decision 3, wiring; the catalogue); ADR-0018 (Key Interfaces `register_stats`, `close_catalogue`)
**ADR Decision Summary**: No autoloads; App builds and hands every service; only App connects; H&P is built before every module that reads it.
**ADR Version**: ADR-0005 2026-12-12; ADR-0004 2026-12-12; ADR-0006 2026-12-12; ADR-0018 2026-12-13
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none beyond App's own; every `Services` field typed.

**Control Manifest Rules (Foundation, Composition root; Events; Core, Heroes and party)**:
- Required: adding a module: a `Services` field, its stage line, append to `built`, `wire_<module>` in `src/app/wiring.gd`. (ADR-0005 G13)
- Required: `register_stats` once per module's stats file at stage 9, then `close_catalogue()`. (ADR-0018 Key Interfaces)
- Forbidden: a stand-in put in a `Services` field; a module naming a stand-in. (ADR-0005 review record; boot rulings)

---

## Acceptance Criteria

- [ ] **GIVEN** App booted headless in a throwaway `user://`, **THEN** `services.heroes` is a `HeroesAndParty` in No party, `PartySchema` is registered with the catalog, `register_stats` was called once for `party_stats` and once for `movement_stats` (and once for every other `<slug>_stats` file the catalog holds), `close_catalogue()` was called after the last, and a later `register_stats` call is refused.
- [ ] **GIVEN** the booted App, **THEN** Movement was handed `services.heroes` as its `PartyStats`; no `MovementStatValues` is handed as `stats`; `MovementStatValues` remains only as the source of `walk_speed_base` (`base_of`) or is removed with that read moved to `StatDef`; and with the party walking, `party_walk_speed` read by Movement is 5.0, and a test `apply` of a +30% on it gives 6.5 (once a party exists to accept modifiers).
- [ ] **GIVEN** the booted loop, **THEN** `heroes.end_frame` is registered in `f5_end_frame`; `wire_game_flow` connects `heroes.party_down` to `GameFlow._on_party_down`; `[party_down, Game flow]` is removed from `NOT_YET_WIRED`; and `app_wiring_test.gd` (the static wire check) passes with H&P in its holder fields.
- [ ] **GIVEN** a booted App and a test build of the first party driven to `party_down`, **WHEN** F5 of that frame ends, **THEN** Game flow has deferred its Defeat request and enters Defeat at the next F0 (Game flow rule 11b, built).
- [ ] **GIVEN** `teardown()` of every built module, **THEN** no catalogue signal of `PartyStats` keeps a connection (the existing teardown check).

---

## Implementation Notes

- Stage 8 is new in `boot_stages.gd` if absent: build `HeroesAndParty.new(callings, first_party, tuning, deferrer, logger)` from the catalog's sealed records.
- The router (`Receivers.new(heroes.hero_receivers(), roster.creature_receivers(), logger)`), `conditions(...)`, `hits(...)` and `heroes.bind_build_parts(...)` wait for App to build the roster, Conditions and Hits; each of those stories carries its line (as party-movement story 015's ruling 6 did). This story leaves them out and names them in the completion notes.
- `register_fields(world_state)` and the writer into `SaveAndLoad` are story 022's.
- `party_ready`'s listeners (Hero actions D, Hits D, HUD R) are wired by their owners' stories.

---

## Out of Scope

- The build task in App's launch, load and "Try again" lists (story 022). The router and build parts (other epics' App stories).

---

## Files

- `src/app/boot_stages.gd`, `src/app/services.gd`, `src/app/wiring.gd`, `src/app/wiring_catalogue.gd` (`NOT_YET_WIRED` only)
- `src/gameplay/movement/movement_stat_values.gd` (its `stat_value` role ends)
- `tests/integration/app/app_builds_heroes_test.gd`; `tests/integration/app/app_wiring_test.gd`, `app_boot_stage_one_test.gd` (holder fields, built order)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Boot test in a throwaway `user://`. Edge cases: a refused `party_first_party.json` stops Boot at stage 2 (the start-up failure screen), so stage 8 never runs; a stats file whose rows were all refused registers nothing and Boot goes on (a stat no row names answers 0.0 with one fault).

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_builds_heroes_test.gd` passing, and the `app` and `movement` suites passing under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-001-party-data-checked-at-boot.md`, `story-003-bases-records-and-fakes.md`, `story-004-the-stat-catalogue.md`, `story-013-party-down-at-the-end-of-the-frame.md` (the M3 half; the M2 half needs only 001, 003, 004)
- Other epics: boot-and-composition-root (stage 8); party-movement story 015 (Complete: Movement built at stage 9).
- Unlocks: `story-022-the-build-in-new-game-load-and-try-again.md`; the App stories of Hits, Conditions, Hero actions, the roster and Creature behaviour (they take `services.heroes`)

## Lead rulings (2026-12-14, after build)

1. Accepted: `MovementStatValues` stays, narrowed to `base_of`, and is no longer a `PartyStats`.
2. Accepted: `wire_game_flow` takes H&P as a fourth optional `PartyStats` parameter; every `*_stats` file is found from `shipped_schemas()`.
3. `teardown()` on H&P moves to story 022, which binds parts and keeps the store: H&P gains `teardown()` and an entry in `built` (after `nav_maps`, before `movement`), and `app_boot_stage_one_test`'s expected order changes with it.
4. Story 021 is Done: 9 new tests; seen failing with the stage 8 call and the `party_down` connect each removed.
