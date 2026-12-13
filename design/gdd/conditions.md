# Conditions

> **Status**: Approved
> **Author**: the owner and the studio's agents (authoring agent, 2026-12-12)
> **Last Updated**: 2026-12-12
> **Last Verified**: 2026-12-12
> **Implements Pillar**: Pillar 4, Free Feet, Four Committed Hands; Pillar 2, Danger Is the Only Gate; secondarily Pillar 3, Earned by Finding
> **Creative Director Review (CD-GDD-ALIGN)**: REVISED 2026-12-12. The check was run by the authoring agent against the pillars, as the design skill requires; no separate reviewer has read this document. Found and fixed: Player Fantasy says of the roar that dazes Corm "You saw the roar coming", and Pillar 4 asks for "a price if mistimed", but rule 5 let any system take a hero's hand away with no blow behind it, so the promise rested on the fantasy text and on no rule. Rule 15 now lays a `no_acts` condition on a hero only when it rides on a reach, a shot or a burst, which the party's feet could have answered. Standing concerns, in Open Questions: (1) Detailed Design, rules 14 and 15: a condition may still take one hand away for up to 8 s; that is Pillar 4's "price if mistimed" only if every such blow has a tell, which systems 12 and 13 must give. (2) Player Fantasy, and Detailed Design, rule 26: "rare enough to be an event" and Pillar 2's "must read as too strong before it is fought" are promised by Player Fantasy and bound by no rule here; which creatures lay conditions, how often and how that reads beforehand are system 13's. (3) Detailed Design, rule 26, Fevered and Cursed: two conditions that only a cure ends bring back, in small, the framing Player Fantasy set aside as a chore against Pillar 5's "usability always respects the player's time"; they are kept to two kinds and neither is in the first room. Pillar 3 is served here only by hooks (hold that grows with what is found, remedies with a reach, worn immunities); nothing in this document is itself a reward.

## Summary

Conditions keeps every named state that stays on a hero or a creature for a
while: poisoned, hobbled, dazed and seven more. It decides whether one takes
hold, how long it holds, what it does meanwhile and what ends it, with no
dice: a clean blow lays it, a glancing blow does not, and the bearer's Grit
or Spirit shortens it. It exists so that a dangerous place goes on costing
the party after the blow has landed, in a way the player can read at a
glance and answer.

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Heroes and party, Hits, damage and defence, Game flow`

## Overview

A **condition** is a named state that stays on a hero or a creature for a
while and changes what that hero or creature can do: poisoned, hobbled, dazed,
afraid. This system keeps every condition in the game. It says what a
condition is, how one is laid on somebody, how long it holds, what it does
while it holds, and what ends it.

It is one rule for both sides. A condition is laid on a **receiver**, the
thing Hits, damage and defence calls anything that can be harmed
(`design/gdd/hits-damage-and-defence.md`, rule 2), so the adder's venom works
on a hero exactly as a hero's venom works on the adder.

What this system does:

- **Keeps the roster.** Every kind of condition is a row of data: its name,
  what it does at each of three ranks, how long it holds, what ends it.
  Adding a kind is a change to data, not to these rules.
- **Lays and renews.** Another system asks for a condition to be laid. This
  system decides whether it takes hold, and what happens when the bearer
  already carries it.
- **Keeps the clocks.** A passing condition counts down on Game flow's world
  clock and does its harm in regular ticks. A lasting condition has no clock
  and stays until something cures it.
- **Does the effects.** A condition changes stats by putting modifiers on
  them under Heroes and party's rules. It harms by giving a strike to Hits,
  damage and defence. It bars acts or spells by carrying a mark that Hero
  actions, Spells and schools and Creature behaviour obey.
- **Ends them.** By time, by a cure, by rest, by the bearer going down, or by
  the bearer being hurt, as each kind's data says.
- **Tells everything.** For any hero or creature it can list each condition,
  where it came from, what it is doing, how long is left and what would end
  it.

What it does not do. It does not decide *when* a condition is laid: the
system that makes the blow, casts the spell or springs the trap asks for it
(Hero actions, Spells and schools, Creature behaviour). It takes no health by
its own arithmetic: harm goes through Hits, damage and defence. It does not
combine modifiers: Heroes and party does. It owns no remedy, spell or shrine:
those belong to Items, equipment and inventory, Spells and schools and Rest
shrines, defeat and return, and they call this system to end a condition. It
does not say what a frightened creature does with its fear: Creature
behaviour does. And it does not draw: the HUD, Hero menus and Combat
presentation and feedback show what this system tells them.

**It uses no chance.** Nothing here rolls a die. A condition that is laid
takes hold, unless the bearer is immune or the blow that carried it only
glanced. How long it then holds depends on the bearer's Grit or Spirit, by
arithmetic the player can read on the sheet. The only chance is the blow's
own quality roll in Hits, damage and defence, and the player already reads
that from the blow's mark.

Why the game needs it. Pillar 2 says "Only the party's strength and the
player's nerve decide where they go". Conditions are how a dangerous place
goes on hurting after the blow has landed, which is what makes the walk home
a decision. Pillar 4 says each hero's act is "a separate, committed, timeable
act with a price if mistimed". A dazed hero is a hand the player does not
have for five seconds, and a hobbled party is a retreat that got harder.
Both are prices the player can see coming and can see ending.

The first combat room needs three kinds: poisoned, hobbled and dazed. The
roster in this document holds ten, and says which tier each one waits for.

## Player Fantasy

**Trouble you can read like a clock.** When something is wrong with one of
your four, you know at a glance what it is and about how long it has left,
without opening a menu; who did it and the exact time are on the hero
sheet.

The moment this is built for. The party is two rooms past the last shrine.
A marsh adder gets a clean bite on Tobin. His portrait changes to the sick
face, a mark appears on his plate, and every three seconds his health drops
by two. The mark empties a quarter at a time. You have one antidote. Tobin
has 36 health and the venom will take 24 of it before it is spent. So you
can keep the antidote and nurse him home, or use it and fight on. Nothing
about that choice was hidden and no die decided it.

A second moment, in a fight. The brute roars, and Corm, half-way through
winding up the maul, is dazed for four seconds. You saw the roar coming. You
lost the blow and the hand; you did not lose your feet, and the other three
are still yours. You step the party back out of reach and count Corm in
again.

What the fantasy asks of the rules:

- **Every condition shows itself at once**: on a hero as a face, a mark on
  the plate and a sound; on a creature on its body and on its read tag
  while it is looked at (rules 20 to 22, Visual/Audio Requirements;
  Combat presentation and feedback, rule 42).
- **No hidden roll.** A condition takes hold or it visibly does not, and the
  reason is one of a few the player can learn: the blow glanced, the bearer
  is immune, the bearer is still steadied from the last one (rules 5 to 7
  and 15). The only chance is the blow's own quality roll in Hits, damage
  and defence, and the player already reads it from the blow's mark.
- **A clock, not a mood.** A passing condition has a time that only runs
  down. It can be set back by a fresh dose but never stretched past a full
  one, and a weaker dose does nothing to a stronger (rules 9 and 10).
- **The feet stay free.** No condition stops the party. The worst it can do
  to movement is slow it to a floor that Party movement and camera owns
  (rule 13).
- **Never helpless for long.** A condition that takes a hero's hands away
  comes only on a blow the party's feet could have answered, is short, is
  capped, and cannot follow straight after another (rule 15).
- **Always a way out.** Every condition's data names what ends it, and the
  game tells the player (rules 16 to 19).

This serves Pillar 4, "The party moves as one body and can always
reposition; each hero's attack or spell is a separate, committed, timeable
act with a price if mistimed": a condition is one of the prices, and it is
paid by a hand, not by the feet. It serves Pillar 2, "that monster must read
as too strong before it is fought": a creature that lays a dire condition
is too strong for now, and the first mild dose from its lesser kin is how
the player learns to read that.

It is not the fantasy of a lottery, where a party-wide sleep ends the fight
on one bad roll, and not the fantasy of bookkeeping, where six small marks
each shave two per cent off something. A condition here is rare enough to be
an event and plain enough to be read in a glance.

*Framings considered and not taken.* "The slow poison of the wild": every
hurt lasts until treated, so the expedition is a wasting clock. It suits
Pillar 2 but turns every scrape into a chore, against Pillar 5's "usability
always respects the player's time". "The saving throw": a hero's own
toughness sometimes throws a condition off entirely. It is familiar from
older games of this kind, but it puts a hidden roll between the tell and the
price, and Hits, damage and defence has already said "There is no roll to
hit".

## Detailed Design

### Core Rules

Twenty-seven rules in six groups: what a condition is (1 to 4), laying one (5
to 10), what it does while it holds (11 to 15), what ends it (16 to 19), what
the game tells (20 to 22), and housekeeping (23 to 27). Names in `code style`
are tuning values; their figures are in Tuning Knobs.

#### What a condition is

**1. One rule for everyone.** A condition sits on a **bearer**. A bearer is a
receiver as Hits, damage and defence defines one
(`design/gdd/hits-damage-and-defence.md`, rule 2): a hero or a creature. Every
rule below is the same for both unless it says otherwise; which kinds each
can carry is the Bearers column of rule 26. The party is not a
bearer. A condition that should slow the whole party sits on one hero and
puts its modifier on the party's stat (rule 13).

**2. A kind of condition is a row of data.** Each kind has these fields. A
row with a field outside its limits is refused when the game starts, with a
report that names it, and that kind does not exist in that run.

| Field | Meaning | Limits |
|-------|---------|--------|
| Id | One lower-case word. The text keys are built from it: `cond.<id>.name`, `cond.<id>.what`, `cond.<id>.ends` (Interface foundation, rule 32) | Unique |
| Family | `body`, `mind` or `boon` (rule 4) | |
| Holds | **Passing**, with a time in seconds for each rank; or **lasting**, with no time | 1.0 to 600.0 s |
| Bearers | Heroes, creatures or both (rule 26 gives it for every kind) | A kind is "both" only where the documents already say what it does to a creature: Creature behaviour's rule 38 for a mark, or a modifier row of the kind for creatures. A modifier row that names a hero's attribute is for heroes only |
| Modifiers | Rows of: which bearers it is for; whether it goes on the bearer or on the bearer's party; the stat; flat or percent; a value for each rank; an optional stack key (rule 11) | At most `max_condition_modifiers` (6) rows; values within Heroes and party's limits |
| Harm in ticks | A kind of harm, a whole amount for each rank, and the short reason word passed on with it (rule 12) | 0 to 99 a tick. Passing kinds only |
| Mana in ticks | A whole amount for each rank, taken from a hero's mana at each tick | 0 to 99 a tick. Passing kinds only |
| Tick | Seconds between ticks | 1.0 to 30.0; `tick_default` (3.0) if not given |
| Marks | Any of the five marks of rule 14 | |
| Ended by | Harm taken: yes or no. Rest: yes or no. One cure word (rule 17) | A cure word is never empty |
| Sticks on a graze | Whether it is laid even by a glancing blow (rule 6) | Default no |
| Weight | How bad it is, for the order it is shown in (rule 20) | 1 to 100 |
| Tier | The milestone whose data it belongs to | |

Five more checks are made at start-up, and a row that fails any is refused:
a kind with the mark `no_acts` must be passing; a kind with the mark
`asleep` must also carry `no_acts`; a lasting kind may have no harm or mana
ticks; a kind whose ticks name a kind of harm must name one the game has;
and a kind whose modifier goes on the party's walking speed must give that
modifier a stack key.

**3. Three ranks.** A condition on a bearer has a **rank**: 1 **mild**, 2
**strong** or 3 **dire**. The rank picks the value of every figure in the
kind's row. It is set by whoever lays the condition and it never changes
while that condition holds, except by rule 9.

Why ranks and not free numbers: one word tells the player how bad it is, the
same three words work for every kind, and "the stronger one wins" (rule 9)
needs something to compare.

**4. Families, passing and lasting.**

- `body` and `mind` are harms. A bearer holds out against them with its
  **hold** (rule 8): `hold_body` for one, `hold_mind` for the other.
- `boon` is a help: a blessing, a ward, a draught. Hold does not shorten a
  boon, a glancing blow does not stop one and a cure does not end one. This
  document's roster holds no boon. The family exists so that Spells and
  schools can lay its lasting spells here and not keep a second clock (see
  Open Questions).
- A **passing** condition has a time and ends when it runs out. A **lasting**
  condition has none and stays until something in rules 16 to 19 ends it. A
  lasting condition never has ticks: nothing in the game harms without end.

#### Laying a condition

**5. Laying.** Any system may ask this one to **lay** a condition. The call
carries the bearer, the kind's id, the rank, a source (the asking system and
which of its things did it), a label for the player ("Marsh adder's bite"),
and, if the condition rode in on a blow, that blow's entry from Hits, damage
and defence's list of hits and the shape of its strike (its rules 5 and 26).

The checks are made in this order, and the first that applies gives the
answer:

| # | Check | Answer | Told to the player |
|---|-------|--------|--------------------|
| 1 | The kind is unknown, the rank is not 1 to 3, the label is empty, the bearer carries `max_conditions_per_bearer` (12) conditions and does not already carry this kind, or the kind carries `no_acts` and the bearer is a hero and no reach, shot or burst is behind the call (rule 15) | `refused` | No. It is reported as an error |
| 2 | The bearer cannot be harmed now (a Down hero, a dead creature), is untouchable, or is not one of the kind's bearers | `cannot bear` | No |
| 3 | A blow was given and rule 6 says it carries nothing | `slipped` | Yes |
| 4 | The bearer is immune to this kind or its family (rule 7) | `immune` | Yes |
| 5 | The kind carries `no_acts`, and the bearer is steadied or already carries a condition with `no_acts` (rule 15) | `steadied` | Yes |
| 6 | The bearer carries this kind already at a higher rank (rule 9) | `weaker` | No |
| 7 | The bearer carries this kind already at the same rank | `renewed` | Yes |
| 8 | The bearer carries this kind already at a lower rank | `replaced` | Yes |
| 9 | Otherwise the condition is laid | `laid` | Yes |

When check 8 or check 9 would put the kind's modifiers on, and Heroes and
party refuses any one of them for any reason (rule 11), the condition is
not laid: none of its modifiers stays on, the answer is `modifier refused`
with Heroes and party's reason, and "condition not laid" is announced with
that answer and that reason. Where check 8 applied, the weaker condition
goes on as it was.

The answer `steadied` covers both cases of check 5: a bearer resting after
a bar, and a bearer that is barred already. A message built on it must read
true for both, so it must not say the bearer is resting or free.

A condition may be laid, and ended, while the world is stopped: a draught
drunk from a menu, for one. Its clock does not move until the world runs
(rule 24). What such an act costs is Hero actions' to say.

**6. A glancing blow carries nothing.** When a condition rides in on a blow,
it is laid unless the blow glanced (and the kind does not stick on a graze),
the bearer was immune to it, or it took the bearer down. The harm the blow did does not matter: a solid blow of harm
0, or a hit whose entry shows 0 harm taken, lays it.

- A **glancing** blow lays nothing, unless the kind "sticks on a graze".
- A blow the bearer was **immune** to lays nothing.
- A blow that took the bearer **down** lays nothing. By the time the call
  is made the bearer is down, so check 2 of rule 5 has already answered
  `cannot bear` and nothing is told.
- A **solid** or a **telling** blow lays it, at the rank asked for. A telling
  blow does not raise the rank or the time.
- A reach's or a burst's condition is laid in the frame of the hit; a shot's
  is laid one frame after it (Hits, damage and defence, rule 26).

This is the same treatment Hits, damage and defence gives a push: a glancing
blow has none (its rule 15). It means a hero's Quickness, which lets them
half slip a blow, slips the venom on it too, and the three marks the player
already reads for a blow's quality also say whether its condition took. A
condition laid with no blow behind it, by foul water, a trap or a burst that
does not roll for quality, always passes this check.

**7. Immunity.** A bearer has a list of kinds and families it is immune to.
A condition it is immune to cannot be laid on it. That is still told, as
"shrugged off", so that the player learns it and does not take it for a miss.

- A creature's list is data in Creature roster and threat reading. The
  restless dead do not sleep and cannot be poisoned.
- A hero's list is empty to begin with. Another system may **grant** a
  bearer an immunity and later **withdraw** it, naming itself as the source:
  an amulet (Items, equipment and inventory), a boon.
- When an immunity is granted, every condition it covers on that bearer ends
  at once, with the reason `immune`.

**8. Hold, and how long a condition lasts.** A bearer has two stats,
`hold_body` and `hold_mind` (rule 23). Each is a whole percentage. When a
passing `body` or `mind` condition is laid, its time is the kind's time for
that rank, shortened by the bearer's hold for that family (formula 2). A
hold below zero lengthens it.

- The time is worked out once, at the moment of laying. A later change to
  hold does not touch a condition already running.
- The time is never below `min_condition_time` (1.0 s).
- Hold does nothing to a lasting condition, which has no time to shorten.
  That is on purpose. A lasting condition is the kind to fear and to prepare
  for, and what answers it is a remedy, not a stat.
- Hold does nothing to a boon.

For a hero, hold comes from Grit and Spirit (formula 1), which is what
Heroes and party promised those two attributes do
(`design/gdd/heroes-and-party.md`, rule 4).

**9. One of each kind; the stronger wins.** A bearer carries at most one
condition of each kind. When the same kind is laid again:

| The new dose is | What happens |
|-----------------|--------------|
| Weaker (a lower rank) | Nothing. The stronger one goes on as it was |
| The same rank | The time left becomes the larger of the time left and the new dose's time (formula 4), and the full time becomes that same figure. Nothing else changes |
| Stronger (a higher rank) | The new one replaces the old: its rank, its source and label, and its time. The modifiers are swapped as one change |

- In no case does the tick timer start again (rule 12). A fresh dose can
  neither hurry the next tick nor put it off.
- Doses never add up. Ten adders poison no harder than the worst of them. A
  pack can keep a condition going; it cannot make it worse.
- For a lasting condition the same table holds, without the times.
- A `no_acts` kind never reaches this table: rule 15 answers `steadied`
  first, so it is never renewed or replaced.

**10. The clock only runs down.** A passing condition's time left counts
down on Game flow's world clock (`design/gdd/game-flow.md`, rule 5) and on
nothing else. The only thing that sets it back up is rule 9, and never past
one full dose. No system may add time to a condition, take time off it, or
change its rank. To end one early, a system uses rule 17.

#### While it holds

**11. Modifiers.** A condition changes a stat by adding modifiers under
Heroes and party's rules 13 to 16. The source is this condition on this
bearer (the kind and the bearer), so that two hobbled heroes hold two
modifiers on the party's stat. The label is its name. The values come from
its rank.

- All of a condition's modifiers go on as one change and come off as one
  change, so no reader ever sees half a condition.
- A modifier row marked "on the party" goes on the party's stat when the
  bearer is a hero. On a creature the kind's row for creatures is used
  instead.
- A row may carry a stack key. Heroes and party then counts only the largest
  bonus and the largest penalty among modifiers that share it (its rule 15).
- If Heroes and party refuses a modifier for any reason (the bearer is
  full, the bearer does not have the stat, or any other), the condition is
  not laid, and the refusal is announced with its reason (rule 5, answer
  `modifier refused`). Decided by ruling R47.

**12. Ticks.** A passing condition may do harm, or drain mana, in ticks.

- The first tick comes one whole tick after the condition is laid, never in
  the frame of the blow. Further ticks follow at the same spacing for as
  long as the condition holds. A tick that falls due at the very moment the
  time runs out still happens (formula 3; rule 24 gives the allowance that
  keeps rounding from losing it).
- **Harm.** For each tick this system gives Hits, damage and defence one
  direct strike (its rule 10) on the bearer: harm low and high both the
  kind's amount for the rank, of the kind's kind of harm; no might; no roll
  for quality; no jolt and no push; ignoring armour but not wards; side
  `world`; no striker; the kind's reason word; the condition's label. So the
  harm is the amount in the data, changed only by the bearer's ward against
  that kind of harm, and never less than 1. A kind whose harm for the rank
  is 0 issues no strike at all.
- A tick never staggers. A wind-up is broken by a blow the player could have
  stepped out of, not by a poison already in the blood.
- **Mana.** For each tick, on a hero, this system calls Heroes and party's
  "change mana" with the amount taken away and the kind's reason word. A
  creature has no mana here and the field does nothing on one.
- **A tick can take a bearer down.** Harm over time is real harm. See Open
  Questions: the owner has not ruled on this.

**13. The feet stay free.** No condition stops the party, and none bars
walking, turning or looking. A condition slows the party only by a modifier
on `party_walk_speed`, whose lowest value, `walk_speed_min`, belongs to
Party movement and camera (`design/gdd/party-movement-and-camera.md`, rule
5). Every such modifier carries a stack key (rule 2), so two hobbled heroes
slow the party no more than one.

A creature is slowed the same way, through `move_speed`, the stat that
Creature behaviour adds (`design/gdd/creature-behaviour.md`, rule 21). Whether a creature can be brought to a stand is that document's to
say.

**14. Marks.** A condition can carry any of five **marks**. A mark is a plain
word that other systems ask about: "does this bearer carry `no_acts`?" The
list is closed. A sixth mark is a change to this document.

| Mark | Means | Obeyed by |
|------|-------|-----------|
| `no_acts` | The bearer may not begin an act | Hero actions for a hero; Creature behaviour for a creature. What becomes of an act that was still winding up is theirs to say |
| `no_spells` | The bearer may not begin a spell | Spells and schools, through Hero actions; Creature behaviour |
| `asleep` | The bearer notices nothing | Creature behaviour. On a hero it adds nothing to `no_acts`, which every kind with `asleep` must also carry |
| `afraid` | The bearer wants to be away from what frightened it | Creature behaviour. On a hero it does nothing by itself |
| `blind` | The bearer cannot see | Creature behaviour, for what a creature perceives. On a hero it does nothing by itself |

This system announces when a bearer gains a mark and when it loses one, once
for each change, however many conditions carry that mark. It never reaches
into another system to stop an act; it only answers the question.

**15. Barring acts: short, capped and never twice running.** A condition
with `no_acts` takes a hand out of the fight. Five limits keep that a price
and not a lock:

- It is always passing (rule 2).
- On a hero it is laid only when it rides on a reach, a shot or a burst
  (Hits, damage and defence, rule 6). Those are the blows the party's feet
  could have taken it out of, and the ones a creature winds up for. Asked
  for with no blow behind it, or on a direct strike, it is `refused` and
  reported, because the fault is in the asking system's data. A creature
  may be barred by any call: a hero's spell may name its target.
- On a hero its time is cut to `hero_bar_time_max` (8.0 s), after hold.
- When the last `no_acts` condition on a bearer ends, for any reason, the
  bearer is **steadied** for `bar_rest` (6.0 s on the world clock). A
  `no_acts` condition laid on a steadied bearer is not laid (rule 5). This
  holds for creatures as well, so the party cannot keep one helpless either.
  The answer `steadied` is told to the player on a creature as on a hero
  (rule 5): it is how the party learns why its daze did not take.
- Nor is one laid on a bearer that already carries a `no_acts` condition. It
  can be neither renewed, nor replaced by a stronger, nor joined by another
  kind. So the longest a bearer can be kept from acting is one dose, and
  after it comes a rest in which it cannot be barred again.

Hits, damage and defence does the same for staggers with its `stagger_rest`
(its rule 21). A stagger is not a condition and the two rests are counted
apart.

#### What ends a condition

**16. What ends a condition.** A condition ends in one of these ways and no
other. Ending takes off its modifiers, drops its marks and announces it with
the reason.

| Cause | Which conditions end | Reason |
|-------|----------------------|--------|
| Its time runs out | That one | `time` |
| A cure (rule 17) | Those the cure reaches | `cured` |
| The bearer takes harm | Every one on it that is "ended by harm" | `woken` |
| The bearer goes down (rule 18) | Passing ones on a hero; all on a creature | `down` |
| The party rests (rule 19) | Passing ones on every hero, and lasting ones "ended by rest" on every hero. Creatures are not rested | `rest` |
| The bearer is granted immunity (rule 7) | Those the immunity covers | `immune` |
| A system lifts it by name, for a staged moment or a test | The ones named | `lifted` |
| The bearer is gone: a creature unloaded, a party unbuilt | All of them, with no announcement | `gone` |

When one cause ends several conditions on a bearer, they end in the order
they were laid.

"Takes harm" means a hit in Hits, damage and defence's "strike resolved"
that took at least 1 from the bearer. A condition's own tick counts as harm
for the bearer's other conditions and not for itself. Nor does the blow a
condition rode in on end it: a blow may hurt a bearer and put it to sleep,
and the sleep begins after that blow has been resolved.

**17. Cures.** A system cures by calling **cure** with the bearer, a cure
word, a **reach** (the highest rank it can end; 3 if not given), its source
and a label.

- Every condition on the bearer with that cure word and a rank no higher
  than the reach ends.
- The answer lists what ended and what was **too strong** for this cure, so
  that the owner of the remedy can tell the player and decide whether the
  remedy was spent.
- A broader call ends by family: every `body` condition, every `mind`
  condition, or both, up to a reach. It is meant for a shrine's cleansing.
  A third ends every `boon`, for whatever is meant to strip them.
- A cure with nothing to end changes nothing and answers with an empty list.

Remedies, curing spells and shrines belong to other documents. This rule is
the one door they all use.

**18. Going down.** When a hero goes Down (Heroes and party, rule 9), every
passing condition on that hero ends, harm and boon alike. Lasting conditions
stay, and keep their modifiers, as Heroes and party keeps every modifier on
a Down hero. Nothing can be laid on a Down hero. A hero who is raised stands
up with the lasting conditions only, and is not steadied. Since every
`no_acts` kind is passing (rule 2), a hero is never Down, or raised, while
carrying `no_acts`: "mark lost" is announced as the hero goes Down.

Why: a hero raised in the middle of a fight should not be put straight back
down by the venom that was already there. In the first room a hero is
raised in the middle of a fight by a draught (Hero actions, rule 24a,
ruling R37 of 2026-12-12). The lasting ones stay because they
are the cost of the expedition, not of the fight.

When a creature dies, all its conditions end with it. Nothing can be laid on
a creature that has died, as on a Down hero: check 2 of rule 5 answers
`cannot bear`, with no fault and nothing told (ruling R97).

**19. Rest.** When Rest shrines, defeat and return announces that the party
has rested, every passing condition on every hero ends without a further
tick, and so does every lasting condition whose data says "ended by rest".
Whether a particular place of rest also cleanses what rest alone does not
end is that document's to say, by calling rule 17.

#### What the game tells

**20. Nothing is hidden.** For any bearer this system can list every
condition on it, with: its name and rank; the label of what laid it; what it
is doing in figures (each modifier's stat and value, the harm of its last
tick, its marks); the time left and the full time (as last set by laying,
replacing or renewing, rule 9); and what
would end it (its cure word's name, rest, harm).

- The list is in order of weight, heaviest first. Two of the same weight are
  in the order they were laid.
- It also gives the bearer's hold for each family, whether the bearer is
  steadied and for how much longer, and what the bearer is immune to.
- The hero sheet shows the whole list. How many the HUD shows on a plate,
  and what is shown above a creature, are for the HUD and for Combat
  presentation and feedback to say.

**21. Announcements.**

| Announcement | Carries |
|--------------|---------|
| Condition laid | Bearer, kind, rank, time, source, label |
| Condition renewed | Bearer, kind, rank, old and new time left |
| Condition replaced | Bearer, kind, old and new rank, time, source, label |
| Condition not laid | Bearer, kind, rank, and which of `slipped`, `immune`, `steadied` or `modifier refused`; for `modifier refused`, Heroes and party's reason |
| Condition ended | Bearer, kind, rank, reason |
| Condition ticked | Bearer, kind, harm taken, mana taken |
| Mark gained, mark lost | Bearer, mark |
| Face changed | Hero, old and new face (rule 22) |

Nothing is announced for `refused`, `cannot bear` or `weaker`, nor while a
party is being built (rule 25). A listener that answers an announcement with
a call of its own has that call run after the change in hand is complete, in
the order the calls were made, as in Heroes and party's rule 19. Read as
ADR-0006 Decision 7 settles it (2026-12-12): the call is held and runs at the
next drain point after the phase of the announcement, never inside the
announcing step (ruling R97).

**22. Faces.** The art bible says a hero's condition "is read from the face
before any number" and that portraits "change by swapping painted states"
(`design/art/art-bible.md`, Sections 5 and 9). This system asks for two
painted states beyond the four it already lists: **ailing**, for a hero with
any `body` condition, and **addled**, for a hero with any `mind` condition.
A hero with both shows the face of the heavier condition; on equal weight,
the face of the one laid first. A boon changes no face.

This system says which of the two a hero should show, or neither. How that
is weighed against the hurt and down faces is the HUD's to decide. It has
(its rule 11, 2026-12-12): down first, then the flinch of a blow, then
acting, then ailing or addled, then rest. Two
states, not one for each kind, because a portrait is the costliest picture
in the interface and the mark beside it already says which condition it is.

#### Housekeeping

**23. This system's stats, and its kind of harm.** At start-up this system
adds to Heroes and party's catalogue, once for heroes and once for creatures:

| Stat | What it does | A hero's base | Lowest to highest |
|------|-------------|---------------|-------------------|
| `hold_body` | Per cent taken off the time of a `body` condition | `hold_per_edge` (6) for each point of Grit edge | `hold_min` to `hold_max` (-50 to 75) |
| `hold_mind` | Per cent taken off the time of a `mind` condition | `hold_per_edge` (6) for each point of Spirit edge | `hold_min` to `hold_max` (-50 to 75) |

Both are tier 2 and whole numbers. A creature's bases are plain numbers in
Creature roster and threat reading's data, 0 unless stated.

It also adds one kind of harm to Hits, damage and defence's list (its rule
18): `venom`, which armour does not meet. With it comes the ward stat
`ward_venom`, base 0, for heroes and for creatures. A condition's ticks may
use any kind of harm in the game; `venom` is the one this document needs.

**24. Time and order.** Everything here is timed on the world clock.

- While the world is not Running no clock moves and no tick falls.
- In a frame, conditions are stepped bearer by bearer: the heroes in slot
  order, then the creatures in the order Creature roster and threat reading
  keeps them. On one bearer they are stepped in the order they were laid.
- Stepping one condition means: count its time down; issue every tick that
  has fallen due, in order; then, if its time is out, end it.
- If a long frame holds two ticks of one condition, both are issued.
- Times are compared with an allowance of 1 ms, so that rounding in the
  world clock never loses a tick: a tick is due when the time since the
  last tick is at least the tick less 0.001 s, and the time is out when the
  time left is 0.001 s or less. After a tick the count goes on from what is
  over, or from 0 if it fell a hair short.
- A condition laid during a frame does not count down in that frame.
- All of it happens before Heroes and party's end-of-frame count of who is
  still Standing (its rule 10).
- In the world frame, conditions are stepped after hero releases and
  creature strikes and before movement, the order Hero actions states for
  every system. Movement has an order of its own: bodies move, then shots
  in flight step and resolve, then landings are charged (a fall's harm);
  Heroes and party's count comes after all of it (Hits, damage and
  defence, rule 27). So a shot or a fall that harms a bearer in a frame
  comes after that frame's ticks.

**25. What is saved.** For each hero: every condition's kind, rank, time
left, full time, time since its last tick, source and label, and the order
it was laid in; and how long the hero is still steadied. Granted immunities
are not saved. The system that granted one grants it again when the party is
built.

- When a party is built from a save (Heroes and party, rule 20), each saved
  condition is put back with its modifiers, with nothing announced and
  nothing checked under rules 5 to 8.
- A saved condition whose kind the data no longer has is dropped and
  reported. What the player is told is Save and load's to say.
- A saved condition whose kind exists but whose modifiers Heroes and party
  refuses when it is put back (its rule 13; for example
  `max_modifiers_per_bearer` was lowered since the save) is dropped and
  reported in the same way. The hero's other conditions are put back,
  nothing is announced, and the build goes on (ADR-0018 Decision 9; ruling R99).
- Creatures' conditions are not saved by this system. If Creature population
  saves a creature, it may ask for the same record and hand it back.

**26. The roster.** These ten kinds are the starting data. The names are
working names for the writer. Figures are for mild, strong and dire.

| Kind | Family | Bearers | Holds | What it does | Marks | Also ended by | Cure word | Weight | Tier |
|------|--------|---------|-------|--------------|-------|---------------|-----------|--------|------|
| Poisoned | body | Both | 24 / 36 / 48 s | 1 / 2 / 4 `venom` harm every 3 s, on either bearer (rule 12) | | Rest | `venom` | 60 | MVP |
| Hobbled | body | Both | 6 / 9 / 12 s | Hero: the party's walking speed -20 / -30 / -40 %, stack key `hobbled`. Creature: `move_speed` -20 / -30 / -40 % | | Rest | `binding` | 50 | MVP |
| Dazed | mind | Both | 3 / 4 / 5 s | Nothing beyond its mark | `no_acts` | Rest | `daze` | 80 | MVP |
| Asleep | mind | Both | 8 / 12 / 16 s | Nothing beyond its marks | `no_acts`, `asleep` | Harm, rest | `sleep` | 85 | Vertical Slice |
| Afraid | mind | Both | 6 / 9 / 12 s | `keenness` -8 / -12 / -16, flat, on either bearer | `afraid` | Rest | `fright` | 55 | Vertical Slice |
| Weakened | body | Both | 20 / 30 / 40 s | Hero: Brawn -15 / -25 / -35 %. Creature: `might` -15 / -25 / -35 % | | Rest | `wasting` | 40 | Vertical Slice |
| Blinded | body | Both | 5 / 8 / 12 s | `keenness` -20 / -30 / -40, flat, on either bearer | `blind` | Rest | `blindness` | 65 | Vertical Slice |
| Hushed | mind | Both | 6 / 10 / 14 s | Nothing beyond its mark | `no_spells` | Rest | `hush` | 70 | Alpha |
| Fevered | body | Both | Lasting | `max_health` -10 / -20 / -30 %, on either bearer | | Nothing: a cure only | `fever` | 45 | Vertical Slice |
| Cursed | mind | Heroes | Lasting | Fortune -4 / -8 / -12, flat. Fortune is a hero's attribute, so Cursed lies on heroes only; a curse on a creature waits for 11 Spells and schools (ruling R47) | | Nothing: a cure only | `curse` | 35 | Alpha |

Every passing kind is also ended by its time, by a cure and by the bearer
going down. On a hero, Asleep is cut to 8 s by rule 15.

The Bearers column follows rule 2. Nine kinds are "both": what Dazed,
Asleep, Afraid, Blinded and Hushed do to a creature is Creature behaviour's
rule 38, and Poisoned's ticks and the modifiers of Hobbled, Afraid,
Weakened, Blinded and Fevered name stats a creature has (Creature roster and
threat reading, rule 3). Laying a kind on a bearer it is not for answers
`cannot bear` (rule 5, check 2). Decided 2026-12-12 after the second review
(ruling R47).

The combat room needs the first three. They are three different prices: one
on health over time, one on the feet, one on a hand. Which creature lays
which belongs to Creature roster and threat reading.

**27. Leaving an area.** A hero's conditions travel with the party. A
creature's conditions go with the creature: when it is unloaded they are
gone, and if it comes back from a save they are whatever rule 25 says. A
crossing that stops the world stops every clock here with it.

**Lenses.** What each role added before the rules were written:

- `game-designer`: the player's question about a condition is always the
  same four words: what, how bad, how long, what cures. Rules 3, 10, 17 and
  20 answer one each. The interesting choices are whether to spend a remedy
  or walk it off, and whether a creature that lays a dire condition is worth
  fighting at all. A condition that only shaves a figure is not worth a
  mark; the roster holds none of those.
- `systems-designer`: one instance of each kind, compared by rank, so that
  no stack can run away (rule 9); time worked out once (rule 8); no timer
  restarts (rules 9 and 12); a closed list of marks and of ways to end
  (rules 14 and 16); a fixed order in the frame (rule 24). Nothing multiplies
  a percentage by a percentage: hold shortens a time and wards lessen harm,
  and the two never meet.
- `ai-programmer`: marks are questions a creature's behaviour asks, not
  orders it is given, so a frightened creature can still be cornered. The
  steadied rest of rule 15 is there so that a party with two dazing heroes
  cannot hold a creature still for a whole fight, which would remove its
  tells and with them the game.
- `art-director`: two faces, not ten (rule 22). One mark for each kind,
  told apart by shape (Visual/Audio Requirements). A condition that could
  not be laid is shown as plainly as one that was (rule 7), in the way Hits,
  damage and defence shows immunity.

### States and Transitions

**1. One kind of condition on one bearer.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Absent | The start; or the condition ended (rule 16) | Rule 5 answers `laid` | The bearer does not carry this kind. Nothing is counted |
| Holding | Rule 5 answers `laid` | Any cause in rule 16 | Modifiers are on, marks are carried, the time counts down on the world clock if the kind is passing, ticks fall. A dose of the same rank may set the time back up (rule 9); it stays in this state |
| Holding, replaced | A stronger dose arrives (rule 9) | At once | The old modifiers come off and the new go on as one change; the rank, source, label and time become the new dose's. It is then Holding again. This is not an end and no "ended" is announced |

Every other attempt changes nothing: a weaker dose, a dose on an immune or
steadied bearer, a blow that glanced. A condition never goes from Holding to
a different rank except through "replaced", and never downward.

**2. A bearer and the `no_acts` mark.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Free | The start; or `bar_rest` has run out | A condition with `no_acts` is laid | The bearer may be barred |
| Barred | A condition with `no_acts` is laid | That condition ends, for any reason | The bearer carries `no_acts`. No other `no_acts` condition can be laid, renewed or put in its place (rule 15) |
| Steadied | The `no_acts` condition ends | `bar_rest` (6.0 s) passes on the world clock; or the hero goes Down and is raised | The bearer acts freely. A `no_acts` condition laid now answers `steadied` |

A bearer is in exactly one of the three. A hero who goes Down while Barred
loses the condition by rule 18, and stands up Free when raised.

**3. A tick timer.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Counting | A kind with ticks is laid | The condition ends | Counts world time since the last tick. When it reaches the kind's tick, the tick is issued and the count goes on from the remainder. It is never set back to nothing by a renewal or a replacement |

### Interactions with Other Systems

This system depends on three others and is used by many. "Rule" is the rule
above that the join rests on. Systems marked * are not listed against this
one in the systems index today (see Dependencies).

| System | Sends in | Takes out | Rule |
|--------|----------|-----------|------|
| 7 Heroes and party | "Hero down", "hero raised"; the final Grit and Spirit of each hero, as edge; the building step | Modifiers added and taken off; "change mana" for mana ticks; two stats added to its catalogue | 8, 11, 12, 18, 23, 25 |
| 9 Hits, damage and defence | "Strike resolved", with who took harm; the entry for a blow that a condition rode in on | A direct strike for each harm tick; one kind of harm, `venom`, and its ward stat | 6, 12, 16, 23 |
| 6 Game flow | The world clock, and whether the world is Running | Nothing | 10, 24 |
| 2 Party movement and camera | Nothing | A modifier on `party_walk_speed`, through Heroes and party | 13 |
| 8 Hero actions | Lays the condition a hero's blow carries, from the list of hits | `no_acts` and `no_spells` for a hero; "mark gained", "mark lost" | 5, 6, 14, 15 |
| 11 Spells and schools | Lays conditions from spells; cures; is expected to lay its lasting spells as boons | `no_spells`; the list for a bearer | 4, 5, 14, 17 |
| 12 Creature behaviour | Lays the condition a creature's blow carries; adds the creature's speed stat that Hobbled changes | All five marks for a creature; "mark gained", "mark lost" | 5, 6, 13, 14 |
| 13 Creature roster and threat reading | Each creature's immunities and its bases for the two hold stats; which creature lays which condition at which rank; the order of creatures | The list for a creature, to judge and to show its state | 7, 23, 24, 26 |
| 15 Rest shrines, defeat and return * | "The party has rested"; a cleansing, as a cure by family | Nothing | 17, 19 |
| 22 Items, equipment and inventory | Cures from remedies, with a reach; immunities from what is worn | Which conditions a cure ended and which were too strong | 7, 17 |
| 24 Attrition and supplies * | Nothing | Announcements, to count what an expedition has cost | 21 |
| 26 World state and object identity, 27 Save and load * | The building step from a save | The record of rule 25 | 25 |
| 29 Interface foundation | Nothing | Text keys in the `cond.` group | 2 |
| 30 HUD | Nothing | The list for each hero; which face to show; announcements | 20, 21, 22 |
| 31 Combat presentation and feedback | Nothing | Announcements, to show a condition landing, ticking, ending and being shrugged off, on heroes and on creatures (its rules 42 to 45) | 21 |
| 32 Hero menus | Nothing | The whole list for a hero, with every figure | 20 |
| 36 Sound playback and mix | Nothing | Nothing directly. This system plays nothing. The cues in Visual/Audio Requirements become definitions in the lists of 30 and 31, which ask for them when they hear this system's announcements | 21 |
| 47 Creature population * | A creature unloaded or loaded | The record of rule 25, if it saves creatures | 25, 27 |

Two joins need saying plainly.

- **Who lays a condition on a hit.** Not this system, and not Hits, damage
  and defence. The system that issued the strike reads the list of hits and
  calls rule 5 for each one, passing the hit along (the systems index,
  Circular Dependencies). Rule 6 is then applied here, in one place, so no
  acting system can forget it.
- **Open is not a condition.** Hits, damage and defence's "open" (its rule
  16) is a state that Creature behaviour sets. Whether a sleeping or a dazed
  creature is also open is Creature behaviour's to say. This system only
  answers which marks the creature carries.

## Formulas

Six formulas and one yardstick. This system rolls nothing, so every result
below can be worked out by the player from figures the hero sheet shows.
"Round" means to the nearest, halves upward. `floor` drops the fraction and
`ceil` goes up to the next whole number.

### 1. The base of a hero's hold

The hold_base formula is defined as:

`hold_base = hold_per_edge × edge`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| edge | int | -3–22 | calculated | Heroes and party's formula 2 on the hero's final Grit (for `hold_body`) or final Spirit (for `hold_mind`) |
| hold_per_edge | int | 3–8 | data file | Starting value 6. Per cent of hold for each point of edge |

**Output Range:** -24 to 176 as a base over the knob's safe range (-18 to
132 at the starting `hold_per_edge` of 6). The stat itself is then held between
-50 and 75 (rule 23), after any modifiers, by Heroes and party's formula 1.
A natural attribute of 50 gives 60. The cap of 75 is reached only with help
from modifiers.
**Example:** the first party (Heroes and party, rule 22):

| Hero | Grit | `hold_body` | Spirit | `hold_mind` |
|------|------|-------------|--------|-------------|
| Aldith, Warden | 16 | 6 | 12 | 0 |
| Corm, Hewer | 14 | 6 | 10 | 0 |
| Wenna, Outrider | 11 | 0 | 9 | -6 |
| Tobin, Scrivener | 9 | -6 | 13 | 0 |

New heroes differ little, as Heroes and party intends. The differences grow
with what the party finds (Pillar 3).

**Why a straight line and a cap:** a point of edge is worth the same 6 at
every level, which the player can learn once. The cap keeps the hardiest
hero from being untouchable by time alone: a quarter of every passing
condition always remains.

### 2. How long a condition holds

The condition_time formula is defined as:

`condition_time = max(min_condition_time, round_tenth(base_time × (1 - hold / 100)))`

and then, only for a hero and a kind that carries `no_acts`:

`condition_time = min(condition_time, hero_bar_time_max)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| base_time | float | 1.0–600.0 | data file | The kind's time for the rank laid, in seconds |
| hold | int | -50–75 | calculated | The bearer's final `hold_body` or `hold_mind`, by the kind's family. 0 for a boon |
| min_condition_time | float | 0.5–2.0 | data file | Starting value 1.0 s |
| hero_bar_time_max | float | 4.0–12.0 | data file | Starting value 8.0 s |

`round_tenth` rounds to the nearest tenth of a second, halves upward.

**Output Range:** at the starting knob values, 1.0 to 900.0 s (600 at a
hold of -50). Over the knobs' safe ranges, 0.5 to 1050.0 s (600 at a
`hold_min` of -75). For a hero under `no_acts`, `min_condition_time` to
`hero_bar_time_max`: 1.0 to 8.0 s at the starting values.
**Example:** Poisoned, strong (36 s). On Aldith, hold 6: 36 × 0.94 = 33.84,
so **33.8 s**. On Tobin, hold -6: 36 × 1.06 = 38.16, so **38.2 s**.
**At the boundaries:** Dazed, mild (3 s) at a hold of 75 is 0.75, which
rounds to 0.8 and is raised to **1.0 s**. Asleep, dire (16 s) on a hero with
hold 0 is cut to **8.0 s**; on a creature it stays 16.0 s. A lasting kind
has no `base_time` and this formula is not used.

### 3. What a passing condition costs

The total_harm formula is defined as:

`ticks = floor(condition_time / tick)`

`tick_harm = max(1, round(harm × (1 - ward / 100)))`

`total_harm = ticks × tick_harm`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| condition_time | float | 0.5–1050.0 | calculated | Formula 2 |
| tick | float | 1.0–30.0 | data file | The kind's seconds between ticks. Starting value 3.0 |
| harm | int | 1–99 | data file | The kind's harm a tick for the rank. A kind with 0 has no harm ticks and issues no strike |
| ward | int | -100–90 | calculated | The bearer's ward against the kind of harm (Hits, damage and defence, rule 18) |

`tick_harm` is not a second rule for harm. It is Hits, damage and defence's
formula 5 for a direct strike with a fixed amount, no might, no roll for
quality and armour ignored, written out so that the total can be seen here.
If the two ever differ, that document is right.

**Output Range:** `ticks` 0 to 1050 (900 at the starting knob values).
`ticks` is counted with rule 24's allowance of 1 ms, so a time that is a
whole number of ticks gives that whole number. `tick_harm` 1 to 198 (198 at
a harm of 99 and a ward of -100; 99 at a ward of 0). `total_harm` is the most a full dose can take; a cure, rest or going
down makes it less.
**Example:** Poisoned on two of the first party, wards 0, tick 3 s:

| Rank | Harm a tick | Aldith: time, ticks, total | Share of her 108 | Tobin: time, ticks, total | Share of his 36 |
|------|-------------|----------------------------|------------------|---------------------------|-----------------|
| Mild | 1 | 22.6 s, 7, **7** | 6% | 25.4 s, 8, **8** | 22% |
| Strong | 2 | 33.8 s, 11, **22** | 20% | 38.2 s, 12, **24** | 67% |
| Dire | 4 | 45.1 s, 15, **60** | 56% | 50.9 s, 16, **64** | More than all of it |

Read against Hits, damage and defence's yardsticks: a mild poison is one
light blow on the Scrivener, spread over 25 seconds. A strong one is a heavy
blow, spread over 38. A dire one is "too strong for now": Tobin is Down
before it is spent unless it is cured or he is healed through it.
**At the boundaries:** a time shorter than one tick gives 0 ticks and no
harm at all: the condition shows, does nothing and ends. A ward of 90 on a
harm of 4 gives round(0.4) = 0, raised to **1**.

### 4. A dose of the same rank

The renewed_time formula is defined as:

`renewed_time = max(time_left, dose_time)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| time_left | float | 0.001–1050.0 | calculated | What the condition had left when the new dose came |
| dose_time | float | 0.5–1050.0 | calculated | Formula 2 for the new dose, with the bearer's hold as it is now |

**Output Range:** 0.5 to 1050.0 s (1.0 to 900.0 at the starting knob
values). Never more than the longest single dose this condition has had,
and never less than what was left. The condition's `full_time` becomes
`renewed_time` (rule 9), so the time left is then the full time.
**Example:** Aldith is Poisoned, strong, with 5.0 s left, and is bitten
again at strong. The new dose is 33.8 s. The time left becomes **33.8 s**.
Bitten once more a second later, it becomes max(32.8, 33.8) = 33.8 s again.
The tick timer is not touched either time.

A dose of a lower rank changes nothing. A dose of a higher rank replaces the
condition and the time left becomes `dose_time` for the new rank (rule 9).

### 5. Whether a cure reaches

The cure_reaches formula is defined as:

`cure_reaches = (cure_word == kind_cure_word) and (rank <= reach)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| cure_word | text | A word in the data | data file | From the remedy, spell or shrine that cures |
| kind_cure_word | text | A word in the data | data file | From the kind's row |
| rank | int | 1–3 | calculated | The rank of the condition on the bearer |
| reach | int | 1–3 | data file | The highest rank this cure can end. 3 when not given |

**Output Range:** yes or no. For a cure by family the first test is "the
kind's family is the one named" instead.
**Example:** a common antidote has the word `venom` and a reach of 2. It
ends Poisoned at mild or strong. Against Poisoned at dire it answers "too
strong" and the poison goes on.

### 6. The steps of a condition's clock

The clock_steps_left formula is defined as:

`clock_steps_left = ceil(clock_steps × time_left / full_time)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| time_left | float | 0.001–1050.0 | calculated | The condition's time left. Never more than `full_time` |
| full_time | float | 0.5–1050.0 | calculated | The time the clock was last set to: formula 2 at laying or replacing, `renewed_time` (formula 4) at renewal |
| clock_steps | int | 2–8 | data file | Starting value 4. The art bible allows "at most four discrete steps" for a state change |

**Output Range:** 1 to `clock_steps` while the condition holds. It is never
0, because at 0 the condition has ended, and never above `clock_steps`,
because `time_left` never exceeds `full_time`.
**Example:** 33.8 s full, 20.0 s left: ceil(4 × 0.592) = **3** of 4. A
renewal sets `full_time` to `renewed_time`, the time actually kept, so the
mark goes back to 4 of 4. When the time left was the larger (hold rose since
the first dose: 37.2 s left against a new dose of 33.8 s), the full time
becomes 37.2 s and the mark is 4 of 4, not 5. A lasting condition has no clock and shows none.

This is the one figure here that exists for display. It is in this document
so that the HUD, Hero menus and Combat presentation all show the same steps.

### Yardstick: how much of the time a bearer can be barred

Not a formula that the game works out. It shows what rule 15 allows at the
worst, so that Creature roster and threat reading and Spells and schools
start from the same picture.

`barred_share_max = bar_time / (bar_time + bar_rest)`

| Case | `bar_time` | `bar_rest` | Share of the time barred, at worst |
|------|-----------|------------|-------------------------------------|
| A hero dazed again the moment each rest ends (dire, 5 s) | 5.0 | 6.0 | 45% |
| A hero put to sleep again each time, and never woken (8 s cap) | 8.0 | 6.0 | 57% |
| A creature dazed by the party at every chance (dire, 5 s) | 5.0 | 6.0 | 45% |

The table is worked at the starting values. Over the knobs' safe ranges the
worst case is `hero_bar_time_max` 12.0 s with `bar_rest` 3.0 s: 12.0 / 15.0,
80% of the time barred. A hero at `hold_mind` -50 (`hold_min`) dazed at dire
holds it for 5.0 × 1.5 = 7.5 s (formula 2), so 7.5 / 13.5, 56%. On the
creature side, Creature roster and threat reading's rule 14 allows one
creature in a pack with a blow that bars acts, with a rest of at least 8 s.

A hero is one of four, so the worst case for the party's hands as a whole is
far lower unless four creatures are doing it at once. That worst case is for
Creature roster and threat reading to rule out by how many of a pack may
carry such a blow.

### Loops

- **Poison, then fewer standing, then more blows each.** A tick can put a
  hero Down, and Hits, damage and defence's loop then sends the same blows
  onto those who are left. Damped three ways: going Down ends the hero's
  passing conditions (rule 18), doses never add up (rule 9), and a cure ends
  it at any moment.
- **Hobbled, then slower to leave, then more blows, then more conditions.**
  Damped by the stack key (two hobbled heroes are no slower than one), by
  short times and by `walk_speed_min`.
- **Keeping a creature barred.** Damped by `bar_rest`.
- Nothing here makes a stat grow from carrying or laying conditions.

## Edge Cases

Each case names its condition and its exact outcome.

**Laying**

- **If a condition is laid on a hero who is Down**: the answer is `cannot
  bear` and nothing is laid or told. The same for a dead creature and for an
  untouchable receiver.
- **If a kind that is for creatures only is laid on a hero**, or the other
  way round: `cannot bear`. In the roster, Cursed is for heroes only (rule
  26), so Cursed laid on a creature answers `cannot bear`.
- **If Heroes and party refuses one of a kind's modifiers** (the bearer's
  list is full, or it does not have the stat): the condition is not laid
  and none of its modifiers stays on; the answer is `modifier refused`, and
  "condition not laid" is announced with Heroes and party's reason (rules 5
  and 11). If the dose would have replaced a weaker one, the weaker one goes
  on as it was.
- **If one blow should lay two kinds**: the acting system makes two calls.
  Each is judged by itself, in the order called.
- **If a blow falls on all four heroes and glances off one**: that hero's
  call answers `slipped`; the other three are laid. Each hero is a separate
  bearer.
- **If the blow that carried the condition was telling**: it is laid at the
  rank asked for and for the usual time. A telling blow adds nothing here.
- **If the blow that carried it took the bearer down**: `cannot bear`, by
  check 2 of rule 5, and nothing is told. Nothing is laid on the fallen.
- **If the bearer is laid a condition and goes down later in the same
  frame**: it is laid and announced, then ended with `down` and announced,
  in that order.
- **If a mild dose and a dire dose of one kind arrive in the same frame,
  mild first**: the mild is laid, then replaced by the dire. Two
  announcements. Dire first: the mild answers `weaker` and nothing more
  happens.
- **If the bearer already carries `max_conditions_per_bearer` (12)**: a new
  kind is `refused` and reported. Renewing or replacing a kind it already
  carries is still allowed. With a roster of ten this cannot happen today.
- **If a kind with `no_acts` is laid on a hero with no blow behind it, or
  on a direct strike**: `refused`, and reported as a fault in the data of
  the system that asked (rule 15). On a creature the same call is judged as
  any other.
- **If a blow that does harm also lays Asleep**: the sleeper is not woken
  by that blow (rule 16). The next harm wakes it.
- **If a sleeper is struck more than once in the same step** (two heroes'
  releases in one frame against one sleeping creature, or two creatures'
  blows in one frame against a sleeping hero): the blows are simultaneous.
  Each finds the sleeper asleep, and the sleeper wakes with `woken` at that
  step's drain, after all of them (rule 16; ADR-0006 Decision 7; ruling R97).
- **If a hero carries Dazed and is laid Asleep**: `steadied`. A bearer under
  one `no_acts` condition cannot be given another of any kind (rule 15).
- **If a condition with no blow behind it is laid on an immune bearer**:
  `immune`, and "not laid" is announced, so that the player sees the gas or
  the gaze do nothing to it.

**Time and hold**

- **If the bearer's hold changes while a condition runs** (an amulet put on,
  Grit raised): the time left does not change. The next dose uses the new
  hold.
- **If formula 2 gives less than `min_condition_time`**: the time is
  `min_condition_time`. A condition that is laid always shows for at least
  that long.
- **If the time is shorter than one tick**: the condition holds and shows,
  no tick falls, and it ends. A hardy enough bearer can shrug off a weak
  poison without losing a point.
- **If the time runs out in the same frame as a tick falls due**: the tick
  is issued first, then the condition ends.
- **If the world is stopped, for a menu, a notice or a staged moment**: no
  clock moves and no tick falls, however long it lasts. Game flow's AC-06
  tests exactly this.

**Ticks**

- **If a tick takes a hero Down**: Heroes and party announces it; rule 18
  then ends that hero's passing conditions, the one that ticked among them.
  No further tick falls on that hero in that frame.
- **If the bearer is immune to the kind of harm a tick does** (Hits, damage
  and defence, rule 18): the tick lands for 0, "ticked" is announced with 0,
  and the condition runs on. At start-up a creature that is immune to a kind
  of harm but not to a condition that ticks with it is reported as a
  warning, because that is almost always a mistake in the data.
- **If a mana tick falls on a hero with no mana**: Heroes and party applies
  0. "Ticked" is announced with 0 taken. Nothing else happens.
- **If a condition that is "ended by harm" also has harm ticks of its own**:
  its own ticks do not end it. Another condition's tick does.
- **If a sleeping bearer is shoved by a strike that does no harm** (a harm
  of 0): it is not woken. Only harm of 1 or more wakes.
- **If a sleeping bearer takes a blow it is immune to**: it is not woken.
- **If a kind names a kind of harm the game does not have**: the row is
  refused at start-up and reported.

**Barring acts**

- **If a hero is barred half-way through a wind-up**: this system announces
  "mark gained" and nothing more. What happens to the act belongs to Hero
  actions.
- **If all four heroes are barred at once**: the party can still walk, turn
  and look (rule 13). Which hero is "up" while none can act belongs to Hero
  actions.
- **If a barred hero goes Down and is raised**: the hero stands up neither
  barred nor steadied.
- **If the game is saved while a bearer is steadied**: the time still to
  run is saved and goes on after loading (rule 25).
- **If the player lets a hero take a mild Dazed on purpose, so as to be
  steadied when something worse is thrown**: it works. It costs three
  seconds of that hand and is hard to arrange. It is accepted, not
  prevented.

**Movement**

- **If two heroes are Hobbled at different ranks**: both modifiers share the
  stack key, so only the larger penalty counts (Heroes and party, rule 15).
  When the worse one ends, the lesser one counts until it ends too.
- **If a Hobbled hero goes Down**: the condition ends by rule 18 and its
  modifier comes off the party's speed at once.
- **If slowing from several sources would take the party below
  `walk_speed_min`**: the stat is held at `walk_speed_min` by its own limits.
  This system does nothing extra.

**Ending and curing**

- **If a cure's reach is lower than the condition's rank**: the condition
  goes on, and the answer lists it as too strong. Whether the remedy was
  used up is its owner's to say.
- **If a cure is used on a bearer that has nothing it reaches**: nothing
  changes, nothing is announced, and the answer is an empty list.
- **If a Down hero is cured of a lasting condition**: it ends. Curing is
  allowed on a Down hero; laying is not.
- **If an immunity is granted to a bearer that carries what it covers**:
  those conditions end with the reason `immune`.
- **If an immunity is withdrawn**: nothing comes back. The condition has
  ended and would have to be laid again.
- **If the party rests while a hero is Down**: that hero's lasting
  conditions that are "ended by rest" end like anyone's. Passing ones had
  already ended when the hero went Down.
- **If a creature dies carrying conditions**: each is ended with the reason
  `down` and announced, so that its marks can be cleared from the screen.
- **If a creature is unloaded with its area**: its conditions are dropped
  with nothing announced.

**Saving and data**

- **If the game is saved and loaded in the middle of a condition**: it comes
  back with the same rank, time left and time since its last tick. Its
  modifiers are put back during building and nothing is announced. The HUD
  reads the list after "party ready".
- **If a save holds a kind the data no longer has**: that condition is
  dropped and reported.
- **If a saved condition's modifiers are refused when it is put back**:
  that condition is dropped and reported; the hero's other conditions are
  put back, nothing is announced, and the build goes on (rule 25).
- **If the data for a kind has changed since the save**: the new figures
  apply from the next tick. A saved time left longer than its saved full
  time is cut to the full time (formula 6).
- **If a kind has no words for its name**: the key is shown in brackets, as
  Interface foundation's rule 34 says, and the gap is reported.
- **If two rows share an id**: the second is refused at start-up and
  reported.
- **If a lasting kind is given ticks, a kind has `asleep` without
  `no_acts`, or a `no_acts` kind is lasting**: the row is refused at
  start-up and reported.

**Strategies that were looked for**

- **A pack keeping one hero poisoned for ever**: possible while the pack
  keeps landing clean blows, and no worse than one dose at a time (rule 9).
  The answer is to leave or to kill them, which is the game.
- **The party keeping one creature asleep and striking it awake**: each
  cycle costs the party whatever the sleep costs to cast, and `bar_rest`
  puts six seconds between cycles. Whether a sleeping creature is open to a
  telling blow is Creature behaviour's to say, and it should say so with
  this loop in mind.
- **Curing from a menu while the world is stopped**: allowed here. What it
  costs is Hero actions' to say; Game flow already carries this as a
  standing concern.

## Dependencies

The systems index lists five systems this one depends on (row 10: 7, 9 and
6, and softly 2 and 29) and eight that depend on it (rows 8, 11, 12, 13, 22,
30, 31 and 32). Rows marked *proposed* are not in the index and are for the
next mapping pass to take or refuse.

| System | Direction | Nature |
|--------|-----------|--------|
| 7 Heroes and party | This depends on it | Hard. Modifiers and how they combine, the mana pool, Standing and Down, edge, the building step (`design/gdd/heroes-and-party.md`, rules 6, 8, 9, 13 to 16, 20). |
| 9 Hits, damage and defence | This depends on it | Hard. Receivers, direct strikes, the list of hits, kinds of harm and wards (`design/gdd/hits-damage-and-defence.md`, rules 2, 10, 15, 18, 26). |
| 6 Game flow | This depends on it | Hard. Every clock here is the world clock (`design/gdd/game-flow.md`, rule 5). The index lists it. |
| 2 Party movement and camera | This depends on it | Soft. Hobbled changes `party_walk_speed`, whose floor is that document's (`design/gdd/party-movement-and-camera.md`, rule 5). That document already lists this relation. |
| 29 Interface foundation | This depends on it | Soft. Names and descriptions come from its `cond.` keys; marks are pieces of its kit (`design/gdd/interface-foundation.md`, rules 6 and 32). The index lists it. |
| 36 Sound playback and mix | Neither depends on the other | This system plays nothing. Its cues are requirements that 30 and 31 turn into definitions and ask for, as that document says of every system that makes sound (`design/gdd/sound-playback-and-mix.md`, rules 5, 20 and 21). |
| 8 Hero actions | It depends on this | Hard. Lays the conditions heroes' blows carry; obeys `no_acts` and `no_spells`; owns what a remedy used in a fight costs. Its document (2026-12-12): gaining `no_acts` breaks an act in its wind-up or hold; with all four barred nobody is up; a use from a menu costs 2.0 s of hand (`design/gdd/hero-actions.md`, rules 18, 20, 21 and 24). |
| 11 Spells and schools | It depends on this | Hard. Lays and cures by spell. Expected to lay its lasting spells as boons (see Open Questions). |
| 12 Creature behaviour | It depends on this | Hard. Lays the conditions creatures' blows carry; obeys all five marks for creatures; adds the speed stat that Hobbled changes (`design/gdd/creature-behaviour.md`, rules 21, 33 and 38). |
| 13 Creature roster and threat reading | It depends on this | Hard. Holds each creature's immunities and hold; says which creature lays what (`design/gdd/creature-roster-and-threat-reading.md`, rules 14, 20 and 25). |
| 22 Items, equipment and inventory | It depends on this | Hard. Remedies cure through rule 17; worn things grant immunities and add to hold. |
| 30 HUD | It depends on this | Hard. Shows the marks and the face on each hero plate, and a creature's marks on its read (`design/gdd/hud.md`, rules 11, 22, 27 and 30). |
| 32 Hero menus | It depends on this | Hard. Shows the whole list with its figures. |
| 15 Rest shrines, defeat and return | It depends on this | Soft. Rest ends conditions by rule 19; a cleansing uses rule 17. *Proposed.* |
| 24 Attrition and supplies | It depends on this | Soft. Counts what conditions cost an expedition. *Proposed.* |
| 26 World state and object identity, 27 Save and load | They depend on this | Soft. The record of rule 25. Covered by the index's rule that every system's document says what it saves. |
| 31 Combat presentation and feedback | It depends on this | Hard. Shows conditions landing, ticking, ending and being shrugged off (`design/gdd/combat-presentation-and-feedback.md`, rules 42 to 46). |
| 47 Creature population | It depends on this | Soft. May save a creature's conditions; drops them on unloading. *Proposed.* |

Matching lines were added on 2026-12-12 to the three written documents this
one depends on (Heroes and party, Hits, damage and defence, Party movement
and camera), each of which already named this system as "not yet written".

## Tuning Knobs

Every value is in a data file. None is fixed in code. "Design" values shape
how the game plays; "Limit" values only guard against mistakes.

**The system's own values**

| Knob | Starting value | Safe range | Too high | Too low |
|------|----------------|------------|----------|---------|
| `hold_per_edge` (Design) | 6 | 3–8 | A hero with high Grit or Spirit shrugs most passing conditions; at 8 a natural attribute of 50 reaches the cap by itself | Grit and Spirit stop mattering against conditions. Works together with `hold_max` |
| `hold_max` (Design) | 75 | 60–90 | Nothing passing can touch a specialised hero | Building for Grit or Spirit stops paying early. Works together with `hold_per_edge` |
| `hold_min` (Design) | -50 | -75–-25 | A weakness barely shows | A cursed or frail bearer carries conditions for twice their time |
| `min_condition_time` (Design) | 1.0 s | 0.5–2.0 | High hold stops shortening short conditions | A mark flickers on and off too fast to read |
| `hero_bar_time_max` (Design) | 8.0 s | 4.0–12.0 | One hand is gone for most of a fight. See the yardstick in Formulas | Asleep on a hero is no different from Dazed. Works together with `bar_rest` |
| `bar_rest` (Design) | 6.0 s | 3.0–12.0 | Barring conditions hardly ever land, on either side | A bearer can be barred again almost at once. Works together with `hero_bar_time_max` |
| `tick_default` (Design) | 3.0 s | 1.0–6.0 | Harm comes in rare lumps, and hold shortens it in big steps | A stream of small numbers; many strikes a second in a big fight |
| `clock_steps` (Design) | 4 | 2–8 | Above 4 breaks the art bible's "at most four discrete steps" and needs that document changed first | The player cannot tell half left from nearly none |
| `max_conditions_per_bearer` (Limit) | 12 | 8–24 | A mistake that lays kinds without end is caught later | A real bearer could be refused; the roster is ten kinds |
| `max_condition_modifiers` (Limit) | 6 | 4–8 | One condition can fill a bearer's modifier list | A kind that needs rows for heroes and for creatures runs out |

**The roster's figures.** Each kind's row in rule 26 is data. These are the
ranges to stay inside when tuning it.

| Kind | Figures | Safe range | What the range protects |
|------|---------|------------|-------------------------|
| Poisoned | 24 / 36 / 48 s; 1 / 2 / 4 a tick | Times 15–90 s; harm 1–8 | A dire dose should cost a front hero about half their health and a frail hero all of it (formula 3). Above 8 a tick it outpaces a creature's blows and stops reading as a slow harm |
| Hobbled | 6 / 9 / 12 s; -20 / -30 / -40 % | Times 3–20 s; -10 to -50 % | At -50 % the party walks at 2.5 m/s, still above `walk_speed_min`. Longer than 20 s it is a chore, not a threat |
| Dazed | 3 / 4 / 5 s | 2–6 s | Long enough to lose one act, never long enough to lose the fight |
| Asleep | 8 / 12 / 16 s | 6–30 s | Only creatures feel the upper ranks; heroes are cut to `hero_bar_time_max` |
| Afraid | 6 / 9 / 12 s; `keenness` -8 / -12 / -16 | Times 4–20 s; -4 to -24 | At -5 no blow is telling; at -20 two blows in five glance (Hits, damage and defence, rule 15) |
| Weakened | 20 / 30 / 40 s; -15 / -25 / -35 % | Times 10–60 s; -10 to -50 % | Heroes and party's own example uses -25 % |
| Blinded | 5 / 8 / 12 s; `keenness` -20 / -30 / -40 | Times 3–15 s; -10 to -40 | Hits, damage and defence holds the lean at -40, so more is wasted |
| Hushed | 6 / 10 / 14 s | 4–20 s | A caster with nothing else to do should not sit out a whole fight |
| Fevered | Lasting; `max_health` -10 / -20 / -30 % | -5 to -40 % | Must be felt on the walk home without making it hopeless |
| Cursed | Lasting; Fortune -4 / -8 / -12 | -2 to -16 | Each 4 points is one point of edge, which is 2 on the lean of every blow |

A kind's **weight** only orders the list. Change it freely. Keep `no_acts`
kinds heaviest, so that the mark the player most needs is shown first.

**Values owned elsewhere that change how this system plays.** They are not
copied here.

| Value | Owner | What it does here |
|-------|-------|-------------------|
| `glance_line` (20) | Hits, damage and defence | How often a blow glances, and so how often the condition on it is slipped (rule 6) |
| `lean_per_edge` (4) | Hits, damage and defence | How much Quickness helps a hero slip a blow and what rides on it |
| `ward_min`, `ward_max` | Hits, damage and defence | The limits of `ward_venom` |
| `walk_speed_min` (1.5 m/s) | Party movement and camera | The floor under every slowing condition |
| `attr_step` (4), `attr_baseline` (10) | Heroes and party | How much Grit or Spirit makes one point of edge, and so 6 of hold |
| `stagger_rest` (1.5 s) | Hits, damage and defence | The matching rest for staggers. Counted apart from `bar_rest` |

## Visual/Audio Requirements

Required: this is a `Gameplay` system and the player reads its events to
play. The `art-director` lens was applied from the art bible's Sections 3, 4,
5 and 7 (`design/art/art-bible.md`). What follows is what must be shown and
heard, not how the HUD lays it out.

**Principles that apply**

- *Shape before colour* (Section 4, colourblind safety): every kind has its
  own mark, told from the others by outline alone. Rank is shown by count,
  one to three pips, never by tone. Harm and boon are told apart by the
  frame the mark sits in, not by red and green.
- *Marks are flat stencils* (Section 7, Iconography): one colour, drawn on
  the 16-unit grid, legible as a filled shape at 24 px. No mark is drawn
  over the world (31's rule 42).
- *Portraits swap painted states* (Section 5): the two new faces are whole
  painted states. Nothing on a face animates.
- *The interface steps* (Section 7, Motion): a mark appears in one frame and
  goes in one frame. Its clock empties in `clock_steps` steps (formula 6).
  No fade, no pulse that eases.
- *No regrading of a place* (Section 2): a condition never tints the screen,
  blurs it or darkens its edges. A blinded hero's world looks as it did; the
  price is in the blows. This is a choice, and it is listed in Open
  Questions because some players expect the other.

**Events**

| Event | Seen | Heard | Priority |
|-------|------|-------|----------|
| A condition is laid on a hero | The mark appears on the hero's plate with its pips, in the same frame; the portrait swaps to ailing or addled if rule 22 says so; the message line names it and what laid it ("Tobin is poisoned: marsh adder's bite") | A cue for the kind. The three MVP kinds each have their own; the rest share one for `body` and one for `mind` | High. It is a warning |
| A condition is laid on a creature | No mark and no plate above a creature. Each kind shows on the creature's body (Poisoned drips, Hobbled limps, Dazed sways), and the mark stands on the HUD's read tag while the creature is looked at. *Changed 2026-12-12 by 31's rule 42* | The same cue, placed at the creature | High |
| A condition is not laid: slipped | Nothing more than the glancing blow's own mark (Hits, damage and defence) | Nothing more | Low |
| A condition is not laid: immune | A "shrugged off" mark at the bearer, the same shape as Hits, damage and defence's immunity mark | A dull, short refusal cue | High. The player must learn it |
| A condition is not laid: steadied | On a creature, a flat pale puff at it; on a hero, a message from the HUD. It must be shown on a creature as on a hero (rule 15). *Changed 2026-12-12 by 31's rule 43* | A short firm cue | Medium |
| A condition is not laid: `modifier refused` | Nothing. It is noted for the team, not shown: it means a full bearer or a fault in data, not something the player did (HUD, the message line; Combat presentation and feedback, rule 43; ruling R47) | Nothing | None |
| A tick | The mark does not change: a mark changes only when this system announces a change to it (HUD, rule 27). On a hero the health tube falls, which is the HUD's. On a creature a tick adds nothing to be seen; its drip keeps its own timer (Combat presentation and feedback, rule 44). *Changed 2026-12-12 by ruling R31* | `cond.tick`, or `cond.tick.hero` on a hero (31's rule 44): a soft cue of harm taken, quieter than a blow and never louder at dire. It is not a warning and is never the laying cue again: Sound playback and mix's rule 20 allows no warning that repeats on a timer. Combat presentation and feedback may leave it out | Medium |
| The clock loses a step | The mark's fill drops one step of `clock_steps` | Nothing | Low |
| A condition is renewed or replaced | The clock goes back to full; on replacement the pips change (HUD, rule 27) | Nothing. The laying cue plays on "condition laid" only (31's rules 42 and 45). *Changed 2026-12-12 by ruling R31* | Medium |
| A condition ends by time, rest or harm | The mark is gone in one frame; the portrait swaps back | A short release cue | Medium |
| A condition is cured | The same, with a curing effect that belongs to the remedy or spell | The remedy's or the spell's own cue | Medium |
| A cure was too strong for | The mark stays as it was: no mark jolts or steps (HUD, rules 27 and 37); the message line says the remedy was not strong enough. *Changed 2026-12-12 by ruling R31* | The refusal cue | High |
| A bearer gains `no_acts` | On a hero, the HUD's strap, the kit's barred mark, lies across the seat for as long as the mark is carried; the look under it goes on changing with the hand's clock, and nothing goes hollow (HUD, rule 22). On a creature, a held pose that belongs to Creature behaviour. *Changed 2026-12-12 by ruling R31* | Part of the laying cue | High |
| A bearer is steadied | No mark on a hero's plate, whose two places are kept for what the hero bears, and none above a creature. The HUD's read tag carries a "steadied" pin while a steadied creature is looked at, and the hero menus say how long a hero is still steadied. *Changed 2026-12-12 by 31's rule 43* | Nothing | Low |

**What must be made**

| Asset | Count | Notes |
|-------|-------|-------|
| Condition marks | 10, one for each kind in the roster | On the 16-unit mark grid. Three for the MVP: Poisoned, Hobbled, Dazed |
| Rank pips | 1 shape, shown one to three times | |
| Harm frame and boon frame | 2 | The boon frame waits for Spells and schools |
| "Shrugged off" and "steadied" marks | 2 | The first is shared with Hits, damage and defence |
| Portrait states | 2 more for each hero portrait: ailing, addled | Added to the art bible's minimum set of rest, acting, hurt and down. For the first party that is 8 paintings |
| Creature effects | 2: `body` and `mind` | A few sprites, period technique, no more than 8 on screen for one creature |
| Sound cues | 3 for the MVP kinds, 2 shared laying cues, 1 tick for each kind with ticks (1 today), 1 release, 1 refusal, 1 steadied | Written 2026-12-12 in 31's rule 46, as `cond.*`. Definitions for 30 and 31 to write: in the Interface group for a hero's cues and the Effects group for a creature's (Sound playback and mix, rule 3). A cue for a condition laid on a hero is a Tell, and its visible equivalent is the mark on the plate (its rules 5 and 21) |

> **Asset Spec flag.** These rows are requirements, not specifications. Run
> `/asset-spec system:conditions` after the art bible is approved to turn
> them into per-asset specs.

## Game Feel

Required: a `Gameplay` system. The player does not operate this system with
a button. Its feel is the feel of being told something in time to act on it.

### Feel Reference

A condition should land the way a good status ailment lands in the action
role-playing games the owner has named as structure for this one: the player
notices the instant it takes hold, can see at a glance how long is left, and
is never unsure whether it has ended. What is not wanted is the older habit
of this genre, where a small icon changes somewhere and the player finds out
a minute later why a hero has stopped acting.

### Input Responsiveness

| Action | Target | Notes |
|--------|--------|-------|
| A blow lands and its condition shows | The same frame as the blow's own mark; for a shot, one frame later (Hits, damage and defence, rule 26) | Rule 5 is answered inside the acting system's handling of the hit |
| A remedy is used and the condition's mark is gone | The same frame the cure is called | What the use of the remedy costs in time is Hero actions' |
| A barred hero is picked or asked to act | Refused in the same frame, with Interface foundation's refusal cue | Hero actions owns the refusal; this system only answers the mark |

### Animation Feel Targets

| Moment | Target | Why |
|--------|--------|-----|
| The mark appearing | 1 frame, with no grow or fade | The interface steps |
| The portrait swap | 1 frame, the same frame as the mark | Face and mark must never disagree |
| A tick on the mark | No change to the mark; the tube falls (HUD, rules 27 and 37). *Changed 2026-12-12 by ruling R31* | The HUD's only movements are the knock, the reel, the jolt and the shield's step |
| A clock step | 1 frame | |
| The creature effect | As laid, and then every `cond_fx_period` (1.5 s) on the world clock, as Combat presentation and feedback's rule 42 gives it for Poisoned; Hobbled and Dazed are held offsets and poses (the same rule). *Changed 2026-12-12 by ruling R31* | It must not look like a wind-up. Creature behaviour's tells come first |

### Impact Moments

| Moment | What sells it |
|--------|---------------|
| A hero is dazed out of a wind-up | The strap lies across the seat in the frame the wind-up fill stops, and the shape under it shows the broken act (HUD, rules 19 and 22). The sound is the daze cue over the broken act's cue. *Changed 2026-12-12 by ruling R31* |
| A dire condition lands | Three pips where the player has only ever seen one. No bigger effect: the count is the alarm |
| The last tick of a poison | The release cue. The player should hear that it is over without looking |
| A cure | Mark gone, face back, in one frame. Relief is instant |

### Weight and Responsiveness Profile

- **Weight**: light on the screen, heavy in consequence. One mark, one face,
  one sound.
- **Player control**: none over the clock; full over the answer (cure, rest,
  leave, fight on).
- **Snap**: everything is instant or stepped. Nothing eases.
- **Failure texture**: when a condition takes a hero down, the player
  should be able to say which one, who laid it and what would have cured
  it. If they cannot, this system has failed.

### Feel Acceptance Criteria

These are playtest questions, not automated tests.

- After 15 minutes in the combat room, a tester asked "which of your heroes
  is poisoned, and about how long is left?" answers correctly without
  opening a menu, in at least 4 of 5 tries.
- A tester who has been dazed three times can say what dazed them and can
  point to the tell that came before it.
- No tester describes a condition as "random".
- A tester who is hobbled says they were slowed, not that the controls
  stopped answering.
- On a controller and on mouse and keyboard, the share of correct answers
  to the first question differs by no more than one in five.

## UI Requirements

This system draws nothing. It supplies what these screens show.

| Information | Display Location | Update Frequency | Condition |
|-------------|------------------|------------------|-----------|
| Each hero's conditions as marks with pips and a stepped clock, heaviest first | The hero's plate (30 HUD decides how many fit: two, and a tally for more; its rule 27, 2026-12-12) | When a condition is laid, renewed, replaced or ended, and at each clock step | While the hero carries any |
| Which face a hero shows | The portrait on the plate | On "face changed" | Always |
| That a hero is barred | The action-state shape on the plate | On "mark gained" and "mark lost" for `no_acts` | While carried |
| A line naming a condition laid on a hero, and what laid it | The message line (Interface foundation, rule 25) | On "condition laid" and "condition replaced" for a hero | Not for renewals, so a pack does not flood the line |
| A line saying a cure was not strong enough | The message line | On a cure that answers "too strong" | |
| The whole list for one hero: name, rank, what laid it, every figure, time left in seconds, what ends it | The hero sheet (32 Hero menus) | While the sheet is open; the world is stopped, so the figures stand still | Always |
| A hero's `hold_body` and `hold_mind`, with what makes them up | The hero sheet, among the stats, through Heroes and party's rule 17 | When a stat changes | Always |
| A creature's conditions as marks | **Changed 2026-12-12 by 31's rule 42.** Not above the creature: nothing is drawn on or over a creature (the roster's rule and the art bible's). On the HUD's read tag, after the creature's name and words (HUD rule 30) | As for a hero: at most two and a tally | While it carries any and is looked at. Its body shows each kind whenever it is in view |
| That a creature shrugged a condition off | At the creature | On "condition not laid: immune" | |

Requirements on those screens:

- Every word comes from the `cond.` keys of Interface foundation's rule 32:
  `cond.<id>.name`, `cond.<id>.what`, `cond.<id>.ends`, and the three rank
  words `cond.rank.1` to `cond.rank.3`.
- A mark on a plate is a piece of Interface foundation's kit and obeys its
  rule 9: if it can be pointed at or focused, it is at least 16 units.
- With the reading face at Largest, the hero sheet's list still shows every
  field; it scrolls and nothing is cut.
- Nothing about a condition is shown by colour alone.
- A condition not laid with `modifier refused` is shown on no screen and
  raises no line. It is noted for the team only (Visual/Audio Requirements;
  ruling R47).

> **UX Flag — Conditions.** This system has UI requirements. In the
> Pre-Production phase, run `/ux-design` for the HUD and for the hero sheet
> before writing epics, and take this table as their input. Stories that
> touch these screens should cite `design/ux/hud.md` and the hero sheet's
> spec, not this document.

## Cross-References

| This Document References | Target GDD | Specific Element Referenced | Nature |
|--------------------------|-----------|----------------------------|--------|
| A bearer is a receiver | `design/gdd/hits-damage-and-defence.md` | Rule 2 | Rule dependency |
| A direct strike for each harm tick | `design/gdd/hits-damage-and-defence.md` | Rule 10; formula 5 | Rule dependency |
| A strike's fields and its four shapes; a hero's acts are barred only on a reach, a shot or a burst | `design/gdd/hits-damage-and-defence.md` | Rules 5 and 6 | Rule dependency |
| Glancing, solid and telling; a glancing blow has no push, and here no condition | `design/gdd/hits-damage-and-defence.md` | Rule 15; `glance_line`, `lean_per_edge` | Rule dependency |
| Open is a state and not a condition | `design/gdd/hits-damage-and-defence.md` | Rule 16 | Ownership handoff |
| Kinds of harm, armour and wards; `venom` and `ward_venom` are added to them | `design/gdd/hits-damage-and-defence.md` | Rules 18 and 24; `ward_min`, `ward_max` | Data dependency |
| A stagger and its rest are counted apart from `bar_rest` | `design/gdd/hits-damage-and-defence.md` | Rule 21; `stagger_rest` | Rule dependency |
| The list of hits, and "strike resolved" with who took harm | `design/gdd/hits-damage-and-defence.md` | Rule 26 | State trigger |
| The yardsticks a dose is read against | `design/gdd/hits-damage-and-defence.md` | Formulas, "Yardsticks for the systems that set harm" | Data dependency |
| What Grit and Spirit are for | `design/gdd/heroes-and-party.md` | Rule 4 | Rule dependency |
| Edge | `design/gdd/heroes-and-party.md` | Rule 6; formula 2, `edge`; `attr_step`, `attr_baseline` | Data dependency |
| "Change mana" for mana ticks | `design/gdd/heroes-and-party.md` | Rule 8 | Data dependency |
| Standing and Down; "hero down", "hero raised" | `design/gdd/heroes-and-party.md` | Rules 9 and 19 | State trigger |
| The count of who is still Standing, at the end of the frame | `design/gdd/heroes-and-party.md` | Rule 10 | Rule dependency |
| Two stats added to the catalogue; modifiers; stack keys; when values change | `design/gdd/heroes-and-party.md` | Rules 12 to 16; formula 1, `stat_final` | Rule dependency |
| Nothing is hidden | `design/gdd/heroes-and-party.md` | Rule 17 | Rule dependency |
| A listener's own call runs after the change in hand | `design/gdd/heroes-and-party.md` | Rule 19 | Rule dependency |
| The building step, from new and from a save | `design/gdd/heroes-and-party.md` | Rule 20 | State trigger |
| The first party and its health | `design/gdd/heroes-and-party.md` | Rule 22; formula 3, `max_health_base` | Data dependency |
| The world clock, and that it holds still unless Running | `design/gdd/game-flow.md` | Rules 4 and 5; AC-06 | Rule dependency |
| Nothing is kept to happen when the world runs again | `design/gdd/game-flow.md` | Rule 14 | Rule dependency |
| `party_walk_speed` and its floor | `design/gdd/party-movement-and-camera.md` | Rule 5; `walk_speed_base`, `walk_speed_min` | Data dependency |
| The `cond.` group of text keys; a missing key shows itself | `design/gdd/interface-foundation.md` | Rules 32 and 34 | Data dependency |
| Marks are pieces of the kit; target size; the barred mark; the message line; how the interface moves | `design/gdd/interface-foundation.md` | Rules 6, 7, 9, 25 and 42 | Rule dependency |
| Groups and importance of the cues asked for; no warning loops; nothing by sound alone | `design/gdd/sound-playback-and-mix.md` | Rules 3, 5, 20 and 21 | Rule dependency |
| Marks, portraits, motion and colourblind safety | `design/art/art-bible.md` | Sections 2, 4, 5, 7 and 9 | Rule dependency |
| When a blow lays a condition; what `no_acts` and `no_spells` do to a hero; what a remedy costs to use | `design/gdd/hero-actions.md` | Rules 18, 20, 21 and 24 | Ownership handoff |
| Spells that lay and cure; boons | 11 Spells and schools (not yet written) | Its spells | Ownership handoff |
| What a creature does under each mark; the creature's speed stat `move_speed`; a sleeping creature is open | `design/gdd/creature-behaviour.md` | Rules 21, 33 and 38 | Ownership handoff |
| Each creature's immunities and hold; which creature lays what, and how it shows beforehand | `design/gdd/creature-roster-and-threat-reading.md` | Rules 14, 20 and 25 | Ownership handoff |
| "The party has rested"; cleansing | 15 Rest shrines, defeat and return (not yet written) | Its rest | State trigger |
| Remedies and their reach; worn immunities | 22 Items, equipment and inventory (not yet written) | Its items | Ownership handoff |
| Marks and faces on the hero plates; the barred strap; condition marks on the creature read | `design/gdd/hud.md` | Rules 11, 22, 27 and 30 | Ownership handoff |
| Conditions shown landing, ticking and ending in the world | `design/gdd/combat-presentation-and-feedback.md` | Its rules 42 to 45; the `cond.*` sounds of its rule 46 | Ownership handoff |
| The whole list on the hero sheet | 32 Hero menus (not yet written) | Its sheet | Ownership handoff |

## Acceptance Criteria

Each criterion names the kind of proof it needs. **Logic** is an automated
test of the rules with made-up bearers and no world. **Integration** is an
automated test in the engine with the other system named. **Visual** and
**UI** need a picture kept in `production/qa/evidence/`.

Unless a criterion says otherwise: every knob is at its starting value and
the roster has the figures of rule 26; the test steps the world clock and
supplies every roll that Hits, damage and defence makes; the party is the
first party of Heroes and party's rule 22 at full health, with no modifier
on `hold_body`, `hold_mind` or `ward_venom`; a **stand-in creature** has 100
health, every stat 0, both holds 0, no immunity and side `hostile`; a
condition is laid with no blow behind it and the label "test", except that
a kind carrying `no_acts` laid on a hero rides on a solid reach blow of harm
0 from a stand-in creature, as rule 15 asks; times are checked to within one
step of the world clock. A **test kind** is a row of
data made for the test and named in the criterion.

`qa-lead` lens applied by the authoring agent against the rules, formulas and
edge cases as written in this file. What it found is listed after the
criteria.

**Kinds of condition**

- [ ] **AC-01** (rule 2, Logic) **GIVEN** data holding one good row and
  these bad rows: a lasting kind with harm ticks; a kind with `asleep` and
  without `no_acts`; a lasting kind with `no_acts`; a kind with a modifier
  on `party_walk_speed` and no stack key; a kind with seven modifier rows; a
  kind whose tick harm is of a kind of harm the game does not have; and two
  rows that share an id, **WHEN** the game starts, **THEN** each bad row and
  the second of the two that share an id is refused and reported by name,
  and the good row and the first of the pair exist.
- [ ] **AC-02** (rules 3 and 26, Logic) **GIVEN** the starting data,
  **WHEN** the roster is read, **THEN** it holds ten kinds, each with
  figures for ranks 1, 2 and 3; the kinds of tier MVP are Poisoned, Hobbled
  and Dazed; and the two heaviest kinds are the two that carry `no_acts`.

**Laying**

- [ ] **AC-03** (rule 5, Logic) **GIVEN** Aldith carrying nothing, **WHEN**
  Poisoned is laid at rank 2, **THEN** the answer is `laid`, "condition
  laid" is announced once with rank 2 and a time of 33.8 s, and her list
  holds one condition.
- [ ] **AC-04a** (rule 5, Logic) **GIVEN** Aldith carrying nothing, **WHEN**
  a kind that does not exist is laid, **THEN** the answer is `refused`, it is
  reported as an error and nothing is announced.
- [ ] **AC-04b** (rule 5, Logic) **GIVEN** Aldith carrying nothing, **WHEN**
  Poisoned is laid at rank 0, and again at rank 4, **THEN** each answer is
  `refused`, each is reported as an error and nothing is announced.
- [ ] **AC-04c** (rule 5, Logic) **GIVEN** Aldith carrying nothing, **WHEN**
  Poisoned is laid with an empty label, **THEN** the answer is `refused`, it
  is reported as an error and nothing is announced.
- [ ] **AC-04d** (rule 5, Logic) **GIVEN** `max_conditions_per_bearer` set to
  2 and Aldith carrying Poisoned and Hobbled, **WHEN** Afraid is laid,
  **THEN** the answer is `refused`.
- [ ] **AC-04e** (rule 5, Logic) **GIVEN** the setup of AC-04d, **WHEN**
  Poisoned is laid at the rank she carries, **THEN** the answer is
  `renewed`.
- [ ] **AC-05** (rules 5 and 18, Integration, with Heroes and party)
  **GIVEN** a hero who is Down, a stand-in creature that is dead, a stand-in
  creature marked untouchable, and a test kind whose bearers are creatures
  only, **WHEN** Poisoned is laid on each of the first three and the test
  kind on Aldith, **THEN** all four answers are `cannot bear` and nothing is
  announced.
- [ ] **AC-06** (rule 5, Logic) **GIVEN** a stand-in creature that is immune
  to Dazed and is steadied, **WHEN** Dazed is laid with a glancing blow
  behind it, **THEN** the answer is `slipped`. **WHEN** it is laid with no
  blow, **THEN** `immune`. **GIVEN** the immunity withdrawn, **WHEN** it is
  laid with no blow, **THEN** `steadied`.

**A glancing blow carries nothing**

- [ ] **AC-07** (rule 6, Integration, with Hits, damage and defence)
  **GIVEN** a stand-in creature whose strike falls on Aldith and whose owner
  lays Poisoned at rank 1 for each hit, **WHEN** the supplied roll makes the
  blow glancing, **THEN** the answer is `slipped` and "condition not laid"
  is announced with `slipped`. **WHEN** the roll makes it solid, **THEN**
  the answer is `laid` with 22.6 s. **WHEN** the roll makes it telling,
  **THEN** the answer is `laid` at rank 1 with 22.6 s, no more.
- [ ] **AC-08** (rule 6, Logic) **GIVEN** a test kind that "sticks on a
  graze", **WHEN** it is laid with a glancing blow behind it, **THEN** the
  answer is `laid`. **GIVEN** a blow the bearer was immune to, **WHEN**
  Poisoned is laid with it, **THEN** `slipped`. **GIVEN** a test kind of
  family `boon`, **WHEN** it is laid with a glancing blow behind it,
  **THEN** `laid`.
- [ ] **AC-09** (rules 5 and 6, Integration, with Heroes and party and Hits,
  damage and defence) **GIVEN** Tobin at 3 health and a solid blow that
  takes him Down, **WHEN** Poisoned is laid with that blow, **THEN** the
  answer is `cannot bear`, nothing is announced by this system and Tobin's
  list is empty.

**Immunity**

- [ ] **AC-10** (rule 7, Logic) **GIVEN** a stand-in creature immune to
  Poisoned, **WHEN** Poisoned is laid, **THEN** the answer is `immune` and
  "condition not laid" is announced once with `immune`. **GIVEN** a stand-in
  creature immune to the family `mind`, **WHEN** Dazed and then Poisoned are
  laid, **THEN** the answers are `immune` and `laid`.
- [ ] **AC-11** (rule 7, Logic) **GIVEN** Aldith carrying Poisoned at rank 2
  and Hobbled at rank 1, **WHEN** a test source grants her immunity to
  Poisoned, **THEN** Poisoned ends with the reason `immune` and Hobbled
  stays. **WHEN** the immunity is withdrawn, **THEN** nothing comes back,
  and Poisoned laid again answers `laid`.

**Hold and time**

- [ ] **AC-12** (formula 1 and rule 23, Logic) **GIVEN** the first party,
  **WHEN** each hero's `hold_body` and `hold_mind` are read, **THEN** they
  are 6 and 0 for Aldith, 6 and 0 for Corm, 0 and -6 for Wenna, and -6 and 0
  for Tobin. **GIVEN** a hero with Grit 50, **THEN** `hold_body` is 60, and
  with a flat modifier of +30 it is 75. **GIVEN** a hero with Grit 1 and a
  flat modifier of -40, **THEN** it is -50.
- [ ] **AC-13** (formula 2, Logic) **WHEN** Poisoned is laid at rank 2 on
  Aldith and on Tobin, **THEN** the times are 33.8 s and 38.2 s. **GIVEN** a
  stand-in creature with `hold_mind` 75, **WHEN** Dazed is laid at rank 1,
  **THEN** the time is 1.0 s. **GIVEN** a test kind of 600 s and a bearer with a hold of
  -50, **THEN** the time is 900.0 s.
- [ ] **AC-14** (rule 8, Logic) **GIVEN** Aldith carrying Poisoned at rank 2
  with 30.0 s left, **WHEN** a flat modifier of +30 is put on her
  `hold_body`, **THEN** the time left is still 30.0 s. **WHEN** Poisoned is
  then laid at rank 3, **THEN** the answer is `replaced` and the time left
  is 30.7 s.
- [ ] **AC-15** (rules 4 and 8, Logic) **GIVEN** a bearer with `hold_body`
  75, **WHEN** Fevered is laid, **THEN** it has no time and shows no clock.
  **GIVEN** a test kind of family `boon` with a time of 20 s and a bearer
  with both holds at 75, **WHEN** it is laid, **THEN** its time is 20.0 s.

**One of each kind**

- [ ] **AC-16** (rule 9, Logic) **GIVEN** Aldith carrying Poisoned at rank 2
  with 20.0 s left, **WHEN** Poisoned is laid at rank 1, **THEN** the answer
  is `weaker`, nothing is announced, and the rank, the time left, the source
  and the label are unchanged.
- [ ] **AC-17** (rule 9 and formula 4, Logic) **GIVEN** Aldith carrying
  Poisoned at rank 2 with 5.0 s left, **WHEN** it is laid again at rank 2,
  **THEN** the answer is `renewed`, the time left is 33.8 s and "condition
  renewed" is announced with 5.0 and 33.8. **WHEN** it is laid again 1.0 s
  later, **THEN** the time left is 33.8 s.
- [ ] **AC-18** (rules 9 and 11, Integration, with Heroes and party)
  **GIVEN** Aldith carrying Hobbled at rank 1 and `party_walk_speed` at
  4.0 m/s, **WHEN** Hobbled is laid at rank 3 with the label "second",
  **THEN** the answer is `replaced`, the time left is 11.3 s, the label is
  "second", `party_walk_speed` is 3.0 m/s, no listener to "stat changed" is
  ever given 5.0 m/s, and no "condition ended" is announced.
- [ ] **AC-19** (rules 9 and 12, Logic) **GIVEN** Aldith laid Poisoned at
  rank 2 at time 0, **WHEN** it is laid again at rank 2 at 2.0 s and at rank
  3 at 2.5 s, **THEN** the first tick falls at 3.0 s and does 4, and the
  second falls at 6.0 s.
- [ ] **AC-20** (rule 9, Logic) **GIVEN** Tobin carrying nothing, **WHEN**
  Poisoned is laid at rank 1 ten times in one frame, **THEN** the answers
  are one `laid` and nine `renewed`, his list holds one condition, and at
  3.0 s exactly one strike is issued, for 1.

**The clock**

- [ ] **AC-21** (rules 10 and 24, Integration, with Game flow) **GIVEN**
  Aldith carrying Poisoned at rank 2 with 20.0 s left and 1.0 s since its
  last tick, **WHEN** the world is Stopped for 60 s of real time, **THEN**
  the time left is 20.0 s and no tick has fallen. **WHEN** the world runs
  again, **THEN** the next tick falls 2.0 s later.
- [ ] **AC-22** (rule 24, Logic) **GIVEN** Aldith laid Poisoned at rank 2 at
  time 0, **WHEN** this system is stepped once by 6.5 s, **THEN** two ticks
  are issued in order and the next falls 2.5 s later. **GIVEN** a test kind
  with a time of 6.0 s, ticks every 3.0 s and a bearer with a hold of 0,
  **WHEN** 6.0 s have passed, **THEN** two ticks have been issued and the
  condition has ended with the reason `time`, the second tick before the
  end. **GIVEN** a condition laid during a frame, **THEN** its time left at
  the end of that frame is its full time.

**Modifiers and ticks**

- [ ] **AC-23** (rule 11, Integration, with Heroes and party) **WHEN**
  Weakened is laid at rank 2 on Corm, **THEN** Heroes and party's list for
  his Brawn shows one percent modifier of -25 whose source is this system
  and whose label is the condition's name. **WHEN** it ends, **THEN** the
  modifier is gone. **WHEN** Afraid is laid at rank 1 on a stand-in
  creature, **THEN** its `keenness` is -8.
- [ ] **AC-24** (rules 5 and 11, Integration, with Heroes and party)
  **GIVEN** a stand-in creature whose modifier list is full, **WHEN**
  Hobbled is laid, **THEN** the answer is `modifier refused` with Heroes and
  party's reason, the condition is not in its list, no modifier of it is
  on, and "condition not laid" is announced once with `modifier refused`
  and that reason. **GIVEN** a stand-in creature carrying Hobbled at rank 1,
  and a test double of Heroes and party that refuses the next modifier
  added, **WHEN** Hobbled is laid at rank 3, **THEN** the answer is
  `modifier refused` and its Hobbled is still rank 1, with its old time
  left and its old modifier of -20.
- [ ] **AC-25** (rule 12 and formula 3, Integration, with Hits, damage and
  defence) **GIVEN** Aldith laid Poisoned at rank 2 at time 0, **WHEN** the
  world runs for 34 s, **THEN** no strike is issued in the frame of laying;
  eleven direct strikes are issued, at 3.0 s and every 3.0 s after; each has
  harm 2 to 2 of kind `venom`, no might, no roll for quality, jolt 0, push
  0, armour ignored, side `world` and no striker; her health is 86; and the
  condition ends at 33.8 s with the reason `time`.
- [ ] **AC-26** (formula 3, Logic) **WHEN** the formula is worked for
  Poisoned at ranks 1, 2 and 3 with holds of 6 and of -6 and a ward of 0,
  **THEN** the totals are 7, 22 and 60, and 8, 24 and 64. **GIVEN** a harm
  of 4 and a ward of 90, **THEN** `tick_harm` is 1. **GIVEN** a harm of 99
  and a ward of -100, **THEN** it is 198. **GIVEN** a time of 2.9 s and a
  tick of 3.0 s, **THEN** `ticks` is 0.
- [ ] **AC-27** (rule 12, Integration, with Hits, damage and defence)
  **GIVEN** Aldith with her starting armour and Poisoned at rank 3, **WHEN**
  a tick falls, **THEN** it takes 4. **GIVEN** a flat modifier of +50 on her
  `ward_venom`, **THEN** it takes 2. **GIVEN** a stand-in creature with
  `footing` 0, **WHEN** a tick falls on it, **THEN** no stagger is
  announced.
- [ ] **AC-28** (rule 12, Integration, with Heroes and party) **GIVEN** a
  test kind that takes 3 mana a tick and Tobin with 66 mana, **WHEN** the
  first tick falls, **THEN** his mana is 63 and "condition ticked" is
  announced with 3 mana. **GIVEN** Tobin with 0 mana, **THEN** it is
  announced with 0. **GIVEN** the same kind on a stand-in creature,
  **THEN** no mana call is made.
- [ ] **AC-29** (rules 12 and 18, Integration, with Heroes and party)
  **GIVEN** Tobin at 2 health carrying Poisoned at rank 3, Hobbled at rank 1
  and Fevered at rank 1, **WHEN** the next tick falls, **THEN** Tobin is
  Down; Poisoned and Hobbled have ended with the reason `down`; Fevered is
  still in his list with its modifier; no further tick falls on him in that
  frame; and `party_walk_speed` is 5.0 m/s.

**The feet stay free**

- [ ] **AC-30** (rule 13, Integration, with Party movement and camera and
  Heroes and party) **GIVEN** Aldith carrying Hobbled at rank 1 and Corm
  carrying it at rank 3, **THEN** `party_walk_speed` is 3.0 m/s. **WHEN**
  Corm's is cured, **THEN** it is 4.0 m/s. **WHEN** Aldith's ends, **THEN**
  it is 5.0 m/s.
- [ ] **AC-31** (rules 13 and 15, Integration, with Party movement and
  camera) **GIVEN** all four heroes carrying Dazed, **WHEN** `move` and
  `look` are held, **THEN** the party walks at 5.0 m/s and turns as it does
  with none.

**Marks and barring**

- [ ] **AC-32** (rule 14, Logic) **GIVEN** two test kinds that both carry
  `afraid`, **WHEN** the first is laid on a bearer, **THEN** "mark gained"
  is announced once. **WHEN** the second is laid, **THEN** nothing is
  announced for the mark. **WHEN** the first ends, **THEN** nothing.
  **WHEN** the second ends, **THEN** "mark lost" is announced once.
  **GIVEN** a hero carrying Dazed, **WHEN** the bearer is asked about
  `no_acts` and `no_spells`, **THEN** the answers are yes and no.
- [ ] **AC-33a** (rule 15 and formula 2, Logic) **WHEN** Asleep is laid at
  rank 2 on Aldith and on a stand-in creature, **THEN** the times are 8.0 s
  and 12.0 s.
- [ ] **AC-33b** (rule 15, Logic) **WHEN** Dazed is laid on Aldith with no
  blow behind it, **THEN** the answer is `refused` and it is reported.
- [ ] **AC-33c** (rule 15, Logic) **WHEN** Dazed is laid on Aldith on a
  direct strike, **THEN** the answer is `refused` and it is reported.
- [ ] **AC-33d** (rule 15, Logic) **WHEN** Dazed is laid on a stand-in
  creature with no blow behind it, **THEN** the answer is `laid`.
- [ ] **AC-34** (rule 15, Logic) **GIVEN** Aldith laid Dazed at rank 1 at
  time 0, **WHEN** it ends at 3.0 s, **THEN** her list says she is steadied
  for 6.0 s. **WHEN** Dazed is laid at rank 3 at 4.0 s, **THEN** the answer
  is `steadied` and "condition not laid" is announced with `steadied`.
  **WHEN** it is laid at 9.1 s, **THEN** the answer is `laid`.
- [ ] **AC-35** (rule 15, Logic) **GIVEN** a stand-in creature laid Dazed at
  rank 1 at time 0, **WHEN** at 1.0 s Dazed is laid at rank 1, then Dazed at
  rank 3, then Asleep at rank 1, **THEN** all three answers are `steadied`
  and the time left is 2.0 s.
- [ ] **AC-36** (rules 15 and 18, Integration, with Heroes and party)
  **GIVEN** Corm carrying Dazed, **WHEN** he goes Down and is raised,
  **THEN** he carries no `no_acts` and is not steadied, and Dazed laid at
  once answers `laid`.

**Ending and curing**

- [ ] **AC-37a** (rule 16, Integration, with Hits, damage and defence)
  **GIVEN** a stand-in creature, **WHEN** a solid blow of harm 5 lays Asleep
  on it, **THEN** it is asleep after that strike has resolved.
- [ ] **AC-37b** (rule 16, Integration, with Hits, damage and defence)
  **GIVEN** the creature of AC-37a asleep, **WHEN** a second strike takes 1
  from it, **THEN** Asleep ends with the reason `woken`.
- [ ] **AC-37c** (rule 16, Integration, with Hits, damage and defence)
  **GIVEN** it asleep again after its rest, **WHEN** a strike of harm 0 with
  a push lands, **THEN** it sleeps on.
- [ ] **AC-37d** (rule 16, Integration, with Hits, damage and defence)
  **GIVEN** it asleep, **WHEN** a blow it is immune to lands, **THEN** it
  sleeps on.
- [ ] **AC-37e** (rule 16, Integration, with Hits, damage and defence)
  **GIVEN** it carrying Asleep and Poisoned, **WHEN** the poison's tick
  falls, **THEN** Asleep ends with `woken` and Poisoned goes on.
- [ ] **AC-37f** (rule 16, Logic) **GIVEN** a test kind that is "ended by
  harm" and has harm ticks, **WHEN** its own tick falls, **THEN** it goes
  on.
- [ ] **AC-38** (rule 16, Logic) **GIVEN** a stand-in creature carrying
  Poisoned and Hobbled, **WHEN** Poisoned is lifted by name, **THEN** it
  ends with the reason `lifted` and Hobbled stays. **WHEN** the creature
  dies, **THEN** Hobbled ends with the reason `down` and is announced.
  **GIVEN** another creature carrying Poisoned, **WHEN** it is unloaded,
  **THEN** nothing is announced and its record is gone.
- [ ] **AC-39a** (rule 17 and formula 5, Logic) **GIVEN** Aldith carrying
  Poisoned at rank 2, **WHEN** she is cured with the word `venom` and a
  reach of 2, **THEN** the answer lists Poisoned as ended and it ends with
  the reason `cured`.
- [ ] **AC-39b** (rule 17 and formula 5, Logic) **GIVEN** Tobin carrying
  Poisoned at rank 3, **WHEN** he is cured with `venom` and a reach of 2,
  **THEN** nothing ends and the answer lists Poisoned as too strong.
- [ ] **AC-39c** (rule 17 and formula 5, Logic) **GIVEN** Tobin carrying
  Poisoned at rank 3, **WHEN** he is cured with `venom` and no reach,
  **THEN** it ends.
- [ ] **AC-39d** (rule 17, Logic) **GIVEN** a bearer carrying only Poisoned,
  **WHEN** it is cured with the word `daze`, **THEN** the answer is an empty
  list and nothing is announced.
- [ ] **AC-40** (rule 17, Logic) **GIVEN** a bearer carrying Poisoned at
  rank 1, Fevered at rank 2, Afraid at rank 1 and a test boon, **WHEN** the
  family `body` is cured with a reach of 1, **THEN** only Poisoned ends.
  **WHEN** it is cured with a reach of 3, **THEN** Fevered ends and Afraid
  and the boon stay. **WHEN** boons are stripped, **THEN** only the boon
  ends.
- [ ] **AC-41** (rules 17 and 18, Integration, with Heroes and party)
  **GIVEN** a Down hero carrying Fevered, **WHEN** the hero is cured with
  the word `fever`, **THEN** Fevered ends and its modifier is off
  `max_health`.
- [ ] **AC-42** (rule 18, Integration, with Heroes and party) **GIVEN**
  Aldith carrying Poisoned, Hobbled, Fevered and a passing test boon,
  **WHEN** she goes Down, **THEN** Poisoned, Hobbled and the boon end with
  the reason `down`, in the order they were laid, and Fevered stays with its
  modifier. **WHEN** she is raised, **THEN** her list holds Fevered only.
- [ ] **AC-43** (rule 19, Integration, with a stand-in for Rest shrines,
  defeat and return) **GIVEN** Aldith carrying Poisoned with 0.1 s to its
  next tick, Tobin carrying Fevered and Cursed, and a Down hero carrying a
  lasting test kind that is "ended by rest", **WHEN** "the party has rested"
  is announced, **THEN** Poisoned ends with the reason `rest` and the ending
  issues no strike; the test kind ends with `rest`; and Fevered and Cursed
  stay.

**What the game tells**

- [ ] **AC-44** (rule 20, Logic) **GIVEN** Aldith laid Hobbled at rank 1,
  then Poisoned at rank 2, then Dazed at rank 1, **WHEN** her list is read,
  **THEN** the order is Dazed, Poisoned, Hobbled; each entry gives the name
  key, the rank, the label, every modifier's stat and value, the harm of the
  last tick, the marks, the time left, the full time and what ends it; and
  the list gives her two holds, whether she is steadied and what she is
  immune to. **GIVEN** two test kinds of one weight, **THEN** they are
  listed in the order laid.
- [ ] **AC-45a** (rule 21, Logic) **GIVEN** a listener to every
  announcement, **WHEN** Poisoned is laid on Aldith at rank 1, laid again at
  rank 1, laid at rank 2, ticks once and is cured, **THEN** the listener is
  given, in order, one "laid", one "renewed", one "replaced", one "ticked"
  and one "ended", each with the fields of rule 21.
- [ ] **AC-45b** (rule 21, Logic) **GIVEN** the run of AC-45a, **THEN**
  "face changed" is given twice, once to ailing and once back.
- [ ] **AC-45c** (rule 21, Logic) **GIVEN** the run of AC-45a, **THEN**
  nothing else is given from this system.
- [ ] **AC-45d** (rule 21, Logic) **GIVEN** a listener that lays Hobbled when
  it hears "condition ended", **THEN** Hobbled is laid after the ending is
  complete and its "laid" follows the "ended".
- [ ] **AC-46** (rule 22, Logic) **WHEN** a hero carries Poisoned, **THEN**
  the face asked for is ailing. Dazed: addled. Poisoned and Dazed: addled.
  Poisoned and Afraid: ailing. A boon alone: neither. **WHEN** a second
  `body` condition is laid on a hero already ailing, **THEN** no "face
  changed" is announced.
- [ ] **AC-47** (formula 6, Logic) **GIVEN** a full time of 33.8 s, **WHEN**
  the time left is 33.8, 20.0, 8.5, 8.0 and 0.1 s, **THEN** the steps left
  are 4, 3, 2, 1 and 1. **WHEN** the condition is renewed, **THEN** the
  steps left are 4. **GIVEN** a lasting condition, **THEN** it gives no
  steps. **GIVEN** Tobin laid Poisoned at rank 2 with `hold_body` -6
  (38.2 s), then a flat modifier of +12 on his `hold_body`, **WHEN** he is
  laid Poisoned at rank 2 again 1.0 s later (a dose of 33.8 s), **THEN**
  the time left and the full time are both 37.2 s and the steps left are 4.

**Housekeeping**

- [ ] **AC-48** (rule 23, Integration, with Heroes and party and Hits,
  damage and defence) **WHEN** the game has started, **THEN** the catalogue
  holds `hold_body` and `hold_mind` for heroes and for creatures, both tier
  2, whole, from -50 to 75; the kinds of harm include `venom`, which armour
  does not meet; and `ward_venom` exists with a base of 0.
- [ ] **AC-49** (rule 24, Integration, with Heroes and party) **GIVEN**
  Aldith, Wenna and a stand-in creature each carrying Poisoned with a tick
  due in the same frame, **WHEN** that frame is stepped, **THEN** the
  strikes are issued for Aldith, then Wenna, then the creature. **GIVEN**
  all four heroes at 1 health, each carrying Poisoned with a tick due in the
  same frame, **WHEN** it is stepped, **THEN** "the party is down" is announced in that frame.
- [ ] **AC-50a** (rule 25, Integration, with Heroes and party's building
  step) **GIVEN** Aldith carrying Poisoned at rank 2 with 20.0 s left and
  1.2 s since its last tick, Fevered at rank 1, and 2.5 s of being steadied
  still to run, **WHEN** the record is saved and a party is built from it,
  **THEN** her list is the same in every figure.
- [ ] **AC-50b** (rule 25, Integration) **GIVEN** the build of AC-50a,
  **THEN** `max_health` carries Fevered's modifier.
- [ ] **AC-50c** (rule 25, Integration) **GIVEN** the build of AC-50a,
  **THEN** nothing is announced by this system.
- [ ] **AC-50d** (rule 25, Integration) **GIVEN** the build of AC-50a,
  **THEN** the next tick of Poisoned falls 1.8 s after the world runs.
- [ ] **AC-63** (rule 25, Integration, with Heroes and party's building
  step; ruling R99) **GIVEN** a save in which Aldith carries Poisoned, laid
  first, and Fevered, laid second, and a build in which Heroes and party
  refuses Fevered's modifiers (her limit on modifiers lowered below what
  she would hold) **WHEN** the party is built from it **THEN** the build
  succeeds, Poisoned is back as saved, Fevered is absent, one report names
  it, and nothing is announced by this system.
- [ ] **AC-50e** (rule 25, Integration) **GIVEN** the build of AC-50a,
  **WHEN** Dazed is laid 1.0 s after the world runs, **THEN** the answer is
  `steadied`.
- [ ] **AC-50f** (rule 25, Integration) **GIVEN** a record naming a kind the
  data does not have, **THEN** that condition is dropped and reported and
  the others are put back.
- [ ] **AC-50g** (rule 25, Logic) **GIVEN** an immunity that was granted
  before saving, **THEN** the record does not hold it.
- [ ] **AC-51** (rule 27, Integration, with a stand-in for an area crossing)
  **GIVEN** Aldith carrying Poisoned with 20.0 s left, **WHEN** the party
  crosses to another area with the world stopped for the crossing, **THEN**
  she carries it with 20.0 s left on arrival.

**Other systems and the look**

- [ ] **AC-52** (rule 2 and Interface foundation's rule 34, UI) **GIVEN** a
  test kind with no words for `cond.<id>.name`, **WHEN** a hero carrying it
  is shown on the hero sheet, **THEN** the key is shown in brackets and the
  gap is reported. A picture is kept.
- [ ] **AC-53** (Visual/Audio Requirements, Visual) **GIVEN** the ten marks
  drawn at 24 px in one grey, and a sheet that names them, **WHEN** a tester
  who has studied the sheet for one minute is shown the ten without names,
  **THEN** all ten are named correctly, and one, two and three pips are told
  apart. The pictures are kept.
- [ ] **AC-54** (Visual/Audio Requirements and rule 6, Visual, with HUD and
  Combat presentation and feedback) **GIVEN** the combat room, **WHEN** a
  solid blow poisons a hero, **THEN** the frame after the blow shows the
  mark with its pips on that hero's plate and the ailing face. **WHEN** a
  glancing blow that carried the same poison lands, **THEN** no mark
  appears. **WHEN** a blow that carries it lands on an immune creature,
  **THEN** the "shrugged off" mark shows at the creature. A picture of each
  is kept.
- [ ] **AC-55** (cost, Logic) **GIVEN** 4 heroes and 16 creatures each
  carrying 5 conditions, 3 of them with ticks, and a test double counting
  every call this system makes outside itself, **WHEN** one frame of 1/60 s
  is stepped in which no tick falls and nothing ends, **THEN** no list this
  system keeps grows beyond its starting size and it makes no call outside
  itself. **WHEN** a frame is stepped in which one tick of each ticking
  condition falls, **THEN** the only calls outside this system are one
  direct strike for each harm tick, one "change mana" for each mana tick and
  one "condition ticked" announcement for each tick.
- [ ] **AC-56** (cost, Integration, ADVISORY until the reference machine is
  named in the Milestone 1 architecture record (performance budget))
  **GIVEN** the set-up of AC-55, **WHEN** a frame is timed on the reference
  machine, **THEN** this system uses no more than 0.2 ms.
- [ ] **AC-57** (rule 22, Logic) **GIVEN** a test `mind` kind with the
  weight of Poisoned (60), **WHEN** Poisoned is laid on Aldith and then the
  test kind, **THEN** the face asked for is ailing. **WHEN** they are laid
  in the other order on Corm, **THEN** it is addled.
- [ ] **AC-58** (rules 12 and 24, Logic) **GIVEN** a stand-in creature
  laid Poisoned at rank 1 (24.0 s, a tick every 3.0 s), **WHEN** the world
  is stepped in frames of 1/60 s until the condition ends, **THEN** exactly
  eight ticks are issued, the eighth in the same frame as the end and
  before it.
- [ ] **AC-59** (rule 5, Logic) **GIVEN** Aldith carrying Dazed, **WHEN**
  Dazed is laid on her at rank 3, **THEN** the answer is `steadied`, her
  Dazed keeps its rank and time left, and "condition not laid" is announced
  with `steadied`.
- [ ] **AC-60** (rules 2 and 26, Config/Data) **GIVEN** the starting data,
  **WHEN** each kind's row is compared field by field with the table of
  rule 26, **THEN** every family, bearer, time, harm, modifier stat and
  value, mark, way of ending, cure word, weight and tier matches; Cursed's
  bearers are heroes only and the other nine kinds' are both.
- [ ] **AC-61** (rules 5, 11 and 26, Integration, with Heroes and party)
  **GIVEN** nine fresh stand-in creatures, **WHEN** each of the nine kinds
  whose bearers are both is laid at rank 1 on its own stand-in creature,
  **THEN** each answer is `laid`, and Hobbled puts a
  percent -20 on its `move_speed`, Afraid a flat -8 and Blinded a flat -20
  on its `keenness`, Weakened a percent -15 on its `might`, and Fevered a
  percent -10 on its `max_health`. **WHEN** Cursed is laid on a tenth fresh
  stand-in creature, **THEN**
  the answer is `cannot bear` and nothing is announced. Each kind's
  modifier names its source as that kind on that bearer. **GIVEN** Tobin
  carrying nothing, **WHEN** Cursed is laid on him at rank 1, **THEN** the
  answer is `laid` and his Fortune shows a flat -4 from it.
- [ ] **AC-62** (rule 11, Integration, with Heroes and party and Party
  movement and camera) **GIVEN** Aldith and Corm each carrying nothing,
  **WHEN** Hobbled is laid at rank 1 on Aldith and at rank 1 on Corm,
  **THEN** the party's walking-speed stat holds two Hobbled modifiers, one
  for each hero, of which one counts under the stack key.

**What the QA lens found**

- Every rule from 1 to 27 and every formula from 1 to 6 has a criterion,
  except these, which are covered only as stated: rule 1 (through every
  criterion that uses both a hero and a stand-in creature); rule 10's "no
  system may add time, take time off or change a rank" (by reading the
  system's public calls, which is a review and not a test; AC-21 covers the
  clock itself); rule 14's marks `asleep` and `blind` on a creature (what a
  creature does with them is Creature behaviour's to test).
- The yardstick in Formulas is not worked out by the game and has no
  criterion. AC-34 and AC-35 test the rule it rests on.
- AC-43 and AC-51 use stand-ins, because Rest shrines, defeat and return
  and World structure and area transitions are not written. Each of those
  documents should carry its own copy when it is.
- AC-53 and AC-54 depend on marks and feedback that the HUD and Combat
  presentation and feedback own; both documents are written, but the marks
  are not yet drawn or built. They are written here because the rules fail
  without them.
- AC-55 counts work and can be run today; AC-56, its time budget, is
  ADVISORY until a reference machine is named.
- The Feel Acceptance Criteria are playtest questions and are not counted
  here.
- Nobody but the authoring agent has read these criteria.

## Open Questions

The project has no dates, so each deadline is the piece of work that needs
the answer. The first five are the owner's: each is a choice this document
made without asking, and each stands until the owner overrules it.

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| **No dice.** A condition is laid or it is not, by whether the blow landed cleanly and whether the bearer is immune (rules 5 to 7). The party games this one looks back to rolled a resistance. Is this the game the owner wants? | Owner | Before 13 Creature roster and threat reading is designed | Decided here: no roll. Stands until overruled |
| **May harm over time take a hero Down?** Under rule 12 it can: a dire poison takes more than all of the Scrivener's health (formula 3). The other choice is that a tick never takes the last point. | Owner | Before the combat room is built | Decided here: yes. Stands until overruled |
| **May a condition take a hero's hand away at all?** Dazed and Asleep carry `no_acts`. Pillar 4 is "four committed hands", and a hand the player cannot use is the sharpest price here. Rule 15 lets it come only on a blow the feet could have answered, and keeps it short, capped at 8 s and never twice running. Creative director's concern (1). | Owner | In the combat room | Decided here: yes, within rule 15. Stands until overruled |
| **Conditions that only a cure ends.** Fevered and Cursed are not ended by time, by rest or by going Down (rules 4, 18, 19). They are the expedition's cost, carried home. Neither is in the first combat room. Creative director's concern (3): Player Fantasy set aside "every hurt lasts until treated" as a chore. | Owner | Before the vertical slice's data is written | Decided here: two such kinds. Stands until overruled |
| **Nothing is done to the picture.** A blinded hero's world looks as it did; the price is in the blows (Visual/Audio Requirements). The art bible forbids regrading a place. Some players expect a darkened screen. | Owner; art director | When 31 Combat presentation and feedback is designed | Decided here: no screen effect. Kept 2026-12-12 by 31's rule 45. Stands until overruled |
| Should Spells and schools lay its lasting spells (a blessing, a ward) as `boon` conditions here, so that the game has one clock, one list and one way to strip them? The family exists for it (rule 4) and the roster holds none. | 11 Spells and schools | When it is designed | Open. Proposed here |
| Two more painted states for every portrait: ailing and addled (rule 22). For the first party that is 8 paintings, and 2 for each portrait after. Is the cost accepted, or does one "afflicted" face serve both? | Art director; owner | Before `/asset-spec` is run for portraits | Open |
| Is a sleeping or a dazed creature open, so that the blow that wakes it is telling (Hits, damage and defence, rule 16)? If so, sleep is a set-up for a sure telling blow as often as `bar_rest` allows, every six seconds. | 12 Creature behaviour | When it is designed | Answered 2026-12-12 by Creature behaviour, rules 33 and 38: a sleeping creature is open, and the loop is allowed at `bar_rest`; a dazed one (`no_acts`) is not open |
| What becomes of an act that was winding up when its hero gains `no_acts`? Which hero is "up" when all four are barred? | 8 Hero actions | When it is designed | Closed 2026-12-12 by Hero actions, rules 4, 20 and 21: the act is broken, no mana is spent, and its recovery runs under the mark. With all four barred nobody is up |
| What does using a remedy cost: in a fight, and from a menu while the world is stopped? Game flow carries the second as a standing concern. | 8 Hero actions; 22 Items, equipment and inventory | When each is designed | Closed in part 2026-12-12 by Hero actions, rule 24: from a menu, each use adds 2.0 s to that hero's recovery, three uses at most, and a barred hero may not use anything. A use in the running world waits on 22 |
| How many creatures of a pack may carry a blow that bars acts? The yardstick in Formulas shows one hero barred 45% of the time at worst by one such creature; four at once is the case to rule out. And does every blow that bars acts have a tell? Creative director's concern (1), continued. | 13 Creature roster and threat reading | When it is designed | Answered 2026-12-12 by Creature roster and threat reading, rule 14 (`design/gdd/creature-roster-and-threat-reading.md`): one creature in a pack, checked at placement; and every such blow falls on one hero, has a tell of at least 1.2 s and a rest of at least 8 s |
| Nothing here makes conditions rare, and nothing here shows that a creature lays a dire one before it has bitten. Player Fantasy says "rare enough to be an event" and Pillar 2 says "must read as too strong before it is fought"; both are kept or lost by which creatures lay conditions, how often, and how they look. Creative director's concern (2). | 13 Creature roster and threat reading | When it is designed | Answered in part 2026-12-12 by Creature roster and threat reading, rules 14 and 20: a kind's rank caps the rank of condition it lays, so a dire one comes only from a creature that already reads as too strong, and the part a creature strikes with must show by shape what its blow carries. How often conditions are met is still open, and is 20's and 47's |
| Does a place of rest also cleanse lasting conditions, and what is its announcement called? Rule 19 listens for "the party has rested". | 15 Rest shrines, defeat and return | When it is designed | Open |
| Does Creature population save a creature's conditions, or does a creature come back clean? | 47 Creature population | When it is designed | Open |
| Heroes and party's rule 4 lists Fortune as read by this system. Here Fortune touches a condition only through the quality of the blow that carried it (rule 6), and Cursed lowers it. Is that enough of a part for Fortune? | Game designer | When the roster is tuned | Open. Heroes and party's table was changed on 2026-12-12 to say "through 9" |
| Six relations found here are not in the systems index: 6 and 29 below this system; 15, 24, 31 and 47 above it (Dependencies). | The next `/map-systems` pass | Before `/review-all-gdds` | Open in part. The index now lists 6 and 29 (row 10) and 31 (row 31). 15, 24 and 47 still wait |
| The feel targets and the ten marks cannot be judged until 30 and 31 have stand-ins (AC-53, AC-54). | 30 HUD; 31 Combat presentation and feedback | In the combat room | Open |
| This is a system of rules and data with no call on the engine beyond reading data and sending announcements. `docs/engine-reference/godot/` has no page for scripting, so nothing here was checked against the pinned engine: NOT SOURCEABLE from that folder. | Technical director | At `/create-architecture` | Open |
| No reference machine is named, so AC-56 (the 0.2 ms budget) is ADVISORY; AC-55 counts work instead. | Technical director | At `/create-architecture` | Open. Split decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| The answer `steadied` also covers a bearer that is barred already (rule 5, check 5); no new answer word, and any message on it must not say the bearer is resting. | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| A renewal sets the full time to the time kept (rule 9, formulas 4 and 6), so a clock never shows more than `clock_steps`. | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| Times are compared with an allowance of 1 ms, so a tick due as the time runs out is never lost to rounding (rule 24). | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| A blow of harm 0 that is solid or telling lays its condition (rule 6). | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| On equal weight, the face is that of the condition laid first (rule 22). | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| Output ranges of formulas 1 to 4 and 6 are given over the knobs' safe ranges (up to 1050 s); a saved time left is cut to its saved full time, not to 900 s. | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| `keenness` and Fortune modifiers in the roster are flat; Hobbled on a creature changes `move_speed` (rule 26). | Agent team | — | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| Cross-document review: conditions' pictures and sounds (Visual/Audio Requirements, Game Feel). | Coordinating agent | — | Decided 2026-12-12 at the cross-document review (ruling R31): the HUD's rules 22, 27 and 37 and Combat presentation and feedback's rules 42 to 45 are the answers. No hollow shape on `no_acts`, no mark that jolts or steps, the laying cue on "laid" only, and the creature effect every `cond_fx_period`. Stands until the owner overrules it |
| Cross-document review: where shots and falls sit in a frame (rule 24). | Coordinating agent | — | Decided 2026-12-12 at the cross-document review (ruling R40): in the movement step, after this system's ticks. Stands until the owner overrules it |
| Cross-document review: how a hero is raised in the first room (rule 18's "Why"). | Coordinating agent | — | Decided 2026-12-12 at the cross-document review (ruling R37): by a draught, Hero actions' rule 24a. Rule 18 is unchanged. Stands until the owner overrules it |
| Cross-document review: how another document's formula is cited. | Coordinating agent | — | Decided 2026-12-12 at the cross-document review (ruling R44): "formula 2, `edge`", Heroes and party's own name (Cross-References). Stands until the owner overrules it |
| Second review: which bearers each kind can lie on, and what happens when Heroes and party refuses a modifier. | Coordinating agent | — | Decided 2026-12-12 after the second review (ruling R47): rule 26 has a Bearers column; a kind is "both" only where Creature behaviour's rule 38 or this document's own modifiers say what it does to a creature; a modifier naming a hero's attribute bears on heroes only, so Cursed lies on heroes only and a curse on a creature waits for 11 Spells and schools. When Heroes and party refuses a modifier for any reason, the condition is not laid and "condition not laid" is announced with the answer `modifier refused` and the reason (rules 2, 5, 11 and 26; AC-24, AC-60, AC-61). Stands until the owner overrules it |
| What happens to a saved condition whose modifiers Heroes and party refuses when it is put back (rule 25)? | Agent team | | Decided 2026-12-13 by ruling R99 (ADR-0018 Decision 9): it is dropped and reported, the others are put back, nothing is announced, and the build goes on (Edge Cases; AC-63). Stands until the owner overrules it |
