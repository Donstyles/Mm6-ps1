# Story 013: "Party down" counted at the end of every drawn frame: `end_frame` in `f5_end_frame` announces `party_down` once when a frame with a fall ends with nobody Standing, even with the world stopped

> **Epic**: Heroes and party
> **Status**: Ready
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 10: at the end of any frame in which at least one hero went Down, count the heroes still Standing; if none, the party is down, announced once. The check is at the end of the drawn frame (not a world step), so a heal and a killing blow in one frame give one result in either order, and it runs while the world is stopped too, after every call of the frame. The party-down mark (States table) is Up or Down; it leaves Down when any hero is raised, with nothing extra announced; it is Up when building ends, and checked once then (a save with all four at 0 gives `party_down` at the end of that frame). ADR-0004: `HeroesAndParty.end_frame` is the step of `f5_end_frame`; ADR-0006 catalogue: `party_down` in its own burst at `f5_end_frame`, heard by Game flow (D).

**GDD**: `design/gdd/heroes-and-party.md`, rule 10; States and Transitions (the party-down mark); Edge Cases (all four fall and one is raised in a frame; raised after the party is down); AC-12, AC-29.
**Requirement**: `TR-party-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks (Decision 2, the `f5_end_frame` row `HeroesAndParty.end_frame`); ADR-0006: Event architecture (Decision 7's worked example, F5; the catalogue's `party_down` row); ADR-0018 (Key Interfaces `end_frame(clocks)`)
**ADR Decision Summary**: One step a frame at F5 reads the frame's falls and the current health; `party_down` is announced in its own burst; Game flow defers its Defeat request to the drain after F5.
**ADR Version**: ADR-0004 2026-12-12; ADR-0006 2026-12-12; ADR-0018 2026-12-13
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level)
**Engine Notes**: `end_frame(clocks: ClockView)` matches every step's signature (ADR-0004); it reads no time from `clocks` (rule 18).

**Control Manifest Rules (Core, Heroes and party; Frame loop)**:
- Required: `end_frame` is the step in f5_end_frame. (ADR-0004 D2)
- Required: a step is `func(clocks: ClockView) -> void`; time only from `ClockView`. (ADR-0018 Constraints)

---

## Acceptance Criteria

- [ ] **GIVEN** three heroes Down and the fourth at health 5, **WHEN** the fourth takes -5 in a frame and `end_frame` runs, **THEN** `party_down` is announced exactly once in that frame's F5 and not again in later frames with no new fall. (AC-12)
- [ ] **GIVEN** the same start, **WHEN** in one frame the fourth takes -5 and a Down hero is healed by 3, in either order, **THEN** `party_down` is not announced. (AC-12; Edge Cases)
- [ ] **GIVEN** the same start with the world clock stopped (`world_step()` 0, a stopping screen open), **WHEN** the fourth takes -5 from a menu use, **THEN** `party_down` is announced once at the end of that drawn frame. (AC-12)
- [ ] **GIVEN** the party down after the first criterion, **WHEN** one hero is healed by 3, **THEN** the mark is Up and only that hero's own announcements are made; **WHEN** that hero takes -3 in a later frame, **THEN** `party_down` is announced once more at that frame's end. (AC-29)
- [ ] **GIVEN** a build that ends with all four heroes at 0 health (a test build part sets them, or story 020's save), **WHEN** that frame's `end_frame` runs, **THEN** `party_ready` came first and `party_down` follows at F5 of the same frame. (States table; AC-22 clause)

---

## Implementation Notes

- Keep in the store a "fell this frame" flag set by any hero going Down and cleared by `end_frame`; the build's end sets it too, so the check runs once after building ("checked once at that moment").
- The mark: `party_down` is announced only when the mark goes Up to Down. A hero raised sets it Up silently.
- `end_frame` in No party or Building does nothing.
- The step is registered in App (story 021); tests call `end_frame` directly with a `ManualClockSource` view.

---

## Out of Scope

- What defeat is (Game flow's stand-in Defeat, built; system 15); the wiring (story 021).

---

## Files

- `src/party/heroes_and_party.gd` (`end_frame`, the mark)
- `tests/unit/party/party_down_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: a frame where two heroes fall and both are raised: no `party_down`; `end_frame` called twice in one frame (a fault in the loop) announces at most once; a fall in No party is impossible (pools refused) so `end_frame` there is silent.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_down_test.gd`, must exist and pass under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-012-standing-down-and-bands.md`
- Unlocks: `story-014-answers-after-the-change-in-hand-and-no-clock.md`, `story-021-app-builds-heroes-and-party.md`
