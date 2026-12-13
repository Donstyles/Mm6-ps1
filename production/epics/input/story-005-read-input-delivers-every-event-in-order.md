# Story 005: read_input delivers a press and a release in one frame, every wheel notch, and same-frame presses in arrival order

> **Epic**: Input and bindings
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Once a frame, first in `f2_input`, `read_input` drains the buffer under the live context and stamps each press, release and cancel with the interface clock and an order (Decision 3). A tap inside one frame must still be a press and a release; nothing is delayed (rule 16).

**GDD**: `design/gdd/input-and-bindings.md` (rule 16; AC-19, AC-34, AC-35)
**Requirement**: `TR-input-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: `InputSystem.read_input(clocks)` runs first in `f2_input`, never awaits, reads time only from `ClockView.interface_time()`, gives each `ActionEvent` (`kind`, `action`, `stamp`, `order`) and is the only emitter of `InputActions` signals; `ActionEvent`s are reused next frame (Decision 3).
**ADR Version**: ADR-0009 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Key echo events (`is_echo()`) are no press.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: `InputSystem.read_input` runs first in f2_input and is the only emitter of `InputActions` signals. (ADR-0009 D3)
- Required: readers copy the `ActionEvent` and read events, not `is_down`. (ADR-0009 Guidelines)

---

## Acceptance Criteria

*From ADR-0009 Validation 2 and Input AC-19, AC-34, AC-35:*

- [x] **GIVEN** the real `InputSystem` with `FakeInputHost`, defaults, Exploring, and a `ClockWriter` setting the interface clock, **WHEN** one batch holds a press and release of a bound key, then a batch holds five wheel notches down, then a batch holds a key echo, then batches hold `quick_spell` then `attack` presses (and the reverse), **THEN** the first frame gives PRESSED then RELEASED with one stamp, orders 0 and 1, and `is_down` false after; the wheel gives `hero_next` pressed and released five times in order; the echo gives no press; and same-frame presses come out in arrival order.

---

## Implementation Notes

- `src/input/input_actions.gd` (`@abstract`, signals and queries per Key Interfaces), `action_event.gd`, `input_system.gd` (`_init(defs, tuning, options, saved_rows, reader, host, logger)` as boot story 010 calls it), `input_host.gd` (`@abstract`), `engine_input_host.gd`; `FakeInputHost` in `tests/support/fakes/`.
- The press and release stamps are the frame's `interface_time()`; order distinguishes them (Guideline 7: readers use `order`, not `stamp`, within a frame).

---

## Out of Scope

- Story 009: contexts other than Exploring and rule 17.

---

## Files

- `src/input/input_actions.gd`, `action_event.gd`, `input_system.gd`, `bindings.gd`, `input_host.gd`, `engine_input_host.gd`
- `tests/support/fakes/fake_input_host.gd`
- `tests/unit/input/input_read_events_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_read_events_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/input/story-002-input-data-is-checked-at-load.md`, `production/epics/input/story-004-input-reader-buffers-every-event.md`
- Unlocks: `production/epics/input/story-006-saved-binding-rows-are-applied.md` and every later input story

## Implementation Notes (as built, 2026-12-13)

- Built: `InputActions` (`@abstract`), `ActionEvent`, `InputSystem` (button and held actions in Exploring from key, mouse, wheel and pad button events), `Bindings` (defaults, lookup, `bound`), `InputHost`, `EngineInputHost`, `FakeInputHost`, out records `LookValue`, `PointerState`, `RebindResult`, `CaptureState` (data only). Tests: `tests/unit/input/input_read_events_test.gd`, factory `tests/support/factories/input_defs.gd` (defaults of eleven actions, in memory).
- Stubs until their stories: `move`, `look`, `scroll`, `active_device`, `pointer`, `capture_state`, `any_meaningful_input`; the live context is fixed at exploring (story 009); `order` counts every event of the frame. `pad_can_vibrate` is unverified (no engine query). Tests were written with the code and not watched failing first.

