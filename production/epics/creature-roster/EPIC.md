# Epic: Creature roster and threat reading

> **Layer**: Feature
> **GDD**: design/gdd/creature-roster-and-threat-reading.md
> **Architecture Module**: `src/gameplay/roster/` (`CreatureMaker`, the creatures' `HarmReceivers`, `RosterView`, `step_read`)
> **Milestone**: 3 (The fight)
> **Status**: Ready (parts Blocked: ADR-0001, ADR-0014)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories creature-roster`

## Overview

The roster says what each kind of creature is and makes sure the player can tell how dangerous it is before the first blow: its body, health, stats, the weight of each blow, what blows carry and what it is immune to. It keeps each creature's health, says when it is hurt and when it dies, and owns Pillar 2's rule that a monster too strong for now must read as too strong before it is fought (GDD Overview).

ADR-0018 Decisions 4 and 11 to 13: `CreatureMaker.make_creature`, the creatures' `HarmReceivers`, `RosterView` queries, the `step_read` step last in `w4_bodies`, the rule-23 announcements. Kinds are ADR-0007 data rows with rank rules checked when the data is read. The read uses one world ray per candidate in order (ADR-0010) from the eye pose (ADR-0017).

Risks: Knowledge risk HIGH. TR-roster-016 has no Accepted record at all (only ADR-0001); the read's look waits on ADR-0014.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0018: The play modules' contracts | The five play modules see each other only through narrow bases written whole; `HarmReceivers` for heroes and creatures; rules as pure static functions over records, one state store per module, the module class as glue | HIGH |
| ADR-0007: Data, configuration and text | Every knob is JSON under `assets/data/<slug>/`, read once at Boot by `DataCatalog` against schemas in code; typed sealed records; words from our own text tables behind `Text` | LOW |
| ADR-0005: State and dependency injection | No autoloads or lookup; App builds every service in Boot stages into one `Services` record; narrow `@abstract` bases; capabilities are handed out; named chance streams; `teardown()` after the last frame | HIGH |
| ADR-0006: Event architecture | Typed past-tense signals on the narrowest base, no bus; only App connects, in one wiring order; a handler records or defers to the one `Deferrer`, drained after each phase | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0010: Collision, bodies and navigation | The engine holds only static bodies; party and creature cylinders live in the `MoverRegistry`; every world question goes through `WorldQuery`; one `CylinderWalker`; one nav map per size class, 3 x 3 cells, first-in first-out `PathQueue` | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-roster-001 | A kind is a data row; a creature is one of a kind; the first four kinds; bad rows refused or clamped | ADR-0007 ✅ |
| TR-roster-002 | A creature's stats in H&P's catalogue as a creature bearer; `max_health` added by the roster | ADR-0005 ✅ |
| TR-roster-003 | Taking harm; three hurt states | ADR-0006 ✅ |
| TR-roster-004 | No number is the player's; the read never says one | ADR-0006 ✅ |
| TR-roster-005 | Dying in the frame health reaches 0; behaviour and Conditions act on it | ADR-0006 ✅ |
| TR-roster-006 | Immunities; rank 5 immune to the `mind` family and Blinded | ADR-0007 ✅ |
| TR-roster-007 | Rank rules checked when the data is read | ADR-0007 ✅ |
| TR-roster-008 | Failed checks reported by name with figure and limit, still loaded; no report in a build made to ship | ADR-0007 ✅ |
| TR-roster-009 | Villains off the ladder: not checked, no standing | ADR-0007 ✅ |
| TR-roster-010 | Standing worked against the party now, again whenever a figure changes, never rolled | ADR-0005, ADR-0006 ✅ |
| TR-roster-011 | The read: candidates within `read_range`, one world ray each in order, the view line or `read_cone`; `read_time`, `read_linger` on the world clock | ADR-0004, ADR-0006, ADR-0010, ADR-0013, ADR-0018 ✅ |
| TR-roster-012 | The body says it first (size by rank, the striking part, hurt states shown); seen before it sees (senses checked against `read_range`) | ADR-0007 ✅; part rests on ADR-0014 (Proposed): Blocked |
| TR-roster-013 | Seven announcements in order; queries for kinds, creatures, and the living in placement order (Conditions rule 24) | ADR-0006 ✅ |
| TR-roster-014 | Nothing saved; a loaded place's creatures alive and whole | ADR-0005 ✅ |
| TR-roster-015 | A place holds at most the proposed creature limit, all may wake; a place with more refused at bake | ADR-0013 ✅; part rests on ADR-0001 (Proposed): Blocked |
| TR-roster-016 | Placement checks: a barring kind only where the clear way is its width to under its width plus `bar_way_slack`; a rank 4 or 5 kind seen clearly from `read_range` on every approach | ❌ No ADR (ADR-0001 Proposed) |

**Requirements covered by Accepted ADRs**: 15 / 16 (2 of them with a part resting on a Proposed record, listed under Blocked parts)

### Untraced Requirements

- TR-roster-016: its only decision is ADR-0001, still Proposed. Its story is Blocked on that record.

⚠️ 1 requirements in Creature roster and threat reading have no Accepted ADR. Their stories will be written with no governing ADR, or Blocked on a Proposed one. Run `/architecture-decision` first if they need a decision, or go on and accept the gap. (Decision for this run: the gap is accepted; each is Blocked on its named record, which the roadmap's Milestone 1 exit requires accepted.)

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- Placement checks and the place creature limit: **Blocked until ADR-0001 is accepted**; TR-roster-015 and TR-roster-016.
- What the body shows (TR-roster-012): **Blocked until ADR-0014 is accepted**.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/creature-roster-and-threat-reading.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
