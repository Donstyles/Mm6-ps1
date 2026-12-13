# Epic: Heroes and party

> **Layer**: Core (Foundation in the systems index's design order; Core in code (architecture § 3.3))
> **GDD**: design/gdd/heroes-and-party.md
> **Architecture Module**: `src/party/` (`heroes_and_party.gd`, `party_stats.gd`, `party_pools.gd`, `party_formulas.gd`, `party_rules.gd`; `PartyBuildTask`)
> **Milestone**: 2 (The walk) for the stat catalogue and `party_walk_speed`, which Movement reads; 3 (The fight) for pools, Standing and Down, bands and creature bearers
> **Status**: Ready (parts Blocked: ADR-0003)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories heroes-and-party`

## Overview

Heroes and party holds what the game knows about the four heroes: name, calling, seven attributes, health and mana, Standing or Down. It owns the one rule by which every bonus and penalty is combined into the numbers other systems use, so no system keeps its own copy of a hero (GDD Overview).

ADR-0018 writes its edges whole: `PartyStats`, `PartyPools`, the heroes' `HarmReceivers`, the `PartyBuildTask`, creature bearers made and dropped by two calls, and the rule-19 announcements in fixed order. Rules are pure static functions in `party_formulas.gd` and `party_rules.gd` over plain records and sealed data rows, pinned by unit tests that build no module; one state store; the module class as glue. "Party down" is counted at the end of every drawn frame (ADR-0004's `f5_end_frame`). ADR-0006 Decision 7 settles when an answering call runs.

Milestone 2 needs only the stat catalogue and the walk speed for Movement. The rest is the fight's.

Risks: Knowledge risk HIGH (`@abstract`, typed dictionaries). Saving waits on ADR-0003.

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

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- `PartyBuildTask` from a save, the saved H&P record, `register_fields` and `save_writer`: **Blocked until ADR-0003 is accepted** (ADR-0018 D9). TR-party-001 and TR-party-015 are built for a new game and "Try again" now; their save halves wait.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/heroes-and-party.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
