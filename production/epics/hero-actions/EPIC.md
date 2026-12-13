# Epic: Hero actions

> **Layer**: Feature
> **GDD**: design/gdd/hero-actions.md
> **Architecture Module**: `src/gameplay/hero_actions/` (`act_hands` step; `HeroHandsView`, `HeroPicks`, `HeroUses`, `cover_source()`)
> **Milestone**: 3 (The fight)
> **Status**: Ready
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories hero-actions`

## Overview

Hero actions is the rule for the party's four hands. The party walks as one body but fights as four people; each hero is ready or inside one act, from the press that begins it to the moment the hero is ready again. Two buttons command all four: exactly one ready hero is up, `attack` and `quick_spell` begin that hero's acts, and the next ready hero is then up (GDD Overview). This is Pillar 4, judged go or no-go at Milestone 3.

ADR-0018 Decision 10 writes its edges: `HeroHandsView`, `HeroPicks`, `HeroUses`, `cover_source()`, the rule-28 announcements. It reads Input's actions, `PartyStats`, Conditions' marks and the eye pose, and strikes through Hits' `StrikeSink`. Every clock is the world clock; a clock keeps what is left over so an act takes the same world time at any frame rate (TR-actions-020). Rules are pure static functions pinned by unit tests.

Risks: Knowledge risk HIGH. The feel of timing four hands is not testable headless; it is the owner's judgement at Milestone 3.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0018: The play modules' contracts | The five play modules see each other only through narrow bases written whole; `HarmReceivers` for heroes and creatures; rules as pure static functions over records, one state store per module, the module class as glue | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0006: Event architecture | Typed past-tense signals on the narrowest base, no bus; only App connects, in one wiring order; a handler records or defers to the one `Deferrer`, drained after each phase | HIGH |
| ADR-0007: Data, configuration and text | Every knob is JSON under `assets/data/<slug>/`, read once at Boot by `DataCatalog` against schemas in code; typed sealed records; words from our own text tables behind `Text` | LOW |
| ADR-0009: Input | Our own action layer over raw events: one `_input` buffers, `read_input` first in `f2_input` stamps on the interface clock; contexts from Game flow; bindings are data | HIGH |
| ADR-0010: Collision, bodies and navigation | The engine holds only static bodies; party and creature cylinders live in the `MoverRegistry`; every world question goes through `WorldQuery`; one `CylinderWalker`; one nav map per size class, 3 x 3 cells, first-in first-out `PathQueue` | HIGH |
| ADR-0005: State and dependency injection | No autoloads or lookup; App builds every service in Boot stages into one `Services` record; narrow `@abstract` bases; capabilities are handed out; named chance streams; `teardown()` after the last frame | HIGH |
| ADR-0011: The interface layer | One `CanvasLayer` at native resolution; the kit scales its own units; every piece a `KitPiece` taking no engine input; one focus; screens bound to one mode; `describe()` for tests and the screen reader | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-actions-001 | Four hands, five states each, as a state machine per hand | ADR-0018 ✅ |
| TR-actions-002 | Ready, and who is up; changes for five causes, next in slot order | ADR-0018 ✅ |
| TR-actions-003 | Two act slots per hero; act definitions are data rows (`id` a letter first, at most 32 characters); a row Hits would refuse or carrying an unknown kind is refused, its slot left empty; at most 512 rows | ADR-0007 ✅ |
| TR-actions-004 | An early press is kept `press_memory` (0.15 s) on the world clock as it stands in the frame of receipt; Input's interface-clock stamp is not used | ADR-0004, ADR-0009 ✅ |
| TR-actions-005 | Stepping and picking heroes; one press, one act | ADR-0011, ADR-0018 ✅ |
| TR-actions-006 | Wind-up fixed length and release timed on the world clock; `haste` shortens recovery only | ADR-0004 ✅ |
| TR-actions-007 | Aim read at the release from the view: one ray against the world and bodies | ADR-0010 ✅ |
| TR-actions-008 | Hold and recovery timed on the world clock | ADR-0004 ✅ |
| TR-actions-009 | A whiff decided by Hits' answer to a reach or burst; what a hit carries is laid from the answer's hits, a shot's when it arrives | ADR-0006, ADR-0010 ✅ |
| TR-actions-010 | A slowing act puts one `act_feet` modifier (formula 4) on `party_walk_speed` from press to release or break; `loose` and `hamstring` 0.75; percentages add | ADR-0005, ADR-0018 ✅ |
| TR-actions-011 | Broken acts, barred (`no_acts`), Down and raised, acted on when announced | ADR-0006 ✅ |
| TR-actions-012 | Cover: a held act's effect read by Hits' rule 14 | ADR-0018 ✅ |
| TR-actions-013 | Uses from a menu while the world is stopped; draughts in the combat room | ADR-0018 ✅ |
| TR-actions-014 | World stopped: every hand's clock stops; the press memory emptied | ADR-0004 ✅ |
| TR-actions-015 | Its stat `haste` registered in the catalogue | ADR-0007 ✅ |
| TR-actions-016 | Announcements in fixed order (began, released, broken; hand changed; ready; up changed) | ADR-0006 ✅ |
| TR-actions-017 | Frame order: clocks, releases due in slot order, holds end, recoveries end, presses in delivery order; first in the world phase | ADR-0004 ✅ |
| TR-actions-018 | Nothing saved; hands rebuilt in the building step | ADR-0005 ✅ |
| TR-actions-019 | At most 0.1 ms a frame (proposal) | ADR-0013 ✅ |
| TR-actions-020 | A clock keeps what is left over; an act takes the same world time at any frame rate, to within one frame at the release | ADR-0004 ✅ |

**Requirements covered by Accepted ADRs**: 20 / 20

### Untraced Requirements

None.

## Blocked Parts

None. The manifest marks nothing in this module Blocked.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/hero-actions.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
