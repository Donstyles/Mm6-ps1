# Story 017: The player walks, turns, looks, climbs the stair and drops off the walkway of the baked gate court in first person, the picture drawn by the render bridge from Movement's view, level and steady

> **Epic**: Party movement and the party view
> **Status**: Ready (starts when stories 014, 015, 016 and period-rendering story 007 are Complete)
> **Layer**: Core (`src/gameplay/movement/`), shown through Foundation (`src/render/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

The epic's aim in one run: the real game, booted, the gate court loaded behind Loading, the party placed at its arrival, keyboard and mouse driving `move` and `look`, and the render bridge writing the one camera from the keeper's shown pose in `f6_present`. ADR-0010 Guideline 8 says the first story on a real place waits for Validation 20 (P1 to P4 and P9 on a baked place: 0 blocked pieces on walkable paths); world-queries story 033 owns that validation, and this story runs it on the gate court first.

**GDD**: `design/gdd/party-movement-and-camera.md`, rules 9, 11, 19, 24; Game Feel; AC-21 (Visual parts).
**Requirement**: `TR-movement-014` (one camera, drawn from 0.1 m), `TR-movement-001` (on a baked place), `TR-movement-005`, `TR-movement-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0017 (Decisions 2, 6: the render bridge writes the camera from the shown pose); ADR-0010 (Guideline 8, Validation 20); ADR-0008 (loading a baked place, arrival); ADR-0001 (the baked gate court)
**ADR Decision Summary**: Movement owns the view's values; the render bridge alone makes and writes the one `Camera3D`, last in `present`, `KEEP_HEIGHT`, near 0.1; the party arrives at the manifest's arrival point through `place_at`.
**ADR Version**: ADR-0017 2026-12-13; ADR-0010 2026-12-13; ADR-0008 2026-12-13; ADR-0001 2026-12-12, accepted 2026-12-14
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Compatibility renderer (period-rendering story 001); run as `.claude/docs/run-and-observe.md` says for Godot: launched and observed, frames retained. Depth precision at `view_near` 0.1 needs a real graphics card (Known Gaps): note the card the frames were taken on; llvmpipe frames are accepted for layout, not for depth fighting.

**Control Manifest Rules (Core, The party view; Combat presentation and the camera)**:
- Required: the one `Camera3D` is written once a frame, through `_write_camera` in the render bridge. (ADR-0017 D6)
- Forbidden: `Camera3D` attributes, `h_offset`/`v_offset`, or a Tween on the camera. (ADR-0017 Alternatives)

---

## Acceptance Criteria

- [ ] **GIVEN** the game launched windowed at 1280 by 720 with the gate court loaded and the party at its arrival, **WHEN** a mark is placed 30 deg above the view line at the picture's middle, **THEN** it sits on the picture's top edge at the starting `view_fov` 60; a frame is retained. (AC-21, picture part)
- [ ] **GIVEN** the party walking the court, climbing the stair, turning on the stair, and dropping off the walkway's edge, **THEN** frames taken while walking, mid-stair, at the landing's dip, and while riding the gate's part (if it moves) show the horizon level in every one, and no wall or floor is cut by the near plane when hugging a wall at 45 deg; frames retained. (AC-21, horizon; TR-movement-014's 0.1 m)
- [ ] **GIVEN** the same run, **THEN** the stair is climbed with no jolt the observer can see (step smoothing), the walkway drop shows one dip, and no blocked piece is logged on any walkable path (Validation 20 on the gate court); the run's log is kept beside the frames.
- [ ] **GIVEN** the frames and log, **THEN** the game designer (feel) and the art director (picture) sign off in the evidence file, or name what fails.

---

## Out of Scope

- The playtest questions of Game Feel (whether 5.0 m/s and the factors are right). The return fade picture (EPIC.md producer decision 9).

---

## Files

- No new game code expected; fixes found go to the story that owns them.
- `production/qa/evidence/party-movement-story-017-gate-court-walk/` (frames, log, sign-off)

---

## QA Test Cases

Manual check (QA lens applied by the producer, 2026-12-14; QL-STORY-READY: ADEQUATE):
- Setup: `godot --path . --windowed --resolution 1280x720`, start, gate court, arrival.
- Verify: the four criteria above in order; each frame named for its criterion.
- Pass condition: every frame retained, horizon level in each (roll 0 by inspection against the court's verticals), no near-plane cut, no blocked piece in the log, both sign-offs present.

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained frames and log in `production/qa/evidence/party-movement-story-017-gate-court-walk/`, with the game designer's and art director's sign-off.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-014-same-at-any-step-rate-and-bounded-work.md`, `story-015-app-builds-movement-and-hands-the-view.md`, `story-016-the-worlds-measure-checked-on-a-built-place.md`
- Other epics: `production/epics/period-rendering/story-007-the-one-camera-written-last.md`; `production/epics/place-pipeline/story-017-gate-court-baked-and-walked.md`; world-structure-and-loading (loading a baked place; arrival); world-queries-and-navigation story 033 (Validation 20, owed).
- Unlocks: Milestone 2's walk.
