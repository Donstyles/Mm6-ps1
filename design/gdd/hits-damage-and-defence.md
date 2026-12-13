# Hits, Damage and Defence

> **Status**: Approved
> **Author**: project owner + agents
> **Last Updated**: 2026-12-12
> **Last Verified**: 2026-12-12
> **Implements Pillar**: Pillar 4: Free Feet, Four Committed Hands; Pillar 2: Danger Is the Only Gate
> **Creative Director Review (CD-GDD-ALIGN)**: NOT RE-ASSESSED after the owner's rulings of 2026-12-12. The check of 2026-12-10, run by the authoring agent against the pillars as the design skill requires, returned CONCERNS, and two findings were revised then: Player Fantasy promised a telling blow "because the brute was open" while the rules delivered one three times in ten, so rule 16 made a blow on an open receiver telling every time; and Player Fantasy now gives Pillar 2's reading "before it is fought" to system 13. On 2026-12-12 the owner overruled three things (see Overview): heroes are never open, the two rows are gone, and a fall's cost is exponential. Rules 14, 16 and 23, formulas 2 and 7 and everything that leaned on them were rewritten, and the rewritten document has not been put through the check again. Concerns that still stand, in Open Questions: (1) Detailed Design, rule 14: which hero takes a blow is chance alone, while Player Fantasy says "Every blow has a reason". (2) Detailed Design, rule 12, with Edge Cases, "Walking backwards out of every blow": with no roll to hit and free feet, whether a monster is too strong for now rests wholly on the reach and closing speed that systems 12 and 13 set, so Pillar 2's gate could become a test of patience alone. (3) Formulas, "Yardsticks": Pillar 2 is served here by a table that binds no other document. No separate reviewer has read this document.

## Summary

Hits, damage and defence decides whether a blow lands, on whom, and how much
it hurts, by one set of rules for heroes and creatures. A blow lands when its
shape touches a body at the moment it is struck: no dice decide a miss. Dice
decide only how cleanly it lands. A blow that reaches the party falls on one
of the heroes still standing, each as likely as the next, unless a hero is
covering.
It exists because Pillar 4 says a hero's act has "a price if mistimed" and
Pillar 2 says a monster "must read as too strong before it is fought".

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Heroes and party, Party movement and camera, Game flow`

## Overview

Hits, damage and defence is the arithmetic of harm. Another system says "this
hero swings now", "this creature bites now", "this poison burns now" or "the
party has fallen nine metres". This system answers: who was touched, how
cleanly, how much health each one loses, and what else the blow did to them.
The same rules run whichever side strikes.

The system owns seven things:

- **The damage receiver**: the one description that a hero, a creature and
  anything else that can be harmed all fit.
- **Strikes**: the one form in which any system asks for harm to be done, and
  its four shapes (a reach, a shot, a burst, and a direct strike).
- **Whether a strike touches**: distance, angle, height and a clear line.
- **Who in the party takes a blow**: any hero still Standing, by chance,
  unless a hero is covering.
- **How cleanly a blow lands**: glancing, solid or telling.
- **How much it hurts**: the weapon's harm, the striker's might, armour and
  wards.
- **What else a blow does**: knocking a receiver out of its act, pushing it,
  and what a fall costs.

It does not own when a blow is struck or how long its wind-up is (8 Hero
actions, 12 Creature behaviour), which blows exist and their numbers (8, 11
Spells and schools, 13 Creature roster and threat reading, 22 Items, equipment
and inventory), lasting states such as poison (10 Conditions), a hero's health
and what Down means (7 Heroes and party), what defeat costs (15 Rest shrines,
defeat and return), or how a blow looks and sounds (31 Combat presentation
and feedback).

How the decisions in this document were made. The owner's instruction of
2026-12-08, verbatim: "Stop asking so many questions man. You have free reign.
You know what I want." No choice in this document was put to the owner as a
question. Each one is the authoring agent's, reasoned from the concept, the
pillars and the written design documents, and each stands until the owner
overrules it.

The owner's rulings of 2026-12-12. The first draft was summed up for the
owner in four points. They overruled three, verbatim:

- On a hero caught open taking a telling blow: "The same applies to a hero
  caught exposed. I dont like it." Heroes are never open (rule 16).
- On the party standing in two rows, with its facing deciding which row a
  blow falls on: "Dumb System." The rows are gone. A blow falls on any hero
  still Standing (rule 14).
- On a fall costing 6% of health for each metre: "Fall damage needs to be
  exponential". It is (rule 23, formula 7).

They said nothing against the other two: there is no roll to hit, and a blow
on an open creature is always telling. Those stand, and are listed first in
Open Questions with the rest.

The game needs this system before any fight can be built. The combat room,
the concept's go or no-go test, is Party movement and camera, Hero actions,
one creature, and this.

Alternative considered: roll to hit against an armour number, as the party
games of the period did. Rejected. The concept's half minute of play is
"timing each hero's committed swing or spell against the enemy's tells", and
"damage has to be earned". A swing that was timed well and then missed on a
die has not been earned or lost by anything the player did, and a creature's
blow that the player failed to step away from would teach nothing if it
sometimes missed by itself. Heroes and party left this question open for this
document and named its cost: Aim and Fortune need other jobs. They get them
in rule 15.

Alternative first chosen and then overruled: two rows inside the party's
body, with the party's facing deciding which row a blow falls on. The owner's
ruling is above. What stands is what the party games of the period did: any
hero still Standing may take a blow.

## Player Fantasy

**Every blow that lands on us has a reason I can name: where we stood, and
when.**

The moment: a brute raises its club. The player has learned that wind-up. They
step back out of its reach, the club comes down on bare paving, and while the
brute is still bent over it they step in and let the Hewer's maul go. It lands
as a telling blow, because the brute was open. Nothing in that exchange was
decided by a die the player could not see. They were out of reach when it
mattered and in reach when it mattered.

The other half is the blow that does land on the party. The player was slow,
or greedy, or stood their ground a moment too long. The blow falls on one of
the four, and it may be the Scrivener, who has a third of the Warden's
health. The player knows at once what they did wrong: they were in reach.
Which of the four it fell on is chance, and the player can steer it only
one way: by having the Warden cover the others (rule 14).

Pillar 4: "The party moves as one body and can always reposition; each hero's
attack or spell is a separate, committed, timeable act with a price if
mistimed." This system is the price, and it is also the reward.

Pillar 2: "that monster must read as too strong before it is fought". Showing
that before the fight is the work of Creature roster and threat reading (13).
This system makes the reading true: a party that ignores it loses most of a
hero's health to one blow, and the open road behind the party is the
answer to it.

This is a system the player feels through its results and reasons about
between fights. In a fight they should never need to think about its
arithmetic. Afterwards they should always be able to find out why a blow hurt
as it did (rule 25).

What this asks of the rest of the design:

- Creatures must show their wind-ups plainly and strike at one moment the
  player can learn (12).
- The picture must show which hero a blow fell on and how cleanly, without
  numbers (30, 31).
- Arithmetic must stay small enough to do in the head: whole numbers, one
  subtraction for armour, one percentage for a ward.

Framings considered and not chosen as the heart: "the numbers of an old party
game, live" (it describes the means, not the feeling) and "the wall of
shields" (it promises a formation game, and this is not one).

`creative-director` lens applied by the authoring agent from the concept's
pillars. The owner did not pick between the framings.

## Detailed Design

### Core Rules

`game-designer`, `systems-designer`, `ai-programmer`, `art-director` and
`gameplay-programmer` lenses were applied by the authoring agent before this
section was written. What each added is recorded after the rules, under
"Lenses".

**1. One rule for everyone.** Every loss of health in the game is worked out
here, by the same steps, whoever strikes and whoever is struck. A system that
wants to harm something describes a **strike** (rule 5) and gives it to this
system. No other system takes health away by its own arithmetic.

**2. Receivers.** Anything that can be harmed is a **receiver**. A hero is
one. A creature is one. A receiver has:

| What | Meaning | Who holds it |
|------|---------|--------------|
| A side | Rule 3 | Its owner's data |
| A body | An upright cylinder: where its feet are, its radius, its height | Party movement and camera for the party; 12 for a creature |
| Six stats | Rule 24 | Heroes and party's catalogue |
| "Can be harmed" | Yes or no, asked at the moment of the blow. One that died or went Down earlier in the same frame is still touched by that frame's later strikes and takes nothing (rule 27) | Its owner: 7 says a hero must be Standing; 13 says a creature must be alive |
| "Untouchable" | A receiver so marked is never touched by any strike | Its owner. Meant for the people of the sanctuary and for performers in a staged moment |
| "Open" | Rule 16. Creatures only | 12 Creature behaviour |
| A list of kinds it is immune to | Rule 18 | 13's data. Heroes have none |
| A Fortune edge | A whole number. A hero's is Heroes and party's formula 2 on final Fortune; a creature's is in 13's data, 0 unless stated | 7 and 13 |
| "Take harm" | A call with a whole amount and a reason. It answers with the amount really taken and whether the receiver went down | For a hero this is Heroes and party's "change health", whose answer gives both (its rule 8). For a creature it is 13's (its rule 4) |

Conditions (10) aim at a receiver, never at hero data, so that a condition
works alike on a hero and a creature.

**3. Sides.** Every receiver and every strike has a side: `party`, `hostile`,
`folk` or `world`.

- A strike names the sides it can harm. A strike from the party harms
  `hostile` unless its data says otherwise. A strike from a hostile creature
  harms `party`. A strike from the world (a trap, a fall, a rockfall) harms
  `party` and `hostile`.
- A strike never touches a receiver whose side it does not harm. So heroes do
  not hurt each other and a pack does not cut itself down, unless a strike's
  own data lists its striker's side. Even then no strike harms its own
  striker.
- `folk` are the people of the sanctuary and the roads. No strike in this
  document's defaults harms them.

**4. The party is one body holding four receivers.** The four heroes have no
bodies of their own. The party's body (Party movement and camera, rule 1:
0.4 m in radius, 1.8 m high) stands for all of them. When a strike touches
that body, rule 14 decides which hero or heroes take it. A strike made by a
hero starts from that same body.

**5. Strikes.** A strike is one request to do harm at one moment. It carries:

| Field | Meaning | Limits |
|-------|---------|--------|
| Striker | The receiver that strikes, or none for the world | |
| Side, and the sides it harms | Rule 3 | |
| Shape | Reach, shot, burst or direct, with that shape's numbers (rules 7 to 10) | |
| Harm, low and high | Whole numbers. The harm before anything is added or taken | 0 to `harm_cap` (999), low no more than high |
| Kind | Which kind of harm (rule 18) | A kind in the data |
| Uses might | Whether the striker's `might` is added | Yes or no |
| Rolls quality | Whether rule 15's roll is made. If not, the blow is solid | Yes or no. Direct strikes say no unless their data says yes |
| Lean | The strike's own push on rule 15's roll: a clumsy blow or a precise one | -40 to 40 |
| Most receivers | How many receivers it may harm. The party counts as one | 1 to `max_targets_limit` (8) |
| Falls on | When it touches the party: `one` hero, or `all` of them (rule 14) | |
| Jolt | How hard it knocks a receiver out of its act (rule 21) | 0 to 100 |
| Push | A speed at which it shoves what it lands on (rule 22) | 0 to 8 m/s |
| Ignores armour, ignores wards | For harm that no armour or ward could meet, such as a fall | Yes or no, each |
| Reason | The short word passed to "take harm": "blow", "shot", "blast", "fall", "return", "poison". A fall's is `fall` and a return to safe ground's is `return` (rule 23) | |
| Label | The words the account shows (rule 25): "Corm's maul" | Never empty |

A strike with a field outside its limits, an unknown kind, or no label is
refused and reported. It harms nobody. All of these fields come from data
files owned by the system that issues the strike.

**6. Four shapes.**

| Shape | What it is | Resolves |
|-------|-----------|----------|
| Reach | A swing, bite or thrust: a slice of ground in front of the striker | At once |
| Shot | A thing that flies: an arrow, a thrown stone, a bolt of fire | When it touches something |
| Burst | Everything within a distance of one point | At once |
| Direct | Named receivers, with no shape at all | At once |

A reach, a burst and a direct strike are each one moment. There is no strike
that stays dangerous over a stretch of time. The player can therefore learn
one thing about any blow: where not to be at the moment its wind-up ends.

**7. Reach.** A reach strike has a striker, the way the striker faces, a
**range**, a **half-angle** and a height band (from `reach_low` to
`reach_high` above the striker's feet; 0 to 2.2 m unless the data says
otherwise). It touches a receiver when all four of these hold (formula 1):

- **Distance**: the gap between the two bodies, edge to edge and measured
  flat, is no more than the range.
- **Angle**: some part of the receiver's body lies within the half-angle of
  the striker's facing. A striker standing inside the receiver's body always
  passes this test.
- **Height**: the receiver's body, from its feet to its top, overlaps the
  height band.
- **Sight**: rule 11.

For a hero's strike the striker's place and facing are the party body's. The
tilt of the view does not matter to a reach: a blade reaches what stands in
front of the party at the party's own height.

**8. Shots.** A shot has a starting point, a direction, a speed, a radius, a
range and a drop (how fast it falls; 0 flies straight). It moves on the world
clock.

- Each step, its whole path from where it was to where it is going is tested,
  so it cannot pass through anything however long the step.
- It stops at the first of these on its path: the world's solid ground and
  walls; a receiver that its sides let it harm and that can be harmed, or
  that died or went Down earlier in the same frame (it is touched and takes
  nothing, rule 27); the end of its range. Against the first and the last it is **spent** and harms
  nobody. The surface of deep water counts as ground here: a shot is spent
  there, though it passes over the water's edge (ADR-0010 Decision 7). Against a receiver it resolves on that receiver alone.
- It passes through receivers it cannot harm. A creature's arrow is not
  stopped by the creature in front of it.
- It never touches its own striker.
- The striker's `might`, `keenness` and Fortune edge are read when the shot
  leaves. The receiver's stats are read when it arrives.
- A shot goes on flying if its striker goes down.
- No more than `max_shots` (64) fly at once. A shot asked for beyond that is
  refused and reported.

Where a shot is aimed is the choice of the system that looses it: Hero
actions aims along the view line (Party movement and camera, rule 21), and
Creature behaviour aims its creatures' shots. This system only flies it.

**9. Bursts.** A burst has a centre and a radius. It touches every receiver
whose body comes within the radius of the centre, measured to the nearest
point of the body, and to which rule 11 gives a clear line. Every receiver it
touches takes the full harm (formula 9). There is no lesser harm toward the
edge: a burst is drawn on the ground as a ring, and the ring is the whole
truth.

**10. Direct strikes.** A direct strike names its receivers. Distance, angle
and sight are not tested. It is how harm with no blow behind it is done: a
condition burning each second (10), a fall (rule 23), a trap that has already
judged for itself that the party stepped on it. A named receiver that cannot
be harmed takes nothing. A direct strike that names the party falls as
rule 14 says, by its "falls on". A direct strike that names a hero harms
that hero alone.

**11. Sight.** A reach or a burst touches a receiver only if a straight line
from the strike's middle to the receiver's middle is not cut by the world's
solid ground and walls. For a reach the line starts at the striker's body, at
the middle of the height band. For a burst it starts at the centre. It ends
at the middle of the receiver's body. A burst whose centre is inside a
receiver's body touches that receiver without this test.

- Only the world blocks sight. Another receiver never does: a blade swung
  wide enough reaches the creature behind the first.
- So a pillar is shelter from a burst and a doorway is shelter from a reach
  that comes from one side of it.

**12. There is no roll to hit.** A strike that touches a receiver lands on
it. Nothing in this system makes a blow miss by chance. A blow misses because
the receiver was out of range, outside the angle, above or below the band,
behind a wall, or out of a shot's path.

**13. Which receivers a strike takes.** When a reach or a burst touches more
receivers than its "most receivers", it takes the nearest first. For a reach,
"nearest" is the smallest angle from the middle of the striker's facing, and
among equal angles the smallest gap. For a burst it is the smallest distance
from the centre to the nearest point of each body (formula 9's distance). A
party with no Standing hero takes no place in this count, because it is not
touched at all (rule 14). So a hero's single blow in a crowd falls on the
creature the party is facing most squarely. That is how the player chooses a
target: by turning.

**14. Who in the party takes a blow.** A blow that touches the party's body
falls on heroes who are Standing, by the strike's "falls on":

- `one`: one Standing hero takes it. Each Standing hero is as likely as the
  next (formula 2, rule 25). One number is drawn from this system's source
  of chance to choose whenever at least one hero can be chosen, also when
  exactly one can; none is drawn when none can. So where the source stands
  never depends on how many heroes are Standing or covering, and the same
  seed gives the same fight after a hero goes Down (ADR-0018 Decision 5;
  ruling R99).
- `all`: every Standing hero takes it, in the order of their slots.

Each hero who takes it takes the whole blow, with their own roll for quality
and their own armour. The harm is not shared out.

A blow on `one` chooses among the heroes who are Standing at that moment, and
`all` falls on those heroes, so a hero who is Down, or who went Down earlier
in the same frame, is never chosen (Heroes and party, rule 9). If no hero is
Standing the party is not touched at all. "Touched, takes nothing" (rule 27)
applies only to a direct strike that names the hero, and to a shot that
meets the party's body in the very frame in which its last Standing hero
went Down (rule 8): that shot stops there, and the hero who went Down last
in that frame (the highest slot, if one strike put several Down) is touched
and takes nothing. From the next frame on a shot flies on through.

Which slot a hero stands in, and which way the party faces, make no
difference to who is hit. The first draft put the heroes in two rows and let
the party's facing decide which row took a blow. The owner's ruling of
2026-12-12: "Dumb System." What stands is the rule of the party games this
one looks back to: anyone still on their feet may be struck. Facing still
decides what the party's own blows reach (rule 7), and where the party
stands still decides whether it is struck at all (rule 12).

- **Cover.** Hero actions may mark a hero as **covering**. While a covering
  hero is Standing, a blow that falls on `one` falls on that hero. If more
  than one is covering, each of them is as likely as the next. This system
  makes no hero cover; it only honours the mark. It is the hook for a
  Warden's shield. Hero actions' rule 23 is what uses it: the Warden's second
  act.

**15. Quality: glancing, solid or telling.** A blow that lands and "rolls
quality" lands in one of three ways:

| Quality | Harm and jolt are multiplied by | Push | What the player should read |
|---------|--------------------------------|------|-----------------------------|
| Glancing | `glance_mult` (0.5) | None | It skidded off; the receiver half slipped it |
| Solid | 1 | As the strike says | An ordinary hit |
| Telling | `telling_mult` (1.5) | As the strike says | It found the gap |

One whole number from 1 to 100 is rolled and the **lean** is added to it
(formulas 3 and 4). A total of `glance_line` (20) or less is glancing. A
total above `telling_line` (95) is telling. Anything between is solid.

The lean is the sum of four parts, held between -`lean_limit` and
+`lean_limit` (40):

| Part | Value |
|------|-------|
| The striker's `keenness` | A stat (rule 24). For a hero its base is 4 for each point of Aim edge |
| The receiver's `slip`, taken away | A stat. For a hero its base is 4 for each point of Quickness edge |
| Fortune | `fortune_lean` (2) for each point by which the striker's Fortune edge is above the receiver's; below, it counts against |
| The strike's own lean | From its data |

With no lean, 20 blows in 100 glance, 75 are solid and 5 are telling. At a
lean of +20 or more no blow glances. At a lean of -5 or less no blow is
telling.

None of this is used against an **open** receiver (rule 16): that blow is
telling, and no roll is made.

This is the job of three attributes. **Aim** makes a hero's blows land
cleanly more often. **Quickness** lets a hero half slip blows that reach
them. **Fortune** tips both a little. None of them can make a blow miss, and
none can save a hero who stood in reach. Heroes and party's rule 4 said
Fortune "may only touch a roll that the player can see explained"; rule 25
is that explanation.

**16. Open.** Creature behaviour may mark a creature **open** for a time:
one that has just struck and not yet recovered, or whatever else it judges
to be exposed. A blow that rolls quality and lands on an open creature is
**telling**, every time, and no roll is made for it. Keenness, slip, Fortune
and the strike's own lean play no part. That is the whole of it here. When a
creature is open, and for how long, belongs to 12. A creature whose data in
13 says so is never open.

This is the reward in "timeable": the one sure way to a telling blow is to
strike while the creature is still paying for its own. A strike that does
not roll quality, such as a poison's burn, is solid even on an open
creature.

**A hero is never open.** The first draft let a hero caught exposed take a
telling blow in the same way. The owner's ruling of 2026-12-12: "The same
applies to a hero caught exposed. I dont like it." Nothing a hero does makes
the blows that reach them land harder. A blow on a hero always rolls for
quality as rule 15 says. The price of a mistimed act is rule 21's stagger,
and whatever Hero actions adds. A mark of "open" on a hero is refused and
reported.

**17. How much it hurts.** For each receiver a strike lands on, in this
order (formula 5):

1. **Roll the harm.** One whole number, each as likely as the next, from the
   strike's low to its high.
2. **Add might.** If the strike "uses might", add the striker's `might`
   (rule 24). The result is never below 1.
3. **Multiply by quality.** Rule 15.
4. **Take off armour.** If the kind is one that armour meets (rule 18) and
   the strike does not ignore armour, take the receiver's `armour` away. But
   at least `armour_leak` (a quarter) of the blow always gets through,
   however thick the armour.
5. **Apply the ward.** Unless the strike ignores wards, reduce what is left
   by the receiver's ward against that kind, a percentage. A ward below zero
   is a weakness and makes the blow worse.
6. **Round once**, to the nearest whole number, halves upward. Hold the
   result between 1 and `harm_cap` (999).

A strike whose high harm is 0 does no harm at all and skips these steps: it
is a shove or a jolt and nothing more. A receiver immune to the kind takes 0
(rule 18).

Armour is a subtraction and not a percentage on purpose. A light blow loses
most of itself against armour and a heavy blow loses little, so the Hewer's
slow maul and the Outrider's quick blades are good against different
creatures, and the player can see why from two numbers.

**18. Kinds, armour and wards.** Every strike's harm is of one **kind**. The
kinds are a list in data. Each has a name, a label, and whether armour meets
it.

- This document defines one kind: `bodily`. It is the harm of weapons,
  claws, teeth, stones and falls. Armour meets it.
- Another system adds a kind at start-up by naming it. Spells and schools is
  expected to add its own. Each added kind brings one ward stat with it,
  named `ward_` and the kind's name, for heroes and for creatures (rule 24).
- A **ward** is a whole percentage from `ward_min` (-100) to `ward_max`
  (90). No ward stops a kind of harm entirely.
- **Immunity** is separate and is plain data on a receiver: a list of kinds
  that do it no harm. A blow of such a kind still lands, and is reported as
  landing, but takes 0, does not jolt and does not push. Immunity is for the
  thing a blade passes through. It must be shown as such (Visual/Audio
  Requirements), or the player cannot tell it from a miss.

**19. A blow that lands always hurts.** Outside immunity, the least harm a
landed blow can do is 1. No stack of armour and wards makes a receiver safe
to stand in front of.

**20. Applying harm.** This system works out every hit of a strike first.
Then, in the order the receivers were taken, it calls each receiver's "take
harm" with the amount and the strike's reason. The receiver answers with
what it really took, which is less when it had less health than that, and
whether it went down (for a hero, Heroes and party's rule 8). Health itself is never written here. What going down
means for a hero is Heroes and party's rule 9; for a creature it is 13's.

**21. Jolt and footing.** A strike has a **jolt** and a receiver has a
stat, `footing`. After harm is applied, the jolt is multiplied by the
quality's multiplier and rounded (formula 6). If the result is at least the
receiver's footing, the receiver is **staggered**.

- This system announces the stagger to the system that owns the receiver's
  acts (8 or 12). What it costs is theirs to say. It is meant to break off
  an act that is still in its wind-up.
- A receiver that went down from the blow is not staggered. Nor is one that
  was immune, or that took a strike with no jolt. A creature that dies of a
  hit is not also announced as staggered by that hit (ADR-0006 Decision 11;
  ruling R97).
- A receiver that has been staggered cannot be staggered again for
  `stagger_rest` (1.5 s on the world clock). Nothing can be held helpless
  by a rain of light blows: not a creature by the party, and not a hero by a
  pack.
- The rest runs from every stagger this system announces, whatever the
  receiver's own system made of it. A stagger that came too late to break
  anything, such as one in the frame a creature's tell releases (Creature
  behaviour, rule 3), still starts the rest (decided 2026-12-12 at the
  cross-document review, ruling R43).
- A footing above 150 can never be met, since the largest jolt is 100 and
  the largest multiplier 1.5. That is how a creature is made unshakable.

This is the price in "a price if mistimed". A hero caught in a long wind-up
by a heavy blow loses the act. The same rule lets the party break a
creature's wind-up with a heavy enough blow of its own.

**22. Pushes.** A strike with a push shoves what it lands on, away from the
blow's source and flat along the ground, unless the blow was glancing or the
receiver immune.

The **source** of a blow is the striker's body for a reach, the direction it
flew in from for a shot, and the centre for a burst. It is also what "strike
resolved" gives as where the blow came from (rule 26).

- If it landed on any hero, the party's body is pushed once, by Party
  movement and camera's rule 15, however many heroes the strike fell on.
  That rule holds the speed to its own limit (8 m/s) and lets the player
  keep walking throughout.
- If it landed on a creature, Creature behaviour is told the direction and
  the speed, and decides what a creature of that weight does about it.
- A burst centred within `bearing_dead_zone` (0.2 m) of the middle of the
  receiver has no direction to push in, and does not push.

A push can send the party off an edge. That is intended (Party movement and
camera, rule 11: "there is no unseen rail").

**23. Falls, and returns to safe ground.** Party movement and camera
announces a landing with the height fallen, and a return to safe ground with
its cause. This system sets what they cost.

- **A fall** of `safe_fall` (3.0 m) or less costs nothing. Just past that
  height it costs each Standing hero `fall_pct_start` (5%) of their health
  limit, and the cost doubles with every further `fall_double_m` (2.5 m), up
  to `fall_pct_max` (100%) (formula 7). The cost is exponential by the
  owner's ruling of 2026-12-12: "Fall damage needs to be exponential". A
  drop a little too high stings. A long one kills.
- The loss is a direct strike of the `bodily` kind that ignores armour and
  wards and rolls nothing, with the reason `fall`. It is charged in the
  movement step of the frame in which Party movement and camera announces
  the landing, after bodies move and shots step (rule 27). A fall of 13.8 m
  or more takes the whole limit:
  it puts every Standing hero Down whatever their health, and so the party
  (Heroes and party, rule 10).
- **A return to safe ground** costs by the cause Party movement and camera
  announces with it, from its closed list (its rule 17). `fell_out` (below
  the area's lowest point) and `cannot_stand` (in deep water, or a place
  marked as one the party cannot stand) cost each Standing hero
  `return_pct` (15%) of their health limit, in the same way as a fall (a
  direct strike of the `bodily` kind that ignores armour and wards and rolls
  nothing), but with the reason `return`, not `fall`, and never take
  a hero below 1 health (formula 8). `stuck`, for a body held inside
  something solid, or for a body sliding off a creature's top with no room
  on the side it came from (Party movement and camera, rule 17 and rule 14;
  ruling R71), costs nothing: that is the world's mistake, not the
  player's. A cause added to that list later costs nothing until this rule
  names it.
- The two are priced differently on purpose. A fall takes the party
  somewhere, often a short way down, and its cost is the price of that
  short cut. A return takes the party nowhere: it is put back where it
  stood.
- Both costs are a share of each hero's own limit, so a fall is as bad for
  the Warden as for the Scrivener.
- If a landing and a return come within `fall_merge_time` (1.0 s) of each
  other, in either order, each hero pays in total only the larger of the two
  costs. The first is charged when it happens. At the second, only what its
  cost exceeds the first cost by is charged (formula 8), and the second
  keeps its own hold: a return never takes a hero below 1 health; a fall
  may put a hero Down, and a fall of 13.8 m or more still does.

What a fall costs at the starting values:

| Height fallen | Share of the health limit |
|---------------|---------------------------|
| 3 m or less | Nothing |
| 5.5 m | 10% |
| 8 m | 20% |
| 10.5 m | 40% |
| 13 m | 80% |
| 13.8 m and more | All of it |

The height a fall is charged for is the whole height from where the fall
began to the ground it reached. Touching a creature's top is not a landing:
a body that comes down on a creature slides off and falls on, and its one
landing is announced where it reaches ground (Party movement and camera,
rule 14; ruling R71). So a creature never softens a fall.

A creature's fall is charged the same way, by Creature behaviour's rule 37:
a direct strike of the `bodily` kind with the reason `fall`, for what
formula 7 gives on the creature's own health limit, held to `harm_cap`
(ruling R67).

**24. This system's stats.** Six stats are added to Heroes and party's
catalogue at start-up (its rule 12), each once for heroes and once for
creatures. The catalogue is keyed by a stat's name and its kind of bearer
together, so one name may be entered once for each kind (its rule 12). All
are tier 2 and whole numbers. Any system may put modifiers on
them by Heroes and party's rules 13 to 16: armour from what is worn (22), a
blessing, a condition that blinds or slows (10).

| Stat | What it does | A hero's base | Lowest to highest |
|------|-------------|---------------|-------------------|
| `might` | Added to the harm of a strike that "uses might" | `might_per_edge` (2) for each point of Brawn edge | -20 to 200 |
| `keenness` | The striker's part of the lean | `lean_per_edge` (4) for each point of Aim edge | -100 to 100 |
| `slip` | The receiver's part of the lean | `lean_per_edge` (4) for each point of Quickness edge | -100 to 100 |
| `armour` | Taken off bodily harm | 0 | 0 to 200 |
| `footing` | What a jolt must reach to stagger | `hero_footing` (20) | 0 to 200 |
| `ward_bodily` | Per cent taken off bodily harm after armour | 0 | -100 to 90 |

The three bases that come from attributes are formula 10. A creature's bases
are plain numbers in 13's data. A creature has no attributes.

**The starting kit.** Until Items, equipment and inventory exists, heroes
would have no armour at all. As a stand-in this system puts these flat
modifiers on each hero when the party is built, with the label "Starting
kit". Where the table says 0, no modifier is added.

| Calling | `armour` | `footing` |
|---------|----------|-----------|
| Warden | +4 | +25 |
| Hewer | +3 | +10 |
| Outrider | +2 | 0 |
| Wayfarer | +2 | +5 |
| Tender | +1 | 0 |
| Scrivener | 0 | -5 |

When 22 exists it takes these away and what the hero wears replaces them.

**25. Chance, and the account of a blow.** This system uses chance in three
places and no others: which hero takes a blow, the roll
for quality, and the roll for harm. All three draw from one source of
numbers that belongs to this system, and a test can supply the numbers
itself.

For every hit, this system keeps an **account**: the strike's label, who
struck and who was struck; for a hero, the odds of it being this
hero; whether the receiver was open, or else the roll for
quality and each part of the lean by name;
the harm rolled and the range it came from; the might added; the quality's
multiplier; how much armour took off, and whether the leak applied; the ward
and its percentage; the harm worked out and the harm really taken; the jolt
against the footing; the push. The last `account_keep` (32) accounts can be
read by any system. Where the player reads them is for Combat presentation
and feedback and Hero menus to say. Nothing about a blow is hidden. The kept
accounts are emptied each time a party is made ready: a new game, a load, or
"Try again" (ADR-0005 Decision 5).

**26. What it tells the others.**

| Told to | What | When |
|---------|------|------|
| The system that issued the strike | The list of hits: receiver, quality, harm worked out, harm taken, went down, staggered, pushed, immune, and the place where the blow met the receiver's body. Or that it touched nothing | As the answer to the strike. For a shot, when it resolves or is spent |
| Everyone who listens | **Strike resolved**: the same list, each hit with its place, and with the shape, the kind, the strike's reason word (rule 5, for example `fall`) and where the blow came from | After every hit of the strike has been applied |
| Everyone who listens | **Whiff**: a reach or a burst that touched nothing; a shot that was spent, and where | At that moment |
| The owner of a receiver's acts | **Staggered** (rule 21) | After the harm |
| Party movement and camera, or 12 | A push (rule 22) | After the harm |

The **place** of a hit is the point where the blow met the receiver's
body: for a shot, where its path met the body; for a reach, the point of
the body nearest the striker, at the height of the body's middle; for a
burst, the point of the body nearest the burst's centre; for a direct
strike, the receiver's middle. A hero has no body of its own (rule 4), so
for a hit on a hero the body is the party's body: a direct strike on a hero
has its place at the party body's middle, and a reach's at the point of the
party body nearest the striker. The reason word lets a listener tell a fall
from a return to safe ground and from a trap's direct strike, which are
otherwise alike. Both were added 2026-12-12 at the cross-document review
(ruling R24), because Combat presentation and feedback draws and sounds a
blow at its place and plays the hard landing for the reason `fall` only. A
return carries the reason `return` (rule 23; ruling R48), so it plays no
hard landing.

Each hit also says whether armour **turned** the blow: whether armour took
off `turned_share` (half) or more of it. It changes nothing in the
arithmetic. It is there so that a blow on thick armour can look and sound
like one.

The system that issued the strike uses the list to do what this system does
not: lay a condition on a receiver that was hit (10), spend a charge, start
a recovery. The answer is only recorded when it is told; for a reach, a
burst or a direct strike the issuer reads it in the same step and lays what
the strike carries in the frame of the hit, but a shot resolves in the
shots' step, after the issuer's, so what a shot carries is laid at the
issuer's next step, one frame after the hit (ADR-0006 Decision 11; ADR-0010
Decision 11). The harm itself is done in the frame of the hit, and the lay
comes whether or not the striker still stands or lives (Edge Cases, "If a
shot is in flight when its striker goes down"), but never on a creature
that has died (ruling R97, point 10). Heroes and party announces the changes of health, a hero going
Down and the party going down; this system does not repeat them.

**27. Time and order.** This system keeps time on Game flow's world clock
only (`design/gdd/game-flow.md`, rule 5).

- A strike issued while the world is not Running is refused and reported. A
  shot in flight holds still while the world is stopped and goes on when it
  runs.
- All strikes issued in one frame are tested against where every body is in
  that frame, and resolve in the order they were issued.
- A receiver that died or went Down earlier in a frame is still touched by
  that frame's later strikes, and takes nothing from them. Such a hit rolls
  no quality, works out no harm, does not call "take harm", and neither
  staggers nor pushes; it is in the list of hits with harm taken 0. The
  strike touched something, so it is not a whiff, as a strike on an immune
  receiver is not. A receiver that died or went Down in an earlier frame is
  not touched (rule 2). Decided 2026-12-12 after the second
  cross-document run (ruling R72).
- Inside one world frame the order is: heroes' releases first (Hero
  actions' clocks, releases, holds, recoveries and presses), then
  creatures' strikes, then conditions' ticks, then movement. A creature's
  tell that ends in a frame releases in that frame. So every strike that
  heroes, creatures and conditions issue in a frame is tested before that
  frame's movement, and a hero's release in the frame a blow staggers that
  hero or puts them Down still stands: the release began before the blow
  landed.
- The movement step has an order of its own: bodies move; then shots in
  flight step, and each resolves where its path meets a receiver; then
  landings are charged (a fall's harm, rule 23), and with them the harm of
  a return to safe ground (the reason `return`, rule 23). A shot that meets a
  receiver in a frame therefore resolves after that frame's condition
  ticks. Decided 2026-12-12 at the cross-document review (ruling R40).
- A striker that went down or died in an earlier frame is refused. One that
  went down or died earlier in the same frame, before it issued its strike,
  still strikes, and the strike resolves. Two fighters who strike each other
  in the same frame both land. Decided 2026-12-12 at the cross-document
  review (ruling R26); Creature behaviour's rule 3 says the same.
- All of this, the movement step included, happens before Heroes and
  party's end-of-frame count of who is still Standing (its rule 10).

**28. What is saved.** Nothing. Stats are rebuilt by Heroes and party. A
shot in flight is not saved: a loaded world has none. The source of chance
is not saved, so a blow loaded and struck again may land differently.

**29. Leaving an area.** When the party leaves an area (3 World structure
and area loading), every shot in flight there is spent.

**Lenses.** What each role added before the rules were written:

- `game-designer`: the player's two decisions in a fight are where to stand
  and when to commit. Rules 12, 16 and 21 give each of those a cost and a
  reward. The player cannot block, parry or dodge by a button here; if Hero
  actions adds a guard, it does so through rule 14's cover and through
  modifiers on these stats.
- `systems-designer`: one pipeline with a fixed order (rule 17) and one
  rounding; two stats for the two sides of the roll, so that gear and
  conditions have something to change; a floor of 1 and a cap; no percentage
  multiplied by another percentage.
- `ai-programmer`: a creature's blow is one moment at the end of a wind-up,
  which is what makes a tell readable. Rule 21's rest and Open Questions'
  note on how many of a pack may strike at once are there so that a pack
  cannot remove the player's time to react.
- `art-director`: three qualities need three plainly different marks, and
  immunity a fourth (rules 15 and 18). The ring of a burst is its true edge
  (rule 9). A shot is a made thing with thickness, never a flat card
  (art bible, amendment of 2026-12-10).
- `gameplay-programmer`: bodies are upright cylinders, so whether a strike
  touches is arithmetic on positions and needs no physics query. Only sight
  and a shot's path against the world need the engine, and both can be done
  with a ray (see Open Questions for what the engine reference does not
  cover). Everything is on the world clock, and a shot's path is swept, so
  results do not change with the frame rate.

### States and Transitions

A strike of the three instant shapes has no states: it is issued, resolved
and answered within one frame. A shot has three.

| State | Entered when | Left when | To |
|-------|-------------|-----------|----|
| Flying | It is issued and accepted | Its path meets a receiver it can harm | Resolved |
| Flying | | Its path meets the world, its range ends, the party leaves the area, or a save is loaded | Spent |
| Resolved | | At once: the hit is worked out, applied and answered | Gone |
| Spent | | At once: a whiff is announced and answered. No whiff is announced when the party left the area or a save was loaded | Gone |

What this system reads of a receiver at the moment of a blow:

| The receiver is | A strike that touches it |
|-----------------|--------------------------|
| Able to be harmed | Lands (rules 15 to 22) |
| Open as well (creatures only) | Lands as a telling blow with no roll, if the strike rolls quality |
| Within `stagger_rest` of its last stagger | Lands; cannot be staggered |
| Immune to the strike's kind | Lands for 0; no jolt, no push |
| Not able to be harmed since an earlier frame (a hero who is Down, a dead creature) | Is not touched. A shot flies on through |
| Put Down or killed earlier in this same frame | Is touched and takes nothing: no quality, no harm, no stagger, no push. Listed with harm taken 0. Not a whiff (rule 27) |
| Untouchable | Is not touched. A shot flies on through |

The steps of one strike, in order:

| Step | What happens | Rule |
|------|-------------|------|
| 1 | The strike's fields are checked. A bad strike is refused | 5 |
| 2 | The receivers it touches are found | 7 to 11 |
| 3 | The nearest are taken, up to "most receivers" | 13 |
| 4 | If the party is among them, heroes are chosen | 14 |
| 5 | For each hit: quality, then harm | 15 to 19 |
| 6 | For each hit, in order: "take harm" is called | 20 |
| 7 | For each hit: stagger, then push | 21, 22 |
| 8 | The accounts are kept; the answer and the announcements go out | 25, 26 |

### Interactions with Other Systems

| System | Flows in | Flows out | Rules |
|--------|----------|-----------|-------|
| 7 Heroes and party | Final attributes as edge; who is Standing; the health limit; the catalogue and its modifier rules | Six stats for heroes; the starting kit's modifiers; "change health" with the harm already worked out and whole | 2, 14, 20, 23, 24 |
| 2 Party movement and camera | Where the body is and how it faces; the landing and the return to safe ground | A push | 4, 7, 22, 23 |
| 6 Game flow | The world clock; whether the world is Running | Nothing | 27 |
| 8 Hero actions | Strikes made by heroes; which hero is covering | The answer to each strike; "staggered" for a hero | 5, 14, 21, 26 |
| 12 Creature behaviour | Strikes made by creatures; each creature's body; which creature is open | The answer; "staggered" and "pushed" for a creature | 2, 5, 16, 21, 22 |
| 13 Creature roster and threat reading | A creature's side, stat bases, Fortune edge, immunities, health and "take harm" | Six stats for creatures | 2, 18, 24 |
| 10 Conditions | Direct strikes for harm over time; modifiers on this system's stats; one kind of harm, `venom`, which armour does not meet | The answer; a ward stat, `ward_venom`; "strike resolved", to end what harm ends; a hit's entry and its strike's shape, passed on by the system that struck | 5, 10, 18, 24, 26 |
| 11 Spells and schools | Strikes made by spells; new kinds of harm | The answer; a ward stat for each new kind | 5, 18 |
| 22 Items, equipment and inventory | Modifiers on this system's stats; a weapon's strike data (through 8) | Nothing. It takes over from the starting kit | 24 |
| 3 World structure and area loading | "The party has left the area" | Nothing | 29 |
| 30 HUD | Nothing | "Strike resolved": which hero a blow fell on, how cleanly, and where it came from; "staggered" for a hero | 14, 21, 26 |
| 31 Combat presentation and feedback | Nothing | "Strike resolved", with each hit's place and the strike's reason word; "whiff"; the accounts | 25, 26 |
| 15 Rest shrines, defeat and return | Nothing directly. It hears "party down" from 7 | Nothing | 20 |

Checked against the written documents: Heroes and party's rule 8 asks for
amounts "already worked out and already whole", which rule 17's single
rounding gives; its rule 9 says a Down hero "is not chosen to take a blow"
and leaves that to this system (rule 14 here); its rule 12 names "defence
(9)" as a stat another system adds (rule 24 here). Party movement and
camera's rule 15 takes a push of "a speed and a direction, no more than
`push_speed_max`" (rule 22 here) and its rules 11 and 17 hand the cost of a
fall and of a return to this system (rule 23 here). Game flow's rule 5 puts
"anything in flight" on the world clock (rules 8 and 27 here), and its rule
13 says a fight is no mode of its own: nothing in this document asks for
one.

## Formulas

`systems-designer` lens applied by the authoring agent: every formula below
was worked at its lowest input, its highest and at zero, and what that found
is noted under each. Every number is a starting value. None has been tried in
a running game.

Angles are in degrees. "Flat" means measured along the ground, ignoring
height. `round_half_up` rounds to the nearest whole number, halves upward.

### 1. Whether a reach touches

The reach_touches formula is defined as:

`gap = flat_distance − striker_radius − receiver_radius`

`off_angle = 0 if flat_distance ≤ receiver_radius, else max(0, bearing − asin(min(1, receiver_radius / flat_distance)))`

`reach_touches = gap ≤ range AND off_angle ≤ half_angle AND bands_overlap AND sight_clear`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| flat_distance | float | 0–200 m | calculated | Between the middles of the two bodies, flat |
| striker_radius | float | 0.1–3 m | data file | The striker's body. The party's is `body_radius`, 0.4 (Party movement and camera) |
| receiver_radius | float | 0.1–3 m | data file | The receiver's body |
| range | float | 0.3–8 m | data file | The strike's range, edge to edge. Owned by the system that issues the strike |
| bearing | float | 0–180° | calculated | The flat angle between the striker's facing and the direction to the receiver's middle |
| half_angle | float | 5–180° | data file | The strike's half-angle. 180 reaches all round |
| bands_overlap | yes/no | | calculated | The receiver's body, feet to top, overlaps `reach_low` to `reach_high` above the striker's feet |
| sight_clear | yes/no | | calculated | Rule 11 |

**Output Range:** yes or no. A striker standing inside the receiver's body
(flat_distance no more than receiver_radius) passes the distance and angle
tests whatever its facing. `min(1, …)` keeps the angle defined when the
bodies overlap.
**Example:** The party (radius 0.4) faces north. A wolf (radius 0.35) stands
1.9 m away, 30° to the right. A blade has range 1.4 m and half-angle 35°.
gap = 1.9 − 0.4 − 0.35 = **1.15 m**, within 1.4. The wolf's body is
asin(0.35 / 1.9) = 10.6° wide to each side, so off_angle = 30 − 10.6 =
**19.4°**, within 35. On level ground with nothing between, the blade
touches. With the wolf at 50° to the right, off_angle = 39.4° and it does
not: the player has to turn.

### 2. Which hero takes a blow

The hero_chance formula is defined as:

`hero_chance = 0 if the hero is not Standing; otherwise 1 / covering if this hero is covering; 0 if another hero is covering and this one is not; otherwise 1 / standing`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| standing | int | 0–4 | calculated | How many heroes are Standing at the moment of the blow, a hero put Down earlier in the same frame not counted (Heroes and party, rule 9; rule 14) |
| covering | int | 0–4 | calculated | How many Standing heroes Hero actions has marked as covering (rule 14) |

**Output Range:** 0 to 1 for each hero. The chances of the Standing heroes
add up to 1. With no hero Standing the party is not touched and the formula
is not used. It applies to a blow that falls on `one`. A blow that falls on
`all` lands on every Standing hero. One number is drawn for the choice
whenever at least one hero can be chosen, one included, and none when no
hero can (rule 14).
**Example:** All four stand and nobody covers: each takes a given blow one
time in four. Aldith goes Down: Corm, Wenna and Tobin each take one in
three. Corm covers: every blow that falls on `one` falls on Corm. Only Corm
stands, or only Corm covers: he takes it, and one number is still drawn.

### 3. The lean

The lean formula is defined as:

`lean = clamp(keenness − slip + fortune_lean × (striker_fortune_edge − receiver_fortune_edge) + strike_lean, −lean_limit, lean_limit)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| keenness | int | -100–100 | calculated | The striker's final `keenness`. 0 for a strike with no striker |
| slip | int | -100–100 | calculated | The receiver's final `slip` |
| fortune_lean | int | 0–4 | data file | Lean for each point of difference in Fortune edge. Starting value 2 |
| striker_fortune_edge, receiver_fortune_edge | int | -3–22 | calculated | Heroes and party's formula 2 on final Fortune; a creature's from 13's data. 0 for no striker |
| strike_lean | int | -40–40 | data file | The strike's own |
| lean_limit | int | 20–60 | data file | Starting value 40 |

**Output Range:** -40 to 40. At the starting values the parts can add up to
anything from -290 to 290, which is why the result is held. The lean is not
used at all against an open receiver (formula 4).
**Example:** Wenna the Outrider (Aim 16, so edge 1 and `keenness` 4; Fortune
10, edge 0) strikes a wolf whose `slip` is 8 and whose Fortune edge is 0.
The blade's own lean is 0. lean = 4 − 8 + 2 × 0 + 0 = **-4**. An Outrider
with Aim 22 (edge 3, `keenness` 12) would have a lean of **+4** against the
same wolf.

### 4. Quality

The quality formula is defined as:

`total = roll + lean`

`quality = telling if is_open; otherwise glancing if total ≤ glance_line; telling if total > telling_line; otherwise solid`

From which, for a receiver that is not open, the chances follow:

`glancing_pct = clamp(glance_line − lean, 0, 100)`

`telling_pct = clamp(100 − telling_line + lean, 0, 100)`

`solid_pct = 100 − glancing_pct − telling_pct`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| roll | int | 1–100 | calculated | One whole number, each as likely as the next (rule 25) |
| lean | int | -40–40 | calculated | Formula 3 |
| glance_line | int | 0–40 | data file | Starting value 20 |
| telling_line | int | 80–100 | data file | Starting value 95 |
| is_open | yes/no | | calculated | Rule 16. When yes, no roll is drawn and the lean is not used |

**Output Range:** one of three. With the starting values:

| Lean | Glancing | Solid | Telling | Harm on average, as a multiple |
|------|----------|-------|---------|-------------------------------|
| -40 | 60% | 40% | 0% | 0.70 |
| -20 | 40% | 60% | 0% | 0.80 |
| 0 | 20% | 75% | 5% | 0.925 |
| +10 | 10% | 75% | 15% | 1.025 |
| +20 | 0% | 75% | 25% | 1.125 |
| +40 | 0% | 55% | 45% | 1.225 |
| Open, whatever the lean | 0% | 0% | 100% | 1.5 |

The last column is glancing × 0.5 + solid × 1 + telling × 1.5. From the
worst lean to the best, a striker's harm changes by a factor of 1.75.
Striking a receiver while it is open is worth 1.5 against 0.925 at lean 0,
about three fifths more, and more than the best lean gives (1.225). Standing
out of reach is worth more again: the blow does not land. Where you stand
first, when you strike second, what the hero is third: that ordering is the
point.

`glance_line` must stay below `telling_line`, and the two percentages can
never add up to more than 100 while it does, because the lean moves both
the same way.
**Example:** Wenna's lean of -4 against the wolf. A roll of 24 gives 20:
**glancing**. A roll of 25 gives 21: **solid**. Rolls 1 to 24 glance: 24
blows in 100. Only a roll of 100 gives a total above 95, namely 96:
**telling**, 1 blow in 100, as telling_pct = 100 − 95 − 4 = 1 says.

### 5. Harm

The harm formula is defined as:

`raw = max(1, rolled + might × uses_might)`

`struck = raw × quality_mult`

`through = struck if armour does not apply, else max(struck × armour_leak, struck − armour)`

`harm = clamp(round_half_up(through × (1 − ward / 100)), 1, harm_cap)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| rolled | int | 0–999 | calculated | One whole number from the strike's low harm to its high, each as likely as the next |
| might | int | -20–200 | calculated | The striker's final `might`; read at launch for a shot; 0 for no striker |
| uses_might | int | 0 or 1 | data file | The strike's |
| quality_mult | float | 0.5, 1 or 1.5 | data file | `glance_mult`, 1, or `telling_mult` by formula 4. 1 if the strike does not roll quality |
| armour | int | 0–200 | calculated | The receiver's final `armour`. Applies if the kind is one armour meets and the strike does not ignore armour |
| armour_leak | float | 0.1–0.5 | data file | The share of a blow that always gets through armour. Starting value 0.25 |
| ward | int | -100–90 | calculated | The receiver's final ward against the strike's kind; 0 if the strike ignores wards |
| harm_cap | int | 999 | constant | The same as Heroes and party's `pool_limit_cap`: no blow needs to be larger than the largest pool |

**Output Range:** 1 to 999 for any strike whose high harm is above 0. A
strike whose high harm is 0 gives 0 without using this formula, and so does
a blow on an immune receiver (rules 17 and 18).

Worked at the edges. Lowest: a roll of 0 with a might of -20 gives raw 1,
by the `max`; glancing makes it 0.5; armour of 200 leaves the leak, 0.125; a
ward of 90 leaves 0.0125; rounded 0; held to **1**. Highest: 999 + 200 =
1,199; telling makes 1,798.5; no armour; a ward of -100 doubles it to 3,597;
held to **999**. Armour helps against a blow until it reaches three
quarters of the blow: beyond that the leak sets the floor and more armour
does nothing against that blow.

The harm figures of weapons and creatures in the examples are illustrations.
They belong to 8, 13 and 22.

**Example A:** Corm the Hewer (Brawn 18, edge 2, `might` 4) swings a maul of
14 to 22 at a wolf with `armour` 2 and no ward. He rolls 17. raw = 21.
Solid: struck = 21. through = max(5.25, 19) = 19. harm = **19**.

**Example B:** Wenna (`might` 0) cuts with a blade of 4 to 7 at a shelled
creature with `armour` 6. She rolls 5 and the blow is glancing: struck =
2.5. through = max(0.625, -3.5) = 0.625. Rounded, **1**. Her blades are the
wrong tool, and the two numbers 5 and 6 say why.

**Example C:** A brute's club of 18 to 26 comes down on Tobin the Scrivener
(`armour` 0). It rolls 22 and is telling: struck = 33. harm = **33** of his
36 health.

**Example D:** A bolt of fire of 8 to 12 (a kind that 11 would add; armour
does not meet it) rolls 10, solid, on a creature whose ward against fire is
-50. harm = round_half_up(10 × 1.5) = **15**.

### 6. Whether a blow staggers

The staggered formula is defined as:

`jolt_now = round_half_up(jolt × quality_mult)`

`staggered = jolt > 0 AND jolt_now ≥ footing AND NOT resting AND NOT went_down AND NOT immune`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| jolt | int | 0–100 | data file | The strike's |
| quality_mult | float | 0.5, 1 or 1.5 | data file | As in formula 5 |
| footing | int | 0–200 | calculated | The receiver's final `footing` |
| resting | yes/no | | calculated | The receiver was staggered less than `stagger_rest` (1.5 s) ago on the world clock |
| went_down, immune | yes/no | | calculated | From this same hit |

**Output Range:** yes or no. `jolt_now` is 0 to 150, so a footing above 150
is never met. A jolt of 0 never staggers, even at footing 0.
**Example:** A brute's club has a jolt of 50. Aldith the Warden's footing is
20 + 25 from her kit = 45. A solid blow: 50 ≥ 45, **staggered**. A glancing
one: 25, **not**. A wolf's bite has a jolt of 10. On Tobin (footing 20 − 5 =
15) a solid bite does nothing to his casting; a telling one, 15 ≥ 15,
**breaks it**.

### 7. What a fall costs

The fall_harm formula is defined as:

`fall_pct = 0 if height ≤ safe_fall, else min(fall_pct_max, fall_pct_start × 2 ^ ((height − safe_fall) / fall_double_m))`

`fall_harm = min(max_health, harm_cap, ceil(round(max_health × fall_pct / 100, 3)))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| height | float | 0–200 m | calculated | The height fallen, from Party movement and camera's landing announcement |
| safe_fall | float | 1–6 m | data file | Starting value 3.0 |
| fall_pct_start | float | 2–10 | data file | Per cent of the health limit that a fall just past `safe_fall` costs. Starting value 5 |
| fall_double_m | float | 1.5–5 m | data file | The further height over which the cost doubles. Starting value 2.5 |
| fall_pct_max | float | 50–100 | data file | The most a fall may cost. Starting value 100: a long fall takes everything |
| max_health | int | 1–999 for a hero; 1–`creature_health_max` (20,000) for a creature | calculated | The final health limit of the one who fell: a hero's is Heroes and party's formula 3 and its modifiers; a creature's is Creature roster and threat reading's `max_health` (its `creature_health_max`). The result is never above `harm_cap` |
| harm_cap | int | 999 | constant | Formula 5's cap. It only bites for a creature whose limit is above 999 |

**Output Range:** 0 to `max_health`, and never above `harm_cap` (999), for
each Standing hero or for the creature that fell. A creature's fall is
charged by this formula on its own limit (Creature behaviour, rule 37;
ruling R67). The curve is
exponential: each further 2.5 m doubles the cost, so the last metres of a
fall matter far more than the first. With the starting values the cost
reaches the whole limit at 3 + 2.5 × log2(100 / 5) = 13.8 m.

`round(…, 3)` rounds the product to the nearest thousandth before the
ceiling, so that a share which comes out as a whole number is not pushed up
by noise in the arithmetic. The share is held at `fall_pct_max` before it is
multiplied, so no height is too great to work out.

The cost is not continuous at `safe_fall`: at 3.0 m it is nothing and just
past it 5%. That step is intended. It makes "safe" a line that a level
designer can build to and a player can learn.

| Height | fall_pct | Aldith (108) | Corm (92) | Wenna (63) | Tobin (36) |
|--------|----------|--------------|-----------|------------|------------|
| 3.0 m | 0 | 0 | 0 | 0 | 0 |
| 5.5 m | 10% | 11 | 10 | 7 | 4 |
| 8 m | 20% | 22 | 19 | 13 | 8 |
| 10.5 m | 40% | 44 | 37 | 26 | 15 |
| 13 m | 80% | 87 | 74 | 51 | 29 |
| 15.5 m | 100% | 108 | 92 | 63 | 36 |

**Example:** The party walks off an 8 m drop. fall_pct = 5 × 2 ^ ((8 − 3) /
2.5) = 5 × 4 = 20%. Aldith (limit 108) loses ceil(21.6) = **22**. Tobin
(limit 36) loses ceil(7.2) = **8**. From 13 m the same sum gives 80%: 87 and
29, which a party at full health survives and a hurt one does not. From
15.5 m it gives 160%, held to 100%: everyone is Down.

**Example (a creature):** a creature with a health limit of 20,000 falls
200 m, the longest height this formula takes. fall_pct = 5 × 2 ^ ((200 −
3) / 2.5), far above 100, held to 100%. 20,000 × 100 / 100 = 20,000, which
is held to `harm_cap`: it loses **999**.

### 8. What a return to safe ground costs

The return_harm formula is defined as:

`return_cost = ceil(round(max_health × return_pct / 100, 3))`

`return_harm = min(return_cost, health − 1)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| max_health | int | 1–999 | calculated | The hero's final health limit |
| return_pct | float | 0–40 | data file | Starting value 15. At 0 a return is free |
| health | int | 1–999 | calculated | The hero's health now. Only Standing heroes are charged |

**Output Range:** 0 to `health − 1`. A hero at 1 health loses nothing. A
return never puts a hero Down. The formula is charged for the causes
`fell_out` and `cannot_stand` of Party movement and camera's rule 17, as a
direct strike with the reason `return`; the cause `stuck` costs nothing
(rule 23).
**Example:** Aldith (limit 108) has 60 health when the party walks into a
chasm: ceil(16.2) = 17, leaving **43**. Tobin (limit 36) has 4: ceil(5.4) =
6, held to 3, leaving **1**.

`round(…, 3)` guards the ceiling against noise, as in formula 7.

When a landing and a return come within `fall_merge_time` of each other,
in either order, each hero is charged the first when it happens and, at the
second, `max(0, second_cost − first_cost)`, held as the second is held:
`min(…, health − 1)` if the second is a return; nothing more if it is a
fall. A landing's cost is `fall_harm` (formula 7). A return's cost is
`return_cost`, before the hold at `health − 1`, or 0 for the cause `stuck`.
Because the costs are compared and not the amounts taken, a fall that takes
the whole limit still puts a hero Down after a return. **Example:** Aldith
(108, full) is returned with the cause `cannot_stand` (17, leaving 91) and lands from 8 m
0.5 s later: she is charged 22 − 17 = 5, leaving 86.

### 9. Whether a burst touches

The burst_touches formula is defined as:

`flat_part = max(0, flat_distance − receiver_radius)`

`up_part = 0 if feet ≤ centre_height ≤ top, else min(|centre_height − feet|, |centre_height − top|)`

`burst_touches = sqrt(flat_part² + up_part²) ≤ radius AND sight_clear`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| flat_distance | float | 0–200 m | calculated | From the burst's centre to the middle of the receiver's body, flat |
| receiver_radius | float | 0.1–3 m | data file | The receiver's body |
| centre_height, feet, top | float | any | calculated | The height of the burst's centre, and of the bottom and top of the receiver's body |
| radius | float | 0.5–12 m | data file | The burst's |
| sight_clear | yes/no | | calculated | Rule 11. Always yes when the centre is inside the body |

**Output Range:** yes or no.
**Example:** A blast of radius 3 m goes off on the ground 3.2 m from the
middle of the party, on the level. flat_part = 3.2 − 0.4 = 2.8; up_part =
0. 2.8 ≤ 3: **touched**. One step back, at 3.5 m, flat_part = 3.1: **not**.

### 10. The bases of three stats

The stat base formulas are defined as:

`might_base = might_per_edge × brawn_edge`

`keenness_base = lean_per_edge × aim_edge`

`slip_base = lean_per_edge × quickness_edge`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| brawn_edge, aim_edge, quickness_edge | int | -3–22 | calculated | Heroes and party's formula 2 on the hero's final attribute |
| might_per_edge | int | 1–4 | data file | Starting value 2 |
| lean_per_edge | int | 2–6 | data file | Starting value 4. One value for both sides of the roll, so that a point of Aim edge and a point of Quickness edge cancel exactly |

**Output Range:** `might_base` -6 to 44; the other two -12 to 88. All inside
the stats' own ranges (rule 24). These are bases: modifiers are then
combined by Heroes and party's formula 1.
**Example:** the first party (Heroes and party, rule 22), with the starting
kit:

| Hero | `might` | `keenness` | `slip` | `armour` | `footing` | Fortune edge |
|------|---------|-----------|--------|----------|-----------|--------------|
| Aldith, Warden | 2 | 0 | -4 | 4 | 45 | 0 |
| Corm, Hewer | 4 | 0 | 0 | 3 | 30 | 0 |
| Wenna, Outrider | 0 | 4 | 4 | 2 | 20 | 0 |
| Tobin, Scrivener | -2 | 0 | 0 | 0 | 15 | 1 |

New heroes differ little here, as Heroes and party intends ("-1 to 2 for
new heroes"). The differences grow with what the party finds (Pillar 3).

### Yardsticks for the systems that set harm

Not a formula, and nothing here binds 8 or 13. It shows what a creature's
blow means against the first party under formula 5, solid, so that those
documents start from the same picture.

| A creature's blow | On Aldith (108 health, armour 4) | On Tobin (36 health, armour 0) | Reads as |
|-------------------|----------------------------------|--------------------------------|----------|
| Light, 5 to 8 | 1 to 4 | 5 to 8 | A nuisance to the Warden, a real bite to the Scrivener |
| Heavy, 18 to 26 | 14 to 22 | 18 to 26: half to nearly three quarters of him | Step out of it |
| Too strong for now, 45 to 60 | 41 to 56; a telling 60 is 86 | Down in one | Pillar 2's warning |

### Loops

- **Fewer standing, more harm each.** When a hero goes Down, the same blows
  fall on those who are left. This runs away on purpose: it is the moment to
  leave, and Pillar 4 keeps the feet free to do it. Blows that fall on `one`
  feed it; blows that fall on `all` do not.
- **A stagger costs an act, which lengthens the fight, which brings more
  blows.** Damped by `stagger_rest`.
- Nothing in this system makes a stat grow from giving or taking harm.

## Edge Cases

`systems-designer` lens applied by the authoring agent to the rules and
formulas above as written in this file.

**Strikes**

- **If a strike has a field outside its limits, an unknown kind, low harm
  above high harm, or no label**: it is refused and reported with the name
  of the system that issued it. Nobody is harmed and nothing is announced.
- **If a strike is issued while the world is not Running**: it is refused
  and reported as a fault of the issuing system. It is not kept for later
  (Game flow, rule 14).
- **If a strike is issued by a hero who went Down, or a creature that died,
  in an earlier frame**: it is refused. If the striker went down or died
  earlier in the same frame, before it issued the strike, it still strikes
  and the strike resolves (rule 27). So a creature killed by a hero's
  release in the frame its tell ends still lands its blow (Creature
  behaviour, rule 3).
- **If two receivers strike each other in the same frame and each blow
  would put the other down**: both land and both go down.
- **If a strike touches nothing**: the issuing system is answered "touched
  nothing" and a whiff is announced. What a whiff costs the striker is 8's
  or 12's.
- **If a strike lists its own striker's side among those it harms**: it can
  harm that side, but a reach or a burst still never harms its own striker,
  and a shot never touches its own striker.
- **If the same strike would reach one receiver twice** (the party touched,
  and `all` chosen): each receiver is hit once at most by one strike.

**Touching**

- **If the gap is exactly the range, or the angle exactly the half-angle**:
  it touches. Every "no more than" in rules 7, 9 and 13 includes the limit.
- **If a striker stands inside the receiver's body** (the party pressing
  through a creature, Party movement and camera's rule 14): a reach from
  either touches the other whatever the facing, if the heights overlap.
- **If a receiver stands on a ledge whose foot is above `reach_high`, or in
  a pit whose top is below `reach_low`**: a reach does not touch it. A shot
  or a burst can.
- **If a wall stands between the middles of two bodies but part of the
  receiver's body shows past it**: sight is cut and the reach or burst does
  not touch. Sight is one line, middle to middle, so that the answer is the
  same every time for the same positions.
- **If a burst's centre is inside solid ground or a wall**: sight is cut to
  every receiver whose body does not contain the centre, and it touches
  none of them. The issuing system is expected to place a burst in the
  open.
- **If a reach or burst touches more receivers than "most receivers"**: the
  nearest by rule 13 are taken. If two are equally near by both measures,
  the one whose identity sorts first is taken, so the result does not
  depend on the order the engine lists them in.
- **If a receiver becomes unable to be harmed between the test and the harm
  within one frame** (it was put down by an earlier strike of that frame):
  it is still touched, takes nothing, and is listed with harm taken 0. The
  strike is not a whiff on its account (rule 27, ruling R72). It keeps its
  place under "most receivers"; the next nearest is not added.
- **If a receiver leaves the world between the test and the harm within one
  frame**: it is dropped from the strike. If that leaves room under "most
  receivers", the next nearest is not added.

**Shots**

- **If a shot's direction has no length, or its speed or range is 0 or
  less**: the strike is refused.
- **If a frame is slow**: the world clock moves by no more than Game flow's
  step limit, and the shot's whole path over that step is tested. It skips
  nothing.
- **If a shot's path meets a receiver and a wall in the same step**: the
  nearer along the path wins.
- **If a shot is in flight when the world stops**: it holds still, and
  flies on when the world runs.
- **If a shot is in flight when its striker goes down**: it flies on, with
  the might, keenness and Fortune edge it left with.
- **If a shot meets the party's body while no hero is Standing**: it flies
  on through. The one exception is the frame in which the last Standing
  hero went Down: a shot that arrives later in that same frame stops at the
  party, and that hero is touched and takes nothing (rules 8, 14 and 27).
- **If `max_shots` are already flying**: the new one is refused and
  reported. None in flight is removed to make room.
- **If the party leaves the area, or a save is loaded**: every shot in
  flight is spent without a whiff being announced.

**Who in the party**

- **If no hero is Standing**: the party is not touched. The strike goes on
  to its other receivers as if the party were not there. Within the frame
  in which the last hero went Down, rule 27 still holds for a strike that
  names that hero and for a shot (rule 14).
- **If only one hero is Standing**: every blow on the party falls on that
  hero.
- **If a strike falls on `all` and some heroes are Down**: those Standing
  take it. Nobody takes it twice.
- **If a covering hero goes Down**: the mark has no effect until that hero
  stands again; whether it is still set then is 8's.
- **If a direct strike names a hero who is Down**: that hero takes nothing
  and the others named are unaffected.
- **If the party turns as a blow lands, or is struck from behind**: it makes
  no difference to which hero is hit. Facing decides only what the party's
  own blows reach (rule 7).

**Quality and harm**

- **If a strike does not roll quality**: the blow is solid, no roll is
  drawn, and neither keenness, slip, Fortune nor open matters.
- **If a receiver is open and everything else leans against the striker**
  (a lean of -40): the blow is still telling. Nothing weighs against an
  opening.
- **If a receiver is open and immune to the kind**: immunity wins. The blow
  lands for 0.
- **If a system marks a hero open**: the mark is refused and reported. A
  hero is never open (rule 16), and a blow on that hero rolls for quality as
  on any other.
- **If the parts of the lean add up beyond the limit**: the lean is held at
  the limit. The account shows the parts and the held total.
- **If `might` would take the harm to 0 or below**: raw harm is 1.
- **If armour is larger than the blow**: the leak gets through.
- **If the receiver is immune to the kind**: the blow lands for 0. "Take
  harm" is not called. There is no stagger and no push. The hit is reported
  with "immune".
- **If the harm worked out is more than the receiver's health**: the
  receiver takes what it has and goes down. The account and the answer show
  both numbers.
- **If a strike's high harm is 0**: no harm is worked out and "take harm" is
  not called, but the blow can still stagger and push, and quality is still
  rolled if the strike says so.
- **If a hero is healed and struck in the same frame**: each call to
  "change health" is applied in the order made. Whether the party is down
  is counted only at the end of the frame (Heroes and party, rule 10), so
  the order cannot change that result.
- **If a hero's `armour` or `footing` modifiers would take the stat below
  0**: Heroes and party's formula 1 holds it at the stat's lowest value, 0.

**Stagger and push**

- **If a blow puts a receiver down**: it is not also staggered. It is still
  pushed, if 12 wants to use the push for a creature's fall.
- **If a receiver is staggered and another heavy blow lands within
  `stagger_rest`**: the second does its harm and does not stagger.
- **If one strike lands on several heroes and staggers some**: each is
  announced. The party's body is pushed once.
- **If two strikes push the party in one frame**: each asks Party movement
  and camera for a push, in order, and that system's rule 15 decides which
  one stands: a later push replaces what is left of an earlier one only if
  it is at least as fast, so an equal push does replace it, and a slower one
  is ignored (ruling R52). A push of 6 m/s and then one of 3 m/s leaves the
  6 m/s push.
- **If a push would send the party off an edge**: it does. What the fall
  costs is rule 23.

**Falls and returns**

- **If a hero is Down when the party lands or is returned**: that hero is
  charged nothing.
- **If the height fallen is exactly `safe_fall`**: it costs nothing.
- **If the height fallen is a hair past `safe_fall`**: it costs
  `fall_pct_start` of each hero's limit, and never less than 1 health.
- **If a fall puts the last Standing hero Down**: the party is down by
  Heroes and party's rule 10, like any other harm. A fall of 13.8 m or more
  does this from full health.
- **If the height is so great that the doubling could not be worked out**:
  the share is held at `fall_pct_max` before anything is multiplied.
- **If `fall_pct_max` is set below 100**: no fall takes more than that share
  of the limit, so a hero at full health survives any fall.
- **If the party is returned to safe ground with the cause `stuck`** (held
  in something solid, or sliding off a creature's top with no room to come
  down, Party movement and camera's rule 14): nobody is charged, and the
  fall that the return cut short is not charged either. This is meant: the
  party is put back where it came from and gains no ground (ruling R78).
- **If the party falls straight into deep water or out of the area**: Party
  movement and camera announces no landing, only the return (its rule 17).
  Only the return is charged, however far the party fell.
- **If the party lands and is then returned within `fall_merge_time`**
  (for example, it landed in a hollow marked as one the party cannot stand,
  and was returned with the cause `cannot_stand`): each hero is charged the fall at the landing
  and, at the return, only what the return cost exceeds it by, and never
  below 1 health.
- **If the party is returned and then lands within `fall_merge_time`**:
  each hero is charged the return at once and, at the landing, only what the
  fall's cost exceeds the return's cost by. That charge is a fall's and may
  put a hero Down (rule 23, formula 8).
- **If the party lands on a mover or is carried while falling**: the height
  is whatever Party movement and camera announces. This system does not
  measure heights itself.
- **If a push sends the party off a high edge**: the fall is charged like
  any other. A creature that shoves can therefore kill. That is intended,
  and 12 and 13 must show such a creature for what it is.

**Start-up and data**

- **If another system adds a kind whose name is already taken**: the second
  is refused at start-up and reported.
- **If the starting kit's table names a calling the data does not have, or
  the data has a calling the table does not name**: the calling without a
  row gets no kit modifiers, and the mismatch is reported.
- **If Items, equipment and inventory is present**: the starting kit adds
  nothing.

**A way of playing that these rules allow and that needs watching**

- **Walking backwards out of every blow and stepping in between them**
  is the game as designed. Whether it is too safe depends on how far a
  creature's reach is and how fast it closes, which are 12's and 13's. It
  is listed in Open Questions for the combat room.
- **Standing in a doorway so that only one creature can reach** is
  intended: "pick your ground".
- **Holding a creature helpless with jolts** is stopped by `stagger_rest`:
  at most one stagger in 1.5 s, whatever the party lands.

## Dependencies

"Hard" means the system cannot work without the other. "Soft" means it works
without, but is better with.

The systems index (row 9) lists 7, 2, 6 and 30 as hard dependencies of this
system and 3 as soft. 7 is in this table:

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 7 Heroes and party | This depends on it | Hard. Reads attributes as edge, who is Standing and the health limit; adds six stats and the starting kit's modifiers; changes health only through "change health". Heroes and party's document lists this system: "Hard. Changes health; reads attributes as edge; reads who is Standing." |

2, 6 and 30 came out of this design and are in this table; 3 is in the last
table below:

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 2 Party movement and camera | This depends on it | Hard. The party's body is what a strike touches; its facing aims the party's own blows; a push goes through its rule 15; its landing and return announcements set off rule 23. Without a body and a facing no blow can find the party. Its document lists this system as hard (amended 2026-12-10). |
| 6 Game flow | This depends on it | Hard. Shots fly on the world clock, `stagger_rest` is measured on it, and no strike resolves unless the world is Running. Game flow's document lists this system singly, as depending on it, hard, by this document (its Dependencies), and rule 27 here says that this system keeps time on the world clock only. |
| 30 HUD (`design/gdd/hud.md`) | Each depends on the other | This depends on it, hard: rule 14's choice of hero is chance, and it is readable only because the HUD shows which hero a blow fell on, how cleanly, and a stagger (its rules 16 and 17). Without that the player cannot tell who was hit. It depends on this, hard: for its rules 16 and 17 it reads "strike resolved" and "staggered" for which hero a blow fell on, how cleanly, and a stagger (rules 14, 21 and 26 here). Its document gives the same two halves. The index lists both (rows 9 and 30). |

Systems the index lists as depending on this one. 8, 10, 12, 13, 30 and 31
are written, and each names this system in return; 30's row is in the table
above, since each of the two depends on the other. 11 and 22 are not yet
written and must name it when they are.

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 8 Hero actions | It depends on this | Hard. Issues every hero's strike; reads the answer; marks heroes covering; decides what a stagger costs a hero. Its document (2026-12-12): a strike is issued only at the release; a reach or burst that touches nothing lengthens the recovery; a stagger breaks an act in its wind-up or hold and costs nothing else; cover is one act, the Warden's (`design/gdd/hero-actions.md`, rules 13, 17, 20 and 23). |
| 10 Conditions | It depends on this | Hard. Harm over time is a direct strike; conditions aim at receivers; modifiers go on this system's stats. Its document (2026-12-12) adds the kind `venom` under rule 18, lays nothing on a glancing blow, and bars a hero's acts only on a reach, a shot or a burst (`design/gdd/conditions.md`, rules 6, 12, 15 and 23). |
| 11 Spells and schools | It depends on this | Hard. Spells are strikes; adds kinds of harm. |
| 12 Creature behaviour | It depends on this | Hard. Issues every creature's strike; holds each creature's body; marks creatures open; decides what a stagger and a push do to a creature; issues a creature's fall as a direct strike with the reason `fall`, priced by formula 7 on the creature's own limit and held to `harm_cap` (`design/gdd/creature-behaviour.md`, rules 31 to 37). |
| 13 Creature roster and threat reading | It depends on this | Hard. Gives each creature its side, stat bases, immunities, health and "take harm" (`design/gdd/creature-roster-and-threat-reading.md`, rules 3 to 8). |
| 22 Items, equipment and inventory | It depends on this | Hard. Armour and weapons are modifiers on this system's stats and strike data; replaces the starting kit. |
| 31 Combat presentation and feedback | It depends on this | Hard. Shows and sounds every "strike resolved" and "whiff"; shows the account (`design/gdd/combat-presentation-and-feedback.md`, rules 23, 24, 29, 48 and 52). |

Relations that came out of this design. The index lists the first (row 9,
soft); the other two are not in it:

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 3 World structure and area loading | This would use it | Soft. Tells this system when the party leaves an area, so that shots are spent. Until it exists there is one area and no leaving. |
| 15 Rest shrines, defeat and return | No direct link | It hears "party down" from Heroes and party. Listed so that nobody looks for a link here. |
| 32 Hero menus | It would depend on this | Soft. The likely place to read the account of a blow and the six stats. |

## Tuning Knobs

All of these live in data. Only the team changes them; none is a player
option. None has been tried in a running game. Derived from the Variables
tables above: every value marked "data file" there is here, except the
fields of single strikes, which belong to the systems that issue them.

**Quality**

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|---------------|------------|--------------------|--------------------|
| `glance_line` | 20 | 0–40 | More blows glance; fights lengthen for both sides; Quickness matters more | Fewer glance; at 0 none do unless the lean is below zero |
| `telling_line` | 95 | 80–100 | Fewer telling blows; at 100 only a positive lean gives any | More telling blows; harm swings more from blow to blow |
| `glance_mult` | 0.5 | 0.25–0.75 | Glancing matters less | A glancing blow is nearly a miss, which brings back what rule 12 removed |
| `telling_mult` | 1.5 | 1.25–2.0 | Striking an open creature pays more; a creature's telling blow can put a hero Down from higher health | Timing a blow to an opening pays less |
| `lean_per_edge` | 4 | 2–6 | Aim and Quickness matter more; the limit is reached sooner, after which more does nothing | They matter less |
| `fortune_lean` | 2 | 0–4 | Fortune matters more | At 0 Fortune does nothing here, and Heroes and party's question about dropping it returns |
| `lean_limit` | 40 | 20–60 | Stats can swing harm further (factor 1.75 at 40) | Everything flattens toward lean 0 |

`glance_line` must stay below `telling_line`. `lean_per_edge` and
`lean_limit` work against each other: raising the first makes the second
bite sooner. `telling_mult` is the whole reward for striking an opening
(rule 16). The three knobs of a fall work together: `safe_fall` says where
the cost starts, `fall_pct_start` how much it is there, and `fall_double_m`
how fast it grows. The height that takes everything is `safe_fall` +
`fall_double_m` × log2(`fall_pct_max` / `fall_pct_start`).

**Harm**

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|---------------|------------|--------------------|--------------------|
| `might_per_edge` | 2 | 1–4 | Brawn matters more; light weapons gain most, in proportion | Brawn matters less |
| `armour_leak` | 0.25 | 0.1–0.5 | Armour protects less against light blows; quick weapons do better against shells | Thick armour makes light blows nearly useless |
| `ward_min`, `ward_max` | -100, 90 | -100 to -50; 75–95 | A higher top makes near-immunity possible by wards alone | A lower top keeps every kind of harm useful against everything |
| `turned_share` | 0.5 | 0.3–0.7 | The "turned" mark shows less often | It shows more often. Changes no arithmetic |

**Who is hit, stagger and push**

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|---------------|------------|--------------------|--------------------|
| `bearing_dead_zone` | 0.2 m | 0.05–0.4 | More blasts at a receiver's feet do not push | Tiny shifts decide which way a blast underfoot pushes |
| `hero_footing` | 20 | 10–40 | Heroes keep their acts under light blows | Any bite breaks a wind-up; long acts become unusable |
| `stagger_rest` | 1.5 s | 0.5–3.0 | Heavy weapons control creatures less; packs disrupt the party less | Receivers can be kept staggered |
| `max_targets_limit` | 8 | 4–16 | Wider sweeps and blasts are possible | A blast in a crowd leaves some untouched |
| The starting kit table | See rule 24 | `armour` 0–8, `footing` -10 to +40 | Heroes last longer in the combat room | The Warden is no sturdier than the Scrivener beyond their health |

**Falls**

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|---------------|------------|--------------------|--------------------|
| `safe_fall` | 3.0 m | 1–6 | More drops are free short cuts downward | Ordinary ledges start to hurt |
| `fall_pct_start` | 5 | 2–10 | Every fall past the safe height costs more, and short ones show it most | A drop a little too high is nearly free |
| `fall_double_m` | 2.5 m | 1.5–5 | The cost grows more slowly: at 5 m the whole limit is reached only at 24.6 m | The cost grows faster: at 1.5 m a fall of 9.5 m takes everything |
| `fall_pct_max` | 100 | 50–100 | At 100 a long fall puts the whole party Down | Below 100 no fall can put a hero Down from full health |
| `return_pct` | 15 | 0–40 | Walking into a chasm costs more | At 0 a chasm is free |
| `fall_merge_time` | 1.0 s | 0.5–2.0 | A landing and a later, separate return may wrongly share one charge | A landing and a return that follow at once are charged twice |

**Limits**

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|---------------|------------|--------------------|--------------------|
| `max_shots` | 64 | 16–256 | More things in flight at once; cost not measured | Volleys are refused |
| `account_keep` | 32 | 8–128 | A longer record of blows to read back | Blows are forgotten before the player can ask why |

Owned elsewhere and only used here: `attr_baseline` and `attr_step` (Heroes
and party; they set every edge), `body_radius` and `push_speed_max` (Party
movement and camera), `max_world_step` (Game flow). `harm_cap` is a constant
equal to Heroes and party's `pool_limit_cap` and is not a knob.

## Visual/Audio Requirements

This system draws nothing and plays nothing. Combat presentation and feedback
(31) does both, from "strike resolved" and "whiff". What follows is what the
rules above need the player to be able to tell apart. If two of these look
and sound alike, a rule here stops being readable.

`art-director` lens applied by the authoring agent from the art bible's
Sections 1 to 4 as amended on 2026-12-10, and the `audio-director` lens from
Sound playback and mix.

**What each event must look and sound like**

| Event | Seen | Heard |
|---|---|---|
| A solid blow on a creature | The creature flinches: a change of pose, not a flash. A short burst of the creature's own stuff (chips of shell, tufts, dust) where it was struck | The weapon meeting that material. Effects group, importance Action |
| A glancing blow | A smaller mark thrown sideways; a slighter flinch or none | Shorter, thinner and higher than solid: a scrape |
| A telling blow | The larger of the creature's two flinches; a bigger burst | Deeper than solid, with a short tail. Whether the world slows for a moment is 31's to ask of Game flow (its rule 7). 31's rule 48: only when the blow lands on a creature in its open part |
| A blow turned by armour | Sparks or grit off the hard surface in place of the creature's stuff | A hard knock in place of the usual sound |
| A blow on an immune creature | No mark, no flinch; the weapon passes through or stops dead | One plainly wrong, hollow note used for nothing else. The player must never mistake this for a miss or for thick armour |
| A whiff | The swing itself (8's or 12's animation) and nothing after | The weapon in air, and no impact |
| A blow lands on a hero | That hero's portrait flinches (Heroes and party; 30). A mark at the edge of the picture on the side the blow came from. Its size follows glancing, solid, telling | The blow itself, placed at its source, importance Action; the hero's own cry, Voices group |
| A blow lands from out of view | The edge mark sits on the side the blow came from. One from behind the party sits at the bottom edge and is shaped differently from the others. As 31 took it up (its rule 29): the mark stands on the left or right edge, lower the further round the blow came from, and is barbed past 120°; the foot of the picture is the plates' | Its own cue, importance Tell, since the striker is out of view. Its visible equivalent (Sound playback and mix, rule 21) is that mark |
| A hero is staggered | The portrait reels, plainly unlike the flinch, and the hero's act is shown broken (8; 30) | A cue of importance Tell: a hero's state has changed |
| A creature is staggered | Its stagger pose; its wind-up visibly breaks off | Its own cry or clatter. Effects, Action |
| The party is pushed | The view is carried (Party movement and camera, rule 15). No shake unless 31 adds one under its own option | The blow's sound carries it |
| A shot in flight | A made thing with thickness, large and slow enough to be seen coming and stepped away from. It casts a moving shadow | A flight sound placed at the shot, so that it is heard passing |
| A shot is spent | It sticks, breaks or drops where it stopped | A small knock, placed there. Detail |
| A burst | A ring on the ground at its true radius at the moment it goes off. The warning before it is the issuing system's tell | Its own blast, placed at its centre |
| A fall that costs health | The landing dip (Party movement and camera); every Standing hero's portrait flinches, more the more it cost | A heavy landing in place of the ordinary one, heavier the more it cost. Combat presentation and feedback plays the hard landing for a strike with the reason `fall` only (ruling R48). A fall that puts the party down needs no more than Heroes and party's "party down" |
| A return to safe ground that costs health | The portraits flinch once, at the new place, while Party movement and camera's picture clears from dark (its rule 17) | No sound of its own. Its strike carries the reason `return`, so no hard landing plays (rule 23; ruling R48) |

**Style constraints**

- **Nothing by colour alone.** The art bible says "Colour is a consequence,
  never a code" and "No colour is reserved". Quality is told by size, shape
  and sound. Immunity is told by the absence of a mark and by its note.
  There is no red for harm.
- **No wash over the picture.** A blow on a hero marks the edge of the
  picture and the portrait. It does not tint the world. The art bible's row
  for party defeat already says "no red wash".
- **The edge mark is interface** and follows the art bible's Section 7,
  which allows "No fade, blur, bounce or overshoot": it appears, holds and
  is gone.
- **A flinch is a pose.** The art bible's Section 5 calls its figures' acting
  "stage blocking". A struck creature changes pose; it does not flash white.
- **Nothing is a single sheet** (amendment of 2026-12-10, and Principle 3 as
  rewritten). A shot, a shard and a stuck arrow have thickness.
- **Only movers move the shadows** (Section 2). A shot is a mover.
- What flies off a struck creature is its own material. The art bible has no
  rule on blood. See Open Questions.

**Sound**

- Which sound wins when many are asked for is Sound playback and mix's
  rule 18; a blow on a hero from behind and a stagger are raised to Tell so
  that they are not the ones dropped.
- No cue here repeats on a timer (its rule 20).
- Every Tell above has a mark on screen (its rule 21).

📌 **Asset Spec**: Visual/Audio requirements are defined. After the art bible
is approved, run `/asset-spec system:hits-damage-and-defence` to produce
per-asset visual descriptions, dimensions and generation prompts from this
section.

## Game Feel

### Feel Reference

A heavy weapon landing in Dark Souls: there is one moment you can point to,
the thing struck visibly reacts, and you know whether you were in reach.
With it, the arithmetic of Might and Magic VI: small whole numbers the
player can add up afterwards. Not the trade of an action game with health
bars only, where numbers tick down, nothing reacts and nobody can say why
one blow did more than the last.

### Input Responsiveness

This system reads no input. Its part in the chain from the hand to the
result is the time between a strike being issued and its results being
known.

| Action | Max Input-to-Response Latency (ms) | Frame Budget (at 60fps) | Notes |
|--------|-----------------------------------|------------------------|-------|
| A reach, burst or direct strike: issued to harm applied and announced | 0 added | The same frame | Rule 27. 31 can therefore show the result on the next drawn picture |
| A shot: contact to harm applied and announced | 0 added | The step in which its path meets the receiver | Rule 8 |

### Animation Feel Targets

This system owns no animation. It asks three things of the systems that do:

| Asked of | What | Why |
|----------|------|-----|
| 8 and 12 | A strike is issued on one stated moment of the animation, the end of the wind-up, and on no other | Rule 6: the player learns one moment for each blow |
| 12 and 13 | Every creature has a flinch, a larger flinch and a stagger that can be told apart at fighting distance | Rules 15 and 21 |
| 8, 11 and 12 | The ground a burst will cover is shown before it goes off, and a shot is aimed in the open | Rules 8 and 9 give no second chance once the moment comes |

### Impact Moments

Proposals for 31, which owns them. Times are on the interface clock.

| Impact Type | Duration (ms) | Effect Description | Configurable? |
|-------------|--------------|-------------------|---------------|
| A glancing blow on a creature | 80 | Small mark, slight flinch | 31's |
| A solid blow on a creature | 120 | Mark and flinch | 31's |
| A telling blow on a creature | 200 | Large mark, large flinch; at most a brief slowing of the world | 31's, with an option to turn the slowing off |
| A blow on a hero | 150 | Portrait flinch, edge mark | 31's and 30's |
| A stagger | 300 | The reel, and the act shown broken | 31's, 30's and 8's |

Taken up 2026-12-12. For a blow on a creature, 80, 120 and 200 ms stand
in 31's rule 23, as lengths of pictures on the world clock, with the
flinch and the thrown pieces; nothing waits on them. A blow on a hero is
the HUD's knock and 31's edge mark; a stagger is the HUD's reel, 0.3 s.
The slowing is 31's rule 48, under its own option.

### Weight and Responsiveness Profile

- **Weight**: heavy. A blow is one event with one result, and the result is
  whole numbers large enough to feel: the Warden loses a sixth of their
  health to a heavy blow, not a hundredth.
- **Player control**: none inside a blow; all of it before. Once the moment
  comes, where the bodies stand has decided it.
- **Snap quality**: crisp. The result exists in the frame of the blow.
- **Acceleration model**: none. There is no wind-up here and no fade-out;
  those are 8's and 12's.
- **Failure texture**: when the player gets it wrong they were in reach, or
  they stood too near an edge, or they started a long act in front of
  a heavy blow. Each of those can be seen at the moment it happens and read
  back afterwards in the account.

### Feel Acceptance Criteria

These are questions for a playtest in the combat room, not automated tests.

- [ ] After fifteen minutes, testers asked "why did that blow miss?" answer
      with where something was standing, never with luck.
- [ ] Testers can say which hero a blow fell on without looking at the
      health bars.
- [ ] Testers who are hit from behind turn or move within the next two
      seconds, without being told to.
- [ ] Testers shown a drop say whether it is safe, costly or deadly before
      they step off, and are right.
- [ ] Testers tell a glancing blow from a telling one by eye and ear, with
      harm numbers switched off.
- [ ] Testers who meet an immune creature say something like "that does
      nothing to it", and do not say "I keep missing".
- [ ] No tester calls the fights "random" or "a slot machine".
- [ ] Testers start waiting for a creature's recovery before committing the
      Hewer, without being told that open creatures take more.
- [ ] No tester loses a hero from full health to something they say they
      could not see coming.

`game-designer` and `gameplay-programmer` lenses applied by the authoring
agent.

## UI Requirements

This system puts nothing on the screen itself. It needs these things from
screens that other systems own.

| Information | Where | When it changes | Condition |
|---|---|---|---|
| Which hero a blow fell on, from which side it came, and how cleanly | 30 and 31: the portrait and the edge of the picture | At each blow | Readable without numbers |
| That a hero was staggered and lost an act | 30, with 8 | At each stagger | Told apart from an ordinary hit |
| Harm as a number at the point of a blow | 31 | At each blow | An option, off or on. The game must be readable with it off |
| The account of a recent blow: every part of rule 25 | 31 or 32 Hero menus | Kept for the last 32 hits | Reachable while the world is stopped, within two steps from the pause screen or a hero's sheet. Wording for a player, not field names |
| A hero's six stats from this system, with every modifier | 32 Hero menus | When a modifier changes | Heroes and party's rule 17 already requires the list; the starting kit appears in it by its label |
| A creature's armour, wards and immunities, as far as the party has learned them | 13 Creature roster and threat reading | Nowhere in the first pass (13's UI Requirements, 2026-12-12) | Pillar 2 asks that a monster "read as too strong before it is fought". 13 tells nothing in numbers: the party learns these by fighting, and a book that keeps them is for 32 and 40 if wanted |

Every word shown is text for the writer and must be translatable: the three
qualities, "turned", "immune", the names of the six stats and of the kinds
of harm.

> **📌 UX Flag — Hits, Damage and Defence**: This system has UI requirements.
> In Pre-Production, run `/ux-design` to create a UX spec for the HUD and for
> the screen that shows the account of a blow **before** writing epics.
> Stories that reference UI should cite `design/ux/[screen].md`, not this
> document directly.

## Cross-References

| This Document References | Target GDD | Specific Element Referenced | Nature |
|--------------------------|-----------|----------------------------|--------|
| "Change health" with a whole amount and a reason; the answer with what was really applied and whether the hero went Down | `design/gdd/heroes-and-party.md` | Rule 8 and formula 6 | Data dependency |
| Standing and Down; a Down hero is not chosen | `design/gdd/heroes-and-party.md` | Rule 9 | Rule dependency |
| The party is down, counted at the end of the frame | `design/gdd/heroes-and-party.md` | Rule 10 | Rule dependency |
| Slots 1 to 4, only as the order in which a blow on `all` reaches the heroes | `design/gdd/heroes-and-party.md` | Rule 1 | Rule dependency |
| Edge of Brawn, Aim, Quickness and Fortune | `design/gdd/heroes-and-party.md` | Rules 4 and 6; formula 2, `edge` | Data dependency |
| Six stats added to the catalogue at tier 2, once for each kind of bearer; modifiers; how they combine | `design/gdd/heroes-and-party.md` | Rules 12 to 16; formula 1, `stat_final` | Rule dependency |
| Nothing hidden; Fortune only on rolls that are explained | `design/gdd/heroes-and-party.md` | Rules 4 and 17 | Rule dependency |
| The health limit a fall takes a share of | `design/gdd/heroes-and-party.md` | Formula 3, `max_health_base`, and its modifiers | Data dependency |
| A creature's health limit, for a creature's fall | `design/gdd/creature-roster-and-threat-reading.md` | Its `max_health` for creatures, at most `creature_health_max` (20,000) | Data dependency |
| The first party and its callings | `design/gdd/heroes-and-party.md` | Rules 3 and 22 | Data dependency |
| `harm_cap` equals `pool_limit_cap` | `design/gdd/heroes-and-party.md` | Constant `pool_limit_cap`, 999 | Data dependency |
| The party's body: radius, height, place and facing | `design/gdd/party-movement-and-camera.md` | Rules 1 and 22; `body_radius`, `body_height` | Data dependency |
| A push, its limit and its fading | `design/gdd/party-movement-and-camera.md` | Rule 15; `push_speed_max` | Rule dependency |
| The landing announcement with the height fallen | `design/gdd/party-movement-and-camera.md` | Rules 11 and 22 | State trigger |
| The return to safe ground and its closed list of causes: `fell_out`, `cannot_stand`, `stuck` | `design/gdd/party-movement-and-camera.md` | Rule 17 | State trigger |
| Pressing through a creature puts bodies inside each other | `design/gdd/party-movement-and-camera.md` | Rule 14 | Rule dependency |
| The view line, for where a hero's shot is aimed | `design/gdd/party-movement-and-camera.md` | Rule 21 | Data dependency |
| The world clock, and that it holds still unless Running | `design/gdd/game-flow.md` | Rules 4 and 5 | Rule dependency |
| The step limit a shot's path is tested over | `design/gdd/game-flow.md` | Rule 6; `max_world_step` | Rule dependency |
| Nothing is kept to happen when the world runs again | `design/gdd/game-flow.md` | Rule 14 | Rule dependency |
| A fight is not a mode | `design/gdd/game-flow.md` | Rule 13 | Rule dependency |
| Slowing the world to mark a blow | `design/gdd/game-flow.md` | Rule 7 | Rule dependency |
| Groups and importance of the sounds asked for; a visible equivalent for every Tell | `design/gdd/sound-playback-and-mix.md` | Rules 3, 5, 18, 20 and 21 | Rule dependency |
| When a blow is struck; covering heroes; what a stagger costs | `design/gdd/hero-actions.md` | Rules 13, 14, 17, 20 and 23 | Ownership handoff |
| Creature strikes, bodies and openings | `design/gdd/creature-behaviour.md` | Rules 31 to 37 | Ownership handoff |
| Creature stats, health, immunities | `design/gdd/creature-roster-and-threat-reading.md` | Rules 3 to 8 | Ownership handoff |
| Which hero a blow fell on, how cleanly, and a stagger, shown on the plates | `design/gdd/hud.md` | Rules 16 and 17 | Rule dependency |
| The hit effect, stuff, the edge mark, slowed moments, the account's words | `design/gdd/combat-presentation-and-feedback.md` | Rules 23, 24, 29, 48 and 52 | Ownership handoff |
| Laying a condition on a receiver that was hit; harm over time | `design/gdd/conditions.md` | Rules 5, 6 and 12 | Ownership handoff |
| Kinds of harm beyond bodily | 11 Spells and schools (not yet written) | Its schools | Ownership handoff |
| What replaces the starting kit | 22 Items, equipment and inventory (not yet written) | Its equipment | Ownership handoff |

## Acceptance Criteria

Each criterion names the kind of proof it needs. **Logic** is an automated
test of the arithmetic with made-up inputs and no world. **Integration** is
an automated test in the engine, in a **test place**: a flat floor, a wall, a
ledge and a pit of stated sizes. **Visual** needs a picture kept in
`production/qa/evidence/`.

Unless a criterion says otherwise: every knob is at its starting value; the
test supplies every roll; the party is the first party of Heroes and party's
rule 22 with the starting kit, at full health, standing on the flat floor and
facing north; a **stand-in creature** has radius 0.35 m, height 1.6 m, 100
health, all six stats 0, Fortune edge 0, no immunity and side `hostile`; a
strike is a reach of range 1.4 m and half-angle 35°, of kind `bodily`, that
does not use might, rolls quality, has lean 0, most receivers 1, falls on
`one`, jolt 0 and push 0. Distances are checked to within 0.02 m, angles to
within 0.1° and times to within one step of the world clock.

`qa-lead` lens applied by the authoring agent against the rules, formulas and
edge cases as written in this file. What it found is listed after the
criteria.

**Receivers, sides and strikes**

- [ ] **AC-01** (rules 1 and 20, Integration, with Heroes and party)
  **GIVEN** a stand-in creature 1 m in front of the party, **WHEN** it
  issues a strike of harm 10 to 10 that does not roll quality and it falls
  on Aldith, **THEN** "change health" is called exactly once, for Aldith,
  with -6 and the reason "blow", and no other system's health call is made
  by this system in that frame.
- [ ] **AC-02** (rule 2, Integration) **GIVEN** a stand-in creature marked
  untouchable standing 1 m in front of the party, **WHEN** a hero strikes,
  **THEN** the answer is "touched nothing" and a whiff is announced.
- [ ] **AC-03** (rule 3, Integration) **GIVEN** two stand-in creatures 1 m
  and 2 m from the party, **WHEN** a hero issues a burst of radius 5 m
  centred on the party's own body with most receivers 8, **THEN** both
  creatures are hit and no hero is. **GIVEN** a creature whose reach touches
  both the party and another creature, **THEN** only the party is hit.
- [ ] **AC-04** (rule 5, Logic) **GIVEN** a strike with low harm 12 and high
  harm 8, or an unknown kind, or an empty label, or a lean of 41, or a push
  of 9 m/s, **WHEN** it is issued, **THEN** in each case it is refused and
  reported with the issuing system's name, nobody is harmed and nothing is
  announced.

**Touching**

- [ ] **AC-05** (rule 7 and formula 1, Logic) **GIVEN** a stand-in creature
  1.9 m from the party's middle, **WHEN** a hero strikes with the creature
  30° to the right, **THEN** it is touched; at 50° it is not; at 45.4° it
  is; at 45.8° it is not (the edge is at 45.61°). **GIVEN** the creature
  dead ahead, **THEN** at 2.12 m it is touched and at 2.18 m it is not (the
  edge is at 2.15 m). **GIVEN** formula 1 handed a gap exactly equal to the
  range and an off-angle exactly equal to the half-angle, **THEN** it
  touches.
- [ ] **AC-06** (rule 7, Integration) **GIVEN** a stand-in creature on a
  ledge with its feet 2.3 m above the party's feet and 1 m away on the
  flat, **WHEN** a hero strikes, **THEN** it is not touched. With its feet
  2.1 m above, it is.
- [ ] **AC-07** (rule 11, Integration) **GIVEN** a wall between the party
  and a stand-in creature 1 m away, **WHEN** a hero strikes, **THEN** the
  creature is not touched. **GIVEN** no wall and a second stand-in creature
  standing between them, **WHEN** a hero strikes with most receivers 2,
  **THEN** both are hit.
- [ ] **AC-08** (rule 7 and Party movement and camera's rule 14,
  Integration) **GIVEN** the party pressing through a stand-in creature so
  that their middles are 0.3 m apart, and the party facing directly away
  from it, **WHEN** a hero strikes, **THEN** the creature is hit.
- [ ] **AC-09** (rule 12, Logic) **GIVEN** a stand-in creature in reach,
  **WHEN** 1,000 strikes are resolved with rolls drawn from the source of
  chance started at a fixed number, **THEN**
  1,000 land. **GIVEN** the creature 0.05 m beyond reach, **THEN** none of
  1,000 lands.
- [ ] **AC-10** (rule 13, Logic) **GIVEN** three stand-in creatures in
  reach at 5° right, 20° right and 12° left, **WHEN** a hero strikes with
  most receivers 1, **THEN** the one at 5° is hit; with most receivers 2,
  the ones at 5° and 12°. **GIVEN** two at the same angle, **THEN** the one
  with the smaller gap is hit.

**Shots, bursts and direct strikes**

- [ ] **AC-11** (rule 8, Integration) **GIVEN** a stand-in creature 10 m
  ahead, middle to middle, **WHEN** a hero looses a shot of speed 20 m/s,
  radius 0.1 m, drop 0 and range 30 m from the party's middle, 0.9 m above
  its feet, straight at the creature's middle, **THEN** it resolves on the
  creature 0.4775 s later on the world clock (contact at 10 − 0.35 − 0.1 =
  9.55 m along its path). The same holds when every step of the world clock is at Game
  flow's step limit.
- [ ] **AC-12** (rule 8, Integration) **GIVEN** creature A 10 m from the
  party with creature B standing between them and a dead creature lying
  beyond B, **WHEN** A looses a shot at the party, **THEN** it resolves on
  the party. **GIVEN** a wall 5 m along a shot's path, **THEN** it is spent
  there and a whiff is announced with that place. **GIVEN** a shot of range
  30 m with nothing in its path, **THEN** it is spent at 30 m.
- [ ] **AC-13** (rule 8, Logic) **GIVEN** a shot loosed by a striker whose
  `might` is 4, on a strike that uses might, **WHEN** the striker's `might`
  becomes 10 while the shot flies, **THEN** the harm is worked out with 4.
  **WHEN** the striker goes down while it flies, **THEN** it still resolves.
- [ ] **AC-14** (rules 8 and 27, Integration, with Game flow) **GIVEN** a
  shot in flight, **WHEN** the level in force is Stopped for 2 s and then
  Running, **THEN** the shot has not moved during the 2 s and goes on
  afterwards. **WHEN** a strike is issued while Stopped, **THEN** it is
  refused and reported.
- [ ] **AC-15** (rule 8, Logic) **GIVEN** 64 shots in flight, **WHEN** a
  65th is issued, **THEN** it is refused and reported, and the 64 fly on.
- [ ] **AC-16** (rule 9 and formula 9, Integration) **GIVEN** a burst of
  radius 3 m on the floor, **WHEN** its centre is 3.2 m from the party's
  middle, **THEN** the party is hit; at 3.5 m it is not; at 3.2 m with a
  pillar between, it is not. **GIVEN** nine stand-in creatures inside a
  burst with most receivers 8, **THEN** the eight nearest its centre are
  hit.
- [ ] **AC-17** (rule 10, Integration) **GIVEN** Aldith Down and a wall
  between the party and everything else, **WHEN** a direct strike of harm 5
  to 5 that ignores armour names Aldith and Tobin, **THEN** Tobin loses 5
  and Aldith is not called. **WHEN** the same strike names the party and
  falls on `one`, with the test supplying Corm, **THEN** Corm alone loses 5.

**Who in the party**

- [ ] **AC-18** (rule 14, Integration) **GIVEN** a stand-in creature 1 m
  from the party and the source of chance started at a fixed number,
  **WHEN** it lands 4,000 blows of harm 0 to 0 (so nobody is ever put Down)
  that fall on `one` from in front of the party and 4,000 from directly
  behind, **THEN** in each set every hero
  takes between 22% and 28% of the blows.
- [ ] **AC-19** (rule 14 and formula 2, Logic) **GIVEN** a blow that does
  not roll quality, of harm 10 to 10, **WHEN** it falls on `one` and the
  test supplies the choice, **THEN** the hero supplied is hit and no other.
  **WHEN** it falls on `all`, **THEN** Aldith loses 6, Corm 7, Wenna 8 and
  Tobin 10, called in that order.
- [ ] **AC-20** (rule 14 and formula 2, Integration) **GIVEN** Aldith Down
  and the source of chance started at a fixed number, **WHEN** 3,000 blows
  of harm 0 to 0 (so nobody else is put Down) fall on `one`, **THEN** none falls on Aldith and each of the other three
  takes between 29% and 38%. **GIVEN** three heroes Down, **THEN** every
  blow falls on the fourth. **GIVEN** all four Down, **THEN** the party is
  not touched and the strike goes on to its other receivers.
- [ ] **AC-21** (rule 14, Logic) **GIVEN** Aldith marked as covering,
  **WHEN** 100 blows fall on `one` from any side, **THEN** all fall on
  Aldith. **WHEN** she is Down, **THEN** the blows fall on the other three.
  **GIVEN** Aldith and Corm both covering, **THEN** every blow falls on one
  of those two. **WHEN** a blow falls on `all`, **THEN** cover changes
  nothing.
- [ ] **AC-60** (rule 14 and formula 2, Logic; ruling R99) **GIVEN** the
  source of chance started at a fixed number and only Corm Standing **WHEN**
  a blow that falls on `one` lands on the party **THEN** Corm takes it
  **AND** the source has moved on by exactly one number for the choice,
  before any roll for quality or harm.
  **GIVEN** no hero Standing **WHEN** the same blow lands **THEN** the party
  is not touched **AND** the source has not moved on.

**Quality**

- [ ] **AC-22** (rule 15, formulas 3 and 4, Logic) **GIVEN** a striker with
  `keenness` 4 and a receiver with `slip` 8, **WHEN** the roll is 24,
  **THEN** the blow is glancing; 25, solid; 99, solid; 100, telling.
  **GIVEN** the receiver also open, **THEN** the blow is telling and no
  number is drawn for quality; the same holds with `keenness` -100 and a
  strike lean of -40. **GIVEN** an open receiver and a strike that does not
  roll quality, **THEN** the blow is solid. **GIVEN** a system that marks a
  hero open, **THEN** the mark is refused and reported, and a blow on that
  hero rolls for quality as on any other.
- [ ] **AC-23** (formula 3, Logic) **GIVEN** `keenness` 100 and `slip`
  -100, **THEN** the lean is 40, a roll of 55 is solid and 56 is telling.
  **GIVEN** `keenness` -100 and `slip` 100, **THEN** the lean is -40, a roll
  of 60 is glancing and 61 is solid. **GIVEN** a striker whose Fortune edge
  is 3 against a receiver's 0 and nothing else, **THEN** the lean is 6.
- [ ] **AC-24** (rule 5, Logic) **GIVEN** a strike that does not roll
  quality, **WHEN** it lands, **THEN** the blow is solid and no number is
  drawn for quality.

**Harm**

- [ ] **AC-25** (rule 17 and formula 5, Logic) **GIVEN** a striker with
  `might` 4, a strike of 14 to 22 that uses might, and a receiver with
  `armour` 2, **WHEN** the harm roll is 17 and the blow solid, **THEN** the
  harm is 19. **GIVEN** `might` 0, a strike of 4 to 7, `armour` 6, a roll
  of 5 and a glancing blow, **THEN** the harm is 1. **GIVEN** a strike of
  18 to 26, `armour` 0, a roll of 22 and a telling blow, **THEN** the harm
  is 33. **GIVEN** an added kind that armour does not meet, a roll of 10,
  solid, and a ward of -50 against it, **THEN** the harm is 15.
- [ ] **AC-26** (formula 5 at its edges, Logic) **GIVEN** a roll of 0,
  `might` -20, glancing, `armour` 200 and a ward of 90, **THEN** the harm is
  1. **GIVEN** a roll of 999, `might` 200, telling, no armour and a ward of
  -100, **THEN** the harm is 999. **GIVEN** a blow of 8 after quality,
  **THEN** against `armour` 5 the harm is 3, against 6 it is 2, and against
  10 it is 2.
- [ ] **AC-27** (rules 17 and 21, Integration) **GIVEN** a strike whose
  high harm is 0, with jolt 50 and push 4 m/s, **WHEN** it lands solid on
  Corm, **THEN** "change health" is not called, Corm is staggered and the
  party is pushed.
- [ ] **AC-28** (rule 18, Integration) **GIVEN** a stand-in creature immune
  to `bodily`, **WHEN** a hero's blow with jolt 100 and push 8 m/s lands on
  it, **THEN** the hit is reported as landed and immune with harm 0, "take
  harm" is not called, the creature is neither staggered nor pushed, and no
  whiff is announced.
- [ ] **AC-29** (rule 18, Logic) **GIVEN** a system that adds the kind
  `fire` at start-up, **THEN** heroes and creatures each have a stat
  `ward_fire` whose final value is 0. **GIVEN** a second system adding
  `fire`, **THEN** it is refused and reported.
- [ ] **AC-30** (rule 20, Logic) **GIVEN** a stand-in creature with 5
  health, **WHEN** a blow worked out at 19 lands, **THEN** the answer shows
  harm worked out 19, harm taken 5, and that it went down.

**Stagger and push**

- [ ] **AC-31** (rule 21 and formula 6, Logic) **GIVEN** a strike with jolt
  50, **WHEN** it lands solid on Aldith (footing 45), **THEN** she is
  staggered; glancing, she is not. **GIVEN** jolt 10 on Tobin (footing 15),
  **THEN** solid does not stagger him and telling does. **GIVEN** jolt 0 on
  a receiver with footing 0, **THEN** it is not staggered. **GIVEN** jolt
  100, telling, on a receiver with footing 151, **THEN** it is not
  staggered.
- [ ] **AC-32** (rule 21, Integration, with Game flow) **GIVEN** a receiver
  staggered at time 0, **WHEN** a second blow that would stagger lands at
  1.4 s, **THEN** it does its harm and does not stagger; at 1.6 s it does.
  **WHEN** the world is Stopped for 5 s in between, **THEN** those 5 s do
  not count.
- [ ] **AC-33** (rule 22, Integration, with Party movement and camera)
  **GIVEN** a stand-in creature due north of the party, **WHEN** its strike
  with push 6 m/s lands solid on a hero, **THEN** Party movement and camera
  receives one push, due south to within 1°, at 6 m/s. **WHEN** it lands
  glancing, **THEN** none. **WHEN** it falls on `all` and lands on four
  heroes, **THEN** one. **WHEN** two strikes land solid in one frame, the
  first with push 6 m/s and the second with push 3 m/s, **THEN** Party
  movement and camera receives both pushes in that order and the party is
  carried at 6 m/s, not 3 m/s (its rule 15; ruling R52). **WHEN** the second
  has push 6 m/s as well, **THEN** the second replaces the first.

**Falls**

- [ ] **AC-34** (rule 23 and formula 7, Integration, with Party movement
  and camera) **GIVEN** a landing announced with 8 m fallen, **THEN** Aldith
  loses 22, Corm 19, Wenna 13 and Tobin 8, each with the reason "fall".
  **GIVEN** 3.0 m, **THEN** nobody is called. **GIVEN** 3.1 m, **THEN** they
  lose 6, 5, 4 and 2. **GIVEN** 5.5 m, **THEN** 11, 10, 7 and 4. **GIVEN**
  13 m, **THEN** 87, 74, 51 and 29, and all four are still Standing.
  **GIVEN** 15.5 m, **THEN** all four are Down and the party is down.
  **GIVEN** 200 m, **THEN** the same, and no fault is reported. **GIVEN**
  Aldith with `ward_bodily` 50 and `armour` 20 and a fall of 8 m, **THEN**
  she still loses 22. **GIVEN** `fall_pct_max` set to 90 and a fall of
  200 m, **THEN** Aldith loses 98 and is still Standing.
- [ ] **AC-35** (rule 23 and formula 8, Integration) **GIVEN** Aldith at 60
  health, Tobin at 4, Corm at 1 and Wenna Down, **WHEN** the party is
  returned to safe ground with the cause `fell_out`, **THEN** Aldith is left
  with 43, Tobin with 1, each with the reason `return`, and Corm and Wenna
  are not called. **WHEN** the
  cause is `cannot_stand`, **THEN** the same. **WHEN** the cause is
  `stuck`, **THEN** nobody is called.
- [ ] **AC-36** (rule 23, Integration) **GIVEN** a landing of 8 m and a
  return 0.5 s later, **THEN** Aldith loses 22 and then nothing more.
  **GIVEN** a landing of 5.5 m and a return 0.5 s later, **THEN** she loses
  11 and then 6. **GIVEN** the same two 1.5 s apart, **THEN** she loses 11
  and then 17.

**Stats**

- [ ] **AC-37** (rule 24 and formula 10, Integration, with Heroes and
  party) **GIVEN** the first party when "party ready" is announced,
  **THEN** the final values are: Aldith `might` 2, `keenness` 0, `slip` -4,
  `armour` 4, `footing` 45; Corm 4, 0, 0, 3, 30; Wenna 0, 4, 4, 2, 20; Tobin
  -2, 0, 0, 0, 15; and every `ward_bodily` is 0. **WHEN** Corm's natural
  Brawn is raised to 22, **THEN** his `might` is 6. **WHEN** a test source
  adds a flat +3 to Corm's `armour`, **THEN** a blow of 10 that does not
  roll quality costs him 4.
- [ ] **AC-38** (rule 24, Integration) **GIVEN** the first party, **WHEN**
  Heroes and party lists Aldith's `armour`, **THEN** one modifier of +4
  labelled "Starting kit" is listed. **THEN** Wenna has no modifier on
  `footing`. **GIVEN** a system standing in for Items, equipment and
  inventory is present at start-up, **THEN** no hero has a "Starting kit"
  modifier.

**Chance, the account, and what is told**

- [ ] **AC-39** (rule 25, Logic) **GIVEN** the blow of AC-25's first case,
  **THEN** its account holds the label, the striker, the receiver, the
  quality roll, each part of the lean by name, 17 of 14 to 22, might 4, the
  multiplier 1, armour 2 with the leak not applied, ward 0, harm 19, taken
  19, the jolt against the footing, and the push. **WHEN** 33 hits have
  been resolved, **THEN** 32 accounts are kept and the first is gone.
- [ ] **AC-40** (rule 25, Logic) **GIVEN** the same starting number for the
  source of chance and the same strikes in the same order, **WHEN** the
  sequence is run twice, **THEN** every hit is identical.
- [ ] **AC-41** (rule 26, Integration, with Heroes and party) **GIVEN** a
  strike that falls on `all` and lands on the four heroes, **THEN** these
  come in this order: "health changed" for Aldith, Corm, Wenna and Tobin,
  then one "strike resolved" listing the four hits; and the issuing
  system's answer lists the four. **GIVEN** a blow of 10 after quality
  against `armour` 5, **THEN** the hit says turned; against `armour` 4 it
  does not.
- [ ] **AC-42** (rule 27, Integration) **GIVEN** a hero and a stand-in
  creature that each issue, in the same frame, a strike that will put the
  other down, **THEN** both go down. **GIVEN** a creature that died in the
  frame before, **WHEN** it issues a strike, **THEN** it is refused.
  **GIVEN** a stand-in creature killed by a hero's release earlier in a
  frame, **WHEN** it issues a strike later in that same frame, **THEN** the
  strike is accepted and resolves.
- [ ] **AC-43** (rule 27, Integration) **GIVEN** one scripted fight with
  supplied rolls and scripted movement (positions given by time on the
  world clock, not by step), **WHEN** it is run with the world
  clock stepping 30, 60 and 144 times a second, **THEN** the three lists of
  hits and harm are identical.
- [ ] **AC-44** (rules 28 and 29, Integration) **GIVEN** a shot in flight,
  **WHEN** the game is saved and that save loaded, **THEN** no shot exists.
  **WHEN** the party leaves the area, **THEN** the shot is spent and no
  whiff is announced.
- [ ] **AC-45** (rule 27, with Game flow's own criterion, Logic) **GIVEN**
  this system's code, **WHEN** it is searched for any reading of time other
  than the world clock, **THEN** none is found.

**Readability and cost**

- [ ] **AC-46** (Visual/Audio Requirements, Visual) **GIVEN** the combat
  room's stand-in feedback and ten pictures in grey tones, two each of a
  glancing blow, a solid blow, a telling blow, a turned blow and a blow on
  an immune creature, **WHEN** a tester who has played for fifteen minutes
  sorts them, **THEN** all ten are sorted correctly. The pictures are kept.
- [ ] **AC-47** (cost, Integration) **GIVEN** 16 receivers (the party
  counted as one), 32 instant strikes issued in one frame and 64 shots in
  flight, with the engine's ray and path queries counted by the test,
  **WHEN** that frame runs, **THEN** this system asks for no more than 512
  sight rays (one for each strike and receiver that passed the distance,
  angle and height tests) and no more than 64 shot path tests (one for each
  shot in that step), and adds no node to the scene tree in that frame.
- [ ] **AC-47a** (cost, Integration, ADVISORY until the reference machine
  is named in the Milestone 1 architecture record (performance budget))
  **GIVEN** the frame of AC-47, **WHEN** it is timed on the reference
  machine, **THEN** this system uses no more than 0.5 ms.
- [ ] **AC-48** (rule 23 and formula 8, Integration) **GIVEN** Aldith at
  full health (108), **WHEN** the party is returned with the cause
  `cannot_stand` and lands from 8 m 0.5 s later, **THEN** she loses 17 and then 5,
  leaving 86. **WHEN** instead it lands from 15.5 m 0.5 s after the return,
  **THEN** she loses 17 and then 91, and is Down. **GIVEN** the same return
  and an 8 m landing 1.5 s apart, **THEN** she loses 17 and then 22.
- [ ] **AC-49** (rule 3, Integration) **GIVEN** a strike from the world
  (no striker): a burst of radius 3 m with the party, a stand-in creature
  and a stand-in of side `folk` all inside it, **THEN** the party and the
  creature are hit and the `folk` stand-in is not. **GIVEN** a stand-in
  creature that issues a burst of radius 3 m centred on itself whose data
  lists `hostile` among the sides it harms, with a second stand-in creature
  1 m away, **THEN** the second is hit and the striker is not.
- [ ] **AC-50** (rule 21 and formula 6, Logic) **GIVEN** a stand-in
  creature with 5 health and `footing` 0, **WHEN** a solid blow of harm 10
  to 10 with jolt 100 lands on it, **THEN** the hit says it went down and
  not staggered, and no "staggered" is announced.
- [ ] **AC-51** (rule 22, Integration, with Creature behaviour) **GIVEN** a
  burst with push 4 m/s centred 0.1 m from a stand-in creature's middle,
  **WHEN** it lands solid, **THEN** no push is reported. **GIVEN** it
  centred 0.3 m from the middle, **THEN** one push of 4 m/s is reported,
  pointing from the centre to the creature's middle.
- [ ] **AC-52** (rules 16 and 18, Logic) **GIVEN** a stand-in creature that
  is open and immune to `bodily`, **WHEN** a blow that rolls quality, with
  jolt 100 and push 8 m/s, lands on it, **THEN** the hit is reported as
  landed and immune with harm 0, "take harm" is not called, and it is
  neither staggered nor pushed.
- [ ] **AC-53** (rule 26, the place and the reason, Integration, with
  Party movement and camera; ruling R24) **GIVEN** a shot whose path meets a
  stand-in creature's body at a known point, **THEN** that hit in "strike
  resolved" carries that point as its place, and the announcement carries
  the reason `shot`. **GIVEN** an 8 m landing, **THEN** "strike resolved"
  carries the reason `fall`, and each hero's place is the party body's
  middle. **GIVEN** a return to safe ground with the cause `fell_out`,
  **THEN** "strike resolved" carries the reason `return`, not `fall`, and
  each hero's place is the party body's middle (rule 23; ruling R48).
- [ ] **AC-54** (rule 27, the movement step, Integration, with Conditions;
  ruling R40) **GIVEN** a hero with 3 health who is Poisoned with a tick of
  2 due in frame F, and a shot that meets the party in frame F for 2 with
  the roll supplied to choose that hero, **THEN** the tick is applied
  before the shot resolves, and the hit lists the shot's harm taken as 1. **GIVEN** a landing in frame F, **THEN** its
  harm is charged after every shot of F has resolved, and all of it before
  Heroes and party's count at the end of F.
- [ ] **AC-55** (rule 21, the rest after a wasted stagger, Integration, with
  Creature behaviour; ruling R43) **GIVEN** a stand-in creature whose tell
  ends in frame F and a hero's blow that staggers it in F, **THEN**
  "staggered" is announced, and a second blow 1.0 s later whose jolt meets
  its footing does not stagger it.
- [ ] **AC-56** (rules 2 and 27, a receiver that died earlier in the frame,
  Integration, with Creature behaviour; ruling R72) **GIVEN** a stand-in
  creature with 10 health and two reach strikes that do not roll quality,
  each of harm 20 to 20, both touching it and both issued in frame F,
  **WHEN** they resolve in order, **THEN** the first kills it, and the
  second touches it and takes nothing: its answer lists that creature as a
  hit with harm taken 0, "take harm" is not called for it, it is neither
  staggered nor pushed, the answer is not "touched nothing", and no whiff
  is announced. **GIVEN** the same reach issued in frame F + 1, **THEN** it
  touches nothing and a whiff is announced.
- [ ] **AC-57** (formula 7, a creature's fall, Integration, with Creature
  behaviour; ruling R67) **GIVEN** a stand-in creature with a health limit
  of 20,000, **WHEN** it falls 200 m, **THEN** it is charged 999
  (`harm_cap`), by a direct strike with the reason `fall`. **GIVEN** one
  with a limit of 100 and a fall of 8 m, **THEN** it is charged 20 (20%).
- [ ] **AC-58** (rule 27, where a return is charged, Integration, with
  Party movement and camera) **GIVEN** a shot that meets the party in frame
  F and a return to safe ground with the cause `fell_out` in the same
  frame, **THEN** the shot resolves first and the return's harm, with the
  reason `return`, is charged with the frame's landings, before Heroes and
  party's count at the end of F.
- [ ] **AC-59** (rule 23, the height charged, Integration, with Party
  movement and camera; ruling R71) **GIVEN** the party dropped from 10.5 m
  above flat ground onto the top of a creature 3.2 m tall, **WHEN** it
  slides off and reaches the ground, **THEN** one landing is charged, for
  10.5 m: Aldith loses 44, Corm 37, Wenna 26 and Tobin 15 (40%). Nothing is
  charged at the creature's top.

**What the QA lens found**

- Every rule from 1 to 29 and every formula from 1 to 10 has a criterion
  (the cross-document review's additions to rules 21, 26 and 27 by AC-42
  and AC-53 to AC-55; the second cross-document run's additions to rules
  2, 23 and 27 and formula 7 by AC-56 to AC-59),
  except these, which are covered only as stated: rule 4 (through AC-18 to
  AC-21), rule 6 (through the shape criteria), rule 16 (through AC-22 and
  AC-52; when a receiver is open is 8's and 12's to test), rule 19 (through
  AC-26). At revision on 2026-12-12 this note was found untrue for rules 3,
  16, 21, 22 and 23; AC-48 to AC-52 were added for them. Rule 18's "still
  lands and is reported" is AC-28. Rule 10's direct strike on the party is
  in AC-17.
- AC-46 depends on feedback that 31 owns and that is not built yet. It is
  written here because the rules fail without it; 31 should carry its own
  copy.
- AC-47 counts work and can be run today. AC-47a, the time budget, is
  ADVISORY until a reference machine is named.
- The Feel Acceptance Criteria are playtest questions and are not counted
  here.
- The criteria for rules 14, 16 and 23 and for formulas 2 and 7 (AC-18 to
  AC-22, AC-34, AC-36 and AC-41) were rewritten on 2026-12-12 after the
  owner's rulings. The lens was applied to them again by the authoring
  agent; nobody else has read them.

## Open Questions

The project has no dates, so each deadline is the piece of work that needs
the answer. The first six are the owner's. Three of them carry the owner's
rulings of 2026-12-12 (see Overview).

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| **No roll to hit.** A blow lands if it touches; dice decide only glancing, solid or telling (rules 12 and 15). The party games this one looks back to rolled to hit. Is this the game the owner wants? | Owner | Before 8 Hero actions is designed | Decided here: no roll. Summed up for the owner on 2026-12-12, who overruled other points and said nothing against this one. Stands |
| **Two rows, and facing decides who is hit** (the first draft's rule 14). | Owner | Before 8 and 30 are designed | Closed. Overruled by the owner on 2026-12-12: "Dumb System." The rows are removed. A blow falls on any hero still Standing, each as likely as the next |
| **A fall costs each hero a share of their health** (rule 23). The first draft charged 6% for each metre. | Owner | Before the first place with a real drop is built | Owner, 2026-12-12: "Fall damage needs to be exponential". Rewritten: nothing up to 3 m, 5% just past it, doubling every 2.5 m. The owner has not seen these figures |
| **A blow on an open creature is always telling** (rule 16). | Owner | Before 8 and 12 are designed | Stands for creatures: summed up for the owner on 2026-12-12, who said nothing against it. Closed for heroes. Owner, 2026-12-12: "The same applies to a hero caught exposed. I dont like it." Heroes are never open |
| **Can a fall kill?** Under the exponential rule a fall of 13.8 m or more puts the whole party Down from full health. The first draft never killed from full health. The owner asked for the curve and did not say whether it may kill. The authoring agent chose yes: a curve that stops short of the whole pool is not what "exponential" promises. Setting `fall_pct_max` below 100 undoes it. | Owner | Before the first place with a real drop is built | Decided here: yes. Stands until overruled |
| **A return to safe ground costs 15% and never kills** (rule 23), while a long fall onto ground does. The owner did not object to the return. Is a bottomless drop that costs less than a 12 m ledge right? The authoring agent's reason is in rule 23: a fall takes the party somewhere, a return takes it nowhere. | Owner; level designer | Before the first chasm is built | Open |
| Should the player be able to change which hero stands in which slot? With the rows gone a slot no longer decides who is hit, and the question is Heroes and party's as it stood. | 8 Hero actions and 32 Hero menus; then the owner | When 32 is designed | Open. Hero actions copes either way (its rule 5) |
| Creative director's concern (1): Player Fantasy says "Every blow has a reason", and which hero takes a blow is chance alone, one in four. The owner ruled out rows by facing. Should anything the player does steer it: a covering hero (rule 14's hook), the hero who is up, a stat that draws blows? | 8 Hero actions; game designer | In the combat room | Open. Hero actions (2026-12-12, rules 4 and 23): cover steers a blow and nothing else does; the hero who is up draws none |
| With no rows, the Scrivener takes as many blows as the Warden and has a third of the health. Is cover (rule 14) enough for the Warden to protect the others, or do the weaker callings need more of their own? | 8 Hero actions; systems designer | In the combat room | Open. Hero actions gives the Warden a cover of one and a half seconds from one press (its rules 23 and 31) and carries the same question |
| How many creatures of a pack may strike within a short time? Nothing here limits it. Five bites in one second, all of which chance may put on the Scrivener, would leave no time to react. | 12 Creature behaviour | When it is designed | Answered 2026-12-12 by Creature behaviour, rule 29 and formula 8: at most two tells run against the party at once, and no two blows are released within half a second of each other |
| Creative director's concern (2): is walking backwards out of every blow too safe? It depends on creatures' reach and how fast they close. If it is, a monster too strong for now can be worn down by patience alone, and Pillar 2's gate is gone. | 12 and 13 | In the combat room | Open. Trigger (decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule): if a tester defeats the combat room's fourth creature, the one too strong for the first party (13), without the party being hit once, the held reach of the next question is designed and put to the owner |
| Does any blow need to stay dangerous for a stretch of time? Rule 6 says none does. If stepping out at the last instant proves too easy, a held reach is the fix. | Game designer | In the combat room | Open |
| Do heroes get a guard? This document gives 8 two hooks, cover (rule 14) and modifiers on `armour`, `slip` and `footing`, and designs no guard itself. | 8 Hero actions | When it is designed | Closed 2026-12-12 by Hero actions, rule 23: cover is the only guard. The owner may overrule |
| What does a stagger cost a hero, and a creature? This document only announces it. | 8 and 12 | When each is designed | Closed for heroes 2026-12-12 by Hero actions, rule 20: the act in hand and its recovery, and nothing when no act is in hand. Open for creatures (12) |
| When is a hero open? | 8 Hero actions | When it is designed | Closed. Never: the owner's ruling of 2026-12-12 (rule 16). The price of a mistimed act is the stagger (rule 21) and whatever 8 adds |
| Is a sure telling blow on an open receiver too much? The first draft gave an opening +25 on the roll, which made 30 blows in 100 telling. The creative-director check found that Player Fantasy's moment was then delivered three times in ten, and rule 16 was changed. `telling_mult` is the knob. | Game designer | In the combat room | Open |
| Pillar 2 is carried here by a yardstick that binds nobody (Formulas, "Yardsticks"). Nothing in these rules makes a creature too strong for now, or makes it read so. 13 must set the harm, the health and the reading. Creative director's concern (3). | 13 Creature roster and threat reading | When it is designed | Answered 2026-12-12 by Creature roster and threat reading (`design/gdd/creature-roster-and-threat-reading.md`): five ranks whose mass, harm, health, speed and tells are held to bands by checks on data (rules 9 to 15); a standing worked from this document's formula 5 (its rule 17 and formula 3); and a read of the creature's name and one word (rule 18). Its own sign-off stands at CONCERNS |
| Does a creature standing in the way stop another creature's shot? Under rule 8 it does not. | 12 and 13 | In the combat room | Open |
| Can the party's own bursts harm the party? Under rule 3 they cannot unless a spell's data says so. | 11 Spells and schools | When it is designed | Open |
| Which kinds of harm exist beyond `bodily`? | 11 Spells and schools | When it is designed | Open |
| What flies off a struck creature? The art bible has no rule on blood. The authoring agent's proposal is none: chips, tufts and dust. | Art director; then the owner | Before 31 is designed | Decided 2026-12-12 by 31's rule 24: no blood. A struck creature throws off pieces of its own stuff (scales, rags, moss, mud), and sparks and chips where armour turned the blow. The owner has not seen the decision and the art bible has no line on it yet |
| Does a telling blow slow the world for a moment? | 31 Combat presentation and feedback | When it is designed | Answered 2026-12-12 by 31's rule 48: only when it lands on a creature in its open part, to half speed for 0.10 s, under an option and no more often than once in 3 s. No sound is bent except running wind-up sounds, which keep pace with the world (31's rule 11, Sound's rule 8) |
| Where does the player read the account of a blow? | 31 and 32 | When each is designed | Partly answered 2026-12-12 by 31's rule 52: 31 owns the words, one line to a blow with no figure unless harm numbers are On. It is read while the world is stopped, from the system menu and from a hero's page; until 32 Hero menus is designed, on a plain panel off the system menu. The pages are 32's |
| A blow loaded from a save and struck again may land differently, because the source of chance is not saved (rule 28). Is that acceptable? | Owner | Before 27 Save and load is designed | Open. The authoring agent's view: yes |
| After a load, does play resume each source of chance where it was saved, or restart it from the game's master seed? In force today (ADR-0005 Decision 7): restart from the master seed, so the same save loaded twice gives the same draws. No rule changes. Conditions and Creature behaviour draw no chance, so this is the question's one home | Owner | Before 27 Save and load is designed | Open. Recorded 2026-12-13 (ruling R97) |
| Heroes and party's catalogue gives each stat one kind of bearer. This document enters each of its six stats once for heroes and once for creatures under the same name. Can the catalogue hold that? | 7 Heroes and party; technical director | Before the first story for this system | Closed 2026-12-12 by the coordinating agent's cross-document ruling: the catalogue is keyed by name and kind of bearer together (Heroes and party, rule 12, as amended). Rule 24 stands |
| Can the pinned engine test a shot's swept path against the world, and cast the rays that sight needs, within the work AC-47 allows and the time AC-47a asks? NOT SOURCEABLE in part: `docs/engine-reference/godot/modules/physics.md` covers a single ray cast (`intersect_ray`) and says Jolt is the default engine; it has nothing on swept shapes or on the cost of many rays in a frame. This design needs no other physics query: whether a strike touches a body is arithmetic on positions. A shot's path can be tested as a ray with the shot's radius added in arithmetic, if a swept shape proves unsuitable. | Technical director, in an architecture decision record | Before the first story for this system | Open |
| Every number here is untested. The harm of weapons and creatures, which this document only illustrates, decides whether these values are right. | Systems designer, with 8 and 13 | In the combat room | Open |
| Grit is not read by this system. Heroes and party gives it the health pool and "shrugging off harm to the body", and names 7 and 10 as its readers. If the combat room shows the sturdier heroes need more than armour, Grit could feed `footing`. | Systems designer | In the combat room | Open |
| No reference machine is named, so AC-47 cannot be assessed. | Technical director | Before the first story for this system | Closed 2026-12-12 at revision: AC-47 now counts work and can be run; the time budget is AC-47a, ADVISORY until the Milestone 1 architecture record names the reference machine |
| A direct strike that names the party falls by its "falls on"; one that names a hero harms that hero alone (rule 10) | Agent team | | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| A return costs by its announced cause, from Party movement and camera's closed list: `fell_out` and `cannot_stand` cost `return_pct`; `stuck`, and any cause added later until rule 23 names it, cost nothing (rule 23) | Agent team | | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| A landing and a return within `fall_merge_time`, in either order, charge in total the larger cost; the second charge is the difference of the costs and keeps its own hold, so a whole-limit fall still puts a hero Down (rule 23, formula 8) | Agent team | | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| Formula 8 takes `round(…, 3)` before its ceiling, as formula 7 does | Agent team | | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| Player Fantasy's headline narrowed to "Every blow that lands on us has a reason I can name: where we stood, and when"; which hero is chance, steered only by cover. This answers creative director's concern (1) in wording; the concern about steering stays open above | Agent team | | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| This system depends hard on 30 HUD (its rules 16 and 17) to show which hero a blow fell on (cross-document ruling) | Agent team | | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| AC-47 split: a count of work (AC-47) and an ADVISORY time budget (AC-47a), by the cross-document ruling on performance criteria | Agent team | | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| "Strike resolved" carries each hit's place, where the blow met the receiver's body (a direct strike's is the receiver's middle), and the strike's reason word, such as `fall` (rule 26) | Coordinating agent | | Decided 2026-12-12 at the cross-document review (ruling R24). Stands until the owner overrules it |
| A striker that went down or died in an earlier frame is refused; one that went down or died earlier in the same frame, before it issued, still strikes (rule 27, Edge Cases, AC-42) | Coordinating agent | | Decided 2026-12-12 at the cross-document review (ruling R26). Stands until the owner overrules it |
| In the movement step, bodies move, then shots step and resolve, then landings are charged; Heroes and party's count comes after all of it. "Every strike of a frame is tested before movement" now means the strikes heroes, creatures and conditions issue (rules 23 and 27) | Coordinating agent | | Decided 2026-12-12 at the cross-document review (ruling R40). Stands until the owner overrules it |
| `stagger_rest` runs from every stagger this system announces, whatever the receiver's own system made of it (rule 21) | Coordinating agent | | Decided 2026-12-12 at the cross-document review (ruling R43). Stands until the owner overrules it |
| Another document's formula is cited by that document's own name: "formula 2, `edge`" (Cross-References) | Coordinating agent | | Decided 2026-12-12 at the cross-document review (ruling R44). Stands until the owner overrules it |
| A return to safe ground is a direct strike with its own reason word, `return`; a fall's is `fall`. Combat presentation and feedback plays its hard landing for the reason `fall` only, so a return keeps no sound of its own (rules 5, 23 and 26, Visual/Audio, AC-35, AC-53) | Coordinating agent | | Decided 2026-12-12 after the second review (ruling R48). Stands until the owner overrules it |
| Two pushes in one frame: Party movement and camera's rule 15 stands, so a later push replaces what is left of an earlier one only if it is at least as fast, an equal push does replace it, and a slower one is ignored (Edge Cases, "Stagger and push", AC-33) | Coordinating agent | | Decided 2026-12-12 after the second review (ruling R52). Stands until the owner overrules it |
| A creature's fall is charged by formula 7 on the creature's own health limit (up to `creature_health_max`), held to `harm_cap`, as a direct strike with the reason `fall` (rule 23, formula 7, AC-57). Combat presentation and feedback plays the party's hard landing only when the one struck is a hero | Coordinating agent | | Decided 2026-12-12 after the second cross-document run (ruling R67). Stands until the owner overrules it |
| Touching a creature's top is not a landing; a fall is charged for the whole height from where it began to the ground it reached, so a creature never softens a fall (rule 23, AC-59) | Coordinating agent | | Decided 2026-12-12 after the second cross-document run (ruling R71). Stands until the owner overrules it |
| A receiver that died or went Down earlier in a frame is still touched by that frame's later strikes and takes nothing; such a strike is not a whiff (rules 2 and 27, States, Edge Cases, AC-56) | Coordinating agent | | Decided 2026-12-12 after the second cross-document run (ruling R72). Stands until the owner overrules it |
| Is a number drawn to choose the hero when only one hero can take a `one` blow (rule 14, formula 2)? | Coordinating agent | | Decided 2026-12-13 by ruling R99 (ADR-0018 Decision 5): yes; one is drawn whenever at least one hero can be chosen and none when none can, so the same seed gives the same fight after a hero goes Down (AC-60). Stands until the owner overrules it |
