# Story 033: No shot survives a save and load, and leaving an area spends every shot with no whiff

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rules 28 and 29: Hits saves nothing; stats are rebuilt by Heroes and party. When the party leaves an area every shot in flight is spent, with no whiff and no answer to an issuer whose place has unloaded.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 28, 29; AC-44)
**Requirement**: `TR-hits-018`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading; ADR-0005: State and dependency injection; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0008: a whole place loads behind Loading; `LeavePlaceTask`. ADR-0005: Hits' state is its one store, rebuilt, never saved. ADR-0010 Decision 11: a shot whose issuer's place has unloaded is spent with no call.
**ADR Version**: ADR-0008 2026-12-13; ADR-0005 2026-12-12; ADR-0010 2026-12-13
**ADR status check**: Accepted, all. Ready. The save half of the criterion runs only once Save and load exists, and that epic rests on ADR-0003 (Proposed).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none.

**Control Manifest Rules (Core, play module contracts)**:
- Save-touching parts are Blocked until ADR-0003 is accepted. (ADR-0018 D9) Hits has none: it registers no fields.

---

## Acceptance Criteria

*From Hits AC-44 (rules 28 and 29):*

- [ ] **GIVEN** a shot in flight, **WHEN** the game is saved and that save loaded, **THEN** no shot exists. **WHEN** the party leaves the area, **THEN** the shot is spent and no whiff is announced.

---

## Implementation Notes

- Build the leaving half first; the save half is the same test file with one more case when Save and load can run it. Do not close the story until both pass.

---

## Out of Scope

- Anything about what a save holds.

---

## Files

- `src/gameplay/hits/hits.gd`
- `tests/integration/hits/hits_leave_and_load_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_leave_and_load_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-012-shots-in-flight-keep-their-strike.md`
- Other epics: world-structure-and-loading (`production/epics/world-structure-and-loading/EPIC.md`, no stories yet): leaving an area. save-and-load (`production/epics/save-and-load/EPIC.md`, Blocked on ADR-0003, Milestone 4): the save half cannot run until it exists.
- Unlocks: none
