# Story 038: The warm-up compiles the cards' own-values shaders, so no card compiles a shader in play

> **Epic**: Period rendering
> **Status**: Ready
> **Layer**: Core (`src/render/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (set by /dev-story)

## Context

Story 025 built `WarmUpTask` and its list of shaders. Story 024 added the cards' own-values shaders (`spatial_fx_card_add_own`, `spatial_fx_card_mix_own`) used past `instance_uniform_max`. They are not on the warm-up list, so the first card past the cap could compile its shader during play, breaking ADR-0002 Validation 7. Found by the technical director on 2026-12-14 (ADR-0002 amendment, one air).

## Acceptance Criteria

- [ ] **GIVEN** the warm-up list, **THEN** it names every `.gdshader` under `src/render/shaders/` that a material can use in play, the own-values card shaders and `spatial_env_far` among them. A test lists the folder and fails, naming the file, on any shader missing from the list that is not on a named skip list.
- [ ] **GIVEN** the warm-up run, then one more card than `instance_uniform_max` spawned in the next frame, **THEN** no shader compiles in that frame, as the engine's compile count reads.

## Files

- `src/render/warm_up_source.gd` (or wherever story 025 keeps the list), `tests/integration/render/`

## Test Evidence

**Status**: [ ] Not yet created

## Dependencies

- Stories 024 and 025 (Complete).
