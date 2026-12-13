# Story 032: A Game flow notice displaces a kit notice, a kit notice waits behind one, and a notice over Loading takes Menu input

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete (Game flow half; kit half pending)
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Notice has two askers at the same priority (95): Game flow and the interface kit. The priority rule cannot order them, so ADR-0004 gives its own rule: Game flow's notice wins; the kit keeps its notice at the head of its queue and asks again when the top is free. A notice over Loading also gives Loading's blocked input a context that can answer.

**GDD**: `design/gdd/game-flow.md` (rule 11 notes on Notice; AC-33)
**Requirement**: `TR-flow-019`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0011: The interface layer
**ADR Decision Summary**: ADR-0004 Decision 9 "Two askers of Notice": a Game flow notice asked while a kit notice is on top or pending displaces it in one change, announced "replaced on top", the kit told `displaced`; a kit notice asked while a Game flow notice is on top or pending is refused in its `RequestAnswer`, never told as an event; `top()` carries `notice_kind` and `choices` only when Game flow owns the Notice on top. ADR-0011 Decision 6: the kit owns the queue and the screen, and no notice takes an answer in its first shown frame.
**ADR Version**: ADR-0004 2026-12-12; ADR-0011 2026-12-13
**ADR status check**: both Accepted. ADR-0011's ADR-0002 dependency covers the world picture only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: `ModeAsker` tokens compared with `is_same`. (ADR-0004 D9)
- Required: a kit notice is left by the kit with `leave(&"notice", kit_asker)`, never through `ModeChoices`. (ADR-0004 D9)

---

## Acceptance Criteria

*From ADR-0004 Validations 5b, 5c, 5d and GDD AC-33:*

- [ ] **GIVEN** a test kit asker, **WHEN** a kit Notice is on top, **THEN** `top()` has `notice_kind` `&""` and no choices; **WHEN** Game flow's stall notice is asked over it, **THEN** next frame one Notice is on the stack, `top()` has `stall` and its two choices, the change was announced "replaced on top", and the kit asker was told `displaced` once; **WHEN** a kit notice is asked while Game flow's is on top, **THEN** it is refused in its answer, no `asker_told` is emitted and the stack is unchanged; **AND GIVEN** Loading, **WHEN** a Notice is entered, **THEN** the context announced is Menu and the level Stopped, and when it is left the context announced is Blocked.

---

## Implementation Notes

*Derived from ADR-0004 Decision 9:*

- "No notice takes an answer in its first shown frame" is the kit's to enforce on input (ADR-0011); Game flow's `choose` on a notice applies at the next F0 anyway.

---

## Out of Scope

- The kit's queue and Notice screen: `production/epics/interface-kit/EPIC.md`.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_notice_askers_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_notice_askers_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/flow/flow_notice_askers_test.gd` passes under `bash tests/run.sh` (Game flow half).

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-031-mode-choices-table.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-036-controller-lost-pauses-with-reasons.md`

## Completion Notes

Kit half pending: the kit's queue and Notice screen (interface-kit stories 021 to 023) do not exist. What the kit half needs: (a) ask a notice with the kit's `ModeAsker` and read the `RequestAnswer`: a refusal ("already on the stack" or "same priority, asked later") while Game flow's notice is up or pending means keep it at the head of the queue and ask again when the top is free; (b) on `asker_told(kit_asker, &"notice", &"displaced")` keep the shown notice at the head and ask again later; (c) leave with `leave(&"notice", kit_asker)`, never `ModeChoices`; (d) no answer taken in the notice's first shown frame (ADR-0011 D6); (e) draw `top().notice_kind` and `top().choices` when non-empty.
Seen-failing (before code): `FAIL ...flow_notice_askers_test.gd::test_the_stall_notice_displaces_a_kit_notice_in_one_replaced_change  line 50: expected true` (and `line 52: expected Array[StringName]([&"keep_waiting", &"give_up"]), got Array[StringName]([])`). The other three tests passed at once (story 030 built the displacement and the refusals); their behaviour is covered by the same file and the ADR rows they restate. Fix: `_check_stall` skipped the stall notice for any notice on the stack; now only for Game flow's own (`_owns_notice_on_top`), so it displaces a kit notice. Note GDD edge case "a stall check asks for a second Notice while one is open: refused" now holds only for Game flow's own notice; ADR-0004 Decision 9 is the later word (a lead may want the GDD line updated).
