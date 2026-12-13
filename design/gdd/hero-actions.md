# Hero Actions

> **Status**: Approved
> **Author**: the owner and the studio's agents (authoring agent, 2026-12-12)
> **Last Updated**: 2026-12-12
> **Last Verified**: 2026-12-12
> **Implements Pillar**: Pillar 4, Free Feet, Four Committed Hands; secondarily Pillar 2, Danger Is the Only Gate
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) 2026-12-12. The check was run by the authoring agent against the pillars, as the design skill requires, and the concerns were accepted by the same agent on the owner's standing instruction to decide without asking; no separate reviewer has read this document and the owner has not seen it. Nothing was found that contradicts a pillar. Four concerns were recorded, and each is in Open Questions: (1) Detailed Design, rule 31, with Edge Cases, "Walking backwards while shooting": Pillar 4's design test picks "a slower one that can be punished" over "a quick safe attack", and the Outrider's `loose` was quick, reached 40 m, had no whiff cost and left the feet at full speed. Settled on paper 2026-12-12 (ruling R92): the creative director read these four concerns at the phase gate and found that this one contradicts Pillar 4's design test and could not be left to play, so a bow's draw now slows the party by a quarter (rules 19 and 31). The amount is the combat room's; that the draw has a price is not. The creative director left concerns (2) to (4) to play. (2) Player Fantasy, "Mashing", and Detailed Design, rules 12, 17 and 20: Pillar 4 asks for acts that are "timeable" with "a price if mistimed". This document makes a hero's act timeable (a fixed wind-up) and gives three prices (a whiff, a broken act, a spent hand), but whether waiting for the moment beats pressing as soon as a hand is ready depends on creatures' tells, openings and blows, which systems 12 and 13 own. "The game does not punish that with a rule. The fight does" is a promise this document cannot keep alone. (3) Detailed Design, rule 24: the anti-pillar says "Fights are always real time", and a player may still stop the world and use three things for each hero. The rule bounds that and prices it; it does not remove it, because Game flow allows it and has no notion of being in a fight. (4) Detailed Design, rules 23 and 31: cover held for 54% of the time (70% with the first draft's 3.0 s hold) may blunt Pillar 2's danger against anything that strikes one hero at a time. Pillar 3 is served here only by hooks (acts come from what is found and taught); nothing in this document is itself a reward.

## Summary

Hero actions runs the party's four hands. One ready hero is up; `attack`
or `quick_spell` begins that hero's main or second act, and the next ready
hero is then up. Every act is a fixed wind-up, one moment of release and a
recovery, cannot be called back, and can be broken by a heavy blow. It
exists because Pillar 4 is the bet the game rests on: free feet, and four
committed, timeable acts with a price if mistimed.

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Input and bindings, Party movement and camera, Heroes and party, Hits, damage and defence, Conditions`

## Overview

Hero actions is the rule for the party's four hands. The party walks as one
body (Party movement and camera), but it fights as four people. Each hero has
one **hand**: at any moment that hero is ready, or is somewhere inside one
**act**. An act is one swing, one shot, one spell or one raising of a shield,
from the press that begins it to the moment the hero is ready again.

The player commands all four with two buttons. Exactly one ready hero is
**up**. `attack` begins that hero's main act and `quick_spell` begins that
hero's second act, and the next ready hero is then up (the owner's
decision of 2026-12-08). So four presses in a row send four
different people into four different acts, each on its own clock, while the
feet stay free the whole time.

Every act has the same shape:

- a **wind-up**, whose length never changes, so it can be learned;
- a **release**, one moment at the end of the wind-up, when the blow is
  struck, the arrow leaves or the spell goes off;
- for a few acts a **hold**, while something lasts, such as a raised shield;
- a **recovery**, after which the hero is ready again.

Once begun, an act cannot be called back. That is the commitment in Pillar
4, and the price of a bad moment is the act itself: a swing at empty air, a
spell broken by a heavy blow, a hand that is still recovering when the
opening comes.

What this system does:

- **Keeps the four hands.** Which hero is ready, which is in an act and how
  far along, who is up.
- **Takes the presses.** It reads `attack`, `quick_spell`, the two step
  actions and the four pick actions from Input and bindings and decides
  what each one does.
- **Runs each act.** It counts the wind-up, does the release, counts the
  hold and the recovery, all on Game flow's world clock.
- **Defines what an act is, as data.** An **act definition** is a row of
  numbers and names: how long the wind-up is, what the release does, what
  it costs. A weapon, a skill or a spell supplies a definition, and this
  system runs it without knowing what an item or a spell is.
- **Says what breaks an act**, and what a broken act costs.
- **Says which hero is covering**, for Hits, damage and defence, which is
  how a Warden steps in front of a blow meant for someone else.
- **Tells everything.** Every change of a hand is announced, so the plates,
  the poses and the sounds can follow within a frame.

What it does not do. It works out no harm: at the release it hands a strike
to Hits, damage and defence. It decides no condition: it passes a hit on to
Conditions. It owns no weapon, skill or spell, only the shape their numbers
must take. It draws nothing and plays no sound: 30 HUD and 31 Combat
presentation and feedback do, from what this system announces. It does not
run creatures: their acts and tells belong to Creature behaviour. It never
stops or steers the feet.

The game needs it because Pillar 4 is the bet the whole concept rests on.
The concept's first milestone, the grey-box combat room, is a test of this
document: four heroes with two committed acts each, against three kinds of
enemy, to learn whether timing four hands with free feet is good to play.
This document therefore also gives the first party its eight acts, as
stand-in content, so the room can be built before weapons, skills and
spells exist.

*Framing, decided without a question dialog on the owner's standing
instruction:* both the player-facing rule and the data layer beneath it are
described, because this system is `Gameplay` in the systems index. No
architecture decision exists yet for it, so none is cited. How the hands
are held in code (one node for each hero, a table, an autoload) is not
decided here and becomes an architecture decision.

## Player Fantasy

**Two fingers command four people, and each of them means it.**

The player engages with this system directly and all the time: it is the
half of a fight that the feet are not. Pillar 4 says it whole: "The party
moves as one body and can always reposition; each hero's attack or spell is
a separate, committed, timeable act with a price if mistimed." The concept
calls the result "quick feet, heavy hands".

The feeling aimed at is that of a small company led by one will. The player
is not one fighter with four weapons. The player is the one who says *now*
to Aldith, then *now* to Corm, and each of them puts their whole weight
behind it.

Three moments this system must make happen:

- **The answer in time.** A marsh brute draws its club back. The player has
  seen that draw before and knows how long it lasts. A press, and Aldith
  steps across with her shield as the club comes down. The blow that would
  have put Tobin on the ground lands on the one hero built to take it.
  Nothing on the screen said "press now". The creature's shoulder did.
- **The heavy blow that lands.** Corm's hew takes more than a second to
  come round. Started on a whim, it cuts air, and Corm stands spent while
  the pack closes. Started as the brute's own swing ends, and held to by
  the feet, it lands in the opening and the brute goes down. The same
  button, the same numbers; the difference was when.
- **The spent hand.** All four heroes have just acted. For a second and a
  half there is nothing to press, and the right thing to do is to move. The
  party backs round a pillar, the first hand comes ready with a sound the
  player knows without looking, and the next exchange begins.

What the player should come to feel after a quarter of an hour is rhythm:
each hero has a tempo, quick Wenna, slow Corm, and a fight is those four
tempos laid against the enemy's. The concept's go or no-go test asks for
exactly this: testers who "time actions against tells, reading the creature
and the sound without watching the hero plates".

What it must never feel like:

- **A cooldown bar game.** If the player watches four meters and presses
  when one fills, the design has failed. The plates are there to be glanced
  at; the fight is read from the creatures and heard from the party.
- **A turn in disguise.** Nothing pauses, nothing queues, and no hero waits
  for another. The anti-pillar is plain: "Fights are always real time."
- **Mashing.** Pressing as fast as possible sends all four hands out at
  once, at whatever happens to be in front, and leaves the party with
  nothing to answer the next tell. The game does not punish that with a
  rule. The fight does.
- **Punished by the interface.** A press that could not do what the player
  meant does nothing and says why. It never turns into some other act.

*Candidate framings weighed (creative-director lens), with the pillar each
leans on:*

1. *The company commander*: "you say now, they mean it". Anchored to the
   shield stepping across. Pillar 4, "a separate, committed, timeable act".
   **Chosen**, because it explains why the party is four hands and not one
   fighter with four weapons.
2. *The drummer*: the fight as four tempos. Anchored to the spent hand
   and the ready sound. Pillar 4, "free feet". Kept as the second half of
   the text above, since rhythm is what the commander's orders add up to.
3. *The duelist*: one perfect counter-blow. Anchored to Corm's hew. Pillar
   4, "a price if mistimed". Kept as one of the three moments and not as
   the frame, because a duel is one hand, and this game's own idea is four.

## Detailed Design

### Core Rules

Thirty-one rules in six groups: the four hands (1 to 5), presses (6 to 10),
an act (11 to 19), what breaks an act (20 to 23), outside the fight (24 to
26, with 24a added for the combat room), and housekeeping (27 to 31). Names in `code style` are tuning values;
their figures are in Tuning Knobs.

Three words are used throughout. An **act** is one use of an **act
definition** by one hero, from the press to the moment the hero is ready
again. A **hand** is one hero's readiness to act. The hero who is **up** is
the one the next press acts through. Input and bindings calls the things a
button does "actions"; to keep the two apart this document never calls an
act an action.

#### The four hands

**1. Four hands.** Each hero has one hand. A hero is in at most one act at a
time. The four hands do not wait for each other: any number of heroes may be
in acts at once, each on its own clock.

**2. The states of a hand.** A hand is in exactly one of five states:
**Ready**, **Winding up**, **Holding**, **Recovering** or **Down**. The table
is in States and Transitions. Three of them are timed, and all timing is on
Game flow's world clock (`design/gdd/game-flow.md`, rule 5).

**3. Ready.** A hero is **ready** when all three hold:

- the hero is Standing (Heroes and party, rule 9);
- the hero's hand is in the state Ready;
- the hero does not carry the mark `no_acts` (Conditions, rule 14).

Nothing else makes a hero unready. A hero with no mana, a hero who carries
`no_spells`, and a hero with an empty act slot are all ready. What such a
hero cannot do is refused at the press (rule 7), where the player is told
why.

**4. Who is up.** At most one hero is **up**: the hero the next press of
`attack` or `quick_spell` acts through. The hero who is up is always ready.
When no hero is ready, nobody is up.

Being up changes nothing else. It draws no blow, gives no defence and costs
nothing.

**5. When who is up changes.** It changes for five causes and no others.

| Cause | Who is up afterwards |
|-------|----------------------|
| The hero who is up begins an act | The next ready hero in slot order after that hero, going round from slot 4 to slot 1 (formula 3). If none is ready, nobody |
| The hero who is up stops being ready for any other reason (goes Down, gains `no_acts`, pays for a use from a menu) | The same |
| The player steps (rule 9) | The next or the previous ready hero in slot order |
| The player picks a ready hero (rule 9) | That hero |
| Nobody is up, and a hero becomes ready | That hero. If several become ready in the same frame, the first of them in slot order after the hero who was up last |

- A hero who becomes ready while another hero is up does not become up.
  Who is up never changes from under the player's finger.
- When a party is built, the first ready hero in slot order is up.
- The first row is the owner's decision of 2026-12-08: "Attacking or using
  a spell switches to the next ready character."
- Slots are Heroes and party's. If a later system lets the player change
  which hero stands in which slot, the hero who is up stays up, and
  stepping follows the new order from then on.

#### Presses

**6. Two acts for each hero.** Each hero has two **act slots**, the **main
act** and the **second act**. Each holds one act definition or is empty.
`attack` begins the main act of the hero who is up. `quick_spell` begins
that hero's second act.

- What fills a slot is decided by the system that owns the source: the
  weapon in hand (22 Items, equipment and inventory), the skill or spell
  chosen as the quick one (18 Skills and masters, 11 Spells and schools).
  Until those exist, rule 31 fills all eight slots of the first party.
- `quick_spell` is the owner's working name for the button. The second act
  need not be a spell. For the Warden it is a shield.

**7. A press.** When `attack` or `quick_spell` arrives, these checks are made
in order, and the first that applies gives the result.

| # | Check | Result | Who is up |
|---|-------|--------|-----------|
| 1 | No party is Live, or the world is not Running | Nothing happens and nothing is announced. Input and bindings does not know whether the world runs; this check is the filter that drops a play press while the world is not Running, the resume delay included (ADR-0009 Decision 3; ruling R97, point 4) | Stays |
| 2 | Nobody is up | The press is remembered (rule 8) | Still nobody |
| 3 | The slot of the hero who is up is empty | Refused: `no_act` | Stays |
| 4 | The act is a spell and the hero carries `no_spells` | Refused: `hushed` | Stays |
| 5 | The hero's mana is less than the act's cost | Refused: `no_mana` | Stays |
| 6 | Otherwise | The act begins: the hand goes to Winding up, "act began" is announced, and who is up changes (rule 5) | Changes |

- A refused press does nothing but announce itself with its reason. It
  spends nothing, starts no clock and never turns into another act. In
  particular, `quick_spell` on a hero with no second act does not fall back
  to the main act.
- A refusal leaves the same hero up, so the player can at once press the
  other button, step, or pick.
- The act begins in the frame the press is delivered. This system adds no
  delay.

**8. An early press is remembered, briefly.** A press of `attack` or
`quick_spell` made while nobody is up is kept for `press_memory` (0.15 s on
the world clock). The time is counted from the world clock as it stands in
the frame this system receives the press. Input and bindings stamps presses
on the interface clock and owns no world time, so that stamp is not used
here.

- If a hero becomes up within that time, the press is taken in that frame,
  through the checks of rule 7, as if it had just been made.
- If the time runs out, the press is refused: `nobody_ready`.
- Only one press is kept. A later press takes its place, and the earlier one
  is refused: `nobody_ready`.
- The memory is emptied without a refusal when the world stops running
  (rule 26).

Why so short: it forgives a press a few frames early, which a player who is
watching the creature and not the plates will often make. It is too short
to line up an act in advance, so holding back until the right moment stays
the skill.

A press with nobody ready costs nothing more than this. Input and bindings
asked whether a press at the wrong moment should cost something. It does,
whenever it begins an act: that act runs whole. A press that begins nothing
is not a mistimed act, only a finger ahead of the party, and a penalty for
it would punish the player for the interface.

**9. Stepping and picking.**

- `hero_next` puts the next ready hero up, counting on in slot order from
  the hero who is up now and going round. `hero_previous` counts the other
  way. If nobody is up, or no other hero is ready, it is refused:
  `no_other_ready`.
- `hero_pick_1` to `hero_pick_4` put the hero in that slot up, if that hero
  is ready. If that hero is up already, nothing happens and
  nothing is refused. If that hero is not ready, it is refused: `not_ready`,
  naming the hero. Every slot holds a hero: Heroes and party's rule 1 makes
  the party exactly four.
- Stepping and picking take no time and cost nothing. They may be done
  while other heroes are in acts.
- A step or a pick is never remembered.
- Another system may ask for a pick by slot, with the same result: the HUD
  does when the player clicks a plate with the pointer free.

The owner's words: a ready hero can be stepped to or picked, "but unready
Heroes can't be picked that way".

**10. One press, one act.** Every command in this system is a single press.

- No act is charged, kept up or aimed by holding a button. A button held
  down begins one act and no more.
- No command needs two buttons at once.
- No act can be called back by the player once it has begun. There is no
  cancel and no feint.

So Input and bindings' rule 13 (hold or toggle) has nothing to offer here,
and the systems index's contract "Held buttons" is met by having none.

#### An act

**11. Act definitions.** An act definition is one row of data. This system
keeps the list, and the system that owns the source of an act supplies its
rows: a weapon, a skill, a spell. This system reads the fields below and
knows nothing else about where a row came from.

| Field | Meaning | Limits |
|-------|---------|--------|
| `id` | The row's name | Lower-case letters, digits and underscores, starting with a letter, at most 32 characters; no two alike (ADR-0007; ruling R97) |
| `name_key` | The text key of the act's name | A key under Interface foundation's rule 32 |
| `look` | One word that 31 Combat presentation and feedback turns into sounds and into what the act leaves in the world | From 31's list: the seven looks of its rule 9 |
| `is_spell` | Whether `no_spells` bars it | Yes or no |
| `mana_cost` | Mana spent at the release | 0 to 999 |
| `wind_up` | Seconds from the press to the release | `wind_up_min` (0.15) to `wind_up_max` (3.0) |
| `hold` | Seconds the act lasts after the release | 0 to `act_hold_max` (10.0) |
| `recovery` | Seconds from the end of the act to ready, before haste | `recovery_floor` (0.3) to `recovery_max` (6.0) |
| `whiff_scale` | What a whiff multiplies the recovery by (rule 17) | 1.0 to 1.5 (Tuning Knobs) |
| `feet` | What the party's walking speed is multiplied by during the wind-up (rule 19) | `feet_scale_min` (0.3) to 1.0 |
| `effect` | What the release does: `strike` or `cover` | One of the two |
| The strike | For a strike: every field of Hits, damage and defence's rule 5 except the striker, the side, the reason and the label, with the numbers of its shape (its rules 7 to 9) | That document's limits. The shape is reach, shot or burst |
| `burst_at` | For a burst: `around` the party or `aimed` along the view line, with a `range` in metres | `range` 1 to 60 |
| `carries` | For a strike: a kind of condition and a rank, or nothing (rule 18) | A kind in Conditions' data; rank 1 to 3 |

- An act with the effect `cover` has a hold above 0. An act with the effect
  `strike` has a hold of 0.
- The list of effects is closed at two. An act that mends, cures or lays a
  blessing on the party needs a third, and is a change to this document
  (Open Questions).
- Rows are read at start-up. A row with a field outside its limits, an
  unknown word, or a strike that Hits, damage and defence would refuse is
  refused and reported with its `id`, and a slot that names it is empty. No
  more than `max_act_definitions` (512) rows are kept.

This is the systems index's contract "Actions as data".

**12. The wind-up.** An act's wind-up lasts exactly its `wind_up`, counted
on the world clock from the frame of the press.

**Nothing changes the length of a wind-up.** Not Quickness, not `haste`, not
a condition, not a modifier, not the hero's health. The same act takes the
same time every time it is used, by whoever uses it. The player times acts
by wind-ups they have learned, and Heroes and party's rule 4 binds this
system to keep them fixed.

**13. The release.** When the wind-up has run its length, in that frame and
in this order:

1. **Mana.** If the act has a cost, "spend mana" is asked of Heroes and
   party (its rule 8). If it is refused, the act has **fizzled**: nothing
   further happens in this step or the next, and the hand goes to
   Recovering. Not reachable in the first party's data: nothing in
   Conditions' roster drains mana, and a hero in a wind-up cannot be
   charged a use (rule 24). It is kept for spells that cost more later.
2. **The effect.** A strike is built and given to Hits, damage and defence:
   its numbers from the definition, the hero as striker, the side `party`,
   the aim of rule 14, the reason by shape ("blow" for a reach, "shot" for
   a shot, "blast" for a burst) and a label made from the hero's name and
   the act's name. A cover begins (rule 23).
3. **The hand.** It goes to Holding if the act has a hold, and otherwise to
   Recovering.

"Act released" is announced. The release is one moment, and it is the only
moment at which an act does anything to the world. Hits, damage and defence
says the same from its side: "A strike is issued on one stated moment of the
animation, the end of the wind-up, and on no other."

Mana is taken at the release and not at the press. An act that is broken
before its release (rule 20) costs its time and no mana.

**14. Aim.** Where a strike goes is read at the release, not at the press.
The player aims with the feet and the view during the wind-up.

- **A reach** needs nothing from this system. Hits, damage and defence takes
  the party body's place and facing at that moment (its rule 7).
- **A shot** starts at the view's own point and flies along the view line
  (Party movement and camera, rule 21) as that line lies at the release.
- **A burst `around`** has its centre at the party body's place.
- **A burst `aimed`** has its centre at the first point where the view line
  meets solid ground, a wall, or a receiver the strike could harm, if that
  point is within the act's `range`. Otherwise its centre is the point on
  the view line at that range.

From the press to the release, this system can say in any frame where an
aimed burst would fall if it were released now. Combat presentation and
feedback draws the ring from that, as Hits, damage and defence requires:
"The ground a burst will cover is shown before it goes off."

**15. The hold.** An act with a hold keeps its hand in Holding for exactly
its `hold`. What the act does lasts exactly as long as the hand is Holding.
The only such effect today is cover (rule 23). When the hold ends, by time
or by being broken, the effect ends in the same frame and the hand goes to
Recovering.

**16. The recovery.** The hand is Recovering for the act's recovery time
(formula 2): the definition's `recovery`, shortened or lengthened by the
hero's `haste` (rule 27), and lengthened by a whiff (rule 17). It is never
less than `recovery_floor` (0.3 s) and never more than `recovery_cap`
(8.0 s).

- `haste` is read once, when the recovery begins. A change to it afterwards
  does not touch a recovery already running.
- When the time has passed the hand is Ready. "Hero ready" is announced if
  the hero is then ready by rule 3; a hero who is still barred is not, and
  rule 21 says when that hero is.
- Quickness acts here and only here. A quick hero is ready again sooner;
  the blow itself comes no faster.

**17. A whiff.** A reach or a burst that touched no receiver at all is a
whiff, and the recovery that follows is multiplied by the act's
`whiff_scale`.

- Hits, damage and defence answers a reach or a burst at once with the list
  of what it hit, or says that it touched nothing (its rule 26). That answer
  decides.
- A blow that lands on a receiver immune to it is not a whiff. It landed.
- Nor is a strike on a receiver that died or went Down earlier in the same
  frame: that receiver is still touched by the frame's later strikes and
  takes nothing from them (Hits, damage and defence, rule 27; decided
  2026-12-12 after the second cross-document run, ruling R72).
- A shot is never a whiff here. Whether it hits is not known when the
  recovery begins. The arrow that misses has cost its wind-up, its recovery
  and its opening.
- The first acts use 1.25 for a reach and 1.0 for a burst (rule 31).

This is part of Pillar 4's "price if mistimed": a swing at empty air leaves
the hero open to the game a quarter longer than a swing that connects.

**18. What a hit carries.** If the definition's strike `carries` a
condition, then for every hit in the answer from Hits, damage and defence
this system asks Conditions to lay it (its rule 5): the receiver, the kind,
the rank, this system and the act as the source, the strike's label, the
entry for that hit and the shape of the strike.

- Whether it takes hold is entirely Conditions' to say. A glancing blow
  carries nothing (its rule 6), and this system does not test for that.
- A shot's answer comes when the shot arrives. The asking is done then, even
  if the hero has since begun another act or gone Down.

**19. The feet.** An act does not slow the party unless its definition says
so. An act whose `feet` is below 1.0 puts one modifier on the party's stat
`party_walk_speed` from the press to the release (or to the moment the act
is broken): a percentage worked out by formula 4, with the stack key
`act_feet` and the act's name as its label.

- Heroes and party's rule 15 lets only the strongest modifier of one stack
  key count. Four heroes winding up four slowing acts slow the party as
  much as the slowest one of them, not four times over.
- The modifier is off during the hold and the recovery.
- Party movement and camera's `walk_speed_min` is the floor. No act stops
  the feet.
- **A bow's draw slows the feet.** `loose` and `hamstring` have a `feet` of
  0.75 (rule 31), so from the press of either to its release a modifier of
  -25 is on the party's walking speed (formula 4). With nothing else on the
  stat that is three quarters of its speed: 3.75 m/s forwards or sideways
  and 2.81 backwards, where it walks at 5.0 and 3.75 otherwise. Percentages
  on the stat add (Heroes and party, rule 14 and formula 1), so a party
  with a hero hobbled at rank 1, -20, walks at 2.75 m/s during a draw and
  not at 3.0. No other act of the first party slows it. Decided 2026-12-12 (ruling R92). Walking
  backwards while shooting is this kind of game's oldest dominant trick,
  and Pillar 4's design test picks the act "that can be punished" over "a
  quick safe attack". The price is this: a draw begun while a blow is
  coming leaves the whole party a quarter slower to step out of it, so the
  player looses between blows and not through them. The amount is the
  combat room's to tune. That a shot which costs nothing else has a price
  on the feet is not: such an act's `feet` stays below 1.0 (Tuning Knobs).

#### What breaks an act

**20. Broken acts.** The player cannot stop an act. Four things can break
one:

| Cause | In the wind-up | In the hold |
|-------|----------------|-------------|
| The hero is staggered (Hits, damage and defence, rule 21) | Broken | Broken |
| The hero gains the mark `no_acts` (Conditions, rule 14) | Broken | Broken |
| The hero gains the mark `no_spells`, and the act is a spell | Broken | Not broken: the spell has already gone off |
| The hero goes Down | Broken | Broken |

- **Broken in the wind-up**: there is no release. No mana is spent and
  nothing is struck. The modifier of rule 19 comes off.
- **Broken in the hold**: what the act was doing ends at once.
- Either way the hand goes to Recovering for the act's ordinary recovery
  (formula 2, with no whiff), and "act broken" is announced with its cause.
  A hero who went Down goes to Down instead (rule 22).
- A stagger, or either mark, arriving while the hand is Ready or Recovering
  changes nothing in this system beyond rule 21.

This answers, for heroes, Hits, damage and defence's open question "What
does a stagger cost a hero, and a creature?" It costs the act in hand and
that act's recovery, and nothing when no act is in hand. A hero in a wind-up takes no more harm than any other:
the owner's ruling of 2026-12-12 is that heroes are never open, and nothing
here brings that back by another door.

**21. Barred.** A hero who carries `no_acts` is not ready (rule 3), cannot
be up and cannot be picked.

- The mark does not stop the hand's clock. A recovery goes on running under
  it.
- When Conditions announces that the hero has lost the mark, the hero is
  ready at once if the hand is Ready, and "hero ready" is announced.
  Otherwise the hero becomes ready when the recovery ends.
- `asleep`, `afraid` and `blind` on a hero do nothing in this system by
  themselves (Conditions, rule 14).

**22. Down and raised.**

- When Heroes and party announces "hero down", an act in hand is broken
  (rule 20), the hand goes to Down, and every clock of that hand is dropped.
- When it announces "hero raised", the hand goes to Recovering for
  `rise_time` (3.0 s). `haste` does not change that time.

Getting up is not free. Heroes and party asked "Is getting up free?" and
warned that otherwise "being knocked down has no price". It has this one.

**23. Cover.** While a hero's hand is Holding an act whose effect is
`cover`, this system tells Hits, damage and defence that the hero is
**covering** (its rule 14): a blow that falls on `one` hero falls on the covering
hero.

- Covering begins in the frame of the release and ends in the frame the
  hold ends, for whatever reason.
- Covering changes nothing else. It adds no armour, no footing and no ward,
  and takes nothing off the blow. The covering hero takes the whole of it,
  with their own armour.
- A blow heavy enough to stagger the covering hero lands on that hero and
  then breaks the hold (rule 20). The next blow falls where chance puts it.
- A blow that falls on `all` is not changed by cover.

This answers two more of Hits, damage and defence's questions. Something
does steer who takes a blow: cover, and nothing else. And heroes get no
other guard: no block, no parry and no dodge are added here. The party's
defence is its feet and the Warden's timing.

#### Outside the fight

**24. A use from a menu.** Game flow's rule 14 lets the player use a thing
or change equipment from a screen while the world is stopped, and leaves the
price to this document. The system that owns the thing (22) asks this one to
**charge a use** to the hero who uses it.

- The charge is refused if that hero is Down, carries `no_acts`, or has a
  hand that is Winding up or Holding. The owning system then refuses the
  use and says why.
- It is also refused if the hand is Recovering with more than
  `menu_use_limit` (4.0 s) still to run.
- Otherwise the hand goes to Recovering, or stays there, with
  `menu_use_time` (2.0 s) added to whatever was left (formula 6).

So a draught taken from the pack in the middle of a fight costs that hero
two seconds of hand when the world runs again, three draughts cost six, and
a fourth is refused. The thing itself takes effect at once, as Game flow
requires. Out of a fight the two seconds pass unnoticed.

Which uses and which changes of equipment are charged is for 22 to say.
The owner was told that it would cost the hero's next act; this rule is
that price.

**24a. Draughts in the combat room.** Until 22 Items, equipment and
inventory is written, the combat room tests raising a fallen hero through
a stand-in for the pack, and this rule is that stand-in. It is removed when
22 supplies things that are used. Decided 2026-12-12 at the cross-document
review (ruling R37).

- Each attempt at the room starts with `room_draughts` (2) draughts, which
  belong to the party and not to one hero. An attempt starts when the room
  is loaded, at launch or by Game flow's "Try again" (its rule 11b), and
  the count is set back to `room_draughts` then. Draughts are not saved.
  "Try again" builds the party anew, as the launch does, and calls no
  "restore party": rule 30 makes every hand Ready, and no "hero raised" is
  announced, so no hand starts the attempt Recovering for `rise_time`
  (decided 2026-12-12 after the second cross-document run, ruling R69).
- The combat room's pause screen (Game flow's bare pause screen, its rule
  11's notes) has one row for each hero, in slot order: "Draught for
  <name>". The pause screen is the only way to use a draught, so the world
  is always Stopped when one is used.
- Choosing a row is a use from a menu (rule 24). It is charged to the
  hero who is up at that moment, who gives the draught; the hero the row
  names drinks it. The two may be the same hero.
- If the use is allowed, one draught is taken from the count, and this
  system asks Heroes and party to **change health** of the named hero, with
  the reason `draught`, by `draught_share` (0.4) of that hero's health
  limit, rounded down and at least 1 (formula 7). A Down hero is raised by it (Heroes and party, rule
  9), and rule 22 then puts the raised hero's hand in Recovering for
  `rise_time`. A Standing hero gains the health, up to the limit.
- For a Down hero the event announced is the raise: Heroes and party
  announces "hero raised", with the health change. What is heard is Combat
  presentation's: a raise plays the rise cue and not the heal cue (its
  rule 37).
- The use is refused, nothing is charged, no draught is taken and the
  reason is shown on the pause screen, in this order of checks: nobody is
  up (`nobody_up`); no draught is left (`no_draughts`); the named hero is
  at their health limit (`at_limit`). Rule 24 never refuses the charge
  here: the hero who is up is always ready (rule 4), so is Standing, not
  barred and not Recovering, and none of rule 24's refusals applies.
- Because the charge sends the hand of the hero who is up to Recovering,
  the next ready hero is up at once (rule 5), and a second draught in the
  same pause is charged to that hero. When no other hero is ready, nobody
  is up and a second draught is refused.
- A draught is a change of health, not an act. The list of an act's
  effects stays closed at two (rule 11): an act that mends is still a
  question for 11 Spells and schools.

So in the first room a fallen hero is raised by stopping the world and
spending a draught and another hero's two seconds of hand, and the hero who
rises then waits `rise_time` before acting. That is the price Heroes and
party's Player Fantasy names, paid in tempo and supplies.

**25. Changing a hero's acts.** The system that owns a slot's source asks
this one to **set an act**: a hero, a slot, and a definition's `id` or
nothing.

- It is refused while that hero's hand is Winding up or Holding.
- Otherwise it takes effect at once. The next press uses the new act.
- It costs nothing by itself. A change made from a menu in a fight is
  charged by rule 24, by the system that makes it. 22 must charge a weapon
  swap that way, or a hero may change main act for free between presses.

**26. The world stopped.** Every clock here is the world clock. When the
level in force is Stopped or Staged, every hand holds still in the middle of
whatever it was doing and goes on from there when the world runs.

- No act begins while the world is not Running.
- The remembered press of rule 8 is emptied when the world leaves Running,
  so that no press made before a pause fires after it. Game flow's rule 14:
  "Nothing done there may line up an act to happen when the world runs
  again."
- When Game flow slows the world (its rule 7), the hands slow with it.

#### Housekeeping

**27. This system's stat.** One stat is added to Heroes and party's
catalogue at start-up (its rule 12).

| Stat | What it does | A hero's base | Lowest to highest |
|------|--------------|---------------|-------------------|
| `haste` | The percentage by which a recovery is shortened. Below zero it lengthens | `haste_per_edge` (4) for each point of Quickness edge (formula 1) | `haste_min` (-50) to `haste_max` (50) |

Its bearer is a hero. It is tier 2 and a whole number. Any system may put a
modifier on it under Heroes and party's rules 13 to 16: light or heavy
gear, a blessing, a condition that slows.

**28. What it tells the others.** Every change is announced in the frame it
happens.

| Announcement | Carries |
|--------------|---------|
| Up changed | The hero now up, or nobody; the hero before; the cause, from rule 5 |
| Act began | Hero, slot, the definition's `id`, the length of the wind-up |
| Act released | Hero, `id`, whether it fizzled, whether it was a whiff, and the length of the hold or of the recovery that follows |
| Act broken | Hero, `id`, wind-up or hold, the cause from rule 20 |
| Hand changed | Hero, the state before and after, and the length of the new state if it is timed |
| Hero ready | Hero |
| Press refused | Which button, the hero concerned or nobody, and the reason: `no_act`, `hushed`, `no_mana`, `nobody_ready`, `no_other_ready`, `not_ready` |

- One change announces in a fixed order: act began, act released or act
  broken; then hand changed; then hero ready; then up changed.
- Any system may ask, in any frame: each hero's hand state, the act in
  hand, how far into the present state the hand is and how long that state
  lasts; whether the hero is ready; who is up; what is in each slot;
  whether a press of either button would be refused now, and why; and
  where an aimed burst in wind-up would fall (rule 14).
- Nothing about a hand is hidden.

**29. Time and order.**

- Within a frame this system first moves its clocks forward. Releases that
  fall due happen in slot order, then holds that end, then recoveries that
  end. Then it takes the presses, in the order Input and bindings delivered
  them, each one seeing what the one before left.
- So a hero who becomes ready in a frame can be acted through in that
  frame, and a remembered press is used in that frame.
- A clock keeps what is left over. If a wind-up ends part of the way
  through a frame, the recovery is counted from the moment the wind-up
  ended, not from the end of the frame. An act therefore takes the same
  world time at any frame rate, to within one frame at the release.
- Staggers, marks and "hero down" are acted on when they are announced.
- **The order between systems in one world frame** (decided 2026-12-12):
  first this system, its clocks, releases, holds, recoveries and presses
  as above; then creatures' strikes; then Conditions' stepping, its ticks
  and its ends (`design/gdd/conditions.md`, rule 24); then movement.
  Movement has an order of its own: bodies move, then shots in flight
  step and resolve where their paths meet a receiver, then landings are
  charged (a fall's harm); Heroes and party's count at the end of the
  frame comes after all of it (Hits, damage and defence, rule 27). Every
  hero release of a frame is therefore issued before any creature strike
  of that frame. Creature behaviour's time and order rule
  (`design/gdd/creature-behaviour.md`, rule 3) states the same order.
- So a hero whose wind-up ends in the same frame as a blow that would
  stagger them has released: the strike is issued, no "act broken" is
  announced, and the stagger then finds a Recovering hand and changes
  nothing here (rule 20). A hold that falls due in a frame has ended
  before that frame's blows, so they are not covered.
- The same holds for Down. What puts a hero Down in a frame (a creature's
  strike, a condition's tick) comes after that frame's releases, so a
  hero whose wind-up ends in that frame has released, the strike stands
  as issued (Hits, damage and defence, rule 27), and the hand then goes
  to Down (rule 22). Rule 22's "an act in hand is broken" applies to a
  wind-up that had not yet ended.

**30. What is saved.** Nothing. A hand is not kept across a save. When a
party is built, from a new game, from a save, or in the combat room at
launch or on Game flow's "Try again" (its rule 11b; ruling R69), every
Standing hero's hand is Ready, every Down hero's hand is Down, and the
first ready hero in slot order is up. What fills the slots is rebuilt by the systems
that own the sources.

**31. The first party's acts.** Until weapons, skills and spells exist, the
first party (Heroes and party, rule 22) has these eight acts. They are
stand-in content for the combat room, and every figure is a first value to
be tuned there. The names are placeholders for the writer.

| Hero | Slot | `id` | What it is | `look` | Wind-up | Hold | Recovery | Mana |
|------|------|------|------------|--------|---------|------|----------|------|
| Aldith, Warden | Main | `cut` | A sword cut | `swing_light` | 0.45 | 0 | 1.3 | 0 |
| Aldith, Warden | Second | `stand_over` | The shield, raised over the party | `ward` | 0.25 | 1.5 | 1.0 | 0 |
| Corm, Hewer | Main | `hew` | One great blow | `swing_heavy` | 1.1 | 0 | 1.8 | 0 |
| Corm, Hewer | Second | `sweep` | A wide stroke through everything in front | `swing_wide` | 0.8 | 0 | 1.6 | 0 |
| Wenna, Outrider | Main | `loose` | An arrow | `bow` | 0.5 | 0 | 0.9 | 0 |
| Wenna, Outrider | Second | `hamstring` | A low arrow that hobbles | `bow` | 0.7 | 0 | 1.6 | 0 |
| Tobin, Scrivener | Main | `rap` | A blow with the staff | `staff` | 0.5 | 0 | 1.2 | 0 |
| Tobin, Scrivener | Second | `kindle` | A spell: fire that bursts where it is sent | `cast` | 1.0 | 0 | 1.6 | 8 |

Each row's `name_key` is `act.<id>.name`. The `look` words are Combat
presentation and feedback's rule 9. `is_spell` is yes for `kindle` only.
`stand_over`'s hold was 3.0 s in the first draft; 1.5 s is the first value
so that a cover begun early or late costs a blow (Open Questions), and 3.0 s
is the figure to test upward from in the combat room.

Their strikes. Every strike is of the kind `bodily`, harms the side
`hostile`, and rolls quality unless the table says otherwise.

| `id` | Shape and its numbers | Harm | Uses might | Lean | Most receivers | Jolt | Push | Whiff | Else |
|------|-----------------------|------|------------|------|----------------|------|------|-------|------|
| `cut` | Reach: range 1.8 m, half-angle 40° | 8 to 12 | Yes | 0 | 1 | 30 | 0 | 1.25 | |
| `hew` | Reach: range 2.0 m, half-angle 35° | 24 to 34 | Yes | 0 | 1 | 70 | 3 | 1.25 | |
| `sweep` | Reach: range 2.2 m, half-angle 80° | 10 to 16 | Yes | -10 | 4 | 45 | 1 | 1.25 | |
| `loose` | Shot: speed 40 m/s, radius 0.1 m, range 40 m, no drop | 7 to 11 | No | 10 | 1 | 10 | 0 | 1.0 | |
| `hamstring` | Shot: as `loose` | 4 to 6 | No | 0 | 1 | 0 | 0 | 1.0 | Carries Hobbled at rank 1 |
| `rap` | Reach: range 1.6 m, half-angle 40° | 4 to 6 | Yes | 0 | 1 | 20 | 0 | 1.25 | |
| `kindle` | Burst, aimed: radius 2.5 m, range 16 m | 18 to 26 | No | 0 | 6 | 40 | 0 | 1.0 | A spell. Ignores armour. Does not roll quality |

- `stand_over` has the effect `cover` and no strike.
- `loose` and `hamstring` have a `feet` of 0.75: the draw of a bow slows the
  party by a quarter (rule 19; ruling R92). Every other act's `feet` is 1.0.
- A strike field the table leaves out takes Hits, damage and defence's
  default (its rules 5 and 7): ignores armour no, ignores wards no, falls
  on `one`, and a reach's height band 0 to 2.2 m. The "Else" column lists
  only the exceptions.
- `kindle` is `bodily` harm that ignores armour because no other kind of
  harm exists until Spells and schools adds its own (Hits, damage and
  defence, rule 18). When it does, this row changes.
- The callings' intent lines in Heroes and party are met: the Warden has
  "shield and steady arms", the Hewer "the heaviest single blows and the
  longest wind-ups", the Outrider is "ready again soonest". The table under
  formula 5 shows what each act is worth for the time it takes.

**Lenses.** What each role added before the rules were written:

- `game-designer`: the player's choice at every moment is one of three:
  press now, wait for the opening, or move. Rules 12, 13 and 17 make
  waiting worth it; rules 7 and 8 keep the press honest; rule 19 leaves the
  feet alone (but for a bow's draw, since ruling R92). The second act had to be something for every calling, or
  half the party would have one button (rule 6 and rule 31). What the
  player cannot do matters as much: cancel, charge, queue, or pick a hero
  who is not ready (rules 9 and 10).
- `systems-designer`: five hand states and a closed table of what breaks
  what (rule 20); `haste` read once (rule 16); one stack key for the feet
  (rule 19); a fixed order in the frame (rule 29); who is up changes for
  five listed causes (rule 5), so no hidden rule can change it.
- `ux-designer`: who is up never changes unless the player acted or that
  hero stopped being ready (rule 5). Every refusal has a reason word
  (rule 7). Everything is one press (rule 10), so a controller is never
  asked for a chord and the plate can show one glyph for each act. The
  short memory of rule 8 is the difference between "the game ate my press"
  and "I was early".
- `gameplay-programmer`: every time is world-clock time with the remainder
  carried, so nothing depends on frame rate (rule 29). Definitions are rows
  read at start-up (rule 11). The only calls outward are "spend mana", one
  strike, one request to lay a condition, one modifier and the word that a
  hero is covering. The engine reference in `docs/engine-reference/godot/` has no page
  on scripting or timing, so nothing here leans on a particular engine
  call. NOT SOURCEABLE: whether input is delivered before or after the
  physics step in the pinned engine, which decides how rule 29's order is
  built (Open Questions).

No two lenses disagreed in a way that needed the owner. One tension is
recorded: the `game-designer` lens wants a whiff to cost more than a hit,
the `ux-designer` lens warns that a slower recovery after a miss is
invisible unless it is shown. Rule 17 keeps the cost, and Visual/Audio
Requirements gives the whiff its own look and sound.

### States and Transitions

**1. A hero's hand.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Ready | A recovery ends; or the party is built with the hero Standing | An act begins (to Winding up); a use from a menu is charged (to Recovering); "hero down" (to Down) | Nothing is counted. The hero is ready unless barred (rule 21) |
| Winding up | Rule 7 begins an act | The wind-up's time has passed: the release happens, then Holding if the act has a hold, else Recovering. Or the act is broken (to Recovering). Or "hero down" (to Down) | Counts the wind-up on the world clock. The modifier of rule 19 is on. Nothing is spent yet |
| Holding | The release of an act that has a hold | The hold's time has passed, or the act is broken (to Recovering); "hero down" (to Down) | Counts the hold. What the act does is on: today, the hero is covering |
| Recovering | The release of an act with no hold; the end of a hold; a broken act; "hero raised"; a use from a menu | Its time has passed (to Ready); "hero down" (to Down) | Counts down. A use from a menu may add to it (rule 24). Nothing shortens it once it has begun |
| Down | "Hero down" from Heroes and party | "Hero raised" (to Recovering for `rise_time`) | Nothing is counted. The hero cannot act, be up, be picked or be charged a use |

A hand never goes from Winding up back to Ready, and never from Recovering
to Winding up: an act is always paid for with a recovery before the next
one begins. No state is left by the player's wish alone.

**2. A hero and the mark `no_acts`.** This is not a state of the hand. It
lies over it.

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Free | The start; Conditions announces the mark lost | Conditions announces the mark gained | The hero is ready whenever the hand is Ready and the hero is Standing |
| Barred | Conditions announces the mark gained | Conditions announces the mark lost | The hero is not ready. An act in the wind-up or the hold is broken on entry (rule 20). The hand's clock goes on running |

**3. Who is up.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| A hero is up | Any cause of rule 5 that names a ready hero | That hero begins an act or stops being ready; a step; a pick | `attack` and `quick_spell` act through this hero |
| Nobody is up | The hero who was up began an act or stopped being ready, and no other hero is ready; or no party is Live | A hero becomes ready | `attack` and `quick_spell` are remembered (rule 8). Steps are refused |

**4. The remembered press.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Empty | The start; the press was taken, refused or dropped | `attack` or `quick_spell` is pressed while nobody is up | Nothing |
| Kept | `attack` or `quick_spell` is pressed while nobody is up | A hero becomes up (the press is taken through rule 7); `press_memory` runs out (refused); a later press replaces it (the earlier is refused); the world leaves Running (dropped, with no refusal) | Counts `press_memory` on the world clock. Holds one press: which button |

### Interactions with Other Systems

This system depends on six others and is used by many. "Rule" is the rule
above that the join rests on. Every dependency in the table is listed
against this one in the systems index, except 32 Hero menus (see
Dependencies).

| System | Sends in | Takes out | Rule |
|--------|----------|-----------|------|
| 1 Input and bindings | `attack`, `quick_spell`, `hero_previous`, `hero_next`, `hero_pick_1` to `hero_pick_4`: pressed, with times on the interface clock (not used here: rule 8), in the order they happened | Nothing | 7, 8, 9, 10, 29 |
| 2 Party movement and camera | The party body's place and facing; the view line and the view's own point | A modifier on `party_walk_speed`, through Heroes and party, only for an act whose `feet` is below 1.0 | 14, 19 |
| 6 Game flow | The world clock; whether the world is Running; in the combat room, the choice of a draught row on its bare pause screen | In the combat room, the draught rows for its bare pause screen, with the draughts left and the reason a row is refused (ruling R76) | 2, 12, 24, 24a, 26 |
| 7 Heroes and party | Standing or Down; "hero down", "hero raised"; each hero's slot and name; final Quickness, as edge; "party ready" | "Spend mana"; one stat, `haste`, added to its catalogue; the modifier of rule 19 | 3, 13, 16, 19, 22, 27, 30 |
| 9 Hits, damage and defence | The answer to each strike: the list of hits, or that it touched nothing; "staggered" for a hero | One strike at each release; which hero is covering, as it begins and ends | 13, 14, 17, 18, 20, 23 |
| 10 Conditions | Whether a hero carries `no_acts` or `no_spells`; "mark gained", "mark lost" | A request to lay the condition a hit carries, with the hit's entry and the strike's shape | 3, 7, 18, 20, 21 |
| 11 Spells and schools | Act definitions for spells; which spell is a hero's second act | The running of those acts; the refusal `hushed` | 6, 11, 25 |
| 12 Creature behaviour | Nothing | Announcements, if a creature is to answer what a hero is doing. It may reuse the shape of an act definition for its own creatures; that is its choice | 28 |
| 13 Creature roster and threat reading | Nothing | Every first act's harm range, jolt and wind-up, read from rule 31 to set creatures against them | 31 |
| 17 Villain encounters | Nothing | Announcements | 28 |
| 18 Skills and masters | Act definitions for skills; which skill is a hero's second act | The running of those acts | 6, 11, 25 |
| 22 Items, equipment and inventory | Act definitions for weapons and things that are used; which weapon gives a hero's main act; a charge for each use from a menu | Whether the charge was accepted | 6, 11, 24, 25 |
| 29 Interface foundation | Nothing | Text keys in a new group, `act.`: names of the stand-in acts, the names of the two slots and of the hand states, and the reasons for a refusal | 11, 28 |
| 30 HUD | A pick by slot, when a plate is clicked | Every hand's state and how far along it is; who is up; what is in each slot; whether a press would be refused; announcements | 9, 28 |
| 31 Combat presentation and feedback | Its list of `look` words (its rule 9) | Announcements, from which it makes the sounds and the traces of an act; where an aimed burst would fall | 6, 14, 28 |
| 32 Hero menus | Nothing | What is in each slot, with every figure of its definition | 28 |
| 36 Sound playback and mix | Nothing | Nothing directly. This system plays nothing. The cues in Visual/Audio Requirements become definitions in the lists of 30 and 31 | 28 |
| 41 Onboarding | Nothing | Announcements, to teach who is up and the two buttons | 28 |

Three joins need saying plainly.

- **Who issues a hero's strike.** This system, and only at the release. No
  other system issues a strike in a hero's name, and this system issues
  none at any other moment.
- **Who lays a condition on a hit.** This system asks; Conditions decides
  (rule 18). That is the systems index's answer to the circle between 8, 9
  and 10.
- **Who shows and who sounds.** Not this system. It announces, and 30 and
  31 answer. Input and bindings sets a target of 50 ms from a press of
  `attack` or `quick_spell` to the first thing seen or heard. This system's
  share of that is nothing: "act began" is announced in the frame the press
  is delivered (rule 7).

## Formulas

`systems-designer` lens applied by the authoring agent: every formula was
worked at its lowest, its highest and at zero, and the findings are under
each. Seven formulas (the seventh added 2026-12-12 for rule 24a), one
yardstick and the loops.

### 1. The base of a hero's haste

The haste_base formula is defined as:

`haste_base = haste_per_edge × quickness_edge`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| haste_per_edge | int | 2–6 | data file | Percentage points of haste for each point of edge. First value 4 |
| quickness_edge | int | -3–22 | calculated | The edge of the hero's final Quickness: Heroes and party's formula 2, `floor((Quickness − 10) / 4)` |

**Output Range:** -12 to 88 at the first value of 4; across the knob's range
of 2 to 6, -18 to 132. Both are before the stat's limits; the stat `haste` is
then held between `haste_min` (-50) and `haste_max` (50) by Heroes and
party, after modifiers. A natural Quickness of 50, the most a hero can
train to, gives 40.
**Example:** Wenna, Quickness 17: edge 1, haste **4**. Aldith, Quickness 9:
edge -1, haste **-4**. Corm (10) and Tobin (12): edge 0, haste **0**.

Why so small a step: the Outrider is "ready again soonest" mostly because
her acts have short recoveries (rule 31). Quickness is the slow growth on
top, four points in the hundred for every four points trained. At 4 the
whole range a hero can train across is 40%, which changes a tempo without
turning a slow weapon into a fast one.

*Boundary found:* at Quickness 1 to 9 the edge is negative and the recovery
grows. That is meant: a clumsy hero is slower. It can never reach the
wind-up (rule 12).

### 2. The recovery after an act

The recovery_time formula is defined as:

`recovery_time = clamp(recovery × (1 − haste / 100) × whiff, recovery_floor, recovery_cap)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| recovery | float | 0.3–6.0 s | data file | The act definition's `recovery` |
| haste | int | -50–50 | calculated | The hero's final `haste`, read when the recovery begins (rule 16) |
| whiff | float | 1.0–1.5 | data file / calculated | The definition's `whiff_scale` if the act was a whiff (rule 17); otherwise 1.0. Always 1.0 for a broken or a fizzled act |
| recovery_floor | float | 0.2–0.5 s | data file | The shortest recovery. First value 0.3 |
| recovery_cap | float | 6.0–12.0 s | data file | The longest recovery one act can cost. First value 8.0 |

**Output Range:** 0.3 to 8.0 s. Without the cap the extreme inputs
(recovery 6.0, haste -50, whiff 1.5) would give 6.0 × 1.5 × 1.5 = 13.5 s; the cap is the same
eight seconds that Conditions allows a condition to bar a hero
(`hero_bar_time_max`), so no single thing takes a hand for longer than
that.
**Example:** Aldith's `cut`, landed: 1.3 × 1.04 × 1.0 = **1.352 s**.
Whiffed: 1.3 × 1.04 × 1.25 = **1.69 s**. Wenna's `loose`: 0.9 × 0.96 =
**0.864 s**. Corm's `hew`, whiffed: 1.8 × 1.0 × 1.25 = **2.25 s**.

*Boundaries found:* a recovery of 0.4 at haste 50 would be 0.2 and is held
at 0.3, so the floor makes haste worth less on the very quickest acts; that
is accepted, since nothing in rule 31 is near it. Haste of exactly 0 and a
whiff of exactly 1.0 leave the definition's figure unchanged.

### 3. The next hero in slot order

The slot_after formula is defined as:

`slot_after(s, k) = ((s − 1 + k) mod party_size) + 1`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| s | int | 1–4 | calculated | The slot counted from: the hero who is up, or who was up last |
| k | int | 1–3 | calculated | How many slots onward. The search tries k = 1, then 2, then 3, and takes the first whose hero is ready. Stepping back uses `party_size − k` in place of k |
| party_size | int | 4 | constant | Heroes and party's `party_size`. Its rule 1: the party is always exactly four |

**Output Range:** 1 to 4. If none of the three is ready the answer is
nobody.
**Example:** from slot 4, onward: 1, 2, 3. From slot 2, onward: 3, 4, 1.
From slot 2, back: 1, 4, 3. Aldith (1) acts while Corm (2) is recovering and
Wenna (3) and Tobin (4) are ready: Wenna is up.

### 4. What a slowing act does to the feet

The feet_percent formula is defined as:

`feet_percent = round((feet − 1) × 100)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| feet | float | 0.3–1.0 | data file | The act definition's `feet` |

**Output Range:** -70 to 0, a whole percentage. It becomes one percentage
modifier on `party_walk_speed` with the stack key `act_feet` (rule 19). At
0 no modifier is added at all, and that includes a `feet` just below 1.0
whose result rounds to 0.
**Example:** `feet` 0.75 gives **-25**: the party walks at 3.75 m/s through
that wind-up, from a base of 5.0. `feet` 0.3 gives -70, which would be 1.5
m/s, exactly Party movement and camera's `walk_speed_min`; with a Hobbled
hero as well the floor holds the party at 1.5.

### 5. How long an act takes

The act_cycle formula is defined as:

`act_cycle = wind_up + hold + recovery_time`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| wind_up | float | 0.15–3.0 s | data file | The definition's `wind_up` |
| hold | float | 0–10.0 s | data file | The definition's `hold` |
| recovery_time | float | 0.3–8.0 s | calculated | Formula 2 |

**Output Range:** 0.45 to 21 s. In the first room, 1.36 to 2.9 s.
**Example:** Corm's `hew`, landed: 1.1 + 0 + 1.8 = **2.9 s** from the press
to ready again.

It is the time a hand is away. Nothing in the rules reads it; it is here
because every act must be judged by it.

### 6. A use from a menu

The recovery_after_use formula is defined as:

`recovery_after_use = recovery_left + menu_use_time`, allowed only while `recovery_left ≤ menu_use_limit`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| recovery_left | float | 0–15.0 s | calculated | What the hand still has to recover; 0 for a Ready hand |
| menu_use_time | float | 0–5.0 s | data file | What one use adds. First value 2.0 |
| menu_use_limit | float | 0–10.0 s | data file | Above this much left, a use is refused. First value 4.0 |

**Output Range:** `menu_use_time` to `menu_use_limit + menu_use_time`: 2.0
to 6.0 s with the first values. This is the one way a recovery can be
longer than formula 2's result. With the first values it stays under
`recovery_cap`; with both knobs at their highest it could reach 15 s.
**Example:** a Ready hero drinks three draughts in one pause: 0 + 2 = 2.0,
then 4.0, then 6.0 s. A fourth is refused, since 6.0 is above 4.0. A hero
with 1.2 s of recovery left who drinks once has **3.2 s**.

*Boundary found:* with `menu_use_time` 0 a use is free and can never be
refused by the limit. That is a legal setting and it removes the price; it
is named in Tuning Knobs.

### 7. A draught in the combat room

Added 2026-12-12 at the cross-document review (ruling R37), for rule 24a.

The draught_heal formula is defined as:

`draught_heal = max(1, floor(draught_share × health_limit))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| draught_share | float | 0.1–1.0 | data file | The share of the named hero's health limit one draught gives. First value 0.4 |
| health_limit | int | 1 and up | Heroes and party | The named hero's final health limit when the draught is used |

**Output Range:** 1 to `health_limit`. The amount is what is asked of
"change health"; Heroes and party applies no more than takes the hero to
the limit.
**Example:** with the first party and 0.4: Aldith (108) 43, Corm (92) 36,
Wenna (63) 25, Tobin (36) 14. A Down Tobin given a draught stands with
**14** health.

*Boundaries found:* at `draught_share` 1.0 a draught fills the hero, and a
Down hero rises whole. At 0.1 Tobin gains 3. A limit lowered to 1 still
gives 1, so a draught always raises a Down hero.

### Yardstick: what each first act is worth

Not a formula, and nothing reads it. It is how the eight acts of rule 31
were weighed against each other. "Harm" is the middle of the strike's range
with the hero's `might` added where the strike uses it, on a solid blow
before armour and wards (Hits, damage and defence, formula 5). The rate is
that harm divided by formula 5's time.

| Act | Hero's haste, might | Recovery, landed | Whole act | Harm range, middle | Harm for each second of hand | If it whiffs |
|-----|---------------------|------------------|-----------|--------------------|------------------------------|--------------|
| `cut` | -4, +2 | 1.35 s | 1.80 s | 10 to 14, 12 | 6.7 | 2.14 s for nothing |
| `hew` | 0, +4 | 1.80 s | 2.90 s | 28 to 38, 33 | 11.4 | 3.35 s for nothing |
| `sweep` | 0, +4 | 1.60 s | 2.40 s | 14 to 20, 17, on each of up to four | 7.1 on each | 2.80 s for nothing |
| `loose` | 4, none | 0.86 s | 1.36 s | 7 to 11, 9 | 6.6 | 1.36 s and the arrow |
| `hamstring` | 4, none | 1.54 s | 2.24 s | 4 to 6, 5, and Hobbled | 2.2 | 2.24 s |
| `rap` | 0, -2 | 1.20 s | 1.70 s | 2 to 4, 3 | 1.8 | 2.00 s for nothing |
| `kindle` | 0, none | 1.60 s | 2.60 s | 18 to 26, 22, on each of up to six, past armour | 8.5 on each | 2.60 s and 8 mana |
| `stand_over` | -4, none | 1.04 s | 2.79 s | None | None | Covers for 1.5 s of every 2.79: 54% of the time if used without pause |

How to read it:

- **The Hewer pays for the most.** `hew` gives nearly twice the harm of
  `cut` for each second, and its wind-up is more than twice as long. Used
  on a whim it is the worst act in the party; landed, the best.
- **The Outrider is the tempo, and the feet pay for it.** `loose` is worth
  what `cut` is and comes round a quarter sooner, from any distance. Each
  draw slows the party by a quarter for its 0.5 s (rule 19): loosed without
  pause, that is 37% of the time, 0.5 s of every 1.36.
- **The Scrivener is the store.** `kindle` matches `hew` against one
  creature and beats everything against three, for 8 of Tobin's 66 mana:
  eight castings between rests. `rap` is what he has when it is gone.
- **The Warden trades harm for the others' health.** Every `stand_over` is
  about one and a half cuts not made. With cover up only about half the
  time, a cover pressed early or late misses the blow, so the press must
  answer the tell.
- These figures say nothing about whether a fight is too easy or too hard.
  That needs creatures' health and harm from 13, and the combat room.

### Loops

- **A whiff slows the next try.** A missed swing lengthens the recovery,
  which means fewer swings. It damps itself and is wanted.
- **A broken act lengthens the fight, which brings more blows, which
  breaks more acts.** Hits, damage and defence names the same loop from its
  side and damps it with `stagger_rest`. Here it is damped by the fact that
  only an act in hand can be broken: a party that stops pressing and moves
  cannot be broken at all.
- **Fewer hands, more pressure on each.** When a hero goes Down the party
  has three hands. This runs away on purpose, as in Hits, damage and
  defence: it is the moment to leave.
- Nothing in this system grows from being used. No act makes the next one
  stronger, faster or cheaper.

## Edge Cases

`systems-designer` lens applied by the authoring agent to the rules and
formulas above as written in this file.

**Presses**

- **If `attack` and `quick_spell` arrive in the same frame**: both are taken
  in the order Input and bindings gives them. The first begins an act for
  the hero who is up; the next ready hero is then up, and the second press
  begins that hero's act. If no second hero is ready, the second press is
  remembered (rule 8).
- **If the same button arrives twice in one frame**: each press is taken in
  turn, through whoever is up at that moment. Two heroes begin acts.
- **If a button is held down across many frames**: one act begins, on the
  press. Holding does nothing more (rule 10).
- **If the hero who is up has exactly the mana the act costs**: the act
  begins. The check is "less than".
- **If the hero's mana falls below the cost during the wind-up** (a
  condition that drains mana, for example): the act fizzles at the release
  (rule 13). No mana is taken, nothing is struck, the recovery runs in full
  with no whiff, and "act released" says it fizzled.
- **If an act's cost is 0**: "spend mana" is not asked and the act cannot
  fizzle.
- **If the hero who is up carries `no_spells` and presses the second act,
  which is a spell**: refused, `hushed`. The same hero's main act still
  begins if it is not a spell.
- **If a press is remembered and a hero becomes ready in a later frame,
  within `press_memory`**: the remembered press is taken first in that
  frame, before that frame's own presses.
- **If the remembered press is `quick_spell` and the hero who becomes up
  has no second act**: it is refused, `no_act`, and that hero stays up.
- **If `press_memory` is set to 0**: nothing is remembered. A press with
  nobody up is refused at once, `nobody_ready`.
- **If `hero_next` is pressed with exactly two heroes ready**: the other
  one becomes up. `hero_previous` does the same.
- **If a pick names a hero who is Down, barred or in an act**: refused,
  `not_ready`, naming that hero. Who is up does not change. This is Input
  and bindings' AC-39.
- **If a press arrives when no party is Live or the world is not Running**:
  nothing happens and nothing is announced (rule 7, check 1).

**Acts**

- **If two heroes' wind-ups end in the same frame**: the releases happen in
  slot order, and Hits, damage and defence resolves the two strikes in that
  order (its rule 27). If the first takes down the only creature in reach,
  the second still touches it and takes nothing from it, and is not a
  whiff (rule 17; ruling R72, which replaces the earlier reading that it
  was one).
- **If a wind-up would end while the world is stopped**: it does not. The
  clock holds, and the release comes in the first Running frame in which
  the wind-up's time has been reached. No strike is ever issued to a
  stopped world.
- **If a frame is so slow that Game flow's step limit cuts the world's
  time**: every hand loses the same time. A wind-up is never skipped over.
- **If a reach lands only on a receiver that is immune to it**: it is not a
  whiff (rule 17). The recovery is the ordinary one.
- **If a reach lands only on a receiver that died or went Down earlier in
  the same frame**: it is not a whiff either; the receiver is touched and
  takes nothing (rule 17; ruling R72). The recovery is the ordinary one.
- **If Hits, damage and defence refuses a strike** (a fault in the data, or
  a shot beyond its `max_shots`): the refusal is reported. The act counts
  as released: its mana stays spent and its recovery runs in full, with no
  whiff.
- **If a hero goes Down while their shot is in the air**: the shot flies on
  (Hits, damage and defence, rule 8). When its answer comes, the condition
  it carries is asked for as usual (rule 18).
- **If a shot never answers**, because the party left the area while it
  flew: nothing more happens here.
- **If an aimed burst's view line meets nothing within the act's range**:
  its centre is the point on the line at that range, in the air if need
  be. It may touch nothing.
- **If an aimed burst's view line meets a wall half a metre away**: the
  centre is on the wall. The party's own bursts do not harm the party
  unless a definition's data says so (Hits, damage and defence, rule 3).
- **If `haste` changes while a recovery is running**: that recovery is not
  changed. The next one uses the new value (rule 16).
- **If modifiers would take `haste` below -50 or above 50**: Heroes and
  party holds the stat at its limit.

**Breaking, barring, Down**

- **If a blow staggers a hero whose hand is Ready or Recovering**: nothing
  happens in this system. The blow's harm was its whole cost.
- **If a hero is staggered, or goes Down, in the frame their wind-up
  ends**: the release stands (rule 29). Hero releases come before
  creatures' strikes in every frame, so the strike is issued, nothing is
  broken, and the stagger then finds a Recovering hand.
- **If a hero gains `no_acts` while Recovering**: the recovery goes on. The
  hero is ready again when both the recovery and the mark are over,
  whichever lasts longer.
- **If a hero who is barred is raised, or a hero is barred while Down**:
  Conditions ends a passing condition when its bearer goes Down (its rule
  18), so a raised hero is Free. The hand is Recovering for `rise_time`.
- **If a hero is raised and goes Down again before `rise_time` has run**:
  the clock is dropped. The next raising starts `rise_time` afresh.
- **If all four heroes are unready at once**: nobody is up. Presses are
  remembered and then refused. The first hero to become ready is up.
- **If all four heroes are Down**: Heroes and party announces "party down"
  and Game flow takes over (in the combat room, its rule 11b). Nothing
  here needs to act.
- **If a hero with a slowing act in wind-up goes Down, or the act is
  broken**: the modifier of rule 19 comes off in that frame.

**Cover**

- **If the covering hero is the only hero Standing**: cover changes
  nothing. That hero would have taken the blow anyway.
- **If two heroes are covering at once** (possible only when two heroes
  have such an act): Hits, damage and defence's rule 14 makes each as
  likely as the other.
- **If a blow lands on the covering hero and staggers them**: the hero took
  that blow. The hold is then broken (rule 20) and the next blow is not
  covered.
- **If a hold ends in the same frame as a blow**: the hold ends first
  (rule 29's order), so that blow is not covered and falls where chance
  puts it.
- **If a blow falls on `all`**: cover does not change it. Every Standing
  hero takes it.

**Outside the fight**

- **If a use from a menu is charged to the hero who is up**: that hero's
  hand goes to Recovering, so the next ready hero is up, at once, even
  though the world is stopped. Who is up is not timed. The plates show it.
- **If a use is charged to a hero with exactly `menu_use_limit` left**: it
  is accepted. The check is "more than".
- **If "set an act" names a definition that does not exist**: refused and
  reported. The slot keeps what it had.
- **If a slot is set to nothing**: the next press of that button for that
  hero is refused, `no_act`.
- **If the game is saved in the middle of an act and loaded**: the act is
  gone, its mana was never spent, and every Standing hero is Ready (rule
  30). A cover that was being held is not held after loading.

**Draughts in the combat room (rule 24a)**

- **If the hero who is up is the hero the row names**: that hero is
  charged and drinks. The hand goes to Recovering for `menu_use_time`, the
  health is changed, and the next ready hero is up.
- **If nobody is up** (every Standing hero is in an act, recovering or
  barred): every row is refused, `nobody_up`. Nothing is charged and no
  draught is taken. The player resumes and tries again when a hero is
  ready.
- **If the named hero is Standing and hurt**: the draught adds formula 7's
  amount, no more than takes the hero to the limit. The hero is not
  raised, so `rise_time` does not apply and the hand is not touched,
  unless the named hero is also the hero who is up and so is charged.
- **If the named hero is Down**: the draught raises them with formula 7's
  amount. Their hand goes to Recovering for `rise_time` (rule 22), so a
  raised hero is never up straight away. Conditions' rule 18 already ended
  their passing conditions when they went Down.
- **If the last draught is used**: the count is 0. Every row stays on the
  pause screen and is refused, `no_draughts`, until the room is loaded
  again.
- **If the named hero is at their health limit**: refused, `at_limit`, and
  no draught is taken.
- **If one hero stands, is up, and gives a draught to a Down hero**: both
  hands are then Recovering (2.0 s and `rise_time`), nobody is up, and a
  second draught in the same pause is refused, `nobody_up`.
- **If the whole party is Down**: Defeat is on top, the pause screen cannot
  open over it (Game flow, rules 11 and 11b), and no draught can be used.
- **If `room_draughts` is set to 0**: every row is refused, `no_draughts`.
  The room then tests a fight with no raising at all.

**Ways to play against the design**

- **Pressing both buttons as fast as possible**: four heroes act at once
  at whatever is in front, and then nobody can act for a second or more.
  No rule forbids it and none rewards it. A press with nobody ready gains
  nothing (rule 8).
- **Covering without pause**: Aldith can hold `stand_over` for 54% of the
  time (the yardstick). It costs every cut she would have made, it does
  nothing against a blow that falls on `all`, and a heavy blow breaks it.
  Whether that is still too safe against a pack of light biters is a
  question for the combat room (Open Questions). The knobs are the act's
  hold and recovery.
- **Walking backwards while shooting**: a bow's draw slows the party by a
  quarter (rule 19; ruling R92). Backing away during a draw is 2.81 m/s,
  slower than a `plodder` walks (3.0 m/s); between draws it is 3.75. A
  party that does nothing but back away and loose averages 3.41 m/s, so it
  still gains 0.41 m/s on a `plodder`, where it gained 0.75. The trick is
  dearer, not gone, and whether it is still too strong is for the combat
  room (Open Questions). `kindle` does not slow the feet; its price is
  mana. Hits, damage and defence carries the wider concern, walking
  backwards out of every blow, as its own. The knob here is the act's
  `feet`.
- **Stopping the world to drink**: bounded by rule 24. Three uses, six
  seconds of hand.
- **Saving and loading to get the hands back**: loading takes longer than
  any recovery. Whether the game may be saved in a fight at all is Save and
  load's to decide.
- **Starting a long wind-up before the enemy is in reach**, so that it
  lands as they arrive: this is the skill the system exists to reward.

## Dependencies

The systems index lists the seven systems this one depends on (row 8: 1,
2, 6, 7, 9, 10, and 29 softly) and nine that depend on it (rows 11, 12, 13,
17, 18, 22, 30, 31 and 41; 12, 13, 17 and 41 softly; the index was
corrected to match this table on 2026-12-12). Game flow also depends on this one softly,
in the combat room only (ruling R76). Rows marked *proposed* are
not in the index and are for the next mapping pass to take or refuse.

| System | Direction | Nature |
|--------|-----------|--------|
| 1 Input and bindings | This depends on it | Hard. The eight button actions, delivered in order with their times (`design/gdd/input-and-bindings.md`, rules 4, 5, 16 and 17). Without them no act can begin. |
| 2 Party movement and camera | This depends on it | Hard. The view line and the party body's place and facing aim every strike; `party_walk_speed` is the stat a slowing act touches (`design/gdd/party-movement-and-camera.md`, rules 5, 21 and 22). |
| 7 Heroes and party | This depends on it | Hard. Standing and Down, slots, "spend mana", Quickness as edge, the stat catalogue and the building step (`design/gdd/heroes-and-party.md`, rules 4, 6, 8, 9, 12 to 16, 19, 20 and 22). In the combat room, "change health" for a draught, which raises a Down hero (rule 24a). |
| 9 Hits, damage and defence | This depends on it | Hard. Takes every strike, answers with the list of hits, announces a stagger, honours cover (`design/gdd/hits-damage-and-defence.md`, rules 5 to 9, 14, 21, 26 and 27). |
| 10 Conditions | This depends on it | Hard. The marks `no_acts` and `no_spells`; the call to lay what a hit carries (`design/gdd/conditions.md`, rules 5, 6, 14, 15 and 18). |
| 6 Game flow | Each depends on the other | This depends on it, hard: every clock here is the world clock, and a use from a menu is its rule 14 (`design/gdd/game-flow.md`, rules 4, 5, 7 and 14). In the combat room its "Try again" starts a new attempt, with the party built anew (its rules 11 and 11b; ruling R69). The index lists it. It depends on this, soft, in the combat room only: its bare pause screen shows the draught rows of rule 24a (its rule 11's notes and Dependencies). Decided 2026-12-12 after the second cross-document run (ruling R76); the index's row 6 names it under that ruling. |
| 29 Interface foundation | This depends on it | Soft. Names and reasons come from text keys in a new group, `act.` (`design/gdd/interface-foundation.md`, rule 32). The index lists it. |
| 36 Sound playback and mix | Neither depends on the other | This system plays nothing. Its cues are requirements that 30 and 31 turn into definitions and ask for (`design/gdd/sound-playback-and-mix.md`, rules 5, 10, 20 and 21). |
| 11 Spells and schools | It depends on this | Hard. A spell is cast as an act: it supplies the definition and this system runs it. |
| 17 Villain encounters | It depends on this | Soft. A villain may answer what the heroes are doing. |
| 18 Skills and masters | It depends on this | Hard. A skill that is used in a fight is an act. |
| 22 Items, equipment and inventory | It depends on this | Hard. A weapon supplies the main act; a thing used from a menu is charged by rule 24. |
| 30 HUD | It depends on this | Hard. Shows each hand's state, who is up and what a press would do. |
| 31 Combat presentation and feedback | It depends on this | Hard. Draws what an act leaves in the world (the arc, the arrow, the ring of a burst) and asks for the sounds. It draws no hero and no weapon (its rule 5). |
| 41 Onboarding | It depends on this | Soft. Teaches who is up and the two buttons. |
| 12 Creature behaviour | It depends on this | Soft. Its document (2026-12-12) hears "Act released" as a noise and reads nothing else of what a hero is doing; a creature's act has its own shape there. Its yardstick sets the first party's wind-ups against each creature's opening. Its time and order rule must match rule 29's order between systems in a frame. |
| 13 Creature roster and threat reading | It depends on this | Soft. Reads every first act's harm range, jolt and wind-up to set creatures' health and footing against them (`design/gdd/creature-roster-and-threat-reading.md`, its table of what each first act does to each kind). |
| 32 Hero menus | It depends on this | Soft. Shows what is in each hero's two slots. *Proposed.* |
| 26 World state and object identity, 27 Save and load | Neither depends on the other | This system saves nothing (rule 30). Covered by the index's rule that every system's document says what it saves. |

Matching lines were added on 2026-12-12 to the written documents this one
depends on or is named in (Input and bindings, Party movement and camera,
Game flow, Heroes and party, Hits, damage and defence, Conditions and
Interface foundation), each of which named this system as "not yet written"
or left it a question.

## Tuning Knobs

Every value is in a data file. None is fixed in code. "Design" values shape
how the game plays; "Limit" values only guard against mistakes.
`systems-designer` lens applied: the knobs are the `data file` variables of
the formulas, with the pairs that work together named in both rows.

**The system's own values**

| Knob | Starting value | Safe range | Too high | Too low |
|------|----------------|------------|----------|---------|
| `press_memory` (Design) | 0.15 s | 0–0.30 | Acts can be lined up in advance; holding back for the moment stops being the skill | Presses a few frames early are lost, which reads as the game not listening. At 0 nothing is remembered |
| `haste_per_edge` (Design) | 4 | 2–6 | A trained Outrider's recoveries halve; slow weapons stop feeling slow. At 6 a natural Quickness of 50 passes `haste_max` | Quickness stops mattering to tempo. Works together with `haste_max` |
| `haste_max` (Design) | 50 | 30–60 | Recoveries can shrink to the floor on many acts | Gear and blessings that add haste stop paying early. Works together with `haste_per_edge` and `recovery_floor` |
| `haste_min` (Design) | -50 | -75–-25 | A slowing condition barely shows | A slowed hero is nearly out of the fight |
| `recovery_floor` (Design) | 0.3 s | 0.2–0.5 | Haste is wasted on quick acts | A hand can act several times a second, and timing gives way to pressing. Works together with `haste_max` |
| `recovery_cap` (Design) | 8.0 s | 6.0–12.0 | One whiff with a slow weapon can take a hand out for most of a fight | Heavy acts cannot be made to cost what they should. Kept equal to Conditions' `hero_bar_time_max` on purpose. Never below `recovery_max`: the start-up check refuses the pair |
| `rise_time` (Design) | 3.0 s | 1.0–6.0 | A raised hero is a spectator; raising in a fight is not worth it | Being knocked down costs nothing (Heroes and party's concern) |
| `menu_use_time` (Design) | 2.0 s | 0–5.0 | The pack is useless in a fight | At 0 a use is free and stopping the world to drink is the best move in every fight. Works together with `menu_use_limit` |
| `menu_use_limit` (Design) | 4.0 s | 0–10.0 | Many uses in one pause | At 0 only a Ready hero may use anything. Works together with `menu_use_time` |
| `room_draughts` (Design; combat room only, rule 24a) | 2 | 0–6 | At 6 a party can raise every fallen hero more than once a fight; going Down stops costing anything but `rise_time` | At 0 nothing raises a hero in the room, and raising is not tested. Works together with `draught_share` |
| `draught_share` (Design; combat room only, rule 24a, formula 7) | 0.4 | 0.1–1.0 | At 1.0 a draught fills the hero, and a raised hero comes back whole | At 0.1 a raised hero stands with a few points (Tobin 3) and goes Down to the next blow. Works together with `room_draughts` |
| `wind_up_min` (Limit) | 0.15 s | 0.10–0.25 | Quick acts cannot be defined | An act with no readable wind-up: nothing to time, and no pose to hold |
| `wind_up_max` (Limit) | 3.0 s | 2.0–5.0 | A hand is committed for longer than any tell lasts | Heavy acts cannot be defined |
| `act_hold_max` (Limit) | 10.0 s | 5.0–20.0 | A cover could last a whole fight | Long covers cannot be defined |
| `recovery_max` (Limit) | 6.0 s | 4.0–8.0 | One act alone reaches `recovery_cap` | Heavy acts cannot be defined. Never above `recovery_cap`: the start-up check refuses the pair |
| `feet_scale_min` (Limit) | 0.3 | 0.3–0.6 | Slowing acts hardly slow | Below 0.3 a single act would press on `walk_speed_min`, which is Party movement and camera's floor and not this system's to test |
| `max_act_definitions` (Limit) | 512 | 128–2048 | A mistake that makes rows without end is caught later | Real content is refused |

**An act definition's figures.** Each row of rule 31 is data. These are the
ranges to stay inside when tuning one, and what each figure is for.

| Figure | First room | Safe range | What it shapes |
|--------|------------|------------|----------------|
| `wind_up` | 0.25 to 1.1 s | 0.2–1.5 s for heroes' ordinary acts | How far ahead the player must decide. It must be tuned against creatures' tells (12 and 13): a wind-up longer than every opening can never be landed on purpose |
| `recovery` | 0.9 to 1.8 s | 0.6–3.0 s | The hero's tempo, and how long the party is without that hand |
| `hold` (cover) | 1.5 s (3.0 s to test upward from) | 1.5–5.0 s | How exact the timing of a cover must be. Works together with the act's `recovery`: the two set what share of the time a cover can be up |
| `whiff_scale` | 1.25 for a reach | 1.0–1.5 | How much worse a miss is than a hit. At 1.0 a whiff costs only the act |
| `feet` | 0.75 for `loose` and `hamstring`; 1.0 for the other six | 0.5–1.0 | What an act's wind-up costs the party's step. A shot that costs nothing else keeps it below 1.0 (ruling R92): at 1.0, backing away and shooting is free. At 0.5, circling a pack while shooting stops working |
| `mana_cost` | 8 for `kindle` | 3–20 against a pool of 66 | How many castings there are between rests |
| Harm, jolt, push, reach, shot and burst numbers | Rule 31 | Hits, damage and defence's limits and its yardsticks | What the act is worth. Judge it by the yardstick in Formulas |

**Knobs owned elsewhere that shape this system.** They are pointed to, not
repeated.

| Knob | Owner | Effect here |
|------|-------|-------------|
| `attr_step`, `attr_baseline` | Heroes and party | How much Quickness makes one point of edge, and so of `haste` |
| `hero_footing`, `stagger_rest` | Hits, damage and defence | How easily a hero's act is broken, and how soon it can be broken again |
| `hero_bar_time_max`, `bar_rest` | Conditions | How long a hand can be barred, and how soon again |
| `walk_speed_base`, `walk_speed_min` | Party movement and camera | What a slowing act slows, and the floor |
| `max_world_step`, `resume_delay` | Game flow | How the world clock moves on a slow frame and after a pause |
| `max_shots` | Hits, damage and defence | How many arrows and bolts may be in the air |

## Visual/Audio Requirements

Required: this is a `Gameplay` system and the player reads its events to
play. The `art-director` lens was applied from the art bible's Sections 3, 4,
5 and 7 (`design/art/art-bible.md`). What follows is what must be shown and
heard, not how the HUD lays it out. This system draws nothing and plays
nothing itself: 30 HUD and 31 Combat presentation and feedback do, from the
announcements of rule 28.

The concept asked: "How is one hero's committed act shown with no visible
hands: portraits, overlays, sound?" This document's answer is all three at
once, plus the blow's own trace in the world. An act must be readable with
no arms or weapons drawn in the view. Whether 31 also draws a weapon is its
choice; nothing here may depend on it. (Decided 2026-12-12 by 31's rule 5:
it draws none, and no hands, body or shadow either. The owner has not seen
that decision.)

**Principles that apply**

- *State is carried by shape* (Section 3, Interface shape grammar): "ready
  is solid, winding up fills along one axis, spent is hollow, harmed is
  notched." The five hand states and the barred state each have a shape,
  and no two differ by tone alone (Section 4, Colourblind safety).
- *The wind-up is the pose the animation holds on* (Section 5, Pose and
  expression). "Nothing may blur, smear or ease away the start of a
  wind-up." The first frame of an act is the most important frame this
  system has.
- *Portraits swap painted states* (Section 5): the acting state is one of
  the minimum set of four. It is swapped in on "act began" and out when the
  hand leaves Winding up and Holding.
- *The interface snaps and steps; it does not ease* (Section 7, Motion): a
  hand's shape changes in one frame. The art bible allows one exception,
  and it is this system's: "The one continuous motion is the wind-up fill,
  which must track the real timing of the act exactly." The fill is full
  on the frame of the release, neither sooner nor later.
- *A clear centre* (Section 7, where the two views disagree): the plates
  hold every state. Whether a small echo of the four hands is needed near
  the middle of the picture is left to the combat room, as the art bible
  says.

**Events**

| Event | Seen | Heard | Priority |
|-------|------|-------|----------|
| Act began | The plate's action-state shape starts to fill, along one axis, over exactly the wind-up. The portrait swaps to acting. If the hero is drawn at all, the wind-up pose is reached at once and held | A wind-up sound for the act's `look`, placed at the hero's slot, whose length is the wind-up. The player should be able to time the release by ear | Highest. Within 50 ms of the press |
| An aimed burst is winding up | A ring on the ground, or in the air, where the burst would fall now, following the view until the release | Nothing more | High |
| Act released, and it lands | The shape goes hollow in one frame. The blow's trace in the world: an arc in front of the party for a reach, the thing that flies for a shot, the ring filled for a burst. The hit itself is shown by Hits, damage and defence's requirements | A release sound for the `look`, at the hero's slot | High |
| Act released, and it whiffs | The same trace, with nothing struck. The hollow shape stays longer, because the recovery is longer | A release sound that plainly cuts air: its own sound, not the hit's sound without the hit | High. The player must learn the price |
| Act released, and it fizzles | The shape goes hollow. The message line says why ("Tobin has not the mana") | A short dull cue | Medium |
| A hold begins (cover) | The shape shows held: the HUD's Held look, the lozenge solid with its collar standing round it (HUD, rule 19). A shield sign stands over the row of plates for as long as the hold lasts (the HUD, rule 25, 2026-12-12: over the covering hero's plate, which says who takes the blow) | A shield raised, at the hero's slot | High |
| A covered blow is taken | The covering hero's plate takes the hit as any plate does; the shield sign steps once | A blow on a shield, in place of a blow on a body | High. It is the proof that the cover worked |
| A hold ends | The shield sign is gone in one frame; the shape goes hollow | A short lowering sound | Medium |
| Act broken | The fill stops where it was and the shape goes notched for the whole recovery | A break cue that cannot be mistaken for a release | Highest. It is the price being paid |
| The hand is Recovering | Hollow. Whether it shows how long is left, in at most four steps, is the HUD's to decide | Nothing | Low |
| Hero ready | The shape is solid in one frame | A ready cue, at the hero's slot, different for each of the four so that the player knows whose it is without looking | High |
| Up changed | The sign for "up" is on the new hero's plate in one frame, with the two buttons' glyphs beside it. With nobody up, no plate carries it | A soft tick at the new hero's slot on every change of who is up: a step, a pick, or the automatic change after an act (the HUD's rule 38; ruling R61, following R38). With the HUD's `up_cue_auto` Off, nothing for the automatic change. The cue is the HUD's; this document only states that it is wanted | High to see, medium to hear |
| Press refused | The plate concerned jolts once and the reason line says why | Interface foundation's refusal cue. For `nobody_ready`, a softer one | Medium |
| A hero is barred, Down or raised | Conditions' and Heroes and party's own requirements. A raised hero's shape is hollow for `rise_time` | Theirs | |

**What must be made**

| Asset | Count | Notes |
|-------|-------|-------|
| Action-state shapes | 6 looks of one shape: ready, winding up, held, spent, broken, barred | Part of the hero plate. The barred look is Conditions' requirement and is counted there |
| The "up" sign and two glyph places | 1 | The glyphs are Interface foundation's button pictures |
| Shield sign over the plates | 1 | |
| Portrait state "acting" | 1 for each hero | Already in the art bible's minimum set |
| Traces in the world | 3 arcs (light, heavy, wide), 1 arrow, 1 ring, 1 burst of fire | Period technique: a few sprites, no trails that smear |
| Wind-up and release sounds | 2 for each `look`. The first room has 6 looks: light swing, heavy swing, wide swing, bow, staff, casting; and the shield | Cut to each act's wind-up length. Effects group, placed by slot (Sound playback and mix, rules 3 and 10) |
| Whiff sounds | 2: light and heavy | |
| Ready cues | 4, one for each slot | Importance Tell: a hero's state has changed (Sound playback and mix, rule 5). Each has the plate's shape as its visible equal (its rule 21) |
| Break cue, fizzle cue, shield cues | 1, 1 and 3 | The break cue is also a Tell |
| Step tick, soft refusal | 1 and 1 | Interface group |

Which event makes which sound, and every definition above, belongs to 31
(Sound playback and mix: "System 31 owns which event makes which sound, at
which importance").
None of these cues repeats on a timer, so its rule 20 is kept.

> **Asset Spec flag.** These rows are requirements, not specifications. Run
> `/asset-spec system:hero-actions` after the art bible is approved to turn
> them into per-asset specs.

## Game Feel

Required: a `Gameplay` system, and the one the player's hands are on for
the whole of every fight.

### Feel Reference

The hands should feel like the committed blows of the action role-playing
games in which an attack, once begun, cannot be taken back: the press is a
decision, the wind-up is the wait for it to come true, and the player's
eyes are on the enemy the whole time. What is not wanted is the feel of the
1998 party games this one looks back to, where an attack is instant and the
only question is whether the meter has refilled. The party here is theirs;
the blow is not.

The concept's phrase is the measure: "quick feet, heavy hands". The feet
answer at once and never stop. A hand answers at once and then cannot be
recalled.

### Input Responsiveness

| Action | Target | Notes |
|--------|--------|-------|
| `attack` or `quick_spell` pressed, to the act beginning | The same frame | This system adds nothing (rule 7) |
| The act beginning, to the first thing seen or heard | Within 50 ms, 3 frames at 60 | Input and bindings' target, shared with 30 and 31. The plate's shape, the portrait and the wind-up sound all start here |
| A step or a pick, to the sign for "up" moving | The same frame, shown within 2 frames | |
| A press that is refused, to the refusal being shown | The same frame, shown within 2 frames | A refusal that arrives late reads as lag |
| A press a little early, to the act beginning | The frame a hero becomes ready, if within `press_memory` | Rule 8 |
| The wind-up ending, to the strike | The same frame | Rule 13. The trace and the release sound within 2 frames |
| Moving and looking while any act runs | Unchanged, but for a bow's draw: the party's walking speed is a quarter lower from the press of `loose` or `hamstring` to its release | Rule 19. The modifier goes on in the frame of the press and comes off in the frame of the release. Party movement and camera's formulas carry the walk to the new speed, and its step bob and footfalls follow the walk (its formula 7), so the slower step is seen and heard with nothing new drawn. Looking is never touched |

### Animation Feel Targets

| Moment | Target | Why |
|--------|--------|-----|
| The start of a wind-up | The wind-up pose, the acting portrait and the start of the fill appear within 2 frames, with no ease in | "Nothing may blur, smear or ease away the start of a wind-up" |
| The wind-up | The pose is held. The only thing that moves is the fill and the sound | The player is counting. Nothing should distract from the count |
| The release | 1 to 2 frames for the release shape; the trace lasts no more than 150 ms | The blow is a moment (Hits, damage and defence, rule 6) |
| A whiff | The same release, then a longer stillness | The price is felt as time |
| A broken act | The pose snaps to a hurt shape in 1 frame; the fill freezes and notches | It must look like something was taken away, not like a release |
| Coming ready | 1 frame to solid | The ready cue carries it; the eye need not |
| The sign for "up" moving | 1 frame, no slide | "Focus moves instantly" (art bible, Section 7, Motion) |

### Impact Moments

| Moment | What sells it |
|--------|---------------|
| A heavy blow lands in an opening | The long wind-up sound resolving on the hit, the telling blow's mark from Hits, damage and defence, and, if 31 asks for it, a moment of slowed world (Game flow, rule 7). The hands slow with the world, and so do the wind-up sounds, which follow the world clock in a slowed moment so that each still ends on its release (31's rules 11 and 48), so nothing is unfair |
| The shield takes the blow | The sound of a blow on a shield where the player expected a cry. The covered hero's plate does not move at all |
| A spell is broken | The casting sound cut off mid-rise by the break cue. No mana lost: the plate's magic bar does not move, and the player should notice that it did not |
| The fourth hand comes ready | Four different ready cues over a few seconds are the party's breathing. A player who knows them can fight with their eyes on the room |
| All four hands spent | Quiet. No cue, no warning. The feet are all there is |

### Weight and Responsiveness Profile

- **Weight**: heavy. Every act is a body's whole weight, even the quick
  ones. Nothing here is a tap.
- **Player control**: complete over when an act begins and which hero
  makes it; none once it has begun; complete over where the feet go
  throughout. A bow's draw takes a quarter of their speed and nothing else
  (rule 19).
- **Snap**: every change of state is one frame. The only thing that takes
  time is time itself: the wind-up, the hold, the recovery.
- **Failure texture**: when an act fails, the player can say which of four
  things happened: too early, too far, broken, or no mana. Each has its own
  look and sound. If a tester says "it just didn't work", this system has
  failed.

### Feel Acceptance Criteria

These are playtest questions for the combat room, not automated tests. The
first three are the concept's go or no-go test for Pillar 4.

- After 15 minutes, a tester lands Corm's `hew` on the slow enemy (the
  `plodder` of Creature roster and threat reading, working name Mossback) during
  its opening in at least half of their tries, with their eyes on the enemy
  and not on the plates. Where they looked is judged by an observer or from
  a recording.
- After 15 minutes, a tester asked "who is up?" with the plates covered
  answers correctly in at least 4 of 5 tries, from the cues alone.
- Testers on a controller and on mouse and keyboard do about as well as
  each other on both of the above: within 15 percentage points of each
  other on the first, and within one try in five on the second.
- No tester describes waiting for a hand as "waiting for a cooldown".
- No tester reports a press that "did nothing" without being able to say
  why.
- A tester who has had a wind-up broken three times can say what broke it
  and what they would do differently.
- A tester who is asked what Aldith's second act is for can say so after
  using it twice.

## UI Requirements

This system draws nothing. It supplies what these screens show.

| Screen | Owner | What this system supplies | What the screen must do |
|--------|-------|---------------------------|-------------------------|
| The hero plates | 30 HUD | Each hand's state, how far into it and how long it lasts; who is up; what is in each slot; whether a press of either button would be refused now, and why | Show the action-state shape for every hero at all times. Show the sign for "up" and the glyphs for `attack` and `quick_spell` on the plate of the hero who is up, and on no other. Show a glyph as unavailable, in Interface foundation's Unavailable look with the barred mark, when its press would be refused (no second act, no mana, hushed) |
| The reason line | 30 HUD | "Press refused", with its reason | Say why in one line, in the words of the `act.` keys. Interface foundation's rule 8: a piece that cannot be used says why |
| The message line | 30 HUD and 31 | "Act released" when it fizzled; "act broken" with its cause | Name the hero and the cause ("Corm's hew is broken: staggered") |
| The middle of the picture | 30 HUD | Whether an act aimed along the view line is in its wind-up; where an aimed burst would fall | Show where a shot will go for at least as long as such an act is winding up. Whether an aim mark is shown at all other times is the HUD's decision under the art bible's "clear centre" |
| The pointer on a plate | 30 HUD | A pick by slot | With the pointer free, a click on a ready hero's plate picks that hero; on an unready one it is refused like any pick. This answers Input and bindings' open question |
| The hero sheet | 32 Hero menus | Each slot's definition with every figure | Show an act in plain words and real figures: how long the wind-up and the recovery are in seconds, what it costs, the harm range with the hero's `might` already added, what it carries. Nothing about an act is hidden |
| The bindings screen | Input and bindings, with 29 | Nothing | The names shown for `attack` and `quick_spell` are Input and bindings' `action.` keys |
| The combat room's pause screen | 6 Game flow's bare pause screen (its rule 11's notes) | The draught rows of rule 24a, the draughts left, and whether each row would be refused now, and why | Show one row for each hero, "Draught for <name>", and the number of draughts left. Show a row that would be refused in Interface foundation's Unavailable look with its reason, like any piece that cannot be used. Removed with the stand-in when 22 is written |

**Text.** This system adds one group of keys, `act.`, to Interface
foundation's rule 32:

- `act.slot.main.name` and `act.slot.second.name`: the player's words for
  the two slots. This document proposes "Strike" and "Art" (Open
  Questions); `quick_spell` stays the button's internal name.
- `act.<id>.name` for each of the eight stand-in acts of rule 31. An act
  supplied by a weapon, a skill or a spell is named by its owner's key.
- `act.hand.<state>.name` for the five hand states.
- `act.refused.<reason>` for the six reasons of rule 28, each a whole
  sentence with `{hero}` in it, never glued together from parts.
- `act.broken.<cause>` and `act.fizzled`, the same way.
- `act.draught.row`, with `{hero}` in it, and `act.draught.refused.<reason>`
  for the three reasons of rule 24a (combat room only).

**Controls.** Every command is one press. Nothing is held and nothing is
a chord (rule 10). The controller's defaults have no pick buttons (Input
and bindings, rule 5), so on a controller any hero is at most two steps
away. A player who wants a pick on the controller can bind one.

**Reading without colour and without sound.** Every state differs by shape.
Every cue in Visual/Audio Requirements has something seen beside it, and
everything seen that matters has a cue: a player who cannot hear can read
the plates, and a player who cannot spare a glance can hear the party.

> **📌 UX Flag — Hero actions**: This system has UI requirements. In
> Pre-Production, run `/ux-design` for the HUD (the hero plates, the reason
> line, the aim mark) **before** writing epics. Stories that touch that UI
> should cite `design/ux/hud.md`, not this document directly.

## Cross-References

| This Document References | Target GDD | Specific Element Referenced | Nature |
|--------------------------|-----------|----------------------------|--------|
| The eight button actions this system reads, and their default bindings | `design/gdd/input-and-bindings.md` | Rules 4 and 5 | Data dependency |
| A hero who is not ready cannot be picked; nothing is held | `design/gdd/input-and-bindings.md` | Rule 13; Edge Cases, "Hero commands"; AC-39 | Rule dependency |
| Presses arrive in order, with their times, with no delay added | `design/gdd/input-and-bindings.md` | Rule 16 | Data dependency |
| 50 ms from a press to the first thing seen or heard | `design/gdd/input-and-bindings.md` | Its table of timing targets | Rule dependency |
| The world clock, and what Stopped and Staged mean | `design/gdd/game-flow.md` | Rules 4 and 5 | Rule dependency |
| The world may be slowed, and the hands slow with it | `design/gdd/game-flow.md` | Rule 7 | Rule dependency |
| Nothing is queued while the world is stopped; a use from a menu has a price set here | `design/gdd/game-flow.md` | Rule 14 | Ownership handoff |
| A fight is not a mode | `design/gdd/game-flow.md` | Rule 13 | Rule dependency |
| The combat room's bare pause screen carries the draught rows; "Try again" starts a new attempt at the room, with the party built anew (ruling R69) | `design/gdd/game-flow.md` | Rule 11's notes; rule 11b | Ownership handoff |
| A draught changes health, raising a Down hero; the amount applied is held to the limit | `design/gdd/heroes-and-party.md` | Rules 8 and 9; formula 6 | Rule dependency |
| The walking speed is a stat with a floor; an act slows the feet only by a modifier | `design/gdd/party-movement-and-camera.md` | Rule 5; `walk_speed_base`, `walk_speed_min` | Data dependency |
| The view line, and what any system may read each frame | `design/gdd/party-movement-and-camera.md` | Rules 21 and 22 | Data dependency |
| Quickness changes how soon a hero is ready and never the wind-up | `design/gdd/heroes-and-party.md` | Rule 4 | Rule dependency |
| Edge | `design/gdd/heroes-and-party.md` | Rule 6; formula 2, `edge`; `attr_step`, `attr_baseline` | Data dependency |
| "Spend mana" | `design/gdd/heroes-and-party.md` | Rule 8 | Data dependency |
| Standing and Down; "hero down", "hero raised" | `design/gdd/heroes-and-party.md` | Rules 9 and 19 | State trigger |
| The stat catalogue, modifiers and stack keys | `design/gdd/heroes-and-party.md` | Rules 12 to 16 | Rule dependency |
| The building step; the first party and its slots | `design/gdd/heroes-and-party.md` | Rules 20 and 22 | Data dependency |
| The callings' intent lines | `design/gdd/heroes-and-party.md` | Rule 3 | Rule dependency |
| A strike's fields and the four shapes | `design/gdd/hits-damage-and-defence.md` | Rules 5 to 10 | Data dependency |
| Who in the party takes a blow, and the cover hook | `design/gdd/hits-damage-and-defence.md` | Rule 14 | Ownership handoff |
| Heroes are never open | `design/gdd/hits-damage-and-defence.md` | Rule 16 | Rule dependency |
| Kinds of harm; `bodily` is the only one today | `design/gdd/hits-damage-and-defence.md` | Rule 18 | Data dependency |
| Jolt, footing and the stagger; its rest | `design/gdd/hits-damage-and-defence.md` | Rule 21; `hero_footing`, `stagger_rest` | State trigger |
| `might`, and the starting kit's armour and footing | `design/gdd/hits-damage-and-defence.md` | Rule 24; `might_per_edge` | Data dependency |
| The answer to a strike; "whiff"; the order of strikes in a frame | `design/gdd/hits-damage-and-defence.md` | Rules 26 and 27; `max_shots` | State trigger |
| The yardsticks a first act's harm is read against | `design/gdd/hits-damage-and-defence.md` | Formulas, "Yardsticks for the systems that set harm" | Data dependency |
| The call to lay a condition, with the hit and the strike's shape | `design/gdd/conditions.md` | Rules 5 and 6 | Rule dependency |
| The marks `no_acts` and `no_spells`; what the other three do on a hero | `design/gdd/conditions.md` | Rule 14 | State trigger |
| How long a hero may be barred; steadied | `design/gdd/conditions.md` | Rule 15; `hero_bar_time_max`, `bar_rest` | Rule dependency |
| A hero who goes Down loses passing conditions | `design/gdd/conditions.md` | Rule 18 | Rule dependency |
| Hobbled, which `hamstring` carries | `design/gdd/conditions.md` | Rule 26 | Data dependency |
| Text keys and their groups; values inside words | `design/gdd/interface-foundation.md` | Rules 32 and 33 | Data dependency |
| The Unavailable look, the barred mark, and saying why | `design/gdd/interface-foundation.md` | Rules 7 and 8 | Rule dependency |
| Groups, importance, placement by slot, no warning loops, nothing by sound alone | `design/gdd/sound-playback-and-mix.md` | Rules 3, 5, 10, 20 and 21 | Rule dependency |
| Pillar 4 and its design test; the anti-pillar on turns; the combat room and its go or no-go | `design/gdd/game-concept.md` | Game Pillars, Pillar 4; Anti-Pillars; MVP Definition | Rule dependency |
| "Actions as data" and "Held buttons"; who lays a condition on a hit | `design/gdd/systems-index.md` | Contracts each design document must state; Circular Dependencies | Ownership handoff |
| The action-state shape, the hero plate, poses, portraits, motion | `design/art/art-bible.md` | Sections 3, 5 and 7 | Rule dependency |
| Which weapon gives which act; what a use from a menu is | 22 Items, equipment and inventory (not yet written) | Its weapons and its things that are used | Ownership handoff |
| Spells as acts; kinds of harm beyond `bodily`; acts that mend or cure | 11 Spells and schools (not yet written) | Its spells | Ownership handoff |
| Skills as acts | 18 Skills and masters (not yet written) | Its skills | Ownership handoff |
| Creatures' tells, which wind-ups must be tuned against; the order between systems in a frame | `design/gdd/creature-behaviour.md` | Its yardstick of each opening against the first party's wind-ups; its time and order rule | Rule dependency |
| What each first act does to each kind of creature | `design/gdd/creature-roster-and-threat-reading.md` | Its table of the first party's acts against each kind | Data dependency |
| The plates, the action shape and its Held look, the shield sign, the reason line, the aim mark | `design/gdd/hud.md` | Rules 19 to 21 and 25 | Ownership handoff |
| Traces and every sound of an act; the list of `look` words | `design/gdd/combat-presentation-and-feedback.md` | Its rule 9 (the looks); rules 11 to 22 (the wind-up sound built to the act's length, the slot, the arc, the arrow, the ring, the whiff, the fizzle, the break, the ready cue); rule 46 (the sounds) | Ownership handoff |

## Acceptance Criteria

Each criterion names the kind of proof it needs. **Logic** is an automated
test of the rules with made-up heroes and no world. **Integration** is an
automated test in the engine with the other system named. **Visual** and
**UI** need a picture kept in `production/qa/evidence/`.

Unless a criterion says otherwise: every knob is at its starting value; the
party is the first party of Heroes and party's rule 22 at full health and
mana, with the eight acts of rule 31 in its slots and no modifier on
`haste`; every hero is Ready and Aldith is up; the world is Running; the
test steps the world clock in steps of one sixtieth of a second, delivers
presses itself and supplies every roll that Hits, damage and defence makes;
a **stand-in creature** has 100 health, every stat 0 except a `footing` of
200, no immunity and the side `hostile`; times are checked to within one
step of the world clock. A **test act** is a row of data made for the test
and described in the criterion. "The press" is at time 0. "A hero uses an
act" means that the test picks that hero and presses the act's button.

`qa-lead` lens applied by the authoring agent against the rules, formulas
and edge cases as written in this file. What it found is listed after the
criteria.

**The four hands**

- [ ] **AC-01** (rules 1 and 2, Logic) **GIVEN** the party, **WHEN**
  `attack` is pressed in each of four frames running, **THEN** all four
  hands are Winding up at once, and the releases come 0.45, 1.1, 0.5 and
  0.5 s after their own presses, each on its own clock.
- [ ] **AC-02** (rule 3, Logic) **GIVEN** heroes who are, one at a time:
  at 0 mana; carrying `no_spells`; with both slots empty; Down; Winding up;
  Recovering; carrying `no_acts` with a Ready hand, **WHEN** each is asked
  whether they are ready, **THEN** the first three are and the last four
  are not.
- [ ] **AC-03** (rules 4 and 5, Logic) **GIVEN** a party that has just been
  built, **WHEN** who is up is read, **THEN** it is Aldith, and "up
  changed" was announced once with the cause that the party was built.
  **GIVEN** the same build with Aldith Down, **THEN** it is Corm.
- [ ] **AC-04** (rules 4 and 5 and formula 3, Logic) **GIVEN** Aldith up, Corm
  Recovering, Wenna and Tobin ready, **WHEN** `attack` is pressed, **THEN**
  Wenna is up. **GIVEN** Tobin up and the other three ready, **WHEN**
  `attack` is pressed, **THEN** Aldith is up.
- [ ] **AC-05** (rule 5, Logic) **GIVEN** Wenna up and Aldith Recovering,
  **WHEN** Aldith's recovery ends, **THEN** "hero ready" is announced for
  Aldith, Wenna is still up, and no "up changed" is announced.
- [ ] **AC-06** (rule 5, Logic) **GIVEN** nobody up, with Corm and Tobin
  due to become ready in the same frame (test acts with equal times),
  **WHEN** that frame comes, **THEN** Corm is up if Aldith was up last, and
  Tobin is up if Wenna was up last.
- [ ] **AC-07** (rules 5, 21 and 22, Integration, with Heroes and party and
  Conditions) **GIVEN** Aldith up and Corm ready, **WHEN** Aldith's health
  is set to 0, **THEN** Corm is up in that frame. **GIVEN** the same,
  **WHEN** Dazed is laid on Aldith by a solid reach blow of harm 1 to 2 and
  jolt 0 from a stand-in creature, **THEN** Corm is up in that frame and a pick of Aldith
  is refused with `not_ready`.

**Presses**

- [ ] **AC-08** (rules 6 and 7, Logic) **GIVEN** Aldith up, **WHEN**
  `attack` is pressed, **THEN** in that frame "act began" is announced with
  Aldith, the main slot, `cut` and 0.45 s. **GIVEN** Tobin up, **WHEN**
  `quick_spell` is pressed, **THEN** it is announced with Tobin, the second
  slot, `kindle` and 1.0 s.
- [ ] **AC-09** (rule 7, Logic) **GIVEN** Tobin up, **WHEN** `quick_spell`
  is pressed with his second slot empty; then with `kindle` in it while he
  carries `no_spells`; then with `kindle`, no `no_spells` and 7 mana,
  **THEN** the three presses are
  refused with `no_act`, `hushed` and `no_mana`, and after each Tobin is
  still up, his hand is Ready and his mana is unchanged. **WHEN** it is
  pressed with exactly 8 mana and no `no_spells`, **THEN** the act begins.
- [ ] **AC-10** (rule 7, Logic) **GIVEN** Aldith up with her second slot
  empty, **WHEN** `quick_spell` is pressed, **THEN** it is refused with
  `no_act` and `cut` does not begin.
- [ ] **AC-11** (rule 8, Logic) **GIVEN** nobody up and a hero due to be
  ready 0.10 s from now, **WHEN** `attack` is pressed, **THEN** that hero's
  main act begins in the frame the hero becomes ready. **GIVEN** the hero
  is due in 0.20 s, **THEN** "press refused" with `nobody_ready` is
  announced 0.15 s after the press, and no act begins when the hero becomes
  ready.
- [ ] **AC-12** (rule 8, Logic) **GIVEN** nobody up and a hero due to be
  ready in 0.12 s, **WHEN** `attack` is pressed and `quick_spell` 0.05 s
  after it, **THEN** the first press is refused with `nobody_ready` at the
  moment of the second, and the hero's second act is the one that begins.
- [ ] **AC-13** (rules 8 and 26, Integration, with Game flow) **GIVEN** a
  remembered press 0.05 s old, **WHEN** the world is Stopped, a hero's hand
  is made Ready by the test and the world runs again, **THEN** no act
  begins and no refusal is announced.
- [ ] **AC-14** (rule 9, Logic) **GIVEN** Aldith up, Corm Winding up, Wenna
  and Tobin ready, **WHEN** `hero_next` is pressed three times, **THEN**
  Wenna, Tobin and Aldith are up in turn. **WHEN** `hero_previous` is then
  pressed, **THEN** Tobin is up. **GIVEN** only Aldith ready, **WHEN**
  either is pressed, **THEN** it is refused with `no_other_ready`.
- [ ] **AC-15** (rule 9, Logic) **GIVEN** Aldith up, Wenna ready and Corm
  Recovering, **WHEN** `hero_pick_3` is pressed, **THEN** Wenna is up.
  **WHEN** `hero_pick_3` is pressed again, **THEN** nothing is announced.
  **WHEN** `hero_pick_2` is pressed, **THEN** it is refused with
  `not_ready` naming Corm, and Wenna is still up.
- [ ] **AC-16** (rule 10, Integration, with Input and bindings) **GIVEN**
  all four ready, **WHEN** the button bound to `attack` is held down for 3
  s, **THEN** exactly one "act began" is announced. **GIVEN** Corm 0.5 s
  into `hew`, **WHEN** each of the eight button actions is pressed in turn,
  **THEN** Corm's hand is still Winding up and his release comes 1.1 s
  after his own press.
- [ ] **AC-17** (rules 7 and 29, Logic) **GIVEN** all four ready and Aldith
  up, **WHEN** `attack` and `quick_spell` arrive in one frame in that
  order, **THEN** Aldith begins `cut`, Corm begins `sweep` and Wenna is up,
  all in that frame.

**An act**

- [ ] **AC-18** (rule 11, Logic) **GIVEN** data holding one good row and
  these bad rows: a wind-up of 0.10 s; the effect `cover` with a hold of 0;
  a strike with a hold of 1.0; a `whiff_scale` of 2.5; a `feet` of 0.2; an
  effect named `mend`; a strike whose low harm is above its high harm; and
  two rows that share an `id`, **WHEN** the game starts, **THEN** each bad
  row and the second of the pair is refused and reported by `id`, the good
  row and the first of the pair exist, and a slot that names a refused row
  is empty.
- [ ] **AC-19** (rule 12, Logic) **GIVEN** Aldith with `haste` at -50, at 0
  and at 50 by modifiers, and a test hero of Quickness 99, **WHEN** each
  uses `cut`, **THEN** every release comes 0.45 s after its press.
- [ ] **AC-20** (rule 13, Integration, with Hits, damage and defence)
  **GIVEN** Aldith up, **WHEN** `attack` is pressed, **THEN** no strike is
  issued before 0.45 s, and at 0.45 s exactly one is: striker Aldith, side
  `party`, a reach of range 1.8 m and half-angle 40°, harm 8 to 12, kind
  `bodily`, uses might, jolt 30, reason "blow", and a label that holds her
  name and the act's.
- [ ] **AC-21** (rule 13, Integration, with Heroes and party) **GIVEN**
  Tobin up with 66 mana, **WHEN** `quick_spell` is pressed, **THEN** his
  mana is 66 until the release and 58 after it, and "mana changed" is
  announced once.
- [ ] **AC-22** (rule 13, Logic) **GIVEN** Tobin 0.5 s into `kindle`,
  **WHEN** his mana is set to 5, **THEN** at the release no strike is
  issued, his mana is still 5, "act released" says it fizzled, and he is
  ready 1.6 s after the release.
- [ ] **AC-23** (rule 14, Integration, with Party movement and camera and
  Hits, damage and defence) **GIVEN** Wenna up and the view facing north,
  **WHEN** `attack` is pressed and the view is turned to face east before
  0.5 s has passed, **THEN** the shot starts at the view's own point and
  flies east.
- [ ] **AC-24** (rule 14, Integration, with Party movement and camera)
  **GIVEN** Tobin winding up `kindle`, **WHEN** the view line meets the
  ground 10 m away, **THEN** the burst's centre is that point. **WHEN** it
  meets nothing, or a wall 30 m away, **THEN** the centre is the point 16 m
  along the line. In each case the place this system reports during the
  wind-up, in the frame before the release, is the centre the strike uses
  when the view line does not turn in the frame of the release.
- [ ] **AC-25** (rules 15 and 23, Integration, with Hits, damage and
  defence) **GIVEN** Aldith up, **WHEN** `quick_spell` is pressed, **THEN**
  she is covering from 0.25 s to 1.75 s and not before or after. **WHEN**,
  in that time, four blows that fall on `one`, each of jolt 0, touch the
  party with the
  rolls for "which hero" supplied to choose each of the four heroes in
  turn, **THEN** all four land on Aldith. **THEN** she is ready 1.04 s
  after the hold ends.
- [ ] **AC-26** (rule 16 and formula 2, Logic) **GIVEN** a stand-in
  creature in reach, **WHEN** Aldith lands `cut`, **THEN** she is ready
  1.352 s after the release. **WHEN** Wenna looses, **THEN** she is ready
  0.864 s after it. **GIVEN** a test act with a recovery of 0.4 and a hero
  with `haste` 50, **THEN** the recovery is 0.3 s. **GIVEN** a test act
  with a recovery of 6.0 and a `whiff_scale` of 1.5, a hero with `haste`
  -50 and nothing in reach, **THEN** the recovery is 8.0 s (13.5 s held to
  the cap).
- [ ] **AC-27** (rule 16, Logic) **GIVEN** Corm 0.5 s into the recovery
  after `hew`, **WHEN** a modifier of +50 is put on his `haste`, **THEN**
  he is still ready 1.8 s after that release. **WHEN** he then lands `hew`
  again, **THEN** that recovery is 0.9 s.
- [ ] **AC-28** (rule 17, Integration, with Hits, damage and defence)
  **GIVEN** nothing in reach, **WHEN** Aldith uses `cut`, **THEN** "act
  released" says it was a whiff and she is ready 1.69 s after the release.
  **GIVEN** only a creature immune to `bodily` in reach, **THEN** it is not
  a whiff and the time is 1.352 s. **GIVEN** Wenna's arrow is spent on a
  wall, **THEN** her recovery was 0.864 s. **GIVEN** `kindle` touches
  nothing, **THEN** Tobin's recovery is 1.6 s.
- [ ] **AC-29** (rule 18, Integration, with Hits, damage and defence and
  Conditions) **GIVEN** a stand-in creature 20 m away on the view line,
  **WHEN** Wenna's `hamstring` lands solid, **THEN** Conditions is asked
  once to lay Hobbled at rank 1 on that creature, with the hit's entry and
  the shape "shot", and answers `laid`. **WHEN** it lands glancing,
  **THEN** Conditions is asked and answers `slipped`. **WHEN** it is spent
  on a wall, **THEN** Conditions is not asked. **WHEN** a test call takes
  Wenna to 0 health one frame after the `hamstring` is released and the
  arrow lands solid 0.5 s after the release, **THEN** Conditions is still
  asked, once, when it lands. **GIVEN** instead the stand-in creature's near
  side 38 m away on the view line, so the arrow is 0.95 s in flight (38 m at
  40 m/s), and a test modifier of +50 on Wenna's `haste`, so her final
  `haste` is held at `haste_max`, 50, and her `hamstring` recovery is 1.6 ×
  0.5 × 1.0 = 0.8 s (formula 2), **WHEN** she is picked as soon as she is
  ready and `attack` is pressed in the next frame, so that she begins
  `loose` about 0.82 s after the release, while the arrow is still in the
  air, **THEN** Conditions is still asked, once, when the arrow lands.
- [ ] **AC-30** (rule 19 and formula 4, Integration, with Heroes and party
  and Party movement and camera) **GIVEN** a test act with `feet` 0.75 and
  a wind-up of 1.0 s, **WHEN** Corm uses it, **THEN** `party_walk_speed` is
  3.75 during the wind-up and 5.0 from the release on. **GIVEN** a second
  test act with `feet` 0.5 used by Wenna at the same time, **THEN** the
  speed is 2.5 while both wind up: only the stronger of the two counts.
  **GIVEN** the first party of rule 31 and `move` held forward, **WHEN**
  each of `cut`, `stand_over`, `hew`, `sweep`, `rap` and `kindle` is used,
  **THEN** `party_walk_speed` is 5.0 throughout. **WHEN** Wenna uses
  `loose`, **THEN** it is 3.75 from the press to the release 0.5 s later
  and 5.0 from the release on. **WHEN** she uses `hamstring`, **THEN** it
  is 3.75 for the 0.7 s of that wind-up. **WHEN** her `loose` is broken
  0.2 s after the press (rule 20), **THEN** it is 5.0 from that frame
  (ruling R92).

**What breaks an act**

- [ ] **AC-31** (rule 20, Integration, with Hits, damage and defence)
  **GIVEN** Corm 0.6 s into `hew` with a `footing` of 30, **WHEN** a solid
  blow with a jolt of 30 lands on him, **THEN** "act broken" is announced
  with the cause staggered and the phase wind-up, no strike is ever issued
  for that act, and he is ready 1.8 s after the blow. **GIVEN** Tobin 0.5 s
  into `kindle` staggered the same way, **THEN** his mana is 66.
- [ ] **AC-32** (rule 20, Integration, with Hits, damage and defence)
  **GIVEN** Corm Ready, and then Corm 0.5 s into a recovery, **WHEN** he is
  staggered, **THEN** this system announces nothing, his hand's state is
  unchanged and the recovery ends when it would have.
- [ ] **AC-33** (rules 20 and 21, Integration, with Conditions) **GIVEN**
  Corm 0.5 s into `hew`, **WHEN** Dazed is laid on him at rank 1 for 3.0 s
  by a solid reach blow of harm 1 to 2 and jolt 0 from a stand-in creature,
  **THEN** the act is broken with the cause barred; his hand is Ready 1.8 s
  later; he is not ready then; and "hero ready" is announced 3.0 s after
  the laying and not before. **GIVEN** a test act with a recovery of 5.0 s
  broken the same way, **THEN** "hero ready" is announced 5.0 s after the
  laying.
- [ ] **AC-34** (rule 20, Integration, with Conditions) **GIVEN** a test
  kind of condition that carries `no_spells`, **WHEN** it is laid on Tobin
  0.5 s into `kindle`, **THEN** the act is broken with the cause hushed and
  his mana is 66. **WHEN** it is laid on him 0.2 s into `rap`, **THEN**
  `rap` is released at 0.5 s as usual.
- [ ] **AC-35** (rule 22, Integration, with Heroes and party) **GIVEN**
  Corm 0.5 s into `hew`, **WHEN** his health is set to 0, **THEN** his hand
  is Down, no strike is issued and no recovery is counted. **WHEN** he is
  raised, **THEN** his hand is Recovering and he is ready 3.0 s later, and
  the same 3.0 s with `haste` at 50. **WHEN** he goes Down again 1.0 s
  after being raised and is raised again, **THEN** he is ready 3.0 s after
  the second raising.
- [ ] **AC-36** (rule 23, Integration, with Hits, damage and defence)
  **GIVEN** Aldith covering, with a `footing` of 45, **WHEN** a solid blow
  with a jolt of 70 that falls on `one` touches the party, **THEN** it
  lands on Aldith, the hold is broken in that frame, and a second such blow
  with the roll supplied to choose Tobin lands on Tobin. **GIVEN** Aldith
  covering, **WHEN** a blow that falls on `all` touches the party, **THEN**
  all four heroes take it.

**Outside the fight**

- [ ] **AC-37** (rule 24 and formula 6, Integration, with Game flow)
  **GIVEN** the world Stopped and Tobin Ready, **WHEN** a use is charged to
  him four times, **THEN** the first three are accepted, leaving 2.0, 4.0
  and 6.0 s of recovery, and the fourth is refused. **WHEN** the world
  runs, **THEN** he is ready 6.0 s of world time later. **GIVEN** a hero
  with exactly 4.0 s left, **THEN** a charge is accepted; with one step
  more than 4.0 s, refused. **GIVEN** heroes who are Winding up, Holding,
  Down, and carrying `no_acts`, **THEN** a charge to each is refused.
- [ ] **AC-38** (rules 5 and 24, Integration, with Game flow) **GIVEN** the
  world Stopped, Aldith up and Corm ready, **WHEN** a use is charged to
  Aldith, **THEN** Corm is up and "up changed" is announced, while the
  world is still Stopped.
- [ ] **AC-39** (rule 25, Logic) **GIVEN** Wenna Ready, **WHEN** her main
  act is set to `rap`, **THEN** her next `attack` begins `rap`. **GIVEN**
  Wenna Winding up, **THEN** the same call is refused and her slot is
  unchanged. **WHEN** her slot is set to an `id` that does not exist,
  **THEN** it is refused and reported. **WHEN** it is set to nothing,
  **THEN** her next `attack` is refused with `no_act`.
- [ ] **AC-40** (rule 26, Integration, with Game flow) **GIVEN** Corm 0.5 s
  into `hew`, **WHEN** the world is Stopped for 10 s of the interface clock
  and then runs, **THEN** no strike is issued while it is stopped, and the
  release comes 0.6 s of world time after it runs again. **WHEN** `attack`
  is delivered by the test while the world is Stopped, **THEN** nothing
  begins and nothing is announced.

**Housekeeping**

- [ ] **AC-41** (rule 27 and formula 1, Integration, with Heroes and party)
  **GIVEN** the first party, **WHEN** it is built, **THEN** each hero has a
  stat `haste`, tier 2, whole, and the four values are -4, 0, 4 and 0.
  **GIVEN** heroes whose final Quickness is 1, 10, 13, 14, 50 and 99,
  **THEN** their `haste` is -12, 0, 0, 4, 40 and 50.
- [ ] **AC-42** (rule 28, Logic) **GIVEN** Aldith up, **WHEN** `attack` is
  pressed and the act runs to its end with a creature in reach, **THEN**
  the announcements are, in order and once each: at the press, "act began",
  "hand changed" (Ready to Winding up, 0.45 s), "up changed" (Corm); at
  0.45 s, "act released" (not fizzled, not a whiff, 1.352 s), "hand
  changed" (to Recovering); at 1.802 s, "hand changed" (to Ready), "hero
  ready".
- [ ] **AC-43** (rule 28, Logic) **GIVEN** Aldith 0.2 s into `cut`,
  **WHEN** her hand is asked for, **THEN** the answer is Winding up, `cut`,
  0.2 s of 0.45 s. **GIVEN** Tobin up with 5 mana, **WHEN** it is asked
  whether each button would be refused, **THEN** `quick_spell` answers
  `no_mana` and `attack` answers that it would not.
- [ ] **AC-44** (rule 29 and formula 5, Logic) **GIVEN** the world clock
  stepped at one thirtieth, one sixtieth and one hundred-and-forty-fourth
  of a second, **WHEN** Corm lands `hew` in each, **THEN** he is ready 2.9
  s after the press, to within one step. **WHEN** he lands it twenty times
  running, picked and pressed each time in the frame he becomes ready, **THEN** the
  twentieth "hero ready" comes 58.0 s after the first press, to within
  twenty steps.
- [ ] **AC-45** (rule 29, Integration, with Hits, damage and defence)
  **GIVEN** test acts timed so that Aldith's and Wenna's wind-ups end in
  the same frame, **WHEN** that frame comes, **THEN** Aldith's strike is
  issued before Wenna's.
- [ ] **AC-46** (rule 29, Logic) **GIVEN** nobody up and a hero whose
  recovery ends in this frame, **WHEN** `attack` arrives in this same
  frame, **THEN** that hero's act begins in this frame and nothing is
  remembered.
- [ ] **AC-47** (rule 30, Integration, with Heroes and party) **GIVEN** a
  party built from a record in which Corm is Down and the others Standing,
  **WHEN** building ends, **THEN** Corm's hand is Down, the other three are
  Ready and Aldith is up. **GIVEN** the game was saved while Tobin was 0.5
  s into `kindle`, **WHEN** it is loaded, **THEN** Tobin is Ready with the
  mana he had.
- [ ] **AC-48** (rule 31 and formula 5, Logic) **GIVEN** the starting data, **WHEN** the
  list of act definitions is read, **THEN** it holds the eight rows of rule
  31 with those figures and `look` words, each passes rule 11, each hero's two slots hold
  the two rows named for that hero, and the whole time of each act when it
  lands (formula 5) is 1.802, 2.79, 2.9, 2.4, 1.364, 2.236, 1.7 and 2.6 s
  in the table's order.
- [ ] **AC-49** (rule 31, Integration, with Hits, damage and defence)
  **GIVEN** three stand-in creatures inside 2.2 m and 80° of the party's
  facing, **WHEN** Corm's `sweep` is released, **THEN** all three are hit.
  **GIVEN** five, **THEN** four are.

**Across systems, and what the player is shown**

- [ ] **AC-50** (rule 7, Integration, with Input and bindings) **GIVEN**
  the defaults and Exploring, **WHEN** the right trigger is pulled, or the
  left mouse button pressed, **THEN** "act began" is announced in the same
  frame in which Input and bindings delivers `attack`.
- [ ] **AC-51** (with 30 HUD and 31 Combat presentation and feedback,
  Integration) **GIVEN** the game running at 60 frames a second, **WHEN**
  `attack` is pressed, **THEN** the plate's shape, the portrait and the
  wind-up sound have each changed within 3 frames. This criterion waits on 30 and
  31.
- [ ] **AC-52** (Visual/Audio Requirements, Visual, with 30 HUD) **GIVEN**
  the looks of the action shape (HUD, rule 19), **WHEN** a picture of each
  is turned to grey, **THEN** no two share an outline and every pair
  differs in more than 20% of their pixels, and the wind-up
  fill is full on the frame of the release in a recording stepped frame by
  frame. This criterion waits on 30.
- [ ] **AC-53** (UI Requirements, UI, with 30 HUD) **GIVEN** Tobin up with
  5 mana, **WHEN** the plates are shown, **THEN** only Tobin's plate
  carries the sign for "up" and the two glyphs, the glyph for `quick_spell`
  has the Unavailable look, and pressing it shows a reason that names Tobin
  and his mana. This criterion waits on 30.
- [ ] **AC-54** (performance, work, Integration) **GIVEN** four heroes in
  acts and eight presses delivered in one frame, **WHEN** that frame is
  run with counters in the test, **THEN** this system makes no allocation
  in the frame, visits each hero's hand once while moving the clocks, and
  takes each press once; and the frame's time is recorded in
  `production/qa/evidence/` for the technical director to set a budget
  from.
- [ ] **AC-55** (performance, time, Integration; ADVISORY until the
  reference machine is named in the Milestone 1 architecture record
  (performance budget)) **GIVEN** the frame of AC-54, **WHEN** it is
  measured on the reference machine, **THEN** this system's work takes no
  more than 0.1 ms.
- [ ] **AC-56** (rule 29, Integration, with Hits, damage and defence and
  Creature behaviour) **GIVEN** Corm Winding up `hew` with a `footing` of
  30, and a stand-in creature whose solid blow of jolt 70 lands on him in
  the very frame his wind-up ends, **WHEN** that frame runs, **THEN**
  Corm's strike is issued, no "act broken" is announced, and he is then
  staggered with his hand Recovering for the ordinary 1.8 s. **GIVEN**
  Aldith whose `stand_over` hold falls due in the frame a blow that falls
  on `one` touches the party, with the roll supplied to choose Tobin,
  **THEN** the blow lands on Tobin. **GIVEN** Tobin with 66 mana Winding up
  `kindle`, and a stand-in creature's blow that takes him to 0 health in
  the very frame his wind-up ends, **WHEN** that frame runs, **THEN** the
  burst is issued, 8 mana is spent (66 to 58), no "act broken" is
  announced, and his hand is then Down.
- [ ] **AC-57** (rule 24a and formula 7, Integration, with Game flow and
  Heroes and party) **GIVEN** the combat room just loaded, the pause screen
  open, Aldith up and Corm ready, Tobin Down, and `room_draughts` 2,
  **THEN** four rows show, "Draught for Aldith" to "Draught for Tobin", and
  2 draughts are left. **WHEN** "Draught for Tobin" is chosen, **THEN**
  Aldith's hand is Recovering with 2.0 s, Tobin stands with 14 health and
  his hand is Recovering for 3.0 s, Corm is up, and 1 draught is left, all
  while the world is still Stopped. **GIVEN** `draught_share` 0.1, 0.4 and
  1.0 and Aldith Down, **THEN** she stands with 10, 43 and 108.
- [ ] **AC-58** (rule 24a, refusals, Integration, with Game flow) **GIVEN**
  the pause screen open and nobody up, **WHEN** any row is chosen, **THEN**
  it is refused, `nobody_up`, no hand changes and the count is unchanged.
  **GIVEN** 0 draughts left and a hero up, **THEN** every row is refused,
  `no_draughts`. **GIVEN** a draught left, a hero up and Wenna at her
  health limit, **WHEN** "Draught for Wenna" is chosen, **THEN** it is
  refused, `at_limit`, and nothing is charged. **GIVEN** Corm up and
  hurt to 50 of 92, **WHEN** "Draught for Corm" is chosen, **THEN** Corm
  has 86 health and 2.0 s of recovery, and the next ready hero is up.
- [ ] **AC-59** (rule 24a, a new attempt, Integration, with Game flow)
  **GIVEN** both draughts used and the party then Down, **WHEN** Game
  flow's "Try again" has loaded the room again, **THEN** 2 draughts are
  left, in the first frame of Exploring every hero's hand is Ready and
  Aldith is up, and no "hero raised" was announced during the load, so no
  hand is Recovering for `rise_time` (rule 30; ruling R69).
- [ ] **AC-60** (rule 17, a receiver fallen in the same frame, Integration,
  with Hits, damage and defence) **GIVEN** Aldith's `cut` and Corm's `hew`
  released in one frame on a stand-in creature with 5 health, with `cut` issued first
  and killing it, **WHEN** that frame runs, **THEN** the `hew` touches the
  creature and takes nothing from it, "act released" for Corm says it was
  not a whiff, and his recovery is the ordinary 1.8 s, not 2.25 s
  (ruling R72).
- [ ] **AC-61** (rule 24a, a raise, Integration, with Heroes and party)
  **GIVEN** the setup of AC-57, **WHEN** "Draught for Tobin" is chosen,
  **THEN** Heroes and party announces "health changed" (0 to 14) and
  "hero raised" for Tobin, once each, and nothing in this system asks for a
  heal cue.

**What the QA lens found**

- Every rule from 1 to 31, rule 24a, and every formula from 1 to 7 has a
  criterion (rule 24a and formula 7 by AC-57 to AC-59 and AC-61; rule 17's
  receiver fallen in the same frame by AC-60).
  Rule 4's "being up changes nothing else" is covered only through AC-25
  and AC-36, which show that cover and chance alone decide who takes a
  blow. Rule 10's "no command needs two buttons" is a reading of Input and
  bindings' defaults and not a test.
- The yardstick in Formulas is not worked out by the game. AC-48 tests the
  times it rests on; its harm figures follow from Hits, damage and
  defence's own criteria.
- AC-13, AC-37, AC-38 and AC-40 need Game flow in the engine. AC-34 uses a
  test kind, because Hushed is an Alpha kind in Conditions' roster.
- AC-37 and AC-38 call "charge a use" directly, because Items, equipment
  and inventory is not written. Its document should carry its own copy.
- AC-51, AC-52 and AC-53 depend on the HUD and on Combat presentation and
  feedback. Both documents are written (2026-12-12); the criteria wait on
  them being built.
- AC-54 counts work and can be run today. AC-55 holds the time budget and
  is advisory until the reference machine is named.
- Rule 29's order between systems in a frame (Edge Cases, "staggered, or
  goes Down, in the frame their wind-up ends") is tested by AC-56. How the
  engine is made to keep that order is still open.
- The Feel Acceptance Criteria are playtest questions and are not counted
  here. They carry the concept's go or no-go.
- Nobody but the authoring agent has read these criteria.

## Open Questions

The project has no dates, so each deadline is the piece of work that needs
the answer. The first nine are the owner's: each is a choice this document
made without asking, on the owner's standing instruction, and each stands
until the owner overrules it.

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| **A heavy blow breaks a hero's wind-up** (rule 20). On 2026-12-12 the owner ruled out "a hero caught exposed": a hero in a wind-up is never open and takes no extra harm. Hits, damage and defence kept the stagger after that ruling, and this document makes it cost the act in hand and nothing more. Is losing the act also something the owner does not want? | Owner | Before the combat room is built | Decided here: the act is lost, no extra harm. Stands until overruled |
| **A press that cannot act does nothing and says why** (rule 7). In the 1998 party games a quick-spell press on a hero with no spell became an ordinary attack. Here it never does. | Owner | Before the combat room is built | Decided here: no fallback. Stands until overruled |
| **Every hero has a second act, not only the casters** (rules 6 and 31), and the Warden's is a shield. The owner's working word for the button is "quick spell". The words proposed for the player are "Strike" and "Art". | Owner and writer | Before the HUD is designed | Decided here. This also answers Input and bindings' open question on the name. Stands until overruled |
| **Mana is spent when the spell goes off, not when it is begun** (rule 13). A broken spell costs its time and no mana. | Owner | Before the combat room is built | Decided here. Stands until overruled |
| **A swing at empty air costs a quarter more recovery** (rule 17). | Owner | In the combat room | Decided here: `whiff_scale` 1.25 for a reach. Stands until overruled |
| **A press with nobody ready is remembered for 0.15 s and costs nothing** (rule 8). This answers Input and bindings' two open questions on early presses. | Owner | In the combat room | Decided here. Stands until overruled |
| **Cover is the heroes' only guard** (rule 23): one press, one and a half seconds (three in the first draft; see the revision lines below), the Warden takes every blow meant for one hero. No block, parry or dodge. This answers Hits, damage and defence's question "Do heroes get a guard?" | Owner | In the combat room | Decided here. Stands until overruled |
| **Getting up costs three seconds; a draught from the pack in a stopped world costs two, and three draughts are the most** (rules 22 and 24). | Owner | Before 22 Items, equipment and inventory is designed | Decided here. Stands until overruled |
| **Nothing about a hand is saved** (rule 30). Loading a game makes every Standing hero ready. | Owner; 27 Save and load | When 27 is designed | Decided here. Stands until overruled |
| Creative director's concern (4): is cover too safe? Aldith can hold it for 54% of the time (70% with the first draft's 3.0 s hold). Against a pack of light biters every bite would land on 108 health behind 4 armour. Against a blow that falls on `all`, or one heavy enough to stagger her, it does little. This is also Hits, damage and defence's question whether cover is enough for the Warden to protect the others. | Game designer | In the combat room | Open. The knobs are the act's hold and recovery |
| Creative director's concern (1): is walking backwards while shooting too strong, and is `loose` the "quick safe attack" that Pillar 4's design test argues against? Hits, damage and defence carries the same concern for every blow. | Game designer; 12 and 13 | In the combat room, for the amount | Decided on paper 2026-12-12 (ruling R92), after the creative director's look at the phase gate: a shot that costs nothing else has a price on the feet, and `loose` and `hamstring` have a `feet` of 0.75 (rules 19 and 31). Still for the combat room: whether a quarter is the right amount, and whether backing away is still too strong. A party that only backs away and looses still gains 0.41 m/s on a `plodder`, and `kindle` does not slow the feet: Tobin's whole pool, 8 kindles for 176 harm, is more than a Mossback's 160 health (ruling R39 (b)). The knobs left are `feet` itself, `kindle`'s `feet`, and what 24 Attrition and supplies charges for arrows. Stands until the owner overrules it |
| Creative director's concern (2): does waiting for the moment beat pressing as soon as a hand is ready? This document makes a hero's act timeable and gives three prices for a bad moment (rules 12, 17 and 20). Whether they are enough depends on creatures' tells, openings and blows. If pressing at once is as good, Pillar 4 is not delivered, whatever this document says. | 12 Creature behaviour and 13 Creature roster and threat reading; game designer | In the combat room: it is the go or no-go | Open. Both documents are written (2026-12-12) and give tells, openings and creatures' health against these acts; only the room can answer. Creature roster and threat reading records a prediction beside its yardstick 2 (ruling R39 (a), 2026-12-12 at the cross-document review): pressing at once kills a Mossback in about 5 to 7 s for 20 to 40 harm, because `hew`'s jolt 70 beats its footing 60; the first knob it names is the plodder's footing, to above 70 |
| Creative director's concern (3): rule 24 bounds and prices stopping the world to use things in a fight, but does not remove it, while the anti-pillar says "Fights are always real time". Should a use from a menu be refused outright while enemies are near? That needs a notion of being in a fight, which Game flow's rule 13 does not give. | Owner; 22 Items, equipment and inventory | When 22 is designed | Open. Since 2026-12-12 (ruling R37) the combat room has a way to try it: its draughts (rule 24a) are uses from a menu, so the room shows how often testers stop the world to drink |
| Are the first wind-ups right against the creatures' tells? A wind-up longer than every opening can never be landed on purpose; one much shorter makes the tell not matter. | 12 Creature behaviour and 13 Creature roster and threat reading | In the combat room | Partly answered 2026-12-12: Creature behaviour's yardstick sets every first wind-up against each opening; every act fits the slow creature's charge, and only the quick ones fit the darter's bite. Still to be tried in the combat room |
| Can a controller aim a shot or an aimed burst as well as a mouse? The concept's go or no-go asks that the controller score "about as well". No aim help is designed here. If one is needed, a wider shot radius on the controller is the first thing to try. | Game designer; ux-designer | In the combat room | Open |
| Does the player need a small echo of the four hands near the middle of the picture, or an aim mark that is always shown? The art bible leaves the first to the combat room. | 30 HUD; art director | When 30 is designed, then in the combat room | Decided 2026-12-12 by the HUD's rules 32 and 35: no echo of the hands, and an aim mark only while a press would aim, with "Always" as an option. Still to be tried in the combat room |
| A third kind of effect: an act that mends, cures or blesses the party, and how the player says which hero it falls on with two buttons and no pointer. The list of effects is closed at two until this is answered. | 11 Spells and schools, with this document | When 11 is designed | Open. The combat room's draughts (rule 24a, ruling R37) are a change of health from a menu, not an act, and do not open the list |
| Do arrows run out? Nothing here counts them. | 22 Items, equipment and inventory; 24 Attrition and supplies | When each is designed | Open |
| May the player change which hero stands in which slot? This system copes either way (rule 5). Hits, damage and defence asked the same. | 32 Hero menus; then the owner | When 32 is designed | Open |
| Does a creature read a hero's wind-up, to step out of a slow blow as the party steps out of a creature's? This system announces every act; whether anything listens is not decided. | 12 Creature behaviour | When it is designed | Answered 2026-12-12 by Creature behaviour: no. A creature hears "Act released" as a noise (its rule 7) and reads nothing else of what a hero is doing. 17 Villain encounters may decide otherwise for a villain |
| Should a quick button exist for using a thing from the pack as an act, with a wind-up of its own, in place of stopping the world? Input and bindings lists "quick use of an item" as not yet an action. | 22 Items, equipment and inventory; 1 Input and bindings | When 22 is designed | Open |
| A slower world as an option for players who need more time: Game flow's rule 7 could carry it, and the hands would slow with it. | 42 Accessibility options | When it is designed | Open |
| NOT SOURCEABLE: `docs/engine-reference/godot/` has no page on the order in which the pinned engine delivers input, steps physics and runs each system in a frame. Rule 29 states the order this system needs, including the order between systems (hero releases, then creatures' strikes, then conditions' ticks, then movement); how that order is built in the engine is not decided. | Technical director; an architecture decision | Before the combat room is built | Open for how it is built. Which comes first is decided (rule 29) |
| AC-55's budget of 0.1 ms is advisory until the Milestone 1 architecture record names the reference machine. AC-54 counts the work meanwhile. | Technical director | Before the combat room is measured | Open |
| Revision 1: the same-frame order of a hero's release against a creature's blow, a stagger or a Down (rule 29, AC-56). | Agent team | At revision | Decided 2026-12-12 at revision after independent review, by the agent team, following the coordinating agent's ruling: hero releases first, then creatures' strikes, then conditions' ticks, then movement; the release stands. The owner may overrule |
| Revision 2: `stand_over`'s hold (rule 31). | Agent team | At revision | Decided 2026-12-12 at revision after independent review, by the agent team: 1.5 s in place of 3.0 s, so cover is up about 54% of the time and a mistimed press costs a blow; 3.0 s is the figure to test upward from. The owner may overrule |
| Revision 3: strike fields the rule 31 table omits take Hits, damage and defence's defaults; the table carries each act's `look`. | Agent team | At revision | Decided 2026-12-12 at revision after independent review, by the agent team. The owner may overrule |
| Revision 4: `recovery_max` is never above `recovery_cap`; the start-up check refuses the pair (Tuning Knobs). | Agent team | At revision | Decided 2026-12-12 at revision after independent review, by the agent team. The owner may overrule |
| Revision 5: `press_memory` is counted on the world clock from the frame the press is received, not from Input and bindings' interface-clock stamp (rule 8). | Agent team | At revision | Decided 2026-12-12 at revision after independent review, by the agent team, following the coordinating agent's ruling on clocks. The owner may overrule |
| Revision 6: AC-54 split into a count of work (AC-54) and an advisory time budget (AC-55). | Agent team | At revision | Decided 2026-12-12 at revision after independent review, by the agent team. The owner may overrule |
| Is 50 ms from press to first response the right target? Input and bindings asked. This system's share is nothing (rule 7); the rest is 30's and 31's. | 30 HUD and 31 Combat presentation and feedback | When each is designed | Partly answered 2026-12-12: the HUD and system 31 both hold to 50 ms (31's rule 13, `sound_start_ms`). Whether 50 ms is the right figure is the combat room's to say |
| Cross-document review 1: how is a fallen hero raised in the combat room? | Coordinating agent | At the cross-document review | Decided 2026-12-12 at the cross-document review (ruling R37): rule 24a, a stand-in for the pack until 22 is written. `room_draughts` (2) draughts for each attempt, one row for each hero on the bare pause screen, each a use from a menu charged to the hero who is up, giving `draught_share` (0.4) of the named hero's limit (formula 7). The list of effects stays closed at two. Stands until the owner overrules it |
| Cross-document review 2: two predictions the combat room must test. | Coordinating agent | At the cross-document review | Decided 2026-12-12 at the cross-document review (ruling R39): recorded in the rows on walking backwards while shooting and on waiting against pressing at once, each with the first knob to turn; no figure changed. Stands until the owner overrules it |
| Cross-document review 3: where shots and falls sit in the frame. | Coordinating agent | At the cross-document review | Decided 2026-12-12 at the cross-document review (ruling R40): in the movement step, bodies move, then shots step and resolve, then landings are charged; Heroes and party's count comes after all of it (rule 29). Stands until the owner overrules it |
| Cross-document review 4: how another document's formula is cited. | Coordinating agent | At the cross-document review | Decided 2026-12-12 at the cross-document review (ruling R44): by that document's own name, "formula 2, `edge`" (Cross-References). Stands until the owner overrules it |
| Second review: is the automatic change of who is up heard? | Coordinating agent | After the second review | Decided 2026-12-12 after the second review (ruling R61, following R38): the HUD's tick plays on every change of who is up, the one after an act included, unless the HUD's `up_cue_auto` is Off (Visual/Audio Requirements, "Up changed"). Stands until the owner overrules it |
| Second cross-document run 1: what does "Try again" do to the hands? | Coordinating agent | After the second cross-document run | Decided 2026-12-12 after the second cross-document run (ruling R69): "Try again" builds the party anew, as the room's launch does, and calls no "restore party", so rule 30 makes every hand Ready, no "hero raised" is announced, and the draughts are back to `room_draughts` (rules 24a and 30; AC-59). Stands until the owner overrules it |
| Second cross-document run 2: is a strike on a receiver that fell earlier in the same frame a whiff? | Coordinating agent | After the second cross-document run | Decided 2026-12-12 after the second cross-document run (ruling R72): no. The receiver is still touched and takes nothing, as an immune receiver is not a whiff (rule 17, Edge Cases; AC-60). Stands until the owner overrules it |
| Second cross-document run 3: does Game flow depend on this system? | Coordinating agent | After the second cross-document run | Decided 2026-12-12 after the second cross-document run (ruling R76): yes, softly and in the combat room only, for the draught rows of rule 24a on its bare pause screen (Dependencies). Stands until the owner overrules it |
| Second cross-document run 4: what does a draught that raises a hero announce, and which range does `whiff_scale` have? | Coordinating agent's fix list | After the second cross-document run | Decided 2026-12-12 after the second cross-document run, by the agent team; the owner may overrule. (a) The raise is the event announced, "hero raised", with the health change; what is heard is Combat presentation's, whose rule 37 plays the rise cue and not the heal cue (rule 24a; AC-61). (b) `whiff_scale` is 1.0 to 1.5 wherever it is given, as Tuning Knobs gives it; no rule needs more than the first value 1.25 (rule 11's table, formula 2, AC-26) |

Of the relations found while writing, the systems index now lists the
dependencies on 6 Game flow and, softly, on 29 Interface foundation (row
8), and 12 Creature behaviour's and 13 Creature roster and threat
reading's soft dependencies on this one (rows 12 and 13). One is not in
it: 32 Hero menus depends softly on this one. The next mapping pass should
take or refuse it (Dependencies).
