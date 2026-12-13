# Heroes and Party

> **Status**: Approved
> **Author**: project owner + agents
> **Last Updated**: 2026-12-12
> **Last Verified**: 2026-12-08
> **Implements Pillar**: Pillar 4: Free Feet, Four Committed Hands; Pillar 3: Earned by Finding; the anti-pillar "NOT one avatar with followers: the party the player built is the protagonist"
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) 2026-12-08. Accepted by the authoring agent on the owner's standing instruction of 2026-12-08, "most of these questions you could answer yourself"; the owner has not ruled on the concerns and may ask for a revision. The check was run by the authoring agent against the pillars, as the design skill requires; no separate reviewer has read this document. Concerns: (1) Detailed Design, rule 9, and Edge Cases, "Raising a hero again and again": nothing in this document prices a fall. The cheapest heal raises a hero. Unless 8, 10 or 15 add a cost, this weakens Pillar 2, "Danger Is the Only Gate". (2) Player Fantasy, "Different hands": the difference between callings in a fight is promised by the intent lines of rule 3, which bind nothing. In this document callings differ only in health and mana; Pillar 4 is served here by text and not by a rule until 8, 9 and 18 are written. (3) Detailed Design, rule 4: Aim and Fortune presuppose rolls of chance. If a well-timed blow can miss on a roll, Pillar 4's "timeable act with a price if mistimed" is diluted. The seven attributes also match the genre's best-known set one for one in what they do; the names, scale and numbers are this game's own, and 8, 9, 10 and 11 must give each attribute a job this game's timed combat needs, or the sheet will read as a renamed copy. All three are in Open Questions. Where they stand on 2026-12-12: concern 1 is answered in part (a raised hero recovers for Hero actions' `rise_time` before acting); concern 3's rolls are answered (Hits, damage and defence has no roll to hit, and rule 4 makes Aim "how cleanly"); concern 2 is answered in part, as callings now also differ in their starting spreads and Hits reads those attributes. The concern about the seven attributes' jobs stays open.

## Summary

Heroes and party defines the four heroes the player travels as: a name, a
face, a fixed calling, seven attributes, health and mana. A hero whose
health reaches zero is knocked down and can always be raised; the party is
beaten only when all four are down. It also owns the one rule by which every
bonus and penalty in the game is combined, so that every system that reads
a hero reads the same heroes and the same numbers.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `29 Interface foundation (soft)`

## Overview

Heroes and party holds what the game knows about the four heroes the player
travels as: each hero's name, calling, seven attributes, health and mana, and
whether the hero is standing or knocked down. It also owns the one rule by
which every bonus and penalty in the game (from gear, conditions, skills and
spells) is combined into the numbers other systems use. The player meets it as
four faces along the bottom of the screen and as a hero sheet where every
number can be traced to its causes. Without it, each of the systems that read
hero data would keep its own copy of a hero and its own idea of how a "+3" and
a "+10%" add up.

It is plain data with rules around it. It reads no input, draws nothing and
keeps no clock. It does not decide how hard a blow lands (9 Hits, damage and
defence), what an act costs or when a hero is ready (8 Hero actions), which
skills a calling may learn (18 Skills and masters), how a party is made (19
Party creation) or what defeat costs (15 Rest shrines, defeat and return). It
gives those systems the same heroes, the same numbers and the same arithmetic.

The model is the party role-playing game of the late 1990s: a party of
several heroes, each with a profession fixed at the start, a row of
attributes, a health pool and a magic pool. The shape is the genre's. Every
name, number, calling and rule below is this game's own.

**Where the decisions come from**

| Decision | Source |
|----------|--------|
| Each hero has a calling fixed when the party is made | Owner, 2026-12-08: "I told you it's like might and magic 6" |
| Seven attributes, including one for speed and one for luck | Owner, 2026-12-08: "I want a different set" (no set named). Read by the agent, together with the line above, as the genre's classic seven-attribute shape. Names and jobs chosen by the agent |
| A hero at zero health is knocked down and can always be brought back; no hero is ever lost for good; the party is defeated only when all four are down | Owner, 2026-12-08: "Knocked down, can be brought back" |
| A party of four that is the protagonist; nobody joins or leaves | Concept, anti-pillar "NOT one avatar with followers" |
| Everything else in this document | The agent, after the owner said "most of these questions you could answer yourself". Each is stated as a rule so the owner can overrule it |

Framing: this overview describes both the data and what the player sees of
it. No architecture decision record exists for this system, so none is cited.
Questions of how it is built are marked "becomes an architecture decision" and
left for that step.

## Player Fantasy

**These are my four, and I know each of them by heart.**

The moment: a pack closes in on a forest road. The player does not read a
panel. They glance down at four outlines they have looked at for hours: the
Warden's plate is whole, the Hewer is hurt, the Outrider is fine, the
Scrivener's portrait shows her fallen. From that glance alone they know what
the party can still do. They give her a draught, and then the other three
hold the line for the three seconds before she can act again.

The player engages with this system directly: they chose these four, they
read their state all through play, and they open the sheet to see why a
number is what it is.

What this asks of the design:

- **Four people, not four bars.** A hero is a name, a face and a calling
  before it is a row of numbers. The concept's Fantasy line is "a party of
  four you chose and built", and its anti-pillar says "NOT one avatar with
  followers: the party the player built is the protagonist". So the party is
  always exactly four, nobody joins or leaves, and no hero is ever lost for
  good.
- **Different hands.** Pillar 4 reads "each hero's attack or spell is a
  separate, committed, timeable act". Four acts are only worth timing
  separately if the four heroes differ. Callings and attributes are what make
  the Hewer's one heavy blow and the Outrider's three quick ones different
  decisions.
- **Growth you can point at.** Pillar 3 reads "Power comes mainly from what
  you discover". When a hero's Brawn goes from 18 to 21, the sheet shows the
  one line that did it, and the player remembers where they found it. No
  number on a hero is ever unexplained.
- **Down is a problem to solve, not a punishment to sit through.** A fallen
  hero is a missing pair of hands and a decision about whether to spend
  another hero's act on raising them. That is Pillar 4's "price", paid in
  tempo and supplies and never in a lost character.

In the first room, the raise these lines speak of is Hero actions' rule
24a: a draught chosen from the pause screen for the fallen hero, charged as
a use from a menu to the hero who is up, after which the raised hero's hand
recovers for `rise_time` (decided 2026-12-12 at the cross-document review,
ruling R37; it stands until the owner overrules it). Elsewhere it waits for
22 Items, equipment and inventory and 11 Spells and schools.

Feeling to avoid: a spreadsheet. If the player has to open the sheet during a
fight to learn something the four plates should have told them, this system
or the HUD has failed.

Two other framings were weighed and folded in as supporting points and not as
the lead: "I can see why every number is what it is" (the sheet moment,
Pillar 3) and "down is not gone" (the raise decision, Pillar 4). The lead was
chosen by the authoring agent using the creative director's lens; the owner
has not picked between them.

## Detailed Design

### Core Rules

Words used below:

- A **bearer** is anything that carries stats: one hero, the party as a
  whole, or one creature.
- A **stat** is a named number on a bearer that other systems read.
- A **natural value** is a hero's own value of an attribute, before anything
  is added. A **final value** is what other systems read, after every
  modifier.
- **Refused** means the call answers "no" with a reason and nothing changes.
- **Slot** means a hero's place in the party, 1 to 4.
- **Reported** means written to the game's log with a reason, the hero slot
  or stat concerned and the offending value, and added to a list of reports
  that a test can read. A report is not an announcement (rule 19): no
  listener hears it and no player sees it.

**1. The party is four heroes.** From the moment a party exists it has
exactly four heroes, in slots 1 to 4. The slot order is set when the party is
made and never changes. Slot 1 is the leftmost hero plate and answers to
`hero_pick_1`, and so on to slot 4. Nobody joins, leaves or is replaced. Two
or more heroes may share a calling.

**2. What a hero is.** A hero is this record and nothing more:

| Field | Value | Set when | Changes in play |
|-------|-------|----------|-----------------|
| Slot | 1 to 4 | The party is made | Never |
| Name | Text, 1 to `hero_name_max` characters | The party is made | Never |
| Calling | One calling from rule 3 | The party is made | Never |
| Portrait set | One set of painted faces | The party is made | Never |
| Voice set | One set of voice sounds | The party is made | Never |
| Natural attributes | Seven whole numbers (rule 4) | The party is made | Only upward (rule 5) |
| Health | Whole number, 0 to the hero's `max_health` | Starts full | Rule 8 |
| Mana | Whole number, 0 to the hero's `max_mana` | Starts full | Rule 8 |

Skills, gear, conditions, known spells and readiness to act are not part of
this record. Their own systems keep them against the hero's slot.

The portrait set and the voice set are free choices. Neither is tied to the
calling, so a calling can never be read from a face alone.

**3. Callings.** A calling is a hero's trade. It is chosen when the party is
made and is fixed for good. In this document a calling gives exactly six
things: base health, health per point of Grit, a casting attribute (Wits,
Spirit or none), base mana, mana per point of the casting attribute, and a
starting spread of the seven attributes.

| Calling | Intent, in one line | Base health | Health per Grit | Casting attribute | Base mana | Mana per point |
|---------|---------------------|-------------|-----------------|-------------------|-----------|----------------|
| Warden | Shield and steady arms; stands in front; the most health | 44 | 4 | None | 0 | 0 |
| Hewer | The heaviest single blows and the longest wind-ups | 36 | 4 | None | 0 | 0 |
| Outrider | Light, quick arms; ready again soonest | 30 | 3 | None | 0 | 0 |
| Wayfarer | A little of everything: fair arms and a small store of mana | 28 | 3 | Wits | 6 | 1 |
| Tender | Keeps the party on its feet; a large store of mana | 24 | 3 | Spirit | 10 | 2 |
| Scrivener | Studied magic; the largest store of mana, the least health | 18 | 2 | Wits | 12 | 3 |

Starting spread of natural attributes. Every row adds up to
`start_attr_total` (84), so no calling starts with more than another:

| Calling | Brawn | Aim | Quickness | Grit | Wits | Spirit | Fortune |
|---------|-------|-----|-----------|------|------|--------|---------|
| Warden | 14 | 12 | 9 | 16 | 9 | 12 | 12 |
| Hewer | 18 | 12 | 10 | 14 | 8 | 10 | 12 |
| Outrider | 11 | 16 | 17 | 11 | 10 | 9 | 10 |
| Wayfarer | 12 | 13 | 12 | 12 | 13 | 10 | 12 |
| Tender | 10 | 10 | 11 | 12 | 11 | 17 | 13 |
| Scrivener | 7 | 11 | 12 | 9 | 18 | 13 | 14 |

- The six numbers and the spread are rules of this document. The intent line
  is direction for 8, 9, 11 and 18; it promises nothing those documents do
  not write.
- Which skills a calling may learn, and how far, belongs to 18. Whether the
  player may move points around the spread when making a party belongs to 19.
- A calling never changes, and nothing in this document upgrades one. If 18
  wants a calling to earn a higher rank, it adds that as its own data.
- The six names are working names. All calling data lives in a data file.
- The roster is six. Adding or removing a calling is a change to this
  document.

**4. The seven attributes.** Every hero has the same seven:

| Attribute | What it means | Read by |
|-----------|---------------|---------|
| Brawn | How hard a weapon blow lands | 9 |
| Aim | How cleanly a blow or a shot lands: it leans the hero's strikes toward a better quality (9's `keenness`). A strike that touches always lands; there is no roll to hit | 9 |
| Quickness | How soon a hero is ready again after acting; how well the hero slips a blow | 8, 9 |
| Grit | The size of the health pool; shrugging off harm to the body | 7 (formula 3), 10 |
| Wits | Mana for callings that study their magic; the strength of studied spells | 7 (formula 4), 11 |
| Spirit | Mana for callings whose magic is given, not studied; holding out against harm to the mind | 7 (formula 4), 10, 11 |
| Fortune | A small tilt to any roll of chance that concerns the hero; today only 9's roll for a blow's quality | 9; 10 only through 9's roll |

- Attributes are whole numbers. An ordinary person has `attr_baseline` (10)
  in each.
- A natural value lies between `attr_min` (1) and `attr_natural_max` (50).
- A final value lies between `attr_min` (1) and `attr_final_max` (99).
- Other systems read final values only. Natural values are read by the hero
  sheet and by the save.
- This document fixes what each attribute means. The arithmetic of a blow, a
  recovery or a resisted condition belongs to the system named in the table.
- Quickness may change how soon a hero is ready again. It must never change
  how long a wind-up lasts, because the player times acts by wind-ups they
  have learned (Pillar 4). 8 is bound by this.
- Fortune may only touch a roll that the player can see explained (rule 17).

**5. Natural values only go up.** A natural value changes in one way: a
system calls "raise natural" with a hero, an attribute, a whole amount above
zero and a reason. The value rises by that amount, stopping at
`attr_natural_max`, and the call answers with the amount that was really
added (which may be 0). Nothing in the game lowers a natural value. A
passing loss is a modifier (rule 13) and ends when its source says so.
Expected callers are 18 (a master's teaching), 19 (making the party) and 23
(a thing found in the world).

**6. Edge.** A system that turns an attribute into a bonus or a penalty uses
the attribute's **edge** (formula 2) and not its raw value, so that every
attribute pays out on one scale the player can learn: each `attr_step` (4)
points above 10 is one more point of edge. A system that needs the raw value
says why in its own document. This document itself uses raw Grit, Wits and
Spirit in formulas 3 and 4, so that every single point shows on the sheet.

**7. Pools.** A hero has two pools, health and mana. Each has a current
value and a limit. The limits are the stats `max_health` and `max_mana`
(formulas 3 and 4), so modifiers can raise and lower them like any stat.
Both pools are whole numbers. A new hero starts with both pools full.

**8. Changing a pool.** Only this system writes a pool. Every other system
goes through one of three calls:

- **Change health** (hero, amount, reason) and **change mana** (hero,
  amount, reason). The amount is a whole number and not zero: above zero
  adds, below zero takes away. The result is held between 0 and the limit.
  The call answers with the amount that was really applied (formula 6).
  "Change health" also answers whether the hero went Down: "yes" only when
  the hero was Standing before this call and has 0 health after it.
- **Spend mana** (hero, cost). The cost is a whole number, 0 or more; any
  other cost is refused. If the hero is standing and has at least `cost`
  mana, the mana is taken and the answer is "yes". Otherwise the call is
  refused and nothing is taken. There is no part payment. A cost of 0
  always answers "yes" for a standing hero.
- While the party is Building or there is no party, all three calls are
  refused. A pool in the building step comes only from the record of rule
  2 (rule 20).

The reason is a short word from the caller ("blow", "poison", "spell",
"item", "rest"). This system passes it on in its announcements and does not
act on it. Amounts arrive already worked out and already whole: the system
that causes the change owns its arithmetic and its rounding. An amount that
is not whole is refused.

**9. Standing and Down.** A hero with health above 0 is **Standing**. A hero
with health 0 is **Down**. There is no separate flag: the state is read from
health, so the two can never disagree.

- A Down hero keeps name, calling, attributes, mana and every modifier.
  "Change mana" works on a Down hero as on a Standing one; "spend mana" is
  refused.
- A Down hero cannot be harmed further: a change below zero applies 0.
- Any change to health above zero raises a Down hero, who then stands with
  exactly the health that was applied.
- There is no timer on being Down, and no worse state after it. No hero dies,
  leaves or is lost.
- What a Down hero cannot do belongs to the systems concerned: 8 (cannot
  act, and how soon a raised hero is ready), 9 (is not chosen to take a
  blow), 10 (what happens to that hero's conditions).

**10. The party is down.** At the end of any frame in which at least one
hero went Down, this system counts the heroes still Standing. If there are
none, the party is down, and that is announced once. The check is made at
the end of the frame, not at the moment of the last fall, so that a heal
and a killing blow landing in the same frame give the same result whichever
is worked out first. A frame here is a drawn frame of the game, not a step
of the world clock, so the check is also made while the world is stopped
(rule 18), at the end of the frame, after every call made in that frame has
finished. The party stays down until a hero stands again. This
system does nothing else about it: what defeat is, costs and looks like
belongs to 15. Until 15 is written, Game flow's stand-in Defeat hears
"party down" in the combat room (`design/gdd/game-flow.md`, rule 11b).

**11. Health bands.** For faces, plates and warnings, a hero's health is
sorted into one of four bands (formula 5): **Whole**, **Hurt** (at or below
`hurt_pct`, 50% of the limit), **Grave** (at or below `grave_pct`, 25%) and
**Down**. A change of band is announced. Bands are for presentation. A
system that wants a rule to depend on a band says so in its own document.

**12. Stats and bearers.** Every stat is listed in one catalogue with these
fields: a name, the kind of bearer it belongs to (hero, party or creature),
how its base is found, a lowest and a highest value, a step (whole numbers
or hundredths), a tier, and the system that owns it.

- An entry is known by its name together with its kind of bearer. The same
  name may be entered once for heroes, once for the party and once for
  creatures, and each entry has its own base, limits, tier and owner (for
  example the hero `max_health` here and the creature `max_health` of 13).
  A second entry with the same name for the same kind of bearer is refused.

- This system owns nine stats, all on heroes: the seven attributes (tier 0;
  the base is the natural value) and `max_health` and `max_mana` (tier 1;
  the bases are formulas 3 and 4).
- Other systems add their own stats while the game starts up, for example a
  hero's readiness time (8), defence (9) or the party's walking speed (2).
  After start-up the catalogue is closed.
- Tiers keep the arithmetic from going in circles. Tier 0 is the
  attributes, tier 1 the two limits, tier 2 every other hero or creature
  stat, tier 3 the party's stats. A stat's base may read only final values
  from lower tiers. A stat that breaks this is refused at start-up, with a
  report that names it.
- While a party exists its bearers are the four heroes, the party itself,
  and every creature bearer made by "add creature bearer" and not yet
  removed (rule 12a). A source that sits on one hero but should slow the
  whole party puts its modifier on the party's stat.
- The catalogue and the combining rule (rules 13 to 17) serve all three
  kinds of bearer, so that a condition from 10 works the same way on a hero
  and on a creature. This system holds each creature bearer and works out
  its final values. The base of each creature stat comes from the kind's
  row in 13's roster (13, rule 3). A creature's health, its hurt state and
  its death stay 13's (13, rules 2 to 7).

**12a. Creature bearers.** Two calls make and drop a creature bearer.
Creature behaviour (12) makes both: the first when a creature is made, the
second when its body is removed.

- **Add creature bearer** (stat bases). The caller gives the base of each
  creature stat in the catalogue, as the creature's kind's row in 13's
  roster gives them (13, rule 3). The call gives back a new bearer, which
  stands for that one creature until it is removed. Its final values are
  worked out at once. Nothing is announced.
- **Remove bearer** (bearer). The creature bearer is dropped with every
  modifier on it, whichever source added them. Nothing is announced. After
  that, any call that names the removed bearer is refused. Given a hero or
  the party, the call is refused with the reason "not a creature bearer".
- For a creature bearer only "stat changed" is announced (rule 19), and it
  carries that bearer. It is announced in every state of the party, No
  party and Building included.
- Every call about health, mana, Down, standing or restoring is for heroes:
  "change health", "change mana", "spend mana", "restore hero" and the
  question whether a hero is Standing or Down. Given a creature bearer,
  such a call is refused with the reason "creature bearer", and nothing
  changes.
- `max_modifiers_per_bearer` (rule 13) holds for each creature bearer on
  its own.
- Both calls, and every call that names a creature bearer, are accepted in
  every state of the party: No party, Building and Live. Only the calls
  about heroes are refused while there is no party. So a place may make its
  creatures before, during or after the party is built (decided 2026-12-12
  after the second cross-document run, ruling R68).

**13. Modifiers.** A modifier is one bonus or penalty on one stat of one
bearer. Any system may add one. It carries:

| Field | Meaning |
|-------|---------|
| Bearer | Which hero, the party, or which creature |
| Stat | A stat from the catalogue that this kind of bearer has |
| Kind | **Flat** (points added or taken) or **percent** (per cent added or taken) |
| Value | Flat: `flat_limit_low` to `flat_limit_high` (-999 to 999), given in the stat's step (whole numbers, or hundredths for a stat of step 0.01). Percent: `pct_limit_low` to `pct_limit_high` (-100 to 500), whole numbers only. Never 0 |
| Source | The system that added it and which of that system's things it comes from (this ring, that condition) |
| Stack key | Optional. A word shared by modifiers that must not pile up (rule 15) |
| Label | The words the hero sheet shows for it |

- A modifier lasts until its source takes it away. It has no duration here.
- One source may hold only one modifier of each kind on each stat of each
  bearer. Adding it again replaces the value instead of adding a second.
- A source can take away one modifier, or all of its modifiers at once.
- A source can give several changes in one call, as a list, taken whole or
  refused whole (rule 16).
- Refused: a stat that is not in the catalogue or that the bearer does not
  have; a value of 0, outside the limits, not a number, or not in its
  domain (a flat value not in the stat's step, a percent that is not
  whole); and any modifier
  beyond `max_modifiers_per_bearer` (128) on one bearer.
- There are two kinds and no others. No modifier sets a stat to a fixed
  value, and none multiplies another modifier. A new kind is a change to
  this document.

**14. How modifiers combine.** A stat's final value is always worked out the
same way (formula 1): add every counted flat modifier to the base; multiply
by one plus the sum of every counted percent modifier (a multiplier below
zero counts as zero); round once to the stat's step; hold the result between
the stat's lowest and highest value. Percent modifiers are added to each other
and never multiplied with each other, so the order in which they arrived
can never matter.

**15. Stack keys.** A modifier with no stack key always counts. Among
modifiers on the same bearer, the same stat and the same kind that share a
stack key, only the largest bonus and the largest penalty count; the rest
are kept but ignored until those are gone. Whoever writes the data chooses
the key: two rings stack because they have no key, and the same blessing
cast twice does not because both casts share one.

**16. When values change.** A final value is worked out again the moment a
natural value, a base or a modifier changes, lower tiers first. Readers
never see a stale number.

- A source may make several changes as one by giving them in one call, as
  a list: modifiers to add, replace or take away, in any mix. There is no
  group to open or close, so nothing nests and nothing can be left open.
- The list is taken whole or refused whole. Each change is judged against
  the state that the changes before it in the list leave, so a list that
  takes one modifier away and adds another fits where the bearer is at
  `max_modifiers_per_bearer`. If any change would be refused (rule 13),
  none is made, and the refusal names the first change in the list that
  failed. (Ruling R91.)
- When the whole list is in, final values are worked out once, lower tiers
  first, pools are cut once, and each announcement is made once for each
  stat that ended different from how it began. A stat that changed and
  changed back is not announced. (Ruling R86.)
- When a limit falls below the pool's current value, the pool is cut to the
  limit. Because `max_health` is never below 1, this can never put a
  Standing hero Down.
- When a limit rises, the pool stays where it is. Putting a ring on never
  heals.

**17. Nothing is hidden.** For any stat of any bearer, this system can list
the base, every modifier with its label, value and source, whether each one
counts or is ignored under rule 15, and the final value. The hero sheet (32)
shows this list. No modifier may be added without a label.

**18. No clock of its own.** This system measures no time. Anything timed
that touches a hero (a condition wearing off, a blessing ending) is timed by
the system that added it, on Game flow's world clock
(`design/gdd/game-flow.md`, rule 5). Pools may be changed while the world is
stopped, for example by an item used from a menu; what such an act costs is
8's to say.

**19. Announcements.** This system tells whoever listens:

| Announcement | Carries |
|--------------|---------|
| Party ready | Nothing. Sent when building ends (rule 20) |
| Attribute raised | Hero, attribute, old and new natural value, reason |
| Stat changed | Bearer, stat, old and new final value |
| Health changed | Hero, old and new health, amount applied, reason |
| Mana changed | Hero, old and new mana, amount applied, reason |
| Band changed | Hero, old and new band |
| Hero down | Hero, reason |
| Hero raised | Hero, reason |
| Party down | Nothing |

- Nothing is announced when nothing changed (an applied amount of 0, or a
  final value that came out the same).
- For a creature bearer only "stat changed" is announced (rule 12a).
- One change announces in a fixed order: attribute raised, then stat
  changed (lowest tier first), then health or mana changed, then band
  changed, then hero down or hero raised. Party down comes at the end of
  the frame (rule 10).
- A listener may answer an announcement with a call of its own. That call
  waits until the change in hand has finished and announced, and then runs.
  Calls made this way run in the order they were made.

**20. Building, saving and loading.** A party is made in a building step,
both when the player makes a new one and when a save is loaded.

- While building, records are filled in and sources add their modifiers
  (gear from what is worn, conditions from what was saved). Nothing is
  announced about the heroes or the party, and no pool is cut. A change to
  a creature bearer is still announced with "stat changed" (rule 12a).
- When building ends, every final value is worked out, each pool is held
  to its limit once, a pool that was never set is filled, and "party
  ready" is announced.
- The save holds the record of rule 2 for each hero and nothing else from
  this system. Final values and modifiers are not saved; they are rebuilt.
- A save that names a calling the data no longer has cannot be built. The
  build is refused with that reason, and 27 decides what the player sees.
- A saved condition whose modifiers are refused when it is put back does
  not stop the build: Conditions drops it and reports it (its rule 25;
  ruling R99).
- In the combat room, the room's launch and Game flow's "Try again" (its
  rule 11b) each make the first party of rule 22 in this step. On "Try
  again" the party goes Live, No party, Building, Live, as a save loaded
  during play does, so every hero starts the attempt Standing with full
  health and mana and no modifier but those the building step adds
  (ruling R69).

**21. Restoring.** "Restore hero" fills one hero's health and mana to their
limits, which also raises a Down hero. "Restore party" does it for all
four. They exist for 15 (rest and return). Game flow's stand-in Defeat in
the combat room does not call "restore party": its "Try again" builds the
party anew, with the building step of rule 20 and the first party of rule
22, as the room is loaded again (`design/gdd/game-flow.md`, rule 11b;
decided 2026-12-12 after the second cross-document run, ruling R69). They
take away no modifier: what rest does to conditions is 10's and 15's.

**22. The first party.** Until 19 exists (it is an Alpha system), the game
starts with this party, each hero at the calling's starting spread:

| Slot | Working name | Calling | Health | Mana |
|------|--------------|---------|--------|------|
| 1 | Aldith | Warden | 108 | 0 |
| 2 | Corm | Hewer | 92 | 0 |
| 3 | Wenna | Outrider | 63 | 0 |
| 4 | Tobin | Scrivener | 36 | 66 |

Three heroes act with arms at three different tempos and one casts, which
is what the combat room needs in order to test Pillar 4. The names are
placeholders for the writer.

### States and Transitions

**The party**

| State | Meaning | Entered from | Left for |
|-------|---------|--------------|----------|
| No party | No game is in progress (start-up, the title screen). There are no heroes; creature bearers may exist (rule 12a). Every call about heroes or the party except "begin building" is refused. "Add creature bearer", "remove bearer" and every call that names a creature bearer are accepted (ruling R68) | Start-up; Live, when the game returns to the title, or when the combat room's "Try again" builds the party anew (rule 20) | Building |
| Building | Records are being filled and sources are adding modifiers (rule 20). Nothing is announced about the heroes or the party; no pool is cut. A change to a creature bearer is announced with "stat changed", as in every state (rule 12a). "Raise natural" is accepted (19 uses it while making a party) and announces nothing. The three pool calls, "restore hero" and "restore party" are refused, because a pool in this step comes only from the record (rules 8 and 20) | No party | Live, when building ends; No party, when the build is refused |
| Live | Normal play. Every rule applies | Building | No party |

Loading a save during play goes Live, No party, Building, Live, and so does
the combat room's "Try again" (rule 20). There is no
step from Live straight to Building, so two parties never exist at once.

**One hero**

| State | Condition | Leaves when | Goes to |
|-------|-----------|-------------|---------|
| Standing | Health above 0. The band is Whole, Hurt or Grave | A change takes health to 0 | Down |
| Down | Health is 0 | A change to health above zero is applied, or the hero or party is restored | Standing |

Every other attempt changes nothing: harm to a Down hero applies 0, and a
Standing hero stays Standing under any change that leaves health above 0. A
falling limit cannot cause Standing to Down (rule 16).

**The party-down mark**

| State | Condition | Leaves when |
|-------|-----------|-------------|
| Up | At the end of the last frame checked, at least one hero stood | A frame ends with a fall in it and nobody Standing: "party down" is announced once |
| Down | Nobody stood at that check | Any hero is raised. Nothing is announced by this system; "hero raised" already was |

The mark is Up when building ends, whatever the save held, and is checked
once at that moment (see Edge Cases).

### Interactions with Other Systems

This system depends on one other, softly: 29 Interface foundation. The
table lists what each system that reads it sends in and takes out. "Rule"
is the rule above that the join rests on. Systems marked * are not listed
against this one in the systems index today; they wait for its next
mapping pass (see Dependencies).

| System | Sends in | Takes out | Rule |
|--------|----------|-----------|------|
| 1 Input and bindings | Nothing | The four slots: one `hero_pick` action for each | 1 |
| 2 Party movement and camera | Adds the party's walking-speed stat at start-up | Its final value; "stat changed" | 12, 16 |
| 6 Game flow | In the combat room only, from its stand-in Defeat (its rule 11b): the building step of the first party, as a task of the Loading that "Try again" asks for (ruling R69) | "Party down" | 10, 20, 22 |
| 8 Hero actions | Spend mana; adds one hero stat, `haste`; in the combat room, change health for a draught (its rule 24a) | Standing or Down; Quickness; "hero down", "hero raised"; health limits | 8, 9, 12 |
| 9 Hits, damage and defence | Change health, with the harm already worked out; adds its own stats | Brawn, Aim, Quickness, Fortune as edge; who is Standing | 6, 8, 9 |
| 10 Conditions | Adds and removes modifiers; adds two stats, `hold_body` and `hold_mind`; takes mana in ticks (harm over time goes through 9) | Grit and Spirit as edge; "hero down", "hero raised"; the building step | 8, 12 to 16, 18, 20 |
| 11 Spells and schools | Modifiers from lasting spells; healing through change health | Wits, Spirit as edge; a calling's casting attribute | 3, 8, 13 |
| 12 Creature behaviour | Adds one creature stat, `move_speed`, at start-up; "add creature bearer" when a creature is made, with the kind's stat bases; "remove bearer" when its body is removed | The creature bearer; the combining rule, used for that stat; "stat changed" | 12, 12a, 13 to 16 |
| 13 Creature roster and threat reading | Adds the creature stat `max_health` at start-up; each kind's stat bases, in its roster row (its rule 3), which 12 passes to "add creature bearer" | The combining rule, used for creatures; heroes' limits, to judge threat | 12, 12a, 13 to 16 |
| 15 Rest shrines, defeat and return | Restore hero, restore party | "Party down" | 10, 21 |
| 18 Skills and masters | Raise natural; modifiers from skills | A hero's calling; natural values | 3, 5, 13 |
| 19 Party creation | Begins and ends building for a new party | Calling data, starting spreads, limits | 2, 3, 20 |
| 22 Items, equipment and inventory | Modifiers from worn gear; pool changes from things used | Final values, to show what a thing would change | 8, 13, 17 |
| 23 Placed rewards and loot * | Raise natural | The amount really added | 5 |
| 24 Attrition and supplies | Pool changes; modifiers | Pools | 8, 13 |
| 25 Trade and services | Restore hero, or pool changes, as paid services | Pools and limits, to price a service | 8, 21 |
| 27 Save and load * | Begins and ends building from a save | The record of rule 2 for each hero | 20 |
| 30 HUD | Nothing | Every announcement; pools, limits, bands, names | 11, 19 |
| 31 Combat presentation and feedback | Nothing | Announcements, with their reasons; each hero's slot and voice set; the party's size | 19 |
| 32 Hero menus | Nothing | Records; the breakdown of any stat | 17 |
| 36 Sound playback and mix | Nothing | A hero's slot; `party_size` | 1 |

Who owns each join: this system owns the calls, the catalogue, the
combining rule and the announcements. The system that sends something in
owns its amounts, its timing and its reasons. A system that adds a stat owns
that stat's base, limits and meaning.

The pairings with the written documents of 2, 8, 9, 10, 12, 13, 30, 31 and
36 were checked on 2026-12-12 at revision after independent review. Three
seams were found and closed here: the catalogue key (rule 12), the "went
Down" answer of "change health" (rule 8) and the meaning of Aim (rule 4).
Input and bindings names four hero picks, which matches four slots, and
depends on this one softly for that. Game flow gives world systems one
clock, which rule 18 passes on to the sources of timed modifiers, and
depends on this one softly for its stand-in Defeat in the combat room (its
rule 11b).

## Formulas

Every number marked "data file" is a tuning knob and a starting value. None
has been tried in play, because nothing is built yet. The health and mana
numbers in particular wait on creature damage (9 and 13) and spell costs
(11).

### 1. The final value of a stat

The stat_final formula is defined as:

`stat_final = clamp(round_step((base + flat_total) * max(0, 1 + pct_total / 100)), stat_min, stat_max)`

where `round_step(x) = floor(x / step + 0.5) * step`.

A stat with step 0.01 is held and worked out as a whole number of
hundredths (5.00 is held as 500), so a true half-step is always rounded up
and never lost to the inexactness of fractions.

The product is worked out in whole numbers too. Flat values are in the
stat's step and percent values are whole (rule 13), so `(base + flat_total)`,
counted in steps, is multiplied by `max(0, 100 + pct_total)`, and the result
is divided by 100 with a half rounded up. This is the same as `round_step`
above, with no fraction on the way. Example: (18 + 3) × 90 = 1,890, and
1,890 / 100 = 18.9, which rounds to 19. For a speed of 5.00 (500
hundredths) with +30%: 500 × 130 = 65,000, and 65,000 / 100 = 650, so 6.50.
For a whole stat of 35 with +30%: 35 × 130 = 4,550, and 4,550 / 100 = 45.5,
a true half step, which rounds up to 46.

**Variables:**

| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| base | float | The stat's own range; 1 to 50 for an attribute | calculated | The natural value (attributes) or the stat's base formula (formulas 3 and 4, or another system's) |
| flat_total | float | In play about -20 to 40; at the limits -127,872 to 127,872 | calculated | Sum of the counted flat modifiers (rules 13 and 15) |
| pct_total | float | In play about -50 to 100; at the limits -12,800 to 64,000 | calculated | Sum of the counted percent modifiers |
| stat_min, stat_max | float | Per stat: 1 and 99 for an attribute | data file | The lowest and highest value the stat may take |
| step | float | 1 or 0.01 | data file | Whole numbers, or hundredths for stats such as speeds |

**Output Range:** `stat_min` to `stat_max`, always. No input can take the
result outside it.

**Example:** Corm the Hewer has natural Brawn 18. He wears a ring of +3
Brawn (flat, no stack key). Two heroes have cast the same blessing on him,
+10% and +15% Brawn with one shared stack key, so only +15% counts. A
weakening condition gives -25% Brawn. `flat_total` = 3; `pct_total` = 15 - 25
= -10. (18 + 3) * (1 - 0.10) = 18.9, which rounds to **19**.

**At the boundaries:**

- No modifiers: the result is the base, rounded and held in range.
- `pct_total` = -100: the multiplier is 0, the product is 0, and the result
  is `stat_min` (1 for an attribute).
- `pct_total` = -250: the multiplier would be -1.5 and is held at 0. Without
  that hold a negative `base + flat_total` would come out positive.
- `base + flat_total` below zero (base 5, flat -9): the product is zero or
  less and the result is `stat_min`.
- Everything at its highest: far above `stat_max`, so the result is
  `stat_max`.
- A base of 0 (the mana limit of a calling that does not cast): a percent
  modifier does nothing; a flat modifier still adds.
- Exactly half a step (18.5) rounds up (19).

**Why it is built this way:**

- Flats come before percents so that "+10%" always means ten per cent more
  of what the sheet shows, gear included.
- Percents are added together so that order never matters and the player
  can check the sum in their head.
- The price of adding is that two -50% penalties make -100%. Whoever writes
  data must know this: a single percent penalty should stay at -30% or
  milder, and a penalty that must not pile up gets a stack key.
- A percent bonus on an attribute and another on a limit that the attribute
  feeds both apply, one tier after the other. That small compounding is
  intended. Nothing feeds back from a higher tier to a lower one, so there is
  no loop.

### 2. Edge

The edge formula is defined as:

`edge = floor((attribute_final - attr_baseline) / attr_step)`

**Variables:**

| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| attribute_final | int | 1 to 99 | calculated | The final value of one attribute (formula 1) |
| attr_baseline | int | 10 (safe 8 to 12) | data file | The value of an ordinary person; edge 0 starts here |
| attr_step | int | 4 (safe 2 to 6; never below 1) | data file | Points of attribute per point of edge |

**Output Range:** -3 to 22 at the limits of an attribute. -3 to 10 for
natural values with no modifiers. -1 to 2 for the starting spreads of rule 3.

**Example:** Brawn 19 gives floor(9 / 4) = **2**. Aim 9 gives floor(-1 / 4) =
**-1**.

| Final value | 1 | 2 to 5 | 6 to 9 | 10 to 13 | 14 to 17 | 18 to 21 | 50 to 53 | 98 to 99 |
|-------------|---|--------|--------|----------|----------|----------|----------|----------|
| Edge | -3 | -2 | -1 | 0 | 1 | 2 | 10 | 22 |

**At the boundaries:** 1 gives -3. 10 and 13 both give 0. 14 gives 1. 99
gives 22. An `attr_step` of 0 would divide by zero, so the data loader
refuses a step below 1.

**Why it is built this way:** the rounding is always downward (floor), not
toward zero, so that every band is the same width. Rounding toward zero
would make the band for edge 0 run from 7 to 13, nearly twice as wide as
its neighbours. A straight line was chosen over a curve because the top end
is already held by the natural cap of 50, and because "every four points"
can be learned once and trusted. What one point of edge is worth is for
each reading system to say.

### 3. The base of the health limit

The max_health_base formula is defined as:

`max_health_base = base_health + grit_final * health_per_grit`

**Variables:**

| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| base_health | int | 18 to 44 across the roster (safe 10 to 80) | data file | From the hero's calling (rule 3) |
| grit_final | int | 1 to 99 | calculated | The hero's final Grit (formula 1) |
| health_per_grit | int | 2 to 4 across the roster (safe 1 to 6) | data file | From the hero's calling |

The stat `max_health` is then formula 1 with this base, `stat_min` 1,
`stat_max` `pool_limit_cap` (999) and whole-number steps.

**Output Range:** 20 (Scrivener, Grit 1) to 440 (Warden, Grit 99) before
modifiers. 36 to 108 for the starting spreads.

**Example:** Aldith the Warden has Grit 16: 44 + 16 * 4 = **108**. With a
ring of +2 Grit her Grit is 18 and her limit 44 + 18 * 4 = 116. Her health
stays where it was (rule 16).

**At the boundaries:** Grit 1 gives the calling's base plus one step, never
0. Modifiers on `max_health` that would take it below 1 leave it at 1, so a
Standing hero can always hold at least 1 health. Above 999 it is 999.

**Why these values:** a straight line, so that every point of Grit shows on
the sheet as 2 to 4 health. At the start the sturdiest hero has three times
the health of the frailest (108 against 36). That gap is wide on purpose:
it is what makes "who stands in front" matter. Three figures at most keeps
the number readable on the hero sheet; the plates show no number (30).

### 4. The base of the mana limit

The max_mana_base formula is defined as:

`max_mana_base = base_mana + casting_final * mana_per_point`

For a calling whose casting attribute is None, `max_mana_base` is 0.

**Variables:**

| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| base_mana | int | 0 to 12 across the roster (safe 0 to 40) | data file | From the hero's calling |
| casting_final | int | 1 to 99 | calculated | The final value of the calling's casting attribute, Wits or Spirit |
| mana_per_point | int | 0 to 3 across the roster (safe 0 to 5) | data file | From the hero's calling |

The stat `max_mana` is then formula 1 with this base, `stat_min` 0,
`stat_max` `pool_limit_cap` (999) and whole-number steps.

**Output Range:** 0 for a calling that does not cast. Wayfarer 7 to 105,
Tender 12 to 208, Scrivener 15 to 309, before modifiers. 19, 44 and 66 for
their starting spreads.

**Example:** Tobin the Scrivener has Wits 18: 12 + 18 * 3 = **66**.

**At the boundaries:** casting attribute 1 gives the base plus one step. A
calling that does not cast has 0; a flat modifier on `max_mana` can still
give such a hero a pool, and what that hero may then cast is 11's and 18's
to say.

**Why these values:** the casting attribute is by far the larger part of
the pool, so raising Wits or Spirit is felt. What the numbers are worth
depends on what a spell costs, which 11 sets; they will move when it does.

### 5. The health band

The health_band formula is defined as:

`health_band = Down if health = 0; else Grave if health * 100 <= max_health * grave_pct; else Hurt if health * 100 <= max_health * hurt_pct; else Whole`

**Variables:**

| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| health | int | 0 to 999 | calculated | The hero's current health |
| max_health | int | 1 to 999 | calculated | The hero's health limit |
| grave_pct | int | 25 (safe 10 to 40) | data file | At or below this share of the limit the hero is Grave |
| hurt_pct | int | 50 (safe 40 to 75) | data file | At or below this share the hero is Hurt. Must be above `grave_pct` |

**Output Range:** exactly one of Whole, Hurt, Grave, Down.

**Example:** Aldith's limit is 108. At 55 she is Whole (5,500 is above
5,400). At 54 she is **Hurt**. At 27 she is **Grave** (2,700 is not above
2,700). At 0 she is Down.

**At the boundaries:** with a limit of 1, health 1 is Whole. With a limit of
2 or 3, health 1 is Hurt and no value is Grave; a pool that small simply has
no Grave band. Only whole numbers are compared, so nothing drifts. Data in
which `grave_pct` is not below `hurt_pct` is refused when it is loaded.

### 6. The amount applied to a pool

The applied formula is defined as:

`applied = clamp(pool + amount, 0, pool_limit) - pool`

**Variables:**

| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| pool | int | 0 to `pool_limit` | calculated | Current health or mana |
| amount | int | Any whole number except 0 | calculated | Sent by the calling system; above zero adds |
| pool_limit | int | 1 to 999 (health), 0 to 999 (mana) | calculated | `max_health` or `max_mana` |

**Output Range:** from `-pool` to `pool_limit - pool`. The pool afterwards
is `pool + applied`. For health the call also answers `went_down`, which is
"yes" exactly when `pool > 0` and `pool + applied = 0` (rule 8).

**Example:** health 30 of 108, healed by 100: applied is **78**. Health 30,
harmed by 45: applied is **-30**, health is 0, the hero is Down and
`went_down` is "yes". The 15 points left over are gone.

**At the boundaries:** an amount of 0 is refused. A full pool that is added
to applies 0, and nothing is announced. A Down hero who is harmed applies
0 and `went_down` is "no". A mana pool whose limit is 0 applies 0 to every change.

## Edge Cases

**Health, mana and falling**

- **If a blow would take more health than the hero has**: health becomes 0,
  the rest of the blow is discarded, and the hero is Down. Health is never
  below 0.
- **If a Down hero is harmed**: 0 is applied and nothing is announced.
- **If a Down hero is healed by 1**: the hero stands with 1 health. No heal
  is too small to raise.
- **If a heal and a blow reach the same hero in one frame**: they are worked
  in the order the calls arrive, and each is announced. The hero may fall
  and be raised within one frame. Rule 10 looks only at where things stand
  when the frame ends.
- **If all four heroes fall in one frame and one is raised before it ends**:
  the party is not down, and "party down" is not announced.
- **If the party is down and a hero is then raised**: the mark returns to
  Up. Nothing extra is announced; "hero raised" already was.
- **If "restore hero" is called on a Standing hero with full pools**:
  nothing changes and nothing is announced.
- **If "spend mana" asks for more than the hero has, or the hero is Down**:
  refused; no mana is taken.
- **If "spend mana" is given a cost below 0 or not whole**: refused; no
  mana changes. A negative cost can never add mana.
- **If a health limit falls below current health** (a ring comes off): health
  is cut to the limit and "health changed" is announced with the reason
  "limit".
- **If modifiers would take `max_health` to 0 or below**: it is 1, and a
  Standing hero keeps at least 1 health. A limit cannot knock a hero down.
- **If a limit changes while the hero is Down**: health stays 0.
- **If a limit rises**: the pool stays where it is. A player cannot heal by
  putting gear on.
- **If gear that raised a limit is taken off and put back**: the health
  that was cut is not given back. Taking it off costs whatever sat above the
  lower limit. 22 and 32 should show this before the player confirms.

**Modifiers**

- **If two modifiers with one stack key have the same value**: the one added
  first counts and the other is ignored. The result is the same either way.
- **If a bonus and a penalty share a stack key**: both count, because the
  largest bonus and the largest penalty of a key each count.
- **If the counted modifier of a stack key is taken away**: the next largest
  with that key counts from that moment.
- **If a source adds the same modifier again**: the new value replaces the
  old. There is never a second copy.
- **If a source goes away without removing its modifiers** (a fault): they
  stay and keep counting. The breakdown of rule 17 names the source, so the
  fault can be found. "Remove bearer" (rule 12a) drops everything on a
  creature bearer.
- **If a call about health, mana, Down, standing or restoring is given a
  creature bearer**: refused with the reason "creature bearer"; nothing
  changes (rule 12a).
- **If a call names a creature bearer that was removed**: refused.
- **If a modifier names a stat the bearer does not have, has a value of 0
  or is outside the limits**: refused, with the reason.
- **If one bearer already holds `max_modifiers_per_bearer` modifiers**: the
  next is refused and reported. In play this means a leak, not a design.
- **If a modifier is added while the party is Building**: it is accepted and
  takes effect when building ends.
- **If a modifier is added while there is no party**: refused for a hero.
  One added to a creature bearer is accepted, as every call about creature
  bearers is in every state (rule 12a; ruling R68).
- **If a percent modifier sits on a stat whose base and flats come to 0**:
  it does nothing.
- **If an attribute's final value changes**: the limits it feeds are worked
  out again in the same change. "Stat changed" is announced for each stat
  that really changed, lower tier first, then any cut to a pool.

**Attributes**

- **If "raise natural" is called at the cap**: 0 is added, nothing is
  announced, and the caller is told 0, so that it can offer the find to
  another hero instead of wasting it.
- **If "raise natural" would pass the cap**: the value stops at the cap and
  the caller is told the smaller amount.
- **If "raise natural" is given 0, a negative amount or a fraction**:
  refused.
- **If modifiers take an attribute above 99 or below 1**: it is 99 or 1.

**The party and its records**

- **If a call names a slot other than 1 to 4**: refused.
- **If two heroes have the same name, or all four the same calling**:
  allowed. Slots tell heroes apart.
- **If a save holds health or mana above the rebuilt limit** (the data
  changed since it was made): the pool is held to the limit when building
  ends.
- **If a save holds a number outside its range** (a natural value of 0 or
  60, health below 0): the number is brought into range, the correction is
  reported, and building goes on.
- **If a save names a calling that no longer exists, or does not hold
  exactly four heroes**: the build is refused with that reason and the
  state returns to No party.
- **If the first party's data (rule 22) is left with fewer than four heroes**
  once its bad rows are refused: the file is refused and the game does not
  start. The start-up failure screen offers to try again or quit
  (`design/gdd/game-flow.md`, rule 18; ADR-0007; ruling R97).
- **If a build gives a hero no name, or one longer than `hero_name_max`**: a
  new party is refused with that reason. A party from a save is accepted:
  a long name is cut to the limit, an empty one becomes the calling's name,
  and the correction is reported.
- **If a save holds all four heroes at 0 health**: building ends, "party
  ready" is announced, and at the end of that frame "party down" is
  announced.
- **If building is begun while a party is Live**: refused. The party must
  be dropped first.

**Announcements and the catalogue**

- **If a listener answers "hero down" by healing that hero**: the heal runs
  after the fall has finished announcing. The hero is raised, and "hero
  raised" follows "hero down".
- **If calls made by listeners keep causing more calls**: after 64 calls
  that follow from one original change, the rest are dropped and the fault
  is reported. The figure is a guard against a loop and is not for tuning.
- **If two systems add a stat with the same name for the same kind of
  bearer at start-up**: the second is refused and reported. The same name
  for a different kind of bearer is accepted (rule 12).
- **If a system asks for a stat that does not exist**: it is told so. It is
  never given 0 in place of an answer.

**Ways a player might lean on the rules**

- **Swapping gear to heal**: closed by "a rising limit does not fill the
  pool".
- **Raising a hero again and again with the cheapest heal**: allowed by
  this document, and accepted. Each raise costs the act that made it, and a
  raised hero recovers for 8's `rise_time` (3.0 s) before acting, so a fall
  always costs tempo. A minimum health on rising is not added here; whether
  10 or 15 add a lasting cost stays in Open Questions.
- **Leaving a hero Down to keep them safe**: gains nothing here. A Down
  hero adds no hands, and who then takes the blows is 9's rule.
- **Piling up percent bonuses from gear with no stack key**: bounded by the
  stat's highest value. How much gear may give is 22's budget to set.

## Dependencies

"Hard" means the system cannot work without the other. "Soft" means it works
without, but is better with.

This system depends on one system, softly: 29 Interface foundation, for the words of its text keys (the last row of the second table). The systems index lists it (row 7).

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 8 Hero actions | It depends on this | Hard. Reads Standing or Down and Quickness; spends mana; adds its own hero stats. Its document (2026-12-12) adds one stat, `haste`, whose base is Quickness as edge; it shortens a recovery and never a wind-up; a raised hero recovers for `rise_time` (3.0 s) before acting (`design/gdd/hero-actions.md`, rules 12, 16, 22 and 27). |
| 9 Hits, damage and defence | It depends on this | Hard. Changes health; reads attributes as edge; reads who is Standing. Its document (2026-12-10) also reads the health limit for falls, adds six stats to the catalogue, and puts "Starting kit" modifiers on `armour` and `footing` until 22 exists. |
| 10 Conditions | It depends on this | Hard. Adds and removes modifiers; takes mana in ticks. Its document (2026-12-12) also adds two stats to the catalogue, `hold_body` and `hold_mind`, whose bases for a hero come from Grit and Spirit as edge; ends a hero's passing conditions when the hero goes Down; and puts saved conditions back in the building step (`design/gdd/conditions.md`, rules 11, 12, 18, 23 and 25). It rolls nothing, so Fortune reaches it only through 9's roll for a blow's quality. |
| 11 Spells and schools | It depends on this | Hard. Reads the casting attribute and mana; adds modifiers; heals. |
| 13 Creature roster and threat reading | It depends on this | Hard. Uses the combining rule for creatures; adds the creature `max_health` beside the hero one (rule 12); its roster rows give the stat bases of each creature bearer (rule 12a); reads heroes' limits (`design/gdd/creature-roster-and-threat-reading.md`, rule 3). |
| 15 Rest shrines, defeat and return | It depends on this | Hard. Hears "party down"; restores the party. |
| 18 Skills and masters | It depends on this | Hard. Reads callings; raises natural values; adds modifiers. |
| 19 Party creation | It depends on this | Hard. Builds the party from calling data. |
| 22 Items, equipment and inventory | It depends on this | Hard. Adds modifiers from gear; changes pools from things used. |
| 24 Attrition and supplies | It depends on this | Hard. Changes pools; may add modifiers. |
| 25 Trade and services | It depends on this | Soft. Sells restoring; reads pools to price it. |
| 30 HUD | It depends on this | Hard. Shows names, pools, bands and falls from the announcements. |
| 32 Hero menus | It depends on this | Hard. Shows records and the breakdown of every stat. |

These thirteen match the systems index. More relations came out of this
design or its neighbours'. The index lists 1, 2, 6, 12, 29, 31 and 36
(rows 1, 2, 6, 12, 31 and 36 name this system, and row 7 names 29); 23 and
27 wait for its next mapping pass:

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 2 Party movement and camera | It depends on this | Hard for system 2. It adds `party_walk_speed` to the catalogue at start-up (bearer the party, tier 3, base 5.0, lowest 1.5, highest 9.0, step 0.01) and reads its final value; see `design/gdd/party-movement-and-camera.md`, rule 5. The index now lists the dependency. |
| 12 Creature behaviour | It depends on this | Hard. Its document (2026-12-12) adds one stat for creatures to the catalogue, `move_speed`, which Conditions' Hobbled changes (`design/gdd/creature-behaviour.md`, rule 21). Under ruling R46 it also makes and drops each creature bearer with "add creature bearer" and "remove bearer" (rule 12a). |
| 23 Placed rewards and loot | It would depend on this | Soft. Raises natural values when a find grants one. |
| 27 Save and load | It would depend on this | Hard. Saves each hero's record and starts a build from it. |
| 31 Combat presentation and feedback | It depends on this | Hard, as its document found on 2026-12-12: the cues for the bands, a fall and a rise, the cries and the slots all come from this system's announcements (its rules 12, 31 and 35 to 37). |
| 36 Sound playback and mix | It depends on this | Soft, as its document found: slot placement reads a hero's slot and `party_size`, and without it heroes' sounds come from the middle; its rule 20 answers whether the Grave cue repeats (`design/gdd/sound-playback-and-mix.md`). |
| 1 Input and bindings | It depends on this | Soft. There is one `hero_pick` action for each slot of `party_size` (4) (`design/gdd/input-and-bindings.md`, rule 4 and its Dependencies). |
| 6 Game flow | It depends on this | Soft, for its stand-in Defeat in the combat room only, until 15 is written: it hears "party down", and when the player chooses "Try again" it asks for the building step of the first party, as the room's launch does (`design/gdd/game-flow.md`, rule 11b; rules 10, 20 and 22 here). Decided 2026-12-12 at the cross-document review (ruling R36); since the second cross-document run "Try again" builds the party anew and calls no "restore party" (ruling R69). |
| 29 Interface foundation | This depends on it | Soft. This system's names are text keys in the `hero.` and `stat.` groups, which this system owns and Interface foundation's table gives words for (`design/gdd/interface-foundation.md`, rules 31 and 32). |

Obligations on other documents that are not dependencies:

- Every document that turns an attribute into a bonus must use edge
  (formula 2) or say why it does not.
- Every document that adds a modifier must give it a label, say whether it
  has a stack key and say what ends it.
- 8 must not let Quickness change the length of a wind-up (rule 4).
- 9 and 10 should be checked against rules 13 to 16 before 8 is written, as
  the systems index asks for this system's main risk.

Game flow's world clock: this system keeps no time, so it has nothing to
measure by that clock. It passes the obligation to the sources of anything
timed (rule 18).

Of the systems above, 1, 2, 6, 8, 9, 10, 12, 13, 29, 30, 31 and 36 are
written, and each names this one in its own Dependencies. Their pairings were checked
on 2026-12-12 at revision after independent review (see Interactions); the
soft pairings with 1 and 6 were added at the cross-document review of the
same day. The others are not yet written.

## Tuning Knobs

All of these live in data and only the team changes them. None is a player
option.

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|--------------|------------|-------------------|-------------------|
| `attr_baseline` | 10 | 8–12 | Every hero's edge drops; starting heroes carry more penalties. | Every hero's edge rises; penalties become rare. |
| `attr_step` | 4 | 2–6 | A point of attribute matters less; finds that raise an attribute feel weaker. | Edge grows quickly; high attributes run away from low ones. Below 1 is refused. |
| `attr_natural_max` | 50 | 30–70 | Finds keep paying for longer; late heroes pull further ahead of early ones. | Heroes reach the cap early and later finds are wasted. Must not exceed `attr_final_max`; data that sets it higher is refused when it is loaded. |
| `attr_final_max` | 99 | 60–99 | Above 99 the sheet needs a third figure. | Gear and blessings stop mattering for heroes with high natural values. |
| `start_attr_total` | 84 | 70–98 | New heroes start stronger everywhere. | New heroes start with more penalties. Every calling's spread must add up to it. |
| Calling: `base_health` | 18–44 (rule 3) | 10–80 | That calling survives more blows from the start. | That calling can fall to a single blow. |
| Calling: `health_per_grit` | 2–4 (rule 3) | 1–6 | Grit is worth more to that calling; sturdy heroes pull away. | Raising Grit hardly shows. |
| Calling: `base_mana` | 0–12 (rule 3) | 0–40 | More casts before the first rest, whatever the attribute. | The pool depends almost wholly on the casting attribute. |
| Calling: `mana_per_point` | 0–3 (rule 3) | 0–5 | Wits or Spirit is worth more to that calling. | Raising the casting attribute hardly shows. |
| `pool_limit_cap` | 999 | 500–999 | Above 999 the hero sheet needs a fourth figure. | Late heroes hit the cap and health bonuses are wasted. |
| `hurt_pct` | 50 | 40–75 | Faces change earlier; warnings come often and mean less. | The first warning comes late. Must stay above `grave_pct`. |
| `grave_pct` | 25 | 10–40 | The last warning comes with more room to act. | The last warning may come one blow before a fall. |
| `flat_limit_low`, `flat_limit_high` | -999, 999 | Wide by design | Not for tuning; they catch faulty data. | The same. |
| `pct_limit_low`, `pct_limit_high` | -100, 500 | -100 fixed; 200–500 | A single source may multiply a stat further. | Large single bonuses are refused. |
| `max_modifiers_per_bearer` | 128 | 64–256 | A leak is caught later. | Real play could reach the limit; a hero with full gear, skills and conditions is expected to hold under 40. |
| `hero_name_max` | 14 | 8–16 | Names may not fit a plate; the art bible has not fixed plate sizes. | Players cannot use the names they want. |

Also data, though not single numbers: the roster and spreads of rule 3, the
first party of rule 22, and the catalogue entry of each stat (its lowest
and highest value, step and tier).

Knobs that act on each other:

- `attr_baseline` and `attr_step` change every system that reads edge. They
  should not move once 8, 9 and 10 have numbers built on them.
- `attr_natural_max` must not exceed `attr_final_max`, or the data is
  refused when it is loaded.
- `hurt_pct` must stay above `grave_pct`.
- The calling numbers mean nothing alone. Health is worth what creatures
  deal (9, 13) and mana what spells cost (11). Tune them together.
- `start_attr_total` and every spread in rule 3 must agree, or the data is
  refused when it is loaded.

Not knobs: the order of formula 1, the two kinds of modifier, rounding half
a step upward, the lowest attribute value of 1 and the guard of 64 chained
calls.

`systems-designer` lens applied by the authoring agent. No separate
specialist checked these ranges.

## Visual/Audio Requirements

This system draws nothing and plays nothing itself. It is the source of the
events that the hero plates (30), the combat presentation (31) and the hero
sheet (32) must show. The table says what each event needs; those systems
decide exactly how. Sizes and timings are theirs.

| Event | Visual Feedback | Audio Feedback | Priority |
|-------|----------------|---------------|----------|
| Health lost | The health bar shortens in the same frame. The plate reacts as a whole (the portrait swaps to its "hurt" picture for a moment), so the hit is seen without looking at the bar | The hero's voice set, "hurt". The sound of the blow itself is 31's | High |
| Band becomes Hurt | A lasting change to the plate carried by shape: the art bible's "harmed is notched" | One short cue on entering the band | High |
| Band becomes Grave | A stronger lasting change by shape, clearly different from Hurt at a glance | One cue on entering, distinct from the Hurt cue. Whether it repeats is 36's and 31's choice. Decided 2026-12-12: it does not repeat, on its own (Sound's rule 20) or at a blow (31's rule 35) | High |
| Hero down | The portrait swaps to its "down" picture and stays. The plate's action shape reads as spent (hollow). The plate must not disappear or change place | The hero's voice set, "fall", and a cue no creature sound can be mistaken for | Highest |
| Hero raised | The portrait returns to "rest"; the plate is whole again in the same frame | The hero's voice set, "rise", and a cue | High |
| Party down | Nothing from this system. Defeat is staged by 15 | The same | Highest |
| Health gained | The bar lengthens in the same frame | A soft cue; the sound of the spell or item is its owner's | Medium |
| Mana spent or gained | The mana bar changes in the same frame | None from this system | Low |
| Attribute raised for good | On the sheet the attribute shows its new value with a mark until the sheet is closed. Outside the sheet, a line of text names hero, attribute and amount | A small reward cue | Medium |
| A stat changed by a modifier | On the sheet, a value that differs from its natural value carries a mark by shape (raised or lowered). Nothing on the plates; conditions show themselves through 10 and 30 | None | Low |

Nothing in this table may be shown by colour alone.

**Style constraints**

- A hero is told from the others by slot and by the outline of the
  portrait, never by a colour. So no calling has a colour either. If a
  calling is marked on a plate or a sheet, the mark is a shape.
- Portraits change by swapping whole painted pictures. Nothing in a face is
  animated. A portrait set has eleven pictures: rest and its four idle
  variants (`rest_left`, `rest_right`, `rest_blink`, `rest_shift`), acting,
  hurt, ailing, addled, battered and down (ruling R82). Which picture shows
  when is the HUD's (`design/gdd/hud.md`, rules 11 and 11a). Grave is shown
  by the plate and, as proposed by the coordinating agent and not yet seen
  by the owner, by the battered picture in place of the resting one (R82,
  part f).
- The two bars keep fixed places, a fixed icon each and different end
  shapes, so they can be told apart without colour.
- Nothing grows on a hero or on the party's kit, at any health, in any
  region. Wear shows as repair.

**Art bible principles that apply** (`design/art/art-bible.md`)

- Section 3, Interface shape grammar: "State is carried by shape: ready is
  solid, winding up fills along one axis, spent is hollow, harmed is
  notched."
- Section 4, Interface palette: Madder is "Harm, vital resource", Woad is
  "Magic resource", Ash is "Spent, unavailable". "Heroes are told apart by
  slot and outline, never by an assigned colour."
- Section 4, Colourblind safety: the row for Madder against Woad, "the
  vital and magic bars side by side".
- Section 1, Principle 1, "Growth tells history; upkeep tells danger", and
  Section 5, "The party: four kept travellers".
- Section 1, Principle 3, "One fictional 1999 machine, fenced", and Section
  5, "Portraits change by swapping painted states".

**What this asks to be made**

| Asset | Count for the first party | Later |
|-------|---------------------------|-------|
| Portrait sets, each of eleven pictures (rest, `rest_left`, `rest_right`, `rest_blink`, `rest_shift`, acting, hurt, ailing, addled, battered, down; ruling R82) | 4 sets, 44 pictures | Enough sets for a real choice in 19. The number is the art director's to budget |
| Voice sets, each of at least three sounds (hurt, fall, rise) | 2 sets, shared between the four heroes | One per portrait set, if the audio budget allows |
| Calling marks, told apart by shape | 4 (Warden, Hewer, Outrider, Scrivener) | 6 |
| Cues: Hurt, Grave, fall, rise, heal, attribute raised | 6 | The same |

`art-director` lens applied by the authoring agent from the art bible's
Sections 1 to 5. No separate specialist was consulted. Sound playback and
mix (36) is written and has answered the Grave cue; the audio column is this document's request to 36 and
37, not a ruling.

## Game Feel

This system has no input, no animation and no motion. Its feel is the feel
of four faces telling the truth at once. The targets below are promises this
system makes and requests it hands to 30 and 31.

### Feel Reference

The party plates of the late-1990s first-person party role-playing games,
where the player learns the party's state from four faces before reading
any number. The art bible, Section 9, keeps exactly that quality from its
first reference: "condition is read from the face before any number". What
it must not feel like: an action game's single health bar that drifts back
up by itself, or a spreadsheet that has to be opened in a fight.

### Input Responsiveness

This system reads no input. Its own promise is about how late its news may
be.

| Action | Max Input-to-Response Latency (ms) | Frame Budget (at 60fps) | Notes |
|--------|-----------------------------------|------------------------|-------|
| A pool changes: until it is announced | 0 added | Same frame | The change and its announcements happen inside the call (rule 19). |
| A pool changes: until the plate shows it | 17 | 1 frame | Shared with 30, which draws the plate. Provisional. |
| The last hero falls: until "party down" | 17 | End of the same frame | Rule 10. |
| A modifier is added: until readers get the new value | 0 added | Same frame | Rule 16. |

### Animation Feel Targets

None. A portrait swap is a cut from one painted picture to another with no
frames in between, as the art bible requires.

### Impact Moments

| Impact Type | Duration (ms) | Effect Description | Configurable? |
|-------------|--------------|-------------------|---------------|
| A hero falls | Owned by 31 (its rule 36) | The heaviest moment this system causes. It must land harder than any single blow: picture, plate shape, voice and cue together, in one frame | 31's choice |
| A hero is raised | Owned by 31 (its rule 37) | Relief. Clear and short; it must never be mistaken for a fall | 31's choice |
| A band is crossed | Owned by 30 | A warning the player notices without looking down: sound first, shape second | 30's choice |
| The party is down | Owned by 15 | This system only reports it | 15's choice |

### Weight and Responsiveness Profile

- **Weight**: numbers are heavy and exact. A loss is the whole loss, at
  once. No pool drains or refills by itself here.
- **Player control**: the player never touches this system directly. They
  steer it through acts (8), gear (22) and finds.
- **Snap quality**: crisp. A value is the old one or the new one. This
  system never eases between them; a plate may choose to show the lost part
  of a bar for a moment, but the number is already final.
- **Acceleration model**: none.
- **Failure texture**: a fall is plain and fair. The plate shows which hero,
  the announcement carries why, and nothing about it is random at this
  level.

### Feel Acceptance Criteria

These are questions for a playtest, not automated tests. Each is asked of
three testers, and it passes only when all three pass it.

- [ ] After 15 minutes in the combat room, a tester can say which heroes
      are Hurt, Grave or Down without reading a number.
- [ ] No tester reports a hero falling "out of nowhere": each fall was
      preceded by a warning they noticed.
- [ ] No tester confuses a rise with a fall, or one hero's plate with
      another's.
- [ ] Asked why an attribute has the value it has, a tester finds the
      answer on the sheet without help.

## UI Requirements

This system has no screen of its own. It needs these from the screens other
systems will own.

| Information | Display Location | Update Frequency | Condition |
|-------------|-----------------|-----------------|-----------|
| Which hero is in which slot | Hero plates (30), left to right, slots 1 to 4 | Never changes | Always in Exploring |
| Health against its limit | Hero plate: the bar. Hero sheet (32): both numbers | On "health changed" and on "stat changed" for `max_health` | Always |
| Mana against its limit | Hero plate: the second bar. Hero sheet: both numbers | On "mana changed" and on "stat changed" for `max_mana` | Always. For a hero whose limit is 0 the bar is drawn empty and marked as unavailable, so the four plates keep one layout. *Changed 2026-12-12 by the HUD's rule 14: such a hero has no second bar and the board is plain there. The mock-up showed that an empty one reads as broken, and the plates keep one layout without it* |
| Health band | Hero plate: portrait picture and plate shape | On "band changed" | Always |
| Standing or Down | Hero plate | On "hero down" and "hero raised" | Always |
| Name and calling | Hero sheet; the plate if there is room | When the sheet opens | Always |
| The seven attributes, each with natural value, final value and edge | Hero sheet | When the sheet opens, and on "stat changed" while it is open | Always |
| The breakdown of a stat: base, each modifier with its label and value, which ones count, the result | Hero sheet, on asking about a number | On asking | For every stat a hero has, including those other systems add |
| What an item or a teaching would change, before the player accepts it | Hero sheet or the service screen (32, 34) | On focus | Whenever a choice would raise or lower a number here |
| A permanent rise of an attribute | A line of text in the status area; a mark on the sheet | On "attribute raised" | Until the sheet is next closed |

Rules for those screens:

- Every number shown for a hero comes from this system at the moment it is
  shown. No screen keeps its own copy.
- The sheet shows edge next to each attribute, because edge is what the
  other systems use.
- A value that modifiers have moved from its natural value is marked by
  shape as raised or lowered, and never by colour alone.
- Everything here must work on a controller alone and on keyboard and mouse
  alone, as Input and bindings requires of every menu.

The art bible's Section 7 gives a hero plate a portrait, a health bar, an
action-state shape, a magic bar and an input glyph. This system feeds the
first, second and fourth. The action-state shape is fed by 8. The input
glyph is under question in Input and bindings.

## Cross-References

| This Document References | Target GDD | Specific Element Referenced | Nature |
|--------------------------|-----------|----------------------------|--------|
| Four slots answer to four hero picks | `design/gdd/input-and-bindings.md` | `hero_pick_1` to `hero_pick_4` in rule 4 | Data dependency |
| Timed things are timed by their source on the world clock | `design/gdd/game-flow.md` | Rule 5 | Rule dependency |
| Pools may change while the world is stopped | `design/gdd/game-flow.md` | Rule 14, "nothing is queued while stopped", and its open question on what a menu act costs | Rule dependency |
| "Party down" leads to defeat | `design/gdd/game-flow.md` | Rule 11, the Defeat mode, owned by 15 | State trigger |
| In the combat room, "party down" starts Game flow's stand-in Defeat, whose "Try again" builds the first party anew (rules 20 and 22; ruling R69) | `design/gdd/game-flow.md` | Rule 11b | State trigger |
| In the first room a fallen hero is raised by a draught from the pause screen | `design/gdd/hero-actions.md` | Rule 24a; formula 7 | Ownership handoff |
| The party of four is the protagonist; nobody joins or leaves | `design/gdd/game-concept.md` | The anti-pillar "NOT one avatar with followers" and the Fantasy line "A party of four you chose and built" | Rule dependency |
| Heroes must differ for four acts to be worth timing | `design/gdd/game-concept.md` | Pillar 4 | Rule dependency |
| Natural values rise only through what is found or taught | `design/gdd/game-concept.md` | Pillar 3; the open question "Do kills grant any experience at all?" | Rule dependency |
| This system combines modifiers; sources register them | `design/gdd/systems-index.md` | "Contracts each design document must state", the Combined stats line | Rule dependency |
| Heroes and creatures are both damage receivers | `design/gdd/systems-index.md` | The same list, the Who can be hit line | Ownership handoff |
| Plates, portraits, bars and state by shape | `design/art/art-bible.md` | Sections 3, 4, 5 and 7 | Rule dependency |
| What a Down hero cannot do; how soon a raised hero acts; Quickness | `design/gdd/hero-actions.md` | Rules 3, 12, 16, 22 and 27 | Ownership handoff |
| The arithmetic of harm; who takes a blow | `design/gdd/hits-damage-and-defence.md` | Rules 14, 17 and 20; the six stats and the starting kit of rule 24 | Ownership handoff |
| Modifiers from conditions and what ends them; the two hold stats | `design/gdd/conditions.md` | Rules 11, 16 to 19 and 23; formula 1, `hold_base` | Data dependency |
| What a spell costs; the schools behind Wits and Spirit | 11 Spells and schools (not yet written) | Its costs and schools | Data dependency |
| Creature stats combined by the same rule; a creature `max_health` beside the hero one | `design/gdd/creature-roster-and-threat-reading.md` | Rule 3 and its stat table | Rule dependency |
| "Take harm" reads whether the receiver went Down; Aim sets `keenness`; no roll to hit | `design/gdd/hits-damage-and-defence.md` | The "Take harm" row; rules 12 and 24 | Data dependency |
| What defeat is and costs | 15 Rest shrines, defeat and return (not yet written) | Its Defeat and Rest rules | Ownership handoff |
| Which skills a calling may learn; whether levels exist | 18 Skills and masters (not yet written) | Its progression rules | Ownership handoff |
| How a party is made | 19 Party creation (not yet written) | Its creation flow | Ownership handoff |
| What is saved and when | 27 Save and load (not yet written) | Its save format | Data dependency |

## Acceptance Criteria

Each criterion names the kind of proof it needs. **Logic** is an automated
test on this system alone, with made-up sources and listeners.
**Integration** needs this system and another running together.
**Config/Data** is a check of the data files. **UI** needs a retained
screenshot. "The first party" is the party of rule 22. "Test source" means
a source made only for the test. "Reported" is checked by reading the list
of reports (Core Rules, words used): the criterion passes when exactly one
new report names the reason and the value in question.

**Rules**

- [ ] **AC-01** (rule 1, Logic) **GIVEN** the first party is Live, **WHEN**
  its heroes are listed, **THEN** there are exactly four, in slots 1 to 4 in
  the order of the data. **WHEN** a call names slot 0 or slot 5, **THEN** it
  is refused.
- [ ] **AC-02** (rule 2, Logic) **GIVEN** the first party is Live, **WHEN**
  100 pool changes, 20 modifiers and 5 raises are applied to each hero,
  **THEN** each hero's slot, name, calling, portrait set and voice set are
  what they were. **GIVEN** a new party whose second hero has a name of 15
  characters, **WHEN** it is built, **THEN** the build is refused and names
  that hero.
- [ ] **AC-03** (rule 3, Config/Data) **GIVEN** the calling data, **WHEN**
  it is loaded, **THEN** six callings exist with the values of both tables
  in rule 3 and every spread adds up to 84. **GIVEN** a copy in which one
  spread adds up to 85, **WHEN** it is loaded, **THEN** it is refused and
  the report names the calling.
- [ ] **AC-04** (rule 4, Logic) **GIVEN** a hero with natural Brawn 50,
  **WHEN** a test source adds a flat +80, **THEN** final Brawn is 99 and
  natural Brawn is 50. **WHEN** it is replaced by a flat -80, **THEN** final
  Brawn is 1.
- [ ] **AC-05** (rule 5, Logic) **GIVEN** a hero with natural Grit 48,
  **WHEN** "raise natural" is called with 5, **THEN** natural Grit is 50,
  the answer is 2 and "attribute raised" is announced once with 48 and 50,
  before "stat changed" for Grit, which comes before "stat changed" for
  `max_health`.
  **WHEN** it is called again with 1, **THEN** the answer is 0 and nothing
  is announced. **WHEN** it is called with 0, with -1 or with 1.5, **THEN**
  each is refused.
- [ ] **AC-06** (rule 6 and formula 2, Logic) **GIVEN** final values of 1,
  9, 10, 13, 14, 19 and 99, **WHEN** edge is read, **THEN** it is -3, -1, 0,
  0, 1, 2 and 22. **GIVEN** data with `attr_step` 0, **WHEN** it is loaded,
  **THEN** it is refused.
- [ ] **AC-07** (rule 7 and formula 3, Logic) **GIVEN** one new hero of each
  calling at its starting spread, **WHEN** building ends, **THEN** the
  health limits are Warden 108, Hewer 92, Outrider 63, Wayfarer 64, Tender
  60 and Scrivener 36, and each hero's health equals its limit. **GIVEN** a
  Warden, **WHEN** final Grit is 1, **THEN** the limit is 48; **WHEN** it is
  99, **THEN** 440. **GIVEN** a Warden at final Grit 99, **WHEN** a flat
  -500 is put on `max_health`, **THEN** the limit is 1; **WHEN** the -500 is
  removed and a flat +900 is put on, **THEN** the limit is 999.
- [ ] **AC-08** (rule 7 and formula 4, Logic) **GIVEN** the same six heroes,
  **WHEN** building ends, **THEN** the mana limits are 0, 0, 0, 19, 44 and
  66. **GIVEN** a Scrivener, **WHEN** final Wits is 1, **THEN** the limit is
  15; **WHEN** 99, **THEN** 309. **GIVEN** a Hewer, **WHEN** a percent +50
  is put on `max_mana`, **THEN** the limit is 0; **WHEN** a flat +10 is
  added, **THEN** it is 15.
- [ ] **AC-09** (rule 8 and formula 6, Logic) **GIVEN** a hero with health
  30 of 108, **WHEN** health is changed by 100, **THEN** the answer is 78,
  health is 108 and "health changed" is announced once. **WHEN** it is
  changed by 5 more, **THEN** the answer is 0 and nothing is announced.
  **WHEN** the amount is 0 or 2.5, **THEN** the call is refused. Each
  answer of "change health" here says "went down: no".
- [ ] **AC-10** (rule 8, Logic) **GIVEN** a Standing hero with 20 mana,
  **WHEN** 21 is spent, **THEN** the call is refused and mana is 20.
  **WHEN** 20 is spent, **THEN** the answer is yes and mana is 0. **WHEN** 0
  is spent, **THEN** the answer is yes and nothing is announced. **GIVEN**
  a Down hero with 20 mana, **WHEN** 1 is spent, **THEN** it is refused.
  **GIVEN** a Standing hero with 20 mana, **WHEN** -1 is spent, and
  **WHEN** 1.5 is spent, **THEN** each is refused and mana is 20.
- [ ] **AC-11** (rule 9, Logic) **GIVEN** a hero with health 30, 12 mana and
  two modifiers, **WHEN** health is changed by -45, **THEN** the answer is
  -30 with "went down: yes", health is 0, the hero is Down, and the
  announcements are "health changed", "band changed", "hero down" in that
  order. Mana is 12 and both modifiers remain. **WHEN** health is changed
  by -10, **THEN** the answer is 0 with "went down: no" and nothing is
  announced. **WHEN** mana is changed by -2, **THEN** mana is 10 and
  "mana changed" is announced. **WHEN** it is changed by 1, **THEN** the
  hero is Standing with health 1 and "hero raised" is announced last.
- [ ] **AC-12** (rule 10, Logic) **GIVEN** three heroes Down and the fourth
  at health 5, **WHEN** the fourth takes -5 in a frame, **THEN** "party
  down" is announced exactly once, at the end of that frame, and not again
  in later frames. **GIVEN** the same start, **WHEN** in one frame the
  fourth takes -5 and a Down hero is healed by 3, in either order, **THEN**
  "party down" is not announced. **GIVEN** the first start with the world
  clock stopped (a stopping screen open), **WHEN** the fourth takes -5,
  **THEN** "party down" is announced once, at the end of that drawn frame.
- [ ] **AC-13** (rule 11 and formula 5, Logic) **GIVEN** a health limit of
  108, **WHEN** health is 55, 54, 28, 27 and 0, **THEN** the band is Whole,
  Hurt, Hurt, Grave and Down, and "band changed" is announced only when the
  band differs from the one before. **GIVEN** a limit of 1 and health 1,
  **THEN** the band is Whole. **GIVEN** data with `grave_pct` 50 and
  `hurt_pct` 50, **WHEN** it is loaded, **THEN** it is refused.
- [ ] **AC-14** (rule 12, Logic) **GIVEN** a test stat of tier 2 on heroes
  whose base is final Aim, **WHEN** it is added during start-up, **THEN**
  its final value can be read for each hero. **GIVEN** a test stat of tier
  2 whose base reads another tier 2 stat, a second hero stat with a name
  already used for heroes, and a stat added after start-up, **THEN** each
  is refused and reported. **GIVEN** a test stat `t` added for heroes and
  then a stat `t` added for creatures, **THEN** both are accepted and each
  is read on its own kind of bearer. **WHEN** a stat that does not exist is
  asked for, **THEN** the answer says so and is not 0.
- [ ] **AC-15** (rule 13, Logic) **GIVEN** a Live party, **WHEN** a test
  source adds a modifier with value 0, a flat of 1,000, a percent of -101,
  a stat that does not exist, or a party stat on a hero, **THEN** each is
  refused with its reason. **WHEN** it adds a flat +3 Brawn and then a flat
  +5 Brawn to one hero, **THEN** that hero holds one such modifier, of
  value 5. **WHEN** it removes all of its modifiers, **THEN** final Brawn
  equals natural Brawn. **GIVEN** a hero holding 128 modifiers, **WHEN** one
  more is added, **THEN** it is refused and reported.
- [ ] **AC-16** (rule 14 and formula 1, Logic) **GIVEN** a hero with natural
  Brawn 18, a flat +3, percents of +10 and +15 sharing a stack key, and a
  percent of -25, **THEN** final Brawn is 19, whatever order the four were
  added in (all 24 orders). **GIVEN** percents that add up to -100,
  **THEN** final Brawn is 1. **GIVEN** natural Brawn 5, a flat -9 and
  percents adding up to -250, **THEN** final Brawn is 1. **GIVEN** natural
  Brawn 37 and a percent of -50, **THEN** final Brawn is 19. **GIVEN** a
  whole test stat with base 35 and a percent of +30, **THEN** its final value
  is 46 (4,550 over 100 is 45.5, a half step, rounded up in whole numbers).
  **WHEN** a percent of +12.5 or a flat of +0.5 is added to a whole stat,
  **THEN** it is refused.
- [ ] **AC-17** (rule 15, Logic) **GIVEN** percents of +10 and +15 on one
  stat with one stack key, **THEN** the total counted is 15. **WHEN** the
  +15 is removed, **THEN** the total is 10 at once. **GIVEN** flats of +5
  and -3 sharing a key, **THEN** both count. **GIVEN** two flats of +3 with
  no key from two sources, **THEN** the total is 6. **GIVEN** two flats of
  +4 from two sources sharing a key, **THEN** the total is 4 and the
  breakdown marks the first added as counting.
- [ ] **AC-18** (rule 16, Logic) **GIVEN** a Warden at health 108 of 108,
  **WHEN** a ring of +2 Grit is added, **THEN** the limit is 116, health is
  108, and "stat changed" is announced for Grit before `max_health`.
  **GIVEN** the same hero healed to 116, **WHEN** the ring is removed,
  **THEN** the limit is 108, health is 108 and "health changed" is
  announced with the reason "limit". **WHEN** the ring is added again,
  **THEN** health is still 108. **GIVEN** the ring worn, **WHEN** it is
  swapped for a ring of +3 Grit in one call, as a list (take away the +2,
  add the +3), **THEN** both changes are made, final values are worked out
  once, "stat changed" is announced once for Grit (18 to 19) and once for
  `max_health`, nothing is announced for the +2 coming off alone, and no
  pool is cut. **GIVEN** the +3 ring worn, **WHEN** a list is given that
  takes it away and adds a flat of 0 on Grit, **THEN** the list is refused
  whole, the refusal names the second change, the +3 ring is still on,
  and nothing is announced (ruling R86).
- [ ] **AC-19** (rule 17, Logic) **GIVEN** the hero of AC-16, **WHEN** the
  breakdown of Brawn is asked for, **THEN** it lists the base 18, four
  modifiers each with label, value and source, three marked as counting
  and one as ignored, and the result 19. **WHEN** a modifier with no label
  is added, **THEN** it is refused.
- [ ] **AC-20** (rule 18, Integration) **GIVEN** this system with Game flow
  and a test source that removes its +5 Brawn after 10 s of the world
  clock, **WHEN** a stopping screen is open for 60 s, **THEN** the modifier
  is still there when it closes. **WHEN** the world has then run for 10 s
  in all, **THEN** it is gone. **GIVEN** no calls are made for 1,000
  frames, **THEN** no value in this system changes.
- [ ] **AC-21** (rule 19, Logic) **GIVEN** a listener that answers "hero
  down" by healing that hero by 3, **WHEN** the hero is taken to 0,
  **THEN** the announcements are "health changed", "band changed", "hero
  down", "health changed", "band changed", "hero raised" in that order.
  **GIVEN** a hero with 50 health of 108 and a listener that answers every
  "health changed" on that hero by changing its health by +1 and -1 in
  turn, **WHEN** its health is changed by -1, **THEN** after 64 calls the
  rest are dropped, the fault is reported and later calls work normally.
- [ ] **AC-22** (rule 20, Logic) **GIVEN** saved records in which a Warden
  with Grit 16 has health 200 and a test source adds +2 Grit during
  building, **WHEN** building ends, **THEN** the limit is 116, health is
  116, and "party ready" is the first and only announcement. **GIVEN**
  records with an unknown calling, or with three heroes, **THEN** the build
  is refused and the state is No party. **GIVEN** a natural value of 60,
  **THEN** it becomes 50 and the correction is reported. **GIVEN** all four
  heroes at health 0, **THEN** "party ready" is followed by "party down" at
  the end of that frame. **GIVEN** a Live party, **WHEN** building is
  begun, **THEN** it is refused.
- [ ] **AC-23** (rule 20, Integration) **GIVEN** this system with Save and
  load and test sources for gear, **WHEN** a party in mid-play is saved and
  loaded, **THEN** every record field and every final value is the same as
  before, and the save holds no final value and no modifier.
- [ ] **AC-24** (rule 21, Logic) **GIVEN** the first party with slot 1
  Down, slot 2 at 46 of 92 health (Hurt), slot 3 at full health, slot 4 at
  full health with 10 of 66 mana, and three modifiers on each, **WHEN**
  "restore party" is called, **THEN** every pool is at its limit and these
  are all the announcements: for slot 1 "health changed" (0 to 108), "band
  changed" (Down to Whole) and "hero raised", in that order; for slot 2
  "health changed" (46 to 92) and then "band changed" (Hurt to Whole); for
  slot 4 "mana changed" (10 to 66); nothing for slot 3. Every modifier
  remains.
- [ ] **AC-25** (rule 22, Config/Data) **GIVEN** the first-party data,
  **WHEN** a new game is started, **THEN** slots 1 to 4 hold a Warden, a
  Hewer, an Outrider and a Scrivener with health 108, 92, 63 and 36 and
  mana 0, 0, 0 and 66.

**Across systems**

- [ ] **AC-26** (rules 9 and 11, UI) **GIVEN** the combat room with the HUD,
  **WHEN** a test call takes slot 2 to Hurt, then Grave, then Down, and
  then raises the hero, **THEN** a retained screenshot of each of the four
  moments, taken on the frame after the call, shows slot 2's board as the
  HUD (`design/gdd/hud.md`) sets it for that moment: the health tube's
  level (its rule 12), the board's outline for Hurt and Grave (rule 15),
  the Down and raised plate (rule 18) and the portrait picture (rule 11).
  The other three boards are unchanged in all four.
- [ ] **AC-27** (rules 12 and 16, Integration) **GIVEN** four heroes with 40
  modifiers each and 32 test creature bearers, made by "add creature
  bearer" (rule 12a), with 8 each, every changed
  modifier sitting on a stat that no other stat reads, **WHEN** one
  modifier on every bearer changes in one frame, **THEN** exactly 36 final
  values are worked out in that frame, no other stat is worked out, and
  "stat changed" is announced at most 36 times. ADVISORY until the
  reference machine is named in the Milestone 1 architecture record
  (performance budget): the time spent in this system in that frame is at
  most 0.5 ms (3% of a 16.6 ms frame), measured by the engine's profiler
  over the calls into this system, and the figure is recorded.
- [ ] **AC-28** (States and Transitions, Logic) **GIVEN** No party, **WHEN**
  "change health", "spend mana", a modifier on a hero or "raise natural" is
  called, **THEN** each is refused (a creature bearer's calls are accepted
  in this state; AC-31). **GIVEN** a Live party, **WHEN** the game
  returns to the title and a save is then loaded, **THEN** the states are Live, No party, Building,
  Live in that order, and while Building "change health", "restore hero"
  and "restore party" are refused, and "raise natural" with 2 on a natural
  value of 12 makes it 14 and announces nothing.
- [ ] **AC-29** (rule 10, Logic) **GIVEN** the party is down after AC-12,
  **WHEN** one hero is healed by 3, **THEN** the mark is Up and nothing but
  that hero's own announcements is made. **WHEN** that hero then takes -3
  in a later frame, **THEN** "party down" is announced once more, at the
  end of that frame.
- [ ] **AC-30** (rules 8 and 9, Logic) **GIVEN** a Down Scrivener with 20 of
  66 mana, **WHEN** mana is changed by 10, **THEN** mana is 30, "mana
  changed" is announced, and the hero is still Down.
- [ ] **AC-31** (rules 12a and 19, Logic) **GIVEN** a Live party and a test
  creature stat `t` of tier 2, whole, lowest 1 and highest 1,000, **WHEN**
  "add creature bearer" is called with a base of 40 for `t`, **THEN** a
  bearer is given back, its final `t` is 40 and nothing is announced.
  **WHEN** a test source puts a flat +10 on its `t`, **THEN** final `t` is
  50 and "stat changed" is announced once, carrying that bearer, 40 and 50,
  and nothing else is announced. **WHEN** "change health", "change mana",
  "spend mana" or "restore hero" is called with that bearer, **THEN** each
  is refused with the reason "creature bearer" and nothing is announced.
  **WHEN** "remove bearer" is called with it, **THEN** nothing is
  announced, and a later modifier that names it is refused. **WHEN**
  "remove bearer" is called with slot 1's hero, **THEN** it is refused.
  **GIVEN** No party, **WHEN** "add creature bearer" is called with a base
  of 40 for `t`, **THEN** a bearer is given back and its final `t` is 40;
  **WHEN** a test source then puts a flat +10 on its `t` and "remove bearer"
  is called with it, **THEN** both are accepted and "stat changed" is
  announced once, carrying that bearer, 40 and 50 (ruling R68). **WHEN** the
  same is done while the party is Building, **THEN** both are accepted too,
  and "stat changed" is announced once in the same way.
- [ ] **AC-32** (Tuning Knobs, Config/Data) **GIVEN** data with
  `attr_natural_max` 70 and `attr_final_max` 60, **WHEN** it is loaded,
  **THEN** it is refused and the report names both knobs.
- [ ] **AC-33** (rules 20 to 22, Integration) **GIVEN** the combat room with
  Game flow's stand-in Defeat, the party down, slot 4 at 10 of 66 mana and a
  test modifier on each hero, **WHEN** the player chooses "Try again" and
  Loading ends, **THEN** the party's states were Live, No party, Building,
  Live in that order, slots 1 to 4 hold health 108, 92, 63 and 36 and mana
  0, 0, 0 and 66, no test modifier remains, "party ready" is announced
  once, no "hero raised" is announced, and "restore party" was never
  called (ruling R69).

`qa-lead` lens applied by the authoring agent. Found and left as they are:
the four playtest questions under Game Feel cannot be automated and are not
counted here; AC-23 cannot run until 27 is built; AC-26 cannot run until
30 is built; the time half of AC-27 is advisory until a reference machine
is named.

## Open Questions

The project has no dates, so each deadline is the piece of work that needs
the answer.

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| Can the pinned engine keep these records, announce changes in the same frame, hold back a listener's calls until the change in hand is done, and run a check at the end of a frame? NOT SOURCEABLE: `docs/engine-reference/godot/modules/` has no page for this domain (scripting and data), so feasibility was not checked against the pinned engine. Rules 10, 16, 19 and 20 assume yes. | Technical director, in an architecture decision record | Before the first story for this system | Closed 2026-12-12 by ADR-0006 Decision 7: a listener's answer is held and runs at the next drain point after the phase of the announcement, never inside the announcing step. The end-of-frame check is ADR-0004's (`f5_end_frame`). Ruling R97 |
| Is getting up free? Under this document the cheapest heal raises a hero. If 8 adds no delay and 10 or 15 add no lasting cost, being knocked down has no price and Pillar 2 is weakened. | 8 Hero actions, with 10 and 15 | When each is designed | Open in part. Hero actions (2026-12-12, rule 22): a raised hero's hand recovers for 3.0 s before it can act. Whether 10 or 15 add a lasting cost is still theirs |
| Are these the right seven attributes and the right names? The owner asked for "a different set" without naming one; the set here is the agent's reading. Renaming is free at any time. Adding or dropping one changes 8, 9, 10 and 11. | Owner | Before 9 is designed | Open |
| Do blows roll to hit at all? Aim ("how reliably a blow lands") and Fortune both presuppose rolls of chance. Pillar 4 wants a blow to land because it was timed well. If 9 uses no roll to hit, Aim needs another job (for example how much of a blow's force lands) and Fortune should be dropped and its points given back to the spreads. | 9 Hits, damage and defence; 10 Conditions | When 9 is designed | Answered 2026-12-10 by `design/gdd/hits-damage-and-defence.md`, rules 12, 15 and 24, by the authoring agent; the owner has not ruled on it. No roll to hit. Aim sets `keenness`, which makes a hero's blows land cleanly more often; Quickness sets `slip`, which lets a hero half slip a blow; Fortune tips the same roll by its edge and is kept; Brawn sets `might`. Grit is not read there. Rule 4's wording for Aim, "how reliably a blow lands", should be read as how cleanly. Rule 4 now says so: decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule. |
| Does each of the seven attributes have a job that this game's timed combat needs, and not merely the job it has in the genre's older games? | 8, 9, 10 and 11, checked by the creative director | When 9 is designed | Open |
| Do kills grant experience, and are there levels? Nothing here needs them. If 18 adds them, they reach health and mana as modifiers, or as a change to formulas 3 and 4. | 18 Skills and masters | When it is designed | Open |
| Is six the right number of callings, are these the right six, and does a calling ever earn a higher rank? The names are working names. | 18 Skills and masters and 19 Party creation; the writer for names | When each is designed | Open |
| This document assumes two sources of mana: Wits for magic that is studied and Spirit for magic that is given. 11 has not named the schools yet and may change this. | 11 Spells and schools | When it is designed | Open |
| The health and mana numbers are untested. They mean nothing until creature damage and spell costs exist. | Systems designer, with 9, 13 and 11 | In the combat room | Open |
| Should the player be able to change the slot order in play? It is fixed here. It matters more if 9 lets the slot decide who takes a blow. | 8 Hero actions and 32 Hero menus; then the owner | After the combat room has been played | Open. System 9's first draft made the slot decide who takes a blow. The owner overruled that on 2026-12-12 ("Dumb System."): under `design/gdd/hits-damage-and-defence.md`, rule 14, any Standing hero may take a blow, so a slot is again only a place in the order. |
| Is the "hurt" portrait a flinch at each loss, a picture held while the hero is Hurt, or both? | 30 HUD and the art director | When 30 is designed | Answered 2026-12-12 by the HUD's rules 11 and 15: a flinch of 0.4 s at each loss. The band is shown by the outline of the hero's board, not by a picture |
| How many portrait sets and voice sets will there be, and who makes them? | Art director and audio director | Before 19 is designed | Open |
| Does 13 keep creature stats itself and borrow the combining rule, or does this system hold creature bearers too? | Technical director, in an architecture decision record | Before the first story for 13 | Decided 2026-12-12 after the second review (ruling R46); it stands until the owner overrules it. This system holds creature bearers: "add creature bearer" takes the bases of the kind's roster row and "remove bearer" drops it with its modifiers, both called by Creature behaviour (rules 12 and 12a). How the records are kept in the engine is still for the architecture record. |
| Is a name of 14 characters right? The art bible has not fixed plate sizes. | 30 HUD and the art director | When 30 is designed | Open still. The HUD's rule 10 (2026-12-12) gives the name a strip that holds about twelve small capitals beside a pick key; a name that does not fit ends in the ellipsis mark. The UX spec must measure the lettering before `hero_name_max` is changed |
| The relations with 12, 23, 27, 31 and 36 are not in the systems index (2 now is). | Whoever next runs the mapping pass | At the next mapping pass | Open in part. The index now lists 2, 12, 31 and 36, the soft ties of 1 and 6 to this one, and this one's soft tie to 29 (rows 1, 2, 6, 7, 12, 31 and 36). 23 and 27 still wait |
| Decisions made at revision after independent review | The agent team | Made | Each decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule. (a) The catalogue is keyed by name and kind of bearer (rule 12). (b) "Change health" also answers whether the hero went Down (rule 8, formula 6). (c) A cost below 0 or not whole is refused by "spend mana" (rule 8). (d) All three pool calls are refused while Building or with no party (rule 8). (e) "Change mana" works on a Down hero (rule 9). (f) "Reported" means the log plus a list of reports a test can read (Core Rules, words used). (g) Announcements open with "attribute raised", then "stat changed" lowest tier first (rule 19). (h) Stats with step 0.01 are held as whole hundredths (formula 1). (i) A heal of 1 still raises a hero, accepted: 8's `rise_time` is the price (Edge Cases). (j) Feel criteria are asked of three testers and need all three. |
| Decisions made at the cross-document review | Coordinating agent | Made | Each decided 2026-12-12 at the cross-document review; each stands until the owner overrules it. (a) Ruling R36: in the combat room Game flow's stand-in Defeat hears "party down" and is a second caller of "restore party" (rules 10 and 21; Game flow's rule 11b), so Game flow depends on this system softly. (The second caller was withdrawn by ruling R69, in the row for the second cross-document run below; the soft dependency stands.) (b) Ruling R37: in the first room the raise of the Player Fantasy is Hero actions' rule 24a, a draught that changes health. (c) Input and bindings depends on this system softly, for one `hero_pick` per slot; this system depends softly on 29 Interface foundation and on nothing else (Dependencies). |
| Decisions made after the second review | Coordinating agent | Made | Decided 2026-12-12 after the second review (ruling R46); it stands until the owner overrules it. The catalogue serves creature bearers too. Two calls, "add creature bearer" (with the kind's stat bases from 13's roster) and "remove bearer" (drops it with every modifier on it), are made by Creature behaviour when a creature is made and when its body is removed. For a creature bearer only "stat changed" is announced; every call about health, mana, Down, standing or restoring refuses a creature bearer by name (rules 12, 12a and 19; AC-31). Ruling R8 stands. |
| Decisions made after the second cross-document run | Coordinating agent | Made | Each decided 2026-12-12 after the second cross-document run; each stands until the owner overrules it. (a) Ruling R68: "add creature bearer", "remove bearer" and every call that names a creature bearer are accepted in every state of the party, No party, Building and Live; only the calls about heroes are refused while there is no party (rule 12a, States and Transitions; AC-28, AC-31). (b) Ruling R69: Game flow's stand-in Defeat no longer calls "restore party"; its "Try again" builds the first party anew in the building step, as the room's launch does (rules 20 to 22; Game flow's rule 11b; AC-33). This replaces the second caller named in (a) of the cross-document review's row; "restore party" is 15's alone. (c) The Player Fantasy's raise is a draught given from the stopped pause screen (Hero actions' rule 24a), and the three seconds are the raised hero's `rise_time` afterwards (wording only, from the second cross-document run). |
| Decisions made after the closing check | Coordinating agent | Made | Each decided 2026-12-12 after the closing check; each stands until the owner overrules it. (a) Ruling R86: several changes made as one are given in one call, as a list, taken whole or refused whole; final values are worked out once and each stat that ended different is announced once (rules 13 and 16; AC-18). (b) Flat values are in the stat's step and percents are whole, and formula 1's product is worked out in whole numbers (rule 13, formula 1; AC-16); this answers the closing check's Recommended item on rule 13 and formula 1. (c) Ruling R82: a portrait set has eleven pictures, and Grave may also be shown by `battered` (Visual/Audio Requirements). |
