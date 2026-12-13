# Epic: Hits, damage and defence

> **Layer**: Feature (Core in the systems index; Feature in code (architecture § 3.3))
> **GDD**: design/gdd/hits-damage-and-defence.md
> **Architecture Module**: `src/gameplay/hits/` (`StrikeSink`, `step_shots`, `charge_landings`, the account of a blow)
> **Milestone**: 3 (The fight)
> **Status**: Ready
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: 36 stories (see Stories below)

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

## Stories

Stories 001 to 012 need no other play module: they run on fakes and pure rules, and can be built as soon as `MoverRegistry` exists (story 007's constructor takes it; it is the world-queries-and-navigation epic's, which has no stories yet). Stories 013 onward each name the epic they wait on. Every one of the GDD's 61 criteria (AC-01 to AC-60 and AC-47a) is in exactly one story.

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 001 | [Hits' knobs and kinds of harm are checked at load, and a kind added twice is refused](story-001-hits-data-and-kinds-checked-at-load.md) | Logic | Ready | 3 | ADR-0018, ADR-0007 |
| 002 | [A strike is one record, and one outside rule 5's limits is refused and reported](story-002-a-strike-outside-its-limits-is-refused.md) | Logic | Complete | 3 | ADR-0018, ADR-0010 |
| 003 | [Formula 1 says whether a reach touches, and rule 13 takes the nearest receivers first](story-003-reach-touches-by-formula-1-nearest-first.md) | Logic | Complete | 3 | ADR-0010, ADR-0018 |
| 004 | [Formulas 3 and 4 make a blow glancing, solid or telling, and a strike that does not roll is solid with no draw](story-004-quality-by-formulas-3-and-4.md) | Logic | Complete | 3 | ADR-0018, ADR-0005 |
| 005 | [Formula 5 works out the harm of one hit, from roll to rounding, at its edges too](story-005-harm-by-formula-5.md) | Logic | Complete | 3 | ADR-0018 |
| 006 | [A blow on one hero goes to a covering hero first, and one number is drawn whenever any hero can be chosen](story-006-which-hero-takes-a-blow.md) | Logic | Complete | 3 | ADR-0018, ADR-0005 |
| 007 | [Hits works out every hit of a strike first, then applies each through `HarmReceivers` in order, and answers the issuer](story-007-every-hit-worked-out-then-applied.md) | Logic | Complete | 3 | ADR-0018, ADR-0006, ADR-0010 |
| 008 | [A blow on an open creature is telling with no draw, and a hero can never be marked open](story-008-an-open-creature-takes-a-telling-blow.md) | Logic | Complete | 3 | ADR-0018 |
| 009 | [A blow staggers by formula 6 when its jolt meets the footing, never one that put its receiver down](story-009-a-blow-staggers-by-formula-6.md) | Logic | Complete | 3 | ADR-0018, ADR-0006 |
| 010 | [Each hit keeps an account of every part by name, the last 32 are readable, and a fixed start gives the same fight](story-010-chance-and-the-account-of-a-blow.md) | Logic | Complete | 3 | ADR-0018, ADR-0005 |
| 011 | [Hits reads no time but the world clock](story-011-hits-reads-only-the-world-clock.md) | Logic | Complete | 3 | ADR-0004, ADR-0013 |
| 012 | [A shot in flight keeps the might it was loosed with, flies on if its striker goes down, and no more than 64 fly](story-012-shots-in-flight-keep-their-strike.md) | Logic | Complete | 3 | ADR-0010, ADR-0013, ADR-0004 |
| 013 | [In a test place a reach misses above its height band, behind a wall and on an untouchable creature, and bodies never block it](story-013-reach-in-the-world-height-sight-untouchable.md) | Integration | Complete | 3 | ADR-0010, ADR-0018 |
| 014 | [Strikes harm only the sides they name, and a burst reaches the nearest point of a body behind no pillar](story-014-sides-and-bursts.md) | Integration | Complete | 3 | ADR-0010, ADR-0018 |
| 015 | [A shot lands on the world clock at its contact distance, passes creatures it may not harm, and is spent on a wall or at its range](story-015-shots-fly-and-meet-what-is-in-their-path.md) | Integration | Complete | 3 | ADR-0010, ADR-0004 |
| 016 | [A blow on a receiver immune to its kind lands, is reported immune with harm 0, and neither staggers nor pushes, open or not](story-016-an-immune-receiver-is-hit-for-nothing.md) | Integration | Complete | 3 | ADR-0018, ADR-0010 |
| 017 | [While the world is Stopped shots do not move, strikes are refused, and the time does not count toward `stagger_rest`](story-017-a-stopped-world-holds-shots-and-stagger-rest.md) | Integration | Complete | 3 | ADR-0004, ADR-0018 |
| 018 | [One scripted fight gives the same hits and harm at 30, 60 and 144 steps a second](story-018-the-same-fight-at-three-step-rates.md) | Integration | Complete | 3 | ADR-0004, ADR-0005, ADR-0010 |
| 019 | [A hero's harm goes through one "change health" call each, the health announcements come before "strike resolved", and a turned blow is told](story-019-harm-reaches-heroes-through-change-health.md) | Integration | Ready | 3 | ADR-0018, ADR-0006 |
| 020 | [Hits registers six stats for heroes and creatures, and the starting kit gives the first party its armour and footing](story-020-six-stats-and-the-starting-kit.md) | Integration | Ready | 3 | ADR-0018, ADR-0007 |
| 021 | [A direct strike harms the receivers it names, skips one that is Down, and on the party falls on the hero supplied](story-021-direct-strikes-name-their-receivers.md) | Integration | Complete | 3 | ADR-0010, ADR-0018 |
| 022 | [Over thousands of blows on one hero, each Standing hero takes an even share, from in front or behind, and none falls on the Down](story-022-blows-spread-across-standing-heroes.md) | Integration | Complete | 3 | ADR-0018, ADR-0005 |
| 023 | [A solid blow pushes the party once, away from the striker, and a blow of no harm still jolts and pushes](story-023-pushes-reach-the-party.md) | Integration | Complete | 3 | ADR-0010, ADR-0018, ADR-0006 |
| 024 | [When the party presses through a creature, a hero's strike hits it whichever way the party faces](story-024-pressing-through-a-creature-still-hits.md) | Integration | Complete | 3 | ADR-0010 |
| 025 | [A landing is charged by formula 7 in the landings step, ignoring armour and wards, and only once for the whole height](story-025-a-landing-is-charged-by-formula-7.md) | Integration | Complete | 3 | ADR-0004, ADR-0010, ADR-0018 |
| 026 | [A return to safe ground costs a share by formula 8 but never the last point, and a landing and a return within `fall_merge_time` are charged as one](story-026-a-return-is-charged-by-formula-8-and-merged.md) | Integration | Complete | 3 | ADR-0004, ADR-0018 |
| 027 | [A return is charged with the frame's landings after its shots, and "strike resolved" carries the right place and reason](story-027-where-falls-are-charged-and-what-is-told.md) | Integration | Complete | 3 | ADR-0004, ADR-0006, ADR-0010 |
| 028 | [A burst pushes a creature from its centre, and not at all inside `bearing_dead_zone`](story-028-a-burst-pushes-from-its-centre.md) | Integration | Complete | 3 | ADR-0010, ADR-0018 |
| 029 | [A frame's strikes resolve in issue order, a striker killed earlier in the frame still strikes, and a receiver killed earlier is touched for 0](story-029-strikes-in-one-frame-resolve-in-order.md) | Integration | Complete | 3 | ADR-0018, ADR-0004 |
| 030 | [A creature's fall is charged by formula 7 as a direct strike with the reason `fall`, never above `harm_cap`](story-030-a-creatures-fall-is-a-direct-strike.md) | Integration | Complete | 3 | ADR-0018, ADR-0010 |
| 031 | [A stagger that lands as a tell ends is still announced, and its `stagger_rest` still runs](story-031-a-wasted-stagger-still-rests.md) | Integration | Complete | 3 | ADR-0006, ADR-0018 |
| 032 | [A poison tick due in a frame is applied before that frame's shots, and a landing after every shot of the frame](story-032-a-poison-tick-comes-before-a-shot.md) | Integration | In Review | 3 | ADR-0004, ADR-0018 |
| 033 | [No shot survives a save and load, and leaving an area spends every shot with no whiff](story-033-nothing-saved-leaving-spends-shots.md) | Integration | In Review | 3 | ADR-0008, ADR-0005, ADR-0010 |
| 034 | [In the busiest frame Hits asks at most 512 sight rays and 64 shot path tests, and adds no node](story-034-one-busy-frame-is-bounded.md) | Integration | Complete | 3 | ADR-0013, ADR-0010 |
| 035 | [The busiest frame costs Hits at most 0.5 ms on the reference class (advisory)](story-035-hits-cost-advisory.md) | Integration | In Review | 3 (advisory) | ADR-0013 |
| 036 | [A tester sorts grey pictures of glancing, solid, telling, turned and immune blows without a mistake](story-036-five-qualities-of-blow-are-told-apart.md) | Visual/Feel | Blocked | 3 | ADR-0006 |
| 037 | [The busiest frame's per-hit and per-burst work is cut until Hits fits its row](story-037-the-busiest-frame-gets-cheaper.md) | Integration | Complete | 3 | ADR-0013, ADR-0010 |

### Notes from story writing (2026-12-13)

Written by the producer under the owner's standing instruction ("You have free reign", "You decide"): where `/create-stories` asks, the recommended option was taken and is recorded here.

- **QL-STORY-READY**: gate skipped: run by producer under the owner's standing instruction. Every story's QA Test Cases says so; run `/qa-plan hits` before the first `/story-readiness`.
- **Granularity**: `story_granularity` resolves to `fine` (one criterion a story). Followed as this repo's written epics do (Sound, Input): one behaviour a story, with one to three criteria where they share the same code and test; 36 stories for 61 criteria.
- **Phase 6 ask** ("May I write these stories"): taken as yes.
- **`production/epics/index.md`** was not updated: this run was limited to `production/epics/hits/`. Its Hits row should read `36 stories`.
- **AC-46** is placed here (story 036) although the GDD says Combat presentation should carry its own copy; when that epic's stories are written, it should point to story 036 rather than repeat the sort.
- **AC-44**'s save half cannot run until Save and load exists (Blocked on ADR-0003); story 033 is Ready on its own ADRs and says so in Dependencies.
- **AC-47a** stays ADVISORY (story 035): ADR-0013 names the reference class, but its per-system times are proposals until the benchmark runs.
- **Shared bases** that no epic has made yet (`BearerId`, `PushSink`): stories 002 and 016 make them if they are still missing, and say so in their completion notes.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/hits-damage-and-defence.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted

## Lead rulings on story writing (2026-12-13)

1. **Rule 19 and AC-27, AC-18, AC-20:** a strike whose high harm is 0 carries no harm (a shove); rule 19's floor of 1 applies to strikes that carry harm. AC-27 stands as written. A GDD one-liner for the owner adds "a strike that carries harm" to rule 19.
2. **AC-46** is built in story 036; the combat-presentation epic points to it instead of repeating it.
3. **AC-47a** stays advisory until the benchmark runs on the reference class (ADR-0013 names the class).
4. ADR-0018 Decision 5's "the GDD was silent" history note is stale since ruling R99; no decision changes.
5. Stories 001 to 006 build now. Story 007 onward waits for world-queries-and-navigation's `MoverRegistry`; that epic's stories are written next.
6. The QL-STORY-READY gate was skipped under the owner's standing instruction; each builder checks its story's readiness before starting.
