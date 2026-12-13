# Creature Roster and Threat Reading

> **Status**: Approved
> **Author**: the owner and the studio's agents (authoring agent, 2026-12-12)
> **Last Updated**: 2026-12-12
> **Last Verified**: 2026-12-12
> **Implements Pillar**: Pillar 2, Danger Is the Only Gate; secondarily Pillar 4, Free Feet, Four Committed Hands
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) 2026-12-12. The check was run by the authoring agent against the pillars, as the design skill requires, and the concerns were accepted by the same agent on the owner's standing instruction to decide without asking; no separate reviewer has read this document and the owner has not seen it. Nothing was found that contradicts a pillar. Four concerns stand, and each is in Open Questions or named there: (1) Core Rules, rule 18, with UI Requirements: the reading of "too strong" is finished by a word in the interface. The owner's verdict on the interface of 2026-12-12 was that it is "not beaitiful and diagetic"; if the word is overruled, rules 10, 11 and 20 carry Pillar 2 with the body alone. (2) Rule 17: standing answers one question, the heaviest blow against these four heroes. A pack of slight creatures and a long fight with a light hitter both read lighter than they are, so Pillar 2's "must read as too strong before it is fought" is kept for a single creature and not for a crowd. (3) Rule 25, with the second yardstick: the first too-strong creature can be killed from beyond its reach by more than three hundred arrows, and by nerve only across 47 flawless openings. Pillar 2 names "the party's strength and the player's nerve"; until 24 Attrition and supplies puts a price on arrows and time, patience is the cheaper road. (4) Rules 11, 12 and 21: what is too strong is slow, tells its blows longest and is always seen first. That makes the gate fair and may make it tame. The concept's own tension, "Pillar 2 lets the player wander into death", is left to creatures of rank 3 and below and to packs.

## Summary

Creature roster and threat reading says what each kind of creature is: its
body, health, stats, and the weight of every blow. It puts every kind on one
ladder of five ranks, and by checks on data makes size, harm, health, speed
and tells all follow rank, so that a creature's body tells its danger. When
the player looks at a creature it gives a name and one honest word, from
"slight" to "not today", worked from what its heaviest blow would do to the
party as it is now. It shows no bar and no number.

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `7 Heroes and party, 9 Hits, damage and defence, 10 Conditions, 12 Creature behaviour`

## Overview

Creature roster and threat reading says what each kind of creature is, and
makes sure the player can tell how dangerous it is before the first blow. It
holds the data of every kind: its body, its health, its stats, the weight of
each of its blows, what those blows carry and what it is immune to. It keeps
each creature's health, says when it is hurt and when it dies. And it owns
the rule Pillar 2 turns on: a monster too strong for now "must read as too
strong before it is fought".

It is the other half of Creature behaviour (12). That document says how a
blow is told, aimed and recovered from, and leaves "the weight" of each blow
to this one. Together they are a creature.

What it owns:

- **The kind**: one row of data for each kind of creature (rule 1).
- **A creature's health**, its "take harm", its three hurt states and its
  death (Hits, damage and defence, rule 2).
- **The ladder**: five ranks, and the rule that a creature's mass, the
  weight of its blows, its health and the conditions it lays all follow its
  rank.
- **Standing**: how one kind stands to the party as it is now, in one of
  four words, worked from what its heaviest blow would do to these four
  heroes.
- **The read**: what the player is told when they look at a creature, and
  what they are never told.
- **What a creature's body must say** before anything is told in words.
- **The first kinds**: the three creatures of the combat room made whole,
  and a fourth that is too strong for the first party, so that the reading
  can be tested.

What it does not own:

- **How a creature senses, moves and strikes** (12 Creature behaviour). This
  document fills the profile and act rows that one defines.
- **Whether a blow lands and what it costs** (9 Hits, damage and defence),
  and **what a condition is** (10 Conditions).
- **How a creature looks and sounds** (31 Combat presentation and feedback,
  on the art bible's rules), and **where the read is drawn** (30 HUD).
- **Where creatures are placed and whether they come back** (47 Creature
  population), and **how danger rises across the kingdom** (20 Danger
  gradient and encounter placement).
- **What a creature carries and leaves** (23 Placed rewards and loot).
- **Villains** (17 Villain encounters). A villain is off the ladder.
- **Names and descriptions as the player reads them**: every name here is a
  working name for the writer.

**How the owner's rulings bear on it.** "The fixed view port is not modern
... No full opaque bands" and "i dont like the UI. its not beaitiful and
diagetic": nothing here asks for a bar, a ring, a number or a marker on a
creature or over it. The reading is the creature's own body first, and one
short line of words in the interface second. "Dumb System.", of rows and
facing: no blow here picks a hero by where the hero stands.

**Decided here with no question to the owner**, on the standing instruction
to decide and write it down. Each is open to being overruled, and each is in
Open Questions.

- A creature's health is never shown as a bar or a number. It is shown as
  one of three states of the body, and as one word.
- Looking at a creature for a moment gives its name and one word for how it
  stands to the party: slight, a fair fight, dangerous, or not today.
- That word is honest. It is worked from the creature's heaviest blow and
  these four heroes' health and armour, and it changes as the party grows.
- There are no small deadly creatures. Size follows danger for every
  ordinary kind.
- What is too strong is never fast, and never the one to surprise the party.
- The heavier a blow, the longer its tell.
- No single blow can put a whole fresh party down.
- Killing earns nothing by itself.
- A fourth creature, too strong for the first party, is added to the combat
  room. The concept now asks for three enemy types plus one too strong to
  face, the `loomer` (its MVP step 1).

## Player Fantasy

The feeling is **I looked, I knew, and I chose**.

The moment: a road the party has not walked comes down to a ford. Something
stands in the ford. It is taller than the gate-arch beside it and wider than
the road, with a small head set low between its shoulders. The player stops
well back and looks at it. One line of words comes up: its name, and *not
today*. Nothing has roared. Nothing has been rolled. The party takes the long
road round by the mill.

Hours later the party is not the same party. The Warden wears the hauberk
from the drowned chapel and all four are harder to kill. The player comes
down to the ford again, looks, and the word is *dangerous*. They loosen
their shoulders and walk down.

That is Pillar 2, whole: "Every road is open from the first minute ... Only
the party's strength and the player's nerve decide where they go." And its
design test: "that monster must read as too strong before it is fought."
The door was never locked. The player read the lock in the creature.

The second moment is small. Three low quick things come out of the bracken.
Each has a jaw too big for its body, and the jaw is swollen and yellow. The
player has not been bitten yet and already knows two things: these are
slight, and the bite carries something. When the Scrivener is poisoned a
moment later, it is the player's mistake and not the game's secret.

The third is the end of a fight. The big slow one is bent now, dragging one
arm, its breath loud. Nobody showed a bar. The player knows it is nearly
done and spends Corm's great blow on it instead of saving it.

This is Pillar 2 seen from the creature's side. A gate made of danger is
fair only if the danger can be seen. So danger here is always the same
three things, and each can be seen before the first blow: how big it is,
what it is about to hit with, and one honest word.

What this asks of the design:

- Size means danger, always. A rule the player may trust once is a rule
  they may trust everywhere.
- The word is worked from the same sums the blows will use. It cannot say
  *slight* of something that kills.
- What is too strong is seen before it sees, is slower than the party, and
  tells its blows longest.
- The first blow of anything leaves a party that can still run.
- How hurt a creature is can be read from its body at fighting distance.
- No number about a creature is ever shown. The player's own judgement is
  the instrument.

## Detailed Design

### Core Rules

Words used below, each with one meaning:

| Word | Meaning |
|------|---------|
| Kind | One sort of creature: one row of data (rule 1) |
| Creature | One living thing of a kind, placed in the world (rule 2) |
| Rank | A kind's place on the one ladder of danger, 1 to 5 (rule 9) |
| Mass | The volume of a kind's body, worked from its radius and height (formula 1) |
| Heaviest blow | The act of a kind whose harm can be highest, at its highest (formula 2) |
| Standing | How a kind stands to the party as it is now: one of four words (rule 17) |
| The read | What the player is told on looking at a creature (rule 18) |
| Hurt state | Hale, hurt or failing: how much of its health a creature has left (rule 6) |

#### Kinds and creatures

**1. A kind is one row of data.** Everything this system knows about a sort
of creature is in its row. Nothing about a kind is written in code.

| Field | Meaning | Limits |
|-------|---------|--------|
| `id` | The kind's name in data | Unique. Never `standing`, `hurt` or `act`, which this system's own text keys use |
| Name | The text key `creature.<id>.name` (Interface foundation, rule 32) | Must have words |
| `family` | Which family of the art bible it belongs to: `wild` (grown) or `holder` (built) | From the list in data |
| `rank` | Rule 9 | 1 to 5 |
| Body | Radius and height of its cylinder (Creature behaviour, rule 1) | 0.1 to 3 m; 0.3 to 8 m |
| `health` | The base of its health limit (rule 3) | 1 to `creature_health_max` (20,000) |
| Stat bases | `might`, `keenness`, `slip`, `armour`, `footing`, a ward for each kind of harm, `hold_body`, `hold_mind` | Each stat's own limits; 0 unless stated |
| Fortune edge | Hits, damage and defence, rule 2 | -3 to 22; 0 unless stated |
| Immune to | Kinds of harm that do it nothing (Hits, damage and defence, rule 18), and kinds and families of condition that cannot be laid on it (Conditions, rule 7) | Names in data |
| `never_open` | Creature behaviour, rule 33 | No unless stated |
| `bars` | It bars the way (Party movement and camera, rule 14; Creature behaviour, rule 25) | No unless stated |
| `alone` | It stands outside the turn book (Creature behaviour, rule 29). For 17 Villain encounters to set | No unless stated |
| `villain` | It is a villain: off the ladder (rule 16). For 17 Villain encounters to set. This field, and not `alone`, is the mark | No unless stated |
| `stuff` | What a blow knocks off it: one word from 31 Combat presentation and feedback's list (its rule 24). Added 2026-12-12 at 31's asking; no blood is drawn | From 31's list. A kind without one is refused when the data is read |
| Profile | Its behaviour profile, in Creature behaviour's shape (its rule 41) | One |
| The weight of each act | For every act of the profile: harm low and high, kind of harm, whether it uses `might`, lean, most receivers, falls on `one` or `all`, jolt, push, the reason, and the condition it carries with its rank (Hits, damage and defence, rule 5). The act's label is the text key `creature.act.<act id>` | That document's |

What happens to a bad row, when the data is read:

- A number outside its limits is held to the nearest limit and reported, as
  Creature behaviour does for a profile (its rule 41).
- A kind with no `id`, an `id` already used, a `rank` that is not 1 to 5, an
  unknown `family`, no profile or no `stuff` is refused and reported, and no
  creature of it can be placed.
- An act with no weight, or with a weight outside Hits, damage and defence's
  limits, is refused as Creature behaviour's rule 27 says: the kind does
  without that act.
- Rules 10 to 14 add checks that report and change nothing.

**2. A creature is one of a kind.** A creature has its kind, its placement
(47 Creature population) and one thing this system keeps: its **health**, a
whole number from 0 to its health limit. A creature starts at its limit.

- Its body, mind and hand are Creature behaviour's. Its conditions are
  Conditions'. Its place in the world is 47's.
- A place holds at most 24 creatures, all of which may be awake at once: a
  proposed figure until the benchmark is run on the reference machine
  (ADR-0013 Decisions 3 and 8). A place with more is refused when it is baked
  (ADR-0001).
- Creatures are kept in the order of their placement numbers. Conditions
  steps them in that order (its rule 24), and so does everything here.
- Every creature's side is `hostile` in this pass: its blows harm the party,
  and the party's blows harm it. Creatures do not harm each other.

**3. A creature's stats.** A creature bears these stats in Heroes and
party's catalogue, each worked by that document's combining rule (its rules
13 to 16) from the base in the kind's row:

| Stat | Added by | Base |
|------|----------|------|
| `might`, `keenness`, `slip`, `armour`, `footing`, `ward_bodily` | Hits, damage and defence | The kind's row |
| `ward_venom`, `hold_body`, `hold_mind` | Conditions | The kind's row |
| `move_speed` | Creature behaviour | The profile |
| `max_health` | This system, at start-up, for creatures: tier 2, whole, lowest 1, highest `creature_health_max` | The kind's `health` |

Heroes and party holds each creature as a creature bearer (its rules 12 and
12a; ruling R46). Creature behaviour makes the two calls: "add creature
bearer", with the stat bases this table gives for the creature's kind, when
a creature is made, and "remove bearer", which drops it with every modifier
on it, when its body is removed. Heroes and party announces only "stat
changed" for a creature bearer; a creature's health stays here (rule 2).

A creature has no attributes. Any system changes a creature's stat by a
modifier and in no other way. If `max_health` falls below a creature's
health, its health falls to it. If it rises, the health stays where it was.

**4. Taking harm.** "Take harm" (Hits, damage and defence, rule 2) on a
creature takes a whole amount and a reason. It lowers the creature's health
by that amount, or to 0 if it had less, and answers with what was really
taken and whether the creature went down.

- A creature **can be harmed** while it is alive, and not after.
- Nothing else lowers a creature's health but a fall of its limit (rule
  3), and in this pass nothing raises it (Creature behaviour, rule 18:
  "Nothing mends").
- Every change is announced (rule 23).

**5. No number is the player's.** A creature's health, its limit, its
stats and the harm of its blows are never shown to the player as numbers or
as a bar, in the world or in the interface. What the player is given is the
creature's body, its hurt state (rule 6) and the read (rule 18). The amount
of each blow the party lands is Hits, damage and defence's to show or not,
in its own account (its rule 25).

**6. Three hurt states.** A creature is in exactly one, by how much of its
health limit it has left:

| State | Health left | What it is for |
|-------|-------------|----------------|
| Hale | More than `creature_hurt_pct` (60%) | Nothing to see |
| Hurt | `creature_hurt_pct` or less, and more than `creature_failing_pct` (25%) | The player's blows are counting |
| Failing | `creature_failing_pct` or less | It is nearly done |

A change of state is announced in the frame it happens, and the creature's
body shows it from then on (Visual/Audio Requirements). A hurt state changes
nothing a creature does in this pass: a failing creature fights as a hale
one. Whether some kinds turn and run is for the second pass of Creature
behaviour.

**7. Dying.** A creature whose health reaches 0 dies in that frame.

- "Creature died" is announced, with the kind, the creature and the reason
  that was passed to "take harm". Creature behaviour then makes its mind
  Dead (its rule 20) and Conditions drops what it carried.
- The body lies where it fell until the place is unloaded. It is not solid
  and cannot be harmed.
- **Killing earns nothing by itself.** No experience, no growth and no coin
  is given for a death. Pillar 3: "fighting may sustain the party but never
  beats exploring as the way to grow." What a creature carried, if
  anything, is 23 Placed rewards and loot's to say.
- Whether a dead creature is there again later is 47's and 26's.

**8. Immunities.** A kind may be immune to kinds of harm and to kinds and
families of condition. Both are told to the player at the moment they
matter, by the systems that own them: a blow that takes nothing (Hits,
damage and defence, rule 18) and a condition "shrugged off" (Conditions,
rule 7). This system adds one rule: **a kind of rank 5 is immune to the
`mind` family and to Blinded**, which between them are every condition in
Conditions' roster that carries a mark (its rule 14). What bars the road
cannot be put to sleep, dazed, frightened, blinded or hushed out of the way.

#### The ladder

**9. Five ranks.** Every kind has one rank. Rank is the only measure of
danger in the data, and everything in rules 10 to 14 follows from it.

| Rank | Working word | What it is |
|------|--------------|------------|
| 1 | Lesser | Dangerous only in numbers, or by what its bite carries |
| 2 | Common | An ordinary foe. A pack is a fight |
| 3 | Hard | One is a fight. Its blows must be answered |
| 4 | Grim | A fight the party chooses, with its feet ready |
| 5 | Barring | It holds a road. A new party goes round |

**10. Mass follows rank.** A kind's mass (formula 1) must lie in its rank's
band, and the bands do not overlap. So no weaker kind out-masses a stronger
one, which is the art bible's rule ("Mass rises with danger"), kept by a
check on data.

**11. Harm, health and speed follow rank.**

| Rank | Mass | Heaviest blow, at its highest | Health | Speed, at most |
|------|------|-------------------------------|--------|----------------|
| 1 | Up to 0.35 m³ | 4 to 10 | 20 to 60 | 12 m/s |
| 2 | 0.35 to 1.2 m³ | 10 to 18 | 50 to 120 | 12 m/s |
| 3 | 1.2 to 4 m³ | 18 to 34 | 120 to 260 | 12 m/s |
| 4 | 4 to 12 m³ | 34 to 48 | 250 to 600 | `grim_speed_max` (4.5 m/s) |
| 5 | Over 12 m³ | 48 to 80 | 600 to 2,000 | `barring_speed_max` (3.5 m/s) |

- The bands are data: `mass_bands`, `blow_bands` and `health_bands`. The
  bands of mass and of the heaviest blow meet edge to edge, and a figure
  exactly on an edge belongs to the higher rank; the top edge, 80, belongs to
  rank 5, which has no higher rank. The bands of health overlap
  on purpose, and both ends of each belong to it.
- The harm figures are measured against the first party (Heroes and party,
  rule 22), whose health runs from 36 to 108. They are where Hits, damage
  and defence's yardstick put "light", "heavy" and "too strong for now".
- **What is too strong is never fast.** The party walks at 5.0 m/s and
  backs away at 3.75 (Party movement and camera, rules 4 and 5), with no
  bow being drawn: a draw takes a quarter off both until its release (Hero
  actions, rule 19; ruling R92), and this rule is set against a party that
  is not drawing. A rank 4
  kind is slower than a party that turns and runs, and a rank 5 kind is
  slower than one that only backs away. Creature behaviour asked this of
  this document: getting away from something both fast and too strong would
  have rested on luck.

**12. The heavier the blow, the longer the tell.** An act's `tell`
(Creature behaviour, rule 27) may not be shorter than its harm allows:

| The act's highest harm | Shortest tell |
|------------------------|---------------|
| Under 18 | `tell_min` (0.4 s), Creature behaviour's own floor |
| 18 to under 34 | `tell_heavy` (1.0 s) |
| 34 to under 48 | `tell_grim` (1.2 s) |
| 48 and over | `tell_barring` (1.5 s) |

Pillar 4's design test picks the attack "that can be punished". A blow that
takes half a hero is one the player was given time to leave.

**13. No one blow ends a fresh party.** An act that falls on `all` (Hits,
damage and defence, rule 14) may have a highest harm of no more than
`all_blow_share` (50%) of the kind's heaviest blow.

With rule 11 that makes the heaviest blow in the game that falls on `all`
one of 40. Against the first party at full health it can put Tobin Down,
who has 36, and nobody else, even when it is telling. A blow that falls on
`one` puts at most one hero Down. So whatever the first blow of a fight is,
at least three heroes are standing after it, with their feet free.

**14. What a blow carries follows rank.**

- A kind of rank 1 or 2 may lay conditions at rank 1 only, which Conditions
  calls mild. Rank 3 or 4, up to rank 2, strong. Rank 5, up to rank 3, dire.
  The five figures are `cond_rank_caps`.
- An act that carries a condition with the mark `no_acts` must fall on
  `one`, have a `tell` of at least `bar_tell_min` (1.2 s) and a `rest` of at
  least `bar_act_rest` (8 s).
- In one pack (47), at most `bar_carriers_per_pack` (1) creature may be of a
  kind with such an act. This is a check on placement, not on a kind.
- A kind of rank 4 or 5 may not lay a condition that changes the party's
  walking speed. What is too strong does not slow the party it is slower
  than.

These answer two questions Conditions left here. "How many creatures of a
pack may carry a blow that bars acts?" One. "Does every blow that bars acts
have a tell?" Yes, of 1.2 s or more. And a dire condition comes only from
something that already reads as too strong.

**15. Checked when the data is read.** For every kind: its mass, its
heaviest blow, its health and its speed against its rank's band (rules 10
and 11); every act's tell against its harm (rule 12); every act against
rules 13 and 14; a rank 4 or 5 kind's senses against rule 21; and the width
of a kind that `bars` against `bar_road_width` (rule 20). A kind that fails
a check is **reported** by name with the figure and the limit, and still
loads as written, so that a kind can be tuned. A build made to ship has no
report.

**16. Villains are off the ladder.** A kind whose `villain` field is yes
(rule 1; 17 Villain encounters sets it) is not checked by rules 10 to 14
and has no standing (rule 17). The art bible gives a villain "an outline
nobody else has"; what it tells the player, and how, is 17's and 39's.

#### Reading a creature

**17. Standing.** A kind's standing is how it stands to the party as the
party is now. It is worked from one question: how many of this kind's
heaviest blows, landing solidly, would it take to put each hero Down from
full health? The answers are added and divided by the number of heroes
(formula 3).

| Standing | Heaviest blows to put a hero Down, on average | Working word |
|----------|-----------------------------------------------|--------------|
| Slight | More than `fair_blows` (10) | "slight" |
| A fair fight | More than `dangerous_blows` (4), up to 10 | "a fair fight" |
| Dangerous | More than `not_today_blows` (2), up to 4 | "dangerous" |
| Not today | 2 or fewer | "not today" |

- **Too strong for now** means the standing is Not today. Nothing else in
  the game uses those words.
- It uses each hero's final health limit, armour and wards, whatever put
  them there, whether the hero is Standing or Down. It does not use a
  hero's present health. On the creature's side it uses the kind's data
  alone: the kind of a weakened or a failing creature stands as it did. It
  is about the kind and the party, not about this minute.
- It is worked again whenever one of those figures changes, and never
  rolled.
- It says nothing of how long the creature takes to kill, how many there
  are, or what the bite carries. It answers one question, the one Pillar 2
  asks.

**18. The read.** The player reads a creature by looking at it.

- A creature is **looked at** when all of these hold: it is alive; the
  middle of its body, half its height above its feet, is within `read_range`
  (40 m) of the view; a straight line from the view to that point is clear
  of the world; and Party movement and camera's view line (its rule 21)
  passes through its body or within `read_cone` (3°) of that point. Other
  creatures do not block the line.
- If that is true of several, the one whose body the view line passes
  through first is taken; failing that, the nearest in angle, then the
  nearest in distance, then the lowest placement number (formula 7).
- When one creature has been looked at for `read_time` (0.3 s) without a
  break, "Read began" is announced with three things: its **name**, its
  kind's **standing** (the keys `creature.standing.slight`, `.fair`,
  `.dangerous` and `.not_today`), and its **hurt state** if it is not hale
  (`creature.hurt.hurt`, `creature.hurt.failing`). A kind with no standing
  (rule 16) gives its name and its hurt state.
- The read ends `read_linger` (1.5 s) after the creature is last looked at,
  at once if it dies, and at once if another creature has been looked at
  for `read_time`. "Read ended" is announced.
- If the standing or the hurt state changes while the read is up, "Read
  changed" is announced.
- It works on a creature that has not noticed the party, which is the point
  of it. Looking makes no noise and rouses nothing.
- Its times are counted on Game flow's world clock. While that clock stands
  still nothing is counted and the read stays as it was. Whether it is
  still drawn then is 30 HUD's to say.

Where and how the read is drawn is 30 HUD's. Its words come first, in the
interface's own lettering. After them the tag carries the creature's
condition marks, and a "steadied" pin while it is steadied, as HUD rule 30
says (asked for by Combat presentation, its rule 42). Those come from
Conditions, which says what a bearer carries and whether it is steadied;
this system sends nothing for them, and its announcements carry the words
alone.

**19. What the read never says.** No number. Nothing about health beyond
the hurt state. Nothing about armour, wards, immunities, speed, senses or
what the creature is about to do. Nothing that the party would have to have
fought the creature to know. The condition marks after the words (rule 18)
say only what the creature bears now, as a hero's plate does. Keeping what
the party has learned of a kind, in a book the player can open, is for 32
Hero menus and 40 Journal if the owner wants one.

**20. The body says it first.** The read is the second telling. The first
is the creature, and these bind whoever draws a kind:

- Its size on screen is its rank (rule 10). The art bible's shapes for
  ordinary and road-barring creatures apply by rank: rank 5 is "above
  eye-line and wider than the road".
- **The road and the clear way.** Two widths are told apart. The **road**
  is the trodden strip, `bar_road_width` (2.8 m) wide. A kind that `bars`
  must be wider than the road, twice its radius; rule 15 checks it on data.
  The **clear way** is the open width between the walls, banks or drops at
  the creature's body. A creature is solid to the world (Creature
  behaviour, rule 1), so it cannot stand in a way narrower than its body.
  Whoever places one (47 Creature population, and whoever lays out the
  place) may stand it only where the clear way is at least as wide as its
  body and less than its body plus `bar_way_slack` (0.6 m). This knob is
  not Creature behaviour's `bar_gap` (0.1 m, its rule 25, the distance a
  barring creature keeps from the party's body). `bar_way_slack` stays under
  the party's own width, twice `body_radius` (0.8 m; Party movement and
  camera, rule 1), so the creature fits and the party cannot pass on either
  side wherever it stands in the way. So a barring creature is wider than
  the road by a check on data, and fills the clear way by a check on
  placement. The `loomer`, 3.0 m across, bars a clear way of 3.0 m to
  under 3.6 m. Decided 2026-12-12 after the second review (ruling R45).
- **No ledge over a barring creature.** Advice for whoever lays out a
  place: no ledge or bank the party can reach should hang over a barring
  creature. If one does, Party movement and camera's rule 14 sends a body
  that drops onto the creature sliding off toward where it last stood on
  ground, and its fall goes on to the ground there, so the way stays
  barred and the creature softens no fall (decided 2026-12-12 after the
  second cross-document run, ruling R71).
- **The part it strikes with shows what the blow carries.** A kind whose
  blow lays a condition shows that on the attacking part, in shape and not
  in colour alone, so that it is seen before the first bite.
- Each hurt state shows on the body (rule 6; Visual/Audio Requirements).
- A kind that is immune to a kind of harm looks like something that would
  be: the blade would pass through it, or skid off it.

**21. Seen before it sees.** A creature of rank 4 or 5 is never the one to
surprise the party. Two things keep that:

- Its kind's `sight_range` and `hear_range` may each be no more than
  `read_range` less `seen_first_margin` (10 m): 30 m at the first values. So
  it can be read from farther off than it can notice the party.
- Whoever places one must give, on every way the party can come at it, a
  clear sight of it from at least `read_range`. This is a check on placement
  (47 and 20), like Creature behaviour's check on barring creatures.

With rule 11's speeds this makes Pillar 2's promise whole: what is too
strong is seen first, can be read from where the party stands, and can be
walked away from.

**22. The standing moves with the party.** Standing is worked against the
party as it is, so the same creature at the same ford reads "not today" to
a new party and "dangerous" to one that has found better armour and more
health. Nothing about the creature changed. This is how Pillar 3's finds
open Pillar 2's roads, and it is why no creature's figures ever scale to
the party.

#### The rest

**23. What it tells the others.** Each in the frame it happens.

| Announcement | Carries |
|--------------|---------|
| Creature harmed | The creature, the amount really taken, the reason, its health before and after, and its limit |
| Hurt state changed | The creature, the state before and after |
| Creature died | The kind, the creature, the reason |
| Read began, read changed, read ended | The creature, its name key, its standing, its hurt state |
| Standing changed | The kind, the standing before and after. Sent when the party changes, for every kind with a living creature in the place |

For one "take harm" the order is: creature harmed, then hurt state changed
if it did, or creature died if it did. A creature that dies announces no
change of hurt state.

Any system may ask, for any kind: its row, its mass, its heaviest blow, and
its standing against the present party. And for any creature: its kind, its
health and limit, its hurt state, and whether it is alive. And the living
creatures of the place, in order of placement number (rule 2). The health
and the limit are for the game's own use (rule 5).

**24. What is saved.** In this pass nothing. A place that is loaded has
every creature alive and at its health limit (Creature behaviour, rule 40).
What a save holds of a creature is 26's and 47's.

**25. The first four kinds.** The first three are the combat room's, made
whole: Creature behaviour's rule 42 gave their profiles and the shapes of
their acts, and this rule gives the rest. The fourth is new, and is there
so that rules 17 to 21 can be tested in the same room. Every figure is a
first value and every name a working name.

| | `darter` | `slinger` | `plodder` | `loomer` |
|---|---|---|---|---|
| Working name | Needlejaw | Hedge-slinger | Mossback | Fordbeast |
| Family | `wild` | `holder` | `wild` | `wild` |
| Rank | 1 | 2 | 3 | 5 |
| Body: radius, height | 0.3 m, 0.9 m | 0.35 m, 1.6 m | 0.6 m, 2.0 m | 1.5 m, 3.2 m |
| Mass | 0.25 m³ | 0.62 m³ | 2.26 m³ | 22.6 m³ |
| `health` | 45 | 70 | 160 | 900 |
| `might` | 4 | 3 | 12 | 30 |
| `slip` | 8 | 0 | -8 | 0 |
| `armour` | 0 | 1 | 4 | 30 |
| `footing` | 25 | 35 | 60 | 200 |
| `hold_body`, `hold_mind` | 0, 0 | 0, 0 | 30, 0 | 0, 0 |
| Immune to | Nothing | Nothing | Nothing | The `mind` family and Blinded (rule 8) |
| `bars` | No | No | No | Yes |
| `stuff` (31's rule 24) | `scale` | `rag` | `moss` | `mud` |
| Standing to the first party | Slight | A fair fight | Dangerous | Not today |

Every other stat base is 0, no kind is `never_open`, `alone` or a
`villain`, and no kind is immune to a kind of harm.

The weight of each act. Every blow is `bodily`, rolls quality, has a lean of
0, takes one receiver (the party counts as one) and falls on `one` hero
unless the table says otherwise. Its reason is "blow", or "shot" for the
stone. "Harm" is with `might` already added. The `slinger`'s stone is drawn
0.2 m across, so at the starting `shadow_min`, 0.15 m, it throws a shadow
(Combat presentation, rule 7; ruling R80); its hit radius stays
0.15 m (Creature behaviour, the `sling_shot` row).

| Kind | Act | Rolled | Uses `might` | Harm | Jolt | Push | Carries |
|------|-----|--------|--------------|------|------|------|---------|
| `darter` | `dart_bite` | 2 to 5 | Yes | 6 to 9 | 10 | 0 | Poisoned, rank 1 |
| `slinger` | `sling_club` | 4 to 7 | Yes | 7 to 10 | 20 | 2 | Nothing |
| `slinger` | `sling_shot` | 6 to 10 | Yes | 9 to 13 | 15 | 0 | Hobbled, rank 1 |
| `plodder` | `plod_charge` | 12 to 20 | Yes | 24 to 32 | 80 | 6 | Dazed, rank 1 |
| `plodder` | `plod_smash` | 8 to 16 | Yes | 20 to 28 | 40 | 3 | Nothing |
| `loomer` | `loom_sweep` | 18 to 34 | Yes | 48 to 64 | 100 | 6 | Nothing |
| `loomer` | `loom_stamp` | 20 to 28 | No | 20 to 28 | 60 | 8 | Nothing. Falls on `all` |

The `loomer`'s profile and acts, in Creature behaviour's shapes (its rules
27 and 41):

| Profile field | `loomer` |
|---------------|----------|
| `move_speed`, `turn_speed` | 2.0 m/s, 60° a second |
| `sight_range`, `sight_half_angle` | 30 m, 90° |
| `hear_range`, `cry_range` | 15 m, 0 |
| `keep_min`, `keep_max` | 0, 3.0 m |
| `leash_range` | 0: it bars, and does not chase |
| `push_share`, `reel_time` | 0, 1.0 s |

| Act | Band | Tell: length, feet, turn, lock | Shape | Recovery, open, whiff | Rest |
|-----|------|--------------------------------|-------|-----------------------|------|
| `loom_sweep` | 0 to 4.0 m | 1.6 s, planted, 40°/s, 0.5 s | Reach: 4.5 m, 70° | 2.6 s, 1.2 s, 1.5 | 0 |
| `loom_stamp` | 4.0 to 7.0 m | 2.0 s, planted, 0°/s, 0.5 s | Burst: centred on its feet, radius 10 m | 3.0 s, 1.5 s, 1.5 | 6 s |

- **The three combat-room kinds lay the three conditions that room needs**
  (Conditions, rule 26): the bite poisons, the stone hobbles, the charge
  dazes. Each is a different price: health over time, the feet, one hand.
- **Each has its own answer in the party.** A solid `cut` staggers a
  `darter`. `hew` staggers a `plodder`. `sweep`, `hew` and `kindle` stagger a
  `slinger`, and a `cut` does only when it is telling. Nothing the first
  party has staggers a `loomer`.
- **The `loomer` cannot be fought by the first party, and can be left.** Its
  sweep takes 44 to 60 from Aldith, who has 108. Nothing it does can begin
  with the party more than 8.9 m from where it stands (Creature behaviour,
  formula 5), and it does not follow.
- **Its stamp is the lesson in leaving.** It begins only when the party
  stands off from it, takes 2.0 s to fall, and reaches 10 m. A party that
  backs away within the first 0.7 s of the tell is clear of it from anywhere
  in the band (Formulas, the fourth yardstick).
- **Its armour is what makes patience dear.** The first party's arrows take
  2 or 3 from it and it has 900 health. Creature behaviour allowed a
  creature to be shot from beyond its reach; here that costs more than three
  hundred arrows.

**Lenses.** What each role added before the rules were written:

- `game-designer`: the player asks three things of a creature before a
  fight: can I take it, what will it do to me, and can I leave. Rules 17,
  20 and 11 answer one each. The read was kept to a name and one word so
  that looking stays a habit and never becomes a screen to study.
- `systems-designer`: asked that standing be worked from the blows
  themselves, so that it cannot drift from them as figures are tuned
  (formula 3), and that every band be a check on data and not a habit of
  the people who make creatures (rule 15).
- `art-director`: the art bible already forbids bars and markers on figures
  and asks that mass rise with danger. This document makes the second a
  rule with numbers, and answers the question that section left for game
  design: a creature's health is shown by its body and by one word, never
  by a bar. The same lens asked that what a bite carries be shown by shape,
  since colour alone fails the art bible's own test.
- `ai-programmer`: asked for nothing here but that the weight of a blow
  stay out of the behaviour data, so that tuning harm never moves a tell.
  Rule 12 is the one place the two meet, and it only sets a floor.

### States and Transitions

**1. A creature.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Alive | The place is loaded with the creature in it | Its health reaches 0 (to Dead) | Can be harmed. Has a hurt state. Can be read |
| Dead | Its health reached 0 | None in this pass. Whether it is there again is 47's and 26's | Cannot be harmed or read. The body lies, not solid, until the place is unloaded |

**2. A living creature's hurt state.** Worked again at every change of its
health or of its `max_health` (formula 4).

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Hale | Health is more than `creature_hurt_pct` of the limit | Health falls to that share or less | The kind's ordinary look. The read says nothing of hurt |
| Hurt | Health is `creature_hurt_pct` of the limit or less, and more than `creature_failing_pct` | Health falls to `creature_failing_pct` or less (to Failing); or the limit falls so that the share is above `creature_hurt_pct` again (to Hale) | The hurt offset of its body. The read adds the word for hurt. Fights as before |
| Failing | Health is `creature_failing_pct` of the limit or less | Death; or the limit falls so that the share rises (to Hurt or Hale) | The failing offset of its body, and its breath is heard. The read adds the word for failing. Fights as before |

Health only falls in this pass, so a creature ordinarily goes one way
through the table. The way back exists only because a condition may lower
its limit while its health stays (rule 3).

**3. The read.** There is one, for the whole game.

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| None | The place is loaded; a read has ended | A creature is looked at (to Settling) | Nothing is shown |
| Settling | One creature is looked at and no read is up for it | It has been looked at for `read_time` without a break (to Up); it stops being looked at (to None, or back to Up or Lingering for the creature whose read is still up) | Counts. Shows nothing new |
| Up | A creature has been looked at for `read_time` | It is no longer looked at (to Lingering); it dies (to None); another creature has been looked at for `read_time` (to Up, for that one) | "Read began" was announced. Changes of standing or hurt state are announced as "read changed" |
| Lingering | The creature whose read is up is no longer looked at | `read_linger` has passed, or it dies (to None); it is looked at again (to Up, with no new announcement); another creature has been looked at for `read_time` (to Up, for that one) | The read stays as it was. Changes are still announced |

Settling is counted beside a read that is already up: while the player's
eye moves from one creature to the next, the first one's read stays until
the second has earned its own.

**4. A kind's standing.** Worked when a party exists and again whenever a
hero's health limit, armour or ward changes (formula 3).

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Slight | `hero_blows` is more than `fair_blows` | The party changes so that it is not | The read says "slight" |
| A fair fight | `hero_blows` is more than `dangerous_blows`, up to `fair_blows` | As above | The read says "a fair fight" |
| Dangerous | `hero_blows` is more than `not_today_blows`, up to `dangerous_blows` | As above | The read says "dangerous" |
| Not today | `hero_blows` is `not_today_blows` or fewer | As above | The read says "not today". The kind is too strong for now |

A villain's kind has no standing (rule 16). A kind may move to any state
from any other in one step, and "standing changed" is announced once.

### Interactions with Other Systems

This system depends on four others, reads three more, and is used by many.
"Rule" is the rule above that the join rests on. Systems marked * were not
listed against this one in the systems index when this document was
written; the index lists all of them now but 29 (a shared rule, not a
dependency), 32 and 40 (see Dependencies).

| System | Sends in | Takes out | Rule |
|--------|----------|-----------|------|
| 2 Party movement and camera * | The view line and the point it starts from; the party's walking and backing speeds, as figures to design against | Nothing | 11, 18 |
| 6 Game flow * | The world clock | Nothing | 18 |
| 7 Heroes and party | The stat catalogue and its combining rule; each hero's final `max_health`, armour and wards; "a stat changed" | The creature stat `max_health`; every creature's stat bases | 3, 17, 22 |
| 9 Hits, damage and defence | "Take harm" calls, with an amount and a reason; its harm arithmetic (formula 5), which standing uses; its list of kinds of harm | The answer to "take harm"; "can be harmed"; each kind's immunities to harm and its Fortune edge | 2, 4, 8, 17 |
| 10 Conditions | Its roster: each condition's family, marks and what it changes. It, not this system, tells 30 what a creature carries and whether it is steadied, for the marks on the read tag | Each kind's immunities to conditions; the order in which creatures are stepped; `hold_body` and `hold_mind` bases | 2, 3, 8, 14, 18 |
| 12 Creature behaviour | The shape of a behaviour profile and of an act row; its `safe_dist` | Every kind's profile and act rows, filled; the weight of each strike; body size; `never_open`, `bars`; "creature died" | 1, 7, 12, 25 |
| 17 Villain encounters | Which kinds are villains (the `villain` field) and which stand `alone` (the `alone` field): two fields of rule 1 | The ladder, to stand outside | 1, 16 |
| 20 Danger gradient and encounter placement | Nothing | Rank and standing, as the measures it places by; the check of rule 21 | 9, 17, 21 |
| 23 Placed rewards and loot | Nothing | "Creature died", with the kind and the creature | 7 |
| 26 World state and object identity, 27 Save and load | Nothing in this pass | Nothing in this pass | 24 |
| 29 Interface foundation * | The rule for text keys, and the group `creature.` | The keys for names, standing words, hurt words and act labels | 1, 18 |
| 30 HUD * | Nothing | "Read began", "read changed", "read ended", to draw. The condition marks and the "steadied" pin on the tag it takes from 10 (its rule 30) | 18, 19 |
| 31 Combat presentation and feedback | Two asks, taken up 2026-12-12: a `stuff` word on each kind (rule 1) and a limp, one more held offset, for each kind that walks (Visual/Audio Requirements) | "Creature harmed", "hurt state changed", "creature died"; rank and standing; what a kind's body must say | 1, 6, 7, 20, 23 |
| 32 Hero menus, 40 Journal * | Nothing | What can be asked about a kind, if a book of creatures is wanted | 19, 23 |
| 41 Onboarding | Nothing | The read, as the thing to teach on the first road | 18 |
| 47 Creature population | Each creature's kind, placement number and pack | The kinds; the checks of rules 14, 20 (the clear way against the body and `bar_way_slack`) and 21 on a placement; "creature died" | 2, 14, 20, 21 |
| The writer | Names and words for every key | Working names and what each word must mean | 1, 17, 25 |
| Whoever models and animates a kind | Nothing | Rule 20, and the hurt states of rule 6 | 6, 20 |

## Formulas

Seven formulas and four yardsticks. Lengths are in metres, times in seconds,
angles in degrees. `round_half_up` and `clamp` are as in Hits, damage and
defence. `ceil` rounds up to the next whole number.

### 1. Mass

The mass formula is defined as:

`mass = π × radius² × height`

`rank_by_mass = 1 if mass < mass_bands[1]; 2 if mass < mass_bands[2]; 3 if mass < mass_bands[3]; 4 if mass < mass_bands[4]; else 5`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| radius | float | 0.1–3 m | data file | The kind's body radius |
| height | float | 0.3–8 m | data file | The kind's body height |
| mass_bands | float × 4 | rising | data file | 0.35, 1.2, 4 and 12 m³ |

**Output Range:** 0.0094 to 226.2 m³; rank 1 to 5. Rule 10's check is
`rank_by_mass = rank`.
**Example:** a `plodder`: π × 0.6² × 2.0 = **2.26 m³**, rank 3. A `darter`:
0.25, rank 1. A `slinger`: 0.62, rank 2. A `loomer`: 22.62, rank 5. For
scale, a grown person 0.3 m in radius and 1.8 m tall is 0.51 m³: rank 2.

Boundaries worked: a mass of exactly 0.35 is rank 2, since an edge belongs to
the higher rank. This is the volume of the body the game collides with, not
a weight. It is used for one thing: putting kinds in order of size.

### 2. A kind's heaviest blow

The heavy_raw formula is defined as:

`act_high = max(1, harm_high + kind_might × uses_might)`

`heavy_raw = the largest act_high among the kind's acts`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| harm_high | int | 0–999 | data file | The top of the act's harm before anything is added |
| kind_might | int | -20–200 | data file | The base of the kind's `might`. Modifiers are not counted. Not Hits, damage and defence's `might_base`, which is a different thing: a hero's might from Brawn (renamed 2026-12-12 after the second cross-document run, ruling R75) |
| uses_might | int | 0 or 1 | data file | Whether the act adds `might` |

**Output Range:** 1 to 1,199 as arithmetic. Rule 11 holds a kind on the
ladder between 4 and 80. The **heavy act** is the first act, in the
profile's order, whose act_high equals heavy_raw.
**Example:** a `plodder`: the charge is 20 + 12 = 32 and the smash 16 + 12 =
28, so heavy_raw = **32** and the heavy act is `plod_charge`. A `loomer`: the
sweep is 34 + 30 = 64 and the stamp, which does not use might, 28: **64**.

Boundaries worked: a kind none of whose acts has a weight has no heaviest
blow. Its standing is Slight and rule 11's check reports it.

### 3. Standing

The standing formula is defined as:

`through = heavy_raw if armour does not apply, else max(heavy_raw × armour_leak, heavy_raw − armour)`

`blow_on = clamp(round_half_up(through × (1 − ward / 100)), 1, harm_cap)`

`blows_to_down = ceil(max_health / blow_on)`

`party_blows = the sum of blows_to_down over the four heroes`

`hero_blows = party_blows / 4`

`standing = Not today if hero_blows ≤ not_today_blows; else Dangerous if hero_blows ≤ dangerous_blows; else A fair fight if hero_blows ≤ fair_blows; else Slight`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| heavy_raw | int | 1–1,199 | calculated | Formula 2 |
| armour | int | 0–200 | game state | The hero's final `armour`. It applies when the heavy act's kind of harm is one armour meets and the act does not ignore armour |
| armour_leak | float | 0.1–0.5 | data file | Hits, damage and defence's knob, 0.25 |
| ward | int | -100–90 | game state | The hero's final ward for the heavy act's kind of harm; 0 if the act ignores wards |
| harm_cap | int | 999 | constant | Hits, damage and defence's |
| max_health | int | 1–999 | game state | The hero's final health limit, whether Standing or Down |
| not_today_blows, dangerous_blows, fair_blows | float | rising | data file | 2, 4 and 10 |

**Output Range:** blow_on 1 to 999; blows_to_down 1 to 999; party_blows 4 to
3,996; hero_blows 1 to 999. This is Hits, damage and defence's formula 5 for
a solid blow at the top of its roll, so the word cannot drift from what the
blow will do.
**Example:** a `plodder` against the first party. heavy_raw = 32. Aldith,
armour 4: max(8, 28) = 28, and 108 / 28 rounds up to 4. Corm, armour 3: 29,
and 92 / 29 → 4. Wenna, armour 2: 30, and 63 / 30 → 3. Tobin, no armour: 32,
and 36 / 32 → 2. party_blows = 13, hero_blows = 3.25: **Dangerous**.

Boundaries worked: hero_blows of exactly 2 is Not today, of exactly 4
Dangerous, of exactly 10 A fair fight. In whole numbers the lines are a
party_blows of 8, 16 and 40. A hero with a health limit of 1 counts one
blow. A ward of -100 doubles the blow.

### 4. Hurt state

The hurt_state formula is defined as:

`hurt_state = Failing if health × 100 ≤ max_health × creature_failing_pct; else Hurt if health × 100 ≤ max_health × creature_hurt_pct; else Hale`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| health | int | 1–20,000 | game state | The creature's health. At 0 it is dead and has no hurt state |
| max_health | int | 1–20,000 | game state | The creature's final health limit |
| creature_hurt_pct | int | 40–75 | data file | 60 |
| creature_failing_pct | int | 10–35 | data file | 25 |

**Output Range:** one of three states.
**Example:** a `plodder`, limit 160: Hurt at **96** or less (9,600 ≤ 9,600),
Failing at **40** or less. A `darter`, 45: 27 and 11. A `slinger`, 70: 42 and
17. A `loomer`, 900: 540 and 225.

Boundaries worked: 97 of 160 is Hale. A creature with a limit of 1 is Hale
until it dies. The sum is made in whole numbers, so no rounding can put two
machines in different states.

### 5. The shortest tell a blow may have

The tell_floor formula is defined as:

`tell_floor = tell_barring if act_high ≥ blow_bands[5]; else tell_grim if act_high ≥ blow_bands[4]; else tell_heavy if act_high ≥ blow_bands[3]; else tell_min`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| act_high | int | 1–1,199 | calculated | Formula 2, for this act |
| blow_bands | int × 6 | rising | data file | 4, 10, 18, 34, 48 and 80: the lower edge of each rank's band, and the top of the last |
| tell_min | float | 0.4 s | data file | Creature behaviour's |
| tell_heavy, tell_grim, tell_barring | float | rising | data file | 1.0, 1.2 and 1.5 s |

**Output Range:** 0.4 to 1.5 s at the first values. Rule 12's check is
`tell ≥ tell_floor`.
**Example:** `plod_smash`: act_high 28 is at least 18 and under 34, so the
floor is **1.0 s**. Its tell is 1.2 s. `loom_sweep`: 64 is at least 48, so
1.5 s. Its tell is 1.6 s.

Boundaries worked: an act_high of 18 has a floor of 1.0 s; of 17, 0.4 s. The
floor follows the same edges as the ranks, so moving a band moves the tells
with it.

### 6. A blow that falls on all

The all_ok formula is defined as:

`all_ok = act_high × 100 ≤ heavy_raw × all_blow_share`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| act_high | int | 1–1,199 | calculated | Formula 2, for an act that falls on `all` |
| heavy_raw | int | 1–1,199 | calculated | Formula 2, for the kind |
| all_blow_share | int | 25–75 | data file | 50 |

**Output Range:** yes or no. Rule 13's check.
**Example:** `loom_stamp`: 28 × 100 = 2,800 ≤ 64 × 50 = 3,200: **yes**.

Boundaries worked: a kind whose only blow falls on `all` fails, since that
blow is its own heaviest. Every kind with such a blow therefore also has a
heavier one that falls on one hero. At the top of the ladder, 80 × 50 / 100 =
40 is the heaviest blow on `all` that passes.

### 7. Looked at

The looked_at formula is defined as:

`mid = feet + (0, height / 2, 0)`

`dist = length(mid − view_point)`

`angle = acos(dot(view_dir, (mid − view_point) / dist))`

`looked_at = alive and dist ≤ read_range and line_clear and (through_body or angle ≤ read_cone)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| feet, height | point, float | — | game state | The creature's body, from Creature behaviour |
| view_point, view_dir | point, unit vector | — | game state | Party movement and camera's view line |
| read_range | float | 20–60 m | data file | 40 |
| read_cone | float | 1–6° | data file | 3 |
| line_clear | yes or no | — | calculated | A straight line from view_point to mid meets nothing of the world. Creatures do not block it |
| through_body | yes or no | — | calculated | The view line passes through the creature's cylinder within read_range |

**Output Range:** yes or no. Among several, the creature whose body the view
line passes through first; failing that the smallest angle, then the
smallest dist, then the lowest placement number.
**Example:** a `darter` 20 m off, with the view line passing 0.8 m to one
side of its middle: angle = atan(0.8 / 20) = **2.3°**: looked at. The same
miss at 10 m is 4.6° and the line is outside its 0.3 m body: not looked at.

Boundaries worked: an angle of exactly 3° and a dist of exactly 40 m both
count. With dist 0 the angle is not worked and the creature is looked at.
The cone is 2.1 m to each side at 40 m and 0.26 m at 5 m, so the read asks
for less care far off, where a creature is small on the screen.

### What the first figures give

Four yardsticks for the combat room. Every figure is a first value.

**1. What each blow does to each hero.** Solid, from the bottom to the top
of its roll. A glancing blow is half and a telling one half as much again.
The footings are Aldith 45, Corm 30, Wenna 20, Tobin 15.

| Act | Harm | Aldith (108) | Corm (92) | Wenna (63) | Tobin (36) | Jolt | Staggers, when solid |
|-----|------|--------------|-----------|------------|------------|------|----------------------|
| `dart_bite` | 6–9 | 2–5 | 3–6 | 4–7 | 6–9 | 10 | Nobody |
| `sling_club` | 7–10 | 3–6 | 4–7 | 5–8 | 7–10 | 20 | Wenna, Tobin |
| `sling_shot` | 9–13 | 5–9 | 6–10 | 7–11 | 9–13 | 15 | Tobin |
| `plod_smash` | 20–28 | 16–24 | 17–25 | 18–26 | 20–28 | 40 | Corm, Wenna, Tobin. Aldith only when it is telling |
| `plod_charge` | 24–32 | 20–28 | 21–29 | 22–30 | 24–32 | 80 | All |
| `loom_stamp` | 20–28 | 16–24 | 17–25 | 18–26 | 20–28 | 60 | All |
| `loom_sweep` | 48–64 | 44–60 | 45–61 | 46–62 | 48–64 | 100 | All |

These sit where Hits, damage and defence's own yardstick put them: a light
blow 5 to 8, a heavy one 18 to 26, one that is too strong for now 45 to 60.
A telling sweep takes 72 to 96 from Tobin and 68 to 92 from Aldith: the
first is Down from full health and the second is not.

**2. What each of the first party's acts does to each kind.** Solid, then
the number of such blows that kill it at the middle of the roll, then
whether the blow breaks its tell.

| Act | `darter` (45) | `slinger` (70) | `plodder` (160) | `loomer` (900) |
|-----|---------------|----------------|-----------------|----------------|
| `cut` | 10–14, 4 blows, breaks | 9–13, 7, breaks only when telling | 6–10, 20, no | 3–4, 258, no |
| `hew` | 28–38, 2, breaks | 27–37, 3, breaks | 24–34, 6, breaks | 7–10, 106, no |
| `sweep` | 14–20, 3, breaks | 13–19, 5, breaks | 10–16, 13, breaks only when telling | 4–5, 200, no |
| `loose` | 7–11, 5, no | 6–10, 9, no | 3–7, 32, no | 2–3, 360, no |
| `rap` | 2–4, 15, breaks only when telling | 1–3, 35, no | 1, 160, no | 1, 900, no |
| `kindle` | 18–26, 3, breaks | 18–26, 4, breaks | 18–26, 8, no | 18–26, 41, no |

Corm's `hew` on an open `plodder` takes 38 to 53: four blows, not six. That
is what stepping out of a charge is worth. Against a `loomer` the one thing
that bites is `kindle`, and 41 of them is 328 mana; Tobin has 66. On an open
`loomer` a `hew` takes 12 to 27: 47 blows, one in each opening after a sweep
the party stepped out of, with 1.8 s to close 2.5 m and wind up for 1.1 s.
That is the fight a party with more nerve than strength may try. Each
mistake in it costs half a hero.

**Two predictions the combat room must test.** Both come from these
figures and from Hero actions' whole-act times, and no figure here is
changed for them on paper. Each names the first knob to turn if the room
confirms it.

- **(a) Pressing at once beats waiting against the `plodder`.** Four presses
  in a row (`cut`, `hew`, `loose`, `kindle`) deal about 64 in the first
  1.1 s, and the `hew`'s jolt, 70, beats the `plodder`'s `footing`, 60, so a
  smash in its tell is broken and the Mossback reels open for 1.5 s. Pressed
  at once, it dies in about 5 to 7 s, in which it releases one or two blows
  of about 20 each: the party takes 20 to 40 of its 299 health, and its
  blows did not have to be answered. "Dangerous" then names a six-second
  fight. The first knob: the `plodder`'s `footing` (rule 25's row, 60),
  raised to above 70, so that only a telling `hew` breaks its tell.
- **(b) Backing away and shooting is cheap against every kind slower
  than the party.** Rule 11 makes every rank 4 and 5 kind slower than the
  party, and the `plodder` (3.0 m/s, Creature behaviour's rule 42) is
  slower than a party backing away
  (3.75 m/s). Tobin's whole pool is one Mossback: 8 `kindle`s (64 of his 66
  mana) at about 22 each is 176, more than its 160 health, from up to 16 m
  while backing away. With `loose` the `loomer` falls the same way, to
  about 290 to 360 arrows. The first knob was turned on paper on
  2026-12-12 (ruling R92): the two acts of the bow have a `feet` of 0.75
  (Hero actions, rules 19 and 31), so the party backs away at 2.81 m/s
  while Wenna draws, and a party that only backs away and looses averages
  3.41 m/s. That is still faster than a `plodder` and a `loomer`, and
  `kindle` does not slow the feet, so the prediction stands with a smaller
  margin. The knobs left: `feet` itself, `kindle`'s `feet`, and what
  24 Attrition and supplies charges for arrows, when it is written.

**3. Standing as the party grows.**

| Kind | Against the first party | party_blows | Against a later party | party_blows |
|------|-------------------------|-------------|-----------------------|-------------|
| `darter` | Slight | 51 | Slight | 325 |
| `slinger` | A fair fight | 31 | Slight | 214 |
| `plodder` | Dangerous | 13 | Slight | 44 |
| `loomer` | Not today | 7 | Dangerous | 16 |

The later party is a guess at a party some hours on: health limits of 250,
200, 150 and 100, and armour of 20, 15, 10 and 5. Its figures are not a
promise of how fast a party grows; they show that the word moves.

**4. Leaving the stamp.** `loom_stamp` begins with the party's body between
4.0 and 7.0 m from the `loomer`'s, has a tell of 2.0 s, and touches a party
whose middle is within 10.4 m of the `loomer`'s feet. The party's middle
starts between 5.9 and 8.9 m away.

| The gap when the tell begins | Ground to cover | Backing away, at 3.75 m/s: start within | Turned and walking, at 5.0 m/s: start within |
|------------------------------|-----------------|-----------------------------------------|----------------------------------------------|
| 4.0 m | 4.5 m | 0.7 s | 1.0 s |
| 5.5 m | 3.0 m | 1.1 s | 1.3 s |
| 7.0 m | 1.5 m | 1.5 s | 1.6 s |

Each time allows 0.06 s for the body to reach its speed (Party movement and
camera, rule 6). A party hobbled at rank 1 backs away at 3.0 m/s and must
start within 0.4 s from the nearest gap.

The table is for a party with no bow being drawn. A draw of `loose` or
`hamstring` that is in hand during the tell takes a quarter off the party's
speed until its release (Hero actions, rule 19; ruling R92), so the party
must start sooner by the ground that costs. The table was not worked again
for that.

## Edge Cases

**Data**

- **If a kind's row is refused (rule 1)**: no creature of it exists. A
  placement that names it places nothing, and 47 reports the placement.
- **If none of a kind's acts has a weight**: the kind loads. Its creatures
  sense, move and can be killed, and never strike. It has no heaviest blow,
  its standing is Slight, and rule 11's check reports it.
- **If a kind fails a check of rules 10 to 14**: it is reported and loads as
  written. Its standing is still worked from its real blows, so the word
  stays honest even where the body misleads. That is why the body is what
  gets reported.
- **If any relation under "What must hold between them" (Tuning Knobs)
  fails**, for example `creature_failing_pct` not below `creature_hurt_pct`
  or the three standing lines not rising: at start-up every knob of this
  document that the relation names goes back to its first value, and it is
  reported. The haze limit on `read_range` cannot be checked at start-up and
  is not.
- **If a kind's name key has no words in the player's language**: the key
  shows itself, as Interface foundation's rule 34 says. The read is not
  held back.
- **If one pack holds two creatures whose kinds carry a blow that bars acts
  (rule 14)**: the placement is reported. Both are still placed. Whether a
  build may ship so is 47's to say.

**Harm and death**

- **If "take harm" is called with an amount of 0**: nothing changes and
  nothing is announced. The answer is 0 taken, did not go down.
- **If "take harm" is called with a negative amount**: it is refused and
  reported. Nothing mends a creature in this pass.
- **If the amount is more than the creature's health**: its health goes to
  0, the answer is the health it had, and it dies.
- **If "take harm" is called on a dead creature**: nothing changes. The
  answer is 0 taken, did not go down. Hits, damage and defence does not ask,
  because a dead creature cannot be harmed, but a tick or a fall might.
- **If two hits of one frame would each kill it**: the first to be applied
  kills it. The second finds that it cannot be harmed and takes nothing.
  One "creature died" is announced, with the first one's reason.
- **If a modifier lowers a creature's `max_health` below its health**: its
  health falls to the limit. "Creature harmed" is announced with the reason
  `limit`. The limit is never below 1, so this never kills.
- **If a modifier raises a creature's `max_health`**: its health stays, and
  its hurt state is worked again. A hale creature can become hurt this way.
  Nothing in this pass raises a creature's limit; the rule is here so that
  the first thing that does is not a surprise.
- **If a creature dies of a fall, a tick or a hazard**: it dies as from a
  blow, and the reason passed to "take harm" is the reason announced.
- **If a creature is immune to a blow's kind of harm**: Hits, damage and
  defence takes nothing from it and "take harm" is not called.

**Standing**

- **If a hero is Down**: that hero still counts, at their full health limit.
  The word does not change in the middle of a fight because someone fell.
- **If a hero's health limit, armour or ward changes while a read is up**:
  the standing is worked again in that frame. "Standing changed" and "read
  changed" are both announced.
- **If the change happens while a menu is open**: the same. The world clock
  stands still, the read keeps its place, and its word is the new one when
  the player comes back.
- **If no party exists**: no standing is worked and nothing can be read.
- **If the creature read is a villain's kind**: the read gives its name and
  its hurt state, and no standing word.
- **If the creature is weakened, hobbled or otherwise changed by a
  condition**: its kind's standing does not change (rule 17).

**The read**

- **If two creatures stand in one line of sight**: the one whose body the
  view line passes through first is read. The one behind is read when the
  player looks past the first.
- **If the view line passes through a dead creature's body**: it is not
  looked at, and does not stop a living one behind it from being read.
- **If the creature read walks behind a wall or out of `read_range`**: its
  read lingers for `read_linger` and ends.
- **If the creature read dies**: the read ends in that frame.
- **If the player sweeps the view across a pack**: no creature is looked at
  for `read_time`, so nothing comes up. The read asks for a moment's
  attention on purpose.
- **If the creature has not noticed the party, or is asleep**: it is read
  like any other.
- **If a creature can be seen but is farther than `read_range`**: nothing is
  read. The body is the telling at that distance.

**Leaving**

- **If the party is hobbled and a rank 4 creature hunts it**: a party
  walking at 4.0 m/s or less is caught by a kind at `grim_speed_max`. No
  rule here prevents it. A rank 4 kind cannot have laid the hobble (rule
  14), so something else in the place did, and that pairing is for whoever
  places them to weigh (20). It is in Open Questions.
- **If the party backs into a dead end before a rank 5 creature**: Creature
  behaviour's rule 25 already forbids placing a barring creature so that its
  ground holds the only way out.
- **If a kind of rank 4 or 5 is placed where it cannot be seen from
  `read_range` (rule 21)**: the placement is reported. It is still placed.
- **If a creature whose kind `bars` is placed where the clear way is as
  wide as its body plus `bar_way_slack` or wider (rule 20)**: the placement
  is reported. It is still placed, and the party may be able to pass beside
  it.
- **If a creature whose kind `bars` is placed where the clear way is
  narrower than its body (rule 20)**: the placement is reported and the
  creature is not placed, because a body solid to the world cannot stand
  there (Creature behaviour, rule 1).

## Dependencies

The index lists these (row 13): 7, 9, 10 and 12, which it gave first, and
2, 6, 8 (soft) and 36 (soft), which writing this document found and which
are marked *. Rows 17, 20, 23, 30, 31, 41 and 47 list this system. 32 and
40, also marked *, are not in the index's rows; they stay in its checklist
for the next mapping pass (see Open Questions).

| System | Direction | Nature |
|--------|-----------|--------|
| 7 Heroes and party | This depends on it | Hard. The stat catalogue and its combining rule hold every creature stat; standing reads each hero's final health limit, armour and wards. |
| 9 Hits, damage and defence | This depends on it | Hard. Defines a receiver, "take harm" and the fields of a strike's weight; its harm arithmetic is what standing is worked from. |
| 10 Conditions | This depends on it | Hard. Defines the conditions a blow may carry, their ranks, families and marks, the two holds, and the order creatures are stepped in. |
| 12 Creature behaviour | This depends on it | Hard. Defines the profile and the act row this system fills, the creature's body, and what `never_open`, `bars` and `alone` do. |
| 2 Party movement and camera * | This depends on it | Hard for the read, which uses its view line. Its walking and backing speeds are the figures the speed limits of rule 11 are set against. |
| 6 Game flow * | This depends on it | Hard. The read's times are counted on its world clock. The index lists it. |
| 29 Interface foundation | Neither depends on the other | A shared rule: every word comes from a keyed table, and the group `creature.` is this system's. |
| 17 Villain encounters | It depends on this | Hard. Marks kinds as villains and as standing alone; uses the kind's row for a villain's data. |
| 20 Danger gradient and encounter placement | It depends on this | Hard. Places by rank and standing, and keeps rule 21. |
| 23 Placed rewards and loot | It depends on this | Hard. Hears "creature died". This system gives nothing for a death. |
| 30 HUD * | It depends on this | Hard. Draws the read, and adds to its tag the condition marks it takes from 10 (its rule 30). |
| 31 Combat presentation and feedback | It depends on this | Hard. Turns harm, hurt states and deaths into what is seen and heard, under rule 20. |
| 41 Onboarding | It depends on this | Hard. Teaches looking at a creature before fighting it. |
| 47 Creature population | It depends on this | Hard. Places creatures of these kinds, gives their placement numbers and packs, and runs the placement checks of rules 14 and 21. |
| 32 Hero menus, 40 Journal * | They would depend on this | Soft. A book of creatures, if one is wanted, reads what rule 23 offers. |
| 8 Hero actions * | This depends on it | Soft. The first party's acts (its rule 31) are what the second yardstick measures each kind against; the kinds' figures do not read them. |
| 36 Sound playback and mix * | This depends on it | Soft. Every creature sound is in its Effects group, and its rule on warnings that loop is what the failing breath is set beside (Visual/Audio Requirements). |

Both directions are stated in the documents that exist. Heroes and party,
Hits, damage and defence, Conditions, Creature behaviour and Party movement
and camera each list 13 in their Dependencies. Game flow did not, and a row
was added to it on 2026-12-12. Interface foundation already names
`creature.` as this system's group (its rule 32). 30 HUD and 31 Combat
presentation and feedback are written and each lists 13. Hero actions
and Sound playback and mix each list 13 in their Dependencies too. 17, 20,
23, 32, 40, 41 and 47 are not yet written.

No loop is made. Creature behaviour reads this system's rows as data and
hears "creature died"; this system takes the shape of those rows from
Creature behaviour. Neither calls the other to work out a result.

## Tuning Knobs

All of these are in data files. Every starting value is a first value for
the combat room, set against the first party (Heroes and party, rule 22).

**Knobs of the whole system**

| Knob | Starting value | Safe range | Too high | Too low |
|------|----------------|------------|----------|---------|
| `creature_health_max` | 20,000 | 5,000–50,000 | Nothing the player would notice | A villain cannot be given the health it needs |
| `creature_hurt_pct` | 60 % | 40–75 | A creature looks hurt after one blow, and the state stops meaning anything | A long fight shows no sign that blows count |
| `creature_failing_pct` | 25 % | 10–35 | "Nearly done" lasts a third of the fight | The state is over before it is seen |
| `mass_bands` | 0.35, 1.2, 4, 12 m³ | Each edge within half and double, rising | Big creatures crowd into low ranks, and size says less | Ordinary creatures must be built small to stay ordinary |
| `blow_bands` | 4, 10, 18, 34, 48, 80 | Rising. Move together with the first party's health | A rank 3 blow downs a hero in one; nothing is a fair fight | Nothing is dangerous; standing never says "not today" |
| `health_bands` | 20–60, 50–120, 120–260, 250–600, 600–2,000 | Rising | Fights outlast their interest | Creatures die before their tells have been read |
| `grim_speed_max` | 4.5 m/s | 3.0–4.9 | At 5.0 a rank 4 creature cannot be outrun, and rule 11 fails | Rank 4 creatures are all lumbering |
| `barring_speed_max` | 3.5 m/s | 1.0–3.7 | At 3.75 it keeps up with a party that backs away | It can hardly turn to face |
| `tell_heavy` | 1.0 s | 0.8–1.4 | Heavy blows are too easy to leave | Half a hero is lost to a blow there was no time to leave |
| `tell_grim` | 1.2 s | 1.0–1.8 | As above | As above, for a larger share of a hero |
| `tell_barring` | 1.5 s | 1.2–2.5 | A barring creature never lands a blow | Its first blow is the end of a hero with no answer |
| `all_blow_share` | 50 % | 25–75 | One blow can put two or more of a fresh party Down | A blow on all is not worth giving a creature |
| `cond_rank_caps` | 1, 1, 2, 2, 3 by rank | Rising, 1–3 | Slight creatures lay dire conditions; size stops meaning danger | Conditions never grow worse deeper in |
| `bar_tell_min` | 1.2 s | 0.8–2.0 | Blows that bar acts never land | A hero loses a hand to a blow there was no time to leave |
| `bar_act_rest` | 8 s | 6–20 | The blow is seen once a fight | With Conditions' `bar_rest` of 6 s, one creature keeps a hand out of the fight for most of it |
| `bar_carriers_per_pack` | 1 | 1–2 | Two heroes are barred at once, often | — |
| `not_today_blows` | 2 | 1.5–3 | "Not today" is said of fights the party could win; players stop believing it | Only one-blow killers are called too strong, and the warning comes too late |
| `dangerous_blows` | 4 | 3–6 | Most of the game reads "dangerous" | The step from "a fair fight" to "not today" is a cliff |
| `fair_blows` | 10 | 6–16 | Nothing is "slight" | Things that wear a party down are called "slight" |
| `read_range` | 40 m | 20–60 | Reads come up on specks | A creature sees the party before it can be read. Must stay `seen_first_margin` above every rank 4 or 5 kind's senses |
| `read_cone` | 3° | 1–6 | Reads come up for things the player was not looking at | The player has to aim at a creature to learn its name |
| `read_time` | 0.3 s | 0.1–0.8 | Reading feels like waiting | Sweeping the view across a pack flickers through names |
| `read_linger` | 1.5 s | 0.5–4 | A name stays while the player looks elsewhere | The word is gone before it is read |
| `seen_first_margin` | 10 m | 5–20 | Rank 4 and 5 creatures are short-sighted | The party has two seconds at a walk between reading and being seen |
| `bar_road_width` | 2.8 m | 1.5–2.9 | The width of the road, for the check on data only (rules 15 and 20): barring kinds must be built wider; at 3.0 or more the `loomer` is reported | Thinner kinds may be marked `bars` without a report, and look less like they fill the road |
| `bar_way_slack` | 0.6 m | 0.0–0.7 | Places with more room beside a barring creature may hold it; it must stay under the party's width, twice `body_radius` (0.8 m), or the party could pass beside it. Not Creature behaviour's `bar_gap` | At 0.0 the clear way must match the body exactly, and few places can hold a barring creature |

**What must hold between them**

Any relation here that fails is refused at start-up: every knob of this
document that it names goes back to its first value, and it is reported
(Edge Cases). Knobs owned elsewhere are left as their owners set them.

- `creature_failing_pct` is below `creature_hurt_pct`.
- `not_today_blows` is below `dangerous_blows`, which is below `fair_blows`.
- `grim_speed_max` is below Party movement and camera's `walk_speed_base`
  (5.0), and `barring_speed_max` is below `walk_speed_base × back_factor`
  (3.75).
- `tell_heavy`, `tell_grim` and `tell_barring` rise, and none is below
  Creature behaviour's `tell_min` (0.4) or above its limit of 5 s.
- `bar_act_rest` is at least Conditions' `bar_rest` (6.0).
- `bar_way_slack` is below twice Party movement and camera's `body_radius`
  (0.8 m), so the party can never pass beside a barring creature (rule 20).
- `read_range` is more than `seen_first_margin`, and no more than the
  distance at which a figure can still be made out in the haze of the place
  it stands in (4 Period rendering and 45 Region atmosphere and weather,
  when they exist).
- Each list of bands rises.

**A kind's own figures.** Everything in rule 25's tables is data and a knob:
body, health, stat bases, and each act's harm, jolt, push and what it
carries. The limits are rule 1's and the bands are rule 11's.

**Knobs owned elsewhere that act here**

| Knob | Owner | Effect here |
|------|-------|-------------|
| `armour_leak`, `harm_cap` | Hits, damage and defence | Standing is worked with them (formula 3) |
| `glance_line`, `telling_line` | Hits, damage and defence | How often a creature's blow is half or half as much again; yardstick 1 is for solid blows |
| `hero_footing` and the starting kit | Hits, damage and defence | Which heroes each blow staggers (yardstick 1) |
| `tell_min`, `open_whiff_min`, `acts_max` | Creature behaviour | The floor under rule 12; how an act row is refused |
| `walk_speed_base`, `back_factor` | Party movement and camera | What "never fast" is measured against (rule 11) |
| `bar_rest`, `hero_bar_time_max` | Conditions | How long a hand is out, and how soon it can be taken again (rule 14) |
| Each hero's `max_health`, `armour` and wards | Heroes and party; Hits, damage and defence | The party's side of standing |

## Visual/Audio Requirements

How each of these looks and sounds is designed by 31 Combat presentation and
feedback, on the art bible's rules, and played through Sound playback and
mix. What must be seen and heard is this system's requirement, because
Pillar 2 rests on the player reading danger before the fight. Every creature
sound is in the Effects group (Sound playback and mix, rule 3).

| Event | Seen | Heard | Priority |
|-------|------|-------|----------|
| A creature of any rank, at rest | Its size on screen is its rank. Ranks 1 to 3 are "compact, at or below eye-line". Rank 5 is "above eye-line and wider than the road": wider than the road, `bar_road_width` (2.8 m), and standing in a clear way less than `bar_way_slack` (0.6 m) wider than its body, so that it fills the way (rule 20), beside a built thing that gives its scale. Rank 4 stands between: at or just above eye-line, and as wide as two people | Its idle sound is lower and slower the higher its rank | Highest: it is the first telling |
| A kind whose blow carries a condition | The part it strikes with shows it in shape: swollen, barbed, dripping, bound. Seen at the middle distance, before the first blow | Nothing | High |
| A kind immune to a kind of harm | A body that plainly would be: nothing in it for a blade to cut, or a shell it would skid from | 31's sound for a blow that takes nothing | Medium |
| It becomes Hurt | A held offset of the whole body laid over whatever it is doing: a list to one side, one limb carried. Reached in 1 to 2 frames at the blow that caused it | One cry of pain, importance Action | High |
| It becomes Failing | A second, deeper offset: bent, one part dragging. Its walk loses its rhythm | The same cry, then a laboured breath placed at the creature for as long as it lives, importance Detail | High: it is what tells the player to finish it |
| It dies | It falls where it stands, away from the last blow, in a few key poses, and lies. No fade, no dissolve, no flash | Its death sound, and the weight of its fall scaled to its rank | High |
| The read comes up | 30 HUD's line of words, then the creature's condition marks (HUD rule 30) | Nothing | High |
| The read changes or ends | The line changes or leaves | Nothing | Low |

Rules for whoever draws and animates a kind:

- **Nothing is drawn on or over a creature.** No bar, ring, number, marker,
  outline or glow, at any distance, for health, rank or standing. The art
  bible: "Hostility is never shown in the world by a coloured outline, a
  glow or a floating marker."
- **State is carried by shape.** A hurt state that could only be told by a
  change of colour fails the art bible's own rule ("state carried by shape
  and never by colour alone").
- **A hurt state is an offset, not a second set of animations.** It is laid
  over the rest pose, the walk and every pose Creature behaviour asks for.
  It must never make a wind-up, a lock or an open pose harder to read, and
  it must not look like any of them.
- **The hurt states must be readable at fighting distance**, 2 to 8 m, and
  need not be at the middle distance.
- **The failing breath is one sound that loops for a state, not a warning.**
  Sound playback and mix's rule against warnings that loop does not cover
  it, and it must be quiet enough to sit under a tell.
- **Two kinds of the same rank must not share an outline**, and no kind of a
  lower rank may look larger on screen than one of a higher rank at the same
  distance.
- **The read makes no sound.** A sound for "not today" would be the
  interface telling the player what the creature's size and voice should
  already have said.

What this document adds to the asset counts, for each kind: two hurt
offsets, a death fall and a lying pose; a cry of pain, a failing breath and
a death sound. For the first four kinds that is eight offsets, four falls
and twelve sounds, beyond what Creature behaviour lists.

System 31 asks for one thing more (its rule 42, 2026-12-12): **a limp**, a
held offset on the walk of each kind that walks, worn while the creature
is Hobbled. It is made as the hurt offsets are, so for the first four
kinds that is four more offsets, twelve in all. Whether an offset can be
laid over a figure of few key poses is the same open question for both.

📌 **Asset Spec**: Visual/Audio requirements are defined. After the art bible
is approved, run `/asset-spec system:creature-roster-and-threat-reading`
together with 12 and 31, which hold the rest of every kind's list.

## Game Feel

Required: a `Gameplay` system. The feel it owns is small and exact: what it
is like to look at a creature and know, and what it is like to wear one
down.

### Feel Reference

Looking at a creature should feel like sizing up a stranger across a room:
a glance, held a moment, and a judgement the player trusts. The reference
is the creature that stands in plain sight in the adventure games of the
early 2000s the owner names, whose size alone said "not yet", with no bar
over it. What is not wanted is the coloured name or the skull beside a
level number of the online role-playing games, which turn every creature
into a sum before it is a thing in the world. One word is the most this
game says, and the body has said it first.

### Input Responsiveness

The player's only input here is where they look.

| Action | Target | Notes |
|--------|--------|-------|
| Looking at a creature, to its read | `read_time` (0.3 s), then shown within 2 frames | Long enough that a sweep of the view raises nothing; short enough that a glance does |
| Looking away, to the read leaving | `read_linger` (1.5 s) | Time to finish reading one word |
| The blow that makes a creature hurt or failing, to its new offset | The same frame, shown within 2 | The player should see which blow did it |
| The killing blow, to the start of the fall | The same frame, shown within 2 | |
| A change of the party's armour or health limit, to a changed word | The same frame | Rule 22 |

### Animation Feel Targets

| Moment | Target | Why |
|--------|--------|-----|
| Becoming hurt or failing | 1 to 2 frames to the offset, then held | A state is a pose, as everything about a creature is |
| The fall at death | Three or four key poses over 0.3 to 0.6 s, longer for a higher rank. No ease | Big things fall slowly; the length is part of the size |
| The body afterwards | Still. It does not twitch, fade or sink | The place keeps what happened in it |

### Impact Moments

| Moment | What sells it |
|--------|---------------|
| "Not today" | Nothing but the word, under a creature that fills the road. No sound, no shake. The weight is in how plainly it is said |
| The same creature, later, reading "dangerous" | The player notices the word has changed before they notice why. It is the game's quietest reward for a find |
| The blow that makes it fail | The body folds into the deeper offset and the breath begins. The fight's last third has a sound |
| The death of something big | The fall takes half a second and lands with weight. Nothing is given. The reward is the road behind it |
| The swollen jaw | Seen at twenty paces, before anyone is bitten |

No shake, flash or slowed world is asked for by this system. Those are 31's.

### Weight and Responsiveness Profile

- **Weight**: a creature's weight is its rank, shown in its size, the pitch
  of its voice, the length of its tells and the length of its fall.
- **Player control**: complete over when to look and when to leave. None
  over what the word says.
- **Snap quality**: states snap and hold. The read comes and goes without
  ornament.
- **Acceleration model**: not applicable.
- **Failure texture**: when the party is beaten by something, the player
  can say what they were told and when: its size, its word, its tell. If
  they cannot, this system has failed, not the player.

### Feel Acceptance Criteria

These are run in the concept's go/no-go playtest of the combat room, with
at least six players new to the game. Each passes when five in six of the
testers, or more, pass it. What a player says is gathered by one open question after the
session ("How did you tell what a creature was like?"), and two readers
code each answer apart; where they differ, the tester does not pass.

- [ ] Shown a still picture of each of the first four kinds at 15 m, with
  no interface, a new player puts them in order of danger correctly.
- [ ] Without being told, a new player in the combat room does not attack
  the `loomer` first, or attacks it once and leaves.
- [ ] A new player can say, before the first bite, that the `darter`'s bite
  "does something extra".
- [ ] During a fight with a `plodder`, a player can say whether it is hale,
  hurt or failing without looking at anything but the creature.
- [ ] After fifteen minutes, a player describes the read as "looking at it"
  and not as "checking its level".
- [ ] No tester asks where a creature's health bar is after the first
  fight; or, if they ask, they can already answer how hurt the creature is.

## UI Requirements

This system draws nothing. It asks 30 HUD for one piece and forbids several.

| What | Where | When | Notes |
|------|-------|------|-------|
| The read: one line. The creature's name; then its kind's standing word; then, if it is not hale, its hurt word; then the marks of the conditions it bears, and a "steadied" pin while it is steadied (HUD rule 30) | 30 HUD's to place, on the over-world layer. It must not sit on or beside the creature in the world. Placed 2026-12-12 by the HUD's rule 30: a vellum tag at the head of the picture, centred, always in the same place | From "read began" to "read ended" (rule 18) | Words, then condition marks. The words are in the interface's own lettering (Interface foundation, rule 35) and each comes from a key in the group `creature.`. The marks are Conditions' own and come from it, not from this system (rule 18) |
| The four standing words | In the read | | The four must be told apart by the words themselves. If 30 gives them different weights or inks, "not today" is the plainest and not the loudest: no red, no skull, no blink |
| The two hurt words | In the read | | |
| A creature's armour, wards and immunities, as far as the party has learned them | Nowhere in this pass | | Hits, damage and defence left this to this document. The answer is that the party learns them by fighting: a blow that takes nothing and a condition shrugged off are each told when they happen. A book that keeps them is 32's and 40's, if wanted |

What the interface must not show, in any pass: a creature's health as a bar
or a number; its rank as a number; a marker, bracket or highlight on the
creature that is being read; a count of blows; the standing arithmetic.

The read must hold its longest words at every text size (Interface
foundation, rule 37). The longest line in the first data is a name, "a fair
fight" and the word for failing.

📌 **UX Flag**: this system has UI requirements. In Phase 4 (Pre-Production),
run `/ux-design` for the HUD and take the read through it with 30's other
pieces.

## Cross-References

| This Document References | Target GDD | Specific Element Referenced | Nature |
|--------------------------|------------|-----------------------------|--------|
| A creature is a receiver: its side, "can be harmed", "take harm", its immunities and its Fortune edge | `design/gdd/hits-damage-and-defence.md` | Rules 2 and 3 | Ownership handoff |
| What a strike's weight carries, and its limits | `design/gdd/hits-damage-and-defence.md` | Rule 5 | Data dependency |
| A blow that falls on `one` hero or on `all` | `design/gdd/hits-damage-and-defence.md` | Rule 14 | Rule dependency |
| The harm arithmetic, used for standing | `design/gdd/hits-damage-and-defence.md` | Formula 5; `armour_leak`, `harm_cap` | Rule dependency |
| Kinds of harm and immunity; jolt and footing; the six stats; the account of a blow | `design/gdd/hits-damage-and-defence.md` | Rules 18, 21, 24 and 25 | Data dependency |
| What a light, a heavy and a too-strong blow are against the first party | `design/gdd/hits-damage-and-defence.md` | Formulas, "Yardsticks for the systems that set harm" | Rule dependency |
| "13 must set the harm, the health and the reading" | `design/gdd/hits-damage-and-defence.md` | Open Questions | Answered here: rules 9 to 13, 17, 18 and 25 |
| "A creature's armour, wards and immunities, as far as the party has learned them" | `design/gdd/hits-damage-and-defence.md` | UI Requirements | Answered here: UI Requirements |
| Immunity to conditions; the two holds; the marks; barring acts; the order creatures are stepped in | `design/gdd/conditions.md` | Rules 7, 8, 14, 15, 23 and 24; `bar_rest` | Data dependency |
| The roster of conditions, and "which creature lays which" | `design/gdd/conditions.md` | Rule 26 | Answered here: rule 25 |
| "How many creatures of a pack may carry a blow that bars acts?" and "nothing here shows that a creature lays a dire one before it has bitten" | `design/gdd/conditions.md` | Open Questions | Answered here: rules 14 and 20 |
| The stat catalogue and its combining rule, used for creatures; edge | `design/gdd/heroes-and-party.md` | Rules 6 and 12 to 16 | Data dependency |
| The first party, and each hero's health limit | `design/gdd/heroes-and-party.md` | Rule 22; formula 3 | Data dependency |
| The body; "nothing mends"; Dead; creatures that bar the way; standing alone; never open; what is saved | `design/gdd/creature-behaviour.md` | Rules 1, 18, 20, 25, 29, 33 and 40 | Ownership handoff |
| The act row and the behaviour profile, which this document fills | `design/gdd/creature-behaviour.md` | Rules 27 and 41 | Data dependency |
| The combat room's three stand-ins, made whole here | `design/gdd/creature-behaviour.md` | Rule 42 | Ownership handoff |
| How far a creature's reach goes | `design/gdd/creature-behaviour.md` | Formula 5 | Rule dependency |
| "What 13 must give for each kind of creature" | `design/gdd/creature-behaviour.md` | Open Questions | Answered here: rules 1 and 25 |
| The party's walking and backing speeds; how soon it reaches its speed | `design/gdd/party-movement-and-camera.md` | Rules 4, 5 and 6; `walk_speed_base`, `back_factor` | Rule dependency |
| Creatures that bar the way; the view line | `design/gdd/party-movement-and-camera.md` | Rules 14 and 21 | Data dependency |
| The world clock | `design/gdd/game-flow.md` | Rule 5 | Rule dependency |
| The first party's acts, against which each kind is measured | `design/gdd/hero-actions.md` | Rule 31 | Data dependency |
| Text keys and the group `creature.`; a missing key; lettering; fitting words | `design/gdd/interface-foundation.md` | Rules 31, 32, 34, 35 and 37 | Rule dependency |
| The Effects group and importance; no warning loops | `design/gdd/sound-playback-and-mix.md` | Rules 3, 5 and 20 | Rule dependency |
| Creature shapes; "Mass rises with danger"; the two families; no marker in the world | `design/art/art-bible.md` | Section 3, "Characters and creatures"; Section 5, "Who is who at a glance" | Rule dependency |
| "A small, deadly creature would need another cue" and "whether enemy health is also shown as a bar or number on screen" | `design/art/art-bible.md` | Section 3, "Recorded for this section"; Section 7, "UX view" | Answered here: rules 10, 5 and 6 |
| Pillars 2, 3 and 4; the combat room and its three enemy types | `design/gdd/game-concept.md` | The pillars; MVP step 1 | Rule dependency |
| "The threat-reading half of Pillar 2"; who owns tells and threat | `design/gdd/systems-index.md` | The creative director's notes | Rule dependency |
| Where the read is drawn, and the condition marks after its words | `design/gdd/hud.md` | Rule 30 (and rule 31, fitting the words) | Ownership handoff |
| How a kind looks, moves and sounds | `design/gdd/combat-presentation-and-feedback.md` | Its rules 23 to 27 (what a blow knocks off a kind, by its `stuff`; no blood); rules 39 to 41 (what is heard of a creature; rank in the ear); rule 42 (conditions on its body and on the read) | Ownership handoff |
| Placement, packs, placement numbers, whether a creature comes back | 47 Creature population; 26 World state and object identity (not yet written) | Their rules | Ownership handoff |
| Where each rank belongs in the kingdom | 20 Danger gradient and encounter placement (not yet written) | Its rules | Ownership handoff |
| What a creature leaves | 23 Placed rewards and loot (not yet written) | Its rules | Ownership handoff |
| Villains | 17 Villain encounters (not yet written) | Its rules | Ownership handoff |

## Acceptance Criteria

Each criterion names the kind of proof it needs. **Logic** is an automated
test of the rules with made-up data and no picture. **Integration** is an
automated test in the engine with the other system named. **Visual** and
**UI** need a picture kept in `production/qa/evidence/`.

Unless a criterion says otherwise: every knob is at its starting value; the
kinds are the four of rule 25; the party is the first party (Heroes and
party, rule 22) with its starting kit, every hero Standing and at full
health; every creature is alive, at its health limit, on flat open ground;
the test supplies the view line and every roll; the world clock runs in
steps of one sixtieth of a second and times are checked to within one step.
"Reported" means that a report naming the kind and the figure can be read by
the test. A "made-up kind" is a row the test writes, valid except where the
criterion says.

`qa-lead` lens applied by the authoring agent against the rules, formulas
and edge cases as written in this file. What it found is listed after the
criteria.

**Kinds and creatures**

- [ ] **AC-01** (rule 1, Logic) **GIVEN** the first data **WHEN** it is read
  **THEN** four kinds load, `darter`, `slinger`, `plodder` and `loomer`,
  each with its profile and a weight for every act, and nothing is reported.
- [ ] **AC-02** (rule 1, Logic) **GIVEN** one made-up kind with a `health`
  of 0 and one with 30,000 **WHEN** they are read **THEN** they load with a
  health of 1 and of 20,000, and each is reported once for its limit. The
  test counts limit reports only: each is also outside every rank's health
  band, and those reports of rule 15 are AC-25's to test.
- [ ] **AC-03** (rule 1, Logic) **GIVEN** six made-up kinds: a `rank` of 6;
  an `id` already used; an unknown `family`; no profile; the `id`
  `standing`; no `stuff` **WHEN** they are read **THEN** each is refused and reported,
  and a call to place a creature of any of them places nothing.
- [ ] **AC-04** (rule 1, Logic) **GIVEN** a made-up kind with two acts, the
  second with no weight **WHEN** it is read **THEN** the kind loads with its
  first act alone and the second is reported.
- [ ] **AC-05** (rule 2, Logic) **GIVEN** three creatures with placement
  numbers 7, 2 and 5 **WHEN** this system lists the living creatures
  **THEN** they come in the order 2, 5, 7, each at its health limit and on
  the side `hostile`.
- [ ] **AC-06** (rule 2, Integration with Hits, damage and defence)
  **GIVEN** a `darter` standing inside the reach of a `plodder`'s
  `plod_smash` **WHEN** the smash is released **THEN** the `darter` takes no
  harm and no "creature harmed" is announced.
- [ ] **AC-07** (rule 3, Integration with Heroes and party) **GIVEN** a
  `plodder` **WHEN** a modifier of -25% is put on its `might` **THEN** its
  `might` is 9 and a `plod_smash` rolled at 16 has a raw harm of 25; **WHEN**
  the modifier is taken away **THEN** it is 12 and 28.
- [ ] **AC-08** (rule 3, Logic) **GIVEN** a `plodder` at 160 health **WHEN**
  a modifier of -30% is put on its `max_health` **THEN** its limit is 112,
  its health is 112, "creature harmed" is announced with the amount 48 and
  the reason `limit`, and it is Hale; **WHEN** the modifier is taken away
  **THEN** its limit is 160, its health is still 112 and it is still Hale.
- [ ] **AC-09** (rule 4, Logic) **GIVEN** a `plodder` at 160 **WHEN** "take
  harm" is called with 50 and the reason "blow" **THEN** the answer is 50
  taken, did not go down; its health is 110; and "creature harmed" carries
  50, "blow", 160, 110 and the limit 160.
- [ ] **AC-10** (rule 4, Logic) **GIVEN** a `darter` at 45 **WHEN** "take
  harm" is called with 60 **THEN** the answer is 45 taken, went down, and
  its health is 0.
- [ ] **AC-11** (rule 4, Logic) **GIVEN** a dead `darter` **WHEN** "can be
  harmed" is asked and "take harm" is called with 10 **THEN** the first
  answers no, the second answers 0 taken, did not go down, and nothing is
  announced.
- [ ] **AC-12** (rule 4, Logic) **GIVEN** a `slinger` at 70 **WHEN** "take
  harm" is called with 0, and then with -5 **THEN** its health stays 70 both
  times, nothing is announced, and the second call is refused and reported.
- [ ] **AC-13** (rule 5, UI) **GIVEN** the combat room with one creature of
  each kind **WHEN** pictures are taken at rest, in a fight, with a read up
  and at a death **THEN** in none of them is a creature's health, rank,
  stats or harm shown as a number, a bar, a ring or a marker, in the world
  or in the interface. Hits, damage and defence's own account of a blow is
  not this criterion's.

**Hurt and death**

- [ ] **AC-14** (rule 6 and formula 4, Logic) **GIVEN** a `plodder`, limit
  160 **WHEN** its health is brought to 97, 96, 41 and 40 by single calls
  **THEN** it is Hale, Hurt, Hurt and Failing, and "hurt state changed" is
  announced exactly twice, each in the frame of the call that caused it.
- [ ] **AC-15** (rule 6, Logic) **GIVEN** a `plodder` at 160 **WHEN** one
  call takes 125 **THEN** one "hurt state changed" is announced, from Hale
  to Failing.
- [ ] **AC-16** (rule 6, Integration with Creature behaviour) **GIVEN** a
  Hunting `plodder` at 30 health, with the party standing at a gap of 1.5 m
  **WHEN** it thinks **THEN** it begins `plod_smash` with the same tell,
  the same harm and the same speed as a `plodder` at 160.
- [ ] **AC-17** (rule 6, Visual) **GIVEN** each of the four kinds standing
  5 m from the view in each hurt state **WHEN** the three pictures of a kind
  are set side by side **THEN** the three can be told apart by outline
  alone, with colour removed, and neither offset looks like that kind's
  wind-up, lock or open pose. Art director's sign-off.
- [ ] **AC-18** (rule 7, Integration with Creature behaviour and
  Conditions) **GIVEN** a Hunting `darter` that carries Hobbled and is 0.3 s
  into the tell of `dart_bite` **WHEN** harm takes its health to 0 **THEN**
  in that frame "creature died" is announced once with its kind, itself and
  the reason; its mind is Dead; it carries no condition; and no strike is
  issued when the tell would have ended.
- [ ] **AC-19** (rule 7, Integration with Party movement and camera and
  Hits, damage and defence) **GIVEN** a dead `plodder` lying on open ground
  **WHEN** the party walks across it, a hero's `sweep` covers it, and the
  view line passes through it to a living `slinger` 10 m behind **THEN** the
  party is not slowed, the sweep reports a whiff, and the `slinger` is read.
- [ ] **AC-20** (rule 7, Logic) **GIVEN** the party kills one creature of
  each kind **WHEN** each death is announced **THEN** no hero's natural
  values, limits or pools change by it, and this system makes no call to
  another system but its announcements.
- [ ] **AC-21** (rule 8, Integration with Conditions) **GIVEN** a `loomer`,
  and a made-up kind of rank 5 whose row lists no immunity **WHEN** Dazed,
  Asleep, Afraid, Hushed and Blinded are each laid on each **THEN** every
  one is shrugged off; **WHEN** Poisoned, Hobbled and Weakened are laid
  **THEN** each is laid.

**The ladder**

- [ ] **AC-22** (rules 9 and 10, formula 1, Logic) **GIVEN** the four kinds
  **WHEN** the checks run **THEN** their masses are 0.25, 0.62, 2.26 and
  22.62 m³ to within 0.01, their ranks by mass are 1, 2, 3 and 5, and
  nothing is reported.
- [ ] **AC-23** (rule 10, formula 1, Logic) **GIVEN** a made-up kind of rank
  2 with a radius of 0.5 m and a height of 1.6 m **WHEN** it is read
  **THEN** it is reported with its mass, 1.26 m³, and rank 2's band, and it
  loads as written. **GIVEN** the first edge of `mass_bands` set to exactly
  the mass the test works out for a `darter` **WHEN** the `darter` is read
  **THEN** it is reported: a mass on an edge belongs to the higher rank.
- [ ] **AC-24** (rule 11, formula 2, Logic) **GIVEN** the four kinds
  **WHEN** each heaviest blow is asked for **THEN** the answers are 9, 13,
  32 and 64, and the heavy acts are `dart_bite`, `sling_shot`,
  `plod_charge` and `loom_sweep`.
- [ ] **AC-25** (rule 11, Logic) **GIVEN** made-up kinds: rank 1 with a
  heaviest blow of 9 and of 10; rank 3 with a health of 119 and of 120;
  rank 2 with a health of 120 and of 121 **WHEN** they are read **THEN** the
  second, the third and the sixth are reported and the others are not.
- [ ] **AC-26** (rule 11, Logic) **GIVEN** made-up kinds: rank 4 with a
  `move_speed` of 4.5 and of 4.6; rank 5 with 3.5 and 3.6; rank 3 with 12
  **WHEN** they are read **THEN** the second and the fourth are reported
  and the others are not.
- [ ] **AC-27** (rule 12, formula 5, Logic) **GIVEN** made-up acts with a
  highest harm and a tell of: 17 and 0.4 s; 18 and 0.9 s; 18 and 1.0 s; 34
  and 1.1 s; 48 and 1.4 s; 48 and 1.5 s **WHEN** they are read **THEN** the
  second, the fourth and the fifth are reported and the others are not.
- [ ] **AC-28** (rule 13, formula 6, Logic) **GIVEN** `loom_stamp`; a
  made-up kind with a heaviest blow of 64 and a blow on `all` of 32;
  another with one of 33; and a kind whose only act falls on `all` **WHEN**
  they are read **THEN** the third and the fourth are reported and the
  others are not.
- [ ] **AC-29** (rule 13, Integration with Hits, damage and defence)
  **GIVEN** a made-up rank 5 kind with a burst that falls on `all` for 40 to
  40 without `might`, and rolls supplied so that every hero's blow is
  telling **WHEN** it lands on the party **THEN** Aldith is at 52, Corm at
  35 and Wenna at 5, all Standing, and Tobin is Down.
- [ ] **AC-30** (rule 14, Logic) **GIVEN** made-up kinds whose one act
  carries: Poisoned at rank 2, on a rank 1 kind; the same on a rank 3 kind;
  Poisoned at rank 3 on a rank 4 kind; the same on a rank 5 kind **WHEN**
  they are read **THEN** the first and the third are reported and the others
  are not.
- [ ] **AC-31** (rule 14, Logic) **GIVEN** made-up acts that carry Dazed:
  one that falls on `all`; one with a tell of 1.1 s; one with a `rest` of 7
  s; and `plod_charge` as written **WHEN** they are read **THEN** the first
  three are reported and `plod_charge` is not.
- [ ] **AC-32** (rule 14, Logic) **GIVEN** a made-up rank 4 kind whose act
  carries Hobbled **WHEN** it is read **THEN** it is reported.
- [ ] **AC-33** (rule 14, Integration with Creature population) **GIVEN** a
  pack of two `plodder`s, and a pack of one `plodder` and two `darter`s
  **WHEN** the placements are checked **THEN** the first is reported and the
  second is not.
- [ ] **AC-34** (rule 15, Logic) **GIVEN** a made-up rank 2 kind with a mass
  of 2 m³ and one act, whose highest harm is 20 and whose tell is 0.5 s
  **WHEN** it is read with reporting on **THEN** three reports name it: its
  mass, its heaviest blow, and that act's tell; and the kind loads with
  every figure as written. **WHEN** it is read with reporting off, as
  in a build made to ship, **THEN** it loads the same and nothing is
  reported.
- [ ] **AC-35** (rule 16, Logic) **GIVEN** a made-up kind whose `villain`
  field is yes, with a mass of 1 m³, a heaviest blow of 90 and a tell of 0.4 s
  **WHEN** it is read and one of it is looked at **THEN** nothing is
  reported, it has no standing, and "read began" carries its name and no
  standing word.

**Standing**

- [ ] **AC-36** (rule 17, formula 3, Logic) **GIVEN** the four kinds and the
  first party **WHEN** each standing is asked for **THEN** party_blows is
  51, 31, 13 and 7, and the standings are Slight, A fair fight, Dangerous
  and Not today.
- [ ] **AC-37** (formula 3 at its edges, Logic) **GIVEN** a made-up kind
  with a heaviest blow of 10 and parties of four heroes without armour whose
  health limits are: four of 20; three of 20 and one of 30; four of 40;
  three of 40 and one of 50; four of 100; three of 100 and one of 110
  **WHEN** its standing is asked for **THEN** party_blows is 8, 9, 16, 17,
  40 and 41, and the standings are Not today, Dangerous, Dangerous, A fair
  fight, A fair fight and Slight.
- [ ] **AC-38** (rule 17, Integration with Heroes and party) **GIVEN** the
  first party with Tobin Down and Aldith at 1 health **WHEN** the standing
  of a `plodder`'s kind is asked for **THEN** it is Dangerous, with
  party_blows 13.
- [ ] **AC-39** (rule 17, Integration with Conditions) **GIVEN** a `plodder`
  that carries Weakened at rank 3 and is Failing **WHEN** its kind's
  heaviest blow and standing are asked for **THEN** they are 32 and
  Dangerous.
- [ ] **AC-40** (rule 22, Integration with Heroes and party) **GIVEN** the
  first party with a `loomer`'s read up **WHEN** modifiers bring the heroes'
  health limits to 250, 200, 150 and 100 and their armour to 20, 15, 10 and
  5 **THEN** in that frame "standing changed" is announced from Not today to
  Dangerous, "read changed" follows it, and party_blows is 16.
- [ ] **AC-41** (rule 22, Logic) **GIVEN** the four kinds' rows **WHEN** the
  party's stats change as in AC-40 **THEN** no base, health or act weight of
  any kind has changed.

**The read**

- [ ] **AC-42** (rule 18, formula 7, Logic) **GIVEN** a `darter` whose
  middle is 20 m from the view, with the view line passing 0.8 m to one side
  of that middle **WHEN** the view is held **THEN** nothing is announced
  before 0.3 s, and at 0.3 s "read began" carries `creature.darter.name`,
  `creature.standing.slight` and no hurt word.
- [ ] **AC-43** (rule 18, formula 7, Logic) **GIVEN** the same `darter`
  **WHEN** the view is held for 2 s with the same 0.8 m miss at 10 m; aimed
  at its middle from 40.5 m; and aimed at its middle from 40 m **THEN** only
  the third gives a read.
- [ ] **AC-44** (rule 18, Logic) **GIVEN** a `darter` 5 m and a `plodder`
  10 m from the view, with the view line through both bodies **WHEN** the
  view is held **THEN** the `darter` is read; **WHEN** the `darter` then
  dies **THEN** its read ends in that frame and the `plodder`'s begins 0.3 s
  later. **GIVEN** a wall between the view and a `plodder`'s middle **WHEN**
  the view is held on it for 2 s **THEN** nothing is read.
- [ ] **AC-45** (rule 18, Logic) **GIVEN** a `plodder`'s read is up **WHEN**
  the view turns to empty ground **THEN** "read ended" comes 1.5 s later.
  **WHEN** instead the view comes back after 1.0 s **THEN** the read stays
  and no second "read began" is announced. **WHEN** instead the view turns
  to a `slinger` **THEN** 0.3 s later there is one "read ended" for the
  `plodder` and one "read began" for the `slinger`, in that order, in one
  frame.
- [ ] **AC-46** (rule 18, Logic) **GIVEN** three `darter`s in a row **WHEN**
  the view crosses them so that each is looked at for 0.2 s **THEN** nothing
  is announced.
- [ ] **AC-47** (rule 18, Integration with Creature behaviour) **GIVEN** an
  Unaware `slinger` 8 m away, inside its `hear_range` of 10 m, facing away
  from a party that stands still **WHEN** it is looked at for 5 s **THEN** its read begins at 0.3 s, and at
  5 s its notice meter is 0 and its mind is Unaware.
- [ ] **AC-48** (rule 18, Integration with Game flow) **GIVEN** a read that
  has lingered for 1.0 s **WHEN** the world is stopped for 10 s and then
  runs **THEN** nothing is announced while it is stopped, and "read ended"
  comes 0.5 s of world time after it runs again.
- [ ] **AC-49** (rules 6 and 18, Logic) **GIVEN** a `plodder`'s read is up
  **WHEN** its health goes to 96 and then to 40 **THEN** "read changed" is
  announced twice, with `creature.hurt.hurt` and then
  `creature.hurt.failing`.
- [ ] **AC-50** (rule 19, UI) **GIVEN** each of the four kinds read in turn,
  and a `plodder` read when hale, hurt and failing, every creature bearing
  no condition **WHEN** a picture is taken of each **THEN** the read shows
  a name, one standing word and at most one hurt word, and nothing else;
  and nothing is drawn on or beside the creature itself. The condition
  marks and "steadied" pin of HUD rule 30 are tested by the HUD's AC-71
  (`design/gdd/hud.md`).
- [ ] **AC-51** (rule 20, Visual) **GIVEN** one creature of each kind
  standing 15 m from the view beside a doorway 2 m high **WHEN** a picture
  is taken **THEN** their heights on screen rise in the order `darter`,
  `slinger`, `plodder`, `loomer`; the `loomer` stands above the eye-line
  and, standing across a road `bar_road_width` (2.8 m) wide in a clear way
  3.2 m wide between two walls, is wider than the road and leaves 0.2 m in
  all beside it, less than the party's width (rule 20); and the `darter`'s jaw, the `slinger`'s stone and
  the `plodder`'s charging part each show by shape that the blow carries
  something. Art director's sign-off.
- [ ] **AC-52** (rule 21, Logic) **GIVEN** made-up rank 4 kinds with a
  `sight_range` of 30 and of 31 m, and one with a `hear_range` of 31 m; and
  the `loomer` **WHEN** they are read **THEN** the second and the third are
  reported and the others are not.
- [ ] **AC-53** (rule 21, Integration with Creature population) **GIVEN** a
  `loomer` placed where one way to it has no clear sight of it from 40 m
  **WHEN** the placement is checked **THEN** it is reported.

**Announcements and saving**

- [ ] **AC-54** (rule 23, Logic) **GIVEN** a `plodder` at 100 **WHEN** one
  call takes 65 **THEN** in that frame "creature harmed" (65, the reason,
  100, 35, 160) is announced and then "hurt state changed" (Hale, Failing).
  **WHEN** a further call takes 35 **THEN** "creature harmed" is announced
  and then "creature died", and no "hurt state changed".
- [ ] **AC-55** (rule 24, Integration with Creature behaviour) **GIVEN** a
  place in which a `plodder` was brought to 40 health and a `darter` killed
  **WHEN** the place is unloaded and loaded again **THEN** both are alive
  and at their health limits, and no file was written by this system.

**The first four kinds**

- [ ] **AC-56** (rule 25, Integration with Hits, damage and defence)
  **GIVEN** rolls supplied for a solid blow **WHEN** `plod_smash` lands on
  Aldith at the top of its roll, `loom_sweep` on Tobin at the bottom,
  `dart_bite` on Corm at the top and `sling_shot` on Aldith at the bottom
  **THEN** the harm taken is 24, 48, 6 and 5.
- [ ] **AC-57** (rule 25, Integration with Hits, damage and defence and
  Conditions) **GIVEN** rolls supplied **WHEN** a solid `dart_bite`, a solid
  `sling_shot` and a solid `plod_charge` each land on Wenna **THEN** she
  carries Poisoned, Hobbled and Dazed, each at rank 1; **WHEN** a glancing
  `dart_bite` lands on Corm **THEN** he carries nothing.
- [ ] **AC-58** (rule 25, Integration with Hits, damage and defence)
  **GIVEN** rolls supplied **WHEN** a solid `plod_smash` lands on Corm, and
  on Aldith; a telling one on Aldith; and a solid `dart_bite` on Tobin
  **THEN** Corm is staggered, Aldith is not, Aldith is, and Tobin is not.
- [ ] **AC-59** (rule 25, Integration with Hero actions and Hits, damage and
  defence) **GIVEN** rolls supplied for solid blows **WHEN** `cut` lands on
  a `darter`, on a `slinger` and on a `plodder`; `hew` on a `plodder`; and a
  telling `hew` on a `loomer` **THEN** the `darter` is staggered, the
  `slinger` and the first `plodder` are not, the second `plodder` is, and
  the `loomer` is not.
- [ ] **AC-60** (rule 25, Integration with Creature behaviour) **GIVEN** a
  Hunting `loomer` at its home **WHEN** the party stands for 10 s at a gap
  of 7.1 m **THEN** it begins no act and its feet do not leave its home.
  **WHEN** the party stands at a gap of 5.0 m **THEN** it begins
  `loom_stamp`, and at B + 2.0 s every Standing hero takes the blow.
  **WHEN** the party stands at a gap of 2.0 m **THEN** it begins
  `loom_sweep`, and at B + 1.6 s one hero takes the blow.
- [ ] **AC-61** (rule 25 and the fourth yardstick, Integration with Creature
  behaviour and Party movement and camera) **GIVEN** a `loomer` that begins
  `loom_stamp` with the party at a gap of 4.0 m **WHEN** the party backs
  straight away from B + 0.5 s **THEN** the stamp touches nothing and its
  recovery is the whiff's, 4.5 s. **WHEN** the party instead backs away from
  B + 1.2 s **THEN** every Standing hero takes the blow.
- [ ] **AC-62** (rule 25, Integration with Hits, damage and defence)
  **GIVEN** rolls supplied for solid blows **WHEN** `loose` lands on a
  `loomer` at the bottom and at the top of its roll, and `kindle` at the
  bottom of its roll **THEN** the harm taken is 2, 3 and 18.

**Edge cases**

- [ ] **AC-63** (edge case, Logic) **GIVEN** a `darter` at 10 health and two
  hits of 12 applied in one frame **WHEN** the frame ends **THEN** one
  "creature died" was announced, the first hit took 10 and the second took
  nothing.
- [ ] **AC-64** (edge case, Logic) **GIVEN** a made-up kind none of whose
  acts has a weight **WHEN** it is read and one of it hunts the party for
  10 s at a gap of 1 m **THEN** it loads, is reported, has the standing
  Slight and issues no strike.
- [ ] **AC-65** (edge case, Logic) **GIVEN** `creature_failing_pct` set to
  60, and `dangerous_blows` set to 1 **WHEN** the game starts **THEN** each
  of the two failed relations is reported once, and every knob they name
  is at its first value: `creature_failing_pct` 25, `creature_hurt_pct` 60,
  `not_today_blows` 2, `dangerous_blows` 4 and `fair_blows` 10. **GIVEN**
  `bar_way_slack` set to 0.9 m **WHEN** the game starts **THEN** that
  relation is reported once and `bar_way_slack` is 0.6 m.
- [ ] **AC-66** (edge case, Integration with Interface foundation)
  **GIVEN** a made-up kind `nameless` with no words for its name key
  **WHEN** one is looked at for 0.3 s **THEN** "read began" is announced
  with `creature.nameless.name`, and the interface shows the key itself.
- [ ] **AC-67** (rules 15 and 20, Logic) **GIVEN** two made-up kinds marked
  `bars`, one of radius 1.4 m (2.8 m across) and one of 1.45 m, and the
  `loomer` **WHEN** they are read **THEN** the first is reported for its
  width against `bar_road_width` and the other two are not. The test counts
  width reports only.
- [ ] **AC-68** (rule 20, Integration with Creature population) **GIVEN**
  `loomer`s (3.0 m across) to be placed across clear ways of 3.0 m, 3.5 m,
  3.7 m and 2.8 m, with `bar_way_slack` 0.6 m **WHEN** the placements are
  checked **THEN** the first two are placed and not reported; the third
  (not less than 3.0 + 0.6 = 3.6 m) is reported and placed; the fourth
  (narrower than its body) is reported and not placed.
- [ ] **AC-69** (rule 20, no ledge over a barring creature, Integration
  with Party movement and camera) **GIVEN** the combat room's layout with
  the `loomer` placed **WHEN** whoever lays out the room checks it **THEN**
  no ground the party can reach lies above the `loomer`'s body. **GIVEN** a
  test place with a bank 6 m high above a `loomer` that bars a way, the
  party starting on the bank **WHEN** the party walks off the bank onto the
  `loomer`'s top **THEN** the party ends on the ground on the bank's side
  of the creature, one landing is announced, with the whole height from
  the bank to that ground, and the party never stands past the creature
  (ruling R71).

**What the `qa-lead` lens found**

- **Every rule and every formula has a criterion.** Rules 1 to 25 are named
  above at least once, and formulas 1 to 7 in AC-22, 24, 36, 14, 27, 28 and
  42.
- **Whether the reading works is not here.** That a new player takes a
  `loomer` for too strong, or sees that a bite carries something, is in the
  Feel Acceptance Criteria under Game Feel, and it needs people.
- **Seven criteria cannot run yet.** AC-33, AC-53 and AC-68 are checks on
  a placement and wait for 47 Creature population. AC-13, AC-17, AC-50 and
  AC-51 need the kinds drawn and 30 HUD built.
- **AC-29 and AC-56 to AC-59 need the rolls supplied.** Hits, damage and
  defence's rule 25 lets a test do that. Without it they prove nothing.
- **AC-61 uses the lines with room in them.** The fourth yardstick puts the
  last safe start at 0.7 s from a gap of 4.0 m. The criterion tests 0.5 s
  and 1.2 s, so that tuning a figure by a hair does not fail it.
- **AC-34 depends on a switch that does not exist yet**: reporting on and
  off. Whoever builds the data reader has to give the test a way to set it.
- **AC-23's second half moves a band to sit on a kind's mass**, because no
  radius and height give a mass of exactly 0.35 with π in the sum.

## Open Questions

The project has no dates, so each deadline is the piece of work that needs
the answer. The first eleven are the owner's: each is a choice this document
made without asking, on the owner's standing instruction, and each stands
until the owner overrules it.

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|------------|
| **No health bar and no number on a creature** (rules 5 and 6). A creature's health shows as three states of its body, and as one word when it is looked at. The art bible left this to game design. | Owner | Before 30 HUD is designed | Decided here: no bar, no number, in any pass |
| **Looking at a creature tells its name and one word** (rule 18): slight, a fair fight, dangerous, or not today. It asks for a third of a second of attention and makes no sound. | Owner | Before 30 HUD is designed | Decided here. The alternative weighed was to say nothing in words and trust size alone; the word was kept because Pillar 2 turns on it and a first-time player has no ladder to compare against |
| **The word is honest and moves with the party** (rules 17 and 22). It is worked from the kind's heaviest blow against these four heroes, and nothing about a creature ever scales to the party. | Owner | Before 20 Danger gradient is designed | Decided here |
| **No small deadly creatures** (rule 10). Size follows danger for every ordinary kind, by a check on data. The art bible recorded that a small, deadly creature "would need another cue". | Owner | Before more kinds are written | Decided here: there are none. A small creature may still be dangerous in numbers or by what its bite carries, and the bite shows it |
| **What is too strong is never fast, and never the one to surprise the party** (rules 11 and 21). Rank 4 is slower than a party that turns and runs; rank 5 is slower than one that backs away; both can be read from farther than they can notice. | Owner | Before 20 and 47 are designed | Decided here. It answers Creature behaviour's concern that getting away from something fast and too strong would rest on luck |
| **The heavier the blow, the longer its tell** (rule 12): at least 1.0 s for a blow of 18, 1.2 s for 34, 1.5 s for 48. | Owner | The combat room | Decided here |
| **No one blow ends a fresh party** (rule 13). A blow that falls on all four may be at most half the kind's heaviest. | Owner | The combat room | Decided here |
| **Killing earns nothing by itself** (rule 7): no experience and no coin for a death. | Owner | Before 18 Skills and masters and 23 Placed rewards and loot are designed | Decided here, on Pillar 3's own words. What a creature carried is 23's |
| **A fourth creature in the combat room**, the `loomer`, which the first party cannot beat (rule 25). The concept first asked that room for three; it now asks for three enemy types plus one too strong to face, the `loomer` (its MVP step 1). | Owner | Before the combat room is built | Decided here: added, because the reading of "too strong" cannot be tested with three creatures the party can beat |
| **What bars the road cannot be put out of the way** (rule 8): rank 5 is immune to sleep, daze, fear, hush and blinding. | Owner | Before 11 Spells and schools is designed | Decided here |
| **Dire conditions come only from rank 5, and one creature in a pack may bar acts** (rule 14). | Owner | Before 20 and 47 are designed | Decided here. It answers Conditions' two questions |
| Is a gate that is always slow, long in its tells and seen first too tame? Rules 11, 12 and 21 make what is too strong fair to meet. They also mean nothing of rank 4 or 5 ever falls on a party that was not looking, and the concept says "Pillar 2 lets the player wander into death". | Game designer | In the combat room, then when 20 is designed | Open. Sudden danger is left to rank 3 and below and to packs |
| Standing counts the kind's heaviest blow and nothing else. Eight `darter`s read "slight" each and are not slight together; a kind with light blows and great health reads "slight" and is a long fight. Should the read count the pack, or the time to kill? | Game designer | In the combat room, then when 20 is designed | Open. Kept to one question on purpose, so that the word can be learned |
| Are the four words right, and are "hurt" and "failing"? All are working words. | The writer | Before 30 HUD is built | Open |
| A hobbled party can be caught by a rank 4 creature (Edge Cases). Should a place be forbidden to hold both a kind that hobbles and a kind of rank 4? | Whoever designs 20 and 47 | When each is designed | Open |
| Can a hurt state be an offset laid over every pose of a low-polygon figure animated in a few key poses, or does it need its own set of poses? | Technical artist; art director | Before 31 is designed | Open. System 31 was designed on 2026-12-12 without this answer, and asks for a third offset of the same kind, a limp (its rule 42). If offsets need their own set of poses, the price of a kind roughly doubles and two states become one |
| Should some kinds turn and run when failing? | Whoever designs the second pass of 12 | With 47 | Open. Rule 6 leaves room for it |
| Is a book of creatures wanted: what the party has learned of each kind's armour, wards and immunities, kept where the player can open it? | Owner; whoever designs 32 and 40 | When 32 is designed | Open. Nothing here needs it |
| `read_range` must not be farther than a figure can be made out in a place's haze. | Whoever designs 4 and 45 | When each is designed | Open |
| The first figures are untested: every health, harm, jolt and band here, and the three standing lines. The `darter`'s telling bite staggers Tobin by exactly his footing. | Systems designer | In the combat room | Open |
| Is the `loomer`'s armour the right price on patience? More than three hundred arrows kill it from safety. Hits, damage and defence asked whether a monster too strong for now can be "worn down by patience alone". | Game designer | In the combat room | Open. If arrows are free and time is free, it can. What stops it is 24 Attrition and supplies, which does not exist yet. Widened by prediction (b) beside yardstick 2: the same holds for every kind slower than the party, and Tobin's whole pool kills a Mossback |
| **Pressing at once beats waiting against the `plodder`** (prediction (a) beside yardstick 2): a fight of about 5 to 7 s costing the party 20 to 40 health, because the `hew`'s jolt 70 beats its `footing` 60. | Game designer | In the combat room | Open. Recorded at the cross-document review (ruling R39), with no figure changed on paper; decided 2026-12-12 at the cross-document review, and it stands until the owner overrules it. If the room confirms it, the first knob is the `plodder`'s `footing`, to above 70 |
| **Backing away and shooting is cheap against every kind slower than the party** (prediction (b) beside yardstick 2): Tobin's whole pool, 8 `kindle`s for 176 harm, is more than a Mossback's 160 health. | Game designer, with Hero actions | In the combat room | Open. Recorded at the cross-document review (ruling R39). On 2026-12-12 ruling R92 turned the first knob on paper: `loose` and `hamstring` slow the party by a quarter while the bow is drawn (Hero actions, rules 19 and 31). The margin is smaller and the prediction stands: a party that only backs away and looses still gains 0.41 m/s on a `plodder`, and `kindle` does not slow the feet. The knobs left are `feet` itself, `kindle`'s `feet`, and what 24 Attrition and supplies charges for arrows. Stands until the owner overrules it |
| Do creatures ever fight each other? Every creature is `hostile` in this pass. | Whoever designs 47 and 17 | When each is designed | Open. Creature behaviour asked the same |
| Creatures that fly, swim or climb: none of the first four does. | Whoever writes the next kinds | With the second pass of 12 | Open |
| Does 13 keep creature stats itself and borrow the combining rule, or does Heroes and party hold creature bearers? | Technical director, in an architecture decision record | Before the first story for 13 | Decided 2026-12-12 after the second review (ruling R46); it stands until the owner overrules it. Heroes and party holds creature bearers (its rules 12 and 12a). Creature behaviour makes the two calls: "add creature bearer", with the kind's stat bases from its row here (rule 3), when a creature is made, and "remove bearer", which drops it with every modifier on it, when its body is removed. This system keeps a creature's health (rule 2). How the records are kept in the engine is still for the architecture record |
| The systems index did not list 2, 6, 30, 32 or 40 against this system, nor 8 or 36, found at revision. | Whoever next runs the mapping pass | The next mapping pass | Closed in part on 2026-12-12: the index now lists 2, 6, 8 (soft) and 36 (soft) against this system, and lists this system against 30. Systems 32 and 40 are not written and stay in the index's checklist |
| Every name here is a working name: Needlejaw, Hedge-slinger, Mossback, Fordbeast. | The writer; narrative director | Before any kind is drawn | Open |
| **The road a barring creature stands across has a width** (rule 20): `bar_road_width`, 2.8 m, a little under the `loomer`'s 3.0 m; a kind that `bars` must be wider. It is placed where the clear way is at least its body and less than its body plus `bar_way_slack` (see the Resolution). | Agent team | Revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule. Changed 2026-12-12 after the second review (ruling R45), and the change stands until the owner overrules it: a solid body cannot stand in a way narrower than itself, so `bar_road_width` is now for the check on data only, and a barring creature is placed where the clear way is at least its body and less than its body plus `bar_way_slack` (0.6 m, safe 0.0 to 0.7 m, under the party's width of 0.8 m). The `loomer` bars a clear way of 3.0 m to under 3.6 m. `bar_way_slack` is not Creature behaviour's `bar_gap` |
| **A villain is marked by its own field, `villain`** (rules 1 and 16), and not by `alone`. | Agent team | Revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| **The read tag carries words, then condition marks and the "steadied" pin**, as HUD rule 30 says (rules 18 and 19); the marks come from Conditions, not from this system. | Agent team | Revision | Decided 2026-12-12 at revision after independent review, by the agent team, on the coordinating agent's ruling; the owner may overrule |
| **A broken relation between knobs** resets every knob of this document that it names to its first value, and is reported (Tuning Knobs; Edge Cases). | Agent team | Revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| **Other systems may ask for the living creatures, in order of placement number** (rule 23). | Agent team | Revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| **The feel criteria are run with at least six new players, passing at five in six**, the spoken answers coded by two readers (Game Feel). | Agent team | Revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| Standing is worked from the act with the largest raw harm and from the mean of four blow counts, so a lesser act that slips armour or wards, or a party with one very tough hero, can read lighter than it is. Should the heavy act be the one with the most harm against these heroes, or the mean be capped? | Systems designer | Before a kind with such an act is written | Open. Raised by the independent review; none of the first four kinds shows it |
| **Formula 2's variable for the base of a kind's `might` is `kind_might`** (formula 2). | Coordinating agent | After the second cross-document run | Decided 2026-12-12 after the second cross-document run (ruling R75): `might_base` stays the name of Hits, damage and defence's formula for a hero's might from Brawn, so this document's variable is `kind_might`. No figure changed. Stands until the owner overrules it |
| **No ledge the party can reach should hang over a barring creature** (rule 20). | Coordinating agent | After the second cross-document run | Decided 2026-12-12 after the second cross-document run (ruling R71): advice for whoever lays out a place. If one does, Party movement and camera's rule 14 sends a body that drops onto the creature back toward where it last stood on ground, so the way stays barred (AC-69). Stands until the owner overrules it |
