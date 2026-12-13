# Story 011: App builds `InstanceSlots` at Boot stage 9 from the render knobs

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`, `src/app/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14

## Context

ADR-0005 Decision 9's stage 9 lists `instance_slots (ADR-0002)` after the world queries. This story adds that one line to `BootStages.stage_9`, so Figures, the parts' owner and Combat presentation can be handed it at stage 10. It follows world-queries story 007, which adds `stage_9` with its first line.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0005: State and dependency injection; ADR-0002: The rendering path; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0005 Decision 9, stage 9: `instance_slots (ADR-0002)`, in a `Services` field App fills once (a stage builds a field only if it is null). ADR-0002 Key Interfaces: `InstanceSlots`, a `RefCounted` built by App at stage 9 and handed to Figures, the parts' owner and Combat presentation. ADR-0007: `RenderKnobs` read at stage 2.
**ADR Version**: ADR-0005 2026-12-12; ADR-0002 2026-12-12; ADR-0007 2026-12-12
**ADR status check**: Accepted, all. The hand-over to Figures at stage 10 (d) rests on ADR-0014 and is not built here. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (module rating)
**Engine Notes**: none.

**Control Manifest Rules (Foundation, Composition root)**:
- Required: App builds every service in Boot stages into one `Services` record; a stage builds a field only if it is null. (ADR-0005 D9)
- Cross-cutting: nothing is found by lookup; everything is handed by App. (ADR-0005 D1)

---

## Acceptance Criteria

*From ADR-0005 Decision 9 (stage 9) and ADR-0002 Key Interfaces:*

- [x] **GIVEN** Boot run through stage 9 on the shipped data, **WHEN** stage 9 returns, **THEN** `services.instance_slots` is an `InstanceSlots` built from `RenderKnobs.instance_uniform_max` and its shares; **AND GIVEN** the render knobs record is missing, **THEN** stage 9 logs one fault and builds none.

---

## Implementation Notes

- Add `RenderSchema.new()` to `BootStages.shipped_schemas()` here if story 003 did not (lead ruling (b): data-and-text checks the file through that list).
- If world-queries story 007 has not added `stage_9`, this story adds it with this line only and says so; whichever lands second keeps the order ADR-0005 writes.
- Add the field to `Services` and, if the boot epic's staged list (`BootStages.NOT_YET_BUILT`) names it, remove it from there (the list only shrinks).

---

## Out of Scope

- Handing it to Figures, the parts' owner and Combat presentation at stage 10 (their stories). `WorldDisplay` at stage 9 (boot epic, story 006 builds it).

---

## Files

- `src/app/boot_stages.gd`, `src/app/services.gd`
- `tests/integration/app/app_builds_instance_slots_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_builds_instance_slots_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (4 tests)

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-003-render-knobs-checked-at-load.md`, `story-010-instance-slots-count-takers.md`
- Other epics: `production/epics/world-queries-and-navigation/story-007-app-builds-the-mover-registry-at-stage-9.md` (adds `stage_9`).
- Unlocks: stage 10 (d)'s hand-over to Figures and Combat presentation (boot epic, when written).

## Completion Notes (2026-12-14, Complete, built by the lead)

- `BootStages.stage_9` now builds two fields in ADR-0005's order, each only if it is null and independently of the other: the registry (unchanged, moved into `_build_mover_registry`), then `_build_instance_slots` (`InstanceSlots.new(knobs.instance_uniform_max, knobs.instance_slot_shares, services.logger)`). A missing render knobs record is one fault ("stage 9: the render knobs record is missing") and builds no slots; the registry is still built.
- `Services.instance_slots: InstanceSlots` added. `NOT_YET_BUILT` never named it, so nothing was removed there. `RenderSchema` was already in `shipped_schemas()` (story 003).
- `InstanceSlots.total()` added, a read of `instance_uniform_max`, so the test can see the total it was built on (the shipped shares sum to 136, under the total of 200, so takes alone cannot show it).
- Test first: `tests/integration/app/app_builds_instance_slots_test.gd` (4 tests) was seen failing with `SCRIPT ERROR: Invalid access to property or key 'instance_slots' on a base object of type 'RefCounted (Services)'`.
- Deliberate break: removing the null check on `services.instance_slots` failed `test_stage_9_keeps_prefilled_instance_slots`; restored.
- `tests/integration/app`: 90 passed; `tests/unit/render`: 45 passed.
