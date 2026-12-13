# Story 017: Each module's schema.md is written from its Schema, and a test fails when one differs

> **Epic**: Data catalogue and text
> **Status**: Ready
> **Layer**: Foundation (Platform `core/data`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Where each number's meaning lives (ADR-0007 Decision 13): `tools/data/write_schema_docs.gd` writes `src/<module>/schema.md` from each `Schema`, and an integration test fails if a committed `schema.md` differs from what the tool would write, so the docs cannot drift from the code.

**GDD**: `docs/architecture/architecture.md` (§ 8.1)
**Requirement**: `TR-data-014`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0007 Decision 13 and Validation 14's `schema.md` clause.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: A tool writes `src/<module>/schema.md` from each `Schema` (files, required, version, every field's kind, range, unit, meaning, owner, registry name, bad-value outcome); a test fails on a difference (Decision 13).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: The tool runs headless as a script (`godot --headless -s tools/data/write_schema_docs.gd`).

**Control Manifest Rules (Foundation)**:
- Required: `tools/data/write_schema_docs.gd` writes `src/<module>/schema.md`. (ADR-0007 D13)

---

## Acceptance Criteria

*From ADR-0007 Decision 13 and Validation 14:*

- [ ] **GIVEN** every `Schema` under `src/`, **WHEN** the tool runs, **THEN** it writes `src/<module>/schema.md` listing each file (id, required, version) and each field (kind, range and unit, `means`, `owned_by`, `registry`, outcome on a bad value); and the integration test, rendering the same text in memory, passes when every committed `schema.md` matches and fails naming the module when one is edited by hand or a field is added without re-running the tool.

---

## Implementation Notes

- Rendering is one function used by both the tool and the test, so they cannot disagree; the test never writes files.
- The output is plain Markdown tables; no em dashes.
- A check against `design/registry/entities.yaml` is a separate tooling story (Decision 13), not this one.

---

## Out of Scope

- The registry cross-check (a later tooling story).

---

## Files

- `tools/data/write_schema_docs.gd`
- `src/core/data/schema_doc.gd` (the shared renderer)
- `src/core/data/schema.md` (the core schema's doc)
- `tests/integration/data/schema_docs_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/data/schema_docs_test.gd`, must exist and pass under `bash tests/run.sh`; watched failing on a hand-edited doc.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-016-shipped-data-and-text-load-clean.md`
- Unlocks: None
