# Epic: Hits, damage and defence

> **Layer**: Feature (Core in the systems index; Feature in code (architecture § 3.3))
> **GDD**: design/gdd/hits-damage-and-defence.md
> **Architecture Module**: `src/gameplay/hits/` (`StrikeSink`, `step_shots`, `charge_landings`, the account of a blow)
> **Milestone**: 3 (The fight)
> **Status**: Ready
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories hits`

## Overview

Hits, damage and defence is the arithmetic of harm: who was touched, how cleanly, how much health each loses, and what else the blow did. The same rules run whichever side strikes (GDD Overview).

It harms through one receiver interface, `HarmReceivers`, implemented by Heroes and party for heroes and by the roster for creatures (ADR-0018 Decision 4). Reach is tested by our own arithmetic on upright cylinders; shots are swept each step through `WorldQuery` and the `MoverRegistry`; sight uses world-only rays (ADR-0010). Hits and Conditions call each other through narrow bases bound once at Boot (`ConditionLayer`, `StrikeSink`), and a unit test per side proves the calls cannot loop (architecture § 3.3). Chance comes from Hits' own injectable stream.

Risks: Knowledge risk HIGH. With supplied rolls the same hits and harm at 30, 60 and 144 steps a second (TR-hits-022) is the test that guards it.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0018: The play modules' contracts | The five play modules see each other only through narrow bases written whole; `HarmReceivers` for heroes and creatures; rules as pure static functions over records, one state store per module, the module class as glue | HIGH |
| ADR-0010: Collision, bodies and navigation | The engine holds only static bodies; party and creature cylinders live in the `MoverRegistry`; every world question goes through `WorldQuery`; one `CylinderWalker`; one nav map per size class, 3 x 3 cells, first-in first-out `PathQueue` | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0005: State and dependency injection | No autoloads or lookup; App builds every service in Boot stages into one `Services` record; narrow `@abstract` bases; capabilities are handed out; named chance streams; `teardown()` after the last frame | HIGH |
| ADR-0006: Event architecture | Typed past-tense signals on the narrowest base, no bus; only App connects, in one wiring order; a handler records or defers to the one `Deferrer`, drained after each phase | HIGH |
| ADR-0007: Data, configuration and text | Every knob is JSON under `assets/data/<slug>/`, read once at Boot by `DataCatalog` against schemas in code; typed sealed records; words from our own text tables behind `Text` | LOW |
| ADR-0008: Scene management and area loading | A whole place loads behind Loading; `PlaceRoot` swaps one `Place` node; `LeavePlaceTask` and `LoadPlaceTask`; every RID kept in one ledger and freed by hand | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-hits-001 | Receivers (heroes, creatures) with side, body, "can be harmed", "untouchable", "take harm"; the party is one body holding four receivers | ADR-0010, ADR-0018 ✅ |
| TR-hits-002 | Strikes with fixed fields and limits, four shapes; one outside its limits refused and reported | ADR-0010 ✅ |
| TR-hits-003 | Reach tested by our own arithmetic on upright cylinder bodies | ADR-0010 ✅ |
| TR-hits-004 | Shots swept each step; at most `max_shots` 64 in flight, more refused | ADR-0010, ADR-0013 ✅ |
| TR-hits-005 | Bursts to the nearest point of a body, full harm | ADR-0010 ✅ |
| TR-hits-006 | Direct strikes name receivers; no distance, angle or sight test | ADR-0010 ✅ |
| TR-hits-007 | Sight: world-only rays; bodies never block | ADR-0010 ✅ |
| TR-hits-008 | No roll to hit; nearest receivers first (by angle then gap, or by distance) | ADR-0018 ✅ |
| TR-hits-009 | Which hero takes a blow, and the lean, drawn from Hits' chance source; one number drawn for the choice whenever at least one hero can be chosen, none when none can (R99 pt 14) | ADR-0005 ✅ |
| TR-hits-010 | Quality glancing, solid, telling; open from Creature behaviour | ADR-0005, ADR-0006 ✅ |
| TR-hits-011 | Harm, kinds, armour, wards; every hit worked out, then applied in order through H&P's "change health" or the roster's call; no other system subtracts health | ADR-0005, ADR-0006 ✅ |
| TR-hits-012 | Jolt and footing; staggers (never for a receiver that went down or died, R97 pt 9); `stagger_rest`; pushes as directed tells | ADR-0006, ADR-0010 ✅ |
| TR-hits-013 | Falls and returns charged in the landings step; `fall_merge_time` | ADR-0004, ADR-0010 ✅ |
| TR-hits-014 | Six stats registered for heroes and creatures; the starting kit's modifiers | ADR-0007 ✅ |
| TR-hits-015 | One chance source, injectable; the last `account_keep` (32) accounts readable | ADR-0005 ✅ |
| TR-hits-016 | Announcements: strike resolved (with places, reason), whiff, staggered | ADR-0006 ✅ |
| TR-hits-017 | World clock only; strikes refused while the world is stopped; a frame's strikes resolve in issue order against that frame's bodies; down earlier gives 0; a striker down earlier in the frame still strikes | ADR-0004 ✅ |
| TR-hits-018 | Nothing saved; leaving an area spends every shot | ADR-0005, ADR-0008 ✅ |
| TR-hits-019 | At most 0.5 ms a frame (proposal) | ADR-0013 ✅ |
| TR-hits-020 | Hits' answer to the issuer is only recorded; a reach, burst or direct strike's lay comes in the frame of the hit, a shot's one frame later; the lay comes whether the striker stands or not, never on a dead creature | ADR-0006, ADR-0010 ✅ |
| TR-hits-021 | In the AC-47 frame: at most 512 sight rays, 64 shot path tests, and no node added to the tree | ADR-0010, ADR-0013 ✅ |
| TR-hits-022 | With supplied rolls, the same hits and harm at 30, 60 and 144 steps a second | ADR-0004, ADR-0005, ADR-0010 ✅ |
| TR-hits-023 | The kinds of harm are a list another system adds to at start-up with a ward stat (Conditions adds `venom`, `ward_venom`); a strike of an unknown kind is refused | ADR-0007, ADR-0018 ✅ |

**Requirements covered by Accepted ADRs**: 23 / 23

### Untraced Requirements

None.

## Blocked Parts

None. The manifest marks nothing in this module Blocked.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/hits-damage-and-defence.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
