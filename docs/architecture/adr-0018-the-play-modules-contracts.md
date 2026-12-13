# ADR-0018: The play modules' contracts: party stats, hands, strikes, conditions, creatures

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-13

## Last Verified

2026-12-13, against Godot 4.7.2.stable.official.ed1daf0bf, Linux, headless, in the agents' cloud
container. One probe, kept in `prototypes/adr-probes/adr-0018/` (`p1.gd`, run as its README
says):

| Probe | What it showed (MEASURED) |
|---|---|
| P1 typed arrays and records across an `@abstract` base | An `@abstract func apply(changes: Array[ModifierChange], out: ChangeAnswer) -> bool` overridden by a real class and a fake: both called through a variable typed on the base, each filled the caller's `out` record. A `Dictionary[StringName, float]` parameter on an abstract method passed through. An abstract method with a default argument (`b: int = 3`) overridden with the same default: the default reached both overrides (5 and 6), an explicit value too. **An untyped `Array` passed where `Array[ModifierChange]` is declared is a run-time script error** ("does not have the same element type"), so callers build typed arrays |

Taken from other records' probes, not repeated: a subclass missing an abstract override is a parse
error, and a base may declare signals that fakes emit (ADR-0005 P1); an enum of a global class
travels in a signal (ADR-0006 P9); typed dictionaries hold (ADR-0014's `Dictionary[StringName,
FigureKind]`). Every method and class name added here was searched in the 4.7.2 class reference
(`godot --doctool`, not kept): none is a member of `Object`,
`RefCounted`, `Node` or `Resource`, and no class name is an engine class.

Not measured: the cost of any rule function (no code exists); release builds; Windows or macOS.

## Decision Makers

The coordinating agent of the architecture work, and the agent who wrote this record (an
architecture agent in the lead-programmer seat). The owner has delegated design and technical
decisions to the agents and may overrule any of them. Reviews are listed in the Review record.

## Summary

The five play modules (Heroes and party, Hero actions, Hits, Conditions, and the creatures' two,
Creature behaviour and the roster) show each other only the narrow `@abstract` bases ADR-0005 and
ADR-0006 name, and this record writes those bases whole: every query and command, every record that
crosses an edge, and who implements and holds each. Hits harms through one receiver interface,
`HarmReceivers`, which Heroes and party implements for heroes and the roster for creatures; cover
and "open" reach Hits through two one-method sources. Kinds of harm are a Hits table that
Conditions extends with its own rows file. Rule code is held in three forms: pure static functions
in `<module>_formulas.gd` and `<module>_rules.gd` over plain records and sealed data rows, one state
store per module, and the module class as glue that steps the store on the world clock, calls the
rules, calls out between bursts and announces. Every rule is pinned by a unit test that builds no
module at all.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (GDScript classes, typed collections, abstract bases); gameplay code only |
| **Layer** | Core and Feature (the play modules) |
| **Knowledge Risk** | HIGH (`@abstract` and typed dictionaries are past the model's knowledge; `VERSION.md`) |
| **References Consulted** | `VERSION.md`; `breaking-changes.md` (4.7: an override of a typed method inherits its return type and needs an explicit `return`); `current-best-practices.md` (`@abstract`); `deprecated-apis.md` (nothing used here); no module file covers this domain. ADR-0005 P1, ADR-0006 P9 |
| **Post-Cutoff APIs Used** | `@abstract` (4.5; ADR-0005 P1, P1 here); typed `Dictionary[K, V]` (4.4; P1 here) |
| **Avoided** | Untyped `Array` and `Dictionary` in any signature (P1: an untyped array is a run-time error); variadic parameters; default arguments on abstract methods (they work, P1, but a fake that forgets one compiles and changes a caller's meaning, so none is used); inner classes for any record that crosses an edge (ADR-0006 Decision 2); any engine call in rule code |
| **Verification Required** | On an engine upgrade: P1 (typed array and typed dictionary parameters through an abstract base) |

> Knowledge Risk is HIGH. This record must be validated again if the project moves to another
> engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0017 (`PartyViewSource`), ADR-0003 (what H&P and Conditions save), ADR-0004 (steps and phases), ADR-0005 (bases, adapters, `bind_*`, building step, streams), ADR-0006 (signals, bursts, answers), ADR-0007 (tables, `extra_rows_file`, `ref`), ADR-0010 (bodies, `Strike` shape fields, `StrikeIssuer`, `PushSink`, rays), ADR-0011 (`HeroPicks`), ADR-0014 (the creature view's fields). All Proposed |
| **Enables** | The first stories of Heroes and party, Hero actions, Hits, Conditions, Creature behaviour and the roster; the HUD's aim mark (TR-hud-014); Figures' state source (ADR-0014); ADR-0013's read-ray row |
| **Blocks** | Every story of the six play modules named above |
| **Ordering Note** | This record takes over `architecture.md` § 13.4's three method lists and § 13.5's "owners' stories" rows. ADR-0017 (the party view, Proposed, written alongside) owns the view line; this record only reads its `PartyViewSource` (Decision 13). No record this one depends on depends on it |

## Context

### Problem Statement

The architecture review of 2026-12-13 graded 14 requirements of the four play documents as gaps
and 9 more as partial, because the calls the play modules make on each other lived only in
`architecture.md` § 13.4 "until the owners' stories are written". Four story streams written apart
from one list would drift: two names for one query, a record typed three ways, a rule coded inside
a module so it cannot be tested alone.

### Current State

No game code exists. ADR-0005 names the bases (`PartyStats`, `PartyPools`, `StrikeSink`,
`ConditionsView`, `ConditionLayer`) and shows `Conditions` whole; ADR-0006 gives every signal and
the burst order; ADR-0010 gives `Strike`'s shape fields and the reply path; ADR-0011 asks for
`HeroPicks`; ADR-0014 asks for the creature view's fields.

### Constraints

- ADR-0005: dependencies through `_init` or `bind_*`; bases hold no state; an adapter holds
  `Callable`s of its owner, never the owner; only Hits and Conditions hold each other.
- ADR-0006: a handler records or defers; calls into another owner only between bursts; every type
  in a signal is a global `class_name`; a hero is its slot, `int` 0 to 3; any bearer a `BearerId`.
- ADR-0004: every step is `func(clocks: ClockView) -> void`; time only from `ClockView`.
- § 16: gameplay values are data; gameplay modules touch no engine API but `WorldQuery` and the
  `MoverRegistry`.

### Requirements

- A programmer can write each module's public surface, its fakes and its rule tests from this
  record without asking.
- Every rule named by a GDD row in "GDD Requirements Addressed" has one class, one data table and
  one unit test.

## Decision

### Decision 1: how rule code is held

Every module is written in three layers, so that each rule is tested with no module, no tree and
no fake:

| Layer | Form | May touch | Tested by |
|---|---|---|---|
| **Formulas** | `static func` in `src/<module>/<slug>_formulas.gd` (`class_name PartyFormulas`, ...): one GDD formula each, arguments plain values, result a value | Nothing but its arguments | A table test per formula, with the GDD's examples and boundaries |
| **Rules** | `static func` in `<slug>_rules.gd` (`PartyRules`, `ActionsRules`, `HitsRules`, `ConditionRules`, `RosterRules`): one judgement or transition each, over plain records and sealed data rows, writing the answer into a caller-owned `out` record | Its arguments; a `ChanceSource` argument where the GDD draws chance | A test per rule, with records built by factories (`tests/support/factories/`) |
| **State** | One store per module (`ModifierBook`, `HandsState`, `ConditionsTable`, `ShotsInFlight`, `CreatureTable`): plain `RefCounted` records with typed fields, no methods but `clear()` and small lookups | Nothing | Through the rules that read and write it |
| **Owner** | The module class (`HeroesAndParty`, ...): checks a call, calls the rules on its store, calls other owners between bursts, announces | Its store, its handed bases, `Deferrer`, `Log` | Module tests with ADR-0005's fakes (announcement order, refusals, faults) |

Rules for the layers:
- **Time**: a step reads `clocks.world_step()` once and passes it as `dt: float` to the rules; a
  rule never holds a `ClockView`. A rule keeps a remainder (Hero actions rule 29) by returning it in
  its `out` record. Comparisons with an allowance (Conditions rule 24's 1 ms) live in the rule.
- **Chance**: only Hits draws (its `hits` play stream, ADR-0005 Decision 7). The stream is an
  argument of the rule that draws (`HitsRules.pick_hero(..., chance: ChanceSource)`), so a test
  passes `FixedChance`. Hero actions, Conditions, Creature behaviour and the roster draw nothing.
- **State in one place**: only the owner writes its store; a rule writes only the `out` it was
  given or the store record passed to it. No rule calls another module.
- **Data**: a rule takes the module's sealed tuning record (ADR-0007) and rows as arguments, never
  a constant.

Why: the GDDs' Acceptance Criteria are mostly rule tables; a rule that is a static function over
records is the cheapest thing to pin, and the owner shrinks to the parts that need fakes.

### Decision 2: the records that cross an edge

Every record below is a global `class_name extends RefCounted` with typed `var`s, in the owning
module's folder. They are **caller-owned and reused**: the caller makes one at set-up and passes it
as `out`; the callee clears and fills it. A record announced in a signal is made once per event
(ADR-0006 Decision 2). No `Dictionary` crosses an edge except the typed stat bases of Decision 3.
Enums sit on the class that owns the meaning (`PartyStats.Band`, `HeroHandsView.Hand`).

Each record's owner is the module whose folder it is in (Key Interfaces); `BearerId` stays
architecture § 13.5's (`kind`, `slot`, `creature`), unchanged.

`HitResult` is the element of ADR-0010's `StrikeAnswer.hits`, which that record names and leaves
to Hits; its fields are here.

### Decision 3: Heroes and party's surface (`PartyStats`, `PartyPools`)

Taken from § 13.4 with four changes, each because a GDD answer had nowhere to go:
1. **`apply(changes, out: ChangeAnswer) -> bool`** (was `-> void`). Rule 16 and ruling R91: the
   list is judged change by change against the state the earlier ones leave, on a scratch copy of
   the bearer's entries (`PartyRules.check_list`); if any would be refused, nothing is made and
   `out` names the first failing index and its reason. Conditions needs that reason for
   `not_laid(..., party_reason)` (Conditions rule 5). Only on success is the book changed, finals
   worked out once lower tiers first, pools cut once, and one `stat_changed` made per stat that
   ended different (R86), lowest tier first, in one burst.
2. **`change_health` and `change_mana` take `out: PoolAnswer`** (rule 8 answers the applied amount
   and, for health, `went_down`; refusals have a reason). Hits' hero receiver reads it.
3. **`add_creature_bearer(id, bases: Dictionary[StringName, float]) -> bool`** (was an untyped
   `Dictionary`, `-> void`): typed (P1); false with a fault when `id` is not a creature id, is in use,
   or a base names a stat the creature catalogue lacks. `remove_creature_bearer(id) -> bool` refuses
   a hero or the party with the reason `not_a_creature_bearer` (rule 12a). **The caller of both is
   Creature behaviour** (its rule 1; ruling R46; roster GDD line 226), never the roster: when it makes
   a creature in the place's creature task, and when the body is removed on `area_left`. Both are
   accepted in every party state; only `stat_changed` is announced for a creature bearer.
4. **`list_stat(bearer, stat_name, out: StatListing) -> bool`** (new, rule 17): base, each modifier
   with label, value, source, stack key and counted or ignored (rule 15), and the final value.

Queries added for readers the GDDs name (HUD, hero sheet, Hits, Hero actions): `edge_of`,
`natural_of`, `health_of`, `mana_of`, `band_of`, `party_state`, `hero_of`. A query that names a
removed or unknown bearer returns the neutral value (`0`, `false`) and logs one fault.

Commands that only undesigned systems call stay on the concrete `HeroesAndParty` until their caller
is designed, then move to a base: `raise_natural` (18, 19, 23), `restore_hero`, `restore_party`
(15). `party_pools()` is the `PartyPools` adapter (§ 13.4 called it `pools()`; renamed so the
adapter's role is in its name, as `hero_receivers()` and `build_part()` are).

**The catalogue** (rule 12): each module's `<slug>_stats.json` rows become `StatDef` records
(ADR-0007's TR-party-008 row: keyed by `name` and `bearer`). App hands each module's rows to
`HeroesAndParty.register_stats(rows)` at stage 9 and calls `close_catalogue()` after the last; a
repeat or a tier breach is refused with a report (ADR-0007 Decision 5). A stat's base is one of five
kinds, a `word` field `base` of the row: `natural` (an attribute's natural value), `constant`
(`base_value`), `per_edge` (`per_edge` times the edge of `attribute`: so `haste_per_edge`,
`might_per_edge`, `lean_per_edge` and `hold_per_edge` are those stats' `per_edge` fields in their
owners' files), `calling` (formulas 3 and 4, H&P's own two rows), `creature` (from
`add_creature_bearer`'s bases). Every other system's stat base is data, so H&P computes every
final value without calling its owner.

### Decision 4: the receiver

Hits rule 2's receiver is one base, `HarmReceivers` (`src/gameplay/hits/harm_receivers.gd`), every
method taking a `BearerId`: `side_of`, `can_be_harmed`, `is_untouchable`, `is_immune_to_harm`,
`fortune_edge`, `take_harm(bearer, amount, reason, out: HarmTaken)`.

| Implementer | Made by | Answers |
|---|---|---|
| Heroes (`kind` HERO) | `HeroesAndParty.hero_receivers()`, an adapter | side `party`; can be harmed while Standing; untouchable false (no designed rule marks a hero; 39's staged moments will); immune to no kind of harm (Hits rule 2: "Heroes have none"); Fortune edge from final Fortune (formula 2); `take_harm` is `change_health(slot, -amount, reason, out)` |
| Creatures (`kind` CREATURE) | `Roster.creature_receivers()`, an adapter | side from the kind (`hostile` this pass); can be harmed while alive (roster rule 4); untouchable false until 38 or 39 adds a setter; immune by the kind's `immune_to` harm kinds; the kind's Fortune edge; `take_harm` lowers health (roster rules 4 and 7) and bursts `creature_harmed` then `hurt_state_changed` or `creature_died` |
| The router | App, at stage 9: `Receivers.new(heroes, creatures)` | Sends each call to the implementer of the bearer's kind; the party (`kind` PARTY) is never a receiver (Hits rule 4 picks heroes first), so a call naming it is one fault and the neutral answer |

Hits and Conditions are each handed the router as `HarmReceivers` in `_init` (Conditions' check 2,
"cannot be harmed now ... is untouchable", asks the same question Hits does).

**Touched earlier in the frame** (Hits rule 27): every loss of health goes through Hits (rule 1), so
Hits keeps the bearers whose `HarmTaken.went_down` it saw, with the `frame_index`, in its store. A
receiver that cannot be harmed and is in that list this frame is touched for 0; one that cannot be
harmed and is not, is not touched. No receiver keeps a per-frame flag for Hits.

Why one base with a router: a single "take harm" door is Hits rule 1's whole point, and the router
lets a Hits test pass one recording fake for both kinds.

### Decision 5: Hits' surface (`StrikeSink`) and the strike's harm fields

`StrikeSink` keeps § 13.4's `strike(blow)` and `is_announcing()` and gains `accounts(out)` (rule 25:
the last `account_keep` hit accounts, oldest first; was `Hits.last_accounts`, moved to the base
because its readers hold the base) and `is_harm_kind(kind_id)`.

`Strike` is one class (`src/gameplay/hits/strike.gd`): ADR-0010's shape fields and rule 5's harm
fields one to one (Key Interfaces). The label is a text key (`act.<id>.name`,
`creature.act.<id>`, `cond.<id>.name`); `label_slot` is the hero whose name the account shows
before it (rule 13's "made from the hero's name and the act's name"), `-1` for none. Text is
made only by readers.

`strike()` first runs `HitsRules.strike_fault(blow, tuning, kinds) -> StringName`: a field outside
rule 5's limits, an unknown kind (Decision 7), an empty label, a strike while the world is not
Running, or a striker that went down in an earlier frame: refused, reported (a fault), nothing
touched, and the issuer told nothing. The same static function is the row check that Hero
actions' and Creature behaviour's schemas run on their act rows at Boot ("a strike Hits would
refuse", Hero actions rule 11; roster rule 1), so the two checks cannot drift.

Records: `HitResult` is rule 26's per-hit entry; `BlowAccount`, which § 13.5 named without fields,
is the whole strike's report that `strike_resolved` carries (ADR-0006 announces once per strike);
`HitAccount` is rule 25's account of one hit, every part by name.

The rules (Decision 1): `HitsRules.reach_touches`, `burst_touches` (formulas 1 and 9, arithmetic on
cylinders from the registry); `order_reach`, `order_burst` (rule 13, TR-hits-008: candidates in, the
first `most_receivers` out, ties by bearer order; no chance); `pick_hero` (rule 14 and formula 2,
cover first, draws one `next_int`); `lean`, `quality` (formulas 3 and 4, one `next_int(1, 100)`
unless open); `harm` (formula 5, one `next_int(low, high)`, one rounding); `staggers` (formula 6,
`stagger_rest`); `fall_cost`, `return_cost` (formulas 7 and 8, `fall_merge_time`). Draw order per
hit is fixed: hero pick, quality, harm, so supplied rolls reproduce a fight (AC-43).

### Decision 6: cover and open, the two one-question sources

- **Cover** (Hero actions rule 23 read by Hits rule 14): `CoverSource.covering(out: Array[int])`
  fills the slots of heroes whose hand is Holding a `cover` act, in slot order. Hero actions makes
  it (`cover_source()`, an adapter). Hits asks it once per `one` blow on the party and keeps only
  Standing slots; the draw is among those if any. It is a query, so it is answered from Hero
  actions' state as it stands: a hold that ended earlier in the frame (W1) is no longer covering
  when a creature's blow lands in W2 (Hero actions rule 29).
- **Open** (Hits rule 16): `OpenSource.is_open(creature: BearerId) -> bool`, Creature behaviour's
  adapter (`open_source()`). A creature whose kind is `never_open` answers false there.

Both are handed to Hits by **`Hits.bind_actors(cover: CoverSource, open: OpenSource, party_push:
PushSink, creature_push: PushSink)`**, once, at stage 9 after Hero actions, Creature behaviour and
Movement are built (they hold `StrikeSink`, so they come after Hits). Before it, a strike that needs
one of them logs one fault and does nothing (ADR-0005 rule for `bind_*`). Adapters hold `Callable`s,
so no reference cycle is added (ADR-0005 Decision 3 rule 4). A push Hits hands `creature_push` is
Creature behaviour's to carry; what it cannot spend this frame rides into the next (ruling Name 12,
ADR-0010's record). This record reads no ground kind (Name 7 is ADR-0010's `ground_kind`).

### Decision 7: the kinds of harm

- **The table** `assets/data/hits/hits_kinds.json`, owned by Hits' schema, rows `HarmKind`:
  `id` (`ident`), `name_key` (`text_key`, `harm.<id>.name`), `armour_meets` (`flag`). Hits' own
  row: `bodily`, `armour_meets: true`. `REFUSE_ROW` on a bad row.
- **A second owner's rows** by ADR-0007 Decision 2's means: Conditions' schema declares
  `extra_rows_file(&"conditions_harm_kinds", 1, true, &"hits_kinds")`, a file
  `assets/data/conditions/conditions_harm_kinds.json` holding `venom`, `armour_meets: false`
  (Conditions rule 23). Its rows are checked by Hits' `RowSpec`, follow Hits' own, share one id
  space. Spells and schools (11) adds its file the same way.
- **The ward stat**: each kind brings `ward_<id>` for heroes and for creatures (Hits rule 18). It is
  a row of the adding owner's `<slug>_stats.json` (`conditions_stats.json` carries `ward_venom`,
  base `constant` 0, for `hero` and `creature`). Hits' schema adds a cross-file check: a kind row
  whose two ward rows are missing is refused (`REFUSE_ROW`), so the kind is absent.
- **Refs**: Conditions' tick `harm_kind`, act rows' `kind` and roster act weights' `kind` are `ref`s
  to `hits_kinds` (ADR-0007), so a row naming a refused kind is refused at Boot.
- **At run time** Hits holds the kinds as `Dictionary[StringName, HarmKind]`; `strike()` refuses an
  unknown `kind_id` (Decision 5). `is_harm_kind` is the same lookup, for tests and the act check.

### Decision 8: Conditions' surface (`ConditionsView`, `ConditionLayer`)

`ConditionsView` (read; held by HUD, Hero actions, Creature behaviour, App's figure adapter) keeps
§ 13.4's `list` (rule 20) and adds `describe_bearer` (rule 20's hold, steadied and immunities),
`has_mark` (rule 14's question), `carries` and `face_of` (rule 22).

`ConditionLayer` (commands; held by Hits, Hero actions, Creature behaviour, and later 11, 15, 22)
keeps `lay(request, out)` and adds `cure(request: CureRequest, out: CureAnswer)` (rule 17),
`lift(bearer, kind_id)` (rule 16's `lifted`), `grant_immunity(bearer, target, source)` and
`withdraw_immunity(bearer, target, source)` (rule 7; Decision 9). `LayRequest` carries rule 5's
call one to one, the hit's `HitResult` and the strike's shape when it rode on a blow;
`LayAnswer.result` is one of rule 5's answer words; `ConditionState` is rule 20's line.

The rules: `ConditionRules.judge_lay` (rule 5's nine checks in order, TR-conditions-005 and 008:
the cap of 12, steadied, one `no_acts` at a time, a hero's bar only on a reach, shot or burst);
`dose` (rule 9 and formula 4: weaker, renewed, replaced; the clock only runs down);
`step_condition` (rule 24: count down, ticks due with the 1 ms allowance, ended); `marks_after`
(the union of marks, for `mark_gained` and `mark_lost` once per change); `cure_reaches` (formula 5);
`face` (rule 22). Formulas 1 to 3 and 6 in `ConditionsFormulas`.

### Decision 9: immunity grants, and the order of the building step

**Grants** (Conditions rule 7, TR-conditions-020): `grant_immunity(bearer, target: StringName,
source: StringName)`. `target` is a kind id or a family word (`body`, `mind`, `boon`); Conditions'
schema reserves the three family words as kind ids (`not_in`). A grant ends at once every
condition it covers on that bearer, reason `immune` (announced, unless building). Grants are kept
per source, so `withdraw_immunity` from one source leaves another's. Not saved (rule 25).

**A creature's own immunities** (roster rules 1 and 8, data) are granted the same way, so there is
one list and one listing: Creature behaviour, as it makes a creature (Decision 12), grants each
entry of the kind's `immune_to` conditions and families with the source `&"roster"`, the rank-5 rule
(`mind` and `blinded`) included. They go with the creature on `area_left`.

**The building step** (H&P rule 20; ADR-0005 Decision 5; ADR-0008 Decision 4's "build party",
"H&P building; Conditions rebuild") is one task, `PartyBuildTask` (task id `&"build_party"`), made
by `HeroesAndParty.build_task(from_save: bool)`. Its order, fixed:

1. H&P: No party, then Building; records from the first-party table or the store (rule 22 or 20).
2. Each `PartyBuildPart` in the array App hands by `HeroesAndParty.bind_build_parts(parts)` at
   stage 9, in this order: **modifier sources first** (Hits' starting kit, rule 24 of Hits, label
   key `hits.label.starting_kit`; later Items 22's gear, Skills 18), **then Conditions** (rebuilt
   empty, or from the store with nothing checked or announced, rule 25), **then the granting
   systems** in the order of their system numbers (none today; Items 22 first when designed). Each
   part's `rebuild_party(store: WorldState, from_save: bool)` may call `PartyStats.apply` and
   `ConditionLayer.grant_immunity`; the store is for reads.
3. H&P: finals worked out, pools held once, unset pools filled, Live; `party_ready`.

Why grants after the restore: a grant runs rule 7 and ends what it covers, so a save made under
other data can never leave a hero holding a condition it is immune to. Why one task: `party_ready`
must be the last thing the building announces (ADR-0005 Decision 5), and a split task would let
Conditions rebuild after it. Hero actions rebuilds its hands, and the combat room's draughts,
in its `party_ready` answer (ADR-0006's catalogue); Hits empties its accounts in its own
(`party_ready` gains Hits D, as the review's ADR-0006 fix list says).

### Decision 10: Hero actions' surface (`HeroHandsView`, `HeroPicks`, `HeroUses`)

`HeroHandsView` keeps ADR-0006's seven signals and gains Hero actions rule 28's queries (Key
Interfaces); its enum `Hand` is the meaning of `hand_changed`'s two `int`s.

- **The HUD's aim mark** (TR-hud-014, HUD rule 32) is two queries: `press_check(act_slot)` answers
  for the hero who is up what rule 7 would answer to a press now: `&""` if the act would begin, else
  `no_act`, `hushed`, `no_mana`, or `nobody_ready` when nobody is up (a press would be remembered,
  not begun); `act_aim(slot, act_slot)` answers `NONE`, `REACH`, `SHOT`, `BURST_AROUND`,
  `BURST_AIMED` or `COVER`. "A hand Winding up such an act" is `hand_of` plus `act_aim`. Pure
  queries over Hero actions' state, safe in F6.
- **Picks and steps** (rule 9, TR-actions-005): presses and `hero_next`, `hero_previous`,
  `hero_pick_n` come from `InputActions` events read in Hero actions' `w1_heroes` step, in
  delivery order (ADR-0009). The kit's plate click calls `HeroPicks.pick(slot)` in `f2_input`
  (ADR-0011): Hero actions' adapter (`hero_picks()`) **only records** the pick, and the step takes it
  first among that frame's events, with the same checks and answers as `hero_pick_n`. So every
  change of who is up is announced in `w1_heroes`, as ADR-0006's catalogue has it.
- **Uses from a menu** (rules 24, 24a, TR-actions-013): `HeroUses`, a base held only by the
  combat room's pause screen owner (Game flow's bare pause screen, ADR-0011), called from
  `Kit.step_interface` in `f2_input` with the world stopped: `draughts_left() -> int`, `give_draught(named_slot) -> StringName` (`&""` done, or
  `nobody_up`, `no_draughts`, `at_limit`, in rule 24a's order). A draught charges the hero who is up
  (`ActionsRules.charge_use`, formula 6), then calls `PartyPools.change_health(named, draught_heal,
  &"draught", out)` (formula 7). `charge_use(slot) -> StringName` for Items 22 is on the concrete
  class until 22 is designed. The adapter is `hero_uses()`.
- **The feet** (rule 19, TR-actions-010): at a press that begins an act whose `feet` gives a
  non-zero `ActionsFormulas.feet_percent`, Hero actions calls `PartyStats.apply` with one change:
  ADD on the party's `party_walk_speed`, PERCENT, that value, source `actions` and item
  `hand_<slot>` (one source per hand, so four winding heroes hold four modifiers under the stack key
  `act_feet`, of which the strongest counts), label `act.<id>.name`. A REMOVE of that one change at
  the release or the break. The call is made before the press's burst (ADR-0006 Decision 11). A
  refusal (only possible past `max_modifiers_per_bearer`) is one fault; the act still begins.
- **Set act** (rule 25) is `HeroActions.set_act(slot, act_slot, act_id) -> StringName` on the
  concrete class until 11, 18 or 22 is designed; rule 31's first party's acts are rows of
  `actions_first_acts.json` read at the building answer.

The rules: `ActionsRules.press` (rule 7's checks), `advance_hand` (rule 2's machine over `dt`, with
the remainder kept, rule 29), `next_ready` (rule 5 and formula 3), `charge_use` (formula 6), `aim`
(rule 14); formulas 1, 2, 4 to 7 in `ActionsFormulas`. The store `HandsState` holds four
`HandState`s, who was up last, the remembered press, the draughts left.

### Decision 11: the creature views (`CreaturesView`, `RosterView`)

ADR-0014 asked "the Roster's record, Creature behaviour's views" for the fields its
`FigureStateSource` adapter needs (TR-behaviour-022). Met field for field (Key Interfaces):
`CreaturesView.look_of(creature, out: CreatureLook)` gives the act's clip family and elapsed world
time, loop, walk or act, distance walked this frame, position, facing, `jumped`, `staged`, `flinch`
(`&""`, `&"solid"`, `&"telling"`) and `flinch_elapsed`; `RosterView.creature_of(creature, out:
CreatureFacts)` gives kind, hurt state, `alive` and `dead_elapsed` (the roster keeps the world time
of death and holds a `ClockView`); ADR-0014's `hobbled` is `ConditionsView.carries(creature,
&"hobbled")`. Both return false for a creature they do not hold, which is Figures' "free it".
Also: `is_open`, `mind_of`; `living(out)` in placement order (roster rule 2, Conditions' stepping
order), `kind_of`, `read_state(out)`. ADR-0006's signals are unchanged.

### Decision 12: making and removing a creature

Creature behaviour makes each creature in the place's creature task (ADR-0008 Decision 4), in
placement order, and for each: takes its `BearerId` from the roster (`Roster.make_creature(kind_id,
placement) -> BearerId`, which numbers it under § 13.5's invariant), sets its body in the
`MoverRegistry`, calls `PartyStats.add_creature_bearer(id, bases)` with the bases of the kind's
row (roster rule 3), and grants the kind's condition immunities (Decision 9). On `area_left` it
removes the body and calls `remove_creature_bearer(id)`; the roster and Conditions drop theirs in
their own `area_left` answers (`gone`, no announcement). A creature that dies keeps its bearer and
body until then (roster rule 7).

### Decision 13: the roster's read step

Roster rule 18 and formula 7 (TR-roster-011), as ruling Name 11 places it: **`Roster.step_read(clocks:
ClockView) -> void`, the roster's own step, registered last in `w4_bodies`** (after the creatures
walk), where ADR-0006 already announces `read_began` and `read_ended`. Contract:

1. Reads the view line from ADR-0017's `PartyViewSource.eye_pose(out: ViewPose)` (origin and
   `forward()`; the eye pose, never borrowed or kicked, as ADR-0017 Decision 2 names the read
   among its readers), handed by `Roster.bind_view` at stage 9 since Movement is built after the
   roster; and each living creature's cylinder from the `MoverRegistry`.
2. **Candidates** (`RosterRules.read_candidates`, pure arithmetic, no ray): alive, middle within
   `read_range`, and the view line passes through the body (`MoverRegistry.bodies_along` from the
   view point over `read_range`, pad 0) or the angle is within `read_cone`. Ordered by formula 7:
   through-body first by fraction, then angle, then distance, then placement number.
3. **Rays**: one `WorldQuery.ray(view_point, mid, MASK_WORLD, out)` per candidate in that order,
   **stopping at the first clear one**; that creature is looked at. Bodies never block (ADR-0010).
4. `RosterRules.step_read` advances the read machine (states table 3) by `clocks.world_step()`;
   nothing is counted while the world is stopped. Bursts `read_began`, `read_changed`,
   `read_ended`.

**Ray count**: at most one a candidate, and candidates are at most the living creatures of the
place, so **at most 24 rays a frame** (the place's creature cap, ADR-0013 Decision 8; the rule has
no cap of its own and none is added: a cap would change which creature is read). Usually 0 or 1:
the first candidate is the one the player is looking at, and its line is clear. The step reads no
engine API but `WorldQuery`. A death ends the read at once in the roster's own `take_harm` burst
(`read_ended`), not in this step.

### Architecture Diagram

```
             InputActions --events--> HeroActions (w1) --HeroPicks (kit, f2: records)
                                         | apply(feet)     spend_mana  strike   lay
                                         v                    |          |        |
 Creature behaviour (w2) --strike/lay--> | PartyStats <-------+          v        v
   make: Roster.make_creature,           | PartyPools          StrikeSink(Hits)  ConditionLayer(Conditions, w3)
   add_creature_bearer, grants           |    ^   ^                |  ^   |          |  ^
                                         |    |   +--take_harm--- HarmReceivers router (App)
                                         |    |      heroes: H&P adapter   creatures: Roster adapter
                                         |    +------ apply (modifiers), change_mana (ticks)
 Hits.bind_actors: CoverSource (Hero actions), OpenSource (Creature behaviour), PushSink x2
 Hits <-> Conditions: bind_condition_layer / bind_strike_sink (ADR-0005)
 Build: PartyBuildTask = H&P begin -> [Hits kit, (22, 18)] -> Conditions -> [grants] -> H&P end, party_ready
 Roster.step_read last in w4_bodies: candidates by arithmetic -> rays until the first clear
 Rule code: <slug>_formulas.gd, <slug>_rules.gd (static, pure) over the module's store
```

### Key Interfaces

```gdscript
# ---------- src/party/ (Heroes and party) ----------
# party_stats.gd. Signals: ADR-0006 Appendix, unchanged.
@abstract class_name PartyStats extends RefCounted
enum Band { WHOLE = 0, HURT = 1, GRAVE = 2, DOWN = 3 }
enum PartyState { NO_PARTY = 0, BUILDING = 1, LIVE = 2 }
@abstract func is_announcing() -> bool
## Final value (formula 1). Unknown bearer or stat: 0.0 and one fault.
@abstract func stat_value(bearer: BearerId, stat_name: StringName) -> float
## Rule 17: base, every modifier (counted or ignored), final. False for an unknown bearer or stat.
@abstract func list_stat(bearer: BearerId, stat_name: StringName, out: StatListing) -> bool
## Formula 2 on the hero's final attribute.
@abstract func edge_of(slot: int, attribute: StringName) -> int
@abstract func natural_of(slot: int, attribute: StringName) -> int
@abstract func health_of(slot: int) -> int
@abstract func mana_of(slot: int) -> int
@abstract func band_of(slot: int) -> PartyStats.Band
## Health 0 (rule 9). False in No party.
@abstract func is_down(slot: int) -> bool
@abstract func party_state() -> PartyStats.PartyState
## Rule 2's record (name, calling, portrait and voice sets). False in No party.
@abstract func hero_of(slot: int, out: HeroRecord) -> bool
## Rule 16, R91: judged in order on a scratch copy; all made or none. Returns out.accepted.
@abstract func apply(changes: Array[ModifierChange], out: ChangeAnswer) -> bool
## Rule 12a. Creature behaviour is the only caller. Any party state. Nothing announced.
@abstract func add_creature_bearer(id: BearerId, bases: Dictionary[StringName, float]) -> bool
## Rule 12a. Drops every modifier on it. A hero or the party: false, `not_a_creature_bearer`.
@abstract func remove_creature_bearer(id: BearerId) -> bool

# party_pools.gd: HeroesAndParty.party_pools() is the adapter (Callables only).
@abstract class_name PartyPools extends RefCounted
## Rule 8 and formula 6. Amount whole and not 0; refused in No party and Building.
@abstract func change_health(slot: int, amount: int, reason: StringName, out: PoolAnswer) -> void
@abstract func change_mana(slot: int, amount: int, reason: StringName, out: PoolAnswer) -> void
## True and taken, or refused and nothing taken (Down, too little, Building).
@abstract func spend_mana(slot: int, amount: int, reason: StringName) -> bool

class_name ModifierChange extends RefCounted
enum Op { ADD = 0, REMOVE = 1, REMOVE_ALL_OF_SOURCE = 2 }
enum Kind { FLAT = 0, PERCENT = 1 }
var op: ModifierChange.Op
var bearer: BearerId
var stat_name: StringName
var kind: ModifierChange.Kind
var value: float                 ## flat: in the stat's step; percent: whole. Never 0 on ADD
var source_system: StringName    ## &"conditions", &"actions", &"hits", ...
var source_item: StringName      ## which of its things: &"hobbled@2", &"hand_1", &"starting_kit"
var stack_key: StringName        ## &"" none (rule 15)
var label: StringName            ## a text key; never empty on ADD (rule 17)

class_name ChangeAnswer extends RefCounted
var accepted: bool
var failed_index: int            ## -1 when accepted
var reason: StringName           ## rule 13's refusal word for the first failing change

## One modifier as kept: ModifierChange's stat_name, kind, value, source_system, source_item,
## stack_key, label, and counted: bool (false when rule 15 ignores it).
class_name ModifierEntry extends RefCounted
## Rule 17: bearer, stat_name, base, stat_min, stat_max, step, final_value (float);
## entries: Array[ModifierEntry] in the order added.
class_name StatListing extends RefCounted

class_name PoolAnswer extends RefCounted
var applied: int
var went_down: bool              ## health only: Standing before, 0 after
var refused: StringName          ## &"" accepted; else the reason (rule 8, rule 12a)

## Rule 2: slot, name_text (String: the player's words, not a key), calling, portrait_set,
## voice_set.
class_name HeroRecord extends RefCounted

# heroes_and_party.gd (concrete; the parts no base needs yet)
class_name HeroesAndParty extends PartyStats
func _init(callings: Array[CallingDef], first_party: Array[FirstHeroDef], tuning: PartyTuning,
    deferrer: Deferrer, logger: Log) -> void
## Stage 9, once per module's <slug>_stats.json rows; then close_catalogue().
func register_stats(rows: Array[StatDef]) -> void
func close_catalogue() -> void
func party_pools() -> PartyPools
func hero_receivers() -> HarmReceivers
## Stage 9: modifier sources, Conditions, granting systems, in that order (Decision 9).
func bind_build_parts(parts: Array[PartyBuildPart]) -> void
func build_task(from_save: bool) -> LoadingTask
## Rule 5. The amount really added. 18, 19, 23 when designed.
func raise_natural(slot: int, attribute: StringName, amount: int, reason: StringName) -> int
func restore_hero(slot: int, reason: StringName) -> void      ## rule 21, for 15
func restore_party(reason: StringName) -> void                ## rule 21, for 15
func end_frame(clocks: ClockView) -> void                     ## step, f5_end_frame
func register_fields(store: WorldState) -> void
func save_writer() -> SaveWriter
func teardown() -> void

# party_build_part.gd
## One participant of the building step (Decision 9). No state.
@abstract class_name PartyBuildPart extends RefCounted
## store is for reads. May call PartyStats.apply and ConditionLayer.grant_immunity.
@abstract func rebuild_party(store: WorldState, from_save: bool) -> void

# party_formulas.gd and party_rules.gd (pure)
class_name PartyFormulas extends RefCounted
static func edge(attribute_final: int, baseline: int, step: int) -> int                 # F2
static func final_in_steps(base_steps: int, flat_steps: int, pct_total: int) -> int    # F1, whole
static func health_band(health: int, max_health: int, grave_pct: int, hurt_pct: int) -> PartyStats.Band  # F5
static func applied(pool: int, amount: int, pool_limit: int) -> int                    # F6
class_name PartyRules extends RefCounted
## Rule 15: marks each entry counted or ignored, in place.
static func mark_counted(entries: Array[ModifierEntry]) -> void
## Rule 16, R91: judges `changes` against a scratch copy of `book`; fills out.
static func check_list(book: ModifierBook, changes: Array[ModifierChange],
    stats: Dictionary[StringName, StatDef], tuning: PartyTuning, out: ChangeAnswer) -> void
static func raise_natural(natural: int, amount: int, natural_max: int) -> int        # rule 5

# ---------- src/gameplay/hits/ ----------
# strike_sink.gd. Signals: ADR-0006 Appendix, unchanged.
@abstract class_name StrikeSink extends RefCounted
@abstract func is_announcing() -> bool
## Resolves at once (rule 27), a shot when it arrives. Refused (fault, nothing touched) per Decision 5.
@abstract func strike(blow: Strike) -> void
## The last account_keep hit accounts, oldest first (rule 25).
@abstract func accounts(out: Array[HitAccount]) -> void
@abstract func is_harm_kind(kind_id: StringName) -> bool

# harm_receivers.gd (Decision 4)
@abstract class_name HarmReceivers extends RefCounted
@abstract func side_of(bearer: BearerId) -> StringName
@abstract func can_be_harmed(bearer: BearerId) -> bool
@abstract func is_untouchable(bearer: BearerId) -> bool
@abstract func is_immune_to_harm(bearer: BearerId, kind_id: StringName) -> bool
@abstract func fortune_edge(bearer: BearerId) -> int
## Rule 20: health is written only by the owner.
@abstract func take_harm(bearer: BearerId, amount: int, reason: StringName, out: HarmTaken) -> void

# receivers.gd: App builds it at stage 9; routes by bearer.kind.
class_name Receivers extends HarmReceivers
func _init(heroes: HarmReceivers, creatures: HarmReceivers, logger: Log) -> void

class_name HarmTaken extends RefCounted
var taken: int
var went_down: bool              ## a hero went Down, or a creature died

# cover_source.gd, open_source.gd (Decision 6)
@abstract class_name CoverSource extends RefCounted
## Slots of heroes Holding a cover act, slot order. Hits keeps the Standing ones.
@abstract func covering(out: Array[int]) -> void
@abstract class_name OpenSource extends RefCounted
@abstract func is_open(creature: BearerId) -> bool

# strike.gd: one class; shape fields are ADR-0010's (shape, reach, shot, burst, direct, issuer, ticket)
class_name Strike extends RefCounted
enum FallsOn { ONE = 0, ALL = 1 }
var striker: BearerId            ## null: the world
var side: StringName             ## party, hostile, folk, world
var harms_sides: Array[StringName] = []
var harm_low: int
var harm_high: int
var kind_id: StringName          ## a hits_kinds id
var uses_might: bool
var rolls_quality: bool
var lean: int                    ## -40 to 40
var most_receivers: int          ## 1 to max_targets_limit
var falls_on: Strike.FallsOn
var jolt: int                    ## 0 to 100
var push: float                  ## 0 to 8 m/s
var ignores_armour: bool
var ignores_wards: bool
var reason: StringName           ## blow, shot, blast, fall, return, poison, ...
var label: StringName            ## a text key; never empty
var label_slot: int = -1         ## hero whose name the account shows first; -1 none

class_name HitResult extends RefCounted
enum Quality { NONE = 0, GLANCING = 1, SOLID = 2, TELLING = 3 }
var receiver: BearerId           ## a hero (kind HERO) or a creature, never the party
var quality: HitResult.Quality   ## NONE when touched for 0 (rule 27) or immune
var harm_worked: int
var harm_taken: int
var went_down: bool
var staggered: bool
var pushed: bool
var immune: bool
var turned: bool                 ## armour took turned_share or more
var place: Vector3               ## rule 26's place of the hit

class_name BlowAccount extends RefCounted     ## what strike_resolved carries: one strike
var shape: int                   ## Strike's shape enum (ADR-0010)
var kind_id: StringName
var reason: StringName
var label: StringName
var label_slot: int
var striker: BearerId
var source_point: Vector3        ## rule 22's source
var hits: Array[HitResult] = []
var accounts: Array[HitAccount] = []

## Rule 25, one hit, every part by name, each a typed var: label, label_slot, striker, receiver,
## hero_odds (float), was_open, quality_roll, lean_keenness, lean_slip, lean_fortune,
## lean_strike, harm_low, harm_high, harm_rolled, might_added, quality_mult (float),
## armour_taken (float), leak_applied, ward_stat, ward_pct, harm_worked, harm_taken,
## jolt_worked, footing, staggered, push_speed (float). Whole numbers are int.
class_name HitAccount extends RefCounted

class_name HarmKind extends RefCounted        ## sealed row of hits_kinds (ADR-0007)
var id: StringName
var name_key: StringName
var armour_meets: bool

# hits.gd (concrete)
class_name Hits extends StrikeSink
func _init(kinds: Array[HarmKind], tuning: HitsTuning, stats: PartyStats, receivers: HarmReceivers,
    world: WorldQuery, registry: MoverRegistry, chance: ChanceSource, clocks: ClockView,
    deferrer: Deferrer, logger: Log) -> void
func bind_condition_layer(layer: ConditionLayer) -> void          ## ADR-0005
func bind_actors(cover: CoverSource, open: OpenSource, party_push: PushSink,
    creature_push: PushSink) -> void                              ## stage 9, once
func build_part() -> PartyBuildPart                               ## the starting kit
func step_shots(clocks: ClockView) -> void                        ## step, w4_shots
func charge_landings(clocks: ClockView) -> void                   ## step, w4_landings
func teardown() -> void

class_name HitsRules extends RefCounted       ## pure; chance only as an argument
static func strike_fault(blow: Strike, tuning: HitsTuning,
    kinds: Dictionary[StringName, HarmKind]) -> StringName        ## &"" when acceptable
## Rule 13: keeps the first `most` of `ids` by angle then gap (reach) or distance (burst);
## ties by bearer order. Parallel arrays in, `out` the taken ids.
static func order_reach(ids: Array[BearerId], angles: PackedFloat32Array,
    gaps: PackedFloat32Array, most: int, out: Array[BearerId]) -> void
static func order_burst(ids: Array[BearerId], distances: PackedFloat32Array, most: int,
    out: Array[BearerId]) -> void
## Rule 14, formula 2: covering first, else any Standing slot. -1 when none.
static func pick_hero(standing: Array[int], covering: Array[int], chance: ChanceSource) -> int
# also: reach_touches, burst_touches, lean, quality, harm, staggers, fall_cost, return_cost

# ---------- src/gameplay/conditions/ ----------
# conditions_view.gd. Signals: ADR-0006 Appendix, unchanged.
@abstract class_name ConditionsView extends RefCounted
@abstract func is_announcing() -> bool
## Rule 20: by weight, heaviest first; equal weight by order laid.
@abstract func list(bearer: BearerId, out: Array[ConditionState]) -> void
@abstract func describe_bearer(bearer: BearerId, out: BearerConditions) -> void
@abstract func has_mark(bearer: BearerId, mark: StringName) -> bool
@abstract func carries(bearer: BearerId, kind_id: StringName) -> bool
## Rule 22: &"ailing", &"addled" or &"".
@abstract func face_of(slot: int) -> StringName

# condition_layer.gd
@abstract class_name ConditionLayer extends ConditionsView
## Rule 5's nine checks; out.result is the answer word.
@abstract func lay(request: LayRequest, out: LayAnswer) -> void
@abstract func cure(request: CureRequest, out: CureAnswer) -> void       ## rule 17
@abstract func lift(bearer: BearerId, kind_id: StringName) -> void       ## rule 16, `lifted`
## Rule 7. target: a kind id or body, mind, boon. Ends what it covers (`immune`).
@abstract func grant_immunity(bearer: BearerId, target: StringName, source: StringName) -> void
@abstract func withdraw_immunity(bearer: BearerId, target: StringName, source: StringName) -> void

class_name LayRequest extends RefCounted
var bearer: BearerId
var kind_id: StringName
var rank: int                    ## 1 to 3
var source_system: StringName
var source_item: StringName
var label: StringName            ## a text key
var hit: HitResult               ## null: no blow behind it
var shape: int                   ## Strike's shape when hit is set

class_name LayAnswer extends RefCounted
var result: StringName           ## refused, cannot_bear, slipped, immune, steadied, weaker,
                                 ## renewed, replaced, laid, modifier_refused
var party_reason: StringName     ## ChangeAnswer.reason for modifier_refused

## Rule 20's line (Decision 8): kind_id, family, rank, label, source_system, source_item,
## lasting, time_left, full_time, clock_steps_left (formula 6; 0 lasting), last_tick_harm,
## marks: Array[StringName], modifiers: Array[ModifierEntry], cure_word, ended_by_rest,
## ended_by_harm, weight, order_laid.
class_name ConditionState extends RefCounted
## hold_body, hold_mind (int); steadied, steadied_left; immune_to: Array[StringName].
class_name BearerConditions extends RefCounted
## Rule 17: bearer, cure_word (a family word when by_family), by_family, reach (3 if not
## given), source_system, label. The answer: ended and too_strong, Array[StringName] each.
class_name CureRequest extends RefCounted
class_name CureAnswer extends RefCounted

# conditions.gd: ADR-0005's example, with `receivers` added and a build part.
class_name Conditions extends ConditionLayer
func _init(kinds: Array[ConditionKind], tuning: ConditionsTuning, stats: PartyStats,
    pools: PartyPools, receivers: HarmReceivers, deferrer: Deferrer, logger: Log) -> void
func bind_strike_sink(sink: StrikeSink) -> void
func build_part() -> PartyBuildPart
func step_conditions(clocks: ClockView) -> void                   ## step, w3_conditions
# register_fields, save_writer, teardown: ADR-0005

class_name ConditionRules extends RefCounted   ## pure
static func judge_lay(request: LayRequest, bearer_row: ConditionsBearer, kind: ConditionKind,
    can_bear: bool, tuning: ConditionsTuning, out: LayAnswer) -> void
# also: dose, step_condition, marks_after, cure_reaches, face

# ---------- src/gameplay/hero_actions/ ----------
# hero_hands_view.gd: ADR-0006's seven signals, unchanged; these added.
@abstract class_name HeroHandsView extends RefCounted
enum Hand { READY = 0, WINDING_UP = 1, HOLDING = 2, RECOVERING = 3, DOWN = 4 }
enum Aim { NONE = 0, REACH = 1, SHOT = 2, BURST_AROUND = 3, BURST_AIMED = 4, COVER = 5 }
@abstract func is_announcing() -> bool
@abstract func hand_of(slot: int, out: HandState) -> void
## Rule 3: Standing, hand Ready, no `no_acts`.
@abstract func is_ready(slot: int) -> bool
@abstract func up_slot() -> int
@abstract func act_in(slot: int, act_slot: int) -> StringName
## Rule 7 for the up hero now: &"" begins; no_act, hushed, no_mana; nobody_ready if nobody up.
@abstract func press_check(act_slot: int) -> StringName
@abstract func act_aim(slot: int, act_slot: int) -> HeroHandsView.Aim
## Rule 14: where an aimed burst in wind-up would fall now. False when none.
@abstract func burst_point(slot: int, out_point: Array[Vector3]) -> bool

class_name HandState extends RefCounted
var state: HeroHandsView.Hand
var act_id: StringName           ## &"" when none in hand
var act_slot: int                ## 0 main, 1 second; -1 none
var elapsed: float               ## world seconds in this state
var length: float                ## the state's length; 0 when untimed

# hero_uses.gd: held only by the combat room's pause screen owner (Decision 10).
@abstract class_name HeroUses extends RefCounted
@abstract func draughts_left() -> int
## Rule 24a: &"" done; else nobody_up, no_draughts, at_limit.
@abstract func give_draught(named_slot: int) -> StringName

# hero_actions.gd (concrete)
class_name HeroActions extends HeroHandsView
func _init(acts: Array[ActDef], first_acts: Array[FirstActDef], tuning: ActionsTuning,
    input: InputActions, stats: PartyStats, pools: PartyPools, sink: StrikeSink,
    layer: ConditionLayer, world: WorldQuery, registry: MoverRegistry, deferrer: Deferrer,
    logger: Log) -> void
## Stage 9, after Movement: aim reads PartyViewSource.eye_pose (ADR-0017 Decision 2).
func bind_view(view: PartyViewSource) -> void
func hero_picks() -> HeroPicks        ## ADR-0011's port; records the pick for the next w1 step
func hero_uses() -> HeroUses
func cover_source() -> CoverSource
func issuer() -> StrikeIssuer          ## ADR-0010; records only
func set_act(slot: int, act_slot: int, act_id: StringName) -> StringName   ## rule 25
func charge_use(slot: int) -> StringName                                     ## rule 24, for 22
func step_hands(clocks: ClockView) -> void                                   ## step, w1_heroes
func teardown() -> void

# ---------- src/gameplay/creatures/ and src/gameplay/roster/ ----------
@abstract class_name CreaturesView extends RefCounted     # signals: ADR-0006 Appendix
enum Motion { LOOP = 0, WALK = 1, ACT = 2 }
@abstract func is_announcing() -> bool
## ADR-0014's ask. False when Creature behaviour has no such creature.
@abstract func look_of(creature: BearerId, out: CreatureLook) -> bool
@abstract func is_open(creature: BearerId) -> bool
@abstract func mind_of(creature: BearerId) -> int

class_name CreatureLook extends RefCounted
var motion: CreaturesView.Motion
var clip_family: StringName
var act_elapsed: float
var distance: float
var position: Vector3
var facing: Vector3
var jumped: bool
var staged: bool
var flinch: StringName           ## &"", &"solid", &"telling"
var flinch_elapsed: float

@abstract class_name RosterView extends RefCounted        # signals: ADR-0006 Appendix
@abstract func is_announcing() -> bool
@abstract func creature_of(creature: BearerId, out: CreatureFacts) -> bool
@abstract func kind_of(creature: BearerId) -> StringName
## Living creatures in placement order (roster rule 2).
@abstract func living(out: Array[BearerId]) -> void
@abstract func read_state(out: ReadState) -> void

class_name CreatureFacts extends RefCounted
var kind_id: StringName
var health: int
var health_limit: int
var hurt: int                    ## roster rule 6: 0 hale, 1 hurt, 2 failing
var alive: bool
var dead_elapsed: float          ## world seconds since death; 0 while alive

## The read now: creature (null: none up), state (table 3: NONE, SETTLING, UP, LINGERING),
## name_key, standing, hurt.
class_name ReadState extends RefCounted

class_name Roster extends RosterView
func make_creature(kind_id: StringName, placement: int) -> BearerId   ## numbering, § 13.5
func creature_receivers() -> HarmReceivers
## view: ADR-0017's PartyViewSource (eye_pose).
func bind_view(view: PartyViewSource) -> void
func step_read(clocks: ClockView) -> void       ## step, last in w4_bodies (Decision 13)
```

`CallingDef`, `FirstHeroDef`, `StatDef`, `PartyTuning`, `ActDef`, `FirstActDef`, `ActionsTuning`,
`HitsTuning`, `ConditionKind`, `ConditionsTuning` and `ConditionsBearer` (one bearer's row in the
`ConditionsTable` store) are the modules' sealed data records and store rows (ADR-0007 Decision 7);
their fields are the GDD tables' and the stories'. `burst_point` returns the point in a one-element
array, as GDScript has no `out` `Vector3`.

### Implementation Guidelines

1. A rule must be a `static func` in `<slug>_formulas.gd` or `<slug>_rules.gd`, taking plain
   values, records, sealed rows and, where it draws, a `ChanceSource`; it must not hold a module,
   a `ClockView`, a `Deferrer` or a `Log`. A rule that must report writes a reason into its `out`.
2. A module's state must live in its one store; only the module writes it; a rule writes only what
   it was handed.
3. Every cross-edge call takes typed arrays built as typed (`var a: Array[ModifierChange] = []`),
   never a literal untyped array (P1).
4. Callers own `out` records and reuse them; a callee clears before filling.
5. Hits must be the only caller of `PartyPools.change_health` with a negative amount; Hero actions'
   draught is the only positive caller today. A CI grep keeps `change_health(` out of every module
   folder but `hits/` and `hero_actions/` and the hero receiver adapter.
6. Creature behaviour must be the only caller of `add_creature_bearer` and `remove_creature_bearer`
   (CI grep outside `src/gameplay/creatures/`).
7. A modifier change must name a text key label; a `ModifierChange` with an empty label is refused
   by H&P (rule 17).
8. A new kind of harm must be a row of the adding owner's file declared with `extra_rows_file`
   into `hits_kinds`, plus its two `ward_<id>` rows in that owner's stats file.
9. A new granting system must hand a `PartyBuildPart` that App places after Conditions' in
   `bind_build_parts`; a new modifier source before it.
10. The roster's read step must never cast more rays than candidates, and must stop at the first
    clear one.
11. Fakes (`tests/support/fakes/`): `FakeParty` (both party bases), `RecordingStrikeSink`,
    `RecordingConditionLayer`, `RecordingReceivers`, `FixedCover`, `FixedOpen`,
    `RecordingHeroPicks` (ADR-0011), `RecordingHeroUses`. Each override of a typed method returns
    explicitly (`breaking-changes.md`, 4.7).

## Alternatives Considered

### Alternative 1: leave the methods to each owner's stories (the status quo)

- **Description**: § 13.4's lists stay a sketch; each story stream fixes its own surface.
- **Pros**: no record; each owner free to shape its calls.
- **Cons**: four streams write against each other's guesses; fakes disagree with the real class.
- **Rejection Reason**: drift between modules is the failure this record exists to prevent.

### Alternative 2: rule code as private methods of the module, tested through fakes

- **Description**: each rule lives inside the owner; tests drive the owner with ADR-0005's fakes.
- **Pros**: fewer files and records.
- **Cons**: every rule test builds the whole module; a rule table (Conditions' nine checks, Hits'
  draw order) is tested only through announcements, and a change of signal order breaks them.
- **Rejection Reason**: the GDDs' acceptance criteria are rule tables; pure functions pin them at a
  fraction of the set-up.

### Alternative 3: no `HarmReceivers`; Hits branches on the bearer's kind

- **Description**: Hits calls `PartyPools` for heroes and a roster command for creatures.
- **Cons**: the branch repeats through Hits' pipeline and Conditions' check 2; two fakes per question.
- **Rejection Reason**: Hits rule 2 defines one receiver for both; one base keeps one door.

### Alternative 4: a creature's condition immunities read from the roster by Conditions

- **Cons**: two sources of immunity and two listings to merge (rule 20), and a Conditions to roster
  dependency ADR-0005 does not have.
- **Rejection Reason**: grants are already the door for heroes (rule 7); creatures use it too.

## Consequences

### Positive

- Every cross-module call has one name, one signature and one fake before any story starts.
- Each GDD rule has a static function and a table test; module tests shrink to order and refusals.
- The building step's order is fixed in one place, including where future modifier sources and
  granting systems go.
- The HUD, Figures and the hero sheet read everything they need through queries on bases they
  already hold.

### Negative

- More files: a formulas and a rules file per module, and about thirty small records.
- Records are filled by copying fields; a reader that keeps one across a frame keeps stale values
  (ADR-0005 Decision 5 already forbids keeping copies across a frame).
- `Hits` gains a second `bind_*` (`bind_actors`), and Conditions' `_init` gains `pools` and
  `receivers` (asks of ADR-0005).

### Neutral

- § 13.4 and § 13.5 of the architecture document point here (its version 6).
- `PartyPools` keeps a `reason` on `spend_mana`, which H&P rule 8 does not list; it is passed on
  in `mana_changed` like the other two.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| A rule needs state the pure form makes awkward (a recovery's remainder, the read machine) | A rule function grows more than about six parameters | Pass the module's store row as one argument (already allowed by Decision 1) |
| `Receivers`' routing by `BearerId.kind` hides a wrong kind passed by a caller | A fault from the router in a test | The router faults on PARTY; Hits' unit tests cover hero and creature paths with `RecordingReceivers` |
| Allocation of `out` records in hot paths (a strike's hits, shots each frame) | ADR-0013's Hits row over 0.5 ms in the benchmark | Pools of records in Hits' store, refilled in place |
| ADR-0017 (Proposed, written alongside) changes `PartyViewSource` or `ViewPose` | Decision 13 and Hero actions' aim read a name that no longer exists | A one-line amendment here; the contract (a point and a unit direction, read by query in the step) stands |
| A granting system that also adds modifiers cannot be split into two parts | Items 22's design wants one call | Items hands two `PartyBuildPart`s, one placed before Conditions and one after |
| The read's worst case (24 rays) lands in a frame already at ADR-0013's query cap | ADR-0013's worst-frame table | Rays cost 1.5 to 1.7 µs each (ADR-0010 P8): 24 is under 0.05 ms; no cap is added because a cap would change which creature is read |

## GDD Requirements Addressed

| TR id | GDD rule | How this record satisfies it |
|---|---|---|
| TR-party-003 | heroes-and-party.md 4, 5 | Decision 3: `HeroesAndParty.raise_natural` over `PartyRules.raise_natural` (natural only rises, held to `attr_natural_max` from `party_knobs.json`); attributes are tier-0 `natural` rows of `party_stats.json`; pinned by `tests/unit/party/party_natural_test.gd` |
| TR-party-004 | heroes-and-party.md 6, F2 | Decision 3: `PartyFormulas.edge` (knobs `attr_baseline`, `attr_step`), read as `PartyStats.edge_of` and by `per_edge` stat bases; `party_formulas_test.gd` holds formula 2's table |
| TR-party-007 | heroes-and-party.md 11, F5 | Decisions 1, 3: `PartyFormulas.health_band` (knobs `hurt_pct`, `grave_pct`), `band_of` query, `band_changed` in ADR-0006's burst; `party_formulas_test.gd` with formula 5's examples and boundaries |
| TR-party-009 | heroes-and-party.md 12a | Decisions 3, 12: `add_creature_bearer` and `remove_creature_bearer` typed, accepted in every party state, called only by Creature behaviour; `party_creature_bearer_test.gd` (No party, Building, Live; refusals; only `stat_changed`) |
| TR-party-010 | heroes-and-party.md 13 to 15, F1 | Decisions 1, 3: `ModifierChange` carries rule 13's fields; `PartyFormulas.final_in_steps` (whole-number formula 1) and `PartyRules.mark_counted` (stack keys) over the `ModifierBook`; `max_modifiers_per_bearer` from `party_knobs.json`; `party_modifiers_test.gd` |
| TR-party-011 | heroes-and-party.md 16 (R91, R86) | Decision 3: `apply(changes, out) -> bool` judged in order on a scratch copy by `PartyRules.check_list`, all or none, recompute once, one announcement per changed stat; `party_apply_test.gd` (remove-then-add at the cap; first failing index named) |
| TR-party-012 | heroes-and-party.md 17 | Decision 3: `PartyStats.list_stat(bearer, stat_name, out: StatListing)`; `party_listing_test.gd` |
| TR-actions-001 | hero-actions.md 1, 2 | Decisions 1, 10: `HandsState` of four `HandState`s; `ActionsRules.advance_hand` is the five-state machine over `dt`; `actions_hand_test.gd` |
| TR-actions-002 | hero-actions.md 3 to 5, F3 | Decision 10: `is_ready`, `up_slot`; `ActionsRules.next_ready` (formula 3) for the five causes; `actions_up_test.gd` |
| TR-actions-005 | hero-actions.md 9, 10 | Decision 10: steps and picks from `InputActions` in `w1_heroes`; ADR-0011's `HeroPicks.pick` is Hero actions' adapter, recorded and taken in the step; `actions_press_test.gd` |
| TR-actions-010 | hero-actions.md 19, F4 (R92, R94) | Decision 10: one `apply` ADD at the press and REMOVE at release or break, `party_walk_speed`, PERCENT `ActionsFormulas.feet_percent`, stack key `act_feet`, one source per hand; `actions_feet_test.gd` |
| TR-actions-012 | hero-actions.md 23 | Decision 6: `CoverSource.covering(out)`, Hero actions' adapter, handed by `Hits.bind_actors` and read by `HitsRules.pick_hero`; `hits_pick_hero_test.gd` and `actions_cover_test.gd` |
| TR-actions-013 | hero-actions.md 24, 24a, F6, F7 | Decision 10: `HeroUses` (pause screen owner), `ActionsRules.charge_use` (formula 6), formula 7 in `ActionsFormulas`; knobs `menu_use_time`, `menu_use_limit`, `room_draughts`, `draught_share` in `actions_knobs.json`; `actions_menu_use_test.gd` |
| TR-hits-001 | hits-damage-and-defence.md 1 to 4 | Decision 4: `HarmReceivers` (side, can be harmed, untouchable, immunity, Fortune edge, take harm) implemented by H&P for heroes and by the roster for creatures, routed by App's `Receivers`; party as one body picks heroes (Decision 5); `hits_receivers_test.gd` |
| TR-hits-008 | hits-damage-and-defence.md 12, 13 | Decision 5: no roll to hit; `HitsRules.order_reach` and `order_burst` take the nearest first, ties by bearer order; `hits_order_test.gd` |
| TR-hits-023 | hits-damage-and-defence.md 18; conditions.md 23 | Decision 7: `hits_kinds.json`, Conditions' `conditions_harm_kinds.json` by `extra_rows_file`, `ward_<id>` rows checked, `ref`s, and `strike()` refusing an unknown kind; `hits_kinds_schema_test.gd`, `hits_strike_fault_test.gd` |
| TR-conditions-005 | conditions.md 9, 10, F4, F6 | Decision 8: `ConditionRules.dose` (one of each kind, stronger wins, formula 4) and `step_condition` (the clock only runs down), cap 12 in `judge_lay` check 1, formula 6 in `ConditionsFormulas`; `conditions_dose_test.gd` |
| TR-conditions-008 | conditions.md 13 to 15 | Decision 8: `judge_lay` checks 1 and 5 (a hero's bar needs a reach, shot or burst; steadied; one bar at a time), `hero_bar_time_max` and `bar_rest` from `conditions_knobs.json`, `marks_after`; feet only by modifiers with stack keys; `conditions_bar_test.gd` |
| TR-conditions-009 | conditions.md 16 to 19, F5 | Partly. Decision 8: `cure` (formula 5), `lift`, ends on harm and down (ADR-0006's answers), nothing laid on a Down hero or dead creature (check 2 through `HarmReceivers`); `conditions_end_test.gd`. **Not satisfied: "the party has rested" (rule 19) waits for system 15's record**, which will announce it |
| TR-conditions-013 | conditions.md 23 | Decision 7: `venom` as Conditions' extra rows into `hits_kinds`, `ward_venom`, `hold_body`, `hold_mind` in `conditions_stats.json` for heroes and creatures |
| TR-conditions-020 | conditions.md 7, 25 | Decision 9: `grant_immunity` and `withdraw_immunity` by source, ending what a grant covers; not saved; granted again in `PartyBuildTask` after Conditions' rebuild; `conditions_grant_test.gd`, `party_build_order_test.gd` |
| TR-hud-014 | hud.md 30 to 32 | Decision 10: `HeroHandsView.press_check(act_slot)` and `act_aim(slot, act_slot)`, with `hand_of` for a hand winding up a shot or aimed burst; `actions_queries_test.gd` |
| TR-behaviour-022 | creature-behaviour.md 35, 39; ADR-0014's ask | Decision 11: `CreaturesView.look_of(creature, out: CreatureLook)` with every field ADR-0014 asks, `RosterView.creature_of` for kind, hurt, death and its elapsed time; `behaviour_look_test.gd` |
| TR-roster-011 | creature-roster-and-threat-reading.md 18, F7 | Decision 13: `Roster.step_read`, last in `w4_bodies`; candidates by arithmetic, one `MASK_WORLD` ray each in formula 7's order to the first clear; at most 24 rays a frame; `read_time`, `read_linger` on the world clock; `roster_read_test.gd` with `FakeWorldQuery` counting rays |

## Performance Implications

- **CPU**: queries are field reads (GUESSED under 1 µs each). `apply` copies one bearer's entries
  for the scratch check (at most 128; GUESSED under 20 µs). The read: at most 24 rays at 1.5 to
  1.7 µs (ADR-0010 P8, MEASURED there), usually one. All inside ADR-0013 Decision 4's rows 3 to 6
  (H&P 0.5 ms, Hero actions 0.1 ms, Hits 0.5 ms, Conditions 0.2 ms); none timed yet.
- **Memory**: about thirty record classes; out records made once per caller.
- **Load time**: two extra small data files (`hits_kinds.json`, `conditions_harm_kinds.json`).
- **Network**: none.

## Migration Plan

None: no code exists. The first stories build, in order: H&P's catalogue, `ModifierBook`,
`PartyFormulas`, `PartyRules` and `apply` with their tests; `HarmReceivers`, `Receivers` and the two
adapters; `Strike`'s harm fields and `HitsRules`; then Conditions' and Hero actions' rule files.
Fakes are written with each base, in the same story.

## Validation Criteria

Unit tests on the project's runner (`tests/unit/<slug>/`, no tree), one per row of "GDD
Requirements Addressed" under the file named there, and these checks in particular:
1. Every formula of the four GDDs has a table test with its examples and boundaries.
2. `party_apply_test.gd`: REMOVE then ADD at `max_modifiers_per_bearer` accepted; a list whose
   third change is refused changes nothing and names index 2; one `stat_changed` per stat that
   ended different, lowest tier first; changed and changed back is silent.
3. `party_listing_test.gd`: formula 1's Corm example lists base 18, three modifiers with one
   ignored, final 19.
4. `hits_order_test.gd` draws nothing (a `FixedChance` holding no numbers); `hits_pick_hero_test.gd`:
   a covering Standing hero takes a `one` blow, two covering are drawn between, Down never chosen.
5. `hits_strike_fault_test.gd`: unknown kind, empty label, a field past its limit, world stopped:
   one fault each, nothing touched, no reply. `hits_receivers_test.gd`: routing; PARTY a fault; down
   earlier this frame touched for 0, down in an earlier frame not touched.
6. `conditions_grant_test.gd`: a grant ends what it covers with `immune`; withdrawing one source
   keeps another's grant.
7. `actions_hand_test.gd`: the same act takes the same world time at 30, 60 and 144 steps a second,
   to within one frame at the release; `actions_press_test.gd`: a `HeroPicks.pick` recorded in F2
   is taken in W1; `actions_queries_test.gd`: `press_check` gives each of rule 7's words.
8. `roster_read_test.gd` with `FakeWorldQuery` counting rays: three candidates, the first blocked:
   two rays, the second read; 24 blocked: 24 rays, no read.

Integration tests (`tests/integration/`, in the tree):
9. `party_build_order_test.gd`: a load with a saved condition, the starting kit and a recording
   granting part: parts run in Decision 9's order, nothing announced before `party_ready`, which is
   the last announcement.
10. `hits_kinds_schema_test.gd` (shipped data): `venom` is a kind, `ward_venom` exists for both
    bearers, a kind with no ward rows is refused.
11. The wiring test (ADR-0006 Validation 9) checks `bind_actors`, `bind_view` and
    `bind_build_parts` were each called once at Boot.

Real machine: none. Nothing here needs a graphics card, a sound card or a person's eyes.

## Related

- ADR-0005 (bases, adapters, building step, streams), ADR-0006 (signals and bursts), ADR-0007
  (tables and second owners' rows), ADR-0010 (bodies, `Strike` shape fields, rays), ADR-0011
  (`HeroPicks`), ADR-0013 (budgets, the read rays), ADR-0014 (the creature view's fields), ADR-0017
  (the view line).
- `architecture.md` § 13.4, § 13.5; review slices 1 to 3 of 2026-12-13; the coordinator's rulings,
  Names 11 and 12.

### Asks of other documents

| Of | Ask |
|---|---|
| ADR-0005 | Decision 9, stage 9: `Receivers` built after H&P and the roster; `Hits.bind_actors(...)` after Hero actions, Creature behaviour and Movement; `HeroesAndParty.register_stats` per module and `close_catalogue`; `bind_build_parts` in Decision 9's order. Key Interfaces: `Conditions._init` gains `pools` and `receivers`. Decision 3's table: `HarmReceivers`, `CoverSource`, `OpenSource`, `PartyBuildPart`, `HeroUses` with their fakes. § 13.4's `pools()` read as `party_pools()` |
| ADR-0006 | Key Interfaces: the views' queries cite this record. `party_ready` gains Hits D (already in its fix list). No signal changes |
| ADR-0007 | One line that `extra_rows_file` is general (any table may name one), and the `hits_kinds` and `conditions_harm_kinds` files in its list |
| ADR-0008 | Decision 4's lists read "build party (`PartyBuildTask`, ADR-0018 Decision 9)" for "H&P building; Conditions rebuild" and "build party" |
| ADR-0010 | `StrikeAnswer.hits: Array[HitResult]`: `HitResult` is defined here |
| ADR-0013 | Decision 8's query table: the roster's read, at most 24 `MASK_WORLD` rays a frame, usually one |
| ADR-0014 | Its ask of "the Roster's record" is met by Decision 11 (rename the row to ADR-0018) |
| ADR-0017 | Met by its `PartyViewSource.eye_pose`; the roster and Hero actions are handed it by `bind_view` at stage 9 (an ask of ADR-0005 as well) |
| ADR-0004 | Decision 2's `w4_bodies` row ends with "the roster's read step (`Roster.step_read`)" (Name 11) |
| `architecture.md` | § 13.4, § 13.5 point here; § 4.4 row 12 makes the creature bearer calls (Decision 12) |

## Review record

Written 2026-12-13; not yet reviewed.
