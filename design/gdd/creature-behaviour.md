# Creature Behaviour

> **Status**: Approved
> **Author**: the owner and the studio's agents (authoring agent, 2026-12-12)
> **Last Updated**: 2026-12-14 (Amendment 2026-12-14, ADR-0020: rules 3, 6, 7, 11 and 40, formula 1; see Open Questions)
> **Last Verified**: 2026-12-12
> **Implements Pillar**: Pillar 4, Free Feet, Four Committed Hands; Pillar 2, Danger Is the Only Gate
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) 2026-12-12. The check was run by the authoring agent against the pillars, as the design skill requires, and the concerns were accepted by the same agent on the owner's standing instruction to decide without asking; no separate reviewer has read this document and the owner has not seen it. Nothing was found that contradicts a pillar. Four concerns stand, and each is in Open Questions: (1) Formulas, "Loops", with Edge Cases, "Degenerate play looked for": a creature that gives up keeps its wounds, so a party may wear down from beyond its ground, or from a ledge, a creature it could not face. Pillar 2 says "only the party's strength and the player's nerve decide where they go"; this lets patience decide it too. It was left so because the usual cure, healing a creature that gives up, punishes the retreat the same pillar needs. (2) Detailed Design, rule 42, with the second yardstick: Pillar 4 asks for acts that can be timed. The `darter`'s bite leaves a tenth of a second for the step aside, and both of the `plodder`'s blows miss a party that simply backs away from the start, so the slow creature costs a party of shooters nothing. These are first figures, and the combat room must move them. (3) Rule 21 and AC-75: getting away is promised from every creature, but against one that is both fast and too strong it rests on how hard its blows are, which is 13's to write. This document bounds only how many fall. (4) Visual/Audio Requirements: the promise that nothing here needs a meter is carried by poses and sounds that 13 and 31 have yet to make. Until the combat room exists it is a promise, and the concept's go or no-go rests on it.

## Summary

Creature behaviour is the rule every creature runs on: how it notices the
party, where it stands, when it gives up, and above all how it strikes. A
blow is one row of data: a tell of fixed length, a lock after which the blow
cannot be aimed again, one moment of release, and a recovery whose first
part leaves the creature open. Nothing is rolled, so a creature is learned
by watching it. It exists because Pillar 4's free feet and four committed
hands need something worth timing against, and because Pillar 2's danger
must be something the party can read and walk away from.

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Party movement and camera, Hits, damage and defence, Conditions, Game flow, Heroes and party`

## Overview

Creature behaviour runs every creature in the world as a thing that can be
learned. It holds each creature's body and facing, decides what the creature
notices, moves it, chooses its acts and times them, and says when it gives
up. It is the other half of Hero actions: a hero's act is "a separate,
committed, timeable act" (Pillar 4), and this system makes what there is to
time it against.

This document is the **first pass**: everything one room needs. The second
pass, on creatures that follow the party between areas, is written with 47
Creature population once 3 World structure and area loading exists (systems
index, "One deliberate exception to the tier order").

What it owns:

- **The body**: where each creature stands, how big it is taken to be, and
  which way it faces (Hits, damage and defence, rule 2).
- **Senses**: sight, hearing and nearness, and how long noticing takes.
- **The mind**: one of six states, from Unaware to Dead, and every change
  between them.
- **The feet**: how a creature closes, keeps its distance, backs off, makes
  room for its fellows and goes home.
- **The hand**: a creature's acts. Each is a tell of fixed length, one moment
  of release and a recovery. The strike at the release is given to Hits,
  damage and defence.
- **Open**: when a creature is open to a telling blow (Hits, damage and
  defence, rule 16).
- **What a stagger, a push and a fall do to a creature** (Hits, damage and
  defence, rules 21 to 23).
- **Turn-taking**: how many creatures may be in a tell at once, and how close
  together their blows may fall.
- **Its ground**: how far a creature will go from home and when it gives up.
- **The five marks** of Conditions, for a creature: what Dazed, Hushed,
  Asleep, Afraid and Blinded make it do.
- **The shape of the data**: what a behaviour profile and an act definition
  hold, and three stand-in profiles for the combat room.

What it does not own:

- **Which creatures exist** and how strong they are: health, armour, footing,
  the harm of each blow, what a blow carries, immunities, which creatures bar
  the way, and how a creature is read as too strong (13 Creature roster and
  threat reading).
- **Whether a blow lands and what it costs** (9 Hits, damage and defence).
- **What a condition is** and how long it lasts (10 Conditions).
- **How a tell looks and sounds** (31 Combat presentation and feedback, on
  the art bible's rules and through 36 Sound playback and mix).
- **Where creatures are placed, whether they come back, and what is saved**
  (47 Creature population; 26 World state and object identity).
- **Villains and staged entrances** (17 and 39). A villain may use these
  rules or replace them.
- **Sneaking as a set piece** (46 Set-piece stealth). This document only says
  what a creature can sense.

**How the owner's rulings bear on it.** Two rulings of 2026-12-12 on Hits,
damage and defence are kept here. "The same applies to a hero caught exposed.
I dont like it.": nothing in this system makes a blow on a hero land harder
because of what the hero was doing. "Dumb System.", of rows and facing: no
creature picks a hero. A creature fights the party's one body, and who takes
the blow is Hits, damage and defence's rule 14.

**Decided here with no question to the owner**, on the standing instruction
to decide and write it down. Each is open to being overruled, and the larger
ones are in Open Questions.

- Nothing in this system is left to chance. The same creature in the same
  place does the same thing.
- A creature cannot stop its own act, any more than a hero can.
- A blow the party stepped out of costs the creature a longer recovery.
- A creature caught unawares is open. So is a sleeping one.
- A creature's tell can be broken by a heavy blow, but never twice running.
- Creatures do not dodge, block or read what a hero is doing.
- A creature that gives up goes home and does not mend.
- Slow steps are quieter.
- Creatures that bar the way hold their place and do not chase.

## Player Fantasy

The player never sees this system. They feel what it guarantees: **the thing
in front of me does what it did last time, and this time I am ready for
it**.

The moment: the party has met the big slow one twice already and been
flattened once. Its arm goes up. The player knows the count now. They step
back out of the swing, and as the club comes down on bare ground they press
for Corm's great blow and step in. Corm's blow lands while the thing is still
bent over its own. The blow is telling. Nobody told the player the
count. They learned it, and the creature kept its side of the bargain.

The second moment is the other pillar's. A road the party has not walked. On
it stands something whose first blow takes half of Aldith's health. The
player turns and runs. It follows as far as the old wall and stops, watches,
and goes back to where it stood. The road is still open. The party is not
ready for it. That is Pillar 2: "Only the party's strength and the player's
nerve decide where they go."

This is Pillar 4's promise seen from the other side: "each hero's attack or
spell is a separate, committed, timeable act with a price if mistimed". An
act is timeable only against something that keeps time. So a creature's tell
is always the same length, its blow is one moment, and what follows the blow
is a time in which it can be hit hard. And "can always reposition" is true
only if stepping away is an answer. So every blow can be stepped out of, and
a blow that was stepped out of costs the creature more than one that landed.

The concept's own test is the fence: testers "time actions against tells,
reading the creature and the sound without watching the hero plates, after
about 15 minutes". Nothing here may need
a meter to be read. What a creature is about to do is in its outline and its
sound.

What this asks of the design:

- A tell has a fixed length that no stat, condition or chance changes.
- A creature commits. Once the tell has begun, the blow comes or the tell is
  broken; the creature never thinks better of it.
- Every blow names its own answer: step back, step aside, or break it.
- The reward for the right answer is time, an opening longer than a hero's
  wind-up.
- No crowd removes the player's time to react. Blows from a pack are
  released one after another, never all at once; a stone in flight is seen
  coming (rule 29).
- Getting away works, from every creature, by rules the player can learn:
  how far it follows, how fast, and what makes it lose the party.
- A creature's cleverness is never hidden. It does not dodge on a dice roll,
  heal out of sight or know where the party is without having sensed it.

Alternatives considered: leading with "the pack that hunts you", creatures
that flank, feint and learn. It is the stronger picture, and it is not taken:
a creature that surprises the player cannot be learned, and the concept's
go or no-go is that tells are learned. What is kept of it is turn-taking and
room-making, so a pack looks like a pack. Leading with "a fair fight" was the
other candidate; it is kept as the fence above and not as the lead, because
fair describes a rule and not a feeling.

## Detailed Design

### Core Rules

Words used below, each with one meaning:

| Word | Meaning |
|------|---------|
| Body | A creature's place, size and facing (rule 1) |
| Home | Where a creature was placed, and the way it faced |
| Its ground | Everywhere within `leash_range` of home (rule 17) |
| Mind | What a creature is about: Unaware, Wary, Hunting, Returning, Fleeing or Dead (rule 12) |
| Hand | What a creature is doing with its act: Free, Telling, Recovering or Reeling (rule 26) |
| Act | One thing a creature does to the party: a tell, a release and a recovery (rule 27) |
| Tell | The fixed time before the release in which the act can be read and answered |
| Open | Hits, damage and defence's word: a blow that lands on an open creature is telling (rule 33) |
| Behaviour profile | One row of data that says how a kind of creature senses, moves and acts (rule 41) |
| Pack | Creatures placed together under one name. A pack shares a cry (rule 11) |
| Edge gap | The flat distance between two bodies, edge to edge, as Hits, damage and defence measures it |
| Tier | Whether a creature is Active, Still or Dormant: whether it thinks at all (rule 3; ADR-0020 Decision 5) |
| Across a floor | The line of rule 6 is cut and the two pairs of feet differ in height by more than `floor_gap` (rule 6) |
| Route | The way a body of a creature's size can walk from the piece of the place it stands in to another piece, through open doors, gates and lifts only, and its length in metres of path (ADR-0020 Decision 6) |

#### Bodies and time

**1. One body each.** A creature's body is an upright cylinder: where its
feet are, a radius and a height. It faces one way, a turn only: a creature
does not tilt. The radius and height are in the creature's data (13). Its
**eye point** is on its middle line at `eye_share` (0.85) of its height.

- The body is the creature's receiver body for every strike (Hits, damage and
  defence, rule 2).
- It is solid to the world and to other creatures. To the party it is what
  Party movement and camera's rule 14 says: solid at first, pressed through
  after `shove_delay`, and a wall if the creature bars the way.
- A creature never walks into the party's body. It stops when the two touch.
- **Its stats' bearer.** When a creature is made (its place is loaded, rule
  40, or it is placed), this system calls Heroes and party's "add creature
  bearer" with the kind's stat bases, as that kind's row in Creature roster
  and threat reading gives them (its rule 3), and keeps the bearer it gets
  back for that creature's stats. When the creature's body is removed from
  the world, this system calls Heroes and party's "remove bearer" with it,
  which drops the bearer and every modifier on it (Heroes and party, rule
  12a; ruling R46). A dead creature keeps its bearer until its body is
  removed. Heroes and party accepts "add creature bearer" and "remove
  bearer" in every state of the party (No party, Building and Live; its
  rule 12a, ruling R68), so a place may make its creatures before, during
  or after the party is built.

**2. The clock.** Everything here is timed on Game flow's world clock
(`design/gdd/game-flow.md`, rule 5). While the world is stopped no creature
moves, turns, senses or counts, and a tell holds where it was. Nothing is
kept to happen when the world runs again (Game flow, rule 14). When the world
is slowed, every time here stretches with it.

**3. Thinking and timing are separate.** Each Active creature **thinks**
once every `think_interval` (0.2 s). A think reads its senses, settles its
mind, chooses where to go and decides whether to begin an act. Creatures are
spread evenly across the frames of one interval, so that they do not all
think in the same one.

- **Three tiers** (ADR-0020 Decision 5). Each living creature in the held
  place is in exactly one tier at a time:
  - **Active**: it does everything this document says. Its times count, it
    thinks, senses, moves, paths and acts.
  - **Still**: it stands, with its body in the world and in its standing
    pose. It counts no time, does not think or sense, and does not move or
    path. It can be struck, shot, pushed and looked at, and harm to it is
    rule 10's.
  - **Dormant**: nothing. Its body is not in the world and it is not drawn.
  - Still and Dormant creatures are quiet and keep their record (place,
    facing, mind, meter, hand, health) exactly as it was. A creature made
    Active again goes on from that record.
- **Only a quiet creature leaves Active.** A creature is quiet when it is
  Unaware, its hand is Free, it is on the ground (not falling, not carried by
  a push or a lunge), it has no path asked for, and it carries no mark with a
  running clock. A quiet creature already stands and begins nothing (rule
  13), so no tell, lunge or recovery is ever held, and the paragraph below
  holds for every creature the player can meet. A Still creature is Unaware
  and so is open (rules 13 and 33): an ambush on it is telling.
- Which creatures are Active, Still or Dormant, how many of each, and when
  one moves between tiers, are ADR-0020's (Decisions 5 to 7): by route and
  by sight to the party, not by distance alone. Harm keeps rule 10's frame:
  harm to a Still creature makes it Hunting in the frame of the harm, and
  only its first think waits for the next frame.

The times of an act are not tied to thinks. A tell, a lunge, a release and a
recovery each last exactly their length on the world clock, and a release
happens in the frame its tell ends.

- **The step bound.** Game flow's `max_world_step` (0.10 s) must be at or
  under `think_interval`, so that no frame owes a creature two thinks. This
  document is where the bound is stated. A `think_interval` set below
  `max_world_step` is reported when the data is read and held to
  `max_world_step`.
- **Order inside one world frame.** Hero releases happen first, then
  creature strikes, then condition ticks, then movement (pushes, lunges,
  walking and falls), inside which shots in flight and landings are
  handled in the order Hits, damage and defence's rule 27 gives (bodies
  move, then shots step, then landings are charged). Hero actions and Hits,
  damage and defence's rule 27 keep the same order. A tell whose time runs out in a frame releases in that
  frame even if something earlier in the same frame would have broken it: a
  stagger, a mark, a fall or the creature's death (Edge Cases, "The hand").
  Inside the creatures' part of that order, timing runs first, then
  thinking: the times of every creature's act move on (tells end, releases
  happen), then the creatures due a think think (ADR-0004 Decisions 2 and
  11; ruling R97).

**4. Nothing is left to chance.** No rule in this document draws a number.
The same creature, in the same place, with the party doing the same thing,
does the same thing. Where two creatures want the same thing in the same
frame, the one nearer the party goes first, and between equals the one with
the lower placement number.

Why. The concept's go or no-go is that testers "time actions against
tells". A creature that picks between blows by a dice roll teaches a guess. One that picks by where the
party stands teaches a rule, and the player changes what it does by
moving. Chance stays where the player can see it explained, in Hits, damage
and defence's rolls for quality and harm.

#### Senses

**5. What a creature can sense.** In this pass a creature senses one thing:
the party. It has three senses, and two more ways of finding out.

| How | Rule | Stopped by |
|-----|------|------------|
| Sight | 6 | A wall; its own facing; distance; `blind`; `asleep`; being Returning (rule 18) |
| Hearing | 7 | Distance; the party's stillness; a wall, in part; `asleep`; being Returning (rule 18) |
| Nearness | 8 | `asleep` |
| Being harmed by the party | 10 | None of the senses' limits; only the minds rule 10 names |
| A fellow's cry | 11 | Distance; `asleep` |

**6. Sight.** A creature **sees** the party in a think when all four hold:

- It carries neither `blind` nor `asleep`, and it is not Returning (rule 18).
- The flat distance between their middles is no more than its `sight_range`.
- The party's middle lies within its `sight_half_angle` of its facing. A
  Hunting creature skips this test: once it is after the party it cannot be
  lost by walking round behind it.
- A straight line from its eye point to the party's **view point** is not
  cut by the world's solid ground and walls. Other creatures do not cut it.
  The view point is `eye_height` (1.6 m) above the party's feet, on its
  middle line (Party movement and camera, rule 1).

The line runs between the two pairs of eyes on purpose. If the player cannot
see a creature's head past a wall, that creature cannot see the party. Light
and dark make no difference in this pass.

- **Across a floor** (ADR-0020 Decision 6). A creature is **across a floor**
  from the party when the line above is cut and their feet differ in height
  by more than `floor_gap` (2.5 m: above `creature_step` and `eye_height`,
  under one storey). The flat distances of rules 6 and 7 and formula 1 were
  written for one floor; across a floor, sound follows the way, not the
  stone (rules 7 and 11). Sight does not change: with the line cut, a
  creature sees nothing, on any floor.

**7. Hearing.** The party makes **noise**, from 0 to 1, by how fast it is
moving over the ground (formula 1): none standing still, half at 2 m/s, all
of it at `loud_speed` (4 m/s) and above. So an ordinary walk at 5 m/s is
loud, and `walk_slowly` (2 m/s) is half as loud. For one think the noise is 1
whatever the party's speed if, since the creature's last think, a hero's act
was released (Hero actions, rule 28) or the party landed from more than
`loud_landing` (1.0 m).

A creature that is not `asleep` and not Returning (rule 18) **hears** the
party when the flat distance is
no more than `hear_range × noise`, or `hear_blocked` (0.5) of that if the
line of rule 6 is cut. Hearing does not depend on facing.

**Across a floor** (rule 6), hearing is by route, not by flat distance:

- Footsteps, the noise from speed, never reach a creature across a floor.
- A loud event (a hero's act released, or a landing from more than
  `loud_landing`) reaches it only when its route to the party's piece is
  within `hear_range` of path. It is then heard at noise 1, and
  `hear_blocked` is not applied.
- No route within `hear_range`: nothing crosses, and the creature stays as
  it was, in its tier.
- A creature that hears the party across a floor comes by route only (rule
  23). It walks its way at its own speed, so a player who hears it below can
  count the seconds to the stair head.

This answers a question Party movement and camera left open: slow steps are
quieter, and standing still is silent.

**8. Nearness.** A creature that is not `asleep` notices the party when the
edge gap between them is `near_range` (1.2 m) or less, whatever it faces and
however quiet the party is. The shortest reach in the first party is 1.6 m,
so a careful party can still strike first.

**9. Noticing takes time.** A creature that is Unaware or Wary keeps a
**notice meter** from 0 to 1.

- In a think in which it senses the party by sight, hearing or nearness, the
  meter rises by `think_interval / notice_time`. `notice_time` runs from
  `notice_near` (0.3 s) beside the creature to `notice_far` (1.5 s) at the
  edge of what it can sense (formula 2). When both sight and hearing hold
  the party, the one that reaches farther sets that edge, so the shorter
  time is used.
- In a think in which it senses nothing, the meter falls, and is empty
  `notice_far / notice_drain` (3 s) after it was full.
- Above 0 the creature is Wary. At 1 it is Hunting.

So a party that crosses the edge of a creature's sight and steps back behind
the wall is looked for and not chased, and the player has seen the creature
lift its head.

**10. Harm is noticed at once.** When a strike from the `party` side lands on
a creature, or the party lays a condition on it, a creature that is Unaware,
Wary or Returning becomes Hunting in that frame. Its meter is full and it
knows where the party is at that moment. A creature has then sensed the
party; nothing in this system tells a creature where the party is without
one of the five ways of rule 5.

Harm that is not the party's (a hazard of the place, a fellow's blow, the
tick of a condition, its own fall) tells a creature nothing about the party.
An Unaware creature harmed so becomes Wary where it stands, and rule 14's
`stay_wary` runs. A creature in any other mind goes on as it was.

**11. The cry.** A creature that becomes Hunting from Unaware or Wary
**cries** once. Each creature of its pack that is within the crier's
`cry_range`, not `asleep`, and Unaware or Wary becomes Hunting `cry_delay`
(0.6 s) later, knowing the party's place as the crier knew it.

- A creature roused by a cry does not cry. A long pack is pulled a part at a
  time, and a straggler beyond `cry_range` can be met alone.
- A creature with no pack cries to nobody.
- A creature does not cry again for `cry_rest` (10 s).
- A cry reaches a pack member in any tier, and a member it reaches is woken
  to Active on the same terms as harm (rule 3; ADR-0020 Decision 7).
- **Across a floor.** A pack member is across a floor from the crier when
  the line between their eye points is cut and their feet differ in height
  by more than `floor_gap` (rule 6). The cry reaches it only when its route
  to the crier's piece is within `cry_range` of path: one search, bounded by
  `cry_range`, at most once per crier per `cry_rest`. No such route: the cry
  does not reach it, and it stays as it was, in its tier. A member roused
  across a floor comes by route only (rule 23).
- The cry is a sound and a pose the player can read (Visual/Audio
  Requirements): it is how the player knows the pack is up.

#### The mind

**12. Six states.** A creature's mind is in exactly one. The tables in States
and Transitions give every change.

| Mind | What the creature is doing | Open |
|------|----------------------------|------|
| Unaware | Standing at home. It has not noticed the party | Yes |
| Wary | Looking for something it has half noticed, or settling after a chase | No |
| Hunting | Fighting the party | Only as rule 33 says |
| Returning | Walking home, having given up | No |
| Fleeing | Getting away from what frightened it | No |
| Dead | Nothing | Not a receiver |

**13. Unaware.** The creature stands at home, facing as it was placed. It
turns to nothing and begins no act. It is open (rule 33): the first blow of
an ambush is telling. Walking a beat between points is not in this pass; it
comes with placement (47).

A creature put to sleep is Unaware where it fell asleep, at home or not
(rule 38). When `asleep` ends with nothing else to rouse it (no harm, no
`afraid`), it becomes Wary, with an empty meter, if it is away from home,
so that rule 14 takes it home after `stay_wary`; and it stays Unaware if it
is at home. (Ruling R64.)

**14. Wary.** The creature turns, at its `turn_speed`, to face the last place
it sensed something, and stands.

- If it was roused by harm that was not the party's (rule 10), it has no
  place to turn to and stands as it was.
- When its meter has been empty for `stay_wary` (20 s) it becomes Returning
  if it is not at home, and Unaware if it is.

**15. Hunting.** The creature knows where the party is in every think in
which it sees it (with no test of facing), hears it or is near it. That place
is its **last known place**. It moves by rule 22, faces the party, and begins
acts by rule 28.

**16. Losing the party.** In a think in which a Hunting creature does not
sense the party, it walks to the last known place. If `lose_time` (6 s) pass
with no sensing, it becomes Wary where it stands, with an empty meter.

**17. Its ground, and giving up.** A creature's ground is every point within
its `leash_range` of home, measured flat.

- A Hunting creature does not walk out of its ground. A lunge or a push may
  carry it out; it then walks back in before anything else.
- It keeps a **no-way timer**. The timer counts in every think in which its
  hand is Free, none of its acts could begin for want of distance or a clear
  line, and it cannot get nearer to a place from which one could, either
  because it stands at the edge of its ground or because it has no path. A
  think in which it gets nearer, or begins an act, empties the timer. A
  think in which its hand is not Free neither counts nor empties it: the
  timer holds. A creature waiting for its path has not got no path, and
  the timer does not run while it waits (rule 23).
- At `no_way_time` (4 s) it becomes Returning.

What this gives the player is one distance. Beyond `safe_dist` from a
creature's home, none of its acts can begin (formula 5). The systems index
calls for this in its note on the MVP: "Retreat must work".

**18. Returning.** The creature walks home by path at its speed, turns to
its home facing, and is then Wary for `stay_wary` before it is Unaware again.

- While Returning it does not see or hear. Nearness and harm still rouse it
  (rules 8 and 10), and it is then Hunting.
- **Nothing mends.** This system never gives a creature health back. A
  creature that gave up is as hurt as it was.
- **It always walks.** A home far away is walked in legs (rule 23). No
  creature is ever put at its home without walking.
- It is not open on the way home, nor while Wary at home. A party that
  follows it back does not get a telling blow for it.

**19. Fleeing.** A creature that carries `afraid` is Fleeing whatever it was
before, unless it also carries `asleep`. It walks straight away from the
party at its speed, inside its ground, and begins no act.

- **Sleep wins over fear.** A creature that carries both is asleep: its mind
  is Unaware, it does not walk and it is open (rule 38). When the sleep ends
  and it still carries `afraid`, it is Fleeing in that frame, whatever rule
  10 would otherwise make it.

- If it cannot get farther away, because of a wall or the edge of its ground,
  it is **cornered**: it turns to face the party and stands. A cornered
  creature begins acts as a Hunting one does. A cornered creature bites.
- When the mark is gone it is Hunting if it senses the party, and Wary if
  not.

**20. Dead.** Creature roster and threat reading says when a creature dies.
In that frame its mind is Dead. A tell in progress ends with no release,
except in the frame the tell ends, when the strike is still issued (rule 3;
Edge Cases, "The hand"). A shot already loosed flies on (Hits, damage and defence, rule 8). Its body is
no longer solid and no longer a receiver, it leaves the turn book (rule 29)
and gives up its slot (rule 24). What is left lying there belongs to 13, 31
and 47.

#### The feet

**21. Speed is a stat.** At start-up this system adds one stat to Heroes and
party's catalogue for creatures: `move_speed`, in metres a second, tier 2,
step 0.01, lowest `creature_speed_min` (0.5), highest `creature_speed_max`
(12.0). Its base is in the behaviour profile. Any system slows or speeds a
creature by a modifier on it and in no other way; Conditions' Hobbled does
so.

- The lowest value is above nothing. No condition brings a creature to a
  stand in this pass. Conditions left that question to this document.
- A creature walks backwards at `back_share` (0.6) of its speed.
- Out of a tell it turns at its profile's `turn_speed`.

Party movement and camera's rule 4 is the yardstick. The party walks at 5.0
m/s and backs away at 3.75, with no bow being drawn (a draw takes a quarter
off both until its release: Hero actions, rule 19; ruling R92). So there
are three kinds of creature:

| Its speed | Against a party that backs away | Against a party that turns and runs |
|-----------|--------------------------------|-------------------------------------|
| Under 3.75 m/s | Left behind | Left behind |
| 3.75 to 5.0 m/s | Catches it | Left behind |
| Over 5.0 m/s | Catches it | Catches it. Only the edge of its ground, or losing it, ends the chase |

At exactly 3.75 or 5.0 m/s the creature holds the gap: it neither gains nor
falls behind.

**22. Where a hunting creature stands.** A profile has a **keep band**,
`keep_min` to `keep_max`, an edge gap. With its hand Free, a Hunting creature:

- walks toward the party, by path, when the gap is more than `keep_max`;
- walks straight back from the party when the gap is less than `keep_min`
  and the ground behind it can be walked;
- stands otherwise;
- and turns to face the party throughout.

In the guarded part of a recovery (rule 32) it moves the same way. In a tell,
the open part of a recovery and Reeling, its feet do what those rules say.

**23. Paths.** A creature finds its way over ground the place marks as
walkable for a body of its size, and asks for a path at most once a think.
It does not jump, climb, swim, open anything, or step off a drop higher than
`creature_step` (0.4 m, the party's own step). With no path, rule 17's timer
runs.

- Deep water is ground a creature never walks onto (Party movement and
  camera, rule 13).
- A creature waiting for its path is waiting, not without a path: rule 17's
  timer does not run while its request is queued or while the place is still
  loading. Paths are answered in the order asked, at least one a frame, so
  every asking creature is answered within 24 frames (0.4 s at 60 frames a
  second, 0.8 s at 30), and walks its present path meanwhile (ADR-0010
  Decision 13; ADR-0013 Decision 8).
- A goal far from the creature (more than about one 64 m square away) is
  walked in legs: each path leads to the nearest reachable point toward the
  goal, and the creature asks again when it gets there. A leg that brings it
  no nearer counts as no path: Hunting, rule 17's timer runs; Returning, the
  Edge Case "If a Returning creature finds no path home" holds. So a walk
  home from far away can stop in a dead end that a search of the whole place
  would have avoided. This is accepted, and the place's bake warns when a
  placement's `leash_range` is more than one square.

**24. Making room.** Creatures are solid to one another. Hunting creatures
whose `keep_max` is no more than `ring_limit` (4.0 m) take **slots** round
the party so that they do not stand in each other.

- A slot is a bearing from the party. Two taken slots are at least
  `slot_angle` apart (formula 4), which leaves `pack_gap` (0.3 m) between
  the two bodies.
- A creature takes the free bearing nearest its own. Slots are given nearest
  creature first.
- With no free bearing it waits `wait_back` (1.5 m) farther out, and takes a
  slot when one is given up.
- Creatures that keep farther off than `ring_limit` take no slot.

So a crowd fills in from the side it came from, and reaches the party's back
only when the front is full. Party movement and camera's rule 14 already
says what a ring costs the party: it "slows the party and costs it blows,
and never traps it".

**25. Creatures that bar the way.** Creature roster and threat reading marks
some creatures as barring (Party movement and camera, rule 14). For those:

- The creature never moves so that its body comes within `bar_gap` (0.1 m)
  of the party's. Its walk stops there and its lunge is cut short there. It
  therefore never presses the party into anything, which is what Party
  movement and camera's edge case asks.
- Its `push_share` is 0. Blows do not move it.
- Unless its placement says otherwise its `leash_range` is 0: it turns and
  strikes from where it stands, and does not chase.
- Whoever places one must see that its ground does not hold the only way out
  of anywhere the party can get to while it lives, and may stand it only
  where the clear way at its body (the open width between the walls, banks
  or drops there) is at least as wide as its body and less than its body's
  width plus `bar_way_slack` (0.6 m), which Creature roster and threat reading sets
  in its rule 20 (ruling R45). That margin is under the party's own width,
  0.8 m, so the creature fits and the party cannot pass beside it on either
  side. The `loomer`, 3.0 m across, bars a clear way of 3.0 m to under
  3.6 m. `bar_way_slack` is not this rule's `bar_gap` (0.1 m), the distance the
  creature keeps from the party. Creature roster's `bar_road_width` (2.8 m)
  is only the width of the trodden road, which a barring kind must be wider
  than.

That last line answers the question Party movement and camera asked of
systems 12 and 13, whether a barring creature may close a dead end: no, and
it is kept by placement, not by a rule a creature works out.

A party that drops onto a barring creature from above does not pass it: the
body slides back toward where it last stood on ground (Party movement and
camera, rule 14; ruling R71). The creature does not move to make room and
takes nothing from it.

#### The hand

**26. One hand.** A creature has one hand, however many acts its profile
lists. The hand is in exactly one of four states:

| Hand | Meaning |
|------|---------|
| Free | No act is in progress |
| Telling | The tell of an act is running |
| Recovering | The act has released. An open part comes first, then a guarded part |
| Reeling | A tell was broken by a heavy blow (rule 34) |

**27. An act is one row of data.** This system reads the row and runs it.
The rows for real creatures are 13's to write.

| Field | Meaning | Limits |
|-------|---------|--------|
| `id` | The act's name in data | Unique |
| `look` | One word that 31 Combat presentation and feedback turns into a pose and a sound | From 31's list: the seven looks of its rule 10. Two acts of one kind never share one |
| `spell` | Whether `no_spells` bars it | Yes or no |
| `band_min`, `band_max` | The edge gaps between which it may begin | 0 to 60 m, min no more than max |
| `begin_angle` | The party's middle must lie within this of the creature's facing for it to begin | 5 to 180°; 20 unless stated |
| `needs_line` | Whether the line of rule 6 must be clear for it to begin | Yes unless stated |
| `rest` | How long after its recovery this act may not begin again | 0 to 120 s |
| `tell` | How long the tell lasts | `tell_min` (0.4) to 5 s |
| `tell_feet` | `planted`, or `closing`: walking at the party during the tracking part | |
| `tell_turn` | How fast it turns toward the party during the tracking part | 0 to 720° a second |
| `aim_lock` | How long before the release its facing and its aim are fixed | 0.1 s to `tell` |
| `lunge_dist`, `lunge_time` | A rush along its fixed facing in the last part of the tell | 0 to 12 m; 0 to `aim_lock` |
| The strike's shape | Reach, shot or burst, with the numbers Hits, damage and defence's rules 7 to 9 ask for | Theirs |
| `lead` | For a shot or an aimed burst: how far it aims ahead of a moving party | 0 to 1 |
| The strike's weight | Harm, kind, lean, jolt, push, most receivers, falls on, label, and the condition it `carries` with its rank | Hits, damage and defence's rule 5. Written by 13 |
| `recovery` | How long the hand is Recovering after a blow that touched something | 0.3 to 10 s |
| `open` | How much of the start of that recovery the creature is open for | 0 to `recovery` |
| `whiff_scale` | What `recovery` and `open` are multiplied by when the blow touched nothing | 1.0 to 2.0 |

A row outside its limits is refused and reported when the data is read, and
the creature does without that act. One more check is made there: unless
13 marks the creature never open, `open × whiff_scale` must be at least
`open_whiff_min` (0.6 s). A blow that was stepped out of always leaves time
to begin a blow and land it: the shortest main act in the first party winds
up in 0.45 s.

**28. Choosing an act.** In a think, a creature whose mind is Hunting (or
which is cornered, rule 19), whose hand is Free, which carries no
`no_acts`, and which senses the party in that think, begins the **first**
act in its profile's order for which all of these hold:

1. The act is not resting.
2. The edge gap to the party is between `band_min` and `band_max`.
3. The party's middle is within `begin_angle` of the creature's facing.
4. The line of rule 6 is clear, if the act needs it.
5. The act is not a spell, or the creature carries no `no_spells`.
6. Rule 29 lets it begin now.

If none does, it begins nothing and its feet go on by rule 22. A creature
does not strike at what it cannot sense; the one exception is a `blind`
creature, which needs only a last known place (rule 38). The order of
the rows is therefore the creature's whole judgement, and the player changes
what it does by changing the gap.

**29. Taking turns.** This system keeps one **turn book** for the fight: every
tell now running against the party, with the moment it will release. An act
may begin only if both hold:

- Fewer than `tells_at_once` (2) tells are in the book.
- Its own release, which is now plus its `tell`, is at least `release_gap`
  (0.5 s) from every release in the book and from the last release that
  happened (formula 8). A release by a creature that stands alone (below)
  is not counted as that last release.

A tell leaves the book when it releases or is broken. A creature that is
refused keeps moving by rule 22 and asks again at its next think. Shots
count like any other act. A creature that 17 Villain encounters marks as
standing alone is outside the book: it neither counts nor waits.

This answers the question Hits, damage and defence left for this document:
"How many creatures of a pack may strike within a short time?" At most one
blow **released** in any half second, from at most two creatures the player
has to watch at once, however many are in the room. The book counts a shot's
release, not its arrival: a stone is judged when it lands (rule 31), up to
1.4 s later for `sling_shot`, so it may arrive close to another creature's
blow. That is accepted. The stone is a thing in flight that the player can
see coming, and the book would need to know where the party will be to count
arrivals.

**30. The tell.** A tell lasts exactly its `tell`. No stat, condition,
difficulty setting or chance changes that length. It has up to three parts:

- **Tracking**, from its start until `aim_lock` before the release. The
  creature turns toward the party at `tell_turn`. Its feet are planted, or,
  for a `closing` act, walk at the party at its speed.
- **Locked**, the last `aim_lock`. Its facing does not change again. For a
  shot or an aimed burst, the point it aims at is fixed at the moment of the
  lock (formula 3).
- **The lunge**, the last `lunge_time`, inside the locked part. The body
  moves `lunge_dist` along its fixed facing at a steady speed (in frames
  longer than about 0.1 s its end can come late: rule 37). It stops early
  at a wall, at a drop it could not walk down, at another creature, and at
  the party's body.

The lock is the moment the answer becomes safe: once the creature has
stopped turning, where its blow will fall is settled, and the party's feet
are free to be elsewhere. The lock must be shown and heard (Visual/Audio
Requirements).

**31. The release.** In the frame the tell ends, the creature issues one
strike to Hits, damage and defence, from where its body is and the way it
faces in that frame: a reach from its body, a shot from its eye point toward
the locked aim, a burst round itself or at the locked point. It is one moment
(Hits, damage and defence, rule 6). The creature cannot hold it back, repeat
it or aim it again.

From the answer, this system:

- lays the condition the act carries on each receiver that was hit, by
  Conditions' rule 5, passing the hit along so that its rule 6 can judge a
  glancing blow;
- and notes a **whiff**: a reach or a burst that touched no receiver. A shot
  is judged only when it arrives, so a shot's recovery is never a whiff's.

**32. The recovery.** After the release the hand is Recovering for the act's
`recovery`.

- For the first `open` of it the creature is planted, does not turn, and is
  open (rule 33).
- For the rest it is **guarded**: it may turn and step as rule 22 says, and
  may not begin an act.
- After a whiff, both `recovery` and `open` are multiplied by the act's
  `whiff_scale` (formula 6).
- When the recovery ends the hand is Free and the act's `rest` begins.

This is the same price Hero actions sets on a hero's whiff (its rule 17),
paid in the same coin. Stepping out of a blow is worth more than taking it.

**33. Open.** A creature is open (Hits, damage and defence, rule 16) while
any of these holds:

- Its mind is Unaware.
- It carries `asleep`.
- Its hand is in the open part of a recovery.
- Its hand is Reeling.

A creature that was Unaware when a frame began is open to every strike
resolved in that frame, so two blows that land together on an ambushed
creature are both telling. A creature that 13 marks never open is never
marked by this system. A creature is not open merely for being Wary,
Returning, Fleeing or barred from acting. A sleeping creature carries
`no_acts` as well as `asleep` (Conditions, rule 14), and it is open: the
`no_acts` mark takes no reason away, it only adds none.

A sleeping creature is open. Conditions asked that this be decided "with
this loop in mind": sleep, a telling blow that wakes it, sleep again. It is
allowed. Each turn of it costs the party the sleep's own price and one
blow's worth of surprise, and Conditions' `bar_rest` puts six seconds
between sleeps.

**34. Broken tells.** A creature cannot stop its own act. Three things break
a tell from outside. In each, nothing is released and the tell leaves the
turn book.

| Cause | What becomes of the hand |
|-------|--------------------------|
| A stagger (Hits, damage and defence, rule 21) | Reeling for the profile's `reel_time`: planted, not turning, open. The act's `rest` begins |
| The creature gains `no_acts` or `asleep`, or falls (rule 37) | Free. The act's `rest` begins |
| The creature gains `no_spells` during the tell of a spell | Recovering, as after a release that touched something. The act's `rest` begins when that recovery ends (rule 32) |

So every broken act rests for its `rest` (States and Transitions 4): a
`plod_charge` broken by sleep cannot begin again the moment the creature
wakes.

**Never twice running.** The first act a creature begins after Reeling is
**braced**: a stagger during its tell does nothing to its hand. The brace is
spent when that act releases. So a party that can break tells buys an
opening and a breath, and cannot keep a creature from ever striking.
Conditions does the same for barring acts, and Hits, damage and defence for
staggers.

A lunge that had begun when the tell broke stops where the body is.

#### What is done to a creature

**35. A stagger outside a tell.** If the hand is Free, or in the guarded part
of a recovery, the creature **flinches**: for `flinch_time` (0.3 s) it does
not move and begins no act. In the open part of a recovery, or while
Reeling, a stagger adds nothing. How often a creature can be staggered is
Hits, damage and defence's `stagger_rest`. The flinch is the pose Combat
presentation and feedback shows (its rule 23): it is laid over the act the
creature is in and never replaces it, and this system's view carries its
size, solid or telling, the quality of the blow that staggered.

**36. Pushes.** When Hits, damage and defence reports a push, with its
direction and speed, the body slides that way over the ground. It starts at
the speed times the profile's `push_share` and slows steadily to nothing over
`creature_push_time` (0.3 s) (formula 7).

- A wall stops it. An edge does not: a creature can be pushed off a ledge,
  as the party can.
- A push changes neither mind nor hand. A tell goes on, with the facing it
  had.

**37. Falls.** A creature with no ground under it falls as the party does:
by Party movement and camera's rule 11 and its formula 5 (`fall_accel`, up
to `fall_speed_max`), with no steering in the air. The height fallen is
measured from where its feet left the ground to where they land. When it
lands, this system issues a direct strike on it for what Hits, damage
and defence's formula 7 gives for that height, on the creature's own health
limit (up to Creature roster and threat reading's `creature_health_max`),
held to `harm_cap` (999): `bodily`, past armour and wards, with the reason
`fall`. That document offered the formula for this, and its formula 7 now
names a creature's limit (ruling R67).

Whether a creature has ground under it is tested as Party movement and
camera's rule 9 tests the party's (ruling R50). Every move of a creature's
body, its walk, a push (rule 36) and a lunge (rule 30) included, is cut into
pieces no longer than `ground_probe_step` (0.1 m); after each piece the body
is set down on walkable ground within `creature_step` below its feet. If
there is none, a walk or a lunge stops before that piece (rules 23 and 30),
and a push carries the body on into the air: it falls from that piece on.
So a fast push cannot carry a creature across a gap, whatever its speed or
the frame rate (ruling R67). One exception to the frame rate's not
mattering: a frame covers at most 12 pieces of one creature's move
(ADR-0010 Decision 9). A push or a lunge that needs more is carried into the
next frames, so it always covers its whole distance, but its end can come
one or two frames late, and only in frames longer than about 0.1 s. A walk
by path in such frames may cover less ground.

- Falling breaks a tell (rule 34).
- Where it lands, it goes on by rules 15 to 18 from there.
- A creature that falls out of the bottom of the area dies. So does one that
  comes to rest on deep water anyway (a fall from above), as it can stand
  nowhere there.
- A creature never chooses to step off a drop (rule 23). Only a push, or the
  ground going from under it, makes it fall.

**38. The five marks.** Conditions' marks (its rule 14) mean this for a
creature. This system asks Conditions which marks a creature carries at each
think, and hears "mark gained" and "mark lost" in the frame they happen.

| Mark | What the creature does |
|------|------------------------|
| `no_acts` | Begins no act; a tell in progress is broken (rule 34). It stands where it is and turns toward the party at half its `turn_speed`. It is not open on account of the mark; rule 33's other reasons still apply. While it also carries `asleep`, the `asleep` row says what it does |
| `no_spells` | Begins no act marked `spell`. Its other acts are as before |
| `asleep` | Senses nothing: no sight, hearing, nearness or cry. Its mind is Unaware and its meter empty. It does not walk or turn, whatever else it carries; it wins over `no_acts` and `afraid`. It is open. Harm ends the sleep (Conditions), and rule 10 then applies. When the sleep ends with nothing else to rouse it, it is Wary if it is away from home and stays Unaware if it is at home (rule 13; ruling R64) |
| `afraid` | It is Fleeing (rule 19), unless it also carries `asleep`, which wins |
| `blind` | It does not see. It still hears and still notices what is near. Rule 28's tests of gap, angle and line are made against the last place it sensed the party, and a tell tracks that place and locks on it. A party that has moved on unheard is struck at where it was |

#### The rest

**39. What it tells the others.** Every change is announced in the frame it
happens.

| Announcement | Carries |
|--------------|---------|
| Mind changed | The creature, the mind before and after, and the cause |
| Cried | The creature and which creatures it roused |
| Act began | The creature, the act's `id` and `look`, the length of the tell, and when the lock and the lunge fall |
| Aim locked | The creature and the act |
| Act released | The creature, the act, whether it was a whiff, and the lengths of the open and guarded parts that follow |
| Act broken | The creature, the act and the cause from rule 34 |
| Hand changed | The creature, the state before and after, and the length of the new state if it is timed |
| Open began, open ended | The creature and the cause |
| Gave up | The creature and why: lost the party, or no way |

When one change of a creature makes several announcements, they are made in
the order of this table (Act began, Aim locked, then Act released or Act
broken, are the act's), and a release is shaped like a hero's: the strike
and Hits' reply to the creature first, then the creature's own announcements (ADR-0006
Decision 11; ruling R97).

Any system may ask, in any frame, for any creature: its body; its mind; its
hand, the act in hand, how far into the present part it is and how long that
part lasts; whether it is open; its home and its ground; whether it senses
the party and by which sense; how full its meter is; and what is in the turn
book. Nothing about a creature is hidden from the game. What the player is
shown of it is for 13, 30 and 31 to say.

**40. What is saved, and leaving.** In this pass nothing is saved. When a
place is loaded every creature in it is at home, Unaware, with a Free hand
and an empty meter, and the turn book is empty; each is then Active, Still
or Dormant as ADR-0020 ranks it. While the party is in a place, only its
Active creatures think; its Still and Dormant creatures are quiet and keep
their record (rule 3). When the party leaves an area its creatures stop
thinking, whatever their tier. Whether a creature follows, what a save
holds and whether the dead stay dead are for the second pass, 26 and 47.

**41. A behaviour profile is one row of data.** One profile serves every
creature of a kind.

| Field | Meaning | Limits |
|-------|---------|--------|
| `id` | The profile's name in data | Unique |
| `sight_range`, `sight_half_angle` | Rule 6 | 0 to 60 m; 10 to 180° |
| `hear_range` | Rule 7 | 0 to 40 m |
| `cry_range` | Rule 11 | 0 to 40 m |
| `move_speed` | The base of the stat of rule 21 | `creature_speed_min` to `creature_speed_max` (0.5 to 12 m/s at their starting values) |
| `turn_speed` | Rule 21 | 30 to 720° a second |
| `keep_min`, `keep_max` | Rule 22 | 0 to 60 m, min no more than max |
| `leash_range` | Rule 17. A placement may give its own | 0 to 200 m |
| `push_share` | Rule 36 | 0 to 1 |
| `reel_time` | Rule 34 | 0.5 to 3 s |
| Acts | The act rows of rule 27, in the order they are tried | 1 to `acts_max` (6) |

A field outside its limits is reported when the data is read and held to
the nearest limit; a `keep_min` above `keep_max` is held to `keep_max`; a
profile with more than `acts_max` acts keeps the first six. A profile's fields do not lean on one another as an act's do, so a
bad one is mended, where a bad act row is refused (rule 27).

**42. The combat room's three.** The concept asks the combat room for "three
enemy types (one slow and readable, one fast, one ranged)". Until 13 writes
the roster these three profiles stand in. Every figure is a first value to
be tuned in that room, and the names are placeholders. Each strike's weight
is 13's.

"The combat room's three" in this document means these three kinds that
fight. The room also holds a fourth kind, the `loomer`, which bars the way
(Creature roster and threat reading, rule 25 and its `bars` field): the
concept's "one too strong to face". So the room holds the three kinds that
fight, and the `loomer`. Rule 25 applies to it, and its placement is
checked by whoever lays out the room (Creature roster and threat reading,
rule 20).

| | `plodder` | `darter` | `slinger` |
|---|---|---|---|
| What it is | Slow, heavy, readable | Fast, light, bites and is gone | Stands off and shoots |
| Body: radius, height | 0.6 m, 2.0 m | 0.3 m, 0.9 m | 0.35 m, 1.6 m |
| `move_speed` | 3.0 | 6.0 | 4.0 |
| `turn_speed` | 120 | 360 | 180 |
| `sight_range`, `sight_half_angle` | 16 m, 60° | 20 m, 80° | 24 m, 70° |
| `hear_range` | 8 m | 12 m | 10 m |
| `cry_range` | 12 m | 12 m | 15 m |
| `keep_min`, `keep_max` | 0.6 m, 1.6 m | 2.0 m, 3.0 m | 9 m, 14 m |
| `leash_range` | 25 m | 30 m | 20 m |
| `push_share` | 0.3 | 1.0 | 0.8 |
| `reel_time` | 1.5 s | 1.0 s | 1.2 s |

Their acts, in the order they are tried. Every `begin_angle` is 20° and
every act needs a clear line.

| Profile | `id` | Band | Tell: length, feet, turn, lock | Lunge | Shape | Recovery, open, whiff | Rest |
|---------|------|------|--------------------------------|-------|-------|-----------------------|------|
| `plodder` | `plod_charge` | 5.0 to 7.0 m | 1.5 s, planted, 45°/s, 0.6 s | 6 m in 0.6 s | Reach: 1.5 m, 40° | 2.4 s, 1.4 s, 1.5 | 10 s |
| `plodder` | `plod_smash` | 0 to 1.8 m | 1.2 s, planted, 30°/s, 0.4 s | None | Reach: 2.2 m, 50° | 1.8 s, 1.0 s, 1.5 | 0 |
| `darter` | `dart_bite` | 2.0 to 3.0 m | 0.5 s, closing, 90°/s, 0.2 s | 2.5 m in 0.2 s | Reach: 1.0 m, 30° | 1.2 s, 0.5 s, 1.5 | 0 |
| `slinger` | `sling_club` | 0 to 1.2 m | 0.7 s, planted, 60°/s, 0.3 s | None | Reach: 1.4 m, 45° | 1.4 s, 0.8 s, 1.5 | 0 |
| `slinger` | `sling_shot` | 7 to 18 m | 1.1 s, planted, 120°/s, 0.3 s | None | Shot: 22 m/s, radius 0.15 m, range 30 m, no drop; `lead` 1.0. The stone is drawn 0.2 m across, so at the starting `shadow_min`, 0.15 m, it throws a shadow (Combat presentation, rule 7; ruling R80); its hit radius stays 0.15 m | 1.6 s, 0.8 s, 1.0 | 0 |

- Each asks a different answer of the feet. The smash is stepped back from,
  or walked round from early in its tell. The charge is stepped aside from
  at the lock, or backed out of from the start; it catches a party that
  stands to shoot, or that steps back late. The bite catches standing and
  backing away alike, and is answered by a step aside at the lock or by
  running. The shot is dodged by changing course after the lock.
- The far edge of the charge's band is 0.5 m inside its lunge and reach
  together (7.0 m against 6 + 1.5 m), so a party standing anywhere in the
  band is caught.
- The plodder can be backed away from, the slinger cannot but can be outrun,
  and the darter can be neither (rule 21).
- The yardstick under Formulas sets each opening against the first party's
  wind-ups.

**Lenses.** What each role added before the rules were written:

- `game-designer`: the player's questions about a creature are three: what
  is it about to do, where must I not be, and when can I hit it. Rules 30,
  31 and 32 answer one each, and the lock of rule 30 is the hinge between
  the first two. What the player cannot do is make a creature miss by luck,
  or hold one helpless (rules 4 and 34).
- `ai-programmer`: asked for weighted choice between acts, so that a
  creature is not solved in one meeting. Not taken: rule 4 picks the rule a
  player can learn. The same role asked for the turn book (rule 29), for
  thinking apart from timing (rule 3) so that a slow think never makes a
  tell late, and for one ray a think (rule 6).
- `systems-designer`: every state has a way out that needs no player input
  (States and Transitions); no timer can be refreshed for ever (rules 9, 16,
  17 and 34); and a blow's shape is kept apart from its weight so that 13
  can tune harm without moving a tell.
- `gameplay-programmer`: all of it is on the world clock, and nothing
  depends on the frame rate except through `think_interval`, which is
  counted in world time, and in frames longer than about 0.1 s (rule 37). Paths and one ray a think are the only things asked
  of the engine (Open Questions).
- `art-director`: the art bible already asks that "the wind-up must be
  identifiable from one still frame" and that an ordinary creature has "one
  exaggerated attacking part". Rules 30 and 32 add two things the outline
  must carry: the lock, and the open part of a recovery.

Where the lenses pulled apart, the choice was made here and is in Open
Questions: variety against learnability (rule 4), and a fast creature's
half-second tell against the concept's wish that tells be read from the
creature and the sound without watching the hero plates (rule 42).

### States and Transitions

**1. A creature's mind.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Unaware | The place is loaded; or a Wary creature at home has had an empty meter for `stay_wary`; or the creature gains `asleep`, from any living mind, `afraid` or not | The meter rises above 0, or harm that is not the party's (to Wary); the party's harm or a cry (to Hunting); `afraid` while not `asleep` (to Fleeing); `asleep` ends while it carries `afraid` (to Fleeing); `asleep` ends with nothing else to rouse it while away from home (to Wary, with an empty meter; at home it stays Unaware; rule 13); death (to Dead) | Stands at home, facing as placed. Open. Begins no act. Asleep, it stands where it fell asleep |
| Wary | The meter is above 0 and below 1; or a Hunting creature has not sensed the party for `lose_time`; or a Returning creature has reached home; or an Unaware creature is harmed by something that is not the party; or `asleep` ends, with nothing else to rouse it, while the creature is away from home (rule 13) | The meter reaches 1, the party's harm, or a cry (to Hunting); the meter empty for `stay_wary` (to Returning if away from home, to Unaware if at home); `afraid` (to Fleeing); `asleep` gained (to Unaware); death (to Dead) | Turns to the last place it sensed something and stands, or stands as it was if there is none. Not open |
| Hunting | The meter reaches 1; the party's harm; nearness while Returning; a cry; or `afraid` ends while the party is sensed | Not sensed for `lose_time` (to Wary); the no-way timer reaches `no_way_time` (to Returning); `afraid` (to Fleeing); `asleep` gained (to Unaware); death (to Dead) | Moves by rule 22, faces the party, begins acts by rule 28. Open only by rule 33 |
| Returning | The no-way timer ran out; or a Wary creature away from home has had an empty meter for `stay_wary` | Home is reached (to Wary); the party's harm or nearness (to Hunting); `afraid` (to Fleeing); `asleep` gained (to Unaware); death (to Dead) | Walks home by path. Does not see or hear. Not open. Does not mend |
| Fleeing | The creature gains `afraid` while not `asleep`; or `asleep` ends while it carries `afraid` | `afraid` ends (to Hunting if the party is sensed, else Wary); `asleep` gained (to Unaware); death (to Dead) | Walks away from the party inside its ground. Begins no act unless cornered |
| Dead | 13 reports the creature's death | None | No body, no senses, no acts |

**Asleep and afraid together: `asleep` wins.** The creature is Unaware, does
not walk and is open (rules 19 and 38). When the sleep ends, a creature that
still carries `afraid` is Fleeing in that frame. When the sleep ends with
nothing else to rouse it, a creature away from home is Wary and one at home
stays Unaware (rule 13; ruling R64).

Every living state has a way out that needs nothing from the player: time
alone takes a creature from Hunting to Wary to Returning to Wary to Unaware,
and a sleeper away from home from Unaware to Wary to Returning and home.

**2. A creature's hand.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Free | A recovery or a Reeling ends; a tell is broken by `no_acts`, `asleep` or a fall (the act rests, rule 34); the place is loaded | Rule 28 begins an act (to Telling) | Nothing is counted. The feet follow the mind |
| Telling | Rule 28 begins an act | The tell's time has passed: the release, then Recovering. Or, in any frame before the one in which the tell ends (rule 3): a stagger while not braced (to Reeling); `no_acts`, `asleep` or a fall (to Free); `no_spells` in a spell's tell (to Recovering); or death | Counts the tell. Tracks, locks and lunges as rule 30 says. In the turn book |
| Recovering | A release; or a spell's tell broken by `no_spells` | The recovery's time has passed (to Free) | The open part first: planted, facing fixed, open. Then guarded: turns and steps, begins nothing |
| Reeling | A stagger during a tell that was not braced | `reel_time` has passed (to Free, and the next act is braced) | Planted, facing fixed, open |

A flinch (rule 35) is not a state of the hand. It is 0.3 s laid over Free or
over the guarded part of a recovery.

**3. The notice meter.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Empty | The place is loaded; the meter has fallen to 0; the creature gains `asleep` | A think in which the party is sensed | Nothing. `stay_wary` is counted while a Wary creature's meter is here |
| Filling | The party is sensed and the meter is below 1 | It reaches 1 (to Full); a think with no sensing (to Draining) | Rises by `think_interval / notice_time` each think |
| Draining | A think with no sensing while above 0 | It reaches 0 (to Empty); a think in which the party is sensed (to Filling) | Falls by `think_interval × notice_drain / notice_far` each think |
| Full | The meter reaches 1; the party's harm; a cry | The creature leaves Hunting | The creature is Hunting. The meter is not counted while it hunts |

**4. One act of a profile.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Ready | The place is loaded; the `rest` has passed | The act begins | May be chosen by rule 28 |
| In hand | The act begins | Its recovery ends (to Resting); or its tell is broken by a stagger, `no_acts`, `asleep` or a fall (to Resting). A spell's tell broken by `no_spells` stays In hand through the recovery that follows | It is the act the hand is counting |
| Resting | Its recovery ends; or its tell was broken by a stagger, `no_acts`, `asleep` or a fall | `rest` has passed (to Ready) | May not be chosen. An act with a `rest` of 0 is Ready at once |

### Interactions with Other Systems

This system depends on five others, listens to a sixth, and is used by
many. "Rule" is the rule
above that the join rests on. The system marked *, 36, is not listed against
this one in the systems index today; neither depends on the other (see
Dependencies).

| System | Sends in | Takes out | Rule |
|--------|----------|-----------|------|
| 2 Party movement and camera | Where the party's body is, how fast it moves and which way, its facing and its view point; a landing, with its height; "pressing through a creature" | Each creature's body, so that the party can be stopped by it or press through it | 1, 6, 7, 8, 21, 25 |
| 6 Game flow | The world clock; whether the world is Running | Nothing | 2, 3 |
| 7 Heroes and party | The stat catalogue and its combining rule, for the creature stat `move_speed`; a creature bearer from "add creature bearer" | That stat's definition; "add creature bearer" with the kind's stat bases when a creature is made, and "remove bearer" when its body is removed (ruling R46) | 1, 21 |
| 8 Hero actions | "Act released", as a noise | Nothing. No creature reads what a hero is doing | 7 |
| 9 Hits, damage and defence | The answer to each strike; "staggered"; a push, with direction and speed; its formula 7 | Every creature's strike; each creature's body; which creature is open; a direct strike for a fall, with the reason `fall`, held to `harm_cap` (ruling R67) | 1, 31, 33, 34 to 37 |
| 10 Conditions | Which of the five marks a creature carries; "mark gained" and "mark lost" | A call to lay the condition a blow carries, with the hit; the modifier Hobbled puts on `move_speed` goes through 7 | 21, 31, 38 |
| 13 Creature roster and threat reading | For each kind of creature: its body's size, its stats, the weight of each strike, whether it is never open, whether it bars the way, whether it stands alone; "creature died" | The shape of a behaviour profile and of an act row, which 13 fills; every announcement of rule 39 | 20, 25, 27, 33, 41 |
| 17 Villain encounters | Which creature stands alone | These rules, to use or to replace | 29 |
| 30 HUD | Nothing | What can be asked about a creature (rule 39). This system asks for no HUD piece | 39 |
| 31 Combat presentation and feedback | Its list of `look` words (its rule 10) | Every announcement of rule 39, which it turns into poses, effects and sounds | 27, 30, 39 |
| 36 Sound playback and mix * | Nothing | Nothing directly: creature sounds are asked for by 31 | 39 |
| 46 Set-piece stealth | Nothing | What a creature can sense, and the notice meter | 5 to 9 |
| 47 Creature population | Each creature's placement: its kind, home, facing, pack, placement number and, if it has one, its own `leash_range` | "Gave up", "mind changed" | 4, 11, 17, 40 |
| The place itself (level design, and 3 World structure and area loading in the second pass) | Ground marked as walkable for each size of body | Nothing | 23 |

Three joins that are easy to get wrong:

- **Who issues a creature's strike.** This system does, at the release, and
  it is the one that lays the condition a blow carries, as Hero actions does
  for a hero's blow. Hits, damage and defence only resolves the strike, and
  Conditions only judges the call.
- **Who says a creature is dead.** 13 does, because 13 holds the creature's
  health and its "take harm" (Hits, damage and defence, rule 2). This system
  only stops running it.
- **Shape here, weight there.** An act row holds both the timing and shape
  of a blow and its weight. This system gives the row its fields and reads
  all of them; the figures for weight are 13's to write. A change to how
  hard a creature hits never moves a tell.

## Formulas

Eight formulas and three yardsticks. Distances are in metres, times in
seconds on the world clock, angles in degrees. "Flat" means measured along
the ground, ignoring height; flat distance was written for one floor, and
across a floor (rule 6) hearing and the cry are measured along the route
instead (formula 1, rule 11). Every figure marked `data file` is a tuning
knob.

### 1. Noise and hearing

The heard formula is defined as:

`noise = 1 if loud_event, else clamp(flat_speed / loud_speed, 0, 1)`

`hear_reach = hear_range × noise × (1 if line_clear else hear_blocked)`

`across_floor = NOT line_clear AND height_gap > floor_gap`

`heard = NOT asleep AND (if across_floor: loud_event AND route_cost ≤ hear_range; else flat_distance ≤ hear_reach)`

Across a floor (rule 6) footsteps never cross, and a loud event crosses
only by route, at noise 1 and without `hear_blocked` (rule 7; ADR-0020
Decision 6).

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| flat_speed | float | 0–17 m/s | calculated | The party's speed over the ground, pushes included (Party movement and camera, rule 22) |
| loud_speed | float | 2–8 m/s | data file | The speed at which the party is as loud as it gets. Starting value 4.0 |
| loud_event | yes/no | | calculated | Since the creature's last think, a hero's act was released or the party landed from more than `loud_landing` |
| hear_range | float | 0–40 m | data file | The profile's |
| hear_blocked | float | 0–1 | data file | What a wall leaves of hearing. Starting value 0.5 |
| line_clear | yes/no | | calculated | The line of rule 6 |
| flat_distance | float | 0–200 m | calculated | Between the middles of the two bodies |
| height_gap | float | 0–200 m | calculated | The difference in height between the creature's feet and the party's |
| floor_gap | float | 1.7–3.0 m | data file | Above it, with the line cut, the two are across a floor. Starting value 2.5 |
| across_floor | yes/no | | calculated | Rule 6's across a floor |
| route_cost | float | 0–150 m, or none | calculated | The length of path of the creature's route to the party's piece, open ways only, for its size class (ADR-0020 Decision 6); none when no route is found within `route_reach_max` (150 m) |

**Output Range:** noise from 0 to 1; hear_reach from 0 to 40 m; heard is yes
or no.
**Example:** a `plodder` (`hear_range` 8). The party walks at 5.0 m/s: noise
= min(1, 5.0 / 4.0) = **1**, so it is heard within **8 m**, or **4 m** round
a corner. With `walk_slowly` held it moves at 2.0 m/s: noise = **0.5**, heard
within **4 m**, or **2 m** round a corner. Standing still: noise **0**, never
heard.

Across a floor: the same `plodder` stands 3.0 m below the party, under a
floor that cuts the line, at flat distance 0. The party walks over it at
5.0 m/s: across_floor is yes and there is no loud event, so it is **never
heard**, though one floor would hear it at 4 m. A hero's act is released:
with a stair whose route is **7.5 m** of path, it is heard; with a route of
**8.5 m**, or the stair's door shut, it is not.

Boundaries worked: at flat_speed 0 the reach is 0 and only sight and
nearness are left. `loud_speed` cannot be 0, so nothing is divided by it. A
`hear_range` of 0 makes a deaf creature. At `hear_blocked` 0 a wall is
soundproof; at 1 it does nothing. A height_gap of exactly `floor_gap` is
not across a floor, and the flat test is used. A clear line is never
across a floor, however great the height_gap. A route_cost of none never
hears.

### 2. How long noticing takes

The notice_time formula is defined as:

`notice_time = notice_near if near, else clamp(notice_far × flat_distance / sense_range, notice_near, notice_far)`

`thinks_to_notice = ceil(notice_time / think_interval)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| near | yes/no | | calculated | Rule 8: the edge gap is `near_range` or less |
| flat_distance | float | 0–60 m | calculated | Between the middles of the two bodies |
| sense_range | float | above 0, to 60 m | calculated | The larger of `sight_range` (if the party is seen) and formula 1's hear_reach (if it is heard), which gives the shorter time. The formula is used only when the party is sensed, so this is never 0 |
| notice_near | float | 0.2 s to `notice_far`, at most 1.0 s | data file | Starting value 0.3. A `notice_near` above `notice_far` is reported when the data is read and held to `notice_far` |
| notice_far | float | 0.5–4.0 s | data file | Starting value 1.5 |
| think_interval | float | 0.1–0.5 s, and not below `max_world_step` (rule 3) | data file | Starting value 0.2 |

**Output Range:** notice_time from `notice_near` to `notice_far` (the data
check keeps `notice_near` no more than `notice_far`; where they are equal the
time is that one figure at every distance);
thinks_to_notice from 2 to 8 at the starting values. The meter rises by
`think_interval / notice_time` at each think, so a party sensed without a
break is hunted after thinks_to_notice thinks.
**Example:** a `plodder` (`sight_range` 16) that sees the party the whole
time. At 16 m: 1.5 s, 8 thinks, **1.6 s**. At 8 m: 0.75 s, 4 thinks, **0.8
s**. At 4 m: 0.375 s, 2 thinks, **0.4 s**. At 2 m: 0.1875 is held up to 0.3
s, 2 thinks, **0.4 s**.

Boundaries worked: the first think can come up to one `think_interval` after
the party first could be sensed, so the player has up to 0.2 s more than
these figures and never less. If the distance changes, each think uses the
distance at that think. Where hearing reaches farther than sight (a
creature with poor eyes, or a `loud_event`), a party both seen and heard is
timed against the hearing: a test creature with `sight_range` 4 m and
`hear_range` 12 m, seeing and hearing a walking party at 3 m, takes 1.5 × 3 /
12 = 0.375 s, 2 thinks, not 1.125 s and 6. A meter that is draining loses
`think_interval × notice_drain / notice_far` a think: 0.067 at the starting
values, so a full meter is empty after 3 s.

### 3. Where a shot is aimed

The aim_point formula is defined as:

`flight = flat_distance / shot_speed`

`aim_point = party_place + party_velocity × lead × (aim_lock + flight)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| flat_distance | float | 0–60 m | calculated | From the creature's eye point to the party's middle, at the moment of the lock |
| shot_speed | float | 5–80 m/s | data file | The act's shot |
| party_place | point | | calculated | The middle of the party's body at the moment of the lock |
| party_velocity | flat direction and speed | 0–17 m/s | calculated | The party's at the moment of the lock (Party movement and camera, rule 22) |
| lead | float | 0–1 | data file | The act's. 0 aims at where the party stands; 1 aims at where it will be if it keeps its course |
| aim_lock | float | 0.1 s to the tell | data file | The act's |

**Output Range:** a point no farther from the party than
`17 × lead × (aim_lock + flight)`. It is worked once, at the lock, and not
again.
**Example:** a `slinger` 12 m away locks its `sling_shot` (22 m/s, `lead` 1,
`aim_lock` 0.3) on a party walking straight across at 5 m/s. flight = 12 / 22
= 0.545 s. The aim is 5 × (0.3 + 0.545) = **4.23 m** ahead of the party. If
the party keeps walking, the stone takes 0.58 s to get there and the party
is then 4.39 m along: **0.16 m** from the aim, well inside the 0.55 m that
the stone's radius and the body's allow. It hits. If the party stops at the
lock it is 4.23 m from the aim, and the stone passes wide.

Boundaries worked: with `lead` 0, or a party standing still, the aim is the
party's own place. At flat_distance 0 the flight is 0. The flight is not
worked out exactly: the stone flies a little farther to a point off to one
side, which is the 0.16 m above; at 18 m, the far edge of the band, the same
walk leaves 0.19 m. A party pushed after the lock is not followed.

### 4. Room between two creatures

The slot_angle formula is defined as:

`ring_r = party_radius + keep_max + creature_radius`

`slot_angle = 2 × asin(min(1, (radius_a + radius_b + pack_gap) / (2 × ring_r)))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| party_radius | float | 0.3–0.5 m | data file | `body_radius`, 0.4 (Party movement and camera) |
| keep_max | float | 0 to `ring_limit` (4 m at its starting value, at most 6 m) | data file | The profile's. Only creatures at or under `ring_limit` take slots |
| creature_radius, radius_a, radius_b | float | 0.1–3 m | data file | The bodies' radii, from 13 |
| pack_gap | float | 0–1 m | data file | The room left between two bodies. Starting value 0.3 |

**Output Range:** above 0° to 180°. For two creatures of different kinds,
ring_r is the smaller of their two.
**Example:** two `plodder`s (radius 0.6, `keep_max` 1.6). ring_r = 0.4 + 1.6
+ 0.6 = 2.6 m. slot_angle = 2 × asin(1.5 / 5.2) = **33.5°**, so ten of them
ring the party before an eleventh must wait behind. Two `darter`s (radius
0.3, `keep_max` 3.0): ring_r = 3.7 m and slot_angle = **14.0°**.

Boundaries worked: `min(1, …)` holds the angle at 180° when two bodies are
wider than the ring, so two such creatures stand on opposite sides. At
`pack_gap` 0 neighbours touch.

### 5. How far a creature's reach goes

The safe_dist formula is defined as:

`safe_dist = leash_range + creature_radius + far_band + party_radius`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| leash_range | float | 0–200 m | data file | The profile's, or the placement's |
| creature_radius | float | 0.1–3 m | data file | From 13 |
| far_band | float | 0–60 m | calculated | The largest `band_max` among the creature's acts |
| party_radius | float | 0.3–0.5 m | data file | 0.4 |

**Output Range:** 0.4 to 263.5 m, measured flat from the creature's home to
the middle of the party's body. While the party is farther than this, none
of the creature's acts can begin.
**Example:** a `plodder`: 25 + 0.6 + 7.0 + 0.4 = **33.0 m**. A `darter`: 30 +
0.3 + 3.0 + 0.4 = **33.7 m**. A `slinger`: 20 + 0.35 + 18 + 0.4 = **38.75
m**.

Boundaries worked: with `leash_range` 0, a creature that bars the way
reaches only its own far_band. The line is where acts stop beginning, not
where harm stops: a stone loosed before the party crossed it flies on to its
range, and a lunge begun inside it still travels.

### 6. The recovery after an act

The recovery_now formula is defined as:

`scale = whiff_scale if whiff, else 1`

`recovery_now = recovery × scale`

`open_now = open × scale`

`guarded_now = recovery_now − open_now`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| recovery | float | 0.3–10 s | data file | The act's |
| open | float | 0 to recovery | data file | The act's |
| whiff_scale | float | 1.0–2.0 | data file | The act's |
| whiff | yes/no | | calculated | Rule 31: a reach or a burst that touched no receiver. Never yes for a shot |

**Output Range:** recovery_now from 0.3 to 20 s; open_now from 0 to
recovery_now; guarded_now 0 or more.
**Example:** `plod_smash` (1.8, 1.0, 1.5). Landed: open **1.0 s**, guarded
**0.8 s**. Stepped out of: recovery 2.7 s, open **1.5 s**, guarded **1.2
s**. `dart_bite` (1.2, 0.5, 1.5). Landed: open **0.5 s**. Stepped out of:
recovery 1.8 s, open **0.75 s**.

Boundaries worked: with `open` equal to `recovery` there is no guarded part.
With `whiff_scale` 1 stepping out of the blow earns nothing more, and the
act must then have an `open` of at least `open_whiff_min` to pass rule 27's
check.

### 7. How far a push slides a creature

The slide_dist formula is defined as:

`push_slide = push_speed × push_share × max(0, 1 − t / creature_push_time)`

(`push_slide` is the speed of the pushed creature's slide at time `t`. It is
not Party movement and camera's knob `slide_speed`; ruling R75.)

`slide_dist = push_speed × push_share × creature_push_time / 2`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| push_speed | float | 0–8 m/s | calculated | From Hits, damage and defence's report of the push |
| push_share | float | 0–1 | data file | The profile's |
| creature_push_time | float | 0.1–1.0 s | data file | Starting value 0.3, the party's own `push_decay_time` |
| t | float | 0 s and up | calculated | Time since the push |

**Output Range:** slide_dist from 0 to 1.2 m at the starting values, if
nothing stops the body first.
**Example:** Corm's `hew` pushes at 3 m/s. A `plodder` (`push_share` 0.3)
slides 3 × 0.3 × 0.3 / 2 = **0.14 m**. A `darter` (1.0) slides **0.45 m**.
The hardest push there is, 8 m/s, slides a `darter` **1.2 m**, as far as it
carries the party.

Boundaries worked: at `push_share` 0 nothing moves. A second push replaces
what is left of the first, as it does for the party.

### 8. Whether the turn book lets an act begin

The may_begin formula is defined as:

`release_at = now + tell`

`may_begin = tells_in_book < tells_at_once AND every |release_at − r| ≥ release_gap`

where r is each release time in the book, and the time of the last release
that happened.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| now | float | world clock | calculated | The moment of the think |
| tell | float | 0.4–5 s | data file | The act's |
| tells_in_book | int | 0 to `tells_at_once` | calculated | Tells now running against the party |
| tells_at_once | int | 1–4 | data file | Starting value 2 |
| release_gap | float | 0–2 s | data file | Starting value 0.5 |

**Output Range:** yes or no. The most blows that can fall in a second is
`1 / release_gap`: two at the starting value.
**Example:** a `plodder` begins `plod_smash` at 10.0 s; it will release at
11.2. A `darter` asks to begin `dart_bite` (tell 0.5) at 10.6: it would
release at 11.1, 0.1 s from the smash, **refused**. At 10.8: 11.3, 0.1 s,
**refused**. At 11.0: 11.5, 0.3 s, **refused**. At 11.2 the smash has just
released: 11.7 is 0.5 s after it, **allowed**. The bite falls half a second
after the smash.

Boundaries worked: at `tells_at_once` 1 only one creature is ever in a tell.
At `release_gap` 0 only the count limits. A release that happened more than
`release_gap` ago refuses nothing.

### Yardstick: each opening against the first party's wind-ups

Not a formula, and nothing reads it. It shows which of the first party's
acts (Hero actions, rule 31) can be begun when an opening starts and still
land inside it, which is when the wind-up is shorter than the opening. The
wind-ups are `cut` 0.45, `loose` 0.5, `rap` 0.5, `hamstring` 0.7, `sweep`
0.8, `kindle` 1.0 and `hew` 1.1 s.

| Creature's act | Tell | Opening if it landed | Fits inside it | Opening if stepped out of | Fits inside it |
|----------------|------|----------------------|----------------|---------------------------|----------------|
| `plod_smash` | 1.2 s | 1.0 s | All but `kindle` and `hew` | 1.5 s | All |
| `plod_charge` | 1.5 s | 1.4 s | All | 2.1 s | All |
| `dart_bite` | 0.5 s | 0.5 s | `cut` | 0.75 s | `cut`, `loose`, `rap`, `hamstring` |
| `sling_club` | 0.7 s | 0.8 s | `cut`, `loose`, `rap`, `hamstring` | 1.2 s | All |
| `sling_shot` | 1.1 s | 0.8 s | `loose` and `hamstring`, the acts that reach it | 0.8 s | The same |

How to read it:

- **A longer wind-up is begun during the tell.** A tell has a fixed length,
  so an act can be begun before the opening and released into it. To land
  `hew` in the smash's opening it must be begun between 1.1 and 0.1 s before
  the smash falls: almost any time in the tell. Against the bite, `hew` must
  be begun before the bite's tell has even started. That is a guess, not a
  read, and on purpose: the fast one is the quick heroes' to answer.
- **Every creature has an answer in the party.** No opening here is shorter
  than the shortest main act, which is rule 27's check.
- **These pairings are what the combat room tunes** (Hero actions, Open
  Questions: "Are the first wind-ups right against the creatures' tells?").

### Yardstick: what the feet must do

Also not a formula. Each line was worked by stepping rules 30 and 31 and
Hits, damage and defence's formula 1 through the figures of rule 42, six
hundred steps a second, with the party walking at 5.0 m/s or backing away
at 3.75. "Off the line" is that formula's off_angle, which allows for the
width of the party's body.

The table is for a party with no bow being drawn. From the press of `loose`
or `hamstring` to its release the party walks at 3.75 m/s and backs away at
2.81 (Hero actions, rules 19 and 31; ruling R92). The table was not stepped
again at those speeds. Every answer that is a walk is a quarter slower for
that time, so the answers marked "barely" and the answers to the `darter`
are the first to fail. That is the bow's price, and the combat room
measures it.

| Blow | The party's answer | Result |
|------|--------------------|--------|
| `plod_smash`, begun at a gap of 1.5 m | Stand | **Hit** |
| | Back away, beginning any time up to 0.2 s before the blow | The gap passes 2.2 m. Clear |
| | Walk round it from the start of the tell, 2.5 m between middles | The party turns 115° a second about the creature, which follows at 30. It ends 104° off the line, past the 50° half-angle. Clear |
| | Walk round it for the last 0.6 s | 54° off the line. Clear, barely |
| | Walk round it only from the lock, 0.4 s | 37° off the line. **Hit** |
| `dart_bite`, begun at a gap of 2.5 m | Stand | **Hit** |
| | Back away from the start | A gap of 0.07 m at the release. **Hit** |
| | Step aside at the lock | 38° off the line, past 30°. Clear |
| | Step aside for the last 0.1 s only | 8° off the line. **Hit** |
| `dart_bite`, begun at a gap of 3.0 m | Back away from the start | 0.57 m. **Hit** |
| | Step aside at the lock | The lunge carries it past. Clear |
| `dart_bite` at a party running straight away | Keep running | Begun at a gap of 2.9 m or more, the gap at the release is 1.1 m or more: clear. Begun at 2.5 m it is 0.7 m: **hit** |
| `plod_charge`, begun at a gap of 6.0 m | Stand | **Hit** |
| | Step aside from the lock | 2.2 m away and 64° off the line. Clear |
| | Step aside for the last 0.3 s | 44° off the line, past 40°. Clear, barely |
| | Step aside for the last 0.2 s | 29° off the line. **Hit** |
| | Back away from the start | 5.6 m at the release. Clear |
| `plod_charge`, begun at a gap of 5.0 m | Back away only from the lock | 1.25 m at the release, within 1.5. **Hit** |
| | Back away for the last 0.8 s | 2.0 m. Clear |
| `sling_club`, begun at a gap of 1.0 m | Back away, or walk round, from the start | Clear |
| `sling_shot` at 12 m, party walking across | Keep walking | 0.16 m from the aim. **Hit** |
| | Stop, or turn back, at the lock | 4.2 m from the aim. Clear |

What the table says of each creature:

- **The `plodder` punishes standing and lateness, not movement.** Both of
  its blows are clear of a party that starts moving early. It is the one
  that teaches the lock: move by then and the blow misses.
- **The `darter` cannot be backed away from.** Its bite catches a party
  that stands or backs off. The answers are a step aside at the lock, which
  leaves a tenth of a second to be late in, or to be running already.
- **A chasing `darter` mostly misses.** It gains a metre a second on a
  running party, so it comes into its band at the far edge, and from there
  its bite falls 0.1 to 0.2 m short. The margin is thin and is the first
  thing the combat room should look at.
- **The `slinger` punishes a steady course**, whatever the pace.

Several of these are close. That is the state of first figures, not a design
intent, and the combat room moves them.

### Yardstick: getting away

How fast the gap between the party and a chasing creature changes, in metres
a second, from rule 21. A minus sign means the creature gains.

| Creature | Party backs away (3.75) | Party turns and runs (5.0) |
|----------|-------------------------|-----------------------------|
| `plodder` (3.0) | +0.75 | +2.0 |
| `slinger` (4.0) | −0.25 | +1.0 |
| `darter` (6.0) | −2.25 | −1.0 |

The table is for a party with no bow being drawn. During the draw of `loose`
or `hamstring` the party backs away at 2.81 m/s and runs at 3.75 (Hero
actions, rule 19; ruling R92), so the first column is 0.94 worse and the
second 1.25 worse for that time. A party that only backs away and looses
averages 3.41 m/s: +0.41 against a `plodder`, −0.59 against a `slinger`.

From a fight at a creature's home, the party is past formula 5's line after
running 33.0 m, 6.6 s, from a `plodder`, and 33.7 m, 6.7 s, from a `darter`.
The `darter` keeps pace the whole way, and the yardstick above says what its
bites do to a party that keeps running.

### Loops

- **Break, reel, strike, break again.** Breaking a tell opens a creature to
  telling blows, which have more jolt, which could break the next tell.
  Damped twice: the next act is braced (rule 34), and Hits, damage and
  defence's `stagger_rest`.
- **Step out, strike, step out again.** A whiff lengthens the opening, which
  lets a heavier act land. Intended: it is the game. It is damped by the
  player having to step out of every blow, and by the turn book letting a
  second creature strike half a second later.
- **Sleep, strike, sleep.** Allowed (rule 33), and damped by Conditions'
  `bar_rest`.
- **Strike from beyond its ground.** A creature that cannot reach the party
  gives up and does not mend, so a party that shoots from past formula 5's
  line wears it down for the price of time and arrows. Nothing feeds back:
  the creature gets no weaker for it and the party no stronger. It is
  allowed in this pass and is in Open Questions.
- **A cry rouses a pack.** Each cry adds hunters, but a roused creature does
  not cry (rule 11), so it stops at one step.

## Edge Cases

**Senses and noticing**

- **If the party stands still inside a creature's hearing range and outside
  its sight**: it makes no noise and is not noticed, for as long as it
  stands.
- **If two senses sense the party in one think**: the shorter `notice_time`
  is used, which is the one worked with the farther-reaching sense (formula
  2's sense_range).
- **If the party is sensed in some thinks and not in others**: the meter
  rises in the first and falls in the second (rule 9). At the starting
  values one sensed think at 8 m (+0.27) outweighs three unsensed ones
  (−0.067 each).
- **If a hero's act is released, or the party lands hard, beyond a
  creature's `hear_range`**: it is not heard.
- **If a creature is struck by a shot from a party it cannot sense**: it is
  Hunting at once and knows where the party stood when the shot landed (rule
  10). If it does not sense the party after that, rule 16 runs.
- **If the creature that cried dies before `cry_delay` has passed**: the
  creatures it roused still become Hunting.
- **If a cry reaches a creature that is `asleep`, Fleeing, Returning or
  already Hunting**: nothing happens to it.
- **If a `blind` creature has the party standing silent in front of it**: it
  does not sense it, unless the party is within `near_range`. If it sensed
  the party earlier, it strikes at that place (rule 38).
- **If a Hunting creature is circled faster than it can turn**: it still
  senses the party (rule 6 drops the test of facing), but it can begin no
  act until the party is within `begin_angle` of its facing.

**The mind and its ground**

- **If a creature's home is not on walkable ground**: this is reported when
  the place is loaded. The creature stands where it was placed and never
  leaves, and that place counts as home.
- **If the party stands exactly on formula 5's line**: an act may begin. The
  line is inside the creature's reach.
- **If the party walks back into a creature's ground while it is
  Returning**: nothing changes until the creature is home, unless the party
  comes within `near_range` or harms it.
- **If a Returning creature finds no path home**: it stands where it is,
  Wary and then Unaware, and looks for the path again each `stay_wary`. Its
  home does not move.
- **If a lunge or a push carries a creature out of its ground**: it begins
  no act until it has walked back in.
- **If a creature that does not chase (`leash_range` 0) is pushed from
  home**: it walks back to within `home_reach` (0.5 m) of it.
- **If the party is seen across a gap the creature cannot cross**: it is
  Hunting; if it has no act whose band holds the party, the no-way timer
  runs and it is Returning after `no_way_time`.
- **If the party harms a creature again and again from where it cannot
  come**: each blow makes it Hunting, and each time it gives up after
  `no_way_time`. It does not mend and is not made safe. This is allowed in
  this pass (Formulas, Loops; Open Questions).
- **If no hero is Standing**: Hits, damage and defence touches nobody, so
  every blow is a whiff. What follows is defeat. In the combat room it is
  Game flow's stand-in Defeat (its rule 11b): the world stops, and a bare
  screen offers "Try again" and "Quit". "Try again" does not restore
  anything: its Loading tasks are the combat room's launch tasks, in the
  same order, so the party is built anew, as at launch, and then the room
  is loaded and its creatures are made again, at home, as rule 40 says
  (each with a new bearer, rule 1). After the combat room it belongs to
  15 Rest shrines, defeat and return, whose Defeat replaces the stand-in
  when it is written. (Ruling R69.)
- **If the world stops in the middle of a tell**: the tell holds where it
  was and goes on from there when the world runs.
- **If the party leaves the area in the middle of a tell**: nothing is
  released (rule 40).

**The feet**

- **If two creatures want the same slot in one frame**: the nearer takes it;
  between equals, the lower placement number.
- **If the party moves**: slots move with it, and each creature keeps its
  bearing while that bearing is free.
- **If a creature waits behind others for a slot or a turn**: it is not
  giving up. The no-way timer does not count a wait for fellow creatures.
- **If backing away would take a creature off walkable ground or out of its
  ground**: it stands.
- **If the party presses through a creature** (Party movement and camera,
  rule 14): the creature is not moved and goes on with what it was doing. A
  reach from a creature standing inside the party's body passes Hits, damage
  and defence's tests of distance and angle.
- **If Hobbled would take a creature's speed below `creature_speed_min`**:
  it walks at `creature_speed_min` (0.5 m/s at its starting value).
- **If a `closing` tell brings the creature to touch the party**: it stops
  there, and the release still comes.
- **If the only ground between a creature and the party is on a lift or
  another mover**: it has no path. Creatures do not ride movers in this
  pass.
- **If a moving part of a place (a door, a lift) presses on a creature**: it
  pushes the creature as it pushes the party (Party movement and camera,
  rule 16). A creature that cannot be pushed blocks the part, and the part's
  owner puts it back.
- **If a barring creature's lunge would end within `bar_gap` of the party**:
  the lunge is cut short there and the release still comes.

**The hand**

- **If the party leaves the band, or goes out of sight, during a tell**: the
  tell runs to its release. A shot is loosed at the locked aim; if the lock
  had not come, it locks at its time on the last known place.
- **If a lunge is blocked from its first step**: the body does not move and
  the release still comes.
- **If a creature is pushed during a tell**: it slides, keeps its facing and
  releases from where it ends up.
- **If a stagger, a mark that breaks a tell, or a fall reaches a creature in
  the same frame its tell ends**: the release happens (rule 3's order). A
  stagger then finds the hand in the open part of the recovery and adds
  nothing to it; but Hits, damage and defence announced the stagger, so its
  `stagger_rest` still starts, as it does from every stagger Hits announces
  (its rule 21), and the creature cannot be staggered again until it ends.
  A mark or a fall acts on the recovery as it would on any other.
  This matches Hits, damage and defence's rule
  27: two fighters who strike in the same frame both land.
- **If a creature dies in the frame its tell ends**: the strike is issued
  and resolves, by the same rule.
- **If two creatures ask the turn book in one frame**: the nearer is
  answered first, and the second is judged with the first already in the
  book.
- **If every place in the turn book is held by long tells**: the others
  wait and keep moving.
- **If a reach touched a receiver that took no harm** because it was immune
  to that kind: it is not a whiff. A whiff is a blow that touched nothing.
- **If an act that carries a condition falls on all four heroes**: one call
  to lay it is made for each hero that was hit.
- **If a braced creature is staggered during its tell**: nothing happens to
  its hand. Hits, damage and defence still counts its `stagger_rest`.
- **If a Reeling creature gains `no_acts`**: the Reeling runs its time, and
  the hand is then Free and barred.
- **If a creature gains `afraid` during a tell**: the tell runs to its
  release, because a creature cannot stop its own act. It flees after.
- **If a creature gains `asleep` in the open part of a recovery**: the
  recovery runs out while it sleeps. It is open for both reasons.
- **If every act of a profile is refused when the data is read**: the
  creature hunts by standing in its keep band and does nothing else. It is
  reported.
- **If a think is owed more than once in one long frame**: one is made. A
  slow frame makes a creature slower to notice and to choose, never faster,
  and does not change the length of any tell.

**Pushes and falls**

- **If a push would carry a creature into a wall or another creature**: it
  stops there. The other creature is not moved.
- **If a creature is pushed off a drop of `safe_fall` or less**: it takes no
  harm, and goes on from where it lands.
- **If the fall kills it**: 13 is told through the direct strike like any
  other harm. Who is given credit for the kill is 13's and 18's to say.
- **If a creature lands on the party**: Party movement and camera's own edge
  case applies, and the party may walk out at once.
- **If the party comes down on a creature**: the party's body slides back
  toward where it last stood on ground and falls on to the ground, and its
  landing is charged for the whole height (Party movement and camera, rule
  14; ruling R71). The creature does not move to make room, and takes
  nothing from it. A barring creature keeps to rule 25 throughout.

**Degenerate play looked for**

- **Backing away for ever from a slow creature while shooting it**: allowed.
  It is Party movement and camera's rule 4 and the reason the `slinger` and
  the `darter` exist. Where 13 puts a slow creature alone on open ground, it
  has chosen an easy fight.
- **Standing on a ledge above creatures that cannot climb**: allowed in this
  pass, at the price above. Whoever builds a place decides whether to offer
  it.
- **Keeping one creature Reeling for ever**: closed by the brace (rule 34).
- **Pulling a pack one at a time from beyond `cry_range`**: allowed. It is
  the reward for looking before walking in.
- **Following a creature home for a telling blow**: closed. It is not open
  while Returning, nor while Wary at home (rule 18). After `stay_wary` it is
  Unaware again, and an ambush is then worth what any ambush is.
- **Walking slowly up to everything**: allowed, and slow. It works only from
  outside a creature's sight, and a creature facing the road sees the party
  at `sight_range` whatever its pace.

## Dependencies

The index lists these (row 12): 2, 6, 7, 9 and 10 hard, 8 soft, and 3 for
the second pass only. Rows 13, 30 (as soft), 17, 31, 46 and 47 list this
system. Row 36 does not, and neither of the two depends on the other.

| System | Direction | Nature |
|--------|-----------|--------|
| 2 Party movement and camera | This depends on it | Hard. Reads where the party is, how it moves and how it faces; holds the bodies the party meets; sets creature speeds against its rule 4; stops a barring creature short of the party. |
| 9 Hits, damage and defence | This depends on it | Hard. Gives it every creature's strike and body, marks creatures open, and decides what a stagger, a push and a fall do to a creature. |
| 10 Conditions | This depends on it | Hard. Lays the conditions creatures' blows carry; obeys all five marks for creatures; adds the speed stat that Hobbled changes. |
| 6 Game flow | This depends on it | Hard. Everything here is timed on its world clock. |
| 7 Heroes and party | This depends on it | Hard, and narrow: the stat catalogue holds `move_speed`; this system calls "add creature bearer" with the kind's stat bases when a creature is made and "remove bearer" when its body is removed (Heroes and party, rule 12a; ruling R46). Both calls are accepted in every state of the party, so creatures may be made before the party is built (ruling R68). |
| 8 Hero actions | This depends on it | Soft. Hears "act released" as a noise. Without it creatures are only deafer. |
| 3 World structure and area loading | This depends on it | Second pass only: following the party between areas. |
| 13 Creature roster and threat reading | It depends on this | Hard. Fills the profile and act rows this system defines; reports a creature's death; marks creatures never open, barring or standing alone. |
| 17 Villain encounters | It depends on this | Hard. Uses these rules or replaces them for a villain. |
| 30 HUD | It depends on this | Soft. May read what rule 39 offers. |
| 31 Combat presentation and feedback | It depends on this | Hard. Turns every announcement of rule 39 into what is seen and heard (its rules 10, 11 and 39 to 41). |
| 36 Sound playback and mix | Neither depends on the other | None directly. It plays the creature sounds 31 asks for; this system asks it for nothing (its own Dependencies says the same). |
| 46 Set-piece stealth | It depends on this | Hard. Builds on the senses and the notice meter. |
| 47 Creature population | It depends on this | Hard. Places creatures, names their packs, and owns what the second pass leaves it. |

Both directions are stated in the documents that exist: Party movement and
camera's Dependencies lists 12 as depending on it; so do Hits, damage and
defence's, Conditions', Game flow's, Heroes and party's and Creature roster
and threat reading's; Hero actions lists 12 as a soft reader. HUD (30) names this system in its Dependencies,
as Soft. Combat presentation and feedback
(31) names it among its key dependencies, and Sound playback and mix (36)
lists it as neither depending on the other. 17, 46 and 47 are not yet
written.

No loop is made. 13 depends on this system for the shape of its rows and
this system reads 13's rows as data, which is the same relation Hero actions
has with the systems that will give heroes their acts.

## Tuning Knobs

All of these are in data files. A figure in an act row or a profile is 13's
to set for a real creature; the ranges here are what this system accepts.
Every starting value is a first value for the combat room.

**Knobs of the whole system**

| Knob | Starting value | Safe range | Too high | Too low |
|------|----------------|------------|----------|---------|
| `think_interval` | 0.2 s | 0.1–0.5, and never below `max_world_step` (rule 3) | Creatures are slow to notice and to choose; a fast creature dithers | More thinking for no gain the player can see |
| `loud_speed` | 4.0 m/s | 2–8 | Ordinary walking is quiet; hearing stops mattering | Slow steps are as loud as a walk |
| `loud_landing` | 1.0 m | 0.4–3 | Dropping in behind a creature is free | Every kerb is a noise |
| `hear_blocked` | 0.5 | 0–1 | Walls do nothing to sound | A creature round a corner is deaf |
| `floor_gap` | 2.5 m | 1.7–3.0: above `eye_height` (1.6 m) and `creature_step`, under one storey (rule 6; ADR-0020 Decision 6) | A creature one low storey below hears footsteps through the stone, and a crypt under a street stirs at every step | A creature on a dais or a few steps down behind a wall stops hearing footsteps it should |
| `near_range` | 1.2 m | 0.5–1.5 | Above the shortest hero reach (1.6 m) no ambush is possible | The party can stand against a creature's back unnoticed |
| `notice_near` | 0.3 s | 0.2 to `notice_far`, at most 1.0 | Creatures at arm's length are slow to wake | Being close is the same as being seen at once |
| `notice_far` | 1.5 s | 0.5–4.0 | The party can cross open ground in front of anything | A glimpse at the edge of sight is a chase |
| `notice_drain` | 0.5 | 0.1–2 | A half-noticed party is forgotten at once | Wary creatures stay on edge for ever |
| `stay_wary` | 20 s | 5–60 | A creature stays alert long after a chase; ambushes after a retreat are rare | Give up, turn round, and it can be ambushed at once |
| `lose_time` | 6 s | 2–15 | Hiding never works | Stepping behind a pillar ends a fight |
| `no_way_time` | 4 s | 2–10 | A creature stands at the edge of its ground being shot | It gives up in the middle of a fight when the party steps back |
| `cry_delay` | 0.6 s | 0.2–2 | The pack is slow to turn; one can be killed before the rest look round | The whole pack turns as one, and the cry is not read |
| `cry_rest` | 10 s | 2–30 | Not felt | Cries overlap |
| `back_share` | 0.6 | 0.3–1 | Creatures that keep their distance cannot be run down | They do not keep their distance at all |
| `creature_speed_min` | 0.5 m/s | 0.2–1.5 | Hobbled does little | A hobbled creature is a standing target |
| `creature_speed_max` | 12 m/s | 8–15 | Not felt | Caps a fast creature |
| `creature_step` | 0.4 m | 0.2–0.6 | Creatures step down where the party cannot follow up | Creatures are stopped by kerbs the party walks over |
| `ring_limit` | 4.0 m | 2–6 | Shooters take slots round the party | Short-reach creatures stand in each other |
| `pack_gap` | 0.3 m | 0–1 | Few creatures fit round the party | They stand shoulder to shoulder and read as one mass |
| `wait_back` | 1.5 m | 0.5–3 | Waiting creatures drop out of the picture | They crowd the ring |
| `bar_gap` | 0.1 m | 0.05–0.5 | A barring creature's blow falls short | It may press the party |
| `home_reach` | 0.5 m | 0.2–2 | A creature stops short of where it was placed | It shuffles for ever trying to stand exactly on the point |
| `tells_at_once` | 2 | 1–4 | A crowd's tells cannot all be watched | A pack is a queue: each waits its turn while the party kills them one by one |
| `release_gap` | 0.5 s | 0–2 | A pack hits so seldom that numbers do not matter | Blows land together and there is no time to answer each |
| `open_whiff_min` | 0.6 s | 0.45–1.5 | Fast creatures cannot be written | An opening may be shorter than any wind-up |
| `tell_min` | 0.4 s | 0.3–1.0 | Fast creatures cannot be written | A tell too short to see at 30 frames a second |
| `flinch_time` | 0.3 s | 0.1–0.6 | Light blows hold a creature still | A stagger outside a tell is not felt |
| `creature_push_time` | 0.3 s | 0.1–1.0 | Pushed creatures skate | A push is a jump |
| `eye_share` | 0.85 | 0.5–1.0 | Creatures see over walls their bodies hide behind | They cannot see over a kerb |
| `acts_max` | 6 | 1–12 | A creature too varied to learn | Not felt |

**Knobs of a profile and of an act**: every field of rules 27 and 41, with
the limits given there. The ones that matter most to feel:

| Knob | Starting values | Safe range | Too high | Too low |
|------|-----------------|------------|----------|---------|
| `tell` | 0.5 to 1.5 s | 0.4–5 | The blow is announced so early it is forgotten | It cannot be read; the concept's test fails |
| `aim_lock` | 0.2 to 0.6 s | 0.1 s to the tell | The blow is dodged without thought | Stepping aside never works |
| `tell_turn` | 30 to 120° a second | 0–720 | Walking round a creature never works | Every blow is dodged by one step sideways |
| `lunge_dist` | 0 to 6 m | 0–12 | Distance is no defence | Not felt |
| `open` | 0.5 to 1.4 s | 0 to the recovery | The creature is a punching bag | Nothing but the quickest act can answer it |
| `whiff_scale` | 1.0 to 1.5 | 1.0–2.0 | Stepping out of one blow wins the fight | Footwork earns nothing |
| `rest` | 0 to 10 s | 0–120 | The act is never seen twice | A strong act is the only one used |
| `reel_time` | 1.0 to 1.5 s | 0.5–3 | Breaking a tell wins the fight | Breaking a tell is not worth the heavy blow |
| `leash_range` | 20 to 30 m | 0–200 | Getting away takes so long that it fails Pillar 2 | Creatures give up as soon as the party steps back |
| `sight_range` | 16 to 24 m | 0–60 | Nothing can be approached | Creatures notice only what treads on them |
| `move_speed` | 3.0 to 6.0 m/s | `creature_speed_min` to `creature_speed_max` | See rule 21's table | See rule 21's table |

**Knobs owned elsewhere that act here**

| Knob | Owner | Effect here |
|------|-------|-------------|
| `walk_speed_base` (5.0 m/s), `back_factor` (0.75) | Party movement and camera | The two lines of rule 21's table. Changing either moves every creature from one kind to another |
| `careful_factor` (0.4) | Party movement and camera | How quiet `walk_slowly` is, through formula 1 |
| `body_radius` (0.4 m), `eye_height` (1.6 m) | Party movement and camera | Reach, slots and the line of sight |
| `shove_delay`, `shove_factor` | Party movement and camera | What a ring of creatures costs the party |
| `stagger_rest` (1.5 s), `hero_footing` | Hits, damage and defence | How often a tell can be broken, and whether a creature's blow breaks a hero's |
| `safe_fall`, `fall_pct_start`, `fall_double_m`, `fall_pct_max`; `harm_cap` (999) | Hits, damage and defence | What a fall costs a creature (rule 37); `harm_cap` is the most it can cost |
| `ground_probe_step` (0.1 m) | Party movement and camera | The longest piece of a creature's move between two tests for ground (rule 37; ruling R67) |
| `bar_rest` (6 s) | Conditions | How often a creature can be put to sleep or dazed |
| `max_world_step` (0.10 s, safe range 0.05–0.20) | Game flow | Must stay at or under `think_interval`, or thinks are dropped in slow frames. The bound is rule 3's; a `think_interval` below it is held to it |
| Each hero act's `wind_up` | Hero actions | The other side of the first yardstick |

**Knobs that act on each other**

- `tell`, `aim_lock`, `tell_turn`, `lunge_dist` and the strike's range and
  half-angle together decide which answer of the feet works. Changing one
  means working the second yardstick again.
- `open`, `whiff_scale` and the heroes' `wind_up`: the first yardstick.
- `tells_at_once` and `release_gap`: at `release_gap` 0 the count is the only
  limit, and at `tells_at_once` 1 the gap hardly matters.
- `leash_range` and `no_way_time`: together they are how long a retreat
  takes. `stay_wary` is how long before the place can be tried again by
  surprise.
- `notice_far`, `sight_range` and the party's speed: how much open ground
  can be crossed in front of a creature. At the starting values a party
  that walks into the edge of a `plodder`'s sight has 1.6 s, 8 m of walking.
- `near_range` and the heroes' reaches: `near_range` must stay under the
  shortest reach, or no ambush can be struck.
- `think_interval` and `notice_near`: `notice_near` is counted in whole
  thinks, so below `think_interval` it has no further effect.

Not knobs: that a tell's length never changes, that a creature cannot stop
its own act, that nothing here is left to chance, and that nothing mends.
They are the design.

## Visual/Audio Requirements

How each of these looks and sounds is designed by 31 Combat presentation and
feedback, on the art bible's rules, and played through Sound playback and
mix. What must be seen and heard, and when, is this system's requirement,
because the timing game depends on it. Every creature sound is in the
Effects group (Sound playback and mix, rule 3).

| Event | Seen | Heard | Priority |
|-------|------|-------|----------|
| A creature is Unaware | Its rest pose, facing as placed. An Unaware creature must be told from a Wary one by outline | An idle sound, importance Detail | Medium |
| It becomes Wary | The head or the whole body comes up and turns to the place. A held pose, reached in 1 to 2 frames | A short questioning sound, importance Action | High: it is the player's one warning that they have been half noticed |
| It becomes Hunting | It squares to the party and drops into its fighting pose | Its cry, importance Tell, if it cries (rule 11); otherwise a shorter sound | High |
| A fellow's cry rouses it | The same, `cry_delay` after the cry | Nothing of its own: the cry was the sound | Medium |
| An act begins | The wind-up pose for the act's `look`, reached within 2 frames with no ease in and held. The art bible: "the outline lengthens away from its target by at least half, and holds", and "the wind-up must be identifiable from one still frame" | A wind-up sound for that `look`, as long as the tell, placed at the creature, importance Tell | Highest |
| The aim locks | A second, smaller change of the held pose: the creature stops turning and sets. It must read at the middle distance | A short tick or breath within the wind-up sound, at the lock | Highest: it is the moment the answer becomes safe |
| A lunge | The body travels. The pose is the wind-up's, thrown forward | The wind-up sound rising through it | High |
| The release | The release shape, crossing "back along the opposite diagonal", for 1 to 2 frames. A reach leaves a trace of its true range and angle on the ground or in the air for no more than 150 ms. A shot is a made thing with thickness, never a flat card | The release sound, importance Action | High |
| The open part of a recovery | A held pose that reads as spent: overreached, bent, weapon down. It must be told from the guarded part by outline alone | Nothing new, or a breath | Highest: it is the reward |
| The guarded part | The fighting pose again | Nothing | Medium |
| A whiff | The same release, then the open pose held half as long again | A different release sound: the blow finding nothing | High |
| A tell is broken by a stagger: Reeling | The pose snaps to a thrown-back shape in 1 frame and holds for `reel_time` | A hurt sound over the wind-up sound, which stops at once | Highest |
| A braced creature takes a staggering blow in its tell | The wind-up pose does not change. The blow's own mark shows as usual | The wind-up sound goes on | High: the player must see that it did not work |
| A flinch | A 1-frame jolt and back | Part of the blow's own sound | Low |
| A push | The body slides. No new pose | Nothing | Low |
| A fall and a landing | The body drops; a landing pose | A landing sound scaled to the height | Medium |
| It is waiting its turn or its slot | The fighting pose, shifting its feet. It must not look like a tell | Nothing | Medium |
| It gives up | It turns away from the party in a held pose before it walks | A short sound, importance Action | High: the player must know the chase is over |
| Returning | An ordinary walk, back turned | Steps | Low |
| Fleeing | A run, back turned. Cornered: it turns and squares | A frightened sound when it begins | Medium |
| `no_acts`: dazed | A held, swaying pose. It must not look like a wind-up (Conditions, Visual/Audio Requirements) | Conditions' cue | High |
| `asleep` | A lying or slumped pose | A sleeping sound, importance Detail | Medium |
| Dead | Whatever 13 and 31 decide. The body stops being solid in that frame | A death sound | High |

Rules for whoever draws and animates a creature:

- **Three things must be readable at the middle distance**, about 32 pixels
  tall in the world picture (art bible, Section 5, "Distance: what
  survives"): the wind-up, the lock, and the open pose. A creature whose open
  pose can only be seen up close fails rule 32's promise.
- **Nothing is carried by sound alone** (Sound playback and mix, rule 21).
  Each Tell sound here has a pose as its visible equal. And nothing is
  carried by a pose alone for a creature behind the party: the wind-up
  sound is placed at the creature, so a blow from behind is heard coming
  from behind.
- **No warning repeats or loops** (Sound playback and mix, rule 20). A
  wind-up sound plays once, for the length of the tell.
- **A wind-up sound's length is the tell's length.** A sound that ends early
  or late teaches the wrong count. When the world is slowed, the wind-up
  sound follows the world clock with the tell, so it still ends on the
  release: its definition states `follows_world_speed` yes (Sound playback
  and mix, rule 8; Combat presentation and feedback's rule 46 sets it on
  `<kind>.<act>.windup` and `tell.crest`).
- **Two acts of one creature must not share a wind-up pose.** The `plodder`'s
  smash and its charge have to be told apart in the first frame.
- **No bars, rings or marks over a creature.** The art bible forbids "bars
  above heads" and markers on the ground. The trace of a release is the one
  thing drawn on the ground, and it lasts 150 ms.
- **The art bible's shape rules apply**: "one exaggerated attacking part"
  for an ordinary creature, and "Mass rises with danger".

Asset counts are 13's and 31's to give. What this document adds to them, for
each kind of creature: seven held poses beyond rest and walk (wary,
fighting, open, reeling, giving up, dazed and asleep), and for each act a
wind-up, its locked form and a release.

📌 **Asset Spec**: Visual/Audio requirements are defined. After the art bible
is approved, run `/asset-spec system:creature-behaviour` together with 13
and 31, which hold the other half of every row.

## Game Feel

Required: a `Gameplay` system, and the one that sets the beat the player's
hands answer.

### Feel Reference

A creature should feel like the enemies of the action role-playing games in
which each one has a small set of plainly different attacks, each announced
by a held pose and followed by a moment in which it can be punished, and in
which the player's skill is knowing them. What is not wanted is the feel of
the 1998 party games this one looks back to, where a monster walks up and
trades numbers with the party at a rate set by its statistics, and the only
tactic is to walk backwards. Those monsters are remembered for their
numbers. These should be remembered for what they do.

The measure is the concept's: testers "time actions against tells, reading
the creature and the sound without watching the hero plates, after about 15
minutes".

### Input Responsiveness

The player has no input on a creature. What matters is how soon a
creature's changes reach the eye and ear, because the player's own timing
starts from them.

| Action | Target | Notes |
|--------|--------|-------|
| An act beginning, to its wind-up pose and sound | Within 2 frames, 33 ms at 60 | The same target Hero actions sets for a hero's wind-up |
| The lock, to its cue | The same frame, shown within 2 | Later than that and stepping aside is a guess |
| The tell ending, to the strike | The same frame | Rule 31 |
| A release, to the open pose | Within 2 frames of the release shape ending | The opening is being counted from the release |
| A stagger in a tell, to the Reeling pose | 1 frame | It must not look like a release |
| The party crossing a sense's edge, to the Wary pose | Up to `think_interval` plus 2 frames: 0.23 s | The one place a creature answers late on purpose (rule 3) |
| Giving up, to the turned-away pose | The same think, shown within 2 frames | |

### Animation Feel Targets

| Moment | Target | Why |
|--------|--------|-----|
| The start of a tell | The wind-up pose within 2 frames, with no ease in | "Nothing may blur, smear or ease away the start of a wind-up" (art bible) |
| The tracking part | The pose is held; only the turn moves | The player is counting |
| The lock | One change of pose, 1 to 2 frames, then held | A second beat inside the count |
| The lunge | Travel at a steady speed, no ease in or out | Its length and time are the rule; an eased lunge arrives at a different moment than its figures say |
| The release | 1 to 2 frames | The blow is a moment |
| The open part | A held pose for exactly `open_now` | It is a window with hard edges |
| The guarded part | A return to the fighting pose within 2 frames of the open part's end | The end of the window must be as plain as its start |
| Reeling | 1 frame to the pose; held for `reel_time` | |
| Walking and turning | A few key poses; turning at the profile's rate with no ease | The turn rate is something the player walks against |

### Impact Moments

| Moment | What sells it |
|--------|---------------|
| The blow that was stepped out of | The release into empty ground, its different sound, and the open pose held half as long again. The player should feel the creature's weight carry it past |
| A tell broken | The wind-up sound cut dead by the hurt sound, and the pose thrown back in one frame |
| A braced tell that will not break | The heavy blow lands, its mark shows, and the wind-up pose and sound go on unchanged. The dread is that nothing happened |
| The lock | The creature sets. Nothing else in the picture marks it; the cue is in the creature |
| A pack's second blow | It comes half a second after the first, from the other side. The player should have just enough time to know it is coming |
| The creature that stops at the edge of its ground | It stops, turns away and walks. The relief is in how plainly it has finished |
| The ambush | A telling blow on a creature in its rest pose, and its cry cut short if the blow kills |

No shake, flash or slowed world is asked for by this system. Those belong to
31 and to Hits, damage and defence's own impact moments.

### Weight and Responsiveness Profile

- **Weight**: heavy and committed. A creature's body is carried by its own
  blow, and a big one cannot turn fast enough to follow the party round.
- **Player control**: none over the creature, and complete over the answer.
  The feet are never stopped by anything a creature does.
- **Snap quality**: poses snap and hold. Travel is steady. Nothing eases.
- **Acceleration model**: creatures reach their speed at once and stop at
  once. Their speed is a figure the player judges distance by.
- **Failure texture**: when the player is hit, the tell was shown, the lock
  was shown and the reach was true. The blow that hits the party is one the
  player can name.

### Feel Acceptance Criteria

- [ ] After 15 minutes in the combat room, at least four of five testers
      name each creature's acts and what the feet do about each, without
      being asked to look at anything but the creatures.
- [ ] At least four of five testers can tell the open part of a recovery
      from the guarded part for each of the three creatures at 6 m.
- [ ] A tester steps out of the `plodder`'s smash, begins a blow and lands
      it in the opening, at least four times in five tries, on a controller
      and on mouse and keyboard.
- [ ] No tester reports being hit by something they did not see or hear
      coming, with three creatures hunting at once.
- [ ] A tester who decides to leave a fight with any of the three creatures
      gets away with at least one hero Standing, at least four times in
      five, from full health.
- [ ] At least four of five testers describe a retreat as the creature
      giving up, not as the creature vanishing or resetting.

## UI Requirements

This system owns no screen and asks for no HUD piece. A creature shows
everything about itself with its own body and voice (Visual/Audio
Requirements), and the art bible rules out bars and marks over creatures.

| Information | Where it is shown | Who owns that | Note |
|-------------|-------------------|---------------|------|
| What a creature is about to do, and when it is open | On the creature | 31 Combat presentation and feedback | Never as a meter |
| How strong a creature is before it is fought | On the creature, and wherever 13 decides | 13 Creature roster and threat reading | Pillar 2's "must read as too strong before it is fought" |
| A hero hit, a condition laid | The hero plates | 30 HUD, from Hits, damage and defence's and Conditions' announcements | Nothing is added here |
| A view of every creature's mind, hand, timers, senses, ground and slot, and of the turn book | A developer's overlay, never shipped. 31 draws it (its rule 53) | The programmer who builds this system | Needed to tune the combat room. It reads only what rule 39 offers |

Words the player may read because of this system: none. The names of
creatures and of their blows are 13's, under its own group of text keys
(Interface foundation, rule 32).

Accessibility: every cue here has both a pose and a sound, so neither a
player who cannot hear nor one who cannot see fine detail depends on one
channel alone. Whether tells may be slowed for a player who needs more
time is a question for 42 Accessibility options; the hook is Game flow's
world speed (its rule 7), which stretches every time in this document
together.

📌 **UX Flag**: this system has no interface requirements of its own. No
`/ux-design` run is needed for it.

## Cross-References

| This Document References | Target GDD | Specific Element Referenced | Nature |
|--------------------------|------------|-----------------------------|--------|
| The world clock; nothing kept to happen when the world runs again; world speed | `design/gdd/game-flow.md` | Rules 5, 7 and 14; `max_world_step` | Rule dependency |
| The party's body, speed, facing and view point; landings; how a body falls | `design/gdd/party-movement-and-camera.md` | Rules 1, 11 and 22; formula 5 | Data dependency |
| How a body is tested for ground, in pieces no longer than `ground_probe_step` | `design/gdd/party-movement-and-camera.md` | Rule 9; `ground_probe_step` | Rule dependency |
| A body that comes down on a creature slides off toward where it last stood on ground | `design/gdd/party-movement-and-camera.md` | Rule 14 (ruling R71) | Rule dependency |
| The party's walking and backing speeds, as the yardstick for creature speeds | `design/gdd/party-movement-and-camera.md` | Rule 4; `walk_speed_base`, `back_factor`, `careful_factor` | Rule dependency |
| Creatures are solid, are pressed through, or bar the way | `design/gdd/party-movement-and-camera.md` | Rule 14; its edge cases on barring creatures | Rule dependency |
| "Are slow steps quieter to creatures?" and "May a creature that bars the way stand in the only way out of a dead end?" | `design/gdd/party-movement-and-camera.md` | Open Questions | Answered here: rules 7 and 25 |
| A creature is a receiver with a body; what a strike carries; the four shapes | `design/gdd/hits-damage-and-defence.md` | Rules 2, 5 and 6 to 9 | Data dependency |
| Whether a reach touches | `design/gdd/hits-damage-and-defence.md` | Formula 1 | Rule dependency |
| Open | `design/gdd/hits-damage-and-defence.md` | Rule 16 | Ownership handoff |
| Staggers, pushes and falls on a creature | `design/gdd/hits-damage-and-defence.md` | Rules 21 to 23; formula 7; `stagger_rest` | Ownership handoff |
| The answer to a strike, and same-frame order | `design/gdd/hits-damage-and-defence.md` | Rules 26 and 27 | Rule dependency |
| "How many creatures of a pack may strike within a short time?" | `design/gdd/hits-damage-and-defence.md` | Open Questions | Answered here: rule 29 |
| Laying a condition with the hit; a glancing blow carries nothing | `design/gdd/conditions.md` | Rules 5 and 6 | Rule dependency |
| The five marks; announcements of marks gained and lost | `design/gdd/conditions.md` | Rules 14 and 21 | Ownership handoff |
| Barring acts is short and never twice running | `design/gdd/conditions.md` | Rule 15; `bar_rest` | Rule dependency |
| Hobbled changes a creature's speed; "whether a creature can be brought to a stand" | `design/gdd/conditions.md` | Rules 13 and 26 | Answered here: rule 21 |
| "Is a sleeping or a dazed creature open?" | `design/gdd/conditions.md` | Open Questions | Answered here: rule 33 |
| The stat catalogue and its combining rule, for a creature stat | `design/gdd/heroes-and-party.md` | Rules 12 to 16 | Data dependency |
| "Act released", heard as noise; the first party's wind-ups, reaches and whiff rule | `design/gdd/hero-actions.md` | Rules 17, 28 and 31 | Rule dependency |
| "Does a creature read a hero's wind-up?" and "Are the first wind-ups right against the creatures' tells?" | `design/gdd/hero-actions.md` | Open Questions | The first answered here (Overview); the second is the combat room's |
| Importance of a tell; nothing by sound alone; no warning loops | `design/gdd/sound-playback-and-mix.md` | Rules 3, 5, 20 and 21 | Rule dependency |
| Creature shapes, the three shapes of an attack, held poses, what survives at a distance | `design/art/art-bible.md` | Sections 3 and 5 | Rule dependency |
| The combat room and its three enemy types; the go or no-go | `design/gdd/game-concept.md` | MVP step 1 | Rule dependency |
| "Retreat must work"; the first and second pass | `design/gdd/systems-index.md` | The creative director's note on the MVP; the exception to the tier order | Rule dependency |
| Which creatures exist, their stats and the weight of their blows | `design/gdd/creature-roster-and-threat-reading.md` | Rules 1 and 25; its roster | Ownership handoff |
| Placement, packs, what is saved, following between areas; the placement check for barring creatures (rule 25) | 47 Creature population; 26 World state and object identity; 3 World structure and area loading (not yet written) | Their rules | Ownership handoff |
| A hero's release and a creature's strike in one frame | `design/gdd/hero-actions.md` | Its same-frame order (hero releases, creature strikes, condition ticks, movement) | Rule dependency |
| How a tell looks and sounds | `design/gdd/combat-presentation-and-feedback.md` | Its rule 10 (the looks); rule 11 (a wind-up sound exactly as long as the tell, with a knock at the lock); rules 39 to 41 (what is heard of a creature, the open part among it; the trace of a release; rank in the ear) | Ownership handoff |

## Acceptance Criteria

Each criterion names the kind of proof it needs. **Logic** is an automated
test of the rules with made-up creatures and a made-up party, and no picture.
**Integration** is an automated test in the engine with the other system
named. **Visual** and **UI** need a picture kept in
`production/qa/evidence/`.

Unless a criterion says otherwise: every knob is at its starting value; the
creatures are the three stand-ins of rule 42, each at its home on flat open
ground, facing the party, with 100 health and blows that do 10 `bodily`
harm with no jolt, push or condition; the **party** is a test body of radius
0.4 m with its view point at 1.6 m, which the test places and moves, and
every hero in it is Standing; the world is Running; the test steps the world
clock in steps of one sixtieth of a second and says when each creature's
first think falls; times are checked to within one step, and to within one
`think_interval` more where a think decides the moment. "Gap" is the edge
gap. "B" is the moment an act begins. Where a criterion sits on a boundary,
the test sets the gap or the time itself, in figures a binary number holds
exactly, so that rounding does not decide it.

`qa-lead` lens applied by the authoring agent against the rules, formulas
and edge cases as written in this file. What it found is listed after the
criteria.

**Bodies and time**

- [ ] **AC-01** (rule 1, Logic) **GIVEN** a `plodder` (height 2.0 m), a
  `darter` (0.9 m) and a `slinger` (1.6 m) **WHEN** their eye points are
  asked for **THEN** they are 1.70, 0.765 and 1.36 m above their feet, on
  the middle line of the body.
- [ ] **AC-02** (rule 1, Integration with Party movement and camera)
  **GIVEN** a Hunting `darter` at a gap of 2.0 m from a party that stands
  still **WHEN** it begins `dart_bite` and the tell runs **THEN** its body
  stops at a gap of 0 and at no step overlaps the party's body, and the
  release still comes at B + 0.5 s.
- [ ] **AC-03** (rule 2, Logic) **GIVEN** a `plodder` 0.5 s into the tell of
  `plod_smash` **WHEN** the world is stopped for 10 s and then runs **THEN**
  while it is stopped no creature moves, turns, thinks or announces
  anything, and the release comes 0.7 s of world time after it runs again.
- [ ] **AC-04** (rule 2, Logic) **GIVEN** Game flow's world speed at one
  half **WHEN** a `plodder` begins `plod_smash` **THEN** the lock falls 1.6
  s and the release 2.4 s of real time after B, and both at 0.8 and 1.2 s
  on the world clock.
- [ ] **AC-05** (rule 3, Logic) **GIVEN** `think_interval` at 0.1, at 0.2
  and at 0.5 s **WHEN** a `plodder` begins `plod_smash` **THEN** in all
  three the lock falls at B + 0.8 s and the release in the step that
  reaches B + 1.2 s.
- [ ] **AC-06** (rule 3, Logic) **GIVEN** 12 Active creatures, and then 24
  **WHEN** the world runs for one second **THEN** every creature thinks five
  times, and each step holds exactly one think, and then exactly two.
  **AND GIVEN** `think_interval` 0.1 s and one world step of 0.25 s, which
  the test makes itself, past what Game flow allows, to check the guard
  **THEN** each creature thinks once in that step.
- [ ] **AC-07** (rule 4, Logic) **GIVEN** the combat room loaded twice, and
  one recording of the party's movements and of every roll Hits, damage and
  defence makes played into both **WHEN** 60 s have run **THEN** the two
  lists of rule 39's announcements, with their times, are the same.
- [ ] **AC-08** (rule 4, Logic) **GIVEN** two `plodder`s with placement
  numbers 3 and 7, equally far from the party and equally far in bearing
  from the one free slot **WHEN** slots are given **THEN** number 3 takes
  it. **AND GIVEN** number 7 is 0.5 m nearer the party **THEN** number 7
  takes it.

**Senses**

- [ ] **AC-09** (rules 5 and 6, Logic) **GIVEN** an Unaware `plodder`
  (`sight_range` 16 m) and a party straight ahead of it with nothing
  between **WHEN** it thinks **THEN** it sees the party at 16.0 m between
  middles and does not at 16.1 m.
- [ ] **AC-10** (rule 6, Logic) **GIVEN** the party 10 m from a `plodder`
  (`sight_half_angle` 60°) **WHEN** it thinks **THEN** Unaware, it sees the
  party at 60° off its facing and not at 61°; Hunting, it sees the party at
  61° and straight behind it.
- [ ] **AC-11** (rule 6, Integration with the place) **GIVEN** the party 8 m
  in front of an Unaware `plodder` **WHEN** a wall 1.8 m high stands half
  way between them **THEN** the party is not seen; with a wall 1.5 m high it
  is seen; with another creature standing between them it is seen; and with
  no wall, a `plodder` that carries `blind` does not see it.
- [ ] **AC-12** (rule 7 and formula 1, Logic) **GIVEN** a party behind an
  Unaware `plodder` (`hear_range` 8 m), nothing between them, the test
  holding the party's place and giving its speed **WHEN** the creature
  thinks **THEN** at 5.0 m/s the party is heard at 8.0 m and not at 8.1; at
  2.0 m/s it is heard at 4.0 m and not at 4.1; and at 0 m/s it is not heard
  at 2.3 m.
- [ ] **AC-13** (formula 1, Logic) **GIVEN** the same, with the line of rule
  6 cut by a wall and the party moving at 5.0 m/s **WHEN** the creature
  thinks **THEN** the party is heard at 4.0 m and not at 4.1. **AND GIVEN**
  `hear_blocked` 0 **THEN** it is not heard at 1 m beyond the wall; **AND
  GIVEN** `hear_blocked` 1 **THEN** it is heard at 8.0 m.
- [ ] **AC-14** (rule 7, Integration with Hero actions and Party movement
  and camera) **GIVEN** a party standing still 7.9 m behind an Unaware
  `plodder` **WHEN** a hero's act is released **THEN** the party is heard at
  the creature's next think and not at the one after. **AND WHEN** the party
  lands from a drop of 1.1 m at that place **THEN** it is heard at the next
  think; from a drop of 1.0 m it is not. **AND GIVEN** the party 8.1 m away
  **THEN** neither is heard.
- [ ] **AC-15** (rule 8, Logic) **GIVEN** a party standing still behind an
  Unaware `plodder` **WHEN** the creature thinks **THEN** the party is
  sensed at a gap of 1.2 m and not at 1.3 m. **AND GIVEN** the creature
  carries `asleep` **THEN** it is not sensed at a gap of 0.5 m, whatever its
  speed.
- [ ] **AC-16** (rule 9 and formula 2, Logic) **GIVEN** an Unaware `plodder`
  that sees the party at every think, the party's place held **WHEN** the
  thinks are counted from the first that sees it **THEN** the creature is
  Wary at the first and Hunting at the 8th with the party at 16 m, at the
  4th at 8 m, at the 2nd at 4 m and at the 2nd at 2 m.
- [ ] **AC-17** (rule 9, Logic) **GIVEN** an Unaware `plodder` at home that
  sees the party at 12 m for two thinks, after which the party is not sensed
  **WHEN** the thinks go on **THEN** the meter is 0.356 after the two; the
  creature is Wary and never Hunting; the meter is above 0 at the fifth
  unsensed think and 0 at the sixth; and 20 s after that the creature is
  Unaware.
- [ ] **AC-18** (formula 2, Logic) **GIVEN** a party held 6 m from an
  Unaware `plodder`, its speed given as 5.0 m/s **WHEN** it is in front, and
  so both seen and heard **THEN** the creature is Hunting at the 3rd think.
  **WHEN** it is behind, and so only heard **THEN** the creature is Hunting
  at the 6th.
- [ ] **AC-19** (rule 10, Integration with Hits, damage and defence)
  **GIVEN** an Unaware `plodder` and a party 30 m away, beyond every sense
  **WHEN** a strike from the `party` side lands on it **THEN** in that
  frame its mind is Hunting with the cause "harm", its last known place is
  where the party stood in that frame, and the strike was resolved on an
  open creature. **AND GIVEN** a Returning creature **WHEN** the party lays
  a condition on it **THEN** it is Hunting in that frame.
- [ ] **AC-20** (rule 10, Logic) **GIVEN** an Unaware `plodder` **WHEN** it
  is harmed by a strike that is not from the `party` side **THEN** it is
  Wary where it stands, does not turn, is not open, and is Unaware again 20
  s later. **AND GIVEN** a Hunting or a Returning creature **THEN** its mind
  does not change.
- [ ] **AC-21** (rule 11, Logic) **GIVEN** a pack of five `plodder`s
  (`cry_range` 12 m): A, with B 5 m from it, C 12.0 m, D 12.1 m, and E 3 m
  from it and carrying `asleep` **WHEN** A becomes Hunting at time T by
  seeing the party **THEN** "Cried" names B and C; B and C are Hunting at T
  + 0.6 s with A's last known place; D and E are unchanged; and neither B
  nor C cries. **AND GIVEN** A dies at T + 0.3 s **THEN** B and C are still
  Hunting at T + 0.6 s.
- [ ] **AC-22** (rule 11, Logic) **GIVEN** a `plodder` that cried at time T
  **WHEN** it loses the party and becomes Hunting again before T + 10 s
  **THEN** it does not cry. **WHEN** it becomes Hunting again at T + 10 s or
  later **THEN** it cries. **AND GIVEN** a creature with no pack **THEN**
  its "Cried" names nobody.

**The mind**

- [ ] **AC-23** (rule 12, Integration) **GIVEN** any 60 s of the combat room
  with six creatures **WHEN** each creature's "Mind changed" announcements
  are read in order **THEN** each one's mind before is the last one's mind
  after, every change is one that the first table of States and Transitions
  lists, and none follows Dead.
- [ ] **AC-24** (rule 13, Logic) **GIVEN** an Unaware `plodder` and a party
  walking at 5.0 m/s 17 m in front of it **WHEN** 30 s pass **THEN** the
  creature has not moved, turned or begun an act, and is open throughout.
- [ ] **AC-25** (rule 14, Logic) **GIVEN** an Unaware `plodder`
  (`turn_speed` 120) that hears the party for one think, 90° to its side,
  and then senses nothing **WHEN** it is Wary **THEN** it faces that place
  0.75 s later, has not left home, and is not open; **AND** it is Unaware,
  and open, 20 s after its meter emptied.
- [ ] **AC-26** (rules 15, 16 and 18, Logic) **GIVEN** a Hunting `plodder`
  10 m from home that last senses the party at time S **WHEN** nothing is
  sensed after S **THEN** it walks to its last known place; at S + 6.0 s it
  is Wary with an empty meter and "Gave up" says "lost the party"; at S +
  26.0 s it is Returning; it walks home at 3.0 m/s, turns to its home
  facing and is Wary; and 20 s after that it is Unaware. **AND GIVEN** it
  senses the party again at S + 5.8 s **THEN** it stays Hunting, and the six
  seconds are counted afresh.
- [ ] **AC-27** (rule 17, Logic) **GIVEN** a Hunting `plodder`
  (`leash_range` 25 m) and a party in plain sight 40 m from its home
  **WHEN** it hunts **THEN** its middle is never more than 25.0 m from home;
  it begins no act; and 4.0 s after it comes to stand at the edge of its
  ground it is Returning and "Gave up" says "no way".
- [ ] **AC-28** (rule 17 and formula 5, Logic) **GIVEN** a `plodder`
  standing at the edge of its ground on the line from its home to the party,
  facing it, with every act Ready **WHEN** the party's middle is 33.0 m from
  the creature's home (a gap of 7.0 m) **THEN** `plod_charge` begins.
  **WHEN** it is 33.1 m **THEN** no act begins and the creature is Returning
  4.0 s later. **AND GIVEN** a `slinger` likewise **THEN** `sling_shot`
  begins at 38.75 m and no act begins at 38.85 m.
- [ ] **AC-29** (rule 17, Logic) **GIVEN** a `plodder` at the edge of its
  ground whose `plod_charge` has carried it 6 m beyond **WHEN** the recovery
  ends with the party at a gap of 1.5 m in front of it **THEN** it begins no
  act while its middle is more than 25.0 m from home, and walks back in
  first.
- [ ] **AC-30** (rule 17, Logic) **GIVEN** eleven Hunting `plodder`s round a
  party that stands still for 30 s **WHEN** the eleventh has no slot
  **THEN** it does not become Returning. **AND GIVEN** a creature whose
  no-way timer stands at 3.8 s **WHEN** it begins an act, or gets 0.1 m
  nearer a place from which one could begin **THEN** the timer is empty.
- [ ] **AC-31** (rule 18, Integration with Hits, damage and defence)
  **GIVEN** a Returning `plodder` with 40 of 100 health **WHEN** the party
  walks at 5.0 m/s across its front at a gap of 3 m **THEN** it stays
  Returning. **WHEN** the party comes to a gap of 1.2 m, or harms it
  **THEN** it is Hunting. **AND WHEN** it gets home undisturbed **THEN** its
  health is 40, and a strike that lands on it on the way, or in its 20 s of
  being Wary at home, is not resolved on an open creature, and one that
  lands after it is Unaware is.
- [ ] **AC-32** (rule 19, Integration with Conditions) **GIVEN** a Hunting
  `darter` with its hand Free **WHEN** it gains `afraid` **THEN** it is
  Fleeing, walks straight away from the party at 6.0 m/s inside its ground
  and begins no act. **WHEN** a wall or the edge of its ground stops it
  **THEN** it turns to face the party, stands, and begins `dart_bite` when
  rule 28 allows. **WHEN** the mark is lost **THEN** it is Hunting if it
  senses the party and Wary if not. **AND GIVEN** it gains `afraid` 0.2 s
  into a tell **THEN** the release comes at its time and it flees after.
- [ ] **AC-33** (rule 20, Integration with Hits, damage and defence)
  **GIVEN** a `plodder` 0.5 s into `plod_smash`, in a slot **WHEN** 13
  reports its death **THEN** in that frame its mind is Dead, no strike is
  issued then or later, the tell is out of the turn book, its slot is free,
  the party can walk through where it stands, and a strike through that
  place touches nothing. **AND GIVEN** a `slinger` that dies after its stone
  is loosed **THEN** the stone flies on and can hit. **AND GIVEN** a death
  reported in the frame the tell ends **THEN** the strike is issued.

**The feet**

- [ ] **AC-34** (rule 21, Integration with Heroes and party and Conditions)
  **GIVEN** the stat catalogue after start-up **THEN** it holds
  `move_speed` for creatures: tier 2, step 0.01, lowest `creature_speed_min`
  (0.5), highest `creature_speed_max` (12.0); **AND GIVEN** those knobs at
  0.2 and 15 **THEN** the lowest and highest are 0.2 and 15.
  **GIVEN** a `plodder` (base 3.0) **WHEN** Hobbled takes 40% of its speed
  **THEN** it walks at 1.8 m/s and backs away at 1.08. **WHEN** a test
  modifier takes 90% **THEN** it walks at 0.5 m/s. **GIVEN** a `darter`
  **WHEN** a test modifier multiplies its speed by five **THEN** it walks at
  12.0 m/s.
- [ ] **AC-35** (rules 21 and 22, Logic) **GIVEN** each stand-in Hunting,
  its hand Free, and a party standing still beyond its `keep_max` **WHEN**
  it walks **THEN** the gap closes at 3.0, 6.0 and 4.0 m/s, and it turns no
  faster than 120, 360 and 180° a second.
- [ ] **AC-36** (rule 22, Logic) **GIVEN** a Hunting `slinger` (keep band 9
  to 14 m) with its hand Free **WHEN** the gap is 16 m **THEN** it walks
  toward the party and stands at 14 m. **WHEN** the party closes to 8 m
  **THEN** it walks straight back at 2.4 m/s and stands at 9 m. **WHEN** a
  wall, or the edge of its ground, is behind it **THEN** it stands. In all
  three it faces the party. **AND WHEN** its hand is Telling with planted
  feet, or in the open part of a recovery **THEN** it does not move.
- [ ] **AC-37** (rule 23, Integration with the place) **GIVEN** a Hunting
  `plodder` and a party on a ledge **WHEN** the only way to it is a step of
  0.4 m **THEN** the creature walks it. **WHEN** it is a step of 0.5 m, or
  there is no way **THEN** the creature does not, and is Returning once the
  no-way timer has run 4.0 s with the party out of every band. **AND
  WHEN** any creature runs for 10 s **THEN** it has asked for no more than
  one path and cast no more than one line of sight in any think.
- [ ] **AC-38** (rule 24 and formula 4, Logic) **GIVEN** two creatures
  **WHEN** slot_angle is worked **THEN** it is 33.5° for two `plodder`s,
  14.0° for two `darter`s, and 26.7° for a `plodder` and a `darter` (ring_r
  the smaller, 2.6 m). **AND GIVEN** `pack_gap` 1.0 m and two creatures of
  radius 0.5 m and `keep_max` 0 **THEN** it is 180°.
- [ ] **AC-39** (rule 24, Logic) **GIVEN** eleven Hunting `plodder`s and a
  party standing still on open ground **WHEN** they have settled **THEN**
  ten stand in slots no two of which are less than 33.5° apart, no two
  bodies are nearer than 0.3 m, and the eleventh stands 1.5 m farther out
  than its `keep_max`. **WHEN** one of the ten dies **THEN** the eleventh
  takes a slot. **AND GIVEN** three Hunting `slinger`s **THEN** none holds a
  slot.
- [ ] **AC-40** (rule 25, Integration with Party movement and camera and
  Hits, damage and defence) **GIVEN** a test creature that 13 marks as
  barring, with a lunge of 4 m **WHEN** it walks or lunges at a party 2 m
  away **THEN** it stops with a gap of 0.1 m and the release still comes.
  **WHEN** it is pushed at 8 m/s **THEN** it does not move. **AND GIVEN** no
  `leash_range` in its placement **WHEN** the party backs away to 10 m
  **THEN** it has not left home.
- **AC-41** withdrawn at revision, 2026-12-12. It tested a placement check
  that 47 Creature population will build, so it could not be passed by
  building this system. Rule 25's last bullet stays as the requirement on
  47, and the check goes to 47's criteria when 47 is written.

**The hand**

- [ ] **AC-42** (rule 26, Integration) **GIVEN** a `slinger` in a 60 s fight
  **WHEN** its announcements are read **THEN** between each "Act began" and
  the "Hand changed" to Free that ends that act there is no other "Act
  began" of its own, and every "Hand changed" is one that the second table
  of States and Transitions lists.
- [ ] **AC-43** (rule 27, Logic) **GIVEN** act rows that are sound but for
  one field **WHEN** the data is read **THEN** each of these is refused and
  reported, and its creature is loaded without that act: `tell` 0.39;
  `aim_lock` longer than `tell`; `lunge_time` longer than `aim_lock`; `open`
  longer than `recovery`; `whiff_scale` 0.9 or 2.1; `band_min` above
  `band_max`; `begin_angle` 4; two rows with one `id`. A row with `tell`
  0.4 is accepted.
- [ ] **AC-44** (rule 27, Logic) **GIVEN** an act with `whiff_scale` 1.5
  **WHEN** the data is read **THEN** it is accepted with `open` 0.4 s and
  refused with `open` 0.39 s. **GIVEN** `whiff_scale` 1.0 **THEN** it is
  accepted with `open` 0.6 s and refused with 0.59 s. **AND GIVEN** 13 marks
  the creature never open **THEN** all four are accepted.
- [ ] **AC-45** (rule 28, Logic) **GIVEN** a Hunting `plodder` facing the
  party, every act Ready, the turn book empty **WHEN** it thinks **THEN** it
  begins `plod_charge` at gaps of 5.0, 6.0 and 7.0 m; `plod_smash` at 0,
  1.5 and 1.8 m; and nothing at 1.9, 4.9 and 7.1 m. **AND GIVEN**
  `plod_charge` is resting **THEN** it begins nothing at 6.0 m. **AND
  GIVEN** a test profile whose two acts both hold the gap **THEN** it begins
  the first, and the second when the first is resting.
- [ ] **AC-46** (rule 28, Logic) **GIVEN** a Hunting `plodder` at a gap of
  1.5 m, `plod_smash` Ready **WHEN** the party is 21° off its facing
  **THEN** it begins nothing until it has turned to within 20°. **WHEN** the
  line of rule 6 is cut **THEN** it begins nothing. **WHEN** it carries
  `no_acts` **THEN** it begins nothing. **WHEN** it does not sense the party
  in that think **THEN** it begins nothing. **AND GIVEN** a test profile
  whose first act is a spell and whose second is not, both holding the gap
  **WHEN** the creature carries `no_spells` **THEN** it begins the second.
- [ ] **AC-47** (rule 29 and formula 8, Logic) **GIVEN** a turn book
  holding one tell that releases at 12.0 s **WHEN** an act with a tell of
  0.5 s asks to begin **THEN** it is allowed at 11.0 s, refused at 11.25 s
  and at 11.75 s, and allowed at 12.0 s once that tell has released. **AND
  GIVEN** two tells in the book **THEN** it is refused whenever it asks.
  **AND GIVEN** an empty book and a last release 0.75 s ago **THEN** it is
  allowed.
- [ ] **AC-48** (rule 29, Integration with Hits, damage and defence)
  **GIVEN** six Hunting stand-ins, two of each kind, round a party in the
  combat room for 60 s **WHEN** the announcements are read **THEN** at no
  moment are more than two hands Telling, and no two "Act released" are
  less than 0.5 s apart. **AND GIVEN** one creature more that is marked as
  standing alone **THEN** it begins when rule 28's first five tests hold,
  whatever is in the book, and the other six behave as before.
- [ ] **AC-49** (rule 30, Integration with Conditions) **GIVEN** a
  `plodder` that carries Hobbled at its third rank and `no_spells` **WHEN**
  it begins `plod_smash` **THEN** the release comes at B + 1.2 s.
- [ ] **AC-50** (rule 30, Logic) **GIVEN** a `plodder` that begins
  `plod_smash` (`tell_turn` 30° a second, `aim_lock` 0.4 s) while the party
  walks round it at 5.0 m/s **WHEN** the tell runs **THEN** its body does
  not move; by B + 0.8 s it has turned 24°, toward the party; "Aim locked"
  is announced at B + 0.8 s; and from then to the release its facing does
  not change by 0.1°.
- [ ] **AC-51** (rule 30, Integration with the place) **GIVEN** a `plodder`
  that begins `plod_charge` **WHEN** the tell runs on open ground **THEN**
  the body is still until B + 0.9 s, has moved 3.0 m along its locked
  facing at B + 1.2 s and 6.0 m at B + 1.5 s. **WHEN** a wall stands 2.0 m
  ahead of its body **THEN** it stops there. **WHEN** a drop of 0.5 m lies
  2.0 m ahead **THEN** it stops at the edge. **WHEN** another creature, or
  the party, stands in the way **THEN** it stops touching them. In each the
  release comes at B + 1.5 s from where it stopped. **AND WHEN** the tell is
  broken at B + 1.2 s **THEN** the body stays where it is.
- [ ] **AC-52** (rule 31, Integration with Hits, damage and defence and
  Conditions) **GIVEN** any act of rule 42 **WHEN** its tell ends **THEN**
  exactly one strike is issued, in that frame, with the row's shape, from
  the body's place and facing in that frame; a shot leaves from the eye
  point toward the aim fixed at the lock, and a party that moved after the
  lock is not followed. **AND GIVEN** a test act that carries Poisoned at
  rank 1 and touches two heroes of three in reach **THEN** two calls to lay
  it are made, each with its own hit, and a glancing hit lays nothing
  (Conditions, rule 6).
- [ ] **AC-53** (formula 3, Logic) **GIVEN** a `slinger` whose eye point is
  12 m, flat, from the middle of a party walking straight across at 5.0 m/s
  **WHEN** `sling_shot` locks **THEN** the aim point is 4.23 m ahead of the
  party along its course. **AND GIVEN** `lead` 0.5 **THEN** 2.11 m; `lead`
  0, or a party standing still **THEN** the party's own place. **AND WHEN**
  the party turns back after the lock **THEN** the aim point has not moved.
- [ ] **AC-54** (rules 31 and 32 and formula 6, Logic) **GIVEN** each act
  **WHEN** its blow touches a receiver **THEN** the open and guarded parts
  last: `plod_smash` 1.0 and 0.8 s; `plod_charge` 1.4 and 1.0 s; `dart_bite`
  0.5 and 0.7 s; `sling_club` 0.8 and 0.6 s. **WHEN** it touches none
  **THEN** "Act released" says whiff, and they last 1.5 and 1.2 s; 2.1 and
  1.5 s; 0.75 and 1.05 s; 1.2 and 0.9 s. **AND GIVEN** `sling_shot`
  **THEN** they are 0.8 and 0.8 s whether or not the stone hits. **AND
  GIVEN** a reach that touches a receiver immune to its kind **THEN** it is
  not a whiff. **AND GIVEN** no hero Standing **THEN** every reach is a
  whiff.
- [ ] **AC-55** (rule 32, Integration with Hits, damage and defence)
  **GIVEN** a `plodder` whose `plod_charge` touched a hero and released at
  time R **WHEN** the recovery runs **THEN** until R + 1.4 s it neither
  moves nor turns, and a strike resolved in the last step before R + 1.4 s
  is on an open creature; one resolved in the step that reaches R + 1.4 s
  is not; from then to R + 2.4 s it turns and steps by rule 22 and begins no
  act with the party at a gap of 1.5 m; at R + 2.4 s its hand is Free; and
  `plod_charge` cannot begin again before R + 12.4 s.
- [ ] **AC-56** (rule 33, Integration with Hits, damage and defence)
  **GIVEN** a stand-in **WHEN** "is it open" is asked **THEN** the answer is
  yes while it is Unaware, while it carries `asleep`, in the open part of a
  recovery and while Reeling, and no while it is Wary, Returning, Fleeing,
  Hunting and carrying `no_acts` alone, in a tell, or in the guarded part.
  **AND GIVEN** it carries `asleep`, and so `no_acts` too **THEN** yes. **AND GIVEN** two
  strikes of the party that land in one frame on an Unaware creature
  **THEN** both are resolved on an open creature. **AND GIVEN** a creature
  13 marks never open **THEN** the answer is always no.
- [ ] **AC-57** (rule 34, Integration with Hits, damage and defence)
  **GIVEN** a `plodder` 0.5 s into `plod_smash`, not braced **WHEN** Hits,
  damage and defence reports it staggered **THEN** no strike is issued;
  "Act broken" says "stagger"; the tell is out of the turn book in that
  frame; the hand is Reeling for 1.5 s, in which the creature neither moves
  nor turns and is open; and then the hand is Free. **AND GIVEN** the act
  was `plod_charge` **THEN** it cannot begin again for 10 s from the break.
- [ ] **AC-58** (rule 34, Integration with Hits, damage and defence)
  **GIVEN** a `plodder` that has just been Reeling **WHEN** it is staggered
  during the tell of the next act it begins **THEN** its hand stays Telling,
  the release comes at its time, and Hits, damage and defence has still
  begun its `stagger_rest`. **AND WHEN** it is staggered during the tell of
  the act after that **THEN** it is Reeling.
- [ ] **AC-59** (rules 34 and 38, Integration with Conditions) **GIVEN** a
  `plodder` 0.5 s into the tell of `plod_charge` **WHEN** it gains
  `no_acts`, or gains `asleep`, or the ground goes from under it **THEN** no
  strike is issued, the tell is out of the turn book, the hand is Free, and
  `plod_charge` is Resting and cannot begin again for 10 s from the break,
  even if the mark is lost sooner. **AND GIVEN** a
  test act marked `spell` 0.5 s into its tell **WHEN** the creature gains
  `no_spells` **THEN** no strike is issued and the hand is Recovering for
  the act's `recovery`, open for its `open`. **AND GIVEN** an act not marked
  `spell` **THEN** `no_spells` changes nothing.

**What is done to a creature**

- [ ] **AC-60** (rule 35, Integration with Hits, damage and defence)
  **GIVEN** a Hunting `plodder` with its hand Free and the party at a gap of
  1.5 m **WHEN** it is staggered **THEN** for 0.3 s it does not move and
  begins no act, and its hand is still Free. **WHEN** it is staggered in
  the guarded part of a recovery **THEN** the same, and the recovery ends
  when it would have. **WHEN** it is staggered in the open part, or while
  Reeling **THEN** nothing is added and no time changes.
- [ ] **AC-61** (rule 36 and formula 7, Integration with Hits, damage and
  defence) **GIVEN** a push of 3 m/s **WHEN** it is reported on a `plodder`,
  a `slinger` and a `darter` on open ground **THEN** they slide 0.135, 0.36
  and 0.45 m in 0.3 s, at half their starting speed at 0.15 s. **GIVEN** a
  push of 8 m/s on a `darter` **THEN** 1.2 m. **WHEN** a wall is nearer
  **THEN** the body stops at it. **WHEN** an edge is nearer **THEN** the
  body goes over it. **WHEN** a second push comes 0.1 s after the first
  **THEN** the first is dropped. **AND GIVEN** the creature is 0.5 s into a
  tell **THEN** its mind, hand and facing do not change and the release
  comes from where it ends up.
- [ ] **AC-62** (rule 37, Integration with Hits, damage and defence)
  **GIVEN** a `plodder` with a health limit of 100 **WHEN** it is pushed
  off a drop of 8.0 m **THEN** at the landing one direct strike of 20
  `bodily` is issued on it, past armour and wards, with the reason `fall`;
  from 5.5 m, 10; from 3.0 m, none. **AND GIVEN** a stand-in creature with a
  health limit of 20,000 **WHEN** it falls 200 m **THEN** the strike is 999,
  held to `harm_cap` (ruling R67). **AND GIVEN** it was in a tell **THEN** the tell is broken and
  the hand is Free. **AND WHEN** it falls out of the bottom of the area
  **THEN** it dies. **AND GIVEN** a Hunting creature at the top of a drop of
  0.5 m with the party below **THEN** it does not step off.
- [ ] **AC-63** (rule 38, Integration with Conditions) **GIVEN** a Hunting
  `plodder` **WHEN** it carries `no_acts` **THEN** it begins no act, stands,
  turns toward the party at 60° a second and is not open. **GIVEN** a
  creature that carries `asleep` **WHEN** the party walks at 5.0 m/s to a
  gap of 0.5 m, and a fellow of its pack cries 3 m away **THEN** its mind is
  Unaware, its meter is 0 and it is open. **WHEN** the party harms it
  **THEN** Conditions ends the sleep and it is Hunting in that frame. **AND
  GIVEN** a Hunting `darter` that carries both `asleep` and `afraid` **THEN**
  its mind is Unaware, it does not move and it is open; **WHEN** the party
  harms it while `afraid` still holds **THEN** the sleep ends and it is
  Fleeing in that frame, not Hunting. **AND GIVEN** a Hunting `plodder`
  10 m from home that is laid Asleep for 8 s, after which the party stays
  out of its sight, hearing and nearness and nothing harms it **THEN** 8 s
  later the sleep ends and it is Wary with an empty meter, 20 s after that
  (`stay_wary`) it is Returning, and it is not open at any time while Wary.
  **GIVEN** the same `plodder` asleep at home **THEN** when the sleep ends it
  is still Unaware (rule 13; ruling R64).
- [ ] **AC-64** (rule 38, Integration with Conditions) **GIVEN** a Hunting
  `plodder` that carries `blind`, whose last known place is 1.5 m of gap
  straight in front of it, and a party that in fact stands still 3 m to one
  side of that place, unsensed **WHEN** the creature thinks **THEN** it
  begins `plod_smash`, tracks and locks on the last known place, the blow
  falls there, and it is a whiff. **WHEN** the party stands on the last
  known place **THEN** the blow touches it. **AND GIVEN** the same creature
  without `blind` **THEN** it sees the party, turns to it, and begins
  nothing until the party is within 20° of its facing.

**The rest**

- [ ] **AC-65** (rule 39, Logic) **GIVEN** a `plodder` whose `plod_smash`
  begins at B and touches a hero **WHEN** the announcements are read
  **THEN** they are, each in the frame it happens: at B, "Act began" (the
  `id`, the `look`, a tell of 1.2 s, the lock at 0.8 s, no lunge) and "Hand
  changed" from Free to Telling; at B + 0.8 s, "Aim locked"; at B + 1.2 s,
  "Act released" (no whiff, open 1.0 s, guarded 0.8 s), "Hand changed" to
  Recovering and "Open began"; at B + 2.2 s, "Open ended"; at B + 3.0 s,
  "Hand changed" to Free.
- [ ] **AC-66** (rule 39, Logic) **GIVEN** the same act **WHEN** the
  creature is asked about at B + 0.5 s **THEN** its hand is Telling, the act
  in hand is `plod_smash`, it is 0.5 s into a tracking part of 0.8 s, it is
  not open, it senses the party by sight, and the turn book holds one tell
  that releases at B + 1.2 s.
- [ ] **AC-67** (rule 40, Integration with Game flow) **GIVEN** a place
  **WHEN** it is loaded **THEN** every creature is at home, facing as
  placed, Unaware, its hand Free and its meter empty, and the turn book is
  empty. **AND GIVEN** a creature 0.5 s into a tell **WHEN** the party
  leaves the area **THEN** no strike is issued and no creature of that area
  announces anything after.
- [ ] **AC-68** (rule 41, Logic) **GIVEN** profiles that are sound but for
  one field **WHEN** the data is read **THEN** each is reported and loaded
  with the field held to its limit: `sight_half_angle` 5 becomes 10;
  `reel_time` 5 becomes 3; `turn_speed` 10 becomes 30; a `keep_min` of 4
  over a `keep_max` of 3 becomes 3; and a profile with seven acts keeps the
  first six. **AND GIVEN** a placement that gives its own `leash_range`
  **THEN** that one is used.
- [ ] **AC-69** (rule 42, Logic) **GIVEN** the data shipped for the combat
  room **WHEN** it is read **THEN** nothing is refused or reported, and the
  three profiles and five acts hold every figure in rule 42's two tables.

**The yardsticks, and across systems**

- [ ] **AC-70** (second yardstick, Integration with Hits, damage and
  defence) **GIVEN** a `plodder` that begins `plod_smash` on a party at a
  gap of 1.5 m **WHEN** the party backs away at 3.75 m/s from B **THEN** it
  is not touched and the blow is a whiff. **WHEN** it walks round the
  creature at 5.0 m/s from B, 2.5 m between middles **THEN** it is not
  touched. **WHEN** it stands until the lock and then walks round **THEN**
  it is touched.
- [ ] **AC-71** (second yardstick, Integration with Hits, damage and
  defence) **GIVEN** a `darter` that begins `dart_bite` **WHEN** the party
  stands, at a gap of 2.5 m **THEN** it is touched. **WHEN** it backs away
  at 3.75 m/s from B, from a gap of 2.5 m or of 3.0 m **THEN** it is
  touched. **WHEN** it walks aside at 5.0 m/s from the lock, the bite begun
  at a gap of 3.0 m **THEN** it is not. **WHEN** it is running straight
  away at 5.0 m/s and the bite begins at a gap of 3.0 m **THEN** it is not.
- [ ] **AC-72** (second yardstick, Integration with Hits, damage and
  defence) **GIVEN** a `plodder` that begins `plod_charge` **WHEN** the
  party stands, at a gap of 6.0 m **THEN** it is touched. **WHEN** it walks
  aside at 5.0 m/s from the lock **THEN** it is not. **WHEN** it backs
  away at 3.75 m/s from B **THEN** it is not. **WHEN** it stands at a gap
  of 5.0 m until the lock and then backs away **THEN** it is touched.
- [ ] **AC-73** (second yardstick and formula 3, Integration with Hits,
  damage and defence) **GIVEN** a `slinger` that begins `sling_shot` on a
  party 12 m away walking straight across at 5.0 m/s **WHEN** the party
  keeps walking **THEN** the stone hits it. **WHEN** the party stops at the
  lock **THEN** the stone passes more than 3 m from it.
- [ ] **AC-74** (first yardstick, Integration with Hero actions and Hits,
  damage and defence) **GIVEN** the first party in reach of a `plodder`
  whose `plod_smash` has just touched a hero **WHEN** Aldith's `cut` is
  begun in the frame of the release **THEN** it lands on an open creature.
  **WHEN** Corm's `hew` is begun in that frame **THEN** it lands on a
  creature that is not open. **AND GIVEN** the smash was a whiff **THEN**
  `hew` begun in that frame lands on an open creature.
- [ ] **AC-75** (rules 17 and 21, formula 5; the systems index's "Retreat
  must work"; Integration with Party movement and camera and Hits, damage
  and defence) **GIVEN** each stand-in Hunting at its home on open ground,
  alone, and a party that turns and runs straight away at 5.0 m/s, from a
  gap of 1.5 m for the `plodder`, 2.5 m for the `darter` and 7 m for the
  `slinger`, whenever the creature's first think falls **WHEN** the party
  has passed formula 5's line (33.0, 33.7 and 38.75 m from the home)
  **THEN** it has been touched by no blow of the `plodder`, by at most two
  bites and by at most two stones; no act begins after it has passed the
  line; and each creature is Returning no later than 4.2 s after it comes
  to stand at the edge of its ground. **AND WHEN** the party, running from
  the `slinger`, changes course by 90° at each lock **THEN** no stone hits.
- [ ] **AC-76** (rule 1, Integration with Party movement and camera)
  **GIVEN** a Hunting `plodder` in a tell **WHEN** the party presses through
  its body (that document's rule 14) **THEN** the creature is not moved, its
  tell goes on, and its reach touches a party standing inside its body.
- [ ] **AC-77** (rule 34, Integration with Hits, damage and defence)
  **GIVEN** a `plodder` whose tell ends in a given frame **WHEN** a stagger
  on it is reported in that same frame **THEN** the strike is issued, and
  the hand is in the open part of its recovery, not Reeling; **AND WHEN** a
  second blow that would stagger it lands 1.0 s later **THEN** Hits reports
  no stagger, because the `stagger_rest` begun by the first is still
  running (Edge Cases, "The hand").
- [ ] **AC-78** (rule 39, Integration with 31 Combat presentation and
  feedback and Sound playback and mix, when 31 is built) **GIVEN** any act
  of rule 42 **WHEN** it begins **THEN** within two frames one wind-up sound
  of importance Tell starts at the creature's place and the wind-up pose is
  shown; the sound ends at the release and is not repeated; and at the lock
  both a change of pose and a sound within the wind-up sound mark it.
- [ ] **AC-79** (Visual/Audio Requirements, Visual) **GIVEN** each stand-in
  standing 6 m from the camera in the combat room **WHEN** a still frame is
  kept of each of its wind-ups, the locked form of each, its open pose, its
  guarded pose, its Wary pose and its rest pose **THEN** a reviewer who is
  shown them without names sorts every one correctly, and tells the
  `plodder`'s two wind-ups apart from the first frame of each.
- [ ] **AC-80** (Visual/Audio Requirements, Visual) **GIVEN** a 60 s fight
  with six creatures **WHEN** stills are kept of a Wary creature, a tell, a
  lock, a release, an opening and a creature giving up **THEN** no bar,
  ring, number or mark is drawn over or under any creature, and the trace of
  a release is gone 150 ms after it.
- [ ] **AC-81** (UI Requirements, UI) **GIVEN** a build made for developers
  **WHEN** the overlay is switched on in the combat room **THEN** a picture
  is kept that shows, for each creature, its mind, its hand and the time
  left in it, its meter, the senses that hold the party, its ground and its
  slot, and the turn book; **AND GIVEN** a build made to ship **THEN** the
  overlay cannot be switched on.
- [ ] **AC-82** (rule 9 and formula 2, Logic) **GIVEN** an Unaware test
  creature (radius 0.4 m, `sight_range` 4 m, `sight_half_angle` 60°,
  `hear_range` 12 m) and a party held 3 m in front of it, nothing between,
  its speed given as 5.0 m/s, so both seen and heard **WHEN** the thinks are
  counted from the first that senses it **THEN** the creature is Wary at the
  1st and Hunting at the 2nd (sense_range 12 m), not at the 6th.
- [ ] **AC-83** (rule 3 and formula 2, Logic) **GIVEN** knob data with
  `notice_near` 1.0 s and `notice_far` 0.5 s **WHEN** it is read **THEN** it
  is reported, `notice_near` is held to 0.5 s, and a `plodder` that sees the
  party at 4 m, and at 16 m, is Hunting at the 3rd think in both. **AND
  GIVEN** `think_interval` 0.1 s with `max_world_step` 0.2 s **THEN** it is
  reported and `think_interval` is held to 0.2 s.
- [ ] **AC-84** (rule 3, Integration with Hero actions and Hits, damage and
  defence) **GIVEN** a `plodder` whose `plod_smash` tell ends in a given
  frame, with a hero in its reach **WHEN** in that same frame a hero's
  release kills it, or lays a condition that carries `no_acts` on it
  **THEN** the smash is still issued and resolves; and the frame's
  announcements come in rule 3's order: the hero's release, then "Act
  released", then any condition tick, then movement.
- [ ] **AC-85** (rule 1, its stats' bearer, Integration with Heroes and
  party; ruling R46) **GIVEN** the combat room loaded with its creatures,
  the three kinds that fight and the `loomer` (rule 42) **THEN** Heroes and
  party's "add creature bearer" has been called
  once for each creature, with that kind's stat bases from its roster row,
  and each creature's `move_speed` is read from the bearer it got back.
  **WHEN** a creature dies **THEN** "remove bearer" is not yet called;
  **WHEN** its body is removed from the world **THEN** "remove bearer" is
  called once with that creature's bearer, and no other creature's bearer
  is touched.
- [ ] **AC-86** (rule 37, a push tested for ground in pieces, Integration
  with Party movement and camera and Hits, damage and defence; ruling R67)
  **GIVEN** `fall_accel` at its starting value, 22, and a `darter` on flat
  ground with its middle 0.1 m from the near edge of a gap 1.0 m wide and 2.0 m deep **WHEN** a push of 8 m/s toward
  the gap is reported, at 30, 60 and 144 drawn frames a second and again
  with every step at 0.20 s **THEN** every time it leaves the ground over
  the gap and falls into it, and it never ends on the far side.
- [ ] **AC-87** (rules 30 and 37, a lunge tested for ground in pieces,
  Integration with Party movement and camera; ruling R67) **GIVEN** a
  `darter` whose `dart_bite` lunge (2.5 m in 0.2 s) runs straight at a gap
  1.0 m wide and 2.0 m deep, the near edge 1.0 m ahead of its middle, with
  the party beyond the gap **WHEN** the lunge runs, at 30, 60 and 144 drawn
  frames a second and again with every step at 0.20 s **THEN** every time it
  stops on the near side, no more than `ground_probe_step` (0.1 m) short of
  the edge, does not fall, and the release still comes.
- [ ] **AC-88** (Edge Cases, the party comes down on a creature, Integration
  with Party movement and camera; ruling R71) **GIVEN** a `plodder` standing
  on flat ground **WHEN** the party is dropped onto its top from 5 m above
  the ground **THEN** the `plodder` does not move to make room and takes no
  strike from it; the party slides off and lands on the ground.
- [ ] **AC-89** (rule 1, creatures made before the party, Integration with
  Heroes and party; ruling R68) **GIVEN** there is no party yet **WHEN** the
  combat room's creatures are made **THEN** each call to "add creature
  bearer" is accepted and returns a bearer, and each creature's `move_speed`
  is read from it.

**Layered places (Amendment 2026-12-14, ADR-0020)**

In these criteria the test sets each creature's tier, and each route and
its length in metres of path, itself, unless the criterion names ADR-0020's
activity step. "Below" means under a floor that cuts the line of rule 6.

- [ ] **AC-90** (rules 3 and 40, Logic) **GIVEN** 6 Unaware `plodder`s at
  home: 2 Active, 2 Still and 2 Dormant **WHEN** the world runs for one
  second **THEN** each Active one thinks five times, and the Still and
  Dormant ones think no time, count no time and do not move, turn or sense;
  their place, facing, mind, meter, hand and health are exactly as they
  were. **AND WHEN** a Dormant one is made Active **THEN** it goes on from
  that record, and its first think falls within one `think_interval`.
- [ ] **AC-91** (rule 3, only a quiet creature leaves Active, Integration
  with ADR-0020's activity step) **GIVEN** an Active `plodder` **WHEN** the
  party moves so that it is no longer a candidate (no route within
  `route_reach_max` and no sight) while the creature is Hunting, or Wary, or
  in a tell, or falling **THEN** it stays Active for as long as that lasts.
  **AND GIVEN** it is Unaware at home with a Free hand **THEN** it leaves
  Active 2 s (`demote_delay`) after it was first ranked below its tier, and
  not before.
- [ ] **AC-92** (rules 3 and 10, Logic) **GIVEN** a Still, Unaware
  `plodder`, a pack fellow of it Active 5 m away, and a party 30 m away
  **WHEN** a strike from the `party` side lands on the Still one in frame n
  **THEN** in frame n its mind is Hunting with the cause "harm", the strike
  was resolved on an open creature, and it cries; its first think falls no
  earlier than frame n + 1; and its fellow is Hunting 0.6 s after frame n.
- [ ] **AC-93** (rule 6, across a floor, Logic) **GIVEN** a creature and a
  party with the line of rule 6 cut **WHEN** their feet differ in height by
  2.625 m **THEN** they are across a floor; at 2.5 m they are not. **AND
  GIVEN** the line clear and a difference of 10 m **THEN** they are not.
  **AND GIVEN** `floor_gap` 3.0 **THEN** at 2.625 m they are not.
- [ ] **AC-94** (rule 7 and formula 1, footsteps, Logic) **GIVEN** an
  Unaware `plodder` (`hear_range` 8 m) 3.0 m below the party, at flat
  distance 0, with a route of 6 m between them **WHEN** the party walks at
  5.0 m/s and the creature thinks **THEN** the party is not heard. **AND
  GIVEN** the creature 2.5 m below, not across a floor **THEN** the party is
  heard (flat distance 0, within 4 m).
- [ ] **AC-95** (rule 7 and formula 1, a loud event by route, Integration
  with ADR-0020's route graph) **GIVEN** an Unaware `plodder` (`hear_range`
  8 m) 3.0 m below a party standing still, joined to it by a stair **WHEN** a
  hero's act is released **THEN** it is heard at the creature's next think
  with the route at 8.0 m and not at 8.125 m (so `hear_blocked`, which would
  hold a cut line to 4 m, is not applied). **AND GIVEN** the route's only
  door shut **THEN** it is not heard, and the creature stays in its tier;
  **WHEN** the door opens and the act is released again **THEN** it is
  heard. **AND WHEN** it becomes Hunting **THEN** its path to the party runs
  by the stair, and its body is never moved but by walking (rule 23).
- [ ] **AC-96** (rule 11, a cry across a floor, Integration with ADR-0020's
  route graph) **GIVEN** a pack of four `plodder`s (`cry_range` 12 m): A on
  the party's floor; B, C and D 3.0 m below it, each 5 m from A in straight
  line; B's route to A's piece 11.5 m, C's 12.5 m, and D with no route; and
  B and D Dormant **WHEN** A becomes Hunting at time T by seeing the party
  **THEN** B is woken and is Hunting at T + 0.6 s; C and D are unchanged,
  and D stays Dormant. **AND WHEN** A becomes Hunting again before T + 10 s
  **THEN** no second route search is made for A's cry.

**What the `qa-lead` lens found**

- **Every rule and every formula has a criterion.** Rules 1 to 42 are
  named above at least once, and formulas 1 to 8 in AC-12, 16, 53, 38, 28,
  54, 61 and 47. The second cross-document run's changes are AC-62 (as
  amended), AC-86 to AC-89. The Amendment 2026-12-14 (ADR-0020) changes are
  AC-06 (as amended) and AC-90 to AC-96: the three tiers of rules 3 and 40,
  across a floor (rule 6, `floor_gap`), hearing by route (rule 7, formula 1)
  and the cry by route (rule 11).
- **The feel of it is not here.** Whether tells can be read, and whether a
  retreat feels like the creature giving up, are the Feel Acceptance
  Criteria under Game Feel, and they need people.
- **The close calls are left out on purpose.** The second yardstick has
  lines marked "barely". A criterion on one of them would fail when a
  figure is tuned by a hair, so AC-70 to AC-73 use only the lines with room
  in them. The barely lines are tuning, in Open Questions.
- **AC-07 needs a fixed step and recorded rolls**, or it proves nothing. It
  is the one place this system's "nothing is left to chance" can be seen to
  hold.
- **AC-41 was a check of placement, not of a creature**, and is withdrawn
  to 47 (revision, 2026-12-12). The combat room holds a barring creature,
  the `loomer` (Creature roster and threat reading, rule 25 and its `bars`
  field), so the check of its placement is needed there; it is made by
  whoever lays out the room (Creature roster and threat reading, rule 20).
- **AC-75 is worked for a straight run on open ground.** The figures come
  from stepping the rules in a small script at 20 different think moments:
  the most it found was one bite and two stones, and the criterion allows
  one bite more because the `darter`'s margin is thin. A room with corners will give other figures, and that is what
  the combat room is for.
- **AC-78 to AC-80 wait for 13 and 31.** Until creatures have bodies and
  poses, the developer's overlay of AC-81 is how a tell is seen.

## Open Questions

The project has no dates, so each deadline is the piece of work that needs
the answer. The first ten are the owner's: each is a choice this document
made without asking, on the owner's standing instruction, and each stands
until the owner overrules it.

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|------------|
| **Nothing is left to chance** (rule 4). A creature picks its blow by where the party stands, never by a roll, so a creature met twice does the same thing twice. The `ai-programmer` lens asked for weighted choice so that creatures are less quickly solved. | Owner | Before 13 writes the roster | Decided here: no chance. Variety comes from more kinds of creature and from mixed packs, not from dice |
| **Creatures commit, and do not read the heroes.** A creature cannot stop, hold or aim again once its tell has begun, and no creature dodges, blocks or answers a hero's wind-up. Hero actions asked whether a creature reads a wind-up. | Owner | Before 13 and 17 are designed | Decided here: no, for ordinary creatures. A villain (17) may replace these rules |
| **A blow stepped out of leaves a longer opening** than one that landed: half as long again in the first figures (rule 32). | Owner | The combat room | Decided here: yes. It is the same price Hero actions sets on a hero's whiff |
| **An ambushed creature and a sleeping one are open; one that is walking home is not** (rules 18 and 33). Conditions asked the second. | Owner | Before 13 is designed | Decided here. Sleep, strike, sleep again is allowed, at Conditions' six seconds between sleeps |
| **A heavy blow breaks a tell, and never twice running** (rule 34). | Owner | The combat room | Decided here. The same shape as a hero's broken wind-up in Hero actions |
| **Nothing mends.** A creature that gives up keeps its wounds, and a party may wear one down from beyond its ground or from a ledge, at the price of time and arrows (Formulas, Loops). The usual cure is that a creature which gives up is healed, which punishes a retreat. | Owner | Before 47 is designed | Decided here: nothing mends, and the loop is allowed in this pass. If it proves the best way to fight, 13 can give creatures that are shot from safety a reason to leave, not their health back |
| **Slow steps are quieter and standing still is silent** (rule 7). Light and dark make no difference to sight. Party movement and camera asked the first. | Owner | Before 46 is designed | Decided here for this pass. 46 Set-piece stealth may add light |
| **Creatures that bar the way do not chase, cannot be pushed and never press the party**, and none may be placed across the only way out of anywhere (rule 25). Party movement and camera asked the last. | Owner | Before 13 and 47 are designed | Decided here: kept by placement, with a check that 47 carries (formerly AC-41) |
| **At most two tells at once and one blow in any half second**, however many creatures are in the fight (rule 29). Hits, damage and defence asked this. | Owner | The combat room | Decided here. The figures are knobs; that there is a limit is the design |
| **The fastest creatures cannot be outrun.** A `darter` at 6.0 m/s gains on a running party; only the edge of its ground ends the chase (rule 21). The systems index asks that retreat must work. | Owner | The combat room | Decided here: retreat works by the creature's ground, not by its speed. AC-75 is the test |
| Are the first figures right? Several answers of the feet are close: the step aside from a bite must fall in a tenth of a second; a chasing `darter` misses a running party by 0.1 to 0.2 m; walking round a smash must start 0.6 s before it falls (second yardstick). | Game designer | The combat room | Open. They are first values and are expected to move |
| Can a half-second tell be read without watching the hero plates? The concept's go or no-go is that testers "time actions against tells, reading the creature and the sound without watching the hero plates, after about 15 minutes". The `darter` is the hardest case. | Game designer; owner for the verdict | The combat room | Open |
| Does waiting for an opening beat pressing as soon as a hand is ready? Hero actions carries this as the creative director's concern. This document's part of the answer is the first yardstick: only `cut` fits a landed bite's opening, and every act fits an opening that was stepped out of. | Game designer | The combat room | Open. Answered on paper, not yet in play |
| What 13 Creature roster and threat reading must give for each kind of creature: the size of its body, its stats, the weight of each blow and the condition it carries, whether it is never open, whether it bars the way, whether it stands alone, and "creature died". | Whoever designs 13 | When 13 is designed | Answered 2026-12-12 by Creature roster and threat reading, rules 1 and 25 (`design/gdd/creature-roster-and-threat-reading.md`). The three stand-ins of rule 42 keep their profiles and act shapes; 13 adds their health, stats and weights, and a fourth kind |
| The `look` words, and what the poses cost. Each kind of creature needs seven held poses beyond rest and walk, and for each act a wind-up, its locked form and a release (Visual/Audio Requirements). With the art bible's rule that a wind-up is readable from one still frame, that is the price of every new creature. | Art director; whoever designs 13 and 31 | When 13 and 31 are designed | Partly answered 2026-12-12: the `look` words are in 31's rule 10, one for each of the seven first acts. What the poses cost is still open, and 31 asks for one more held offset, a limp, for each kind that walks |
| How are paths found for bodies of different sizes, and how many creatures may think in one place? The rules ask the engine for one path and one line of sight a creature a think. `docs/engine-reference/godot/modules/navigation.md` lists the path queries; whether one map serves every body radius has not been tried on Godot 4.7.2. | Technical director; Godot specialist | When the architecture is written | Closed 2026-12-13 by reference (ruling R98). Paths: one map per size class (ADR-0010 Decision 12). Creatures: 24 may be awake in a place, a proposed figure until the benchmark is run on the reference machine (ADR-0013 Decisions 3 and 8); a place with more than 24 creatures is refused when it is baked (ADR-0001). No budget in milliseconds is set here. **Amended 2026-12-14 (ADR-0020):** 24 are Active and think (up to 32 by harm or a cry), 24 more are Still, and the rest are Dormant. A place may hold up to 256 creature placements (`creatures_placed_max`); the bake refuses a place only past 256 |
| The second pass: does a creature follow the party out of an area, what is saved of a creature, do the dead stay dead, and do creatures walk a beat? | Whoever designs 3, 26 and 47 | When each is designed | Open. In this pass nothing is saved and nothing leaves (rule 40) |
| Harm that is not the party's only makes an Unaware creature Wary (rule 10). Do creatures ever fight each other, flee a hazard, or go to a fellow's aid when no cry was given? | Whoever designs 13 and 47 | When each is designed | Open. Nothing in the first build harms a creature but the party and a fall |
| May tells be slowed for a player who needs more time? Game flow's world speed stretches every time here together. | Whoever designs 42 Accessibility options | When 42 is designed | Open |
| Is the Wary pose enough warning of being half noticed, with no meter shown? | Whoever designs 46 Set-piece stealth | When 46 is designed | Open. This document shows the player nothing but the creature |
| Creatures that fly, swim, climb or ride a lift are not in this pass (rule 23). | Whoever designs 13 | When 13 is designed | Open |
| `blind` on a creature (rule 38) is written before Conditions' Blinded exists; that condition is planned for the vertical slice. | Whoever builds Blinded | When it is built | Open. To be checked against the rule then |
| The systems index listed this system against 2, 9 and 10 only. It also rests on 6 and 7 and listens to 8, and 30 and 31 depend on it. | Whoever runs the next mapping pass | The next mapping pass | Resolved 2026-12-12: the index lists these (row 12 adds 6, 7 and 8; rows 30 and 31 list 12) |
| Game flow and Heroes and party did not name this system in their Dependencies. | Authoring agent | This pass | Resolved 2026-12-12: a line was added to each |
| **Notice time with two senses** (formula 2, rule 9). | Agent team | This revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: sense_range is the larger of sight and hearing, so the shorter time is used, and `notice_near` is held to no more than `notice_far` |
| **A sleeping creature is open although it carries `no_acts`** (rules 33 and 38). | Agent team | This revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: `no_acts` adds no reason to be open and takes none away |
| **Asleep and afraid together** (rule 19; States and Transitions 1). | Agent team | This revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: `asleep` wins; when the sleep ends a creature still `afraid` is Fleeing |
| **What a broken act does next** (rule 34; States and Transitions 4). | Agent team | This revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: every broken act rests for its `rest`, so a charge broken by sleep is not begun again on waking |
| **The half-second limit counts releases, not arrivals** (rule 29). A stone may land close to another creature's blow. | Agent team | This revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: releases only; a stone in flight is seen coming |
| **Order inside one frame and the step bound** (rule 3). | Coordinating agent (rulings R4 and R18) | This revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: hero releases, then creature strikes, then condition ticks, then movement; a tell ending in a frame releases in it; `max_world_step` at or under `think_interval`, which is held to it |
| **Placement check for barring creatures** (formerly AC-41). | Whoever designs 47 | When 47 is designed | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: moved to 47's criteria; rule 25's last bullet is the requirement on 47. Closed 2026-12-13 by reference (ruling R99): the place's bake makes the check and fails a place that breaks it, naming the placement (ADR-0001 Decision 7, "Placement checks"): a barring kind stands where the clear way is at least its width and under its width plus `bar_way_slack`, and with its body in the way every part an arrival reaches still holds an arrival; a rank 4 or 5 kind is seen from the party's eye height from `read_range` on every way from an arrival (the roster's rules 20 and 21) |
| **AC-75's bound** (at most two bites and two stones) comes from a stepping script that is not kept in the repository. | QA lead | Before AC-75 is automated | Open. The script should be kept under `tests/` beside the criterion |
| **What follows when no hero is Standing, in the combat room** (Edge Cases, "If no hero is Standing"). | Cross-document review | — | Decided 2026-12-12 at the cross-document review (ruling R36); it stands until the owner overrules it: Game flow's stand-in Defeat (its rule 11b), until 15 Rest shrines, defeat and return adds its own |
| **A stagger in the frame a tell ends still starts the stagger rest** (Edge Cases, "The hand"; AC-77). | Cross-document review | — | Decided 2026-12-12 at the cross-document review (ruling R43); it stands until the owner overrules it: Hits' `stagger_rest` runs from every stagger Hits announces, whatever this system made of it |
| **Where shots and landings sit in a frame** (rule 3). | Cross-document review | — | Decided 2026-12-12 at the cross-document review (ruling R40); it stands until the owner overrules it: inside the movement step, in the order Hits' rule 27 gives: bodies move, then shots step, then landings are charged |
| **A sleep that ends by time** (rules 13 and 38; States and Transitions 1; AC-63). | Coordinating agent | — | Decided 2026-12-12 after the second review (ruling R64); it stands until the owner overrules it: when `asleep` ends with nothing else rousing the creature, it becomes Wary if it is away from home and stays Unaware if it is at home |
| **The way a barring creature stands across** (rule 25). | Coordinating agent | — | Decided 2026-12-12 after the second review (ruling R45); it stands until the owner overrules it: a barring creature may be placed only where the clear way at its body is at least its body's width and less than its body's width plus Creature roster and threat reading's `bar_way_slack` (0.6 m); `bar_road_width` is only the width of the trodden road |
| **Creature bearers in the stat catalogue** (rule 1; Interactions and Dependencies, row 7; AC-85). | Coordinating agent | — | Decided 2026-12-12 after the second review (ruling R46); it stands until the owner overrules it: this system calls Heroes and party's "add creature bearer" with the kind's stat bases when a creature is made, and "remove bearer" when its body is removed |
| **A creature's fall** (rule 37; Interactions, row 9; Knobs owned elsewhere; AC-62, AC-86, AC-87). | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R67); it stands until the owner overrules it: a creature's fall is charged by Hits' formula 7 on the creature's own health limit, held to `harm_cap`, as a direct strike with the reason `fall`; every move of a creature's body, pushes and lunges included, is tested for ground in pieces no longer than `ground_probe_step`, as Party movement and camera's rule 9 tests the party's |
| **Creature bearers do not depend on the party** (rule 1; Dependencies, row 7; AC-89). | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R68); it stands until the owner overrules it: Heroes and party accepts "add creature bearer" and "remove bearer" in every state of the party, so creatures may be made before the party is built |
| **"Try again" builds the party anew** (Edge Cases, "If no hero is Standing"). | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R69); it stands until the owner overrules it: "Try again" restores nothing; the party is built anew as at launch, then the room is loaded and its creatures are made again, at home |
| **Landing on a creature** (rule 25; Edge Cases, "If the party comes down on a creature"; AC-88). | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R71); it stands until the owner overrules it: a body that comes down on a creature slides back toward where it last stood on ground (Party movement and camera, rule 14); the creature does not move to make room and takes nothing from it |
| **Two names used twice** (formula 7). | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R75); it stands until the owner overrules it: in formula 7 the speed of a pushed creature's slide is `push_slide`; `slide_speed` stays Party movement and camera's knob |
| **Amendment 2026-12-14 (ADR-0020)**: layered places (rules 3, 6, 7, 11 and 40; formula 1). | Game designer | Before the epics of ADR-0020 | Amended 2026-12-14 to match ADR-0020, Accepted 2026-12-14, as its Status and the game-designer's reading in it ask; it stands until the owner overrules it. Rules 3 and 40 name the three tiers: each Active creature thinks; Still and Dormant creatures are quiet and keep their record, and only a quiet creature leaves Active. Rule 6 adds across a floor (`floor_gap` 2.5 m, a new knob). Rule 7 and formula 1: footsteps never cross a floor, and a loud event crosses only by route within `hear_range` of path, at noise 1 and without `hear_blocked`. Rule 11: a cry crosses a floor only by route within `cry_range` of path. Rule 10 is kept; rule 23 is unchanged. AC-06 amended; AC-90 to AC-96 added |
