# Epic: Heroes and party

> **Layer**: Core (Foundation in the systems index's design order; Core in code (architecture § 3.3))
> **GDD**: design/gdd/heroes-and-party.md
> **Architecture Module**: `src/party/` (`heroes_and_party.gd`, `party_stats.gd`, `party_pools.gd`, `party_formulas.gd`, `party_rules.gd`; `PartyBuildTask`)
> **Milestone**: 2 (The walk) for the stat catalogue and `party_walk_speed`, which Movement reads; 3 (The fight) for pools, Standing and Down, bands and creature bearers
> **Status**: Ready (stories written 2026-12-14)
> **Unblocked 2026-12-14**: ADR-0003 Accepted (manifest 2026-12-14.2); the save parts are Ready
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-14.3
> **Stories**: 24 stories (021 to 024 added 2026-12-14; 0 Blocked): see Stories below for each status

## Overview

Heroes and party holds what the game knows about the four heroes: name, calling, seven attributes, health and mana, Standing or Down. It owns the one rule by which every bonus and penalty is combined into the numbers other systems use, so no system keeps its own copy of a hero (GDD Overview).

ADR-0018 writes its edges whole: `PartyStats`, `PartyPools`, the heroes' `HarmReceivers`, the `PartyBuildTask`, creature bearers made and dropped by two calls, and the rule-19 announcements in fixed order. Rules are pure static functions in `party_formulas.gd` and `party_rules.gd` over plain records and sealed data rows, pinned by unit tests that build no module; one state store; the module class as glue. "Party down" is counted at the end of every drawn frame (ADR-0004's `f5_end_frame`). ADR-0006 Decision 7 settles when an answering call runs.

Milestone 2 needs only the stat catalogue and the walk speed for Movement. The rest is the fight's.

Risks: Knowledge risk HIGH (`@abstract`, typed dictionaries). Saving waited on ADR-0003, accepted 2026-12-14.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0018: The play modules' contracts | The five play modules see each other only through narrow bases written whole; `HarmReceivers` for heroes and creatures; rules as pure static functions over records, one state store per module, the module class as glue | HIGH |
| ADR-0005: State and dependency injection | No autoloads or lookup; App builds every service in Boot stages into one `Services` record; narrow `@abstract` bases; capabilities are handed out; named chance streams; `teardown()` after the last frame | HIGH |
| ADR-0006: Event architecture | Typed past-tense signals on the narrowest base, no bus; only App connects, in one wiring order; a handler records or defers to the one `Deferrer`, drained after each phase | HIGH |
| ADR-0007: Data, configuration and text | Every knob is JSON under `assets/data/<slug>/`, read once at Boot by `DataCatalog` against schemas in code; typed sealed records; words from our own text tables behind `Text` | LOW |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-party-001 | Four heroes in fixed slots 1 to 4; a hero is a record of fixed fields and nothing more | ADR-0005 ✅; part rests on ADR-0003 (Proposed): Blocked |
| TR-party-002 | Callings and the first party are data; a spread not summing to `start_attr_total` refuses the calling; a first party of fewer than four heroes refuses its file and the game does not start | ADR-0007 ✅ |
| TR-party-003 | Seven attributes; a natural value only rises | ADR-0018 ✅ |
| TR-party-004 | Edge from a final attribute (formula 2) | ADR-0018 ✅ |
| TR-party-005 | Pools are whole numbers; only this system writes a pool (change health, change mana, spend mana, each with a reason); all three refused while Building or No party | ADR-0005 ✅ |
| TR-party-006 | Standing/Down read from health; "party down" counted at the end of every drawn frame, even with the world stopped, after every call of the frame | ADR-0004, ADR-0006 ✅ |
| TR-party-007 | Four health bands (formula 5); a change of band announced | ADR-0006, ADR-0018 ✅ |
| TR-party-008 | One stat catalogue keyed by name and bearer kind (base, lo/hi, step, tier 0 to 3, owner); a repeat refused; closed after start-up | ADR-0007 ✅ |
| TR-party-009 | Creature bearers made and dropped by two calls, accepted in every party state; only "stat changed" announced for them | ADR-0018 ✅ |
| TR-party-010 | Modifiers flat or percent with source, stack key, label; percentages add (formula 1); strongest per stack key; `max_modifiers_per_bearer` | ADR-0018 ✅ |
| TR-party-011 | A list of changes taken whole or refused whole, each judged against the state the earlier ones leave (R91); recomputed once, lower tiers first; one announcement per stat that ended different | ADR-0018 ✅ |
| TR-party-012 | Nothing hidden: base, every modifier with label, value, source, counted or ignored, and the final value can be listed | ADR-0018 ✅ |
| TR-party-013 | No clock of its own; pools may change while the world is stopped | ADR-0005 ✅ |
| TR-party-014 | Announcements in rule 19's fixed order; a listener's answering call runs after the change in hand, FIFO | ADR-0006 ✅ |
| TR-party-015 | Building step (No party, Building, Live) from new, from a save, on "Try again"; the save holds the rule-2 record only; a missing calling refuses the build; nothing announced while building | ADR-0005 ✅; part rests on ADR-0003 (Proposed): Blocked |
| TR-party-016 | At most 0.5 ms a frame (proposal) | ADR-0013 ✅ |

**Requirements covered by Accepted ADRs**: 16 / 16 (2 of them with a part resting on a Proposed record, listed under Blocked parts)

### Untraced Requirements

None.

## Blocked Parts

- `PartyBuildTask` from a save, the saved H&P record, `register_fields` and `save_writer`: **Unblocked 2026-12-14: ADR-0003 Accepted** (manifest 2026-12-14.2 lifted every "Blocked until ADR-0003"). TR-party-001 and TR-party-015's save halves are stories 019, 020 and 022.
- Nothing in this epic rests on a Proposed record. (ADR-0014, still Proposed, governs no H&P part.)

## Stories

Written 2026-12-14 by the producer (`/create-stories`, `workflow: full`, `story_granularity: fine`, `qa.level: full`, `review_mode: full`). Ready means every record the story rests on is Accepted; "Other epics" in a story names unbuilt work it waits on.

| # | Story | Type | Estimate | Milestone | Status | Depends on | ADR |
|---|-------|------|----------|-----------|--------|------------|-----|
| 001 | [The party's data: callings, first party, knobs and stat rows checked at Boot](story-001-party-data-checked-at-boot.md) | Logic | M | 2 | Complete | none | ADR-0007, ADR-0018 |
| 002 | [`PartyFormulas`: formulas 1 to 6, pure and table-tested](story-002-party-formulas.md) | Logic | M | 2 | Complete | none | ADR-0018 |
| 003 | [The bases `PartyStats`, `PartyPools`, `PartyBuildPart`, the edge records and `FakeParty`; Hits and Movement typed on `PartyStats`](story-003-bases-records-and-fakes.md) | Logic | M | 2 | Complete | none | ADR-0018, ADR-0005, ADR-0006 |
| 004 | [The stat catalogue: `StatDef` by name and bearer, `register_stats`, tiers, `close_catalogue`](story-004-the-stat-catalogue.md) | Logic | M | 2 | Complete | 001, 002, 003 | ADR-0018, ADR-0007 |
| 005 | [The first party built from new: No party, Building, Live, `party_ready`](story-005-the-first-party-built-from-new.md) | Logic | L | 3 | Complete | 001-004 | ADR-0018, ADR-0005, ADR-0004 |
| 006 | [Modifiers added, replaced and refused; `max_modifiers_per_bearer`](story-006-modifiers-added-replaced-and-refused.md) | Logic | M | 3 | Complete | 004, 005 | ADR-0018 |
| 007 | [Stack keys and the combining rule, the same in every order](story-007-stack-keys-and-the-combining-rule.md) | Logic | M | 3 | Complete | 006 | ADR-0018 |
| 008 | [A list applied whole or not at all; recompute once; pools cut once](story-008-a-list-applied-whole-or-not-at-all.md) | Logic | M | 3 | Complete | 007, 012 | ADR-0018, ADR-0006 |
| 009 | [Nothing hidden: `list_stat`](story-009-nothing-hidden-the-stat-listing.md) | Logic | S | 3 | Complete | 007 | ADR-0018 |
| 010 | [Natural values only rise; `edge_of`](story-010-natural-values-rise-and-edge.md) | Logic | S | 3 | Complete | 008 | ADR-0018 |
| 011 | [Pools: change health, change mana, spend mana](story-011-pools-change-and-spend.md) | Logic | M | 3 | Complete | 002, 005 | ADR-0018, ADR-0005 |
| 012 | [Standing and Down, bands, one change's announcement order](story-012-standing-down-and-bands.md) | Logic | M | 3 | Complete | 011 | ADR-0018, ADR-0006 |
| 013 | ["Party down" at the end of every drawn frame](story-013-party-down-at-the-end-of-the-frame.md) | Logic | S | 3 | Complete | 012 | ADR-0004, ADR-0006, ADR-0018 |
| 014 | [Answers after the change in hand; no clock of its own](story-014-answers-after-the-change-in-hand-and-no-clock.md) | Integration | M | 3 | Complete | 012, 013 | ADR-0006, ADR-0004, ADR-0005 |
| 015 | [Creature bearers in every party state](story-015-creature-bearers.md) | Logic | M | 3 | Complete | 004, 008 | ADR-0018 |
| 016 | [`restore_hero` and `restore_party`](story-016-restore-hero-and-restore-party.md) | Logic | S | 3 | Complete | 012, 013 | ADR-0018 |
| 017 | [Build parts in order; the Building and No-party refusals](story-017-build-parts-and-the-building-state.md) | Logic | M | 3 | Complete | 005, 008, 011, 016 | ADR-0018, ADR-0005 |
| 018 | [`hero_receivers()` and `party_pools()`; the `change_health(` grep](story-018-hero-receivers-and-the-pools-adapter.md) | Logic | S | 3 | Complete | 010, 011, 012 | ADR-0018, ADR-0005 |
| 019 | [The saved hero records: `register_fields`, `save_writer`](story-019-saved-hero-records.md) | Integration | M | 3 | Complete | 005, 011 | ADR-0003, ADR-0005, ADR-0018 |
| 020 | [The party built from a save: corrections, refusals, the round trip](story-020-the-party-built-from-a-save.md) | Integration | L | 3 | Complete | 013, 017, 019 | ADR-0018, ADR-0003, ADR-0005 |
| 021 | [App builds H&P, registers every stats file, hands `PartyStats` to Movement, F5 step, `party_down` wired](story-021-app-builds-heroes-and-party.md) | Integration | M | 2 | Done | 001, 003, 004 (013 for its M3 half) | ADR-0005, ADR-0004, ADR-0006, ADR-0018 |
| 022 | [The build in new game, load and "Try again"; fields registered, writer collected](story-022-the-build-in-new-game-load-and-try-again.md) | Integration | M | 3 | Done | 017, 020, 021 | ADR-0005, ADR-0018, ADR-0008, ADR-0004 |
| 023 | [Bounded work: 36 finals for 36 changes; the 0.5 ms recorded](story-023-bounded-work-and-the-half-millisecond.md) | Integration | M | 3 | Done | 008, 015 | ADR-0013, ADR-0018 |
| 024 | [The busy frame inside named worst frame (h): the three GDScript steps; `BUDGET_MS` names (h)](story-024-the-busy-frame-inside-named-worst-frame-h.md) | Integration | M | 3 | Done | 023 | ADR-0013 (amendment 2026-12-14 (b)), ADR-0018 |

23 stories: 17 Logic, 6 Integration, 0 Visual/Feel, 0 UI, 0 Config/Data; 0 Blocked. Estimates: 5 S, 16 M, 2 L.

**Milestone 2 path** (the walk reads `party_walk_speed` from the real `PartyStats`): 001, 002, 003 in parallel, then 004, then 021's M2 half. **Milestone 3 critical path**: 005, 011, 012, 013, then 006, 007, 008, then 017, 019, 020, 022. 009, 010, 014, 015, 016, 018 and 023 branch off it.

QL-STORY-READY: the QA lens was applied by the producer (no qa-lead agent could be spawned in this run): 22 ADEQUATE, 1 GAPS accepted (023: the time half rests on ADR-0013's unbenchmarked reference machine; recorded, not judged). Each story's QA Test Cases names its edge cases; full Given/When/Then specs can still be generated with `/qa-plan heroes-and-party`.

GDD acceptance criteria not covered here: AC-26 (UI: the HUD's boards at Hurt, Grave, Down and raised) belongs to the HUD epic, which builds the boards (Producer decision 7). AC-21's second half (the 64-call guard) is replaced by ADR-0006's Deferrer bounds (Producer decision 6). Every other AC (01 to 25, 27 to 33) is in a story above.

## Producer decisions (2026-12-14)

Made by the producer without asking, under the owner's standing approval ("i auto approve everything") and `automation: guided`, by the coordinator's instruction. Each may be struck by the owner or overruled by the lead.

1. **ADR-0003 is Accepted** (2026-12-14, manifest 2026-12-14.2), so the save halves the epic marked Blocked are written now: stories 019 (saved records), 020 (built from a save) and 022 (the load path in App). The epic's old "Blocked until ADR-0003" text is replaced above.
2. **23 stories, not one per criterion.** `story_granularity` resolves to `fine`; as the other epics do, each story is one behaviour with the criteria that share its code and test (3 to 5). Two stories are L (005, the build machinery; 020, the save build): each is one task and one test file, so they were not split further.
3. **Folder.** ADR-0018 Key Interfaces and the manifest's folder table put the module in `src/party/` (not `src/gameplay/party/`, where the other play modules live). Followed as written; tests in `tests/unit/party/` and `tests/integration/party/`.
4. **Slots are 0 to 3 in code.** ADR-0006 Decision 2 makes a hero its slot, `int` 0 to 3; the GDD numbers slots 1 to 4. Stories test "slot 0 and slot 5" as -1 and 4. The saved id uses 1 to 4 (`game/party/hero/1` to `/4`), matching ADR-0003's example; story 019 records it as a lead ruling with that default.
5. **Edits outside `src/party/`.** Three stories change files other epics own, each a narrow change the owner's own docs already ask for: story 003 types `stats` as `PartyStats` in `hits.gd` and `movement.gd` and rebases `FakePartyStats`/`QuietPartyStats`; story 004 makes Movement's stats file seal into `StatDef` (ADR-0018 D3: "each module's rows become `StatDef`") and retires `MovementStatRow`; story 021 ends `MovementStatValues`' stand-in role (party-movement story 015, lead ruling 3) and edits `src/app/`. No other epic's file is touched.
6. **The 64-call guard is not built.** GDD Edge Cases and AC-21 ask that after 64 chained listener calls the rest be dropped. ADR-0006 Decision 7 "settles Heroes and party rule 19": answers run at the phase's drain, and Decision 8 bounds every drain by an acyclic defer graph (checked in `app_wiring_test.gd`) and `deferred_calls_max` (1,000, data) with an `overflowed` report. A listener that answers `health_changed` by changing health would put a cycle in that graph and fail the wire check before it runs. Story 014 builds AC-21's first half; the second half is met by ADR-0006's mechanism. A GDD revision is owed: Edge Cases' 64-call line and AC-21's second half should cite ADR-0006 Decision 8 (flagged for the game designer).
7. **AC-26 (UI) goes to the HUD epic.** It needs the HUD's boards, tube, outline and portrait (HUD rules 11, 12, 15, 18); this module draws nothing (GDD Visual/Audio). The HUD epic's party-board story should carry it, reading H&P through `FakeParty` or the real module.
8. **`set_party_shot_range` is not this epic's.** `CreatureActivity.set_party_shot_range(metres)` takes the party's longest shot, which is a property of the acts in the heroes' hands (Hits' `shot_range` of the longest act). Creature-behaviour story 102's ruling names the caller as Hero actions "when the hands change"; H&P knows no acts. No story here; the hero-actions epic carries it (with App's line).
9. **The party bearer exists in every state.** Movement reads `party_walk_speed` every step from Boot on, before any party is built. Story 004 defaults the party bearer's stats to be answered in every state (base plus its modifiers), with hero bearers absent in No party; party modifiers follow the hero rule (refused in No party). Recorded there as a lead ruling needed.
10. **"Party down" needs App's F5 line.** `end_frame` registered in `f5_end_frame` (ADR-0004) is App's line in story 021; until then Game flow hears no `party_down` (it is in `NOT_YET_WIRED`).
11. **Dropping the party.** The States table has Live to No party ("the game returns to the title", "Try again", a load in play) but no ADR names the call. Story 005 adds `drop_party()` and a `PartyDropTask` (`&"drop_party"`) placed before `build_party` in the "Try again" and load lists (story 022), as a lead ruling needed with that default.
12. **A build from a save needs the store.** `build_task(from_save)` has no store parameter. Story 020 defaults to H&P keeping the `WorldState` App hands at `register_fields` for reads in the build only (as Game flow reads its field on `loaded`); the alternative `build_task(from_save, store)` is offered as a lead ruling.
13. **An empty saved name.** Rule 20 says it "becomes the calling's name", but H&P holds no `Text`. Story 020 defaults to a data field `default_hero_name` per calling in `party_callings.json`; lead ruling needed.
14. **Other epics' rows in the catalogue.** Hits reads `might`, `keenness`, `slip`, `armour` and `ward_<kind>` through `stat_value`, but `assets/data/hits/` has no `hits_stats.json` yet; Conditions' `hold_body`, `hold_mind`, `ward_venom`; Hero actions' `haste`; Creature behaviour's `move_speed`; the roster's creature `max_health`. Each is its own epic's stats file; story 021 registers whatever `<slug>_stats` files the catalog holds, so each lands with its owner.
15. **Phase 6 ask** ("May I write these stories"): taken as yes under the standing approval. `production/epics/index.md` was not updated: this run writes only inside this epic's folder; its row should read `23 stories`.


## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/heroes-and-party.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted

## Lead rulings (2026-12-14, on the producer's decisions)

1. Decision 9 is ruled as defaulted: the party bearer answers in every party state, so Movement reads `party_walk_speed` from Boot onward.
2. Decision 11 is ruled as defaulted: dropping the party (Live to No party) is `drop_party()` with a `PartyDropTask`.
3. Decision 12 is ruled as defaulted: H&P keeps the store handed to it at `register_fields` and builds from a save through it.
4. Decision 13 is ruled as defaulted: an empty saved hero name becomes the calling's `default_hero_name` data field.
5. Decisions 3 (`src/party/`) and 5 (the three narrow edits outside it) are confirmed. The game-designer's GDD revision in decision 6 is owed.
