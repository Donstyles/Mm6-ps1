# Story 014: A listener's answer runs after the change in hand, in the order made, through the one `Deferrer`; and Heroes and party keeps no clock, so a world-timed modifier waits out a stopped world

> **Epic**: Heroes and party
> **Status**: Ready
> **Layer**: Core (`src/party/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 19's last bullet: a listener may answer an announcement with a call of its own; that call waits until the change in hand has finished and announced, then runs; calls made this way run in the order made. ADR-0006 Decision 7 settles it: an answer runs at the next drain FrameLoop makes (the end of the phase of the announcement), never inside the announcing step; answers run FIFO; a handler only records or defers a named method. Rule 18: this system measures no time; anything timed that touches a hero is timed by its source on Game flow's world clock; pools may change while the world is stopped.

The GDD's guard of 64 chained calls (Edge Cases; AC-21 second half) is not built here: ADR-0006 Decision 8 bounds every drain by an acyclic defer graph checked in `app_wiring_test.gd` and by `deferred_calls_max` (1,000) with an `overflowed` report, one path for every module. See this epic's Producer decision 6.

**GDD**: `design/gdd/heroes-and-party.md`, rules 18, 19; Edge Cases "Announcements and the catalogue" (a listener heals after `hero_down`); AC-21 (first half), AC-20.
**Requirement**: `TR-party-014`, `TR-party-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0006: Event architecture (Decisions 5, 7, 8); ADR-0004: Frame order, modes and clocks (the drains); ADR-0005: State and dependency injection (Decision 5: clocks are Game flow's, read through `ClockView`)
**ADR Decision Summary**: Answers are deferred named methods drained FIFO after the phase; H&P holds the `Deferrer` only to defer its own answers (it answers none today) and never runs a listener's call inside its burst.
**ADR Version**: ADR-0006 2026-12-12; ADR-0004 2026-12-12; ADR-0005 2026-12-12
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: signal emission is synchronous (ADR-0006 P1a); the order test relies on it. No `call_deferred` (ADR-0006 D9).

**Control Manifest Rules (Foundation, Events)**:
- Required: a handler only records or defers a named method; answers run at the phase-end drain. (ADR-0006 D5, D7)
- Forbidden: inside `func _on_`: never a command, `.emit(`, `await`, `call_deferred`. (ADR-0006 D5)

---

## Acceptance Criteria

- [ ] **GIVEN** H&P, a real `Deferrer` and `FrameLoop` phases driven by the test, and a test listener whose `_on_hero_down(slot, reason)` defers `_heal.bind(slot)` which calls `change_health(slot, 3, &"item")`, **WHEN** a hero is taken to 0 in `w2_creatures` and the phase's drain runs, **THEN** the recorded announcements are `health_changed`, `band_changed`, `hero_down`, (drain) `health_changed`, `band_changed`, `hero_raised`, in that order, and the heal ran after `hero_down`'s burst finished. (AC-21 first half; Edge Cases)
- [ ] **GIVEN** two listeners that each defer a heal on `hero_down`, **WHEN** the drain runs, **THEN** their calls run in connection order (FIFO), the second heal applying only what is left to the limit.
- [ ] **GIVEN** H&P, Game flow with a `ManualClockSource`, and a test source that adds +5 Brawn and removes it after 10 s of the world clock, **WHEN** a stopping screen is open for 60 s of drawn frames, **THEN** the modifier is still on when it closes; **WHEN** the world has then run 10 s in all, **THEN** it is gone. (AC-20)
- [ ] **GIVEN** a Live party and no calls for 1,000 frames of `end_frame` with the world running, **THEN** no value in H&P changes and nothing is announced. (AC-20)
- [ ] **GIVEN** the source files in `src/party/`, **THEN** none reads `world_step`, `stage_step`, `Time.` or `OS.get_ticks` (a grep in the test): H&P keeps no clock.

---

## Implementation Notes

- H&P's `_init` takes the `Deferrer` (Key Interfaces); today it defers nothing (it hears no signal; ADR-0006 catalogue lists no H&P listener). Keep the parameter for its future answers; the test asserts H&P queued nothing.
- The test listener stands in for Hero actions' and Conditions' real `hero_down` answers (catalogue rows), which are their epics' work.
- AC-20's test source is a small test class in `tests/support/` that counts `clocks.world_step()` (rule 18: the source times its modifier).

---

## Out of Scope

- The 64-call guard (Producer decision 6). Hero actions' and Conditions' real answers (their epics).

---

## Files

- `tests/integration/party/party_answers_order_test.gd`, `tests/integration/party/party_no_clock_test.gd`
- `tests/support/factories/timed_modifier_source.gd`
- `src/party/heroes_and_party.gd` (no change expected; any fix the tests find)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Integration tests with a real `Deferrer` and phases entered by the test (tests may drain a `Deferrer` they built, ADR-0006 D8 rule 3). Edge cases: an answer that heals a hero who was already raised applies only to the limit; an answer deferred during F5 (`party_down`) runs at F5's drain, before F6.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: both integration tests passing under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-012-standing-down-and-bands.md`, `story-013-party-down-at-the-end-of-the-frame.md`
- Unlocks: None in this epic
