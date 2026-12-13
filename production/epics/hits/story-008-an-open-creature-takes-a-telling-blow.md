# Story 008: A blow on an open creature is telling with no draw, and a hero can never be marked open

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rules 15 and 16: Creature behaviour may mark a creature open for a time; a blow that rolls quality on an open receiver is telling and draws nothing, whatever the lean. Only creatures can be open: a system that marks a hero open is refused and reported.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 15, 16; formulas 3, 4; AC-22)
**Requirement**: `TR-hits-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts
**ADR Decision Summary**: Decision 6: `OpenSource.is_open(creature: BearerId) -> bool` is Creature behaviour's adapter, handed to Hits by `Hits.bind_actors(cover, open, party_push, creature_push)` once at stage 9; before it, a strike that needs it logs one fault and does nothing. Decision 5: `quality` makes no draw when open.
**ADR Version**: ADR-0018 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` `OpenSource` (4.5).

**Control Manifest Rules (Feature, Hits)**:
- Required: `Hits.bind_actors` is called once at stage 9, after Movement. (ADR-0018 D6; ADR-0005 D9)

---

## Acceptance Criteria

*From Hits AC-22 (rule 15, formulas 3 and 4):*

- [ ] **GIVEN** a striker with `keenness` 4 and a receiver with `slip` 8, **WHEN** the roll is 24, **THEN** the blow is glancing; 25, solid; 99, solid; 100, telling. **GIVEN** the receiver also open, **THEN** the blow is telling and no number is drawn for quality; the same holds with `keenness` -100 and a strike lean of -40. **GIVEN** an open receiver and a strike that does not roll quality, **THEN** the blow is solid. **GIVEN** a system that marks a hero open, **THEN** the mark is refused and reported, and a blow on that hero rolls for quality as on any other.

---

## Implementation Notes

- `src/gameplay/hits/open_source.gd` (base), `bind_actors` on `Hits`; `tests/support/fakes/fake_open_source.gd` answers from a settable set and can be told a hero is open, so the refusal (one fault, the mark ignored) is Hits' guard, not the fake's.
- Use `FakePartyStats` for `keenness` and `slip`.

---

## Out of Scope

- Story 016: open and immune together (AC-52). When Creature behaviour opens a creature is that epic's.

---

## Files

- `src/gameplay/hits/open_source.gd`, `src/gameplay/hits/hits.gd`
- `tests/support/fakes/fake_open_source.gd`
- `tests/unit/hits/hits_open_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/hits/hits_open_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-004-quality-by-formulas-3-and-4.md`, `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`
- Unlocks: `production/epics/hits/story-016-an-immune-receiver-is-hit-for-nothing.md`
