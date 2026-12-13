# Story 002: Save code names only the engine members Decision 9 allows: a CI check over `src/persistence/` finds every planted barred line and passes the real folder

> **Epic**: World state and object identity
> **Status**: Ready
> **Layer**: Foundation (`tools/ci/`, over `src/persistence/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 4 (pulled forward for world-structure story 014)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (set by /dev-story)

## Context

A save may be shared, downloaded or edited by hand, and ten of the engine's readers, given a file's contents, made an object and eight ran its script (ADR-0003 Context, spike finding 11). So save code lives in one folder and may name only the engine members of Decision 9's table. CI reads every script in `src/persistence/`, removes comments (a `#` starts a comment only outside a string, since save code writes `#` in made ids), and fails on any `Class.member` not in the table and on any barred name whatever its arguments. The check goes in before the store grows, so every later story of this epic, boot story 006b's save bases and the save-and-load slice are born under it.

`tools/ci/spine_check.sh` already checks a few persistence lines (`JSON.to_native` outside persistence; persistence naming Settings). This story adds Decision 9's own check; it does not move or remove spine_check's lines.

**GDD**: `design/gdd/world-state-and-object-identity.md`, rule 40.
**Requirement**: none registered for this system yet (see story 001).

**ADR Governing Implementation**: ADR-0003: What a save can identify (Decision 9; Implementation Guidelines, "Save code must live in `src/persistence/`"; Validation Criterion 9, its CI half; Migration Plan step 4)
**ADR Decision Summary**: In `src/persistence/` only `FileAccess` (`open`, `file_exists`, `get_length`, `get_buffer`, `store_buffer`, `flush`, `close`), `DirAccess` (`rename_absolute`, `remove_absolute`, `make_dir_recursive_absolute`, `get_files_at`), `JSON.stringify`, `JSON.parse_string`, `HashingContext` (`new`, `start`, `update`, `finish`, `HASH_SHA256`), `Marshalls.raw_to_base64`, `Marshalls.base64_to_raw`, `PackedByteArray.encode_double`, `decode_double`; the barred list fails whatever its arguments.
**ADR Version**: ADR-0003 2026-12-12 (amended 2026-12-13 and 2026-12-14, accepted 2026-12-14)
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (Verification Required 7: the barred-reader search is repeated on every engine upgrade)
**Engine Notes**: the check is a text check (bash and grep, as `spine_check.sh`); it runs no engine.

**Control Manifest Rules (Foundation, Save store and save file; Test Rules)**:
- Forbidden: in `src/persistence/`, only the engine members of D9's table; never `get_var`, `bytes_to_var`, `decode_var`, `base64_to_variant`, `str_to_var`, `to_native`, `dict_to_inst`, `ConfigFile`, `ResourceLoader`, `load(`, `PackedScene`, `ClassDB`, `Expression`, `set_script`, `instantiate`, `call(`, `callv`, `call_deferred`, `Callable(`, `set_meta`, `execute`, `get_node` or the rest of D9's list. (ADR-0003 D9)
- Test Rules: CI runs D9's barred-call text check over `src/persistence/`. (ADR-0003 D9)

---

## Acceptance Criteria

- [ ] **GIVEN** a fixture folder holding one planted line for each barred name of Decision 9 (`get_var`, `bytes_to_var`, `decode_var`, `base64_to_variant`, `str_to_var`, `to_native`, `dict_to_inst`, `ConfigFile`, `ResourceLoader`, `load(`, `PackedScene`, `ClassDB`, `Expression`, `set_script`, `source_code`, `GDScript`, `load_resource_pack`, `instantiate`, `call(`, `callv`, `call_deferred`, `Callable(`, `set_indexed`, `get_indexed`, `.script`, `set_meta`, `execute`, `get_node`, `parse_expressions_for_values`, `instance_from_id`) and one each of `OS.get_name()`, `JSON.to_native(x)`, `FileAccess.get_file_as_string(p)` and `var id := "%s#%s" % [a, b]; var v := bytes_to_var(x)`, **WHEN** the check runs over it, **THEN** it exits non-zero and names every planted line (file and line number), none missed.
- [ ] **GIVEN** a fixture folder of clean lines: every allowed member of Decision 9's table, a `#` inside a string (`"%s#%s#%d"`), a barred word inside a comment, `Variant.Type` in a signature, and a `Class.member` of a class declared in that folder, **THEN** the check exits 0 and flags nothing.
- [ ] **GIVEN** the real `src/persistence/` (empty or not), **THEN** the check exits 0; **AND** the CI step that runs `tools/ci/spine_check.sh` also runs this check, so a push with a barred line in `src/persistence/` fails.

---

## Implementation Notes

- Follow boot story 007 (the ban check) for shape: a script under `tools/ci/`, a fixture tree under `tests/fixtures/`, a test that runs the script on the fixture and on the real tree.
- "Save classes": a `Class.member` is allowed when `Class` is declared by `class_name` in a script under `src/persistence/` (so `StateClass.KEPT`, `LoadResult.Result.LOADED`), or the file's own constants.
- Lead ruling needed: Decision 9 fails "any `Class.member` whose class is any capitalised identifier ... other than the file's own constants and the save classes", which would flag `Variant.Type` in `register`'s signature (Key Interfaces) and `Log.Level` if save code logs by level. Default: `Variant.Type` is allowed as a type in a signature or a `var` declaration only; `Log` is reached only through the injected `logger` instance (no `Log.` member in save code), so no allowance is needed for it.
- Lead ruling needed: whether the check lives in `spine_check.sh` or its own script. Default: its own script, `tools/ci/persistence_call_check.sh`, run by the same CI step, so Decision 9's table and its barred list are in one file that an engine upgrade re-reads (Verification Required 7).

---

## Out of Scope

- Validation Criterion 9's run-time half (a crafted save loads no object): system 27's read story.
- Other calls on instances, which Decision 9 leaves to review by hand.

---

## Files

- `tools/ci/persistence_call_check.sh`
- the CI workflow step that runs `tools/ci/spine_check.sh` (one added line)
- `tests/fixtures/persistence_planted/` (planted and clean `.gd` text files, never loaded as scripts)
- `tests/integration/spine/persistence_call_check_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; the planted list is Decision 9's own list, each line one observable hit. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/spine/persistence_call_check_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: boot `story-007-ban-check-finds-planted-lines.md` (the ban check's shape and CI step)
- Unlocks: stories 003 to 011 of this epic are checked by it as they land; boot `story-006b-store-and-place-bases-and-fakes.md`; save-and-load `story-001-collect-step-and-bind-places.md`
