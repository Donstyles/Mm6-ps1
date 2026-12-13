# Story 021: A notice needs a safe choice and at most three, and the queue holds `notice_queue_max` in order

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 24: a notice has a safe choice and at most three choices; the kit queues notices up to `notice_queue_max` and shows them in the order raised; one more is refused and its asker told. The start-up data report notice and Settings' notice ride on this.

**GDD**: `design/gdd/interface-foundation.md` (rule 24; AC-33, AC-34)
**Requirement**: `TR-ui-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6: `Notices.post(request) -> NoticeTicket` is a command from a step or a drain; from a handler, F6 or F7, one fault; the kit queues (`notice_queue_max`) and asks `request(&"notice", kit_asker)` for the head. ADR-0004 Decision 9: two askers of Notice.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: `Notices.post` is called from a step or an answer only. (ADR-0011 D6)

---

## Acceptance Criteria

*From Interface foundation AC-33 and AC-34 (ADR-0011 Validation 5, the cap and `post` from a handler):*

- [x] **GIVEN** `Notices` with `RecordingModeRequests` and `notice_queue_max` 4, **WHEN** a notice is built with no safe choice or with four choices, **THEN** it is refused and reported; **WHEN** one notice is showing, four wait and another is posted, **THEN** it is refused and its ticket says so, and the five are shown in the order raised; **AND WHEN** `post` is called from a handler, **THEN** one fault is logged.

---

## Implementation Notes

- `notice_request.gd`, `notice_ticket.gd`, `notices.gd`.

---

## Out of Scope

- Story 022 to 024: answering, Game flow's notices, notices over a running world.

---

## Files

- `src/ui/kit/notice_request.gd`, `src/ui/kit/notice_ticket.gd`, `src/ui/kit/notices.gd`
- `tests/unit/ui/ui_notice_queue_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_notice_queue_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/ui/ui_notice_queue_test.gd` (8 tests) passing

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`
- Unlocks: `production/epics/interface-kit/story-022-notices-answered-and-focus-returns.md`

## Completion Notes (2026-12-13)

**Test first.** `tests/unit/ui/ui_notice_queue_test.gd` written before the code. Seen failing:

- First run: `SCRIPT ERROR: Parse Error: Too many arguments for "new()" call. Expected at most 3 but received 4.` and `Parse Error: Cannot find member "WHY_FROM_A_HANDLER" in base "NoticeTicket".` (the suite did not load).
- The queue, its cap and the checks were built by title story 006, so they were proved by mutation after the suite loaded:
  - cap `>` for `>=`: `line 127: the sixth is refused`, `line 128: its ticket says the queue was full expected &"queue_full", got &""`, `line 129: none waiting is lost expected 4, got 5`, `line 152: full, with none showing yet expected 4, got 5`; restored.
  - shown last first (`pop_back`): `line 142: the five are shown in the order raised, one at a time expected [notice_1 ... notice_5], got ...`; restored.
  - `CHOICES_MAX` 4: `line 93: refused`, `line 96: reported: one fault expected 1, got 0`; restored.
  - no handler check: `line 164: one fault expected 1, got 0`, `line 166: and says why expected &"from_a_handler", got &""`, `line 167: nothing queued expected 0, got 1`; restored.

**Built.**

1. `Notices` (`src/ui/kit/notices.gd`): `_init(queue_max, parts, logger, modes: ModeRequests)`. `post` first checks `modes.is_announcing()`: from a handler it logs one fault, queues nothing and drops the ticket `from_a_handler`. The rest as title story 006 built it: refused (one fault, `refused`) with no words, no choice, more than three or a safe choice not offered; `queue_full` (no fault, the ticket tells) when `notice_queue_max` already wait behind the one showing; shown one at a time in the order raised.
2. `NoticeTicket.WHY_FROM_A_HANDLER` (`from_a_handler`).
3. `Kit.setup` hands its `modes` to `Notices` (one line in `src/ui/kit/kit.gd`; no App change).
4. `notice_queue_max` comes from `KitKnobs` (`assets/data/ui/ui_knobs.json`, 4, held to 2 to 8 by `KitLookSchema`); no knob added, schema docs not regenerated.

**Tests.** 8 in this file; tests/unit 1088 passed; tests/integration 304 passed; selfcheck passed; spine_check exit 0. No screenshot: nothing drawn changed.

**Deviations.**

1. ADR-0011 D6 says a `post` from a handler, **F6 or F7** is one fault. Only the handler case is detected: it reads `ModeRequests.is_announcing()`, which ADR-0004/0006 call "tests and debug asserts only"; here it guards a fault, as a debug assert would. It also only sees Game flow's bursts, not another owner's (Input's, Sound's). F6 and F7 are not detected: no phase is readable from the kit (the `Deferrer` keeps its phase private). Lead ruling needed: to detect them, `Deferrer` (src/core/frame/) would need a read-only `phase() -> StringName`, and App would hand the kit a view of it, an App wiring change for the lead.
2. A refused `post` from a handler is dropped (as Deferrer and Game flow refuse their commands), not queued with a fault.

**Not built (story 022 and on).** The Notice mode: `request(&"notice", kit_asker)` for the head and `leave` on the answer. It needs `kit_asker` in `Kit.setup` (an App wiring change) and `Kit._apply_records` to stop treating every recorded change as a close from outside, which story 022 owns.

**Open, for a lead.** A full queue is told by the ticket only, with no fault (AC-34 says "its asker told"; AC-33 says "reported"). ADR-0006 D5 says a refused command is a fault: should `queue_full` log one too?

### Lead rulings (2026-12-13, after the build)

3. Posts in F6 and F7: owed to kit story 022. Detecting them needs a read-only `Deferrer.phase()` view and App wiring by the lead.
4. Full queue: ADR-0006 D5 holds. A post refused because the queue is full logs exactly one fault, as well as the ticket's reason.
5. Asking for the Notice mode (`request(&"notice", kit_asker)`, `leave`) and the `Kit._apply_records` change: owed to kit story 022.

## Completion Notes (2026-12-13, after the lead rulings)

**Test first (ruling 4).** New asserts in `tests/unit/ui/ui_notice_queue_test.gd`, seen failing before the code: `line 131: the refusal is reported: one fault expected 1, got 0`, `line 147: no fault but the refusal's expected 1, got 0`, `line 155: the one refused is one fault expected 1, got 0`, `line 160: a post taken is no fault expected 1, got 0`.

**Built.** `Notices.post`: a post refused for a full queue logs one fault (naming `notice_queue_max` and the words key) and drops its ticket `queue_full`. The doc comment says so.

**Owed to kit story 022.** (a) The F6 and F7 check: needs a read-only `Deferrer.phase()` (src/core/frame/) and App handing the kit a view of it (App wiring, the lead's). (b) The Notice mode: `request(&"notice", kit_asker)` for the head and `leave` on the answer, with `kit_asker` in `Kit.setup` (App wiring), and `Kit._apply_records` no longer closing a kit notice on every recorded change.

**Tests.** 8 in this file; tests/unit 1103 passed; tests/integration 305 passed; selfcheck passed; spine_check exit 0.

