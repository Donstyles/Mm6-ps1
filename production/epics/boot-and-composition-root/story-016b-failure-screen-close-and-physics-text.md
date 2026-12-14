# Story 016b: The window's close button quits from the start-up failure screen, and a physics difference has its own words

> **Epic**: Boot and the composition root
> **Status**: Ready
> **Layer**: Foundation (`src/app/`, `assets/data/text/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Last Updated**: 2026-12-14 (written by the lead from story 016's rulings)

## Context

Story 016 built Try again and Quit on the start-up failure screen. Two gaps remain: the window's close button does nothing there (`auto_accept_quit` is off from stage 1 and no FrameLoop acts on the request), and a physics behaviour difference (story 017) shows the data-damaged body text.

## Acceptance Criteria

- [ ] **GIVEN** Boot stopped on the start-up failure screen, **WHEN** the window receives a close request, **THEN** App does what Quit does (reverse teardown in the tree, quit in the same frame, exit 0, no fault, no leak), proved in a child process like story 016's Quit test.
- [ ] **GIVEN** Boot stopped by the physics behaviour check, **THEN** the screen shows `sys.boot.failed.physics_body` (a new text row, written plainly: the engine's physics does not behave as the game needs, and an update or reinstall may help) above the check's line; a data stop still shows `sys.boot.failed.body`.
- [ ] **GIVEN** `ui_cancel` on the failure screen, **THEN** nothing happens (story 016 ruling 2), tested.

## Dependencies

- Depends on: stories 016 and 017 (Complete).
