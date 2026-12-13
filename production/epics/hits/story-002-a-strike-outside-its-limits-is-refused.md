# Story 002: A strike is one record, and one outside rule 5's limits is refused and reported

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rules 5 and 6: a strike is one request to do harm at one moment, with fixed fields and limits and one of four shapes. A strike with a field outside its limits, an unknown kind or no label is refused and reported, and harms nobody. The same check is the Boot row check that Hero actions and Creature behaviour run on their act rows, so the two cannot drift.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 5, 6; AC-04)
**Requirement**: `TR-hits-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0018 Decision 5: `Strike` is one class (`src/gameplay/hits/strike.gd`), ADR-0010's shape fields and rule 5's harm fields one to one; the label is a text key, `label_slot` the hero named before it or `-1`; `HitsRules.strike_fault(blow, tuning, kinds) -> StringName` (`&""` when acceptable) names a field outside rule 5's limits, an unknown kind, an empty label, a strike while the world is not Running, or a striker that went down in an earlier frame. ADR-0010 Decision 11: the shape fields (REACH, SHOT, BURST, DIRECT and each shape's numbers), `issuer: StrikeIssuer`, `ticket`.
**ADR Version**: ADR-0018 2026-12-13; ADR-0010 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `StrikeSink`, `StrikeIssuer` are `@abstract` bases (4.5); every override of a typed method returns explicitly (4.7, ADR-0018 G11). No default arguments on abstract methods.

**Control Manifest Rules (Feature, Hits)**:
- Required: `HitsRules.strike_fault` is also the Boot row check. (ADR-0018 D5)
- Forbidden: a rule never holds a module, `ClockView`, `Deferrer` or `Log`, and never makes an engine call. (ADR-0018 D1, G1)

---

## Acceptance Criteria

*From Hits AC-04 (rule 5):*

- [ ] **GIVEN** a strike with low harm 12 and high harm 8, or an unknown kind, or an empty label, or a lean of 41, or a push of 9 m/s, **WHEN** it is issued, **THEN** in each case it is refused and reported with the issuing system's name, nobody is harmed and nothing is announced.

---

## Implementation Notes

- `src/gameplay/hits/strike.gd`, `strike_issuer.gd` (ADR-0010 Key Interfaces), `strike_sink.gd` (ADR-0018 Key Interfaces: `is_announcing`, `strike`, `accounts`, `is_harm_kind`), `hits_rules.gd` with `strike_fault` only.
- Limits from rule 5: harm 0 to `harm_cap` with low no more than high, a kind in the data, lean -40 to 40, most receivers 1 to `max_targets_limit`, jolt 0 to 100, push 0 to 8 m/s, label never empty.
- The "world not Running" and "striker down in an earlier frame" reasons are inputs here (plain values); stories 017 and 029 drive them from the world.
- At this story the refusal is proven on `strike_fault` and on a minimal `strike()` that refuses and logs one fault naming the issuer; `strike_in_progress` and `strike_reused` (Decision 5) arrive with story 007.

---

## Out of Scope

- Story 007: anything that touches or harms. Story 017: refusal while Stopped in a running world.

---

## Files

- `src/gameplay/hits/strike.gd`, `src/gameplay/hits/strike_issuer.gd`, `src/gameplay/hits/strike_sink.gd`, `src/gameplay/hits/hits_rules.gd`
- `tests/unit/hits/hits_strike_fault_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/hits/hits_strike_fault_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-001-hits-data-and-kinds-checked-at-load.md`; `BearerId` (ADR-0018 Decision 2), made by whichever play-module story lands first (heroes-and-party has no stories yet: if none exists, this story makes it at the path ADR-0018 names and says so in its completion notes)
- Unlocks: `production/epics/hits/story-003-reach-touches-by-formula-1-nearest-first.md`, `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`
