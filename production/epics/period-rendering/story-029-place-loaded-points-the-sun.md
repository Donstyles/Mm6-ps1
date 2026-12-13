# Story 029: On `place_loaded` the bridge records the name only, and that frame's `present` points the sun, sets its shadow, `shadow_keep`, the haze figures and the clear colour from the place's manifest

> **Epic**: Period rendering and the render bridge
> **Status**: Ready (ADR-0001 accepted 2026-12-14)
> **Layer**: Foundation (`src/render/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The place owns the light (art bible). The sun's direction, the shadow tone and the haze figures come from the place's baked manifest, never typed into a scene, so the mover's shadow and the baked shade cannot disagree (ADR-0002 Decisions 4, 7 and 9). The bridge hears `place_loaded` as a recording listener and writes everything in its own `present` of that frame. BLOCKED: ADR-0001 is Proposed: `PlaceManifest` (the sun's direction, `shadow_keep`, `HazeFigures`) is its record's; accept it with `/architecture-decision accept ADR-0001` once decided.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in. Art bible, "The place owns the light".
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path; ADR-0008: Scene management and area loading; ADR-0006: Event architecture; ADR-0017: The party view; ADR-0001: How places are made (Proposed)
**ADR Decision Summary**: ADR-0002 Key Interfaces: `_on_place_loaded(place_name)` records the name only (presentation records, ADR-0006), connected by App at Boot stage 11 (wiring 19); in its own F6 `present` of that frame the bridge points the sun, sets its shadow from `shadow_look`, and sets `shadow_keep` and the haze figures (`haze_reach`, `haze_curve`, `haze_most`, `haze_tone_span`, `haze_near_rgb`, `haze_far_rgb` from ADR-0001's `HazeFigures`) from the manifest through `PlaceRenderView.manifest()`. Decision 4: exactly one sun a place, its direction from the manifest, shadow on everywhere. Guidelines: the camera's clear colour is the place's far haze colour; `shadow_keep` never typed in. ADR-0008: `manifest()` is non-null from the load's `DONE`, before `place_loaded`. ADR-0017 Risks: the bridge calls `make_current()` on `place_loaded`, so no black picture follows Loading (Validation 17 there).
**ADR Version**: ADR-0002 2026-12-12; ADR-0008 2026-12-13; ADR-0006 2026-12-12; ADR-0017 2026-12-13; ADR-0001 2026-12-12 (Proposed)
**ADR status check**: BLOCKED: ADR-0001 is Proposed: accept it with `/architecture-decision accept ADR-0001` once decided. ADR-0002, ADR-0008, ADR-0006 and ADR-0017 are Accepted.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: as story 016 for the shadow's settings.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: every place has exactly one `DirectionalLight3D`, shadow on, its direction from the place's manifest. (ADR-0002 D4)
- Required: `RenderBridge` records `place_loaded` only, and in its `f6_present` step points the sun, sets lights and masks, the clocks' globals, and last the camera. (ADR-0002 Key Interfaces)
- Forbidden: never type `shadow_keep` into a scene or knob. (ADR-0002 Guidelines)
- Blocked: the manifest's sun and haze figures and `shadow_keep`, until ADR-0001 is accepted.

---

## Acceptance Criteria

*From ADR-0002 Key Interfaces (`_on_place_loaded`, `present`) and ADR-0017 Validation 17's no-black-frame line:*

- [ ] **GIVEN** a `FakePlaceRenderView` whose manifest names a sun direction, a `shadow_keep` and haze figures, **WHEN** `place_loaded` is heard and that frame's `present` runs, **THEN** the handler changed nothing but its record, and after `present` the place's one sun points the manifest's way with look `shadow_look`, the seven globals hold the manifest's values, the camera clears to the far haze colour, the bridge's camera is current, and the same values stand in the next frame without being written again.
- [ ] **GIVEN** a place whose manifest is null when `present` runs, or with no `Sun` or two, **WHEN** `present` runs, **THEN** it logs one fault and leaves the last values; **AND** Title, a load, a place change and back draw the party's camera after each Loading, with no black frame (by eye, a retained still after each).

---

## Implementation Notes

- The sun belongs to the `Place` node (one `Sun` each, ADR-0002 Key Interfaces); the bridge finds it through the held place's view, never by a lookup in the tree. If ADR-0001 or ADR-0008 does not give it through `PlaceRenderView`, that is a question for the technical director before this story is made Ready.
- Apply the shadow look through story 016's function.

---

## Out of Scope

- Story 030: light masks by room (Blocked). Wiring 19 itself (events-and-wiring epic, its `NOT_YET_WIRED` list).

---

## Files

- `src/render/render_bridge.gd`
- `tests/integration/render/render_place_loaded_test.gd`
- `production/qa/evidence/period-rendering-story-029-place-loaded/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/render/render_place_loaded_test.gd`, must exist and pass under `bash tests/run.sh`; the no-black-frame stills in `production/qa/evidence/period-rendering-story-029-place-loaded/` (player-observable).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0001 accepted; `production/epics/period-rendering/story-007-the-one-camera-written-last.md`, `story-016-the-suns-shadow-look.md`
- Other epics: `PlaceRenderView` and `FakePlaceRenderView` (world-structure-and-loading); wiring 19 (`production/epics/events-and-wiring/EPIC.md`).
- Unlocks: the walk's picture in a real place (Milestone 2).

## Lead carry-over (2026-12-14)

- Story 021, ruling 1: once a manifest is loaded, `RenderBridge` writes the `sun_toward` global from the manifest's `sun_direction`. The handed sun's basis is used only for a place with no manifest.
