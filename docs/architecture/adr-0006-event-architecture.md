# ADR-0006: Event architecture

## Status

Accepted

> Accepted on 2026-12-13 by the owner's own word, set by the coordinating agent (the
> template's rule). Asked whether to mark thirteen records accepted (ADR-0004 to ADR-0013,
> ADR-0015, ADR-0017 and ADR-0018, holding back ADR-0014 while a new way of making creatures
> is tried), the owner answered "Yes". The reviews are in this record's Review record.

## Date

2026-12-12

## Last Verified

2026-12-12, against Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf) in the agents' cloud container,
Linux, headless; re-verified the same day after the technical director's review (P7 to P9 added).
The probes and their fixtures are kept in `prototypes/adr-probes/adr-0006/`, the reviewer's in its
`review/` folder; figures are copied from their output. The 4.7.2 class
reference was printed with `godot --doctool` and searched for every engine name used.

| Probe | How | What it showed (all MEASURED) |
|---|---|---|
| P1 `p1_signals.gd` | `-s`; an `@abstract` base declaring the signals, a subclass that emits, `RefCounted` listeners | (a) 8 listeners connected in a scrambled order ran in that order, 5 emissions of 5; `get_connections()` lists them so. (b) A listener that disconnects itself mid-emission: later ones still run. (c) One that disconnects a later one: the later one **still runs in that emission**. (d) One connected mid-emission does not run in it, and runs last in the next. (e) Disconnected and connected again goes to the end. (f) A signal on the `@abstract` base, emitted by the subclass, is heard through a base-typed variable. (g) A handler with mismatched types: `connect` returns 0; at emit the engine prints `ERROR: Error calling from signal ...`, skips it, and goes on. Also for a wrong value emitted or too few arguments. Nothing is caught at parse or connect. (h) The same handler connected twice: the second returns 31 with an error; one connection stays. (i) A connection does not keep a `RefCounted` listener alive; dropping the last variable frees it and its connections go. A stored `Callable` whose target was freed: `is_valid()` false |
| P1b `p1b_depth.gd` | a handler that emits the same signal, to a set depth | Clean to depth 1,023. From 1,024 (`max_call_stack`, default 1024) the engine prints `ERROR: Stack underflow! (Engine Bug)` once per level past it and **runs on**. No usable guard |
| P2 `p2_errors_cost.gd` | a failing handler between two good ones; 100,000 emits, 4 typed arguments | A failing handler does not stop the emission. Per emit: 0 listeners 0.13 µs, 1: 0.31 µs, 4: 0.75 µs, 16: 2.6 µs; one direct call 0.12 µs; four direct calls 0.81 µs (loop overhead included; container CPU) |
| P3 `p3_deferred.gd` | `--fixed-fps 60`; a node with `_process` emitting on a `CONNECT_DEFERRED` connection and calling `call_deferred` | Both ran after that `_process` returned, before the next physics tick; a `call_deferred` made inside the flush ran in the same flush. Engine deferral runs after F7 |
| P4 `p4_deferrer.gd`, `deferrer.gd` | a prototype of Decision 8's `Deferrer` | Rules 2, 4, 5, 6, 7, 8 as stated pass. A lambda refused (`<anonymous lambda>`); `bind(7)` on a named method queued; null refused. `bind()` keeps a `RefCounted` argument alive. `defer` plus its drain 0.72 µs an answer; an empty drain 0.21 µs |
| P5 `p5_connect_default.gd` | `connect(cb, CONNECT_DEFAULT)` | Parse error: not declared. `ConnectFlags` in 4.7.2: `CONNECT_DEFERRED` 1, `_PERSIST` 2, `_ONE_SHOT` 4, `_REFERENCE_COUNTED` 8, `_APPEND_SOURCE_OBJECT` 16; the default is 0 |
| P6 `p6_teardown.gd` | one listener connected to three signals on two owners | `get_incoming_connections()` gives three (`signal`, `callable`, `flags`); disconnecting each leaves none |
| P7 `p7_wire_check.gd` with `fx/` | a prototype of Decision 10's static check against a fixture: an `@abstract` base with four signals, a listener with seven handlers, a `FxWiring.wire_listener(listener, owner)` | Passed: a handler taking a global base class of the signal's record type; a typed array of the same element. Failed, one line each: a wrong record type ("FxRecChild is not assignable to FxOther"), a wrong count ("2 handler args for 1 signal args"), the inner-class trap ("signal argument class 'RefCounted' is not a global class_name": both sides reflect as `RefCounted`), a wrong typed array, and a signal declared only on the concrete owner ("not declared on the parameter's type FxOwnerBase"). 5 found, 5 planted |
| P8 `p8_misc.gd` | a bound lambda; `hero_hands_view.gd` | `lambda.bind(3).get_method()` is `<anonymous lambda>`: refused by `defer`. Decision 11's `HeroHandsView` parses; its 7 signals list in order |
| P9 `p9_enum_reflect.gd` | an enum-typed signal argument and handlers | An enum argument reflects as `TYPE_INT` with `class_name` `"FxEnumProbe.Kind"`; a plain `int` handler as `TYPE_INT` with `class_name` `""` |

Also used: the reviewer's probe in `review/` (inner classes reflect as their native base).
Not measured: cost on the reference machine; record arguments built per call; release builds.

## Decision Makers

The coordinating agent of the architecture work, and the agent who wrote this record (the
lead-programmer role). The owner has delegated design and technical decisions to the agents and
may overrule any of them. The coordinator ruled the design readings marked R97. Reviews are listed
in the Review record.

## Summary

Every announcement is a typed, past-tense signal declared on the narrowest base its listeners are
typed on; there is no event bus. Only App connects, at Boot, with no flags, in one fixed wiring
order, which is the order listeners run in. A handler records into its own module's private state
or defers a named method to the one `Deferrer`; it never commands, asks, emits or awaits, and
presentation only records. An answer runs at the drain FrameLoop makes after the phase of the
announcement, never inside the announcing step, and re-reads every bearer it names before it acts;
this settles Heroes and party rule 19 and Conditions rule 21. Owners announce in bursts, each after
their own state is final; the catalogue in the Appendix lists every announcement, its listeners
and what each answer may emit, and a wiring test checks the wires and the types against it.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (signals, `Callable`, object lifetime, reflection, the engine's deferred flush) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (4.5 to 4.7 are past the model's knowledge, `VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md` (`@abstract`, 4.5), `deprecated-apis.md` (callable `connect`; typed connections), `current-best-practices.md` (lambdas, `@abstract`). No module file covers signals, connection order, `ConnectFlags`, reflection of argument types, the call-stack limit or the deferred flush: NOT SOURCEABLE there, so each is probed. The 4.7.2 class reference (`--doctool`) was searched for `Signal`, `Callable`, `Object.get_incoming_connections`, `get_signal_connection_list`, `ConnectFlags`, `max_call_stack` |
| **Post-Cutoff APIs Used** | `@abstract` classes (4.5): signals on an `@abstract` base heard through a base-typed variable (P1f), a view base parsed (P8). Nothing else newer than 4.4 |
| **Avoided** | `CONNECT_DEFERRED`, `call_deferred`, `set_deferred` (P3); every connect flag; string `connect` and `emit_signal`; lambdas as handlers or answers (P4, P8); `await` on a signal in game code; `CONNECT_DEFAULT`, which does not exist (P5); inner classes and untyped objects as signal arguments (P7) |
| **Verification Required** | On every engine upgrade: P1, P1b, P3, P5, P7, P9 again. On the reference machine: P2's costs |

> Knowledge Risk is HIGH. This record must be validated again if the project moves to another
> engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0004, ADR-0005 |
| **Enables** | Every module that announces or listens, and the records that own a signal's final shape or a listener's side: ADR-0008 (`area_left`), ADR-0009 (Input's signals), ADR-0010 (Movement's signals, the strike's reply path, pushes), ADR-0011 (the kit; bound by Decision 5), ADR-0012 (`sound_requested`), ADR-0015 (`options_changed`, its listeners), ADR-0017 (the keeper's `mode_changed` wire), ADR-0018 (the views' signals and bursts) |
| **Blocks** | The `Deferrer` story; every story whose module emits or connects; App's wiring and `app_wiring_test.gd` |
| **Ordering Note** | ADR-0004 (Proposed, as amended after its review) fixes WHEN drains happen; this record fixes what may be deferred, the `Deferrer`'s rules and the reading of "the change in hand". ADR-0005 (Proposed) owns Boot stages, injection and `teardown()`. **The reply path asked of ADR-0010 is met** by its Decision 11: `StrikeIssuer.answered(answer)`, one call per strike, which only records |

## Context

### Problem Statement

Thirteen design documents name announcements, their fixed orders, and listeners that "act" when
they hear them. Heroes and party rule 19 and Conditions rule 21 add that a listener's call "waits
until the change in hand has finished and announced, and then runs", in the order made. Godot calls
listeners at once and in order, but nothing in the engine stops a listener acting inside another
system's announcement, checks a handler's types before the first emit, or says when "later" is.
Heroes and party's open question asks the technical director, in an architecture decision record,
whether the engine can "hold back a listener's calls until the change in hand is done".

### Current State and Constraints

No game code exists. The architecture frames this in § 7 and § 13.4; ADR-0004 places the drains
(`FrameLoop` the only `_process`) and leaves "the change in hand" here; ADR-0005 has no autoloads,
App as the one composition root, the wiring at stage 11, and fakes by narrow `@abstract` base, so a
signal a listener needs is declared on that base (LP-S1).

### Requirements

- Every announcement in a design document has one declaring base, one past-tense signal, typed
  arguments, a place in its owner's order and a known list of listeners.
- An answer never runs inside the announcement that caused it, and answers run in the order made.
- Removing presentation changes no outcome (Combat presentation rule 2).
- Every breach of these is caught by a test or a CI check a programmer can run.

## Decision

### Decision 1: four kinds of message; no bus

| Kind | Form | Who may send it |
|---|---|---|
| **Command** | A direct call on the owner's method, through the narrow base the caller holds | A step, or a drained answer; never a handler |
| **Query** | A direct call returning a value or filling an `out` record | Anyone, handlers included |
| **Announcement** | A typed, past-tense signal on the owner's narrowest base (Decision 2) | The owner, in a burst (Decision 6) |
| **Answer** | `_deferrer.defer(named_method)`; runs at the next drain point (Decision 7) | A handler in a module that holds the `Deferrer` |

A **directed tell** (a design document's "tells" aimed at one receiver: the issuer of a strike,
the owner of a pushed body, Input when a letter board opens) is not an announcement. It is a return
value, an `out` record, or a command on an interface the receiver handed over at Boot, made inside a
step. **One exception is kept**: ADR-0004's `asker_told(asker: ModeAsker, ...)`, a signal every
asking module hears and filters by `is_same` on its own token. It is safe because its listeners
only record or defer (Decision 5), like any other listener; it is a signal so that Game flow need
hold no reference to its askers.

**No global event bus.** A bus hides who owns a fact and loses the owners' fixed orders; a signal on
its owner keeps them, because emission is synchronous (P1a).

### Decision 2: where a signal is declared, its name and its arguments

- On the **narrowest base its listeners are typed on** (§ 16 principle 10): `ModeRequests`,
  `PartyStats`, `HeroHandsView`, `StrikeSink`, `ConditionsView`, `RosterView`, `CreaturesView`,
  `PartyBodyView`, `InputActions`, `SoundRequests`, `Text`, and `Deferrer` for `overflowed`. The owner inherits and emits them (P1f); the
  base's fake emits the same. A signal no narrow reader needs stays on the concrete owner.
- **Past-tense names, unique** across bases a module may hold together (Hero actions' `act_began`,
  Creature behaviour's `tell_began`).
- **Every argument type is a built-in type, an enum of a global class, or a global `class_name`.**
  Never an inner class, an untyped `Object`, a bare `RefCounted`, a `Dictionary` or an untyped
  `Array`: reflection reports an inner class as its native base (P7), so no check could
  tell two of them apart. The wire check (Decision 10) fails any object argument whose reported class
  is not in the global class list, which is how an inner class or a bare `RefCounted` shows.
- A record announced is made once per event, before the emit; **no listener may change it**.
- A hero is its slot, `int` 0 to 3. A creature or any bearer is a `BearerId` (§ 13.5).

### Decision 3: who connects, how and when

- **Only App connects**: `src/app/wiring.gd`, one `wire_<module>` function per listening module,
  called from Boot stage 11 (`Wiring.wire_<module>()`, ADR-0005 Decision 9) in the wiring order of
  Decision 4. No code in `src/` outside `src/app/` calls `.connect(` on a game signal (CI grep, no
  exemption: the kit connects nothing itself, ADR-0011).
- **Game flow connects nothing either**: App wires `Deferrer.overflowed` to
  `GameFlow._on_overflowed()` in `wire_game_flow` (ADR-0004 Key Interfaces).
- **No flags**: `signal.connect(handler)`. `CONNECT_` must not appear in `src/` (CI grep).
- **Handlers are named methods** `_on_<signal>`; never a lambda. One connection per signal and
  handler (P1h: a second is an engine error, which fails the run).
- **No connect after Boot.** **Disconnect after Boot** only in `teardown()`, or by a module's own
  answer (never its handler) disconnecting its own handler: a one-shot listener such as ADR-0007's
  `src/app/data_report_notice.gd`, whose `_post_report` disconnects itself and posts. Never another
  object's connection, never `CONNECT_ONE_SHOT`. The wiring test checks the catalogue at the end of
  Boot, before frame 1.
- **Lifetime**: a connection does not keep a listener alive (P1i); App holds every module until
  quit (ADR-0005 Decisions 5 and 10), and the wiring test counts connections against the catalogue.
- **Teardown**: each listening module's `teardown()` (ADR-0005 Decision 10) disconnects every
  connection made to it, `for c in get_incoming_connections(): (c["signal"] as Signal).disconnect(c["callable"])`
  (P6), which are exactly the ones App made for it, and clears its queues and stored callables.

**Assumed of ADR-0005** (read, Decisions 3, 5, 9, 10): a listener receives each owner as its narrow
base before stage 11; App builds and holds every module until quit; owners are refilled in place, so
a wire made at Boot stays valid; `teardown()` exists on every module with a connection or stored
callable, called by App in reverse Boot order and by tests in `after_each`; the `Deferrer` is
injected into each holder and kept in a field `_deferrer`.

### Decision 4: listener order is connection order; one wiring order

Godot 4.7.2 calls listeners in connection order, stably (P1a). The reference does not promise it
(TD A6), so `app_wiring_test.gd` pins it (Validation 9). **The wiring order** is App's order of
`wire_<module>` calls, the frame order of each module's first step, play before presentation:

1 Game flow, 2 Input, 3 Hero actions, 4 Creature behaviour, 5 Conditions, 6 Movement, 6a the party view keeper (ADR-0017), 7 Hits,
8 Heroes and party, 9 the roster, 10 World structure (the parts' owner, system 14, when it is written, is wired straight after it), 11 Save and load, 12 Settings (steps in `f2_input` and `f7_between`), 12a App's options handout (ADR-0015), 13 App's
data report notice (debug builds only, ADR-0007), 13a App's settings notice (every build, ADR-0015); 14 the kit, 15 HUD, 16 Figures (ADR-0014; its F6 step
runs after HUD's), 17 Combat presentation, 18 Sound, 19 the render bridge.

Inside one `wire_<module>`, wires follow the order the owner's signals are declared. The
catalogue's listener column (Appendix) is written in this order everywhere. It decides only the
order in which answers deferred from one emission run. No outcome may depend on the order in which
presentation records.

**`creature_died` is sound in this order.** Creature behaviour's answer runs first and removes the
creature's mind; Conditions' answer then ends its conditions and emits `ended` and `mark_lost`;
`mark_lost`'s Creature behaviour answer then runs in the same drain, re-reads the bearer, finds it
dead and does nothing (Decision 5's bearer rule). Either order gives the same state.

### Decision 5: what a handler and an answer may do

A handler does one or both of:

- **Record**: write its own module's private state, such that no value any other module can read by
  query changes. The module's own step uses it later (Hits records a landing in `w4_bodies` and
  charges it in `w4_landings`; HUD records for its `present`). **One named form**: App's
  `OptionsHandout._on_options_changed` calls an owner's `set_options`, which only stores for that
  owner's next step (no signal, no engine call); it records (ruling 24, ADR-0015 Decision 8).
- **Defer**: `_deferrer.defer(_answer)` or `_deferrer.defer(_answer.bind(args))`.

A handler must never call a command (its own owner's included), a Game flow request (`request`,
`request_loading`, `leave`, `swap`, `next_phase`, `choose` on `ModeChoices`), `emit`, `await`,
`call_deferred`, `set_deferred`, or draw from a chance stream; it may call queries. "Acted on when
announced" (Hero actions rule 29) means deferred, made at the same phase's drain, in the same
frame. A **CI text check** over every `func _on_` body in `src/` fails on `.emit(`, `await`,
`call_deferred`, `set_deferred`, `request(`, `request_loading(`, `leave(`, `swap(`, `next_phase(`,
`choose(`, `next_float(`, `next_int(`. It cannot see a command called through a helper method, a
command whose name is not in the list, or a write into another module's record through a reference;
Validation 6 (purity) covers commands on owners, and review the rest.

**The bearer rule** (every answer): an answer re-reads, by query, every bearer it was bound to, and
does nothing, logged at `info`, if that bearer is no longer alive, present or Standing as the answer
requires. A creature killed, a hero Down, or a bearer unloaded before the drain is ordinary. The
rule rests on an **invariant of `BearerId` and the roster** (§ 13.5): a creature number is never
given to a second creature within one place visit, creatures made in play included. The roster's
test `roster_bearer_id_test.gd` pins it: kill, unload and make creatures in play in one visit, and
no number is handed out twice. This is an ask of the roster's story and of architecture § 13.5.
ADR-0003 stays the rule for saved identity only.

**Presentation only reads** (§ 16 principle 6, Combat presentation rules 1, 2): the kit's
presentation half, HUD, Figures, Combat presentation, Sound's listening side and the render bridge hold no
`Deferrer` and only record. The kit and the HUD announce nothing: no signal of theirs is in the
catalogue (ADR-0011). Sound's one signal is `sound_requested` (below). In `f6_present` they may read anything and call only `ModeRequests.slow`
(Combat presentation rule 48), `SoundRequests` and `VibrationRequests.vibrate` (ADR-0004), and draw only from presentation streams. F6's
step order puts Combat presentation's `present` before Sound's (ADR-0004 Decision 2, as amended), so
a sound it asks for is heard in the frame of its event (Combat presentation rule 3). This binds
ADR-0011's kit and HUD.

**F7**: a module only records in `f7_between` (a save written or failed, `closing_began`'s work);
its own `f0_modes` or later step acts on it next frame (ADR-0004 Decision 1: F7 announces nothing a
screen shows). The one named exception is ADR-0004's last `f7_between` step, `App.close_if_asked`,
which calls `teardown()` and then `quit()`.

**Faults fail tests**: the test logger (`RecordingLogSink`) fails the test on any fault it did not
expect. A refused command or a refused `defer` is a fault, never silence.

### Decision 6: how an owner announces: bursts

- **A burst** is one contiguous run of one owner's own emits. Before a burst the owner's state is
  final for everything the burst announces. The owner sets `_announcing` around the burst only;
  `is_announcing()` returns it (tests and debug asserts only).
- **A change may be a sequence of (state final, burst) pairs.** Calls into other owners happen only
  between bursts, never while `_announcing` is set. A listener of owner X's burst that queries X sees
  X's state for that burst; querying another owner, it sees that owner's own current state.
- **Re-entry**: every command of an announcing owner first checks `_announcing`; if set, it records
  one fault naming owner and command, changes nothing and returns its neutral answer (`false`, `0` or
  nothing). The engine has no usable guard (P1b). Owners whose commands may be **called back between
  their bursts**, and by what:

| Owner | Calls out between its bursts | May be called back between bursts |
|---|---|---|
| Hits (`strike`) | `PartyPools.change_health` and `change_mana`, the roster's harm, a push to the body's owner, the reply to the issuer | Nothing on `StrikeSink`: **`strike` while a strike is in progress on the same sink is refused** with one fault (a separate `_striking` flag, set from entry to return, the reply included). A riposte is an answer and is deferred |
| Hero actions (a release) | `PartyPools.spend_mana`, `StrikeSink.strike`, `ConditionLayer.lay` | Its `StrikeIssuer.answered` adapter, which only records |
| Creature behaviour (a release) | `StrikeSink.strike`, `ConditionLayer.lay` | Its `StrikeIssuer.answered` adapter, which only records |
| Conditions (`lay`, ticks, ends) | `PartyStats.apply` (modifiers), `PartyPools.change_mana`, `StrikeSink.strike` (a harm tick) | Its own `answered` adapter during a tick's strike (records); it lays after `strike()` returns and steps its bearers over a list taken at the step's start |
| Heroes and party, the roster, Movement, Game flow | nothing during a change | nothing (leaves) |

- Emission is synchronous (P1a); a failing handler does not stop it (P2).

### Decision 7: when an answer runs (settles Heroes and party rule 19 and Conditions rule 21)

**An answer runs at the next drain point FrameLoop makes, which is the end of the phase in which the
announcement was made (ADR-0004 Decision 1), never inside the announcing step.** Answers from one
emission run in listener order (Decision 4); answers from successive emissions in the order
deferred; answers deferred by an answer join the same drain (Decision 8, rule 4).

Why it meets the rule's words: "the change in hand" is the step during which the announcement was
made. The phase's drain is never early: the change and all its announcements have finished, and
calls "run in the order they were made". Read as "at once after the one call that announced", drains
would run inside steps, at the end of every outermost command: the `begin`/`end` pair the reviews
rejected (TD B3, LP 5), which breaks § 7.3 rule 3, "only FrameLoop drains".

**This answers Heroes and party's open question** ("hold back a listener's calls until the change in
hand is done") **and the architecture's § 19 row 23.** Conditions rule 21 cites rule 19 and has the
same reading.

**F0** (ADR-0004 Decision 3, as amended): `apply_pending`, a drain, `step_loading`, a drain;
`step_loading` faults if `pending()` is not 0. So no answer runs against a world a Loading slice has
refilled in place. A creature unloaded with its place (Conditions rule 16's `gone`, "with no
announcement") reaches recorders only through World structure's `area_left` (ADR-0008 owns it).

**Worked example: a hero goes Down in W2, two systems answer.** Frame N, `w2_creatures`:

```
W2  Creature behaviour's step: creature 5's tell ends; it releases
      StrikeSink.strike(blow)                          Hits: _striking set
        PartyPools.change_health(2, -14, &"blow", answer)  H&P state: health 9 -> 0, Down
          H&P burst: health_changed(2, 9, 0, -9, &"blow")   HUD R
                     band_changed(2, 1, 3)                  HUD R, 31 R
                     hero_down(2, &"blow")                  Hero actions D _down_hand.bind(2)
                                                            Conditions D _end_passing.bind(2)
                                                            HUD R, 31 R
        no staggered: a receiver that went down from the blow is not staggered (Hits rule 21)
        Hits burst: strike_resolved(report)            Conditions D _wake.bind(report); 31 R
        StrikeIssuer.answered: Creature behaviour records the hits (ADR-0010 Decision 11)
      strike() returns; nothing to lay on a Down hero (Conditions check 2, cannot bear)
      creature 9 releases in the same W2: is_down(2) is true, so it is touched for 0 (Hits rule 27)
    [drain after W2]   _down_hand(2), _end_passing(2), _wake(report), in that order
      Hero actions: re-reads slot 2 (Down, as required); hand -> Down; burst act_broken, hand_changed
      Conditions: re-reads slot 2; passing conditions end; burst ended(..., &"down"), mark_lost(...)
      Conditions._wake: no harmed bearer is asleep; nothing
W3  Conditions' step: slot 2 has no passing condition to tick
F5  H&P end_frame: if nobody is Standing, party_down; Game flow defers its Defeat request [drain]
F6  HUD and 31 present: every announcement above is in frame N's picture (HUD rule 3)
```

**The sleeper (settled, ruling R97).** Conditions ends Asleep as an answer to `strike_resolved`
(rule 16, `woken`), and a sleeping bearer is open (Creature behaviour rules 33, 38). Blows that land
in the same step are simultaneous: every one finds the sleeper asleep, and it wakes at that step's
drain. Both cases: two heroes' releases in one `w1_heroes` against one sleeping creature, and two
creature blows in one `w2_creatures` against a sleeping hero. Validation 13 pins it.

### Decision 8: the Deferrer's rules

`Deferrer` (`src/core/frame/deferrer.gd`) is made at Boot stage 2, after the data, owned by `FrameLoop`, injected
into every holder. § 7.3's nine rules, decided where § 7.3 leaves room (P4 ran this text):

| # | Rule | Decided here |
|---|---|---|
| 1 | One `Deferrer`; each holder's `_deferrer` is `FrameLoop.deferrer()` | Holders: Game flow, Heroes and party, Movement, Hero actions, Hits, Conditions, Creature behaviour, the roster, World structure, Save and load, `src/app/settings_notice.gd` (ADR-0015, the same shape), and `src/app/data_report_notice.gd` (ADR-0007: its handler sets `_posted` and defers `_post_report`, which Decision 5 allows; the answer calls the kit's `Notices.post`, a command, as answers may). Presentation never |
| 2 | `defer` always queues; named methods only | Refused, one fault, nothing queued: `is_null()`, empty `get_method()`, or one beginning with `<` (a lambda, bound or not: P4, P8). A named method's `bind()` is allowed. The fault names the target's script path or class and the method |
| 3 | Only `FrameLoop` drains, at ADR-0004's points | CI grep in `src/` only: `.drain(` and `.enter_phase(` outside `src/core/frame/`. Tests may drain a `Deferrer` they built |
| 4 | FIFO; calls queued during a drain join it | One loop by index over the growing queue, then clear. `drain()` during a drain: one fault, returns |
| 5 | More than `deferred_calls_max` (data, 1,000) calls in one drain | **One path in every build, no build flag.** The drain stops, **drops the rest**, logs a fault (which fails any test, through the test logger) and emits `overflowed(last_method: StringName, dropped: int)`. `GameFlow._on_overflowed()` only records; its next F0 treats it as a failed leave task (ADR-0004 Decision 4). The rest of that frame, to F6, runs on the state as it is; that is accepted for one frame |
| 6 | A call whose target was freed is skipped and logged | Targets are modules App holds, so in play this is a bug: logged as a fault. A bearer gone before the drain is the bearer rule's, not this one's (Decision 5) |
| 7 | Queue empty at the start of `f6_present`; `defer` in `f6_present` or `f7_between` is a fault | `enter_phase` takes a name in `FrameLoop.PHASES` or `&"boot"` (before frame 1); any other is one fault. A non-empty queue at `f6_present` is one fault |
| 8 | An answer never runs inside an emission | Per owner, with `is_announcing()` |
| 9 | Hero down mid-strike: the strike's bursts, the issuer's lay, then the answers | Integration; Decision 7's example is its script |

**What bounds a drain** is not the cap: it is that the **defer graph is acyclic**. Its nodes are
signals; an edge runs from a signal to each signal that one of its deferring listeners' answers can
emit (Appendix, second block). The longest chain today is three: `strike_resolved` to Conditions'
`_wake` to `mark_lost` to Hero actions' or Creature behaviour's answer, whose signals have only
recording listeners. `app_wiring_test.gd` checks the graph acyclic from the catalogue (Validation
9). The cap only detects a bug.

**One self-edge is exempt by name: `asker_told -> asker_told`.** Every answer that makes a Game flow
request can emit `asker_told` inside `request` (a displaced asker is told in the same frame), and an
asker's answer to `asker_told` may ask again. That chain is bounded by request priority, per
ADR-0004's states table, Displaced row: "a request accepted this frame is displaced only by a
request of higher priority accepted later in the same frame; its asker is told `displaced` once. A
request not above the one pending is refused in its `RequestAnswer`, never told as a `displaced`
event." So each `displaced` needs a strictly higher pending priority, and a re-ask chain in one
frame is at most as long as the number of priority levels. The acyclic check skips that one edge
for this reason and no other; Validation 17 tests it.

### Decision 9: the engine's own deferral is not used

`CONNECT_DEFERRED` and `call_deferred` run after `FrameLoop._process` returns, after F7 (P3; ADR-0004
P10 agrees), outside every phase: a change made there misses F5's count and F6's picture. They are
banned in `src/` outside `src/core/frame/` and `src/app/` (ADR-0004 Guideline 4's grep).

### Decision 10: the static wire check

The engine checks a handler's arity and types only at emit, and prints `ERROR: Error calling from
signal` (P1g, P2). `tests/run.sh` now exits 3 on that line, on `Stack underflow`, `Stack overflow`
and `ObjectDB instances were leaked` (commit `b633b1a`; `tests/support/selfcheck.sh` has fixtures
for the first and the last; Validation 15). The
check before any emit is in `app_wiring_test.gd`, prototyped as P7:

1. **Matching a signal to its owner.** Each `wire_<module>` stores its arguments in a test seam,
   `Wiring.wired_with(method) -> Array`. For each wire method the test reads its parameters from
   `get_script_method_list()`; each must be typed on a global class. For each argument object it
   reads the parameter class's script's `get_script_signal_list()` (the signals declared on the
   narrow base), then every connection on the object (`get_signal_list()`,
   `get_signal_connection_list()`) whose callable targets another argument of the same call.
2. Each such connection must have: flags 0; a signal declared on the parameter's class; a handler
   that is a method of the listener's script; as many handler parameters as signal arguments
   (script list and `Callable.get_argument_count()`).
3. **Assignable**, per argument: the same `type`; for an object, both classes global, and walking
   the signal class's chain of global bases (`ProjectSettings.get_global_class_list()`, field
   `base`) reaches the handler's class; for a typed array, the same element class, global; for an
   `int` that is an enum (P9: `class_name` `"Owner.Enum"`), the handler's must be the same enum. An
   object reported as `RefCounted` or another native class is a failure: an inner class or an
   untyped object.
4. The catalogue rows (Appendix) and the wires must match one to one, in the wiring order. Each row
   carries a build marker, `all` or `debug`: in a debug build every row must be wired; in a release
   build the `debug` rows must not be. A signal with listeners of both builds has one row per
   build; the wiring-order check merges a signal's rows across the build column before comparing
   the order.

### Decision 11: owners' orders, interleavings and directed tells

The Appendix lists every signal: base, typed arguments, phase, listeners in wiring order with R or
D, and, for each D, what its answer may emit. Orders inside one burst are the documents'; where a
document states none, this record proposes one (marked "proposal").

- **Game flow** (rule 20): `mode_changed`, `level_changed` only if changed, `top_changed`; a phase
  change gives `mode_changed`, `top_changed`. `asker_told`, `closing_began` are bursts of their own.
- **Heroes and party** (rule 19): `attribute_raised`, `stat_changed` (lowest tier first),
  `health_changed` or `mana_changed`, `band_changed`, `hero_down` or `hero_raised`; nothing when
  nothing changed; `party_down` in its own burst at `f5_end_frame`; `party_ready` when building ends.
- **Hero actions, a release** (rule 28 with Hits rule 26): (1) `spend_mana` if the act costs mana
  (H&P's burst); (2) `strike` (Hits' and the receivers' bursts; the answer recorded); (3) after it
  returns, the lays the recorded hits carry (Conditions' bursts); (4) its own state final, then one burst:
  `act_released` (now knowing `whiffed`), `hand_changed`, `hero_ready`, `up_changed`. A press that
  begins an act: one burst `act_began`, `hand_changed`, `up_changed`.
- **Hits, one strike**: for each hit in Hits' order: the receiver's harm call (H&P's or the roster's
  burst), then Hits' burst `staggered(receiver)` if staggered (never for a receiver that went down
  or died of the blow, Hits rule 21); a push to the body's owner. After every hit: Hits' burst
  `strike_resolved`, or `whiffed` if nothing was touched. Then `StrikeIssuer.answered`, which records.
- **Conditions** (rule 21): a lay calls `PartyStats.apply` first (H&P's burst, or its refusal), then
  makes its state final and bursts: `laid`, `renewed`, `replaced` or `not_laid`, then
  `mark_gained` or `mark_lost`, then `face_changed` (proposal). Nothing while building (rule 25).
  On a dead creature or a Down hero: `cannot bear`, neutral, no fault, nothing told (check 2).
- **The roster** (rule 23): `creature_harmed`, then `hurt_state_changed` if it changed or
  `creature_died` if it died (never both), then `read_ended` if a read was up (rule 18: "at once if
  it dies"; proposal for its place in the burst). `read_began` and `read_ended` otherwise come
  from the roster's read step, last in `w4_bodies` (ADR-0004).
- **Creature behaviour** (rule 39 states none; proposal, for its owner): `mind_changed`, `cried`,
  the act's (`tell_began`, `aim_locked`, `tell_released` or `tell_broken`), `creature_hand_changed`,
  `open_began` or `open_ended`, `gave_up`. A release is shaped like Hero actions': strike, reply,
  then its burst.
- **Movement**: one burst per body move, in ADR-0010 Decision 3 step 5's order.

**Directed tells (calls, not signals)**: Hits rule 26's list of hits to the issuer,
`StrikeIssuer.answered(answer)` carried on the `Strike`, once per strike after `strike_resolved` or
`whiffed`: inside `strike()`, or in `w4_shots` for a shot; it only records (ADR-0010 Decision 11).
A shot's lays therefore wait for the issuer's next step. `PushSink.push(bearer, direction, speed)`,
recorded for `w4_bodies` (ADR-0010 Decision 11); Movement's burst order is ADR-0010 Decision 3
step 5; a letter board opened
or closed, from the kit to Input in `f2_input` (ADR-0009, ADR-0011).

**Input** (ADR-0009 Decision 3 step 6): `InputSystem.read_input` in `f2_input` emits, in this
order, `context_changed`, `focus_lost`, `focus_regained`, `controller_lost`, `controller_returned`,
`system_menu_pressed`, `input_arrived_after_loss`, `device_changed`, `capture_ended`,
`bindings_changed`. Input itself only records (`_on_top_changed` keeps `top.context`) and holds no
`Deferrer`.

**Sound** (ADR-0012): `SoundRequests.sound_requested(announced: SoundAnnouncement)`, one burst in
Sound's step in `f6_present`, recording listeners only. Sound records `top_changed` (it keeps
`base_mode_id`), `focus_lost` and `focus_regained`, and reads `ClockView` in its step.

**World structure** (ADR-0008 Decision 8): `area_left` in F0, `LeavePlaceTask` slice 2, between
the collect and the free, played places only. Its answers run at the drain after `step_loading`
and announce nothing: Creature behaviour stops the place's creatures' thinking and removes their
bodies and stat bearers; Conditions drops its creature bearers' conditions; Hits spends the
place's shots; the roster drops its creatures' records (ADR-0008 Decision 8, ADR-0018 Decision 12).
They are bound to the place, not to a bearer, so the bearer rule does not make them no-ops. The
wiring order runs the roster's answer last, so an answer that reads the roster's list of the
place's creatures still finds it; ADR-0008 relies on no other order. A listener that must announce on it needs ADR-0008 amended first.
Its other signals are announced in F0 by its loading tasks (ADR-0008 Decision 4): `place_change_began`
(slice 1; Creature population, 47, will move followers in its answer), `cell_unloaded`,
`cell_loaded`, `place_loaded` (the render bridge records it and points the sun in its own F6 step;
App wires it at stage 11 with every other wire, at wiring place 19: that the bridge is built at
stage 10 (b), before the world, troubles no rule here, as every wire is made once both exist).
World structure hears `level_changed` and `closing_began` (R) and `top_changed` (D, a re-asked
Crossing). `WorldState` and `WorldStructure` own their signals as concrete classes: no narrow
reader needs a fake of either (tests use the real store and a test place; Decision 2). The type of
`loaded`'s `report` is ADR-0003's `LoadResult` (empty after `clear()`).

**Figures** (ADR-0014) records `area_left` and frees its figures in its own F6 step of the same
frame. A place's creatures are made only by its loading task in F0, which Figures follows with its
own `figures_task`, and their bodies are removed only on `area_left` (roster rule on death: "the
body lies where it fell until the place is unloaded"). So no designed rule makes or removes a
creature in play, and the roster announces neither today: `creature_died` is a death, the body stays.
**Reserved**: `RosterView.creature_made(creature: BearerId, kind_id: StringName)` and
`RosterView.creature_removed(creature: BearerId)`, Figures R, get rows when a record (Creature
population, 47) lets a creature be made or removed in play; a removal on `area_left` is never
also announced as `creature_removed`.

**Announcements owned by later records**: `area_entered` (ADR-0008); Rest shrines' "the party has rested"
(Conditions rule 19; system 15, not designed: Conditions will defer its ends, Heroes and party
likely too); Creature population's (47) and Onboarding's (41) listening.

### Architecture Diagram

```
Boot stage 11      Wiring.wire_<module>(), one per module, wiring order, no flags; app_wiring_test checks
In a step (phase P):
  owner A: state final -> [burst: _announcing; emit...; clear] -> calls owner B (between bursts)
     listener (wiring order): record | defer(named)     never: command, request, emit, await
  owner B: state final -> [burst] -> returns to A -> A: state final -> [burst]
[drain after P]    Deferrer.drain(): answers FIFO; each re-reads its bearers, then may command,
                   request, and so burst again; answers they defer join this drain
f0_modes           apply_pending [drain] step_loading [drain]  (pending() must be 0 before slices)
f6_present         presentation reads; kit, HUD, Figures, Combat presentation, Sound; defer faults
f7_between         save; modules only record; last, App.close_if_asked (teardown, quit)
(engine idle)      call_deferred / CONNECT_DEFERRED would run here (P3): not used
```

### Key Interfaces

```gdscript
# src/core/frame/deferrer.gd
## Holds answers to announcements until FrameLoop drains them (ADR-0006 Decision 8).
class_name Deferrer extends RefCounted
## Every build: a drain hit deferred_calls_max and dropped the rest. App wires it to
## GameFlow._on_overflowed() (wire_game_flow), which records it.
signal overflowed(last_method: StringName, dropped: int)
## deferred_calls_max comes from data (1,000); logger receives faults and skips. No build flag.
func _init(deferred_calls_max: int, logger: Log) -> void
## Queues a named method (a named method's bind() allowed); never runs it now. Refuses a null
## Callable, an empty method name or a lambda, and any call in f6_present or f7_between: one fault
## each, nothing queued.
func defer(answer: Callable) -> void
## FrameLoop only. FIFO, including calls queued meanwhile; a freed target is skipped with a fault;
## at deferred_calls_max: one fault, the rest dropped, overflowed emitted.
func drain() -> void
## FrameLoop only, before each phase. phase is one of FrameLoop.PHASES; anything else is one
## fault. At f6_present a non-empty queue is one fault.
func enter_phase(phase: StringName) -> void
## Calls waiting. Tests, and the checks at f0_modes and f6_present.
func pending() -> int

# src/gameplay/hero_actions/hero_hands_view.gd (parsed in P8)
## Read-only view of the heroes' hands, and the hands' announcements (Hero actions rule 28).
@abstract class_name HeroHandsView extends RefCounted
signal act_began(slot: int, act_slot: int, act_id: StringName, windup: float)
signal act_released(slot: int, act_id: StringName, fizzled: bool, whiffed: bool, next_length: float)
signal act_broken(slot: int, act_id: StringName, during: StringName, cause: StringName)
signal hand_changed(slot: int, old_state: int, new_state: int, length: float)
signal hero_ready(slot: int)
signal up_changed(slot: int, old_slot: int, cause: StringName)
signal press_refused(button: StringName, slot: int, reason: StringName)
## True only during one burst of this owner's emits. Tests and debug asserts only.
@abstract func is_announcing() -> bool

# Likewise, with is_announcing() and the Appendix's signals:
#   src/gameplay/creatures/creatures_view.gd   @abstract class_name CreaturesView extends RefCounted
#   src/gameplay/roster/roster_view.gd         @abstract class_name RosterView extends RefCounted
#   src/gameplay/movement/party_body_view.gd   @abstract class_name PartyBodyView extends RefCounted
#   ModeRequests (ADR-0004), PartyStats, StrikeSink, ConditionsView (§ 13.4, widened in the Appendix)
# The queries and commands of PartyStats, PartyPools, StrikeSink, ConditionsView, RosterView,
# CreaturesView and HeroHandsView are ADR-0018's; this record owns their signals only.

# src/app/wiring.gd
## Every connection in the game; called once by App at Boot stage 11, in the wiring order.
class_name Wiring extends RefCounted
func wire_hero_actions(hands: HeroActions, party: PartyStats, hits: StrikeSink,
    conditions: ConditionsView) -> void
# ... one wire_<module> per module of Decision 4.
## Test seam: the arguments the named wire method was called with (Decision 10).
func wired_with(method: StringName) -> Array

# In every listening module (ADR-0005 Decision 10):
## Disconnects every connection made to this object (all made by Wiring), and clears this
## module's queues and stored callables. Safe to call twice.
func teardown() -> void:
	for c: Dictionary in get_incoming_connections():
		(c["signal"] as Signal).disconnect(c["callable"])
	_clear_own_queues()   # the module's own; named per module
```

A handler and its answer (Conditions):

```gdscript
func _on_hero_down(slot: int, reason: StringName) -> void:
	_deferrer.defer(_end_passing_on_down.bind(slot))

## Runs at the drain after the phase of the announcement (Decision 7).
func _end_passing_on_down(slot: int) -> void:
	if not _party.is_down(slot):
		_logger.info(&"conditions", "down answer: slot %d no longer Down" % slot)
		return
	...   # state final, then one burst: ended, mark_lost, face_changed
```

Names checked by eye against `Object`, `RefCounted`, `Node`, `Resource`, `CanvasItem`, `Control`:
`defer`, `drain`, `enter_phase`, `pending`, `overflowed`, `teardown`, `is_announcing`, `wired_with`
and the signal names shadow none.

### Implementation Guidelines

1. Announce only through signals on the narrow base (or the owner, if no narrow reader needs them),
   with `signal.emit(...)`; never `emit_signal(` (CI grep).
2. Make state final before each burst; set `_announcing` around the burst only; call other owners
   only between bursts; refuse every command while `_announcing` is set, with one fault.
3. Hits must refuse `strike` while `_striking` is set, with one fault.
4. Only `src/app/wiring.gd` connects game signals; no flags; `CONNECT_` never in `src/` (CI grep).
5. Handlers are `_on_<signal>` and only record or `_deferrer.defer(named)`; the CI text check of
   Decision 5 runs on every push.
6. Every answer re-reads its bearers first and does nothing, logged at `info`, if they no longer
   qualify.
7. Every signal argument type is built-in, a global enum or a global `class_name`.
8. Presentation holds no `Deferrer`; in `f6_present` it calls only `ModeRequests.slow`,
   `SoundRequests` and `VibrationRequests.vibrate`. In `f7_between` modules only record.
9. An announced record is never changed after the emit.
10. Every listening module has `teardown()` as in Key Interfaces.
11. Each owner's story includes Validation 2 to 5; each listener's, Validation 6.

## Alternatives Considered

1. **One global event bus.** Rejected: it hides the owner, makes per-owner orders emit-time
   accidents and, with string events, loses types (§ 7.1).
2. **The engine's own deferral.** Rejected: it runs after F7 (P3), missing F5's count and F6's
   picture, with no cap and no lambda refusal.
3. **Answers at once after the command that announced.** Rejected: drains inside steps break § 7.3
   rule 3 (TD B3, LP 5); R97 settles the one outcome that differs.
4. **Handlers act at once.** Rejected: it breaks rule 19 and nests emissions with no engine guard
   (P1b).
5. **Typed observer interfaces.** Types checked at parse, same cost (P2), but one interface per
   listener kind and our own registration. Rejected: Decision 10's check (P7) gives the same safety.

## Consequences

### Positive

- For any event the Appendix names base, signal, arguments, phase, listeners and answers' emits.
- Answers run at named points, in a known order, inside the frame; HUD rule 3 holds.
- Every rule has a test or a CI check; a drain is bounded by an acyclic graph, checked.

### Negative

- Every answer is a named method plus a one-line handler, and re-reads its bearers.
- Same-step blows all find a sleeper asleep (R97, accepted).
- The wiring test does reflection work the engine does not.

### Neutral (departures from the architecture document, for its owner)

- § 7.2's `CONNECT_DEFAULT` becomes "no flag".
- § 7.3 rule 5's "stops with a fault" becomes "stops, drops the rest, faults, ends play next F0"
  (Decision 8).
- § 13.5: the `BearerId` invariant of Decision 5 (asked of § 13.5 and the roster's story).
- § 13.4: `ConditionsView`'s arguments widen; `HeroHandsView`, `CreaturesView`, `RosterView`,
  `PartyBodyView` carry signals; `Deferrer.overflowed` is new.
- § 7.4 (a): `act_released` comes after the strike (it carries `whiffed`), not before.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| An engine upgrade changes listener order or the emission snapshot | Validation 9(a, b); P1 rerun | Owners call listeners from an ordered list for signals with more than one deferring listener |
| Reflection changes, so the wire check passes a wrong type | P7's planted faults rerun on upgrade | `run.sh` still fails on `Error calling from signal` at the first emit in any test |
| A handler commands another owner through a helper | Validation 6; the CI text check cannot see it | Review of `_on_` bodies |
| A drain hits the cap | A fault (tests fail) and `overflowed`; Game flow ends play at the next F0 in every build; the rest of that frame runs as it is | It is a bug in the defer graph; Validation 9(e) should have caught the cycle |
| An answer acts on a bearer that changed | Validation 12 | The bearer rule; the answer is a no-op |
| § 13.4 and this record drift until the architecture is amended | A story parses against two signatures | This record's Appendix is the newer word for signals |
| Per-emit cost grows with record arguments | ADR-0013's profile | Plain-value arguments on the hottest signals |

## GDD Requirements Addressed

| Requirement | GDD rule | How this record satisfies it |
|---|---|---|
| TR-party-014 | heroes-and-party.md rule 19 and its open question | Nine signals on `PartyStats` in rule 19's order, one burst per change (Decisions 6, 11); a listener's call waits until the phase's drain and runs in order (Decisions 7, 8); Decision 7 answers the open question |
| TR-actions-016 | hero-actions.md rules 28, 29 | Seven signals on `HeroHandsView`; a release's order with the strike written out (Decision 11); staggers, marks and Down answered at the same phase's drain (Decisions 5, 7) |
| TR-hits-016 | hits-damage-and-defence.md rule 26 | `staggered`, `strike_resolved`, `whiffed` on `StrikeSink`, per hit and per strike; the reply and the push are directed tells (Decisions 1, 11) |
| TR-conditions-011 | conditions.md rule 21 | Nine signals on `ConditionsView` with rule 21's fields; nothing while building; calls deferred FIFO under rule 19's reading (Decisions 7, 8, 11) |
| TR-behaviour-016 | creature-behaviour.md rule 39 | Ten signals on `CreaturesView`, order proposed to the owner (Decision 11) |
| TR-roster-013 | creature-roster-and-threat-reading.md rule 23 | Seven signals on `RosterView`; the roster order of Conditions rule 24 is a query (Decision 11) |
| TR-flow-014 | game-flow.md rule 20 | ADR-0004's signals on `ModeRequests` in rule 20's order; listeners, record or defer, and their order fixed here (Decisions 4, 11) |
| TR-feedback-001 | combat-presentation-and-feedback.md rules 1, 2 | Presentation holds no `Deferrer`, only records, and calls only `slow`, `SoundRequests` and `vibrate` in F6 (Decision 5); Validation 14 |

## Performance Implications

- **CPU**: one emit to 4 listeners 0.75 µs, to 16 2.6 µs; one answer 0.72 µs; an empty drain
  0.21 µs, eleven drains a frame about 2.3 µs (two in `f0_modes`, one after each of nine phases) (MEASURED, container CPU, plain arguments). A busy
  fight frame of about 60 bursts to about 4 listeners and 20 answers: about 0.06 ms (GUESSED from
  those). The `_announcing` and `_striking` checks: one `bool` each per command (not measured).
- **Memory**: one reused queue; one record per event that carries one; `bind()` arguments until drained.
- **Load Time**: a few hundred `connect` calls at stage 11 (not measured).
- **Network**: none.

## Migration Plan

None: no code exists yet. In order:

1. `Deferrer` with Validation 1 (P4's prototype, kept at `prototypes/adr-probes/adr-0006/`, is a starting point).
2. `src/app/wiring.gd` and `app_wiring_test.gd`, empty, with the order and static checks of
   Decision 10, seeded by the P7 probe and its fixtures, kept under
   `prototypes/adr-probes/adr-0006/`. **The first wiring story turns the Appendix into a typed `const`
   table under `src/app/` (`wiring_catalogue.gd`) that `app_wiring_test.gd` reads**: every row
   wired, no wire without a row, the build marker, the wiring order, the types, the defer graph
   acyclic. From then the
   file is the source and the Appendix becomes a pointer to it.
3. Each owner's first story adds its rows and its Validation 2 to 5 tests.

**Rollback plan**: if Decision 7's reading is overruled, Hits calls a "took harm" command on
`ConditionLayer` inside the strike (bound at Boot, § 3.3); the `Deferrer` and drains stay.

## Validation Criteria

Unit tests (the project's runner, no tree):

1. `Deferrer`: rules 2, 4, 5, 6, 7 as Decision 8 states them: a lambda and a bound lambda refused;
   a named method's `bind` queued; after the cap one fault, the dropped count, `overflowed` emitted
   (one path, no build flag); a re-entrant `drain` refused; `enter_phase(&"f6_presnt")` one fault.
2. Per owner (Game flow, Heroes and party, Hero actions, Hits, Conditions, Creature behaviour, the
   roster, Movement): a recording listener on every signal; each change in the document gives
   exactly its bursts in Decision 11's order, and none when nothing changed.
3. Per owner: a handler calling one of the owner's commands during a burst: one fault, no change.
4. **Between bursts**: after `strike()` returns, the issuer lays from its recorded answer
   (Conditions' `lay` succeeds, `is_announcing()` false on Hits, H&P and Conditions); a `strike`
   called from inside `answered` is refused with one fault (`_striking`); a hit's `staggered` listener querying the
   roster sees that hit's harm and not the next hit's.
5. Per owner: `is_announcing()` true inside a handler, false before and after the burst; an answer
   checking it when drained sees false (rule 8).
6. Purity, per listening module: each `_on_` handler called with fixture values, every owner faked
   (`FakeParty`, `RecordingStrikeSink`, `RecordingConditionLayer`, `RecordingModeRequests`, fakes of
   the new views): no command or request recorded on any fake.
7. Presentation modules are built without a `Deferrer` and pass 6.
8. The CI greps and the `_on_` text check fail on a planted breach of each (a fixture outside
   `src/`).

Integration tests (in the tree, `tests/run.sh`):

9. `app_wiring_test.gd` after Boot: (a) three recording listeners run in connection order; (b) every
   signal's `get_connections()` follows the wiring order; (c) Decision 10's checks 1 to 4 against the
   catalogue, reading each row's build marker and merging a signal's rows across it before the
   order is compared; (d) every holder's `_deferrer` `is_same` as `frame_loop.deferrer()`, no presentation
   module has one; (e) the defer graph is acyclic but for the
   one self-edge `asker_told -> asker_told`, exempt by name (Decision 8); (f) after `teardown()` of every module no
   connection remains.
10. Decision 7's worked example with a real `FrameLoop` and modules: the recorded order of bursts
    and answers is as shown; both answers run after W2's last step and before W3's first.
11. § 7.3 rule 9: a creature strike that downs a hero and lays a condition: strike bursts, then
    `laid`, then the answers.
12. The bearer rule: a two-hit strike whose first hit kills creature A (no `staggered` for A); A's
    `creature_died` and `strike_resolved` answers run at the drain, find A dead and do nothing but
    an `info` line; no condition is laid on A (`cannot bear`, no fault); the second hit's receiver is
    answered normally.
13. R97: two hero releases in one `w1_heroes` against one sleeping creature both find it open;
    Asleep ends `woken` at W1's drain. The same for two creature blows in one `w2_creatures` against
    a sleeping hero.
14. TR-feedback-001: a recorded fight with `slowed_moments` Off, with and without HUD and Combat
    presentation built: the play state after every frame is equal.
15. The runner: `tests/support/selfcheck.sh`'s fixture with a wrong-typed handler, emitted once,
    makes `run.sh` exit 3 (in place since `b633b1a`; kept as a regression check).
16. F0: an answer queued by `apply_pending` runs before `step_loading`; a `pending()` of 1 at
    `step_loading` is one fault.
17. Re-ask bound: two askers at different priorities each re-ask on `displaced` from their
    `asker_told` answers in one frame; the drain ends under the cap, one `displaced` is told, and the
    lower re-ask is refused in its `RequestAnswer`.
18. `overflowed`: a planted cycle hits the cap; one fault, `GameFlow._on_overflowed()`
    records, and the next F0 takes the failed-leave-task path. Unit, in the roster's story:
    `roster_bearer_id_test.gd` (Decision 5's invariant).

CI checks (one story adds them to the grep script, `src/` only): `.drain(`, `.enter_phase(` outside
`src/core/frame/`; `CONNECT_`; `emit_signal(`; `.connect(` outside `src/app/`;
`call_deferred`, `set_deferred` (ADR-0004's list); Decision 5's `_on_` text check.

On a real machine: P2's costs on the reference machine, when ADR-0013 names one.

## Related

- `architecture.md` § 6.2, § 6.5, § 6.8, § 7, § 11.2, § 13, § 16, § 19 row 23, § 20, § 21
- ADR-0003 Decisions 4 to 6; ADR-0004 Decisions 1 to 4, 8, 9, 11; ADR-0005 Decisions 3, 5, 9, 10;
  ADR-0007 (the data report notice); ADR-0008 to ADR-0012 for the signals they own
- The GDD rules cited in the Decisions and the Appendix; ruling R97; `tests/run.sh`

## Appendix: the announcement catalogue

Machine-readable: one row a line, columns split by ` | `, lines starting `#` are comments. Listener
codes: `R` records, `D` defers. Listeners are in the wiring order (Decision 4). Phase is where the
owner emits; "answer" means at a drain, from an answer. Future listeners (systems not designed) are
in brackets and record only until their records say otherwise. `(none)`: no listener today.
`top_changed` fires when any field of `TopState` changes, `base_mode_id` included (ADR-0004). Build is `all` or `debug`
(Decision 10 rule 4): a signal with listeners of both kinds has one row per build, and the test
merges them in the wiring order.

```
# base | signal(arguments) | phase | listeners | build
ModeRequests | mode_changed(change: ModeChange) | f0_modes | party view keeper R, Save and load D, kit R | all
ModeRequests | level_changed(level: ClockView.Level) | f0_modes | World structure R | all
ModeRequests | top_changed(top: TopState) | f0_modes | Input R, World structure D, settings notice D, kit R, Sound R | all
ModeRequests | top_changed(top: TopState) | f0_modes | data report notice D | debug
ModeRequests | asker_told(asker: ModeAsker, mode_id: StringName, event: StringName) | f0_modes, any request | every asking module but the kit D (filtered by is_same), kit R | all
ModeRequests | closing_began() | f0_modes, f2_input | World structure R, Save and load D, Settings R | all
InputActions | context_changed(context: StringName) | f2_input | kit R, HUD R | all
InputActions | focus_lost() | f2_input | Game flow D, Sound R | all
InputActions | focus_regained() | f2_input | Game flow D, Sound R | all
InputActions | controller_lost() | f2_input | Game flow D | all
InputActions | controller_returned() | f2_input | Game flow R | all
InputActions | system_menu_pressed() | f2_input | Game flow D | all
InputActions | input_arrived_after_loss() | f2_input | Game flow D, kit R | all
InputActions | device_changed(device: InputCode.DeviceKind) | f2_input | kit R, HUD R | all
InputActions | capture_ended(state: CaptureState) | f2_input | kit R | all
InputActions | bindings_changed() | f2_input | Settings R | all
OptionsView | options_changed(owner: StringName) | f2_input | options handout R | all
Text | language_changed() | any step | kit R, HUD R | all
PartyStats | attribute_raised(slot: int, attribute: StringName, old: int, new: int, reason: StringName) | any step, answer | HUD R | all
PartyStats | stat_changed(bearer: BearerId, stat_name: StringName, old: float, new: float) | any step, answer | HUD R | all
PartyStats | health_changed(slot: int, old: int, new: int, applied: int, reason: StringName) | any step, answer | HUD R | all
PartyStats | mana_changed(slot: int, old: int, new: int, applied: int, reason: StringName) | any step, answer | HUD R | all
PartyStats | band_changed(slot: int, old: int, new: int) | any step, answer | HUD R, Combat presentation R | all
PartyStats | hero_down(slot: int, reason: StringName) | any step | Hero actions D, Conditions D, HUD R, Combat presentation R | all
PartyStats | hero_raised(slot: int, reason: StringName) | any step, answer | Hero actions D, Conditions R, HUD R, Combat presentation R | all
PartyStats | party_down() | f5_end_frame | Game flow D | all
PartyStats | party_ready() | f0_modes | Hero actions D, Hits D, HUD R | all
HeroHandsView | act_began(slot: int, act_slot: int, act_id: StringName, windup: float) | w1_heroes | HUD R, Combat presentation R | all
HeroHandsView | act_released(slot: int, act_id: StringName, fizzled: bool, whiffed: bool, next_length: float) | w1_heroes | Creature behaviour R, HUD R, Combat presentation R | all
HeroHandsView | act_broken(slot: int, act_id: StringName, during: StringName, cause: StringName) | w1_heroes, answer | HUD R, Combat presentation R | all
HeroHandsView | hand_changed(slot: int, old_state: int, new_state: int, length: float) | w1_heroes, answer | HUD R, Combat presentation R | all
HeroHandsView | hero_ready(slot: int) | w1_heroes, answer | HUD R | all
HeroHandsView | up_changed(slot: int, old_slot: int, cause: StringName) | w1_heroes, answer | HUD R | all
HeroHandsView | press_refused(button: StringName, slot: int, reason: StringName) | w1_heroes | HUD R | all
StrikeSink | staggered(receiver: BearerId) | w1_heroes to w4_landings | Hero actions D, Creature behaviour D, HUD R, Combat presentation R | all
StrikeSink | strike_resolved(account: BlowAccount) | w1_heroes to w4_landings | Creature behaviour D, Conditions D, Combat presentation R | all
StrikeSink | whiffed(blow: Strike) | w1_heroes to w4_shots | Combat presentation R | all
ConditionsView | laid(bearer: BearerId, kind_id: StringName, rank: int, time: float, source: StringName, label: StringName) | w1_heroes to w3_conditions | HUD R, Combat presentation R | all
ConditionsView | renewed(bearer: BearerId, kind_id: StringName, rank: int, old_left: float, new_left: float) | w1_heroes to w3_conditions | HUD R | all
ConditionsView | replaced(bearer: BearerId, kind_id: StringName, old_rank: int, new_rank: int, time: float, source: StringName, label: StringName) | w1_heroes to w3_conditions | HUD R, Combat presentation R | all
ConditionsView | not_laid(bearer: BearerId, kind_id: StringName, rank: int, why: StringName, party_reason: StringName) | w1_heroes to w3_conditions | Combat presentation R | all
ConditionsView | ended(bearer: BearerId, kind_id: StringName, rank: int, why: StringName) | w3_conditions, answer | HUD R, Combat presentation R, [Attrition 24 R] | all
ConditionsView | ticked(bearer: BearerId, kind_id: StringName, harm: int, mana: int) | w3_conditions | Combat presentation R | all
ConditionsView | mark_gained(bearer: BearerId, mark: StringName) | w1_heroes to w3_conditions | Hero actions D, Creature behaviour D, HUD R | all
ConditionsView | mark_lost(bearer: BearerId, mark: StringName) | w3_conditions, answer | Hero actions D, Creature behaviour D, HUD R | all
ConditionsView | face_changed(slot: int, old: StringName, new: StringName) | w1_heroes to w3_conditions, answer | HUD R | all
RosterView | creature_harmed(creature: BearerId, amount: int, reason: StringName, old: int, new: int, limit: int) | w1_heroes to w4_landings | Combat presentation R | all
RosterView | hurt_state_changed(creature: BearerId, old: int, new: int) | w1_heroes to w4_landings | HUD R, Combat presentation R | all
RosterView | creature_died(kind_id: StringName, creature: BearerId, reason: StringName) | w1_heroes to w4_landings | Creature behaviour D, Conditions D, Combat presentation R, [Creature population 47 R] | all
RosterView | read_began(creature: BearerId, name_key: StringName, standing: int, hurt: int) | w4_bodies | HUD R | all
RosterView | read_changed(creature: BearerId, name_key: StringName, standing: int, hurt: int) | any step | HUD R | all
RosterView | read_ended(creature: BearerId, name_key: StringName, standing: int, hurt: int) | w4_bodies, any step | HUD R | all
RosterView | standing_changed(kind_id: StringName, old: int, new: int) | f0_modes | HUD R | all
CreaturesView | mind_changed(creature: BearerId, old: int, new: int, cause: StringName) | w2_creatures, answer | Combat presentation R, [Creature population 47 R] | all
CreaturesView | cried(creature: BearerId, roused: Array[BearerId]) | w2_creatures, answer | Combat presentation R | all
CreaturesView | tell_began(creature: BearerId, act_id: StringName, look: StringName, tell: float, lock_at: float, lunge_at: float) | w2_creatures | Combat presentation R | all
CreaturesView | aim_locked(creature: BearerId, act_id: StringName) | w2_creatures | Combat presentation R | all
CreaturesView | tell_released(creature: BearerId, act_id: StringName, whiffed: bool, open_length: float, guarded_length: float) | w2_creatures | Combat presentation R | all
CreaturesView | tell_broken(creature: BearerId, act_id: StringName, cause: StringName) | answer | Combat presentation R | all
CreaturesView | creature_hand_changed(creature: BearerId, old_state: int, new_state: int, length: float) | w2_creatures, answer | Combat presentation R | all
CreaturesView | open_began(creature: BearerId, cause: StringName) | w2_creatures, answer | Combat presentation R | all
CreaturesView | open_ended(creature: BearerId, cause: StringName) | w2_creatures, answer | Combat presentation R | all
CreaturesView | gave_up(creature: BearerId, why: StringName) | w2_creatures, w4_bodies | Combat presentation R, [Creature population 47 R] | all
PartyBodyView | footfall(ground_kind: StringName) | w4_bodies | Creature behaviour R, Combat presentation R | all
PartyBodyView | left_ground() | w4_bodies | Combat presentation R | all
PartyBodyView | landed(height: float, speed: float) | w4_bodies | Creature behaviour R, Hits R, Combat presentation R | all
PartyBodyView | returned(cause: StringName) | w4_bodies | Hits R, Combat presentation R | all
PartyBodyView | placed() | w4_bodies, f0_modes | Combat presentation R | all
PartyBodyView | pressed_through(creature: BearerId) | w4_bodies | Creature behaviour R, Combat presentation R | all
WorldStructure | area_left(place_name: StringName) | f0_modes | Creature behaviour D, Conditions D, Hits D, the roster D, HUD R, Figures R, Combat presentation R, Sound R | all
WorldStructure | place_change_began(from_place: StringName, to_place: StringName) | f0_modes | (none) | all
WorldStructure | cell_unloaded(place_name: StringName, cell_id: String) | f0_modes | (none) | all
WorldStructure | cell_loaded(place_name: StringName, cell_id: String) | f0_modes | (none) | all
WorldStructure | place_loaded(place_name: StringName) | f0_modes | [the parts' owner 14 D], render bridge R | all
WorldState | loaded(report: LoadResult) | f0_modes | Game flow D | all
SoundRequests | sound_requested(announced: SoundAnnouncement) | f6_present | [Captions 42 R] | all
Deferrer | overflowed(last_method: StringName, dropped: int) | any drain | Game flow R (_on_overflowed) | all
```

The defer graph: for each D listener, the signals its answer may emit (all of them by bursts of its
own owner, or of an owner it commands). Every signal on the right has only R listeners except
`mark_lost`, whose answers emit only R-only signals, and `asker_told`, whose one self-edge is exempt
by name and bounded by request priority (Decision 8): apart from it the graph is acyclic, at most
three deep. Game flow's answers to Input's signals request, so they emit only `asker_told`.

```
# listener | heard | signals the answer may emit
data report notice | top_changed | asker_told (disconnects itself; Notices.post requests a mode)
settings notice | top_changed | asker_told (the same shape)
Save and load | mode_changed | asker_told (a request)
Save and load | closing_began | (none: writes in f7_between)
every asker | asker_told | asker_told (a re-ask; the one exempt self-edge, Decision 8)
Game flow | party_down | asker_told (the Defeat request may displace one)
Game flow | loaded | (none: play time set from the store)
World structure | top_changed | asker_told (a request)
Hits | party_ready | (none: accounts emptied)
the parts' owner | place_loaded | (none: parts moved with move_part)
Creature behaviour | area_left | (none: ADR-0008 Decision 8)
Conditions | area_left | (none: ADR-0008 Decision 8)
Hits | area_left | (none: ADR-0008 Decision 8)
the roster | area_left | (none: ADR-0008 Decision 8)
Game flow | focus_lost | asker_told (a request)
Game flow | focus_regained | asker_told (a request)
Game flow | controller_lost | asker_told (a request)
Game flow | system_menu_pressed | asker_told (a request)
Game flow | input_arrived_after_loss | asker_told (a request)
Hero actions | hero_down | act_broken, hand_changed, up_changed
Hero actions | hero_raised | hand_changed, hero_ready, up_changed
Hero actions | party_ready | hand_changed, hero_ready, up_changed
Hero actions | staggered | act_broken, hand_changed, up_changed
Hero actions | mark_gained | act_broken, hand_changed, up_changed
Hero actions | mark_lost | hand_changed, hero_ready, up_changed
Conditions | hero_down | ended, mark_lost, face_changed, stat_changed, health_changed, mana_changed, band_changed
Conditions | strike_resolved | ended, mark_lost, face_changed, stat_changed, health_changed, mana_changed, band_changed
Conditions | creature_died | ended, mark_lost, stat_changed
Creature behaviour | staggered | tell_broken, creature_hand_changed, open_began, open_ended
Creature behaviour | strike_resolved | mind_changed, cried
Creature behaviour | creature_died | (none)
Creature behaviour | mark_gained | tell_broken, creature_hand_changed, open_began, open_ended
Creature behaviour | mark_lost | creature_hand_changed, open_ended
```

## Review record

Written 2026-12-12. Technical director's review (TD-ADR: CONCERNS, 4 blocking, 11 advisory),
closed the same day:

- Blocking 1 to 4: bursts and `_striking` (Decisions 6, 11); the bearer rule and R97 (i), (ii)
  (Decisions 4, 5); the acyclic defer graph as the bound (Decision 8); the global `class_name` wire
  check, prototyped as P7, and the runner change `b633b1a` (Decisions 2, 10).
- Advisory 5 to 15: R97's sleeper; F0's drains; faults fail tests; F6 and F7 rules; the `_on_`
  check; departures; `asker_told` as the exception; ADR-0004's names; catalogue gaps; the Appendix
  as data; `PHASES`, bound lambda, view parse, `teardown`.
- From sibling records: ADR-0007's `data_report_notice.gd` as holder and listener (Decision 3).

Confirming look (CONCERNS, 2 blocking, 5 advisory), closed 2026-12-13: N1 `asker_told` on every
requesting answer, its self-edge exempt and bounded by ADR-0004's Displaced row (Validation 17);
N2 App wires `overflowed` (Decision 3); N3, N4 one overflow path; N5 the `BearerId` invariant;
N6 the `build` column; N7 no temporary path, P7 under `prototypes/adr-probes/adr-0006/`.
ADR-0004 `301e998`: `close_if_asked`, `vibrate`. Diff check (APPROVED): `GameFlow._on_overflowed()`
(`f3ceb2d`); rows merged across builds. ADR-0009 `aeeebfa`: `InputActions`' ten rows; Input
records `top_changed`, holds no `Deferrer`; Settings added to the wiring order.
Interface and sound pass: the kit records `asker_told`; `Text.language_changed` (kit, HUD); no
`.connect(` exemption; the kit and HUD announce nothing; Sound records `top_changed`, `focus_lost`,
`focus_regained`, leaves `mode_changed` and `level_changed`; `sound_requested` (ADR-0011 `d9a2716`,
ADR-0012, ADR-0004 `8667468`).
`area_left` row added from ADR-0008 Decision 8; no edge in the defer graph. HUD dropped from `top_changed` (it reads `KitLayers.base_mode()`, ADR-0011).
ADR-0014 (`61cae16`): Figures is wiring order 16 and R on `area_left`; `creature_made` and
`creature_removed` reserved, not rowed, as nothing in play makes or removes a creature yet.
ADR-0005 citations fixed (Decisions 5, 9, 10); ADR-0010 Decision 11's reply path and push accepted.
2026-12-13: amended after the architecture review (items B1-1, B1-2, B1-3, B2-1, B2-2, B2-14a, B2-14d, B3-3, B3-4, S1, S2, ADR-0018 citation).
2026-12-13, second pass (rulings in `docs/architecture/review-rulings-2026-12-13.md`): ADR-0015's rows and wiring places (12a, 13a); the party view keeper on `mode_changed` (6a); ADR-0018 owns the views' queries and commands, `change_health`'s `out`; `area_left`'s answers in ADR-0008's words; the render bridge's wire placed; Enables gains ADR-0015, ADR-0017, ADR-0018.

2026-12-13, after acceptance: Decision 8's Deferrer is made at the end of Boot stage 2, after `load_all`, not at stage 1, since `deferred_calls_max` is data read at stage 2 (ADR-0005 Decision 9 changed to match). No rule of the Deferrer changes; ruled by the technical director.

2026-12-13, after acceptance, rulings by the technical director on the events-and-wiring stories (no decision's substance changes): (1) `GameFlow._on_overflowed()` in Decision 3, Decision 8 rule 5, Key Interfaces and Validation 18 names the handler; its signature is `_on_overflowed(_last_method: StringName, _dropped: int) -> void`, the signal's two arguments with the same types, as Decision 10 rules 2 and 3 require (ADR-0004 Key Interfaces changed to match). (2) The Appendix stays the source until `src/app/wiring_catalogue.gd` exists and events story 005's parity test has passed against it; then, at that story's close and in the same change that removes the test's Appendix parse, the technical director replaces the two fenced blocks with a pointer to the file's `ROWS`, `DEFER_GRAPH` and `NOT_YET_WIRED`, keeping the reading key above them, as Migration Plan 2 already says. From then "Appendix" in this record means that file.
