# Story 008: A blow on an open creature is telling with no draw, and a hero can never be marked open

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** a striker with `keenness` 4 and a receiver with `slip` 8, **WHEN** the roll is 24, **THEN** the blow is glancing; 25, solid; 99, solid; 100, telling. **GIVEN** the receiver also open, **THEN** the blow is telling and no number is drawn for quality; the same holds with `keenness` -100 and a strike lean of -40. **GIVEN** an open receiver and a strike that does not roll quality, **THEN** the blow is solid. **GIVEN** a system that marks a hero open, **THEN** the mark is refused and reported, and a blow on that hero rolls for quality as on any other.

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

**Status**: [x] Created and passing: `tests/unit/hits/hits_open_test.gd`, 8 of 8

---

## Dependencies

- Depends on: `production/epics/hits/story-004-quality-by-formulas-3-and-4.md`, `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`
- Unlocks: `production/epics/hits/story-016-an-immune-receiver-is-hit-for-nothing.md`

---

## Completion Notes (2026-12-13, Complete)

- Order: `OpenSource`, `bind_actors` and the open guard were built with story 007, because 007's blow on `one` asks the cover through `bind_actors`. So this story's test was seen failing against a build with its parts taken out (open never asked, no hero guard, no bind guard): `line 86: the account says open`, `line 87: no quality roll expected 0, got 10`, `line 88: the one draw is harm's expected 1, got 2`, `line 100: keenness -100 and lean -40 change nothing expected 3, got 1`, `line 126: the mark is refused and reported once expected 1, got 0`, `line 146: one fault expected 1, got 0` (before `bind_actors`), `line 169: one fault expected 1, got 0` (second bind); 2 of 8 passed. Restored: 8 of 8. A further break (the hero's mark reported but still honoured) gave `line 133: the mark is ignored`, `line 134: ... expected 10, got 0`; restored.
- Built: `src/gameplay/hits/open_source.gd` (`@abstract class_name OpenSource`, `is_open(creature)`); `Hits.bind_actors(cover, open, party_push, creature_push)` (once; a second call or a missing actor is one fault, `bind_actors_refused`, nothing changed); before it, a strike that needs an actor is one fault, `actors_not_bound`: nothing touched, nothing drawn, no answer. Hits asks the open source only for a blow that rolls quality; a creature marked open is telling with no draw (`HitsRules.quality`, story 004); a hero the source calls open is refused with one fault, `hero_marked_open`, naming the hero, and the blow rolls as on any other hero.
- Proven (AC-22 whole, through the module): lean -4 (keenness 4, slip 8) makes 24 glancing, 25 and 99 solid, 100 telling; open is telling with one draw only (harm's), also at keenness -100 and strike lean -40; open with a strike that does not roll quality is solid; a hero marked open is reported once and rolls (roll 10 glances, two draws).
- Deviation: the fake is `FixedOpen` (`tests/support/fakes/fixed_open.gd`), the name ADR-0018 Guideline 11 gives, not the story's `FakeOpenSource` / `fake_open_source.gd` (as story 006's `FixedCover`). It answers for a hero if told to, so the refusal is Hits' guard.
- Lead ruling needed: the hero's mark is seen by asking the open source about the hero when a blow on that hero rolls quality (the only way Hits can see it, since `OpenSource` is a query); while the actors are unbound a hero is not asked, and that is not a fault (a hero is never open, so the blow does not need the source).

## Lead rulings (2026-12-13)

Every "Lead ruling needed" above is accepted as built. `stats` stays typed `RefCounted` until Heroes and party builds the `PartyStats` base, then is retyped and `FakePartyStats` extends it. A body's middle for `HitResult.place` and `BlowAccount.source_point` is added to `MoverRegistry` by the story that first needs it (027). Sides (014), world-running (017), reach, burst and shot shapes stay with their own stories.
