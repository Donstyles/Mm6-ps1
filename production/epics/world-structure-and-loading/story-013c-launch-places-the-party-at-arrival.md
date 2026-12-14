# Story 013c: The launch Loading places the party at the place's arrival point, so the first Exploring frame shows the place

> **Epic**: World structure and area loading
> **Status**: Ready
> **Layer**: Core (`src/world/`, `src/app/` lines by this story's builder)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Period-rendering story 007 made the bridge's own camera, but App never places the party, so the keeper's eye sits at the world origin (0, 1.6, 0) and the first Exploring frame of `gate_court` is flat haze (story 007 shot 02). With the party stood at `gate_court/arrival/road` through Movement's `start_at`, the real camera draws the court (story 007 shot 03). Movement's `place_at` needs a real `WorldQuery` to find ground: world-queries story 014 builds it.

**ADR Governing Implementation**: ADR-0005 (Boot and launch tasks), ADR-0010 (movement, `place_at`), ADR-0001 (arrival placements), ADR-0017 (the view).
**Engine**: Godot 4.7.2 | **Risk**: LOW

## Acceptance Criteria

- [ ] **GIVEN** the launch Loading of `gate_court` (story 013), **WHEN** the load task and warm-up are done, **THEN** a launch step places the party at the place's arrival placement named by the world knobs (default the first arrival in the manifest, `gate_court/arrival/road`) through Movement's `place_at`, before the first Exploring frame.
- [ ] **GIVEN** that frame, **THEN** the party view keeper's eye is at the arrival point plus eye height (within 0.01 m), facing the placement's facing, and the party stands on ground (`place_at` found ground through the real `PhysicsWorldQuery`).
- [ ] **GIVEN** an arrival name the manifest does not hold, **THEN** Boot is a `STOP` naming it, as an unknown `launch_place` is.
- [ ] **GIVEN** the game run windowed at 1280 by 720 to its first Exploring frame with no shot option, **THEN** the retained frame shows `gate_court` from the arrival point (the gatehouse and its arch ahead), and `world_structure_shot.gd`'s `--stand-at-arrival` option is removed.

## Implementation Notes

- Read story 013's and period-rendering story 007's Builder notes and Lead rulings, and party-movement story 011 (`place_at`).
- Where the arrival name lives (`world_knobs.json` beside `launch_place`, or the place's manifest default) is the builder's call; record it.

## Test Evidence

**Story Type**: Integration
**Required evidence**: a whole-game test for criteria 1 to 3; the retained frame in `production/qa/evidence/world-structure-story-013c-arrival/`.

## Dependencies

- Depends on: `story-013-app-builds-world-structure-and-loads-gate-court.md`; world-queries `story-014-app-hands-the-physics-world-query.md`; period-rendering `story-007-the-one-camera-written-last.md`
- Unlocks: period-rendering story 029's stills; the first walkable game
