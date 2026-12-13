# Story 003: The title's "new game" and "load" entries are Unavailable with a reason, and keep their place and focus

> **Epic**: Title screen
> **Status**: Ready
> **Layer**: Presentation (`src/ui/screens/title/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The epic's scope: an entry with nothing behind it yet (starting a game before Milestone 2's place exists, loading before Save and load) is shown Unavailable, which Interface foundation's rule 8 allows: unavailable keeps its place and focus, and its reason shows on the reason line. Quit is the one usable entry (story 005).

**GDD**: `design/gdd/interface-foundation.md` (rule 8, rule 41's refusal cue); `design/gdd/game-flow.md` (Title to Loading "when the player starts or loads a game")
**Requirement**: `TR-title-003`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0011 Decision 3: `set_unavailable(reason_key)` keeps place and focus (rule 8), the reason shown on the reason line; Decision 9: words from `Text` keys, checked by `Text.check_keys` at Boot. ADR-0007 Decision 9: every shown word lives in `assets/text/<lang>/<group>.json`.
**ADR Version**: ADR-0011 2026-12-13; ADR-0007 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0011 HIGH (see story 002).

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: words come through Text. (ADR-0011 D9)
- Required: the kit's cues are asked of Sound from the kit step only. (ADR-0012 D5)

---

## Acceptance Criteria

*From Interface foundation rule 8 (its AC-10's shape) applied to the title:*

- [ ] **GIVEN** the title shown with entries "new game", "load" and "quit" in that order, the first two Unavailable, and a `RecordingSoundRequests`, **WHEN** `navigate` down fires from the first entry, **THEN** focus rests on "load" and then on "quit"; **WHEN** focus is on "new game" or "load", **THEN** the reason line shows that entry's reason from its `title.*` text key, and `confirm` asks for the refusal cue once, asks Game flow for nothing and changes no mode; and every word on the screen comes from a key in `assets/text/en/title.json` that passed `Text.check_keys` at Boot.

---

## Implementation Notes

- Keys (group `title`): `title.name` (the game's working title), `title.new_game`, `title.load`, `title.quit`, `title.new_game.unavailable` ("Comes with the first place", or the writer's words), `title.load.unavailable`. Each entry carries a `note` for the writer, as `sys.json` does.
- Starting a game asks `request_loading` when Milestone 2's first place exists; that is a later story of this epic, written with system 35's GDD.

---

## Out of Scope

- Story 004: how the entries look. Story 005: Quit's act.

---

## Files

- `src/ui/screens/title/title_screen.tscn`, `src/ui/screens/title/title_screen.gd`
- `assets/text/en/title.json`
- `tests/integration/title/title_entries_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/title/title_entries_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/title-screen/story-002-title-screen-built-once-and-bound-to-title.md`; `production/epics/interface-kit/story-011-unavailable-keeps-place-focus-and-reason.md`
- Unlocks: `production/epics/title-screen/story-004-title-look-follows-the-art-bible.md`
