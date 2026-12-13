# Epic: Conditions

> **Layer**: Feature
> **GDD**: design/gdd/conditions.md
> **Architecture Module**: `src/gameplay/conditions/` (`ConditionLayer.lay`, `step_conditions`, `cure`, `list`; a `PartyBuildPart`)
> **Milestone**: 3 (The fight)
> **Status**: Ready (parts Blocked: ADR-0003)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories conditions`

## Overview

A condition is a named state that stays on a hero or a creature for a while and changes what it can do: poisoned, hobbled, dazed, afraid. This system keeps every condition: what it is, how it is laid, how long it holds, what it does, what ends it. It is one rule for both sides, laid on a receiver as Hits defines it (GDD Overview).

ADR-0018 Decisions 8 and 9 give its edges: `ConditionLayer.lay(request, out)`, the step, cure and list, the rule-21 announcements, and a `PartyBuildPart`. It puts modifiers on through Heroes and party and ticks harm through Hits' `StrikeSink`. ADR-0006 Decision 7 settles when an answering call runs, which closes Conditions rule 21. Kinds are data rows; it adds the `venom` harm kind and ward to Hits' table from its own rows file.

Risks: Knowledge risk HIGH. The rest announcement's name and wire wait for system 15's record; the rule is tested with a stand-in (traceability, Known Gaps, TR-conditions-009).

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0018: The play modules' contracts | The five play modules see each other only through narrow bases written whole; `HarmReceivers` for heroes and creatures; rules as pure static functions over records, one state store per module, the module class as glue | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0005: State and dependency injection | No autoloads or lookup; App builds every service in Boot stages into one `Services` record; narrow `@abstract` bases; capabilities are handed out; named chance streams; `teardown()` after the last frame | HIGH |
| ADR-0006: Event architecture | Typed past-tense signals on the narrowest base, no bus; only App connects, in one wiring order; a handler records or defers to the one `Deferrer`, drained after each phase | HIGH |
| ADR-0007: Data, configuration and text | Every knob is JSON under `assets/data/<slug>/`, read once at Boot by `DataCatalog` against schemas in code; typed sealed records; words from our own text tables behind `Text` | LOW |
| ADR-0008: Scene management and area loading | A whole place loads behind Loading; `PlaceRoot` swaps one `Place` node; `LeavePlaceTask` and `LoadPlaceTask`; every RID kept in one ledger and freed by hand | HIGH |
| ADR-0010: Collision, bodies and navigation | The engine holds only static bodies; party and creature cylinders live in the `MoverRegistry`; every world question goes through `WorldQuery`; one `CylinderWalker`; one nav map per size class, 3 x 3 cells, first-in first-out `PathQueue` | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-conditions-001 | A kind is a data row of its fields, validated at start-up; a refused row leaves the kind absent | ADR-0007 ✅ |
| TR-conditions-002 | Three ranks; families; passing and lasting | ADR-0007 ✅ |
| TR-conditions-003 | Laying: nine ordered checks; a glancing blow carries nothing unless the kind sticks; immunity told as "shrugged off" | ADR-0005, ADR-0006 ✅ |
| TR-conditions-004 | `hold_body`, `hold_mind` in the catalogue; time worked out once at laying, floor `min_condition_time` | ADR-0007 ✅ |
| TR-conditions-005 | One of each kind per bearer; the stronger wins; the clock only runs down; at most 12 a bearer | ADR-0018 ✅ |
| TR-conditions-006 | Modifiers put on through Heroes and party; a refusal means not laid | ADR-0005, ADR-0006 ✅ |
| TR-conditions-007 | Ticks of harm on the world clock, 1 ms allowance, two ticks in a long frame both issued | ADR-0004 ✅ |
| TR-conditions-008 | Marks; barring short, capped, never twice running (steadied) | ADR-0018 ✅ |
| TR-conditions-009 | Ends, cures, going down (passing ends; nothing laid on a Down hero or dead creature), rest | ADR-0006, ADR-0018 ✅ |
| TR-conditions-010 | Nothing hidden: every condition on a bearer listed by weight, with hold, steadied and immunities | ADR-0005 ✅ |
| TR-conditions-011 | Announcements with rule 21's fields; nothing while building; answering calls deferred FIFO | ADR-0006 ✅ |
| TR-conditions-012 | Faces ailing and addled for the HUD, heavier first | ADR-0006 ✅ |
| TR-conditions-013 | Its two stats; the harm kind `venom` and the ward `ward_venom` added for heroes and creatures | ADR-0018 ✅ |
| TR-conditions-014 | Stepped bearer by bearer (heroes in slot order, then creatures in roster order), each in the order laid; laid this frame does not count down; after releases and creature strikes, before movement | ADR-0004 ✅ |
| TR-conditions-015 | Saved per hero with order; rebuilt in the building step silently; an unknown kind, or a condition whose modifiers are refused when put back, dropped and reported (R99 pt 14) | ADR-0005 ✅; part rests on ADR-0003 (Proposed): Blocked |
| TR-conditions-016 | Ten starting kinds as data; a hero's conditions travel with the party; a creature's go when it is unloaded | ADR-0008 ✅ |
| TR-conditions-017 | Text keys `cond.<id>.name`, `.what`, `.ends` | ADR-0007 ✅ |
| TR-conditions-018 | At most 0.2 ms a frame (proposal; rule 24's 1 ms the ceiling) | ADR-0013 ✅ |
| TR-conditions-019 | A reach's or burst's condition laid in the frame of the hit, a shot's one frame later; nothing told for a dead or Down bearer | ADR-0006, ADR-0010 ✅ |
| TR-conditions-020 | Another system grants and withdraws an immunity by source; a grant ends what it covers; grants are not saved and are granted again in the building step | ADR-0018 ✅ |

**Requirements covered by Accepted ADRs**: 20 / 20 (1 of them with a part resting on a Proposed record, listed under Blocked parts)

### Untraced Requirements

None.

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- Conditions restore from a save: **Blocked until ADR-0003 is accepted** (ADR-0018 D9). TR-conditions-015's building-step half is built for a new game now.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/conditions.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
