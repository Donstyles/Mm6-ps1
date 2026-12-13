# Story 031: A panel leaves the held world untouched at `held_world_dim` 0, and darkens it only for its first frame otherwise

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; pieces drawn in Presentation)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 2 (needs a held world on screen)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 10: the held world behind a panel is the sign that the world is held; at `held_world_dim` 0 it is neither dimmed nor tinted. The dim, when set, is one rect drawn by the kit over OverWorld, under Screens. The world picture through `WorldDisplay` was unblocked 2026-12-13 (ADR-0002 Accepted) but is not built yet; this story judges only the kit's rect over whatever the 3D view draws.

**GDD**: `design/gdd/interface-foundation.md` (rule 10; AC-13); `design/ux/interaction-patterns.md` (Panel)
**Requirement**: `TR-ui-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 3: a panel's dim of the held world (`held_world_dim`) is allowed; the kit draws it as one rect over OverWorld, under Screens.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted; `WorldDisplay` (ADR-0002, Accepted 2026-12-13) is not built or required here. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: Pixel comparison of two captures of the same held frame.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: screenshots kept in `production/qa/evidence/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-13:*

- [ ] **GIVEN** a held world and `held_world_dim` 0, **WHEN** a panel opens, **THEN** every screen pixel outside the panel equals the frame before; **GIVEN** `held_world_dim` 0.25, **THEN** those pixels are darker on the panel's first frame and unchanged one second later; the captures and a lead's sign-off note are retained in `production/qa/evidence/interface-kit-story-031-held-world/`.

---

## Implementation Notes

- Run in the combat room under the pause panel when it exists.

---

## Out of Scope

- The world picture itself: unblocked 2026-12-13 (ADR-0002 Accepted); left to its own story.

---

## Files

- `src/ui/kit/kit.gd` (the dim rect)
- `production/qa/evidence/interface-kit-story-031-held-world/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained captures and sign-off in `production/qa/evidence/interface-kit-story-031-held-world/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-030-one-hand-on-the-upper-panel.md`
- Unlocks: None
