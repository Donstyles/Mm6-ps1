# Story 009: A limit read from another knob is applied after that knob is held, across knobs files

> **Epic**: Data catalogue and text
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/data`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

TR-flow-017 asks that `think_interval >= max_world_step` is checked when data is read. Creature behaviour's schema will write it as `number(&"think_interval", 0.1, 0.5, &"s").lo_from_knob(&"flow_knobs", &"max_world_step").on_bad(Bad.CLAMP)` (ADR-0007 GDD Requirements table). This story builds the means: a knob limit taken from another knob, the tighter of a literal and a knob limit holding, and knob order so the knob read is checked first, across files.

**GDD**: `docs/architecture/architecture.md` (§ 8.2); the requirement is Game flow's
**Requirement**: `TR-flow-017`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: Case d: a literal and a knob limit, the tighter holds; case e: a knob another field's limit reads is checked and clamped first, across all knobs files, then file order, every knobs file before any table; a cycle is a schema fault (Decision 5).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: a knob limit names the knob; defaults are stated rules or other knobs. (ADR-0007 D5, Guidelines)

---

## Acceptance Criteria

*From ADR-0007 Validation 10 d and e, with TR-flow-017's pair as the test case:*

- [x] **GIVEN** test schemas `flow` (knob `max_world_step`, 0.0 to 0.25) and `behaviour` (`think_interval`, 0.1 to 0.5, `lo_from_knob(&"flow_knobs", &"max_world_step")`, `CLAMP`), the behaviour file listed first, **WHEN** `load_all` runs with `max_world_step` 0.2 and `think_interval` 0.15, **THEN** `think_interval` is held to 0.2 with one `CLAMPED` entry; and with `max_world_step` 0.9 (held first to 0.25) `think_interval` 0.2 is held to 0.25, showing the knob was held before it was read; and a same-file pair (`haze_blend_side` 6.0 under `haze_blend` 4.0, `haze_blend` 9.0 held to 8.0) gives the same order.

---

## Implementation Notes

- `FieldSpec.lo_from_knob(file_id, knob)`, `hi_from_knob(file_id, knob)`; build a dependency order of knobs before checking any (Decision 6 step 2).
- The real `think_interval` line is in Creature behaviour's schema (Milestone 3, its epic); `flow_knobs.max_world_step` is Game flow's (frame-loop-and-modes epic). This story proves the means with test schemas only.

---

## Out of Scope

- The real behaviour and flow schemas: their epics.
- Story 011: the cycle check.

---

## Files

- `src/core/data/data_catalog.gd` (knob order), `field_spec.gd`
- `tests/unit/data/data_knob_limits_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/data/data_knob_limits_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-008-bad-values-get-their-outcome.md`
- Unlocks: `production/epics/data-and-text/story-011-every-schema-builds-clean.md`

---

## Implementation Notes (as built, 2026-12-13)

- Knob order: a graph over `file|knob` of lo, hi and default knobs, visited depth first in declaration order across all knobs files; a cycle is not looped (the schemas test reports it). The real `think_interval` and `max_world_step` lines belong to their own epics.
