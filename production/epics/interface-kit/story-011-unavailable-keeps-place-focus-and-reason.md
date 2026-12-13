# Story 011: An Unavailable row keeps its place and focus, shows its reason, and `confirm` on it asks only for the refusal cue

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 8: an Unavailable piece keeps its place and focus; while it has focus the reason line shows why; `confirm` on it asks for the refusal cue and nothing else. The title's "new game" and "load" rest on this.

**GDD**: `design/gdd/interface-foundation.md` (rule 8; reason line; AC-10)
**Requirement**: `TR-ui-005`, `TR-ui-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0012: Sound
**ADR Decision Summary**: ADR-0011 Decision 3: `set_unavailable(reason_key)` keeps place and focus, `reason_key` shown on the reason line; Decision 6 step 6: cues through `SoundRequests` from the kit's step. ADR-0012 Decision 5: `play` is called from `Kit.step_interface`; tests use `RecordingSoundRequests`.
**ADR Version**: ADR-0011 2026-12-13; ADR-0012 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011; Core, ADR-0012)**:
- Required: `SoundRequests.play` is called only from the kit step and from F6 steps before Sound's. (ADR-0012 D5)
- Required: words come through Text. (ADR-0011 D9)

---

## Acceptance Criteria

*From Interface foundation AC-10:*

- [ ] **GIVEN** a test sheet with a list of three rows whose second is Unavailable, focus on the first, and a `RecordingSoundRequests`, **WHEN** `navigate` down fires twice, **THEN** focus rests on the second row and then the third; **AND WHEN** focus is on the second row, **THEN** the reason line shows that row's reason words, and `confirm` asks for the refusal cue once and nothing else happens (no act, no mode request).

---

## Implementation Notes

- `src/ui/kit/kit_reason_line.gd`; `RecordingSoundRequests` in `tests/support/fakes/` comes from the sound epic's story 005 (or this story adds it if first).

---

## Out of Scope

- Story 015: every cue of rule 41. Story 014: the reason line showing a clipped entry in full.

---

## Files

- `src/ui/kit/kit_reason_line.gd`, `src/ui/kit/kit_piece.gd`
- `tests/integration/ui/ui_unavailable_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_unavailable_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`; `production/epics/sound/story-005-asking-for-a-sound-by-name.md` (the `SoundRequests` base and its recording fake)
- Unlocks: `production/epics/title-screen/story-003-title-entries-unavailable-with-reasons.md`
