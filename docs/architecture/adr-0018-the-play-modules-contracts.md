# ADR-0018: The play modules' contracts: party stats, hands, strikes, conditions, creatures

## Status

Accepted

> Accepted on 2026-12-13 by the owner's own word, set by the coordinating agent (the
> template's rule). Asked whether to mark thirteen records accepted (ADR-0004 to ADR-0013,
> ADR-0015, ADR-0017 and ADR-0018, holding back ADR-0014 while a new way of making creatures
> is tried), the owner answered "Yes". The reviews are in this record's Review record.

## Date

2026-12-13

Revised 2026-12-14 (third): `PartyRules.check_list` takes `catalogue`, `heroes_open` and a last
`made: Callable` and returns the scratch; `HeroesAndParty.teardown()`'s contract is written
(Amendment 2026-12-14 (third) at the end).

## Last Verified

2026-12-13, against Godot 4.7.2.stable.official.ed1daf0bf, Linux, headless, in the agents' cloud
container. Two probes, kept in `prototypes/adr-probes/adr-0018/` (P1: `p1.gd`; P2: `p2/`, a
project of its own; each run as its README says):

| Probe | What it showed (MEASURED) |
|---|---|
| P1 typed arrays and records across an `@abstract` base | An `@abstract func apply(changes: Array[ModifierChange], out: ChangeAnswer) -> bool` overridden by a real class and a fake: both called through a variable typed on the base, each filled the caller's `out` record. A `Dictionary[StringName, float]` parameter on an abstract method passed through. An abstract method with a default argument (`b: int = 3`) overridden with the same default: the default reached both overrides (5 and 6), an explicit value too. **An untyped `Array` passed where `Array[ModifierChange]` is declared is a run-time script error** ("does not have the same element type"), so callers build typed arrays |
| P2 can a warning catch an untyped array before play? | With `debug/gdscript/warnings/untyped_declaration` set to Error, `var a = []` is **refused at parse** ("has no static type", warning treated as error). `var a: Array = []` handed to an `Array[ModifierChange]` parameter through the abstract base **parses and fails only at run time** ("does not have the same element type"), also with every `unsafe_*` warning set to Error. A literal `[ModifierChange.new()]` written in the call takes the parameter's type and runs. So no project setting catches the second case; Guideline 3 says what does |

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
| **Verification Required** | On an engine upgrade: P1 (typed array and typed dictionary parameters through an abstract base) and P2 (what `untyped_declaration` catches) |

> Knowledge Risk is HIGH. This record must be validated again if the project moves to another
> engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0017 (`EyePoseSource`), ADR-0003 (what H&P and Conditions save), ADR-0004 (steps and phases, `LoadingTask`), ADR-0005 (bases, adapters, `bind_*`, building step, streams), ADR-0006 (signals, bursts, answers), ADR-0007 (tables, `extra_rows_file`, `ref`), ADR-0008 (Decision 4's task lists, the creature task), ADR-0010 (bodies, `Strike` shape fields, `StrikeIssuer`, `PushSink`, `BodyGroundView`, rays), ADR-0011 (`HeroPicks`), ADR-0013 (Decision 8's cap of 24 creatures a place), ADR-0014 (the creature view's fields). ADR-0003 and ADR-0014 are Proposed; The others named are Accepted (2026-12-13). The parts resting on a record still Proposed stay blocked until that record is accepted. |
| **Enables** | The first stories of Heroes and party, Hero actions, Hits, Conditions, Creature behaviour and the roster; the HUD's aim mark (TR-hud-014); Figures' state source (ADR-0014); ADR-0013's read-ray row |
| **Blocks** | Every story of the six play modules named above |
| **Ordering Note** | This record takes over `architecture.md` § 13.4's three method lists and § 13.5's "owners' stories" rows. ADR-0017 (the party view) owns the view line; play here reads only its narrow `EyePoseSource` (ruling 26; Decision 13). No record this one depends on depends on it |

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

**Input and announced records are handed over, not lent.** A `Strike` given to `strike()` belongs
to Hits from that call on. An issuer makes a new `Strike` for each strike and never touches it
again. `HitResult`, `HitAccount` and `BlowAccount` are made new for each strike, and so is the
`StrikeAnswer` handed to the issuer's `answered()`, which the issuer records and keeps until its
next step: it belongs to the issuer from that call on. They are never
pooled and never refilled, because signals and deferred handlers hold them (ADR-0006 Decision 5).
`StrikeAnswer.hits` and `LayRequest.hit` share those records read-only. `accounts(out)` appends
Hits' kept `HitAccount`s, which are never written again after they are made, so a caller may keep
them. Only records passed as `out` to a query are reused, and only by the caller that made them. A
callee never keeps an `out` record or one of its `Array` fields past the return.

How the `Strike` rule is held: **handed over, with a check in every build**, not a copy on entry.
Hits keeps every `Strike` it holds (`ShotsInFlight`) and every one handed to it this frame (a list
cleared when the frame index moves on); `strike()` given one of those by identity (`is_same`) is
refused with the fault `strike_reused` (Decision 5), so an issuer that reuses one object is caught
at its second release in its own unit test. The identities are kept in a `Dictionary[int, bool]`
keyed by `get_instance_id()`, filled at each `strike()` and at each shot taken into flight, and
emptied of the frame's strikes at the first `strike()` of a new frame index. A lookup costs the
same however many strikes the frame holds; the list is never larger than that frame's strikes
plus the shots in flight. The issuers' release tests also check that two releases
hand two distinct objects. Why not a copy: it would hide the same bug in the issuer's own
`whiffed` and answer records, and cost an allocation per strike for every issuer that is right.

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
| The router | App, at stage 9: `Receivers.new(heroes, creatures, logger)` | Sends each call to the implementer of the bearer's kind; the party (`kind` PARTY) is never a receiver (Hits rule 4 picks heroes first), so a call naming it is one fault and the neutral answer |

Hits and Conditions are each handed the router as `HarmReceivers` in `_init` (Conditions' check 2,
"cannot be harmed now ... is untouchable", asks the same question Hits does).

**Touched earlier in the frame** (Hits rule 27): every loss of health goes through Hits (rule 1), so
Hits keeps the bearers whose `HarmTaken.went_down` it saw this frame, in the order it saw them,
with the `frame_index`, in its store. A receiver that cannot be harmed and is in that list this
frame is touched for 0; one that cannot be harmed and is not, is not touched. No receiver keeps a
per-frame flag for Hits.

**The last-Down shot** (Hits rule 14): for the party, when no hero is Standing and a hero went
Down this frame, a shot touches for 0 the hero who went Down last (the highest slot of one strike),
from Hits' ordered went-down list (`HitsRules.last_down`); the shot stops there. From the next
frame on the list is empty and the shot flies on through.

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

`strike()` first refuses, in Hits itself, a `strike` while a strike is in progress on the same sink
(ADR-0006's re-entrant rule: a `_striking` flag from entry to return, the reply included;
`strike_in_progress`) and a `Strike` it holds in flight or was handed this frame
(`strike_reused`, Decision 2). It then runs
`HitsRules.strike_fault(blow, tuning, kinds) -> StringName`: a field outside rule 5's limits, an
unknown kind (Decision 7), an empty label, a strike while the world is not Running, or a striker
that went down in an earlier frame. Each is refused, reported (one fault), nothing touched, and the
issuer told nothing. The same static function is the row check that Hero
actions' and Creature behaviour's schemas run on their act rows at Boot ("a strike Hits would
refuse", Hero actions rule 11; roster rule 1), so the two checks cannot drift.

Records: `HitResult` is rule 26's per-hit entry; `BlowAccount`, which § 13.5 named without fields,
is the whole strike's report that `strike_resolved` carries (ADR-0006 announces once per strike);
`HitAccount` is rule 25's account of one hit, every part by name.

The rules (Decision 1): `HitsRules.reach_touches`, `burst_touches` (formulas 1 and 9, arithmetic on
cylinders from the registry); `order_reach`, `order_burst` (rule 13, TR-hits-008: candidates in, the
first `most_receivers` out, ties by bearer order; no chance); `pick_hero` (rule 14 and formula 2,
cover first; one `next_int(0, n - 1)` over the `n` candidates whenever a `one` blow touches the
party and `n` is at least 1, **also when `n` is 1**, so the stream's position never depends on how
many heroes stand or cover; the GDD was silent on this, it was decided here, and ruling R99
point 14 has since written it into rule 14 and formula 2 (Hits' AC-60); pinned by
`hits_pick_hero_test.gd`; no draw when `n` is 0); `last_down` (rule 14's last-Down shot; no draw); `lean`, `quality` (formulas 3 and 4, one `next_int(1, 100)`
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
  `id` (`ident`) and `armour_meets` (`flag`). Hits' own row: `bodily`, `armour_meets: true`.
  `REFUSE_ROW` on a bad row. `name_key` is not a field of the file: the record maker fills it from
  the id, and the `RowSpec` checks it with `text_keys_from_id(["harm.%s.name"])`, for Hits' rows
  and the extra rows alike.
- **Ruling 27** (`key_slug_is_file_slug`) is **not turned on** for this table. A kind's name is
  looked up by its id alone by readers that do not know which owner added it (the account, the
  hero sheet), and the ids share one space (ADR-0007 Decision 2), so one pattern, `harm.<id>.name`,
  cannot clash. Under the rule `venom`'s key would have to start `conditions.` and `bodily`'s
  `hits.`, and every reader would need the adding owner to build a key.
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
keeps `lay(request, out)` and adds `cure(request: CureRequest, out: CureAnswer)` (rule 17: a cure
word, or by family through `families`, which may name `body` and `mind` together, "or both", or
`boon`; one call, one answer),
`lift(bearer, kind_id)` (rule 16's `lifted`), `grant_immunity(bearer, target, source)` and
`withdraw_immunity(bearer, target, source)` (rule 7; Decision 9). `LayRequest` carries rule 5's
call one to one, the hit's `HitResult` and the strike's shape when it rode on a blow;
`LayAnswer.result` is one of rule 5's answer words; `ConditionState` is rule 20's line. **Answer
words are the GDD's words as snake_case ids** (`cannot bear` is `&"cannot_bear"`, `modifier
refused` is `&"modifier_refused"`), so tests and the HUD's text keys agree.

The rules: `ConditionRules.judge_lay` (rule 5's nine checks in order, TR-conditions-005 and 008:
the cap of 12, steadied, one `no_acts` at a time, a hero's bar only on a reach, shot or burst);
`dose` (rule 9 and formula 4: weaker, renewed, replaced; the clock only runs down);
`step_condition` (rule 24: count down, ticks due with the 1 ms allowance, ended); `marks_after`
(the union of marks, for `mark_gained` and `mark_lost` once per change); `cure_reaches` (formula 5);
`face` (rule 22); `ends_on_rest` (rule 19: every passing condition, and a lasting one whose row
says `ended_by_rest`). Formulas 1 to 3 and 6 in `ConditionsFormulas`.

**Rest (rule 19).** Conditions' handler `_on_party_rested()` (D) defers the work: on every hero,
Down ones too, each condition `ends_on_rest` names ends with the reason `&"rest"`, with no further
tick and no strike; creatures are not rested. The handler is written with the module and stays
unwired: the announcement's name, its row in ADR-0006's catalogue and its wire at stage 11 are
the record's for system 15 (Rest shrines, defeat and return, not designed; ADR-0006 Decision 11),
and if that row carries arguments the handler takes them then. Until it is written,
`conditions_end_test.gd` connects a stand-in signal to the handler (Conditions AC-43).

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

**When the build fails** (H&P rule 20: "A save that names a calling the data no longer has cannot
be built. The build is refused with that reason"): H&P checks every saved record in step 1, before
any part runs. On a failure `run_slice` returns `FAILED` (ADR-0004's `LoadingTask`) with
`failure_text_key()` `party.build.unknown_calling`; H&P goes back to No party, no part is run and
nothing is announced; what the player sees is 27's (ADR-0008's failed run). **A restored condition
whose modifiers H&P refuses** (Conditions' silent restore meeting `max_modifiers_per_bearer`) is
dropped and reported, as rule 25 drops a saved condition whose kind the data no longer has; the
others are restored, nothing is announced, and the build goes on. The GDD was silent on this case;
it was decided here, and ruling R99 point 14 has since written it into Conditions' rule 25
(AC-63) and Heroes and party's rule 20.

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
  for the hero who is up what rule 7 would do with a press now: `&""` begins; `not_running` when no
  party is Live or the world is not Running (rule 7 check 1); `nobody_ready` when nobody is up (a
  press would be remembered, so here it is a query word, not a rule 7 answer); else `no_act`,
  `hushed`, `no_mana`, in rule 7's order; `act_aim(slot, act_slot)` answers `NONE`, `REACH`, `SHOT`, `BURST_AROUND`,
  `BURST_AIMED` or `COVER`. "A hand Winding up such an act" is `hand_of` plus `act_aim`;
  `burst_point(slot, out: BurstPoint)` gives where an aimed burst in wind-up would fall. Pure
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
order), `kind_of`, `read_state(out)`. ADR-0006's signals are unchanged. A creature's **last ground
hit** is not in `CreatureLook`: by ruling "Names fixed for all" item 7, Figures reads it from
ADR-0010's `BodyGroundView.last_ground_of(id, out)` (parts included), which the world query keeps,
not Creature behaviour (an ask of ADR-0014's play diagram).

### Decision 12: making and removing a creature

Creature behaviour makes each creature in the place's creature task (ADR-0008 Decision 4), in
placement order, and for each:
1. `CreatureMaker.make_creature(kind_id, placement, out: NewCreature) -> bool`: the roster numbers
   it under § 13.5's invariant, keeps it with health at the kind's `health` held to 1 and
   `creature_health_max` (what `max_health`'s final is while no modifier exists), and fills `out`
   with its `BearerId`, the stat bases of the kind's row (roster rule 3's table) and the kind's
   condition immunities. False with one fault for an unknown kind or a full place.
   `CreatureMaker` is a narrow base (`src/gameplay/roster/creature_maker.gd`), handed out by the
   adapter `Roster.creature_maker()` and held by Creature behaviour alone, so Creature behaviour is
   tested with `RecordingCreatureMaker`, never the concrete roster.
2. Sets its body in the `MoverRegistry`.
3. Calls `PartyStats.add_creature_bearer(id, bases)` with those bases plus its own `move_speed`
   (the profile's, roster rule 3).
4. Grants each condition immunity with the source `&"roster"` (Decision 9).

On `area_left` it removes the body and calls `remove_creature_bearer(id)`; the roster and
Conditions drop theirs in their own `area_left` answers (`gone`, no announcement), so the maker has
no removing call. A creature that dies keeps its bearer and body until then (roster rule 7).

### Decision 13: the roster's read step, and who is handed the eyes

**Hero actions, the roster and Creature behaviour are handed Movement's `EyePoseSource`** (ruling
26; `src/gameplay/movement/`), whose only method is `eye_pose(out: ViewPose)`. No play module holds
a `PartyViewSource`. The base is Movement's, built at stage 9, so `bind_view` at stage 9 after
Movement stands: `HeroActions.bind_view` (the aim, Hero actions rule 14), `Roster.bind_view` (the
read), `CreatureBehaviour.bind_view` (sight where it aims at the party's eyes, ADR-0010 Decision
10). The render bridge's `PartyView` (stage 10, ruling 21) is never handed to play. **The aim reads
last frame's eye pose, a frame old by design**: Hero actions steps in `w1_heroes` and Movement moves
in `w4_bodies` (ADR-0004 Decision 2). Creature behaviour's sight in `w2_creatures` reads it the same
way; the roster's read, last in `w4_bodies`, is fresh.


Roster rule 18 and formula 7 (TR-roster-011), as ruling Name 11 places it: **`Roster.step_read(clocks:
ClockView) -> void`, the roster's own step, registered last in `w4_bodies`** (after the creatures
walk), where ADR-0006 already announces `read_began` and `read_ended`. Contract:

1. Reads the view line from `EyePoseSource.eye_pose(out: ViewPose)` (origin and `forward()`; the
   eye pose, never borrowed or kicked), handed by `Roster.bind_view` at stage 9 since Movement is
   built after the roster; and each living creature's cylinder from the `MoverRegistry`. The pose
   is this frame's: Movement has moved earlier in `w4_bodies`.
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
   make: CreatureMaker.make_creature,    | PartyPools          StrikeSink(Hits)  ConditionLayer(Conditions, w3)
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

## One modifier as kept (rule 13's fields), and whether rule 15 counts it.
class_name ModifierEntry extends RefCounted
var stat_name: StringName
var kind: ModifierChange.Kind
var value: float
var source_system: StringName
var source_item: StringName
var stack_key: StringName
var label: StringName            ## a text key
var counted: bool                ## false when rule 15 ignores it

## Rule 17's listing of one stat on one bearer.
class_name StatListing extends RefCounted
var bearer: BearerId
var stat_name: StringName
var base: float
var stat_min: float
var stat_max: float
var step: float
var final_value: float
var entries: Array[ModifierEntry] = []   ## in the order added

class_name PoolAnswer extends RefCounted
var applied: int
var went_down: bool              ## health only: Standing before, 0 after
var refused: StringName          ## &"" accepted; else the reason (rule 8, rule 12a)

## Rule 2's record of one hero.
class_name HeroRecord extends RefCounted
var slot: int
var name_text: String            ## the player's words, not a text key
var calling: StringName
var portrait_set: StringName
var voice_set: StringName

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
## PartyBuildTask, task id &"build_party". FAILED with party.build.unknown_calling (Decision 9).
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
## The Strike is handed over: Hits owns it from this call on (Decision 2).
@abstract func strike(blow: Strike) -> void
## Appends the last account_keep hit accounts, oldest first (rule 25). Kept records, never
## written again, so the caller may keep them (Decision 2).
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

# receivers.gd: App builds it at stage 9, directly after the roster and before Conditions and
# Hits; routes by bearer.kind; PARTY is one fault.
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

## Rule 25's account of one hit, every part by name. Made once, never written again.
class_name HitAccount extends RefCounted
var label: StringName
var label_slot: int
var striker: BearerId
var receiver: BearerId
var hero_odds: float             ## for a hero: the odds it was this hero; 0 for a creature
var was_open: bool
var quality_roll: int            ## 0 when open or not rolled
var lean_keenness: int
var lean_slip: int
var lean_fortune: int
var lean_strike: int
var harm_low: int
var harm_high: int
var harm_rolled: int
var might_added: int
var quality_mult: float
var armour_taken: float
var leak_applied: bool
var ward_stat: StringName        ## ward_<kind>
var ward_pct: int
var harm_worked: int
var harm_taken: int
var jolt_worked: int
var footing: int
var staggered: bool
var push_speed: float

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
## Rule 14, formula 2: covering first, else any Standing slot. One next_int whenever there is
## at least one candidate, one candidate included (Decision 5). -1 and no draw when none.
static func pick_hero(standing: Array[int], covering: Array[int], chance: ChanceSource) -> int
## Rule 14's last-Down shot: the slot that went Down last this frame, -1 when none.
static func last_down(went_down_this_frame: Array[int]) -> int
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
## Rule 5's nine checks; out.result is the answer word (GDD words as snake_case ids).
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

## Rule 20's line for one condition.
class_name ConditionState extends RefCounted
var kind_id: StringName
var family: StringName           ## body, mind, boon
var rank: int
var label: StringName
var source_system: StringName
var source_item: StringName
var lasting: bool
var time_left: float             ## world seconds; 0 when lasting
var full_time: float
var clock_steps_left: int        ## formula 6; 0 when lasting
var last_tick_harm: int
var marks: Array[StringName] = []
var modifiers: Array[ModifierEntry] = []
var cure_word: StringName
var ended_by_rest: bool
var ended_by_harm: bool
var weight: int
var order_laid: int

## Rule 20's second bullet: hold per family, steadied, immunities.
class_name BearerConditions extends RefCounted
var hold_body: int
var hold_mind: int
var steadied: bool
var steadied_left: float
var immune_to: Array[StringName] = []    ## kinds and families, every source merged

## Rule 17. By word, or by family; one call, one answer.
class_name CureRequest extends RefCounted
var bearer: BearerId
var cure_word: StringName        ## &"" when by family
var families: Array[StringName] = []     ## body, mind (together: "or both"), boon; [] by word
var reach: int = 3               ## the highest rank it ends
var source_system: StringName
var source_item: StringName
var label: StringName

class_name CureAnswer extends RefCounted
var ended: Array[StringName] = []        ## kind ids
var too_strong: Array[StringName] = []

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
## Rule 7 for the up hero now: &"" begins; not_running when no party is Live or the world is
## not Running; nobody_ready when nobody is up (a press would be remembered); else no_act,
## hushed, no_mana, in rule 7's order.
@abstract func press_check(act_slot: int) -> StringName
@abstract func act_aim(slot: int, act_slot: int) -> HeroHandsView.Aim
## Rule 14: where an aimed burst in wind-up would fall now. False when none.
@abstract func burst_point(slot: int, out: BurstPoint) -> bool

class_name BurstPoint extends RefCounted
var point: Vector3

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
## Stage 9, after Movement: the aim reads view.eye_pose, last frame's (Decision 13; ruling 26).
func bind_view(view: EyePoseSource) -> void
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
var act_elapsed: float           ## world seconds since the act began
var distance: float              ## metres to the party's body, this frame
var position: Vector3            ## at the feet, world space
var facing: Vector3              ## a unit vector on the ground plane
var jumped: bool
var staged: bool
var flinch: StringName           ## &"", &"solid", &"telling"
var flinch_elapsed: float        ## world seconds since the flinch began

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

## The read now (roster states table 3).
class_name ReadState extends RefCounted
enum State { NONE = 0, SETTLING = 1, UP = 2, LINGERING = 3 }
var creature: BearerId           ## null: none up
var state: ReadState.State
var name_key: StringName
var standing: int               ## roster rule 17's standing, the number ADR-0006's read signals carry
var hurt: int

# creature_maker.gd: Roster.creature_maker() is the adapter; held by Creature behaviour alone.
@abstract class_name CreatureMaker extends RefCounted
## Decision 12: numbers the creature (§ 13.5), keeps it at full health, fills out.
## False and one fault for an unknown kind or a full place. No removing call: the roster
## drops its creatures in its own area_left answer.
@abstract func make_creature(kind_id: StringName, placement: int, out: NewCreature) -> bool

class_name NewCreature extends RefCounted
var id: BearerId
var bases: Dictionary[StringName, float] = {}       ## roster rule 3's table, from the kind's row
var immune_conditions: Array[StringName] = []       ## kinds and families, granted as &"roster"

# roster.gd (concrete). Stage 9, first of the play modules (ADR-0005 Decision 9).
class_name Roster extends RosterView
func _init(kinds: Array[CreatureKindDef], tuning: RosterTuning, stats: PartyStats,
    world: WorldQuery, registry: MoverRegistry, clocks: ClockView, deferrer: Deferrer,
    logger: Log) -> void
func creature_maker() -> CreatureMaker
func creature_receivers() -> HarmReceivers
## Stage 9, after Movement: the read's view line (Decision 13; ruling 26).
func bind_view(view: EyePoseSource) -> void
func step_read(clocks: ClockView) -> void       ## step, last in w4_bodies (Decision 13)
func teardown() -> void

# creature_behaviour.gd (concrete). Stage 9, after Hits and Hero actions, before Movement.
class_name CreatureBehaviour extends CreaturesView
func _init(acts: Array[CreatureActDef], tuning: BehaviourTuning, maker: CreatureMaker,
    roster: RosterView, stats: PartyStats, layer: ConditionLayer, sink: StrikeSink,
    world: WorldQuery, registry: MoverRegistry, paths: PathQueue, blocks: BlockReporter,
    walker_knobs: CollisionKnobs, deferrer: Deferrer, logger: Log) -> void
## Stage 9, after Movement: sight where it aims at the party's eyes (ADR-0010 Decision 10).
func bind_view(view: EyePoseSource) -> void
func open_source() -> OpenSource                 ## Decision 6
func push_sink() -> PushSink                     ## Hits' creature_push (ADR-0010)
func issuer() -> StrikeIssuer                    ## ADR-0010; records only
func creature_task() -> LoadingTask              ## ADR-0008 Decision 4's "creatures" entry
func step_creatures(clocks: ClockView) -> void   ## step, w2_creatures, after PathQueue.serve
func push_by_parts(clocks: ClockView) -> void    ## step, w4_bodies (ADR-0010 Decision 6)
func walk_creatures(clocks: ClockView) -> void   ## step, w4_bodies, before Roster.step_read
func teardown() -> void

# Handlers. Each class has one _on_<signal> handler per row of ADR-0006's catalogue that lists
# it, with the signal's own arguments; App wires them at Boot stage 11 (ADR-0006 Decision 3).
# R records only; D defers its work to the drain. As the catalogue stands:
# Hits: _on_party_ready() D (empties its accounts, Decision 9); _on_landed(height: float,
#   speed: float) R; _on_returned(cause: StringName) R; _on_area_left(place_name: StringName) D
#   (spends the place's shots, ADR-0008 Decision 8).
# Conditions: _on_hero_down(slot: int, reason: StringName) D; _on_hero_raised(slot: int,
#   reason: StringName) R; _on_strike_resolved(account: BlowAccount) D; _on_creature_died(
#   kind_id: StringName, creature: BearerId, reason: StringName) D; _on_area_left(place_name) D;
#   _on_party_rested() D, written and left unwired until system 15's record (Decision 8).
# Roster: _on_area_left(place_name: StringName) D.
# CreatureBehaviour: _on_act_released(slot: int, act_id: StringName, fizzled: bool,
#   whiffed: bool, next_length: float) R; _on_staggered(receiver: BearerId) D;
#   _on_strike_resolved(account) D; _on_mark_gained(bearer: BearerId, mark: StringName) D;
#   _on_mark_lost(bearer, mark) D; _on_creature_died(kind_id, creature, reason) D;
#   _on_footfall(ground_kind: StringName) R; _on_landed(height, speed) R;
#   _on_pressed_through(creature: BearerId) R; _on_area_left(place_name) D.
# HeroActions: _on_hero_down(slot, reason) D; _on_hero_raised(slot, reason) D;
#   _on_party_ready() D; _on_staggered(receiver) D; _on_mark_gained(bearer, mark) D;
#   _on_mark_lost(bearer, mark) D.
# The catalogue governs: a row added or changed there changes this list.

# src/gameplay/movement/party_body_view.gd (signals and is_announcing() are ADR-0006's)
## The party's body, read only, as the last move left it. Movement extends it.
@abstract class_name PartyBodyView extends RefCounted
## Where the bottom of the body's middle line stands.
@abstract func feet() -> Vector3
## The velocity over the last world step that moved the body, m/s; kept while the world is held.
@abstract func velocity() -> Vector3
## The turn (yaw), radians in [0, 2π): 0 looks along -Z, positive turns left (ADR-0017 Decision 2).
@abstract func facing() -> float
## The tilt, radians, positive looks up.
@abstract func tilt() -> float
## On ground, on a mover, in the air or sliding (ADR-0010's CylinderWalker.Where).
@abstract func where() -> CylinderWalker.Where
## Fake: FixedPartyBodyView (tests/support/fakes/).
```

`CallingDef`, `FirstHeroDef`, `StatDef`, `PartyTuning`, `ActDef`, `FirstActDef`, `ActionsTuning`,
`HitsTuning`, `ConditionKind`, `ConditionsTuning`, `ConditionsBearer` (one bearer's row in the
`ConditionsTable` store), `CreatureKindDef`, `RosterTuning`, `CreatureActDef` and `BehaviourTuning`
are the modules' sealed data records and store rows (ADR-0007 Decision 7); their names are fixed
here, their fields are the GDD tables' and the stories'. `CollisionKnobs`, `PathQueue`,
`BlockReporter`, `PushSink`, `StrikeIssuer` are ADR-0010's; `EyePoseSource` and `ViewPose` are
ADR-0017's.

### Implementation Guidelines

1. A rule must be a `static func` in `<slug>_formulas.gd` or `<slug>_rules.gd`, taking plain
   values, records, sealed rows and, where it draws, a `ChanceSource`; it must not hold a module,
   a `ClockView`, a `Deferrer` or a `Log`. A rule that must report writes a reason into its `out`.
2. A module's state must live in its one store; only the module writes it; a rule writes only what
   it was handed.
3. Every cross-edge call takes typed arrays built as typed (`var a: Array[ModifierChange] = []`).
   An `Array` declared untyped and handed to a typed parameter fails only at run time, and no
   warning catches it (P2). **The guard is that every caller of a base runs through that base's
   fake in a unit test, with each array argument made by the caller's own code, not by the test.**
   `untyped_declaration` set to Error catches the plain `var a = []` at parse (P2); whether the
   project sets it is a project-wide rule, asked of ADR-0005, not decided here.
4. Callers own `out` records and reuse them; a callee clears before filling and never keeps one
   past the return. Records handed in (`Strike`) or announced are made new each time (Decision 2).
5. Hits must be the only caller of `PartyPools.change_health` with a negative amount; Hero actions'
   draught is the only positive caller today. A CI grep keeps `change_health(` out of every module
   folder but `hits/` and `hero_actions/` and the hero receiver adapter.
6. Creature behaviour must be the only caller of `add_creature_bearer` and `remove_creature_bearer`
   (CI grep outside `src/gameplay/creatures/`), and the only holder of `CreatureMaker`.
7. A modifier change must name a text key label; a `ModifierChange` with an empty label is refused
   by H&P (rule 17).
8. A new kind of harm must be a row of the adding owner's file declared with `extra_rows_file`
   into `hits_kinds`, plus its two `ward_<id>` rows in that owner's stats file.
9. A new granting system must hand a `PartyBuildPart` that App places after Conditions' in
   `bind_build_parts`; a new modifier source before it.
10. The roster's read step must never cast more rays than candidates, and must stop at the first
    clear one.
11. Fakes (`tests/support/fakes/`), one for every base a play module holds: `FakeParty`
    (`PartyStats` and `PartyPools`), `RecordingStrikeSink` (`StrikeSink`), `RecordingReceivers`
    (`HarmReceivers`), `FixedCover` (`CoverSource`), `FixedOpen` (`OpenSource`),
    `FakeConditionsView` (`ConditionsView`, for readers), `RecordingConditionLayer`
    (`ConditionLayer`), `FakeHands` (`HeroHandsView`, for the HUD's tests), `RecordingHeroPicks`
    (`HeroPicks`, ADR-0011), `RecordingHeroUses` (`HeroUses`), `FakeCreaturesView`
    (`CreaturesView`), `FakeRosterView` (`RosterView`), `RecordingBuildPart` (`PartyBuildPart`),
    `RecordingCreatureMaker` (`CreatureMaker`), and ADR-0017's `FixedPartyView`, which serves
    `EyePoseSource`. Each override of a typed method returns explicitly (`breaking-changes.md`,
    4.7).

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
| Allocation of records in hot paths (a strike's hits, shots each frame) | ADR-0013's Hits row over 0.5 ms in the benchmark | Pools only of Hits-internal scratch (touch lists, candidate arrays), never of a record that is announced or handed out (Decision 2) |
| ADR-0017 changes `EyePoseSource` or `ViewPose` | Decision 13, Hero actions' aim and Creature behaviour's sight read a name that no longer exists | A one-line amendment here; the contract (a point and a unit direction, read by query in the step) stands |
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
| TR-actions-020 (new in the 2026-12-13 review) | hero-actions.md 29 | Decision 1: a rule keeps a remainder by returning it in its `out` record; `ActionsRules.advance_hand` counts a recovery from the moment the wind-up ended; `actions_hand_test.gd` (Validation 7: the same world time at 30, 60 and 144 steps a second, to within one frame at the release) |
| TR-actions-012 | hero-actions.md 23 | Decision 6: `CoverSource.covering(out)`, Hero actions' adapter, handed by `Hits.bind_actors` and read by `HitsRules.pick_hero`; `hits_pick_hero_test.gd` and `actions_cover_test.gd` |
| TR-actions-013 | hero-actions.md 24, 24a, F6, F7 | Decision 10: `HeroUses` (pause screen owner), `ActionsRules.charge_use` (formula 6), formula 7 in `ActionsFormulas`; knobs `menu_use_time`, `menu_use_limit`, `room_draughts`, `draught_share` in `actions_knobs.json`; `actions_menu_use_test.gd` |
| TR-hits-001 | hits-damage-and-defence.md 1 to 4 | Decision 4: `HarmReceivers` (side, can be harmed, untouchable, immunity, Fortune edge, take harm) implemented by H&P for heroes and by the roster for creatures, routed by App's `Receivers`; party as one body picks heroes (Decision 5); `hits_receivers_test.gd` |
| TR-hits-008 | hits-damage-and-defence.md 12, 13 | Decision 5: no roll to hit; `HitsRules.order_reach` and `order_burst` take the nearest first, ties by bearer order; `hits_order_test.gd` |
| TR-hits-023 (new in the 2026-12-13 review) | hits-damage-and-defence.md 18; conditions.md 23 | Decision 7: `hits_kinds.json`, Conditions' `conditions_harm_kinds.json` by `extra_rows_file`, `ward_<id>` rows checked, `ref`s, and `strike()` refusing an unknown kind; `hits_kinds_schema_test.gd`, `hits_strike_fault_test.gd` |
| TR-conditions-005 | conditions.md 9, 10, F4, F6 | Decision 8: `ConditionRules.dose` (one of each kind, stronger wins, formula 4) and `step_condition` (the clock only runs down), cap 12 in `judge_lay` check 1, formula 6 in `ConditionsFormulas`; `conditions_dose_test.gd` |
| TR-conditions-008 | conditions.md 13 to 15 | Decision 8: `judge_lay` checks 1 and 5 (a hero's bar needs a reach, shot or burst; steadied; one bar at a time), `hero_bar_time_max` and `bar_rest` from `conditions_knobs.json`, `marks_after`; feet only by modifiers with stack keys; `conditions_bar_test.gd` |
| TR-conditions-009 | conditions.md 16 to 19, F5 | Decision 8: `cure` (formula 5; by word or by family, both families in one call), `lift`, ends on harm and down (ADR-0006's answers), nothing laid on a Down hero or dead creature (check 2 through `HarmReceivers`); `conditions_end_test.gd`. Rest (rule 19): `ends_on_rest` and the handler `_on_party_rested` are here and tested with a stand-in; only the announcement's own name and wire wait for system 15's record |
| TR-conditions-013 | conditions.md 23 | Decision 7: `venom` as Conditions' extra rows into `hits_kinds`, `ward_venom`, `hold_body`, `hold_mind` in `conditions_stats.json` for heroes and creatures; `hits_kinds_schema_test.gd` (Validation 10) |
| TR-conditions-020 (new in the 2026-12-13 review) | conditions.md 7, 25 | Decision 9: `grant_immunity` and `withdraw_immunity` by source, ending what a grant covers; not saved; granted again in `PartyBuildTask` after Conditions' rebuild; `conditions_grant_test.gd`, `party_build_order_test.gd` |
| TR-hud-014 | hud.md 30 to 32 | Decision 10: `HeroHandsView.press_check(act_slot)` and `act_aim(slot, act_slot)`, with `hand_of` for a hand winding up a shot or aimed burst; `actions_queries_test.gd` |
| TR-behaviour-022 (new in the 2026-12-13 review) | creature-behaviour.md 35, 39; ADR-0014's ask | Decision 11: `CreaturesView.look_of(creature, out: CreatureLook)` with every field ADR-0014 asks, `RosterView.creature_of` for kind, hurt, death and its elapsed time; `behaviour_look_test.gd` |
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
   a covering Standing hero takes a `one` blow, two covering are drawn between, Down never chosen;
   **one Standing hero still takes one number** from the stream, and none Standing takes none.
5. `hits_strike_fault_test.gd`: unknown kind, empty label, a field past its limit, world stopped, a
   `strike` from inside a strike on the same sink (`strike_in_progress`), and the same `Strike`
   object handed twice (`strike_reused`): one fault each, nothing touched, no reply.
   `hits_receivers_test.gd`: routing; PARTY a fault; down earlier this frame touched for 0, down in
   an earlier frame not touched; **a shot meeting the party in the frame its last Standing hero
   went Down touches the highest slot of that strike for 0**, and flies on the next frame.
   `actions_release_test.gd` and `behaviour_release_test.gd`: two releases hand `strike()` two
   distinct `Strike` objects (Decision 2). `hits_answer_test.gd`: two strikes by one issuer in
   one frame hand `answered()` two distinct `StrikeAnswer` objects.
6. `conditions_grant_test.gd`: a grant ends what it covers with `immune`; withdrawing one source
   keeps another's grant. `conditions_cure_test.gd`: a cure by word to a reach; by `body` and
   `mind` together in one call; nothing to end answers empty lists.
7. `actions_hand_test.gd`: the same act takes the same world time at 30, 60 and 144 steps a second,
   to within one frame at the release; `actions_press_test.gd`: a `HeroPicks.pick` recorded in F2
   is taken in W1; `actions_queries_test.gd`: `press_check` gives each of its words, `not_running`
   while the world is stopped.
8. `roster_read_test.gd` with `FakeWorldQuery` counting rays: three candidates, the first blocked:
   two rays, the second read; 24 blocked: 24 rays, no read. `behaviour_make_test.gd` with
   `RecordingCreatureMaker` and `FakeParty`: per creature, one `make_creature`, one
   `add_creature_bearer` with the kind's bases and `move_speed`, one grant per immunity with
   `&"roster"`, in placement order.
9. Every module that holds a base runs through that base's fake in its own unit tests, with the
   array arguments its own code builds (Guideline 3, P2).

Integration tests (`tests/integration/`, in the tree):
10. `hits_kinds_schema_test.gd` (shipped data): `venom` is a kind, `harm.venom.name` and
    `harm.bodily.name` exist as text, `ward_venom`, `hold_body` and `hold_mind` exist for both
    bearers, a kind with no ward rows is refused.
11. `party_build_order_test.gd`: a load with a saved condition, the starting kit and a
    `RecordingBuildPart` as the granting part: parts run in Decision 9's order, nothing announced
    before `party_ready`, which is the last announcement. A save naming an unknown calling: the
    task is `FAILED` with `party.build.unknown_calling`, no part runs, nothing is announced.
12. The wiring test (ADR-0006 Validation 9) checks `bind_actors`, each `bind_view` (Hero actions,
    the roster, Creature behaviour, each handed an `EyePoseSource`) and `bind_build_parts` were
    each called once at Boot.

Real machine: none. Nothing here needs a graphics card, a sound card or a person's eyes.

## Related

- ADR-0005 (bases, adapters, building step, streams), ADR-0006 (signals and bursts), ADR-0007
  (tables and second owners' rows), ADR-0010 (bodies, `Strike` shape fields, rays), ADR-0011
  (`HeroPicks`), ADR-0013 (budgets, the read rays), ADR-0014 (the creature view's fields), ADR-0017
  (the view line).
- `architecture.md` § 13.4, § 13.5; review slices 1 to 3 of 2026-12-13; the coordinator's rulings:
  "Names fixed for all" items 7, 11 and 12, and rulings 26 (`EyePoseSource`), 27
  (`key_slug_is_file_slug`), 29 (requirement ids) and 30 (this record's five points: its size, the
  App-built router, grants after the restore and never saved, a creature's immunities as grants with
  `&"roster"`, one `PartyBuildTask`).

### Asks of other documents

Each ask is complete and final; the last column is what this record stands on if it is refused.

| Of | Ask | If refused |
|---|---|---|
| ADR-0004 | None. Decision 2's `w4_bodies` row already ends with "the roster's read, last" (Name 11), which is `Roster.step_read`; `CreatureBehaviour.push_by_parts` and `walk_creatures` are its "creatures pushed by parts" and "creatures walk" | Nothing asked |
| ADR-0005 | (1) Decision 9, stage 9, in its order (roster, receivers, conditions, hits, hero_actions, creatures, movement): `receivers = Receivers.new(heroes.hero_receivers(), roster.creature_receivers(), logger)` directly after the roster and before Conditions, handed to Conditions and Hits; `creatures` handed `roster.creature_maker()`; after Movement, `hits.bind_actors(hero_actions.cover_source(), creatures.open_source(), <Movement's PushSink>, creatures.push_sink())`, and `hero_actions.bind_view`, `roster.bind_view`, `creatures.bind_view`, each handed Movement's keeper as `EyePoseSource` (ADR-0017, ruling 26); `heroes.register_stats(rows)` once per module's stats file, then `close_catalogue()`; `heroes.bind_build_parts([hits.build_part(), conditions.build_part()])`. (2) Key Interfaces: `Conditions._init` gains `pools: PartyPools` and `receivers: HarmReceivers` after `stats`. (3) Decision 3's table of bases gains `HarmReceivers`, `CoverSource`, `OpenSource`, `PartyBuildPart`, `HeroUses`, `CreatureMaker`, with the fakes of this record's Guideline 11. (4) Line 216, `HeroesAndParty.pools()`, reads `HeroesAndParty.party_pools()`. (5) Its `project.godot` settings and its ban check: set `debug/gdscript/warnings/untyped_declaration` to Error (2), so `var a = []` is refused at parse (P2), with `debug/gdscript/warnings/exclude_addons` left on (its default), so `addons/` (the test runner) is not held to it; the test suite is run once with the setting on before ADR-0005's story closes | (1) to (4): this record's Key Interfaces and Decision 13 stand as the contract and App's stories follow them. (5): Guideline 3's rule stands alone (every caller run through its base's fake, arrays built by the caller), which is the only guard P2 found for the typed-but-wrong case anyway |
| ADR-0006 | (1) Key Interfaces: the views' queries cite this record. (2) Met: ADR-0006's catalogue has Hits D on `party_ready`. (3) The line-291 example `PartyPools.change_health(2, -14, &"blow")` gains its `out`: `change_health(2, -14, &"blow", answer)`. No signal, argument or phase changes | (1), (3): this record's signatures stand; the example is read as a sketch. (2): Hits empties its accounts when the building step begins instead (Decision 9) |
| ADR-0007 | (1) One line that `extra_rows_file` is general (any table may name one). (2) The files `hits_kinds` (`assets/data/hits/hits_kinds.json`) and `conditions_harm_kinds` (`assets/data/conditions/conditions_harm_kinds.json`, into `hits_kinds`) in its list of files. (3) Nothing on ruling 27: `hits_kinds` does not turn `key_slug_is_file_slug` on (Decision 7) | (1), (2): Decision 7 stands, the schemas declare the files as written here. (3): nothing asked |
| ADR-0008 | (1) Decision 4's lists read "build party (`PartyBuildTask`, `&"build_party"`, ADR-0018 Decision 9)" in place of "H&P building; Conditions rebuild" and "build party" (ruling 30). (2) The "creatures" entry is `CreatureBehaviour.creature_task()`, which makes creatures through `CreatureMaker` (Decision 12). (3) A failed build is a failed run like a failed place: `FAILED` with `party.build.unknown_calling` | Ruling 30 binds (1); for (2) and (3) this record's names stand and ADR-0008's entries are read as these tasks |
| ADR-0010 | `StrikeAnswer.hits: Array[HitResult]`: `HitResult` is defined here, and is shared read-only (Decision 2). `StrikeIssuer.answered`'s comment says the `StrikeAnswer` is made new for each strike and belongs to the issuer from that call on | `HitResult` stays defined here; ADR-0010's comment is read as pointing here |
| ADR-0013 | Decision 8's query table: the roster's read, at most 24 `MASK_WORLD` rays a frame, usually one | Decision 13's bound (one ray per candidate, at most the place's 24 creatures) stands as this record's own figure |
| ADR-0014 | (1) Its ask of "the Roster's record" is met by Decision 11 (rename the row to ADR-0018). (2) Its play diagram (line 457) stops listing "last ground hit" among Creature behaviour's state: Figures reads it from ADR-0010's `BodyGroundView.last_ground_of(id, out)` ("Names fixed for all" item 7) | Decision 11's fields stand; `CreatureLook` gains no ground field either way |
| ADR-0017 | Met by `EyePoseSource.eye_pose` (ruling 26): Hero actions, the roster and Creature behaviour are handed it by `bind_view` at stage 9 (Decision 13). Its ask row may read "Met" | Nothing asked |
| `architecture.md` | (1) § 13.4 and § 13.5 point here. (2) § 4.4 row 12 (Creature behaviour, line 337): makes the creature bearer calls and holds `CreatureMaker`, `EyePoseSource`, `ConditionLayer` (Decision 12; Key Interfaces). (3) § 4.4 row 13 (Roster, line 338): its interface reads `CreatureMaker.make_creature(kind_id, placement, out)` (adapter `creature_maker()`), `HarmReceivers` for creatures (`creature_receivers()`), `RosterView` queries and the `step_read` step in place of `make(kind_id, placement)`, `harm(...)`, `read(creature)`; its dependencies read `PartyStats` (reads `max_health`), `WorldQuery`, `MoverRegistry`, `EyePoseSource`, `ClockView`, `Deferrer` in place of "`PartyStats` creature bearers", which Creature behaviour makes. (4) Line 1302, `add_creature_bearer(id: BearerId, bases: Dictionary) -> void`, reads `add_creature_bearer(id: BearerId, bases: Dictionary[StringName, float]) -> bool` (with § 13.4's other changes of Decision 3) | This record's Key Interfaces stand; architecture version 6 is read as pointing here |

## Review record

Written 2026-12-13. Reviewed 2026-12-13 by the technical director (gate TD-ADR): **CONCERNS**, 4
blocking and 16 advisory; the decisions were found sound and no decision was made again. The
coordinator's rulings 26 to 30 were taken with it. Every finding was taken:

- B1 (ruling 26): every `bind_view` takes `EyePoseSource`; Creature behaviour's `bind_view` added;
  Decision 13's opening paragraph; Risks row 4; the ADR-0017 ask reads "Met".
- B2 (ownership): Decision 2's "handed over, not lent" paragraph, in the reviewer's words; the
  `Strike` rule held by Hits' `strike_reused` check in every build plus the issuers' release tests
  (Validation 5), not by a copy; Risks row 3's fallback narrowed to Hits-internal scratch.
- B3 (missing surfaces): `Roster` and `CreatureBehaviour` with typed `_init`s; `CreatureMaker` and
  `NewCreature` (Decision 12; no removing call, the roster drops its own on `area_left`); a fake for
  every base (Guideline 11).
- B4 (ruling 29): TR-hits-023, TR-conditions-020 and TR-behaviour-022 marked new; TR-actions-020
  added as a row (checked against `requirements-baseline.md`).
- A1: `press_check` gains `not_running` (rule 7 check 1); `nobody_ready` named a query word.
- A2: `CureRequest.families` replaces the single family word; both families in one call.
- A3: the last-Down shot in Decision 4, `HitsRules.last_down`, a test case.
- A4: GDD silent; one draw whenever there is a candidate, one included; decided in Decision 5, tested.
- A5: the re-entrant refusal (`strike_in_progress`) in Decision 5 and its test.
- A6: probed (P2); Guideline 3 rewritten; `untyped_declaration` asked of ADR-0005.
- A7: every record written as typed `var`s; `BurstPoint` replaces the one-element array.
- A8: `Receivers.new(heroes, creatures, logger)` in both places.
- A9: ADR-0005 line 216, ADR-0006 line 291, architecture row 13 and line 1302 added to the asks.
- A10: ADR-0008 and ADR-0013 in Depends On; the dependency graph sorts with no cycle.
- A11: the aim reads last frame's eye pose (Decision 13).
- A12: the build's failure path and a refused restore (Decision 9), with a test.
- A13: ruling 27 not turned on for `hits_kinds`; `name_key` derived from the id (Decision 7).
- A14: last ground hit read from `BodyGroundView` (Decision 11); an ask of ADR-0014.
- A15: TR-conditions-013 names its test; Validation 10 checks `hold_body` and `hold_mind`.
- A16: answer words are the GDD's words as snake_case ids (Decision 8).

Confirming look, 2026-12-13, by the technical director: B1 to B4 closed, thirteen advisories
sampled and closed; one new blocking fault and five advisory, all taken the same day by the
coordinator in the reviewer's words: N1 the `StrikeAnswer` is made new for each strike and
belongs to the issuer (Decision 2, Validation 5, an ask of ADR-0010); N2 Decision 5 names both
cases of `strike_reused`; N3 the identities are kept in a dictionary by instance id; N4
`ReadState.standing` is an `int`, as ADR-0006's signals carry it; N5 `Receivers` is named in the
stage-9 order; N6 `exclude_addons` stays on. With N1 taken the reviewer's verdict is APPROVE.
`CreatureLook`'s fields gained their units from ADR-0014's second pass.

2026-12-13, integration look by the technical director over the seventeen records (APPROVE, eight
advisory faults, all taken by the coordinator in the reviewer's words): F4 the classes' `_on_<signal>` handlers are listed in Key Interfaces from ADR-0006's catalogue; F5
the stale ask of ADR-0006 reads Met.

2026-12-13, the review's re-grade: Decision 8 names rule 19's rule (`ends_on_rest`) and its
handler, so TR-conditions-009's row no longer reads "Partly"; system 15's record has only the
announcement to add.

2026-12-14, an amendment by the coordinator (Hits story 032): **Hits holds no `ConditionLayer`.**
The two GDDs agree that whoever issued a strike lays its condition, using the strike's answer:
Hits rule 26 and its list of what Hits does not do ("lay a condition on a receiver that was hit",
system 10), and Conditions rule 6 ("by the time the call is made the bearer is down", which reads
the answer). `Strike` carries no condition field. So `Hits.bind_condition_layer` (Key Interfaces,
and the stage-9 line "Hits <-> Conditions: bind_condition_layer / bind_strike_sink") is dropped:
App binds only `conditions.bind_strike_sink(hits)`. The one-way call still cannot loop: a tick's
strike is direct, and Hits calls nothing on Conditions. Hits' side of the no-loop test (Hits'
router, answer and listeners refuse a strike handed back during a strike) is
`tests/unit/hits/hits_condition_layer_test.gd`. Architecture § 3.3 and system 9's row are
corrected to match. The lines above are left as written, and this amendment governs them.

## Amendment 2026-12-14 (second): creatures in tiers (ADR-0020)

In effect from 2026-12-14, when ADR-0020 was Accepted on the owner's confirmation; where the
lines above differ, this amendment governs.

- **Decision 12.** Every creature placed is still made at load, in placement order (record,
  bearer, immunities). Step 2 ("Sets its body in the `MoverRegistry`") is done for a creature when
  it becomes Active or Still, and undone when it becomes Dormant (ADR-0020 Decision 5);
  `CreatureActivity` decides the tier. A creature's record is never changed by a change of tier.
- **Decision 13, the read.** Candidates are the living creatures with a body in the registry, so
  **at most 48 rays a frame** (24 Active and 24 Still; up to 56 in ADR-0013's named worst frame
  (g)), not 24. The rule still has no cap of its own.
- **Harm to a Still creature** is taken as now (health is the roster's) and makes it Hunting in the
  frame of the harm (rule 10; the game-designer's reading), its `cry_delay` counted from that
  frame; Creature behaviour's harm handler writes the mind whatever the tier and calls
  `CreatureActivity.ask_wake(creature, &"harm")`, and only the creature's entry into the ring waits
  for the next `w2_creatures`.
- **Across a floor** (ADR-0020 Decisions 6 and 7): footsteps never reach a creature across a floor
  (`floor_gap`, 2.5 m); a loud event reaches it only by a route within `hear_range` of path, and a
  cry only by a route within `cry_range` of path. Creature behaviour's sense and cry code reads the
  route answer from `CreatureActivity`, never a new search per think.

## Revision (2026-12-14)

- Key Interfaces gains `PartyBodyView`'s queries, which ADR-0006 leaves to this record: `feet() ->
  Vector3`, `velocity() -> Vector3` (the last moved step's, kept while held), `facing() -> float`
  (yaw), `tilt() -> float`, `where() -> CylinderWalker.Where`. Its six signals and
  `is_announcing()` stay ADR-0006's. Party-movement story 005 lead ruling 3.


## Amendment 2026-12-14 (third): `check_list`'s accepted signature, `HeroesAndParty.teardown()`

In effect from 2026-12-14. Written by the technical director for heroes-and-party story 008 lead
ruling 2 (repeated in stories 009 and 010), story 023 (second pass, lead ruling 5) and story 022
lead ruling 8, under the owner's standing approval. Key Interfaces' lines above are read with
these; where they differ, this amendment governs.

- **`PartyRules.check_list`** (Decision 3 item 1; Key Interfaces, `party_rules.gd`) reads:

  ```gdscript
  ## Rule 16, R91: judges `changes` in order, each against the state the earlier ones leave, on a
  ## scratch copy of only the named bearers' entries; `book` is read, never written. `catalogue`
  ## is each bearer kind's stat entries, indexed by `BearerId.Kind` (one list may name a hero, the
  ## party and a creature); `heroes_open` is false in No party (`no_party` is judged here). Fills
  ## `out`; accepted, returns the scratch by `ModifierBook.key_of` (each bearer's whole entry list
  ## after the list) for the caller to swap in, empty on a refusal. Copy on write: one new
  ## `ModifierEntry` per ADD, no other. `made`, when valid, is called once for each `ModifierEntry`
  ## constructed (the caller's count; story 023).
  static func check_list(book: ModifierBook, changes: Array[ModifierChange],
      catalogue: Array[Dictionary], heroes_open: bool, tuning: PartyTuning, out: ChangeAnswer,
      made: Callable = Callable()) -> Dictionary[String, Array]
  ```

  It replaces `check_list(book, changes, stats: Dictionary[StringName, StatDef], tuning, out) ->
  void`. `made` defaults to `Callable()` so a pure caller passes nothing; the helpers that
  construct entries (`PartyRules.copy_entry(entry, made)`, `copy_entries(entries, made)`,
  `make_change(entries, change, made)`) take it as a required parameter, so a new caller chooses.
  The count lives with `HeroesAndParty` (`entries_made()`, a test seam, as `recompute_count()`);
  `ModifierBook` holds no count and `check_list` writes nothing to it.
- **`HeroesAndParty.teardown() -> void`** (ADR-0005 Decision 10): lets go of the bound build parts,
  the store kept at `register_fields` and its `FieldWriter`; drops any connection made to it (it
  connects none); sets a torn-down flag, after which a build from a save is refused (no store) and
  the save writer writes and logs nothing. The binding stays taken (a later `bind_build_parts` is
  refused); the party's state is left as it is; emits nothing, logs nothing; safe to call twice.
  App appends it to `built` at Boot stage 8, after the navigation maps and before Movement.
- **Performance Implications, H&P.** `apply` copies on write and recomputes only the finals a
  change names and their readers (story 023). Row 3's busy frame is ADR-0013's named worst frame
  (h), 2.0 ms at the class (ADR-0013 amendment 2026-12-14 (b)); a native modifier store is not
  funded, and this record's contracts above are what one would keep if it ever is.
