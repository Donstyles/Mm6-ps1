# Story 002: A strike is one record, and one outside rule 5's limits is refused and reported

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** a strike with low harm 12 and high harm 8, or an unknown kind, or an empty label, or a lean of 41, or a push of 9 m/s, **WHEN** it is issued, **THEN** in each case it is refused and reported with the issuing system's name, nobody is harmed and nothing is announced.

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

**Status**: [x] Created, 9 tests passing (`bash tests/run.sh tests/unit/hits`, exit 0)

---

## Dependencies

- Depends on: `production/epics/hits/story-001-hits-data-and-kinds-checked-at-load.md`; `BearerId` (ADR-0018 Decision 2), made by whichever play-module story lands first (heroes-and-party has no stories yet: if none exists, this story makes it at the path ADR-0018 names and says so in its completion notes)
- Unlocks: `production/epics/hits/story-003-reach-touches-by-formula-1-nearest-first.md`, `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`

## Completion Notes (2026-12-13, In Progress)

- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find type "Strike" in the current scope.` (test, `HitsStrikes` factory and `RecordingStrikeIssuer` fake written before any code). Once built, all passed at once, so the code was broken on purpose (lean check removed; fault text naming `the world` in place of the issuer): `line 44: expected &"lean_out_of_limits", got &""`, `line 112: one fault for lean_out_of_limits expected 1, got 0`, `line 116: names the issuer: strike refused (unknown_kind) from the world: act.test_blade.name`; restored, 9 of 9 pass.
- Built: `Strike` (ADR-0010 shape fields, rule 5 harm fields, `Shape` and `FallsOn` enums, rule 5's fixed limits `LEAN_LIMIT` 40, `JOLT_MAX` 100, `PUSH_MAX` 8.0 as constants, not knobs), `StrikeIssuer`, `StrikeAnswer`, `HitResult` (with `Quality`), `HitAccount`, `StrikeSink` (with `whiffed(blow: Strike)`), `HitsRules.strike_fault`, and a minimal `Hits` whose `strike()` refuses with one fault naming the issuer, touches nothing, announces nothing and does not answer.
- Proven: AC-04's five strikes each get their own fault; harm 0 to 0 is acceptable (lead ruling 1); harm, lean, most receivers, jolt and push are held at both edges; a stopped world and a striker down earlier are refused; `Hits.strike` logs exactly one fault naming `RecordingStrikeIssuer` and the fault id, emits no `whiffed` and leaves the issuer unanswered.
- Readings taken (for a lead to confirm): `strike_fault` takes two more parameters than ADR-0018's signature, `world_running: bool = true, striker_down_earlier: bool = false`, because neither is a `Strike` field; the Boot row check calls it with three arguments as the ADR says. "The issuing system's name" is the issuer adapter's global class name (`the world` when there is none): neither ADR gives a strike a system name.
- Not done, needs a lead: (1) **`BearerId` has no home.** No ADR or the architecture document names its path (architecture section 13.5 owns it; ADR-0018 Decision 2 keeps it), and it is outside `src/gameplay/hits/`, so it was not made. Left out until it exists: `Strike.striker`, the direct shape's `Strike.receivers`, `HitResult.receiver`, `HitAccount.striker` and `receiver`, and `StrikeSink`'s `staggered(receiver: BearerId)` and `strike_resolved(account: BlowAccount)`. Each is one line to add. (2) **App change:** remove `&"Strike"` from `UNBUILT_TYPES` in `src/app/wiring_catalogue.gd` line 40 (the list becomes `[&"BearerId", &"BlowAccount", &"LoadResult"]`). Until then `tests/integration/app/app_wiring_catalogue_test.gd` line 46 fails: `listed unbuilt type is still unbuilt: Strike`.
- Files new: `src/gameplay/hits/strike.gd`, `strike_issuer.gd`, `strike_answer.gd`, `hit_result.gd`, `hit_account.gd`, `strike_sink.gd`, `hits.gd`, `hits_rules.gd`; `tests/support/factories/hits_strikes.gd`; `tests/support/fakes/recording_strike_issuer.gd`; `tests/unit/hits/hits_strike_fault_test.gd`; with `.uid` files.

### Lead rulings (2026-12-13, after the build)

1. **`BearerId` lives in `src/core/ids/bearer_id.gd`** (architecture section 13.5 owns it; core types sit in `src/core/<part>/`). The next hits builder makes it, test first, and threads it through `Strike`, `HitResult`, `HitAccount` and `StrikeSink`; then this story closes.
2. `strike_fault`'s two extra parameters (`world_running`, `striker_down_earlier`) with defaults: accepted.
3. A fault names the issuer adapter's global class name, or "the world" when there is none: accepted (no ADR change).
4. `nearest_first` is a public helper under ADR-0018's `order_reach` and `order_burst`: accepted.
5. Rule 13's "angle from the middle of the striker's facing" is formula 1's off-angle, the same angle reach uses. Story 007 builds it so; a GDD one-liner for the owner records it.
6. `PUSH_MAX` 8 m/s stays a constant matching Movement's `push_speed_max` until Movement's data exists; then Hits reads that one value (carried to the movement epic).
7. `src/app/wiring_catalogue.gd`: `Strike` removed from `UNBUILT_TYPES` by the lead.

## Completion Notes (2026-12-13, Complete: `BearerId` made and threaded)

- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find type "BearerId" in the current scope.` (`tests/unit/core/bearer_id_test.gd` and `tests/unit/hits/hits_bearer_test.gd`, written before any code). One test was wrong, not the code: `line 34: expected &"BearerId", got &"RefCounted"` (`Array.get_typed_class_name()` gives the native base for a script class in 4.7.2); it now checks `get_typed_script()`. Then everything passed, so the code was broken on purpose: `equals()` ignoring `slot` gave `bearer_id_test.gd line 41: two heroes`; `order_reach` dropping the gaps gave `hits_bearer_test.gd line 75: the smaller gap`; `staggered(receiver: Strike)` gave `line 61: expected &"BearerId", got &"Strike"`. Restored: 8 of 8 and 8 of 8 pass.
- Built: `src/core/ids/bearer_id.gd`, a sealed value record (`kind`: `PARTY`, `HERO`, `CREATURE`; `slot`; `creature`) made by `BearerId.party()`, `hero(slot)` and `for_creature(number)`, compared with `equals()` (false for null), with `describe()` for log lines. Its doc comment carries ADR-0006 Decision 5's invariant; the roster's own test pins it. Owners cache their ids (no static cache: that would be global state, ADR-0005).
- Threaded: `Strike.striker` (null is the world), `Strike.receivers: Array[BearerId]` (direct shape), `HitResult.receiver`, `HitAccount.striker` and `receiver`, `StrikeSink.staggered(receiver: BearerId)`; `HitsRules.order_reach` and `order_burst` (ADR-0018 signatures, over `nearest_first`). `strike_resolved` waits for `BlowAccount` (story 007).
- App line for the lead (not edited, src/app is out of this builder's bounds): remove `&"BearerId"` from `UNBUILT_TYPES` in `src/app/wiring_catalogue.gd` line 40 (becomes `[&"BlowAccount", &"LoadResult"]`). Until then `tests/integration/app/app_wiring_catalogue_test.gd line 46: listed unbuilt type is still unbuilt: BearerId` fails, as expected.
- Assumption to confirm: the `Kind` values are PARTY, HERO, CREATURE (from ADR-0018 line 746 and the world-queries epic's story 003); no document lists them whole.
- Files new: `src/core/ids/bearer_id.gd`, `tests/unit/core/bearer_id_test.gd`, `tests/unit/hits/hits_bearer_test.gd` (with `.uid` files). Changed: `strike.gd`, `hit_result.gd`, `hit_account.gd`, `strike_sink.gd`, `hits_rules.gd`.
