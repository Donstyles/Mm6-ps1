# Story 024: The busy frame inside named worst frame (h): the analyst's three GDScript steps taken, behaviour unchanged, and the harness's `BUDGET_MS` naming (h), not row 3

> **Epic**: Heroes and party
> **Status**: Ready
> **Layer**: Core (`src/party/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (written by the producer 2026-12-14 from the technical director's rulings)

## Context

Follow-up to story 023, funded by ADR-0013 amendment 2026-12-14 (b), row 3. AC-27's frame (one modifier changed on each of 36 bearers in one frame) measured 1.557 ms mean on the agents' cloud container after the performance pass (`production/qa/evidence/party-busy-frame.md`, "Performance pass"); 2.209 ms before it and 5.986 ms before story 023. The analyst puts GDScript's floor for that frame on this machine at about 0.7 to 0.9 ms, so no GDScript change reaches row 3's 0.5 ms.

The technical director ruled:
- Row 3 stays **0.5 ms as a mean over a scene** (Decision 4). A typical frame changes a handful of bearers, not 36.
- AC-27's frame is **named worst frame (h)**: all 36 bearers changed in one frame, allowed up to 4 times row 3, **2.0 ms at the class**. Container 1.557 ms is 2.34 ms at x 1.5, over (h) by about 0.34 ms.
- The analyst's three remaining GDScript steps are worked out at about 1.3 ms container, 1.95 ms at x 1.5, inside (h). This story takes them: (1) one pass for the flat and percent totals in `_work_out_steps`; (2) the `held_index` that `check_change` found handed to `make_change`; (3) an integer bearer key in `ModifierBook` in place of the format string.
- Native code is not funded now. A GDExtension modifier store is reopened, as a new record, only if the benchmark on the class (ADR-0013 Decision 9) shows (h) over 2.0 ms after this story, or row 3's mean over 0.5 ms in S2.
- The GDD owner is told (Decision 3): AC-27's time half compares the frame with (h)'s 2.0 ms; the harness's `BUDGET_MS` names (h), not row 3.

**GDD**: `design/gdd/heroes-and-party.md`, rules 12, 15, 16; AC-27.
**Requirement**: `TR-party-016`, `TR-party-011` (recompute once)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0013: Performance budgets and the reference machine (Decision 4 row 3; Decision 7 `FrameTimer`; Decision 8, named worst frames; amendment 2026-12-14 (b)); ADR-0018: The play modules' contracts (Key Interfaces stay the contract)
**ADR Decision Summary**: Row 3 is 0.5 ms as a scene mean; AC-27's 36-bearer frame is named worst frame (h), up to 2.0 ms at the class; times stay proposed and advise, counts block; `FrameTimer` is the one machine clock.
**ADR Version**: ADR-0013 amended 2026-12-14 (b); ADR-0018 2026-12-13, amended 2026-12-14
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Plain GDScript over the existing records; no new engine API. The harness and `FrameTimer` are built (`tests/harness/party_busy_frame.gd`, `src/core/frame/frame_timer.gd`).

**Control Manifest Rules (Global, Performance Budgets)**:
- Guardrail: Heroes and party: 0.5 ms. (ADR-0013 D4 row 3)
- Required: `FrameTimer` is the one machine clock. (ADR-0013 D7)
- Required: counts block now; times are proposals until the benchmark runs. (ADR-0013 D3)

---

## Acceptance Criteria

- [ ] **GIVEN** `_work_out_steps` (`src/party/heroes_and_party.gd`), **WHEN** a final is worked out, **THEN** the flat and percent totals of formula 1 are taken in one pass over the bearer's counted entries, and every existing party test of formula 1 and the combining rule passes unchanged (stories 002, 007).
- [ ] **GIVEN** `PartyRules.check_change` finding the held entry's index, **WHEN** `make_change` applies the same change, **THEN** it uses that index and does not call `held_index` again for it; a unit test shows the index handed over is the one `held_index` would have found, for an ADD that replaces, an ADD that is new, a REMOVE and a REMOVE_ALL_OF_SOURCE.
- [ ] **GIVEN** `ModifierBook`, **WHEN** a bearer is looked up, **THEN** it is keyed by an integer made from the bearer's kind and number, not the format string of `key_of`; `key_of` stays public (or its callers in tests are moved to the new key in this story, the builder records which), and `check_list`'s scratch keys follow it.
- [ ] **GIVEN** the busy frame of story 023 (`PartyBusyFrame`), **WHEN** run after the three steps, **THEN** AC-27's counts still hold and block: exactly 36 finals worked out, at most 36 `stat_changed`, 36 `ModifierEntry` made, `OBJECT_COUNT` unchanged, the recompute's source search finds no Array.
- [ ] **GIVEN** `tests/integration/party/party_busy_frame_test.gd`, **THEN** its `BUDGET_MS` is 2.0, citing ADR-0013 amendment 2026-12-14 (b), named worst frame (h), not row 3; the PERF line prints the mean, the mean x 1.5 (the container-to-class factor the amendment uses) and the verdict against (h) as ADVISORY; nothing about time is asserted.
- [ ] **GIVEN** five runs of the harness on the container, **THEN** the means are recorded in `production/qa/evidence/party-busy-frame.md` under a new section for this story with the machine named, against the analyst's worked figure (about 1.3 ms container, 1.95 ms at x 1.5) and (h)'s 2.0 ms. ADVISORY: a figure over (h) is recorded and goes to the technical director (it is one of the two conditions that reopen the native store), never failed here.

---

## Implementation Notes

- The three steps are the analyst's list in `production/qa/evidence/party-busy-frame.md` ("Is 0.5 ms reachable in GDScript on this machine? No.", item 2), each about 2 to 4 percent. Take them one at a time and record the mean after each in the evidence file, so the next reader knows which step bought what.
- The integer key: the analyst flagged "needs care: `key_of` is public and keys `check_list`'s scratch in tests". Search the tests for `key_of(` before changing it. Creature bearers already key `_creature_ids` by number (performance pass change 6).
- Behaviour is unchanged: no rule, formula, announcement or order moves. Run `bash tests/run.sh party` after each step, not only at the end.
- Builders run no git command that changes the tree (story 023 ruling 4).

**Note for the GDD owner (game-designer), from ADR-0013 amendment 2026-12-14 (b), Decision 3**: AC-27's time half reads "at most 0.5 ms (3% of a 16.6 ms frame), measured by the engine's profiler". The technical director ruled that AC-27's frame is named worst frame (h): its time half compares the frame with (h)'s **2.0 ms at the class**, measured with `FrameTimer` (ADR-0013 Decision 7, not the engine's profiler), and stays advisory until the benchmark on the class runs. Row 3's 0.5 ms stays the scene mean. The GDD's AC-27 is owed that revision; this story does not edit the GDD.

---

## Out of Scope

- A GDExtension modifier store (not funded; reopened only on the two conditions above, as a new record).
- The reference machine and its benchmark (measuring-and-budgets epic).
- Revising the GDD's AC-27 (the game-designer's; see the note above).

---

## Files

- `src/party/heroes_and_party.gd` (`_work_out_steps`)
- `src/party/party_rules.gd` (`check_change`, `make_change`, `check_list`)
- `src/party/modifier_book.gd` (the bearer key)
- `tests/unit/party/party_apply_test.gd`, `tests/unit/party/` tests of the book and rules as touched
- `tests/integration/party/party_busy_frame_test.gd` (`BUDGET_MS`, the PERF line)
- `production/qa/evidence/party-busy-frame.md` (a new section)

---

## QA Test Cases

QL-STORY-READY: GAPS accepted (QA lens applied by the producer, 2026-12-14): the time half rests on the unbenchmarked class and is recorded, not judged. The counts and the unchanged behaviour are deterministic and block. Edge cases to cover: the handed index for an entry not held (a new ADD, a REMOVE of nothing), a creature bearer and a hero bearer with the same number under the integer key, a bearer dropped and re-added.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/party/party_busy_frame_test.gd` passing (counts) with `BUDGET_MS` naming (h); the party unit suites passing; the five-run figure recorded in `production/qa/evidence/party-busy-frame.md`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-023-bounded-work-and-the-half-millisecond.md` (Done)
- Unlocks: None (the native-store question, only if (h) is still over on the class)
