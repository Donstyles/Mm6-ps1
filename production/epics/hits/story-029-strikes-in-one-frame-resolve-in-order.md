# Story 029: A frame's strikes resolve in issue order, a striker killed earlier in the frame still strikes, and a receiver killed earlier is touched for 0

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rules 2 and 27 with Creature behaviour and the roster: a frame's strikes resolve in issue order against that frame's bodies; two that put each other down both land; a striker that died in an earlier frame is refused, one killed earlier in the same frame still strikes. A receiver that went down earlier in the frame is still touched, for 0, so a strike is not a whiff (ruling R72); from the next frame it is not touched.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 2, 27; AC-42, AC-56)
**Requirement**: `TR-hits-017`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0018 Decision 4: Hits keeps the bearers whose `HarmTaken.went_down` it saw this frame, in order, with the `frame_index`; one that cannot be harmed and is in that list is touched for 0, one that is not is not touched; no receiver keeps a per-frame flag. Decision 5: `strike_fault` refuses a striker that went down in an earlier frame.
**ADR Version**: ADR-0018 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `frame_index` from `ClockView`.

**Control Manifest Rules (Feature, Hits)**:
- Required: harm reaches a bearer only through the `HarmReceivers` router. (ADR-0018 D4)

---

## Acceptance Criteria

*From Hits AC-42 (rule 27) and AC-56 (rules 2 and 27, with Creature behaviour; ruling R72):*

- [ ] **GIVEN** a hero and a stand-in creature that each issue, in the same frame, a strike that will put the other down, **THEN** both go down. **GIVEN** a creature that died in the frame before, **WHEN** it issues a strike, **THEN** it is refused. **GIVEN** a stand-in creature killed by a hero's release earlier in a frame, **WHEN** it issues a strike later in that same frame, **THEN** the strike is accepted and resolves.
- [ ] **GIVEN** a stand-in creature with 10 health and two reach strikes that do not roll quality, each of harm 20 to 20, both touching it and both issued in frame F, **WHEN** they resolve in order, **THEN** the first kills it, and the second touches it and takes nothing: its answer lists that creature as a hit with harm taken 0, "take harm" is not called for it, it is neither staggered nor pushed, the answer is not "touched nothing", and no whiff is announced. **GIVEN** the same reach issued in frame F + 1, **THEN** it touches nothing and a whiff is announced.

---

## Implementation Notes

- The roster's real creature receiver (alive, dies, `creature_died`) and Creature behaviour issuing in W2 after Hero actions' W1 release.

---

## Out of Scope

- Story 015: the last-Down shot on the party.

---

## Files

- `src/gameplay/hits/hits.gd`, `src/gameplay/hits/hits_store.gd`
- `tests/integration/hits/hits_same_frame_order_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_same_frame_order_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md`, `production/epics/hits/story-019-harm-reaches-heroes-through-change-health.md`
- Other epics: creature-roster (`production/epics/creature-roster/EPIC.md`, no stories yet): `creature_receivers()`; creature-behaviour (no stories yet): a creature that issues strikes; hero-actions (`production/epics/hero-actions/EPIC.md`, no stories yet): a hero's release. Cannot be built until they exist.
- Unlocks: `production/epics/hits/story-030-a-creatures-fall-is-a-direct-strike.md`, `production/epics/hits/story-036-five-qualities-of-blow-are-told-apart.md`
