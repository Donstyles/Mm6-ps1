# ADR-0006: Event architecture

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-12

## Last Verified

2026-12-12, against Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf) in the agents' cloud container,
Linux, headless. Probes are outside the repository, in
`/tmp/claude-0/s/486740622801/scratchpad/arch/probe-0006/` (a scratch folder that a reboot can
clear; the figures below are copied from their output). The 4.7.2 class reference was printed with
`godot --doctool` into the same folder and searched for every engine name used here.

| Probe | How | What it showed (all MEASURED) |
|---|---|---|
| P1 `p1_signals.gd` | `-s`, an `@abstract` base `ProbeOwnerBase` declaring the signals, a subclass that emits, `RefCounted` listeners | (a) 8 listeners connected in a scrambled order ran in exactly that order, 5 emissions out of 5; `get_connections()` lists them in the same order. (b) A listener that disconnects itself during an emission: the later listeners still run (ABC, then BC). (c) A listener that disconnects a later one during an emission: the later one **still runs in that emission** (ABC, then AC). (d) A listener connected during an emission does not run in it, and runs last in the next (AB, then ABD). (e) Disconnected and connected again goes to the end. (f) A signal declared on the `@abstract` base, emitted by the subclass, is heard through a variable typed on the base. (g) A handler whose parameter types do not match: `connect` returns 0 (OK); at emit the engine prints `ERROR: Error calling from signal ... Cannot convert argument 1 from int to String` and does not call it. The same for a wrong value emitted, or too few arguments. Nothing is caught at parse or at connect. (h) Connecting the same handler twice: the second returns 31 and prints an error; one connection stays. (i) A connection does not keep a `RefCounted` listener alive (reference count 1 with a connection and a stored `Callable` held); dropping the last variable frees it and the engine removes its connections. A stored `Callable` whose target was freed: `is_valid()` false, `is_null()` false. A freed `Node`'s connections are removed too |
| P1b `p1b_depth.gd` | a handler that emits the same signal, to a set depth; a plain recursive call for comparison | Up to depth 1,023 both run cleanly. From 1,024 (`debug/settings/gdscript/max_call_stack`, default 1024) the engine prints `ERROR: Stack underflow! (Engine Bug)` once per level past it and **goes on running**: no clean stop, no `SCRIPT ERROR`. The engine gives no usable guard against runaway re-entrancy |
| P2 `p2_errors_cost.gd` | a handler with a runtime error between two good ones; 100,000 emits of a 4-argument typed signal | A handler that fails (a `SCRIPT ERROR`, or a type mismatch) does not stop the emission: the listeners after it run. Cost per emit: 0 listeners 0.13 µs, 1 listener 0.31 to 0.33 µs, 4 listeners 0.75 µs, 16 listeners 2.6 µs; one direct call 0.12 µs; four direct calls in a loop 0.81 to 0.85 µs; `Callable.call` 0.11 µs (loop overhead included in every figure; the container's CPU, not the reference machine) |
| P3 `p3_deferred.gd` | `--fixed-fps 60`; a node with `_process` (as `FrameLoop`) emitting on a `CONNECT_DEFERRED` connection and calling `call_deferred` in frame 2 | Both ran after that node's `_process` returned and before the next physics tick, in the same engine frame; a `call_deferred` made from inside a deferred call ran in the same flush. So engine deferral runs after F7, outside every phase |
| P4 `p4_deferrer.gd` with `deferrer.gd` | a prototype of Decision 8's `Deferrer` | Rule 2: queued, not run, until `drain`; a lambda refused with one fault (its method is `<anonymous lambda>`); `bind(7)` keeps the method name and is queued; a null `Callable` refused. Rule 4: A, B queued, A queues C: order A, B, C. Rule 5: a self-requeuing call stops at 1,000 with one fault naming the method; the queue is empty after. Rule 6: a call on a freed target is skipped and logged, no error. Rule 7: `defer` after `enter_phase(&"f6_present")` faults and queues nothing. Rule 8: an answer deferred inside an emission saw the owner not announcing when it ran. `bind()` keeps a `RefCounted` argument alive. Cost: `defer` plus its share of `drain` 0.72 µs an answer; an empty `drain` 0.21 µs |
| P5 `p5_connect_default.gd` | `connect(cb, CONNECT_DEFAULT)` | Parse error: `Identifier "CONNECT_DEFAULT" not declared`. The 4.7.2 reference lists `ConnectFlags` as `CONNECT_DEFERRED` 1, `CONNECT_PERSIST` 2, `CONNECT_ONE_SHOT` 4, `CONNECT_REFERENCE_COUNTED` 8, `CONNECT_APPEND_SOURCE_OBJECT` 16. The default is no flag (0) |
| P6 `p6_teardown.gd` | a listener connected to three signals on two owners | `get_incoming_connections()` returns three dictionaries (`signal`, `callable`, `flags`); disconnecting each leaves no connection on either owner |

Also used: the lead programmer's probe (`lp-feasibility.md`, third look): a lambda's `get_object()`
is its defining object and `get_method()` is `"<anonymous lambda>"`; `k.m.bind()` keeps `"m"`.

Not measured: any cost on the reference machine (none is named); emission cost with record
arguments built per call (the figures above pass four plain values); behaviour in an exported
release build (the call-stack guard of P1b may differ there).

## Decision Makers

The coordinating agent of the architecture work, and the agent who wrote this record (the
lead-programmer role). The owner has delegated design and technical decisions to the agents and
may overrule any of them. Reviews are listed in the Review record.

## Summary

Every announcement is a typed, past-tense signal declared on the narrowest base its listeners are
typed on; there is no event bus. Only App connects, once, at Boot, with no flags, in a fixed wiring
order that fixes the order listeners run in (connection order, measured). A handler does one of two
things: it records into its own module's private state, or it defers a named method to the one
`Deferrer`; it never calls a command, asks Game flow, emits or awaits, and presentation modules only
record. An answer runs at the next drain point `FrameLoop` makes after the phase in which the
announcement was made, never inside the announcing step: this settles Heroes and party rule 19 and
Conditions rule 21. The record lists every announcement the design documents name, with its
declaring base, signal, typed arguments, phase and listeners.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (signals, `Callable`, object lifetime, the engine's deferred-call flush) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (4.5 to 4.7 are past the model's knowledge, `VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md` (`@abstract`, 4.5), `deprecated-apis.md` (string `connect` replaced by `signal.connect(callable)`; typed connections preferred), `current-best-practices.md` (lambdas capture by value; `@abstract`). No module file covers signals, connection order, `ConnectFlags`, the call-stack limit or the deferred flush: NOT SOURCEABLE there, so each is probed (Last Verified). The 4.7.2 class reference (`--doctool`) was searched for `Signal`, `Callable`, `Object.get_incoming_connections`, `ConnectFlags` and `max_call_stack` |
| **Post-Cutoff APIs Used** | `@abstract` classes (4.5): signals declared on an `@abstract` base and heard through a base-typed variable (P1f). Nothing else used here is newer than 4.4 |
| **Avoided** | `CONNECT_DEFERRED`, `call_deferred`, `set_deferred` in play and presentation code (P3); `CONNECT_ONE_SHOT`, `CONNECT_REFERENCE_COUNTED`, `CONNECT_PERSIST`; string-based `connect` and `emit_signal`; lambdas as handlers or as deferred answers; `await` on a signal in game code; `CONNECT_DEFAULT`, which does not exist in 4.7.2 (P5; the architecture's § 7.2 names it) |
| **Verification Required** | On every engine upgrade: P1 (order and mutation during emission), P1g (where a type mismatch is caught), P1i (connections do not keep `RefCounted` alive), P3, P5. On the reference machine: P2's costs |

> Knowledge Risk is HIGH. This record must be validated again if the project moves to another
> engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0004, ADR-0005 |
| **Enables** | Every module that announces or listens: the owners' stories (Heroes and party, Hero actions, Hits, Conditions, Creature behaviour, the roster, Movement, Game flow), and the records that own a signal's final shape or a listener's side (ADR-0008, ADR-0009, ADR-0010, ADR-0011, ADR-0012) |
| **Blocks** | The `Deferrer` story (ADR-0004's migration plan builds it second); every story whose module emits or connects a signal; App's wiring and `app_wiring_test.gd` |
| **Ordering Note** | ADR-0004 (Proposed) fixes WHEN drains happen: after every phase but `f6_present` and `f7_between`, with `enter_phase` called before each phase. This record fixes WHAT may be deferred, the `Deferrer`'s rules, and the reading of "the change in hand". ADR-0005 (being written at the same time, not yet seen) owns how a listener receives the object it connects to and `teardown`; this record takes the architecture document's § 6.2, § 6.8 and § 11.2 as what it will say, and lists the assumptions under Decision 3. ADR-0011 owns the interface kit's own signals between kit pieces; Decision 5's "presentation only reads" binds it |

## Context

### Problem Statement

Thirteen design documents name announcements, their fixed orders, and listeners that "act" when
they hear them. Heroes and party rule 19 and Conditions rule 21 add that a listener's own call
"waits until the change in hand has finished and announced, and then runs", in the order made.
Godot's signals call listeners at once and in order, but nothing in the engine stops a listener
acting inside another system's announcement, and nothing names when "later" is. Heroes and party's
own open question asks the technical director, in an architecture decision record, whether the
pinned engine can "hold back a listener's calls until the change in hand is done". A programmer
must know, for any event, which object declares the signal, who connects, what a handler may do
and when an answer runs, before the first owner is written.

### Current State

No game code exists. The architecture document (version 3) sets the frame of this decision: § 7.1
(commands, queries, announcements, answers; no bus), § 7.2 (signal rules), § 7.3 (the `Deferrer`
and its nine rules), § 7.4 (four flows), § 13.4 (signals on the narrow bases), § 16 principles 5,
6 and 10. ADR-0004 places the drains and leaves the reading of "the change in hand" to this
record (its Decision 11).

### Constraints

- Godot 4.7.2, GDScript, no autoloads; dependencies come in through `_init` or `setup` (§ 6.1,
  § 6.2). App is the one composition root.
- `FrameLoop` is the only `_process` in game code; phases and drains are ADR-0004's.
- Tests fake a system by its narrow `@abstract` base (§ 11.2), so a signal a listener needs must be
  on that base (LP-S1).
- Gameplay values are data; every public method can be unit tested without a tree.

### Requirements

- Every announcement a design document names has one declaring class, one past-tense signal, typed
  arguments, a fixed place in its owner's order, and a known set of listeners.
- An answer never runs inside the announcement that caused it, and answers run in the order made.
- Removing presentation changes no outcome (Combat presentation rule 2, § 16 principle 6).
- A breach of any of these is caught by a test that a programmer can run, not by review alone.
- Events cost well under the frame budget: the listed CPU rows of § 17 sum to about 6 ms.

## Decision

### Decision 1: four kinds of message; no bus

| Kind | Form | Who may send it |
|---|---|---|
| **Command** (change state) | A direct call on the owner's method, through the narrow base the caller was given | Code running in a step or in a drained answer; never a handler |
| **Query** | A direct call returning a value or filling a caller's `out` record | Anyone, any time, handlers included |
| **Announcement** (something happened) | A typed, past-tense signal declared on the owner's narrowest base (Decision 2) | The owner only, after its state is final (Decision 6) |
| **Answer** (a change made because of an announcement) | `deferrer.defer(named_method)`; runs at the next drain point (Decision 7) | A handler, in a module that holds the `Deferrer` |

A **directed tell**, a design document's "tells" aimed at one receiver (the asker of a strike, the
owner of a pushed body, Input when a letter board opens), is not an announcement. It is a return
value, an `out` record, or a command on a narrow interface the receiver handed over at Boot, made
from inside a step. A directed tell is never a signal that its one receiver must listen to: a
listener could only defer, and the receiver often must act inside the same step (the issuer of a
strike lays its condition from the list of hits, Hits rule 26). Decision 11 lists each.

**No global event bus.** Why: a bus hides who owns a fact and breaks the fixed announcement orders
the documents give; a signal on its owner keeps the owner's order, because emission is synchronous
(P1a).

### Decision 2: where a signal is declared, its name and its arguments

- A signal is declared on the **narrowest base its listeners are typed on** (§ 16 principle 10,
  LP-S1): `ModeRequests`, `PartyStats`, `HeroHandsView`, `StrikeSink`, `ConditionsView`,
  `RosterView`, `CreaturesView`, `PartyBodyView` (Decision 11 gives each its signals). The concrete
  owner inherits and emits them (P1f: heard through a base-typed variable). A fake of the base
  (§ 11.2) emits the same signals. A signal no narrow reader needs stays on the concrete owner.
- **Names are past tense** and unique across the bases a module may hold together, so a listener's
  handler names cannot collide: Hero actions' `act_began` and Creature behaviour's `tell_began` are
  different words for that reason.
- **Arguments are typed.** Plain values (`int`, `float`, `StringName`, `BearerId`) where the
  document's "carries" column is three to six fields; a small `RefCounted` record (§ 13.5) where it
  is a list or more. A record announced is made once per event, before the emit, and **no listener
  may change it**; a listener that keeps it keeps the reference. Dictionaries and untyped `Array`
  are never arguments.
- A hero is its slot, `int` 0 to 3. A creature or any bearer is a `BearerId` (§ 13.5).

### Decision 3: who connects, how and when

- **Only App connects**, in one wiring function per listening module
  (`src/app/wiring.gd`, `func wire_<module>(...)`), called once in Boot after every module is
  built, in the **wiring order** of Decision 4. Every wire in the game can be read in that one
  file. A module never connects itself, and no code outside `src/app/` calls `.connect(` on a game
  signal (CI grep; the interface kit's internal signals are ADR-0011's and are exempt by path).
- **No flags.** `signal.connect(handler)` with the default, which is no flag (0). `CONNECT_DEFAULT`
  does not exist in 4.7.2 (P5); the architecture's § 7.2 wording is read as "no flag".
  `CONNECT_DEFERRED`, `CONNECT_ONE_SHOT`, `CONNECT_REFERENCE_COUNTED` and `CONNECT_PERSIST` are
  never used (CI grep on `CONNECT_`).
- **Handlers are named methods**, `_on_<signal>` on the listening module (`_on_hero_down`). Never
  a lambda: a lambda cannot be found by name in a fault, nor checked by the wiring test.
- **One connection per signal and handler.** A second `connect` of the same pair is an engine
  error (P1h); the wiring test fails on any engine error printed during Boot.
- **No connect or disconnect after Boot** except in `teardown`. P1b to P1e show that a change
  during an emission is safe in the engine but changes who hears the next one; a fixed wiring is
  what lets Decision 4 pin the order.
- **Lifetime.** A connection does **not** keep a `RefCounted` listener alive (P1i). App holds a
  reference to every module it wires, for the whole run (§ 6.8: objects handed out at Boot live
  until quit). A listener freed by accident vanishes silently, its connections removed by the
  engine: the wiring test counts connections after Boot.
- **Teardown.** A module's `teardown()` disconnects every connection made to it:
  `for c in get_incoming_connections(): (c["signal"] as Signal).disconnect(c["callable"])` (P6).
  So App need not keep a list of wires, and a test that wires a module by hand and calls
  `teardown()` in `after_each` leaves nothing connected.

**Assumed of ADR-0005** (not yet seen; taken from the architecture's § 6.2, § 6.8, § 11.2):
(a) a listener receives each owner it connects to as the narrow `@abstract` base, through `_init` or
`setup`, before App wires it; (b) App builds modules in Boot order and holds every one until quit;
(c) owners are refilled in place on new game, load and "Try again", never replaced, so a wire made
at Boot stays valid for the whole run; (d) every module with listeners or a stored `Callable` has
`teardown()`, called by App in reverse Boot order on quit and by tests in `after_each`; this record
adds what that `teardown()` does for connections (above); (e) the `Deferrer` is injected into every
holder listed in Decision 8 through `_init` or `setup` and kept in a field named `_deferrer`.

### Decision 4: listener order is connection order, and App's wiring order is fixed

Godot 4.7.2 calls a signal's listeners in the order they were connected, stably (P1a, 40 calls in
40), and `get_connections()` lists them in that order. The reference does not promise it (TD A6),
so `app_wiring_test.gd` pins it: three recording listeners connected in a known order must run in
that order, and every game signal's `get_connections()` must list its handlers in the wiring order
below. An engine upgrade that changes it fails that test.

**The wiring order**, the order of App's `wire_<module>` calls, is the frame order of each module's
first step, play before presentation:

1. Game flow (6), 2. Input (1), 3. Hero actions (8), 4. Creature behaviour (12), 5. Conditions (10),
6. Movement (2), 7. Hits (9), 8. Heroes and party (7), 9. the roster (13), 10. World structure (3),
11. Save and load (27); then presentation: 12. the kit (29), 13. HUD (30), 14. Combat presentation
(31), 15. Sound (36), 16. the render bridge (4).

Inside one `wire_<module>` call, wires are made in the order the owner's signals are declared.
What depends on this order: the order in which answers deferred from **one** emission run (Decision
7), and nothing else. No outcome may depend on the order in which presentation listeners record;
they all record before any answer runs.

### Decision 5: what a handler may do

A handler does exactly one or both of:

- **Record**: write its own module's private state. The test of "record": no value that any other
  module can read through a query changes. A recorded fact is used by the module's own step later
  (Hits records a landing in `w4_bodies` and charges it in `w4_landings`; Creature behaviour records
  "act released" as a noise its next think reads; HUD records for its `present`).
- **Defer**: `_deferrer.defer(_answer_method)` or `_deferrer.defer(_answer_method.bind(args))`.
  The named method makes the play change when drained.

A handler must never: call a command on any owner, its own included; call `ModeRequests.request`
or any Game flow request (ADR-0004 Decision 9: "a handler defers a named method that asks"); emit a
signal; `await`; call `call_deferred` or `set_deferred`; read a clock other than through the
`ClockView` its module already holds; draw from a play chance stream. A handler may call queries.

If a design document says a listener changes play state "when announced" (Hero actions rule 29:
"Staggers, marks and hero down are acted on when they are announced"), the listener defers, and
the change is made at the drain point of the same phase, in the same frame (Decision 7). If the
document says the listener uses the fact in its own later step, it records.

**Presentation only reads** (§ 16 principle 6, Combat presentation rules 1 and 2): HUD, Combat
presentation, Sound's listening side, the render bridge and the kit's presentation half hold no
`Deferrer` and only record. In their `f6_present` steps they may read anything, and call only
`ModeRequests.slow` (Combat presentation rule 48, effective next frame) and `SoundRequests`; they
draw only from presentation chance streams (§ 9). This binds ADR-0011's kit and HUD.

### Decision 6: how an owner announces

- **State first, then announce.** An owner makes the whole change (every field, every derived
  value), then emits the change's announcements in its document's fixed order (Decision 11). A
  listener that queries the owner from its handler sees the state after the change.
- **One announcing block per change.** The owner sets a private `_announcing` flag before the first
  emit of a change and clears it after the last; `is_announcing() -> bool` returns it. Only tests and
  debug asserts call `is_announcing()` (§ 7.3 rule 8); no play rule may branch on it.
- **No re-entry.** Every command of an announcing owner begins by checking `_announcing`; if it is
  set, the command records one fault naming the owner and the command, changes nothing, and returns
  (its neutral answer: `false`, `0`, or nothing). Why: the engine has no usable guard. A handler that
  calls back into its owner recurses, and past 1,023 levels 4.7.2 prints "Stack underflow (Engine
  Bug)" and runs on (P1b). The check costs one `bool` read per command.
- An owner never emits from inside a handler of its own or another owner's signal (Decision 5), so
  emissions never nest across owners except through commands made inside a step, which finish
  their own announcing before they return.
- Emission is synchronous (P1a). A failing handler does not stop the emission (P2): the listeners
  after it run, so one broken listener cannot hide an announcement from another.

### Decision 7: when an answer runs (settles Heroes and party rule 19 and Conditions rule 21)

**An answer to an announcement runs at the next drain point `FrameLoop` makes, which is the end of
the phase in which the announcement was made (ADR-0004 Decision 1), never inside the announcing
step.** Answers deferred from one emission run in listener order (Decision 4); answers from
successive emissions run in the order they were deferred; answers deferred by an answer run in the
same drain, after those already waiting (Decision 8, rule 4).

Why this meets the rule's words: "the change in hand" is read as the step during which the
announcement was made. The drain at the end of the phase is never early: by then the change and
every announcement it made have finished, so the answer "waits until the change in hand has
finished and announced", and calls "run in the order they were made". Read the other way, "at once
after the one call that announced", drains would have to run inside steps, at the end of every
outermost command, which is the `begin_change`/`end_change` pair the reviews rejected (TD B3, LP 5)
and breaks § 7.3 rule 3, "only FrameLoop drains".

**This answers Heroes and party's open question** (its Open Questions table: "hold back a
listener's calls until the change in hand is done") **and the architecture's § 19 row 23.**
Conditions rule 21 cites Heroes and party rule 19 and has the same reading.

**Worked example: a hero goes Down in W2, two systems answer.** Frame N, `w2_creatures`:

```
W2  Creature behaviour's step: creature 5's tell ends, it releases
      StrikeSink.strike(blow)                       Hits, inside Creature behaviour's step
        PartyPools.change_health(2, -14, &"blow")    H&P: health 9 -> 0, Standing -> Down
          announcing block (rule 19 order):
            health_changed(2, 9, 0, -9, &"blow")  HUD records
            band_changed(2, 1, 3)                 HUD records; 31 records
            hero_down(2, &"blow")                 wiring order: Hero actions defers _down_hand.bind(2)
                                                                Conditions defers _end_passing.bind(hero 2)
                                                                HUD records; 31 records
        staggered(hero 2)                         Hero actions defers _break.bind(2); HUD, 31 record
        strike_resolved(report)                   Conditions defers _wake_harmed.bind(report); 31 records
      creature 9 releases in the same W2: its strike at hero 2 asks PartyStats.is_down(2) -> true,
        so the hit is touched for 0 (Hits rule 27); nothing is laid on a Down hero (Conditions 18)
    [drain after W2]  pending, in order: _down_hand(2), _end_passing(hero 2), _break(2), _wake_harmed
      Hero actions._down_hand(2): hand -> Down; announces act_broken (a wind-up in hand), hand_changed
      Conditions._end_passing(hero 2): passing conditions end, ended(..., &"down"), mark_lost(...)
      Hero actions._break(2): the hand is already Down, so nothing changes (Hero actions rule 20)
      Conditions._wake_harmed(report): Asleep on the harmed bearers ends with &"woken"
W3  Conditions' step: hero 2 carries no passing condition, so nothing of it ticks
F5  H&P end_frame: if nobody is Standing, party_down; Game flow defers its Defeat request [drain]
F6  HUD and 31 present the frame: every announcement above is in it (HUD rule 3)
```

Both answers wait until W2 is over, both run before W3, and both are in the picture of frame N.

**What would change if the owners read rule 19 the other way** ("at once, after the one call that
announced"): the `Deferrer` would need a drain inside every outermost command, nested drains, and
a begin and end pair that an early `return` can leave open (LP 5); § 7.3 rule 3 and ADR-0004's drain
list would change. And one outcome would differ, which the owners should know: Conditions ends
Asleep as an answer to "strike resolved" (Conditions rule 16, the `woken` row), and a sleeping
creature is open (Creature behaviour rules 33 and 38). Under this record's reading, two heroes'
releases in one frame against one sleeping creature both find it asleep, because Asleep ends at
W1's drain; under the other reading the second finds it awake. The same holds for two creature
strikes in one W2 against a sleeping hero. If the owners want the second strike to find the
sleeper awake, the remedy is not a different drain: Hits, which is bound to `ConditionLayer` at
Boot (§ 3.3), would call a command on it ("this bearer took harm") inside the strike, as a
command, not an answer. That is a change to Conditions rule 16 and Hits rule 26 for their owners;
this record does not make it.

### Decision 8: the Deferrer's rules

`Deferrer` (`src/core/frame/deferrer.gd`, `RefCounted`) is made by App at Boot stage 1, owned by
`FrameLoop`, injected into every holder. Its nine rules are § 7.3's, with these decisions where
§ 7.3 leaves room. P4 ran a prototype of this text against rules 2, 4, 5, 6, 7 and 8.

| # | Rule | Decided here |
|---|---|---|
| 1 | One `Deferrer`; every holder's `_deferrer` is `FrameLoop.deferrer()` | Holders: Game flow, Input, Heroes and party, Movement, Hero actions, Hits, Conditions, Creature behaviour, the roster, World structure, Save and load. Presentation (kit, HUD, Combat presentation, Sound, render bridge) never holds it |
| 2 | `defer(answer)` always queues; named methods only | Refused, with one fault and nothing queued, when `answer.is_null()`, `get_method()` is empty, or `get_method()` begins with `<` (a lambda, P4). `bind()` results are allowed. The fault text names the target's script (`get_script().resource_path`) or class, and the method |
| 3 | Only `FrameLoop` drains, at ADR-0004's drain points | CI grep: `.drain(` and `.enter_phase(` outside `src/core/frame/` fail |
| 4 | FIFO; calls queued during a drain run in the same drain, after those waiting | A drain is one loop over the queue by index, read while it grows, then cleared. A `drain()` called during a drain records one fault and returns (it cannot happen through rule 3; the guard costs one `bool`) |
| 5 | More than `deferred_calls_max` (data, 1,000) calls in one drain: stop with a fault | The fault names the last call run (script and method) and how many calls were dropped. **The rest of the queue is dropped**, not kept: a drain that runs 1,000 answers is a loop, and keeping the rest would fault again at every drain point. Freed targets skipped by rule 6 do not count |
| 6 | A call whose target was freed (`not answer.is_valid()`) is skipped and logged | Logged at `info`, not a fault: a creature removed before the drain is ordinary. A `bind()` argument is kept alive by the queue (P4); a target is not (P1i) |
| 7 | Queue empty at the start of `f6_present`; `defer` in `f6_present` or `f7_between` is a fault | `enter_phase(&"f6_present")` with a non-empty queue records one fault naming the count. Before the first frame the phase is `&"boot"` and `defer` queues; frame 1's F0 drain runs it |
| 8 | An answer never runs inside an emission | Tested per owner with `is_announcing()` (Decision 6) |
| 9 | Hero down in mid-strike: the strike's announcements, then the issuer's lay, then the answers, FIFO | Integration test; Decision 7's worked example is its script |

No `begin`/`end` pair exists for callers to forget. `pending() -> int` is for tests and the F6 check.

### Decision 9: the engine's own deferral is not used

`CONNECT_DEFERRED` and `call_deferred` run after `FrameLoop._process` returns, after F7, before
the next physics tick, in the same engine frame (P3); a deferred call made inside that flush runs in
the same flush. That is outside every phase: a play change made there is not seen by F5's count nor
by F6's present of the frame, and lands before the next F0. The game's own `Deferrer` runs answers
inside the frame order, at named points, with a cap, a fault for lambdas and a skip for freed
targets. So `CONNECT_DEFERRED`, `call_deferred` and `set_deferred` are banned in `src/` outside
`src/core/frame/` and `src/app/`, as ADR-0004's Implementation Guideline 4 already greps.

### Decision 10: what the engine does not check, and what our tests check instead

The engine checks a handler's argument count and types **only at emit**, prints `ERROR: Error
calling from signal ...` (not `SCRIPT ERROR`), skips that handler and goes on (P1g, P2). The
project's `tests/run.sh` fails a run on `SCRIPT ERROR`, `Parse Error`, `Failed to load script` and
`Compile Error`, so today such a line passes unseen. Therefore:

- `app_wiring_test.gd` checks every wire statically after Boot: the signal is declared on the
  declared type of the owner parameter App passed (§ 13.4); the handler is a named method of the
  listener; the handler's argument count (`Callable.get_argument_count()`) equals the signal's; and
  each argument's type in the listener's `get_script_method_list()` matches the signal's in the
  owner's `get_script_signal_list()`. A mismatch fails at the test, not at the first emit in play.
- **Ask of the runner's owner** (not this record's file): `tests/run.sh` also fails on
  `Error calling from signal` and on `Stack underflow`.

### Decision 11: the announcement catalogue

For every announcement a design document names: the declaring base, the signal, its typed
arguments, when it is emitted, and its listeners with what each does (R records, D defers). Each
owner's order is its document's, unit tested with a recording listener (Validation 2). Names on
bases that the architecture's § 13.4 does not yet show (`HeroHandsView`, `CreaturesView`,
`RosterView`, `PartyBodyView`) are this record's; their query methods are the owners' stories'.
Where a design document states no order, the order given is this record's proposal, flagged.

**Game flow on `ModeRequests`** (Game flow rule 20; signals and their arguments are ADR-0004's,
Key Interfaces). Emitted in `f0_modes` by `apply_pending`; answers drain at F0's drain.

| Signal | Listeners |
|---|---|
| `mode_changed(change: ModeChange)` | Kit: R (screens shown or removed, Interface rule 19); Save and load: D (its Saving rules); Sound: R |
| `level_changed(level: int)` | Sound: R (holds or releases world sounds in its present, Sound rules 6 to 9); Input: D (context, rule 17) |
| `top_changed(top: TopState)` | Input: D (the live context from mode and phase); HUD: R (shows or hides itself, HUD rule 7); kit: R |
| `asker_told(...)` | The asker named in it: D. Arguments per ADR-0004 as amended (the asker token) |
| `closing_began()` | Save and load: D (what to write in F7, its rule) |

Order: `mode_changed`, then `level_changed` only if the level changed, then `top_changed`; a phase
change gives `mode_changed` and `top_changed` (rule 20).

**Heroes and party on `PartyStats`** (H&P rule 19; § 13.4's signals unchanged). Emitted inside
`change_health`, `change_mana`, `spend_mana`, `apply` and the building step, in whatever step calls
them; `party_down` in `f5_end_frame`; `party_ready` when building ends (a Loading task in F0).

| Signal | Listeners |
|---|---|
| `attribute_raised(slot: int, attribute: StringName, old: int, new: int, reason: StringName)` | HUD: R |
| `stat_changed(bearer: BearerId, stat_name: StringName, old: float, new: float)` | HUD: R. The only one emitted for a creature bearer (rule 12a) |
| `health_changed(slot: int, old: int, new: int, applied: int, reason: StringName)` | HUD: R |
| `mana_changed(slot: int, old: int, new: int, applied: int, reason: StringName)` | HUD: R |
| `band_changed(slot: int, old: int, new: int)` | HUD: R; Combat presentation: R |
| `hero_down(slot: int, reason: StringName)` | Hero actions: D (hand to Down, rule 22); Conditions: D (rule 18); HUD: R; Combat presentation: R |
| `hero_raised(slot: int, reason: StringName)` | Hero actions: D (hand back, rule 22); Conditions: R; HUD: R; Combat presentation: R |
| `party_down()` | Game flow: D (requests Defeat, its rule 11b; drained at F5, applied at F0 of N+1) |
| `party_ready()` | Hero actions: D (hands made Ready, its rule 30); HUD: R |

Order per change: `attribute_raised`, `stat_changed` (lowest tier first), `health_changed` or
`mana_changed`, `band_changed`, `hero_down` or `hero_raised`. Nothing when nothing changed.

**Hero actions on `HeroHandsView`** (Hero actions rule 28). Emitted in `w1_heroes`, and at the
drains where its answers run (a break, a hand to Down).

| Signal | Listeners |
|---|---|
| `act_began(slot: int, act_slot: int, act_id: StringName, windup: float)` | HUD: R; Combat presentation: R |
| `act_released(slot: int, act_id: StringName, fizzled: bool, whiffed: bool, next_length: float)` | Creature behaviour: R (a noise for its next think, its rule 7); HUD: R; Combat presentation: R |
| `act_broken(slot: int, act_id: StringName, during: StringName, cause: StringName)` | HUD: R; Combat presentation: R |
| `hand_changed(slot: int, old_state: int, new_state: int, length: float)` | HUD: R; Combat presentation: R |
| `hero_ready(slot: int)` | HUD: R |
| `up_changed(slot: int, old_slot: int, cause: StringName)` (`-1` for nobody) | HUD: R |
| `press_refused(button: StringName, slot: int, reason: StringName)` (`-1` for nobody) | HUD: R (the reason shown in the frame) |

Order: `act_began`, `act_released` or `act_broken`; `hand_changed`; `hero_ready`; `up_changed`.
Onboarding (41) and Villain encounters (17) are future listeners and record only.

**Hits on `StrikeSink`** (Hits rule 26; § 13.4's signals unchanged). Emitted inside `strike`, in
the step that issued it (`w1_heroes`, `w2_creatures`, `w3_conditions` ticks, `w4_landings`), or in
`w4_shots` for a shot.

| Signal | Listeners |
|---|---|
| `staggered(receiver: BearerId)` | Hero actions: D for a hero (break, rule 20); Creature behaviour: D for a creature (rule 34); HUD: R (rule 17); Combat presentation: R |
| `strike_resolved(account: BlowAccount)` | Conditions: D (`woken`, rule 16); Creature behaviour: D (a creature struck becomes Hunting, its rule 10); Combat presentation: R |
| `whiffed(blow: Strike)` | Combat presentation: R |

`BlowAccount` here is the strike's whole report (the list of hits with places, shape, kind, reason
word, origin); its fields are ADR-0010's and Hits' stories' (§ 13.5). Order per strike: for each
hit, the receiver owner's harm announcements (H&P's or the roster's, inside the harm call), then
`staggered` if it staggered; after every hit, `strike_resolved`; `whiffed` instead when nothing was
touched. The issuer's lay of a condition comes after `strike` returns (Decision 11, directed tells).

**Conditions on `ConditionsView`** (Conditions rule 21). Emitted inside `lay`, in `w3_conditions`
(ticks and ends by time), and at the drains where its answers run (Down, woken, a creature's death).
§ 13.4's arguments are widened to carry what rule 21 names (source, label, and Heroes and party's
reason for `modifier refused`).

| Signal | Listeners |
|---|---|
| `laid(bearer: BearerId, kind_id: StringName, rank: int, time: float, source: StringName, label: StringName)` | HUD: R; Combat presentation: R |
| `renewed(bearer: BearerId, kind_id: StringName, rank: int, old_left: float, new_left: float)` | HUD: R |
| `replaced(bearer: BearerId, kind_id: StringName, old_rank: int, new_rank: int, time: float, source: StringName, label: StringName)` | HUD: R; Combat presentation: R |
| `not_laid(bearer: BearerId, kind_id: StringName, rank: int, why: StringName, party_reason: StringName)` | Combat presentation: R |
| `ended(bearer: BearerId, kind_id: StringName, rank: int, why: StringName)` | HUD: R; Combat presentation: R |
| `ticked(bearer: BearerId, kind_id: StringName, harm: int, mana: int)` | Combat presentation: R |
| `mark_gained(bearer: BearerId, mark: StringName)` | Hero actions: D (`no_acts` breaks an act, rule 21); Creature behaviour: D (rule 38); HUD: R |
| `mark_lost(bearer: BearerId, mark: StringName)` | Hero actions: D; Creature behaviour: D; HUD: R |
| `face_changed(slot: int, old: StringName, new: StringName)` | HUD: R |

Order (proposal; rule 21 gives none): the condition's own announcement, then `mark_gained` or
`mark_lost`, then `face_changed`. Nothing while a party is being built (rule 25). Attrition (24) is a
future listener and records only.

**The roster on `RosterView`** (roster rule 23). Emitted inside the roster's harm call, in the
step of the strike; reads when the party's target changes; standing when the party changes.

| Signal | Listeners |
|---|---|
| `creature_harmed(creature: BearerId, amount: int, reason: StringName, old: int, new: int, limit: int)` | Combat presentation: R |
| `hurt_state_changed(creature: BearerId, old: int, new: int)` | HUD: R; Combat presentation: R |
| `creature_died(kind_id: StringName, creature: BearerId, reason: StringName)` | Conditions: D (all its conditions end, rule 18); Creature behaviour: D (its mind and body go); Combat presentation: R |
| `read_began`, `read_changed`, `read_ended` `(creature: BearerId, name_key: StringName, standing: int, hurt: int)` | HUD: R (rule 30) |
| `standing_changed(kind_id: StringName, old: int, new: int)` | HUD: R |

Order per harm: `creature_harmed`, then `hurt_state_changed` if it changed, or `creature_died` if it
died (never both). The roster order that Conditions rule 24 steps in is a **query**
(`RosterView` lists living creatures by placement number), not an announcement. Creature
population (47) is a future listener.

**Creature behaviour on `CreaturesView`** (Creature behaviour rule 39). Emitted in `w2_creatures`,
in its walking step in `w4_bodies`, and at the drains where its answers run.

| Signal | Listeners |
|---|---|
| `mind_changed(creature: BearerId, old: int, new: int, cause: StringName)` | Combat presentation: R |
| `cried(creature: BearerId, roused: Array[BearerId])` | Combat presentation: R |
| `tell_began(creature: BearerId, act_id: StringName, look: StringName, tell: float, lock_at: float, lunge_at: float)` | Combat presentation: R |
| `aim_locked(creature: BearerId, act_id: StringName)` | Combat presentation: R |
| `tell_released(creature: BearerId, act_id: StringName, whiffed: bool, open_length: float, guarded_length: float)` | Combat presentation: R |
| `tell_broken(creature: BearerId, act_id: StringName, cause: StringName)` | Combat presentation: R |
| `creature_hand_changed(creature: BearerId, old_state: int, new_state: int, length: float)` | Combat presentation: R |
| `open_began(creature: BearerId, cause: StringName)`, `open_ended(...)` | Combat presentation: R |
| `gave_up(creature: BearerId, why: StringName)` | Combat presentation: R |

Order (proposal; rule 39 gives none, flagged to its owner): `mind_changed`, `cried`, then the act's
(`tell_began`, `aim_locked`, `tell_released` or `tell_broken`), `creature_hand_changed`,
`open_began` or `open_ended`, `gave_up`. The roster (13) and Creature population (47) take these
announcements in their documents; today they record only.

**Movement on `PartyBodyView`** (Movement rule 22; names confirmed or changed by ADR-0010).
Emitted in `w4_bodies`.

| Signal | Listeners |
|---|---|
| `footfall(ground_kind: StringName)` | Creature behaviour: R (a noise); Combat presentation: R |
| `left_ground()` | Combat presentation: R |
| `landed(height: float, speed: float)` | Hits: R (charged in `w4_landings`, Hits rule 23); Creature behaviour: R (a noise); Combat presentation: R |
| `returned(cause: StringName)` | Hits: R (the return's harm, reason `return`); Combat presentation: R |
| `placed()` | Combat presentation: R |
| `pressed_through(creature: BearerId)` | Creature behaviour: R; Combat presentation: R |

**Announcements owned by later records** (listed so no event is lost; the record named confirms the
names): Input's `window_focus_lost()`, `window_focus_gained()`, `controller_lost()` and
`device_changed(device: int)`, emitted in `f2_input` (ADR-0009; Game flow records the reason and
defers its rule-17 check to F2's drain, ADR-0004 Decision 8). Sound's rule-21 announcement,
`sound_requested(sound_name: StringName, importance: int, source: int, bearing: float, slot: int)`
on `SoundRequests`, emitted in `f6_present` when a request passes (ADR-0012): an announcement in
F6 may have only recording listeners (defer faults there), and a listener whose `present` ran
earlier in F6 shows it next frame. World structure's `area_left` and `area_entered` (ADR-0008).

**Directed tells (calls, not signals)**:

| Document's "tells" | Form | Owner of the shape |
|---|---|---|
| Hits rule 26, row 1: the list of hits, to the system that issued the strike, now or when a shot resolves | A call on an interface the issuer handed over in the `Strike` record, made by Hits inside `strike` (or inside `w4_shots` for a shot) after `strike_resolved` is emitted, so the issuer lays its condition after the strike's announcements (§ 7.3 rule 9) | ADR-0010, with this ask: one path for an immediate strike and a shot |
| Hits rule 26: a push, to Movement or Creature behaviour | A command on the body owner's narrow interface; the owner records it and moves the body in `w4_bodies` | ADR-0010 |
| Interface rule 40 via Input rule 17: a letter board opened or closed | A command on Input's narrow interface, from the kit in `f2_input` | ADR-0009, ADR-0011 |
| Game flow rule 10: an asker told "displaced", "held", "closed from outside" | ADR-0004 made it a signal, `asker_told`, filtered by the asker; kept | ADR-0004 |

### Architecture Diagram

```
Boot (App)                          build modules -> wire_<module>() x 16 in the wiring order
                                    (connect, no flags) -> app_wiring_test checks every wire
In a step (phase P):
  owner.command()  -> state final -> _announcing = true
                   -> signal.emit(args)  -> listener 1 (wiring order): record | defer(named)
                                         -> listener 2 ...                  (no command, no emit,
                                         -> presentation listeners: record    no await)
                   -> _announcing = false
  [drain after P]  FrameLoop -> Deferrer.drain(): answers FIFO; an answer may command, request,
                                and so announce again; answers it defers join this drain
f6_present         presentation reads and presents; defer is a fault; only slow and SoundRequests
f7_between         save, if due; defer is a fault
(engine idle)      call_deferred / CONNECT_DEFERRED would run here (P3): not used
```

### Key Interfaces

```gdscript
# src/core/frame/deferrer.gd
## Holds answers to announcements until FrameLoop drains them (ADR-0006 Decision 8).
class_name Deferrer extends RefCounted
## deferred_calls_max comes from data (1,000); logger receives faults and skips.
func _init(deferred_calls_max: int, logger: Log) -> void
## Queues a named method (bind() allowed). Never runs it now. Refuses a null Callable, an empty
## method name or a lambda (method name begins with "<"), and any call while the phase is
## f6_present or f7_between, with one fault each and nothing queued.
func defer(answer: Callable) -> void
## FrameLoop only. Runs the queue first in, first out, including calls queued meanwhile; skips
## and logs a call whose target was freed; stops with one fault after deferred_calls_max calls and
## drops the rest; empties the queue.
func drain() -> void
## FrameLoop only, before each phase's steps. At f6_present, a non-empty queue is one fault.
func enter_phase(phase: StringName) -> void
## Calls waiting. Tests and FrameLoop's F6 check.
func pending() -> int

# The shape of every announcing base (example: Hero actions' view).
# src/gameplay/hero_actions/hero_hands_view.gd
## Read-only view of the heroes' hands, and the hands' announcements (Hero actions rule 28).
@abstract class_name HeroHandsView extends RefCounted
signal act_began(slot: int, act_slot: int, act_id: StringName, windup: float)
signal act_released(slot: int, act_id: StringName, fizzled: bool, whiffed: bool, next_length: float)
signal act_broken(slot: int, act_id: StringName, during: StringName, cause: StringName)
signal hand_changed(slot: int, old_state: int, new_state: int, length: float)
signal hero_ready(slot: int)
signal up_changed(slot: int, old_slot: int, cause: StringName)
signal press_refused(button: StringName, slot: int, reason: StringName)
## True only while this owner is emitting one change's announcements. Tests and debug asserts only.
@abstract func is_announcing() -> bool
# ... the read-only queries of rule 28 are Hero actions' stories'.

# Likewise, each with is_announcing() and Decision 11's signals:
#   src/gameplay/creatures/creatures_view.gd     @abstract class_name CreaturesView extends RefCounted
#   src/gameplay/roster/roster_view.gd           @abstract class_name RosterView extends RefCounted
#   src/gameplay/movement/party_body_view.gd     @abstract class_name PartyBodyView extends RefCounted
#   ModeRequests (ADR-0004), PartyStats, StrikeSink, ConditionsView (§ 13.4, widened as above)

# src/app/wiring.gd
## Every connection in the game. Called once by App in Boot, in the wiring order (Decision 4).
class_name Wiring extends RefCounted
## One per listening module; each connects with no flags, handlers named _on_<signal>.
func wire_hero_actions(hands: HeroActions, party: PartyStats, hits: StrikeSink,
    conditions: ConditionsView) -> void
func wire_conditions(conditions: Conditions, party: PartyStats, hits: StrikeSink,
    roster: RosterView) -> void
# ... wire_<module> for each module of Decision 4's list.

# A listening module's teardown (every listener has this, ADR-0005):
## Disconnects every connection made to this object and clears its stored Callables.
func teardown() -> void:
	for c: Dictionary in get_incoming_connections():
		(c["signal"] as Signal).disconnect(c["callable"])
```

Handler shape, for programmers (in Conditions):

```gdscript
## Heroes and party rule 19 / Conditions rule 18: answer, never act here.
func _on_hero_down(slot: int, reason: StringName) -> void:
	_deferrer.defer(_end_passing_on_down.bind(slot))

## Runs at the drain after the phase of the announcement (ADR-0006 Decision 7).
func _end_passing_on_down(slot: int) -> void:
	...   # a command on its own state; announces ended / mark_lost in its own block
```

Names checked by eye against `Object`, `RefCounted`, `Node`, `Resource`, `CanvasItem` and
`Control`: `defer`, `drain`, `enter_phase`, `pending`, `teardown`, `is_announcing`, the signal names
and `Wiring`'s methods shadow none. `get_incoming_connections` is `Object`'s own and is called, not
redefined. P4's prototype of `Deferrer` parsed in 4.7.2; the view classes were not parsed.

### Implementation Guidelines

1. A module must announce only through signals declared on its narrow base (or on itself when no
   narrow reader needs them), emitted with `signal.emit(...)`; `emit_signal("...")` must never be
   used (CI grep).
2. An owner must finish its whole change before the first emit, and must wrap one change's emits in
   its `_announcing` flag; every command must refuse with one fault while `_announcing` is set.
3. Only `src/app/wiring.gd` may call `.connect(` on a game signal (CI grep, kit internals exempt by
   path); connections must pass no flags; `CONNECT_` must not appear in `src/` (CI grep).
4. Handlers must be named `_on_<signal>` and must only record into the module's private state or
   call `_deferrer.defer(...)` with a named method (or its `bind`). They must never call a command,
   a Game flow request, `emit`, `await`, `call_deferred` or `set_deferred`.
5. Presentation modules must not hold a `Deferrer` and must not call any command except
   `ModeRequests.slow` and `SoundRequests` from their `f6_present` step.
6. `defer` must be given a named method; never a lambda.
7. No module may rely on its own answer having run inside the step that caused it; within a step it
   reads owners' current state through queries (§ 6.5).
8. An announced record must not be changed by anyone after the emit.
9. Every listening module must have `teardown()` doing Key Interfaces' disconnect loop.
10. Each owner's story must include the order test and the `is_announcing` test of Validation 2
    and 3; each listener's story must include the purity test of Validation 5.

## Alternatives Considered

### Alternative 1: one global event bus

- **Description**: one object with every signal (or `emit(event_name, payload)`), injected
  everywhere; listeners connect to it.
- **Pros**: one place to connect; owners need not know listeners.
- **Cons**: hides which system owns a fact; the fixed per-owner orders become a property of
  whoever emits first; a fake of one owner would have to drive the bus; a string-named event loses
  typed arguments.
- **Estimated Effort**: about the same.
- **Rejection Reason**: § 7.1 already rejects it; the per-owner orders of five documents are only
  readable from code when the signals live on the owner.

### Alternative 2: the engine's own deferral (`CONNECT_DEFERRED`, `call_deferred`)

- **Description**: listeners connect deferred, or handlers call `call_deferred` for their answers.
- **Pros**: no game code for a queue.
- **Cons**: runs after F7 (P3), so an answer misses F5's count and F6's picture of the frame and
  lands outside the phase order; no cap, no fault for a lambda, no named drain points to test.
- **Estimated Effort**: less code, more breakage.
- **Rejection Reason**: it breaks the frame order of ADR-0004 and HUD rule 3.

### Alternative 3: answers run at once after the one command that announced

- **Description**: the "other reading" of rule 19. Each outermost command drains at its end
  (`begin_change`/`end_change` around commands, or `Deferrer.run(change)`).
- **Pros**: the answer is as close as it can be to its cause; a second strike in the same step sees
  a woken sleeper.
- **Cons**: drains inside steps break § 7.3 rule 3; nesting needs a depth count that an early
  `return` can leave stuck (LP 5); every command must be wrapped, or the guarantee is lost silently.
- **Estimated Effort**: higher, and harder to test.
- **Rejection Reason**: version 1 of the architecture had it and both reviews rejected it (TD B3,
  LP 5). Decision 7 shows the one outcome that differs and the narrower remedy for it.

### Alternative 4: handlers act at once (no deferral)

- **Description**: a listener calls commands from its handler.
- **Pros**: simplest code.
- **Cons**: breaks rule 19 outright; nests emissions across owners, so the documents' orders mix;
  runaway re-entrancy has no engine guard (P1b).
- **Rejection Reason**: contrary to the documents.

### Alternative 5: typed observer interfaces instead of signals

- **Description**: each owner keeps `Array[HandsListener]` of objects implementing an `@abstract`
  listener interface with one typed method per announcement; it calls them in a loop.
- **Pros**: argument types and counts are checked at parse, not at emit (P1g); a direct call is
  cheaper than an emit (0.81 µs for four calls against 0.75 µs for one emit with four listeners:
  about the same, P2).
- **Cons**: every listener must implement every method of the interface or the owner must have
  one interface per listener kind; registration and removal become our code; the architecture,
  the reviews (LP-S1) and the fakes of § 11.2 are written for signals.
- **Rejection Reason**: Decision 10's static wiring check gives the parse-time safety for the cost
  of one test, without the boilerplate.

## Consequences

### Positive

- For any event, the catalogue names its base, signal, arguments, phase and listeners.
- Every answer runs at a named point, in a known order, inside the frame; HUD rule 3 holds.
- Breaches are caught by tests (Validation), not by review: purity, re-entry, order, wiring.
- Removing presentation cannot change an outcome: it holds no `Deferrer` and calls no command.

### Negative

- Every answer is a named method plus a one-line handler: more methods than inline code.
- Two strikes in one step see a sleeper asleep (Decision 7); the owners may want otherwise.
- The wiring test does work the engine does not do (argument types), and must be kept.

### Neutral

- The architecture's § 7.2 "`CONNECT_DEFAULT`" becomes "no flag"; § 13.4's `ConditionsView`
  arguments widen; four new view bases carry signals.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| An engine upgrade changes listener order or emission snapshots | `app_wiring_test.gd`'s order check; P1 rerun | Owners call listeners from an ordered list (Alternative 5) for the signals with more than one deferring listener |
| A wrong-typed handler is silent in play and in `run.sh` | Decision 10's static check fails; until `run.sh` is changed, nothing else | The runner change asked in Decision 10 |
| A handler calls a command on another owner (not its own) | The purity test (Validation 5); the per-owner re-entry check catches only its own owner | Review of `_on_` methods; a CI lint over `_on_` bodies if breaches recur |
| The owners read rule 19 the other way | Their answer to the open question | Hits calls a "took harm" command on `ConditionLayer` inside the strike (Decision 7); the drain stays where it is |
| A drain runs 1,000 answers in play | A fault naming the method | It is a bug; the rest of the queue is dropped and play goes on |
| Per-emit cost grows on the reference machine with record arguments | ADR-0013's profile of a busy frame | Plain-value arguments for the hottest signals (`health_changed` already is) |
| The architecture's § 13.5 types and this record's widened signatures drift | A story's parse fails against § 13.4 | This record's catalogue is the newer word for signals; § 13.4 is amended by its owner |

## GDD Requirements Addressed

| Requirement | GDD rule | How this record satisfies it |
|---|---|---|
| TR-party-014 | heroes-and-party.md rule 19 (and its open question) | The nine signals on `PartyStats` in rule 19's order, emitted after the change (Decisions 6, 11); a listener's call waits and runs in order at the next drain point (Decisions 7, 8); Decision 7 answers the open question |
| TR-actions-016 | hero-actions.md rule 28 (and 29's "acted on when announced") | Seven signals on `HeroHandsView` in rule 28's order (Decision 11); staggers, marks and Down are answered at the same phase's drain, in the same frame (Decisions 5, 7) |
| TR-hits-016 | hits-damage-and-defence.md rule 26 | `strike_resolved`, `whiffed`, `staggered` on `StrikeSink`, ordered per hit and per strike; the issuer's answer and the push are directed tells, not signals (Decisions 1, 11) |
| TR-conditions-011 | conditions.md rule 21 | Nine signals on `ConditionsView` with rule 21's fields; nothing while building; listener calls deferred FIFO with rule 19's reading (Decisions 7, 8, 11) |
| TR-behaviour-016 | creature-behaviour.md rule 39 | Ten signals on `CreaturesView`, in a proposed order flagged to the owner (Decision 11) |
| TR-roster-013 | creature-roster-and-threat-reading.md rule 23 | Seven signals on `RosterView`, harmed then hurt state or died; the roster order used by Conditions rule 24 is a query, not an announcement (Decision 11) |
| TR-flow-014 | game-flow.md rule 20 | ADR-0004's three signals on `ModeRequests` in rule 20's order; listeners and their record-or-defer split, and their order, fixed here (Decisions 4, 11) |
| TR-feedback-001 | combat-presentation-and-feedback.md rules 1, 2 | Presentation holds no `Deferrer`, only records, calls only `slow` and `SoundRequests` in F6 (Decision 5); Validation 12 runs a fight with and without it |

## Performance Implications

- **CPU**: one emit with 4 listeners 0.75 µs, with 16 listeners 2.6 µs; one answer (defer plus
  drain) 0.72 µs; an empty drain 0.21 µs, eleven drains a frame about 2.3 µs (MEASURED on the
  container's CPU with plain arguments). A busy fight frame of about 60 announcements to about 4
  listeners and 20 answers: about 0.06 ms (GUESSED from those figures). The re-entry flag costs one
  `bool` read per command (not measured).
- **Memory**: one queue array, reused; one record per announced event that carries one (made once,
  § 7.2); a `bind()` holds its arguments until drained (P4).
- **Load Time**: wiring at Boot: a few hundred `connect` calls (not measured; expected well under
  1 ms).
- **Network**: none.

## Migration Plan

None: no code exists yet. The first story builds `Deferrer` with Validation 1's tests (P4's
prototype is a starting point, outside the repository), after `ClockView`/`ClockWriter` and before
`FrameLoop` (ADR-0004's migration plan). Then `src/app/wiring.gd` with an empty wiring order and
`app_wiring_test.gd`'s order and static checks, so every later owner's first signal is checked from
its first story.

**Rollback plan**: if the reading of Decision 7 is overruled, only the owners' rules 16 and 26
change (Decision 7's remedy); the `Deferrer` and the drain points stay.

## Validation Criteria

Unit tests (the project's runner, no tree):

1. `Deferrer`: rules 2, 4, 5, 6 and 7 as Decision 8 states them, including a lambda refused with
   `<anonymous lambda>` in the fault, `bind` allowed, the dropped count after the cap, a re-entrant
   `drain` refused (P4 passed all but the last, which was not written).
2. Per owner (Game flow, Heroes and party, Hero actions, Hits, Conditions, Creature behaviour, the
   roster, Movement): a recording listener connected to every signal of its base; each change in the
   owner's document produces exactly its announcements in Decision 11's order, and none when nothing
   changed.
3. Per owner: a listener that defers an answer checking `is_announcing()`: false when drained (rule
   8); and a listener that calls one of the owner's commands from its handler: one fault, no change.
4. Per owner: `is_announcing()` is true inside a handler and false before and after the block.
5. Purity, per listening module: each `_on_` handler is called with argument values from a fixture,
   with every owner faked (`FakeParty`, `RecordingStrikeSink`, `RecordingConditionLayer`,
   `RecordingModeRequests`, and fakes of the new views); no command or request is recorded on any
   fake, and only the module's own state or `pending()` changed.
6. Presentation modules: built without a `Deferrer`; their handlers pass test 5 with `pending()` not
   even reachable; their `present` records no command but `slow` and `SoundRequests`.

Integration tests (in the tree, `tests/run.sh`):

7. `app_wiring_test.gd`: after Boot, (a) three recording listeners run in connection order; (b) every
   game signal's `get_connections()` lists handlers in the wiring order; (c) every connection's
   `flags` is 0; (d) Decision 10's static check of declared type, arity and argument types; (e)
   every holder's `_deferrer` `is_same` as `frame_loop.deferrer()`; (f) no presentation module has a
   `_deferrer`; (g) after `teardown()` of every module, no connection remains on any owner.
8. Decision 7's worked example run with a real `FrameLoop`, Heroes and party, Hits, Hero actions,
   Conditions and a scripted creature: the recorded order of announcements and answers is the one
   shown; both answers run after the last W2 step and before the first W3 step.
9. § 7.3 rule 9: a creature strike that downs a hero and lays a condition: strike announcements,
   then `laid`, then Hero actions' and Conditions' answers.
10. The reading pinned: two hero releases in one W1 against one sleeping creature both find it open;
    Asleep ends `woken` at W1's drain. (If the owners overrule, this test changes with them.)
11. A `defer` from an `f6_present` step records the fault (ADR-0004's Validation 9, shared).
12. TR-feedback-001: a recorded fight run with `slowed_moments` Off, with and without HUD and Combat
    presentation built: the play state after every frame (pools, hands, minds, conditions, bodies)
    is equal.

CI greps (a story adds them to the grep script): `.drain(` and `.enter_phase(` outside
`src/core/frame/`; `CONNECT_` in `src/`; `emit_signal(` in `src/`; `.connect(` outside `src/app/`
and the kit's folder; `call_deferred` and `set_deferred` (ADR-0004's list).

On a real machine: none is needed for correctness (no device is involved). P2's costs again on the
reference machine when ADR-0013 names one.

## Related

- `docs/architecture/architecture.md` § 5.2, § 6.2, § 6.5, § 6.8, § 7.1 to § 7.4, § 11.2, § 13.2 to
  § 13.5, § 16 principles 5, 6, 10, § 19 rows 16 and 23, § 20, § 21 (TD B3, TD A6, LP 5, LP-S1,
  LP-S8, LP-V1, LP-V3)
- ADR-0004 (Decisions 1, 3, 8, 9, 11; Key Interfaces): the phases and drain points this record
  answers into
- ADR-0005: lifetime, injection and `teardown` (assumptions under Decision 3)
- ADR-0008, ADR-0009, ADR-0010, ADR-0011, ADR-0012: the later owners of signals listed in Decision 11
- `design/gdd/heroes-and-party.md` rules 9, 10, 19, 20 and its Open Questions;
  `conditions.md` rules 16, 18, 21, 22, 25; `hero-actions.md` rules 20 to 22, 28, 29;
  `hits-damage-and-defence.md` rules 21 to 23, 25 to 27; `creature-behaviour.md` rules 7, 10, 33,
  34, 38, 39; `creature-roster-and-threat-reading.md` rule 23; `game-flow.md` rules 10, 11b, 17, 20;
  `party-movement-and-camera.md` rule 22; `combat-presentation-and-feedback.md` rules 1 to 3, 48;
  `hud.md` rules 3, 7, 17, 30; `sound-playback-and-mix.md` rule 21; `interface-foundation.md` rule 19
- `tests/README.md` and `tests/run.sh` (the runner; Decision 10's ask)

## Review record

Written 2026-12-12; not yet reviewed.
