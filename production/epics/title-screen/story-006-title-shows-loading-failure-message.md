# Story 006: The title shows Loading's failure message when a failed launch lands on it

> **Epic**: Title screen
> **Status**: Ready
> **Layer**: Presentation (`src/ui/screens/title/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

GDD rule 18: when a launch task fails, Game flow puts Title on top "with the failing task's message". Frame-loop story 029 builds Game flow's half: Title on top in the next frame, with `TopState.message_key` set to the failing task's Text key, or the fallback `sys.flow.load_failed` when the task gave none (ADR-0004 Amendment 2026-12-13, B). This story is the title's half: the player reads that message.

**Ruling** (technical director, 2026-12-13): Title's owner reads `top().message_key` when its screen opens. App hands Title's owner `ModeRequests` at Boot stage 10 (f) (ADR-0005 Amendment 2026-12-13); the owner needs it anyway to ask for Loading later.

**Placement** (lead, 2026-12-13; system 35 has no GDD): the message is shown as an interface-kit notice over the title sheet, in the kit's notice look. One press answers it, then focus returns to the title's first available entry. An empty `message_key` shows nothing.

**GDD**: `design/gdd/game-flow.md` (rule 18); `design/gdd/interface-foundation.md` (notices)
**Requirement**: `TR-title-003` (entries keep place and focus), epic scope. No new TR id.

**ADR Governing Implementation**: ADR-0004 (Amendment 2026-12-13, B); ADR-0005 (Amendment 2026-12-13); ADR-0011
**ADR Version**: ADR-0004 2026-12-12, amended 2026-12-13; ADR-0005 2026-12-12, amended 2026-12-13; ADR-0011 2026-12-13
**ADR status check**: all Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW

**Control Manifest Rules**:
- Required: a capability is an object App hands you; never pass it on, store it elsewhere or make one. (ADR-0005 D4)
- Required: `message_key` is set only on the change a Loading failure causes and is empty on every other `TopState`. (ADR-0004 amendment 2026-12-13)

---

## Acceptance Criteria

- [ ] When Title comes on top with a non-empty `message_key`, the title shows one kit notice whose text is that key's text, in the frame the title screen opens.
- [ ] A missing key shows the Text system's missing-key fallback, never a blank notice.
- [ ] One press of the notice's answer closes it and puts focus on the title's first available entry.
- [ ] When Title comes on top with an empty `message_key` (a normal start), no notice is shown.
- [ ] A second time Title comes on top from a normal path, the old message is not shown again.

---

## Implementation Notes

- Read `top().message_key` once, when the title screen opens; do not keep it.
- Use the kit's notice queue (interface-kit stories 021 and 022); do not build a second notice.

---

## Out of Scope

- Game flow setting `message_key`: frame-loop stories 029 and 030.
- The look of notices: interface-kit stories.

---

## Files

- `src/ui/screens/title/title_owner.gd`, `src/ui/screens/title/title_screen.gd`
- `src/app/boot_stages.gd` (stage 10 (f): `ModeRequests` to Title's owner)
- `tests/integration/title/title_failure_message_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/title/title_failure_message_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/title-screen/story-002-title-screen-built-once-and-bound-to-title.md`; `production/epics/frame-loop-and-modes/story-029-failed-task-title-or-try-again.md`; `production/epics/interface-kit/story-021-notices-are-checked-and-queued.md`; `production/epics/interface-kit/story-022-notices-answered-and-focus-returns.md`
- Unlocks: None
