# Story 017: Each module's schema.md is written from its Schema, and a test fails when one differs

> **Epic**: Data catalogue and text
> **Status**: Complete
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

- [x] **GIVEN** every `Schema` under `src/`, **WHEN** the tool runs, **THEN** it writes `src/<module>/schema.md` listing each file (id, required, version) and each field (kind, range and unit, `means`, `owned_by`, `registry`, outcome on a bad value); and the integration test, rendering the same text in memory, passes when every committed `schema.md` matches and fails naming the module when one is edited by hand or a field is added without re-running the tool.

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

**Status**: [x] `tests/integration/data/schema_docs_test.gd` (4 tests, passing)

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-016-shipped-data-and-text-load-clean.md`
- Unlocks: None

---

## Completion Notes

Seen failing: first run `SCRIPT ERROR: Parse Error: Identifier "SchemaDoc" not declared`; after the renderer, one appended line in `src/flow/schema.md` gave `FAIL ...test_every_committed_schema_md_matches_what_the_tool_writes ... module flow: res://src/flow/schema.md differs`, then restored. `SchemaDoc` renders; `tools/data/write_schema_docs.gd` wrote six docs (core, flow, input, settings, audio, ui/kit), each beside its schema script. A bad-value outcome left at the kind's default reads "default for the kind". The tool and test reuse `tests/support/real_schemas.gd`.

### Lead rulings (2026-12-13)

1. **`DataCatalog._run_across` row drop (owed from frame story 033):** not in these stories. Ruling for its own test-first follow-up: `CheckSink.refuse_row` gains the table id and row key, and only that row is dropped; a refusal never drops a whole table.
2. **Committed `schema.md` files:** by design, any builder who changes a Schema reruns `godot --headless --path . -s tools/data/write_schema_docs.gd`; builder briefs say so from now on.
3. **"default for the kind":** stands for now; spelling out each kind's default is a docs polish item.
4. **Tool using `tests/support/real_schemas.gd`:** acceptable, tools do not ship. Move the scan into `src/core/data/` only if a shipped path needs it.
5. **Plural rule and number marks:** as built.
6. **Ban check scope:** only the `JSON.to_native` check excludes `src/persistence/`, as the story says. The ADR summary's wording is a docs fix owed to the TD.
- **Ruling 6 follow-up (2026-12-13):** the TD found that ADR-0003 Decision 9 (Proposed) lets save code in `src/persistence/` use `JSON.parse_string`, which the all-of-`src/` check bans. No save code exists yet, so nothing fails today. Resolved when ADR-0003 is revised before acceptance: lead leaning is that persistence moves to `JSON.new().parse` (ADR-0007's parser rule, which gives an error line); otherwise the `parse_string` check gains the persistence exclusion. The ADR-0007 note and the manifest line wait for that.
