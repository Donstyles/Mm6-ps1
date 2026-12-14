# Epic: Creature behaviour

> **Layer**: Feature
> **GDD**: design/gdd/creature-behaviour.md
> **Architecture Module**: `src/gameplay/creatures/` (`step_creatures`, the push and walk in `w4_bodies`, `creature_task()`, `PushSink`, `CreaturesView`)
> **Milestone**: 3 (The fight)
> **Status**: Ready (parts Blocked: ADR-0001, ADR-0014)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: 11 stories written (101 to 111, ADR-0020's creature activity, added 2026-12-14); the core is not yet created: run `/create-stories creature-behaviour`

## Overview

Creature behaviour runs every creature as a thing that can be learned: its body and facing, what it notices, how it moves, which acts it chooses and when, and when it gives up. It is the other half of Hero actions: it makes what there is to time a hero's act against (GDD Overview). This is the first pass, everything one room needs.

ADR-0018 Decision 12 makes it the maker and remover of creatures, through the roster's `CreatureMaker`. ADR-0010 gives each creature a cylinder in the `MoverRegistry`, moved by the shared `CylinderWalker`, with paths from the `PathQueue` per body size, one request a think. It uses no chance: ties fall by nearness, then placement number. Thinks are spread over frames on the world clock; a tell ending this frame releases even if broken earlier in the frame (ADR-0004 order).

Risks: Knowledge risk HIGH. What Figures shows of a creature waits on ADR-0014, and the owner turned down the first creature; behaviour is built and tested headless regardless.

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
| ADR-0020: Layered places, visibility and activity | Three tiers (24 Active, 24 Still, the rest Dormant, up to 256 placed); a creature is a candidate by sense distance and by route or sight; `ActivityRules` (pure) and `CreatureActivity` first in `w2_creatures`; waking by a gate, a drop, harm and a cry; across a floor only by route | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-behaviour-001 | One cylinder per creature, solid to world and creatures, never walks into the party; a creature bearer in H&P added and removed with the body | ADR-0005, ADR-0010 ✅ |
| TR-behaviour-002 | World clock; a think every `think_interval`, spread over frames; timing every frame, timing before thinking; `max_world_step` at or under `think_interval`, a lower value held | ADR-0004, ADR-0007, ADR-0010 ✅ |
| TR-behaviour-003 | No chance; ties by nearness to the party, then placement number | ADR-0005, ADR-0010 ✅ |
| TR-behaviour-004 | Senses: sight (one world ray a think, eye to view point), hearing, nearness, harm, the cry; notice meter | ADR-0010 ✅ |
| TR-behaviour-005 | Six minds as a state machine per creature | ADR-0004, ADR-0006 ✅ |
| TR-behaviour-006 | `move_speed` a creature stat (0.5 to 12 m/s), changed only by modifiers | ADR-0005 ✅ |
| TR-behaviour-007 | Keep band; slots round the party; making room | ADR-0010 ✅ |
| TR-behaviour-008 | Paths per body size, at most one request a think; a queued request or a loading place is a wait, not "no path"; far goals walked in legs; a leg that gains nothing is no path | ADR-0010, ADR-0013 ✅; part rests on ADR-0001 (Proposed): Blocked |
| TR-behaviour-009 | Barring creatures keep `bar_gap` from the party, are not pushed, do not chase | ADR-0010 ✅ |
| TR-behaviour-010 | One hand; act rows; choosing; turn book (`tells_at_once`, `release_gap`); tell, lock, lunge, release, recovery, open | ADR-0004, ADR-0007, ADR-0010 ✅ |
| TR-behaviour-011 | A tell ending this frame releases even if broken or killed earlier in the frame | ADR-0004 ✅ |
| TR-behaviour-012 | Broken tells; staggers; the flinch laid over the act, its size the blow's quality | ADR-0006 ✅; part rests on ADR-0014 (Proposed): Blocked |
| TR-behaviour-013 | Pushes from Hits slide the creature, `push_share`, fading over `creature_push_time`; walls stop, edges do not | ADR-0010 ✅ |
| TR-behaviour-014 | Every move tested for ground in pieces of `ground_probe_step`; falls as the party's; a creature fallen out of the area's bottom, or at rest on deep water, dies | ADR-0008, ADR-0010, ADR-0013 ✅; part rests on ADR-0001 (Proposed): Blocked |
| TR-behaviour-015 | The five marks read at each think, mark gained and lost heard in their frame | ADR-0006 ✅ |
| TR-behaviour-016 | Ten announcements in table order; a release: strike and Hits' reply first, then the creature's own | ADR-0006 ✅ |
| TR-behaviour-017 | Nothing saved; a loaded place's creatures at home and fresh; leaving an area stops their thinking | ADR-0005, ADR-0008 ✅ |
| TR-behaviour-018 | Profiles as data rows; a bad act row refused, a bad profile field clamped | ADR-0007 ✅ |
| TR-behaviour-019 | Where a shot is aimed (lead), fixed at the lock | ADR-0010 ✅ |
| TR-behaviour-020 | How many creatures may be awake in a place (closed by reference: a proposed limit, a place with more refused at bake) | ADR-0010, ADR-0013 ✅; part rests on ADR-0001 (Proposed): Blocked |
| TR-behaviour-021 | A moving part pushes a creature as it pushes the party; a creature that cannot be pushed blocks the part and the owner puts it back | ADR-0004, ADR-0010 ✅ |
| TR-behaviour-022 | Creature behaviour's view gives presentation, per creature, the act's clip and elapsed time, walking, and the flinch's size and elapsed time | ADR-0018 ✅; part rests on ADR-0014 (Proposed): Blocked |

**Requirements covered by Accepted ADRs**: 22 / 22 (5 of them with a part resting on a Proposed record, listed under Blocked parts)

### Untraced Requirements

None.

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- Creature view fields for Figures (`CreaturesView.look_of`): **Blocked until ADR-0014 is accepted** (ADR-0018 D11); TR-behaviour-022 and the flinch half of TR-behaviour-012.
- Real-place parts (placement checks, bake data): **Blocked until ADR-0001 is accepted** (ADR-0010); the bake halves of TR-behaviour-008, -014 and -020. ADR-0001 was accepted 2026-12-14, and ADR-0020 (Accepted 2026-12-14) answers TR-behaviour-020: stories 101 to 106.

## Stories

Stories 101 to 106 carry ADR-0020's creature work ("What the epics must build", Creatures). They are numbered from 101 so that `/create-stories creature-behaviour` can number the core from 001 without a clash; in build order they come after the core stories they name (the think ring, the minds, the senses, the harm handler, the cry). Story 105 waits on the game-designer's amendment of GDD rules 6, 7, 11 and formula 1 before `/story-readiness`.

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 101 | [`ActivityRules` decides, over plain arrays, which creatures are quiet, which are candidates, how they rank and which tier each takes, the same on every run](story-101-activity-rules.md) | Logic | Complete | 3 | ADR-0020 (D5, D6, D11), ADR-0018 |
| 102 | [`CreatureActivity` runs first in `w2_creatures`, recomputes on its interval and when the party changes piece, and holds every creature in exactly one tier of the ring, the path queue and the registry](story-102-creature-activity-step-and-tiers.md) | Logic | Complete | 3 | ADR-0020 (D5, D6), ADR-0010 |
| 103 | [A door, gate or lift that opens a route wakes the creatures behind it before their first think, and a party dropping into a pit wakes the pit as its feet pass in](story-103-waking-by-gate-and-drop.md) | Logic | Complete | 3 | ADR-0020 (D7) |
| 104 | [Harm makes a Still creature Hunting in the frame of the harm, a cry wakes every creature it reaches whatever its tier, and a wake past the ceiling waits its turn](story-104-waking-by-harm-and-cry.md) | Logic | Complete | 3 | ADR-0020 (D7), ADR-0006 |
| 105 | [Across a floor, footsteps never reach a creature, a loud event and a cry reach it only by an open route within range of path, and an archer with reach ranks with route candidates](story-105-across-a-floor-by-route.md) | Logic | Complete | 3 | ADR-0020 (D6, D7) |
| 106 | [On a two-floor place with 200 placements, thinks, registry bodies, path requests and the roster's read stay within the Active and Still caps](story-106-work-counts-on-a-two-floor-place.md) | Integration | Done | 3 | ADR-0020 (D5, D6, D8) |
| 107 | [The activity recompute is a sliced job over its working set: at most `activity_settle_max` pieces a frame, a wake served with no search, re-measured on the real store](story-107-the-activity-recompute-as-a-sliced-job.md) | Logic | Done | 3 | ADR-0020 (D6, D7, D8; amendment 2026-12-14 (b)), ADR-0013 (amendment 2026-12-14 (b)) |
| 108 | [A wake into a full Still tier keeps Still at 24: the demotion goes through step 4, else the woken creature takes a slot up to the 32 ceiling](story-108-a-wake-into-a-full-still-tier.md) | Logic | Done | 3 | ADR-0020 (D6, D7; amendment 2026-12-14 (b)) |
| 109 | [Still over its cap with nobody ranked out: a rule proposed with a failing test and ruled by the lead](story-109-still-over-its-cap-with-nobody-ranked-out.md) | Logic | Done | 3 | ADR-0020 (D6; amendment 2026-12-14 (b)) |
| 110 | [The cut frame inside four tenths: each piece's creatures listed in the slice that settles it and a cheaper rank, so a job's last frame only ranks and cuts](story-110-the-cut-frame-inside-four-tenths.md) | Logic | Done | 3 | ADR-0020 (D6, D8; amendment 2026-12-14 (b)), ADR-0013 (amendment 2026-12-14 (b)) |
| 111 | [The activity PERF line judges the cut as interval frame (1)](story-111-the-perf-line-judges-the-cut-as-interval-frame-1.md) | Logic | Ready | 3 | ADR-0013 (amendment 2026-12-14 (d)) |

Cross-epic: place pipeline stories 068 (pieces), 069 (route graph, `RouteGates` base and fake) and 073 (`creatures_placed_max`); place pipeline story 075 reuses `ActivityRules`. Not carried here: Conditions stepping only marked creatures (an ask of the Conditions epic), Figures hiding a Dormant creature's figure (ADR-0014's ask), the real `RouteGates` adapter (system 14).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/creature-behaviour.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
