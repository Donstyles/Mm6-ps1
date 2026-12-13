# Story 005: The announcement catalogue is a typed table that matches ADR-0006's Appendix row for row

> **Epic**: Events, the Deferrer and the wiring
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform; `src/app/`)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The wire check compares the real connections with a catalogue. ADR-0006's Migration Plan step 2 says the first wiring story turns the Appendix into a typed `const` table under `src/app/` that `app_wiring_test.gd` reads; from then the file is the source and the Appendix becomes a pointer to it. A wrong wiring order changes what every answer sees, so the guard is built before the wires (EPIC.md Risks).

**GDD**: `docs/architecture/architecture.md` (§ 7; Platform module)
**Requirement**: `TR-events-006`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0006: Event architecture
**ADR Decision Summary**: Appendix: one row per announcement (base, signal with typed arguments, phase, listeners in wiring order with R or D, build `all` or `debug`), and the defer graph (listener, heard, signals the answer may emit). Decision 10 rule 4: a signal with listeners of both builds has one row per build. Migration Plan 2: `src/app/wiring_catalogue.gd`.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Rows 16 (Figures on `area_left`) and 19 (render bridge on `place_loaded`) rest on ADR-0014 (Proposed) and ADR-0002 (Accepted 2026-12-13): they are carried in the table, marked blocked, and never wired (control manifest, Blocked Until Accepted, when this was written; row 19 is unblocked since 2026-12-13 and is wired when the render bridge exists). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: A `const` of nested arrays of built-ins parses at load; no engine reflection is used in this story.

**Control Manifest Rules (Foundation)**:
- Required: the static wire check lives in `app_wiring_test.gd`. (ADR-0006 D10)
- Forbidden: a gameplay value as a `const` (this table holds names, not values; it is code structure, as ADR-0006 asks). (ADR-0005 D1)
- Required: only `src/app/` connects; the catalogue lives beside the wiring. (ADR-0006 D3)

---

## Acceptance Criteria

*From ADR-0006 Migration Plan step 2:*

- [x] **GIVEN** `src/app/wiring_catalogue.gd` with its `ROWS` and `DEFER_GRAPH` tables, **WHEN** `app_wiring_catalogue_test.gd` parses the two fenced blocks of ADR-0006's Appendix (columns split by ` | `, `#` lines skipped) and compares, **THEN** every Appendix row is a table row with the same base, signal, argument names and types, phase text, listeners in the same order with the same R or D, and build marker, and every defer-graph line likewise, with no extra row on either side; and each listener named blocked (Figures, the render bridge) carries the record that blocks it.
- [x] **GIVEN** the parity case above has passed (the passing run's commit is recorded in this story's Completion Notes), **WHEN** the technical director replaces the Appendix's two fenced blocks with a pointer to `wiring_catalogue.gd` (ADR-0006 review record, ruling of 2026-12-13), **THEN** the same change removes the test's Appendix parse, and the test still passes on checks that need no ADR text: every argument type is a built-in or a global class, every phase is in `FrameLoop.PHASES`, `answer` or `any drain`, every listener code is R or D, every build marker is `all` or `debug`, every defer-graph line names a D listener of the signal it hears, and every `NOT_YET_WIRED` pair names a row.

---

## Implementation Notes

*Derived from ADR-0006 Appendix, Decision 10 and Migration Plan:*

- Shape: `const ROWS: Array = [[&"ModeRequests", &"mode_changed", [[&"change", &"ModeChange"]], &"f0_modes", [[&"party view keeper", &"R"], ...], &"all"], ...]` or a typed equivalent; choose what the wire check (stories 007, 008) reads most simply.
- Each listener carries the `wire_<module>` name that will wire it (the wiring order of Decision 4), so story 008 can match wires to rows.
- `NOT_YET_WIRED`: a list of `[signal, listener]` pairs whose listener or owner does not exist yet; it only shrinks, as Boot's `NOT_YET_BUILT` does (boot rulings; the staged form of ADR-0005 Validation 13). Bracketed future listeners (`[Attrition 24 R]`) are kept and listed there.
- Reading the ADR file in an integration test is allowed while the Appendix is the source (it is the thing compared). Ruled 2026-12-13 by the technical director: the parity case is a one-time migration check. At this story's close the technical director makes the Appendix a pointer to this file (Migration Plan 2), and the parity case is removed in that same change, so the suite never reads a pointer as a table. The builder does not edit the ADR. From then every new or changed row is written in `wiring_catalogue.gd` only.

---

## Out of Scope

- Story 006: the defer graph check. Story 007: the wiring module and type checks. Story 008: wires against rows.

---

## Files

- `src/app/wiring_catalogue.gd`
- `tests/integration/app/app_wiring_catalogue_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_wiring_catalogue_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-006-game-flow-records-and-bases.md` (the global classes the Milestone 1 rows name)
- Unlocks: `production/epics/events-and-wiring/story-006-defer-graph-is-acyclic.md`, `production/epics/events-and-wiring/story-008-wires-match-the-catalogue-in-order.md`

---

## Implementation Notes (as built, 2026-12-13)

- `src/app/wiring_catalogue.gd` (`WiringCatalogue`): `ROWS` (77 announcement rows; `[base, signal, args, phase, listeners, build]` with index constants), `DEFER_GRAPH`, `BLOCKED` (Figures: ADR-0014 Proposed; render bridge: ADR-0002 Proposed, as written; ADR-0002 was accepted 2026-12-13, so the code's render bridge entry is out of date), `UNBUILT_TYPES` (argument classes not built yet: BearerId, BlowAccount, LoadResult, SoundAnnouncement, Strike; only shrinks) and `NOT_YET_WIRED` (every pair today, as nothing is wired; only shrinks). The tables were generated from the Appendix by a script, then the file is hand-owned. Each listener carries a `wire_<module>` name derived from its words (a proposal for story 008 to settle).
- `app_wiring_catalogue_test.gd`: the two `test_appendix_*` cases are the one-time parity check and the `_appendix_*` helpers go with them; the six `test_table_*` cases need no ADR text. Parity was seen to fail with one build marker changed. The other cases passed at first run (the table was generated, not written first); only the missing class was seen failing.
- **Closed for the technical director's ruling (2026-12-13):** both ACs are met on disk but nothing is committed, so the parity run's commit is not recorded. The coordinator is to make ADR-0006's Appendix a pointer to `wiring_catalogue.gd` and remove the two `test_appendix_*` cases and their helpers in that change. The builder did not edit the ADR.
- **Pointer change done (technical director, 2026-12-13):** the parity run passed at commit `6981b2d` (77 rows, 33 defer-graph lines). ADR-0006's Appendix tables are replaced by a pointer to `src/app/wiring_catalogue.gd`, now the source of truth; a change to an announcement is made there and in this story's test, with the review an ADR amendment needs (ADR-0006 Appendix, "Changing the catalogue"; Review record line of the same date). The same change removed the two `test_appendix_*` cases, the `_appendix_*` helpers and the `ADR_PATH` and `APPENDIX_HEADING` constants they alone used; the six `test_table_*` cases pass. `architecture.md` § 6.2, § 7.1 and § 13.4 now name the file. Both ACs are met.
