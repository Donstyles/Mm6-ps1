# World State and Object Identity

> **Status**: Approved (independent review 2026-12-13, third check APPROVED; see `design/gdd/reviews/world-state-and-object-identity-review-log.md`)
> **Author**: project owner + agents
> **Last Updated**: 2026-12-13
> **Last Verified**: 2026-12-13
> **Implements Pillar**: Pillar 1: One Place, Folded; Pillar 3: Earned by Finding
> **Creative Director Review (CD-GDD-ALIGN)**: REVISED 2026-12-13. The check was run by the authoring agent against the pillars, as the design skill requires; no creative director has read this document, and an independent check is still owed. Found and fixed before review: until 15 and 47 are written every creature is back each time its area is loaded, so something a creature gave could be taken again by walking out and in, against Pillar 3 and the anti-pillar on respawn farming. Rule 25 now binds anything a creature gives to a permanent fact, defines a find, and cites the roster's rule 7 (killing earns nothing). An independent design review on 2026-12-13 returned NEEDS REVISION (8 blocking, 16 recommended); this text is the revision, and its closing note in Open Questions says what was taken. Concerns left in Open Questions: whether a put-away thing is ever forgotten, and what becomes of a player's item stranded by an edit. The owner was not asked to choose (see Overview).

## Summary

World state and object identity gives every lasting thing in the kingdom a
name that is its own for good, and keeps what has happened to it in one
place for the whole game. For the player it means an opened gate stays
open, an emptied chest stays empty and nothing is ever given twice, even
after the world itself has been changed by an update. For the project
owner it means things can be moved, renamed, added and taken out by hand
without harming anyone's saved game. One exception stands until 27 Save
and load and 3 World structure and area loading decide where the party is
put after a load (rule 33): a saved game whose party stood in an area that
was removed, or on ground walled in since, does not load.

> **Quick reference**: Layer: `Foundation` · Priority: `Vertical Slice` · Key deps: `None hard; soft on 10 Conditions`

## Overview

World state and object identity gives every lasting thing in the kingdom a
name that is its own for good, and keeps what has happened to it. A gate, a
chest, a creature set down by hand, a person, a marked spot, an area, the
party and each hero all have such a name, here called an **identity**. What
the game remembers about a thing is kept under its identity in one place,
the **store**, for the whole kingdom at once, whether or not the thing's
area is loaded. Other systems own what their things are and what their
state means. This system holds that state, hands it back unchanged, and says
when each piece of it is cleared.

The system owns six things:

- **What has an identity and what never does** (rules 1 and 2).
- **The rules of identity**: when it is given, that it never changes and is
  never used again, and what follows when the project owner moves, renames,
  copies, deletes, takes out or puts back a thing by hand (rules 3 to 13).
- **The store and the rule every system follows to have its state kept**:
  what is declared, by whom, and in which of three classes (rules 14 to 22).
- **The moments at which state changes**: a deed done, leaving an area, a
  rest, a defeat, a staged moment, a load, a new game (rules 23 to 28).
- **What a saved game does on meeting a world that has been edited since**:
  no loss, no doubling, and what is the player's marked, so that the
  player need hear only of that (rules 29 to 34).
- **What other systems may ask and what they hear** (rules 35 to 40).

It does not own the saved file, its slots, when the player may save, what
the player is shown after a load or where the party is put after one (27
Save and load, with 3 for the last); what any thing's state
means (each owning system); whether creatures come back and what a rest
resets (47 Creature population, with 15 Rest shrines, defeat and return);
what a defeat does and costs (15, and 24 Attrition and supplies); which areas exist and how
they load (3 World structure and area loading); or options and bindings,
which are kept in files of their own and are never part of a saved game
(28 Settings; Input and bindings, rule 7).

The systems index gives this system in one sentence: "A stable identity for
every lasting thing, the rule each system follows to be saved, and three
classes of state: permanent, reset on rest, lost on unload." Fifteen systems
rest on it. It comes before them for one reason: none of them can say what
it keeps until it is settled what a thing is called and when its state is
cleared.

The project owner's words that bind this system, verbatim: "Building levels
as scipts mean I will have a hard time giving you input and won't be able to
hand place or designate spots. Are you sure this is a good base?" The answer
this document must make true is that the owner places and moves things by
hand, in the editor, for years, and that doing so never breaks a saved game,
never loses a thing and never makes a thing twice. Also: "I don't want a
prototype" and "I want a full solid game".

That answer is not yet wholly true, and this document says so plainly. One
hand edit can stop a saved game loading: removing the area in which a
player's party stood when the game was saved, or walling in the ground it
stood on with no free ground within Movement's `place_search`. The build
cannot warn of it,
because it does not know where players saved. Where the party is put after
a load is 27's and 3's to decide (rule 33); until they adopt the proposal
in Open Questions, or another that never fails a load for this reason, the
project owner should not remove an area from a build that players have.

How the decisions in this document were made. The owner has given the agents
standing leave to decide without asking. No choice here was put to the owner
as a question. Each is the authoring agent's, reasoned from the concept, the
pillars, the technical records and the design documents written by then, and
each stands until the owner overrules it. The choices most worth the owner's
eye are in Open Questions.

The technical record. How identities are made, checked and written is
decided in ADR-0003 ("What a save can identify", Proposed), built on ADR-0001
("How places are made") and proven by a test world that was saved, edited by
hand in fifteen ways and loaded again
(`prototypes/save-identity-spike/README.md`, 81 checks). That record was
written before this document and lists what it assumed of it. This document
is where those assumptions become design rules. Where it confirms the
record it says so and adds no second value; where it asks for more than the
record gives, the rule is marked "asks the record" and listed in Open
Questions. Figures the records own (the size and time of a save, the kinds
of value a field may hold) are pointed to, never repeated as knobs here.

Alternative considered: let each system keep and write its own state, with
no common names. Rejected. The test world showed what follows: state found
by a thing's place in the editor's tree was lost when two marks were renamed
and went to the wrong object when marks were regrouped; an opened chest's
state went to the barrel that replaced it. One rule of naming, checked by
the build, is the only thing that held.

This document describes behaviour only. Words such as "the store" and "a
record" name what the game does, not how it is coded.

## Player Fantasy

The player never sees this system. They feel it as trust, and only notice
it if it fails. The promise: **what I opened stays open; what I took stays
taken; nothing I did is forgotten, and nothing is given twice**.

The moment: the party has fought down a gorge for an hour, found the gate
that is barred from the far side, and lifted the bar. The player saves and
stops. Months later, after an update in which a bridge was moved and a
shrine was set in a better spot, they load. The gate stands open. The chest
behind it is still empty, because they emptied it. The master they found
still knows them. They walk through the gate without a thought, and that
absence of thought is the whole of the fantasy.

Three things in the concept carry it:

- Pillar 1 says the kingdom "loops back on itself", and the pitch has the
  party "kicking open shortcut after shortcut". The concept counts among the
  player's investment "a web of opened shortcuts; a sanctuary that has
  filled up". A shortcut that shut again would take the fold away.
- Pillar 3 says power comes "mainly from what you discover". A find that
  could be found twice is farming by another name, and the anti-pillars
  rule out "respawn farming as the best way to grow". A find that vanished
  would punish exploring. Both are failures of this system and of no other.
- The concept's motivation table says "Places that killed you become
  routes; each shortcut is proof". Proof must last.

The same promise is made to the project owner, who is the second person
this system serves: move a shrine, rename a gate in the editor's tree, add a
chest, take a creature out, and no player's saved game is harmed by it,
except as rule 33 says until 27 and 3 decide: a saved game whose party
stood in an area since removed, or on ground walled in since, does not load. If any other change could
harm a saved game, the build says so by name before anyone plays it.

What this asks of the design:

- A thing's state follows the thing, never its position, its name in the
  editor or its order among its neighbours.
- A deed is remembered from the frame it is done, and nothing in this
  system undoes it.
- Nothing can be gained twice from one thing, and nothing the player holds
  is dropped in silence.
- When the world has changed under a saved game, the player hears of it
  only if something of theirs is affected, in plain words, once (asked of
  27; rule 31).
- A hero is never lost. The owner's ruling: "Knocked down, can be brought
  back." Nothing in this system can make a hero cease to be.

Alternatives considered. "The world remembers you", with creatures and
people reacting to what the party did: that is a fantasy of consequences,
and belongs to 38 People and conversation and 47 Creature population; this
system only makes it possible. "Your save is safe", centred on the file:
that is 27 Save and load's promise, and rests on this one. The framing
chosen is the one this system alone can break.

`creative-director` lens applied by the authoring agent. The candidate
framings were not put to the owner; the owner may pick another.

## Detailed Design

### Core Rules

Words used here. A **thing** is anything in the game that can be told from
its neighbours: a gate, a creature, a hero, an area. A **lasting thing** is
a thing the game must be able to find again later. Its **identity** (written
**id**) is its name for good. Its **kind** says what sort of thing it is
(a chest, a lift, a hero). Its **owning system** is the one system that
decides what the thing does and what its state means. A **record** is
everything kept about one thing; a **field** is one value in a record. The
**store** is where all records are held. An **area** is one part of the
kingdom that is loaded whole; the technical records, and some rules of other
documents, call it a place. A **region** is a named part of the kingdom as
the player knows it, made of one area or several (3 World structure and area
loading says which). **The project owner** is the person who makes the game;
"owner" alone is never used for a system.

**Lenses.** What each role added before the rules were written:

- `systems-designer`: the rules must say, for every edit and every moment,
  exactly one outcome for a thing's state. Rules 7, 23 and 29 are tables for
  that reason. The dangerous cases are not losses but wrong gifts: state
  handed to another thing, or a thing gained twice. Rules 5, 20 and 30 close
  them.
- `gameplay-programmer`: a rule that a person must remember will be broken
  within a year. Every rule of identity is one the build can check and
  refuse by name (rule 8). Everything a system keeps is declared in a table
  (rules 15 and 22), so a test can read it. Nothing is written every frame
  (rule 19).
- `engine-programmer`: an area is loaded whole and one at a time (ADR-0008),
  so "lost on unload" means "lost when the party leaves the area". The
  engine's own numbers on scene nodes change when a scene is rebuilt and
  cannot be read by game code (`prototypes/save-identity-spike/README.md`,
  finding 3, "What the engine does when it re-saves a layout"), so no
  identity may rest on them.

No two lenses disagreed. One tension was found between the record and the
project owner's wish to work by hand: the record lets a thing be removed
only for good. Rule 5's third status, put away, answers it and is listed in
Open Questions.

**What has an identity**

**1. These things have an identity.**

| Thing | Example | Form of its id (rule 3) | Given |
|---|---|---|---|
| A thing placed by hand in an area | A chest, a lever, a shrine, a placed item, a person who stays where they stand | Placed | When its mark is added to the area's layout |
| A creature placed by hand | The too-strong creature on the east road | Placed | When its mark is added |
| A rule that places creatures | "A pack of five darters lives in this wood" | Placed: the rule's mark | When the rule's mark is added |
| A mechanism or moving part made by the area's script | A lift's cage, a gate's leaf | Placed | When the script names it; the name is written out in full, never counted or built |
| A marked spot | Where the party arrives; where a person may stand; where the party returns after defeat | Placed | When its mark is added |
| An area | The gorge | The area's name | When the area is made |
| A region | The birch wood | The region's name | When 3 names it |
| A thing no area holds | The party, each hero by slot, a person who moves between areas, the game's own facts | Game-wide | When its owning system is built |
| A thing made while playing that must be found again | An item the party dropped, a creature a shaman raised, one condition on a hero, a creature that has left its home area (rule 12) | Made | In the frame it is made |

Containers, mechanisms, people and spots are not special to this system.
Each is a placed thing with a kind; its owning system (23, 14, 38, 3) says
what the kind does.

**2. These things never have an identity.** Effects and their pieces, shots
in flight, sounds, the pictures of creatures and heroes, HUD pieces, a
creature's body lying where it fell, and anything else that lives only while
it is seen. They cannot be saved, cannot be pointed at by a lasting thing
(rule 9) and are gone when the party leaves the area or a game is loaded.
Their owning documents already say so (Hits, damage and defence, rule 28;
Combat presentation and feedback, rule 54; Sound playback and mix, rule 26;
the HUD, rule 42).

The numbers and handles the game gives things while it runs are not
identities either: a creature's placement number (Creature roster and threat
reading, rule 2), a bearer's handle, a slot in a list. They may differ the
next time the area is loaded. No system saves one or finds a lasting thing
by one. A creature placed by a rule (rule 11) has such a handle and, unless
47 gives it a made id, no identity of its own.

**The rules of identity**

**3. An id has one of three forms, told apart by the id alone.** These are
ADR-0003's (Decision 1); this document adds only the spelling rule.

- **Placed**: the area's name, a stroke, and the rest, written by a person
  or proposed by a tool: `gorge/shrine/head_of_the_fall`. The first part
  always names the thing's area.
- **Made**: the id of what made it, then `#`, a word for what was made, `#`
  and a number: `game/party#drop#3`. Only made ids hold `#`.
- **Game-wide**: `game`, a stroke, and the rest: `game/party/hero/2`. No
  area is named `game`.

Spelling. A written id uses only the small letters a to z, the digits, `_`
and the stroke, and is at most `id_length_max` (96) characters long. A
tool that proposes an id for a new placement writes it as the area, the
kind and a name: `gorge/chest/under_the_stair` (ADR-0001, Decision 4). The
spelling rule asks the record for a new check (Open Questions); its reason
is that ids are typed by hand on marks, in lists and in links and must
compare equal letter for letter: two ids that differ only in a capital
look like one thing to a person and are two to the game.

**4. An identity is given once, in writing, and by nothing else.** A placed
thing's id is the text written on its mark. It is never worked out from the
mark's name in the editor's tree, its position, its order among its
neighbours, or any number the engine gives it. A made thing's id is given
by rule 10. A game-wide id is fixed when its owning system is built.

**5. An identity never changes and is never used again.** Each area keeps a
committed list of every id it has ever used, each with its kind and one of
three statuses:

- **Live**: the thing is in the world.
- **Put away**: the thing is not in the world now and may come back. Its
  state in every saved game is kept untouched until it does (rule 29).
- **Retired**: the thing is gone for good. Its id is never given to anything
  again, and its state is dropped from a saved game the next time that game
  is loaded.

Live and retired are the records' (ADR-0001, Decision 9; ADR-0003, Decision
4). Put away is added by this document and asks the records for a third
status. The reason is the project owner's way of working: with two statuses
the only way to take a thing out is for good, and a chest taken out and
later set back would have to be a new chest, full again for a player who
had emptied it. A retired id never becomes live or put away again; put away
and live may change into each other any number of times. A game-wide id
is in no area's list and has no status: its thing is in the world for as
long as its owning system declares its kind, and cannot be retired.

**6. One thing has one kind and one owning system.** The kind is written on
the thing's mark and in the area's list, and the two must agree. Each kind
is declared by exactly one system; a second system that tries to declare
the same kind is refused when the game starts, and the game does not go on
(Edge Cases). A system that needs to remember something about another
system's thing follows rule 18.

**7. What the project owner may do by hand, and what follows.** In every
row "state" means what each player's saved game holds for the thing.

| The project owner | What the build does | What a saved game does |
|---|---|---|
| Moves a thing, any distance, within its area | Nothing | Its state stays with it |
| Renames it in the editor's tree, moves it under another group, changes the order of things | Nothing | Its state stays with it |
| Changes its settings | Nothing | Its state stays with it; what the new settings mean for old state is its owning system's rule |
| Lets the editor save the layout again, or builds the area again | Nothing | Its state stays with it |
| Adds a new thing with a new id | Lists the id as live | It starts fresh (rule 15) |
| Copies a thing | Refuses the build until one of the two has an id of its own, naming both marks; a tool proposes one | The mark that keeps the id keeps the state; the other is a new thing and starts fresh |
| Takes a thing out for now (removes its mark, marks its id put away) | Nothing more | Its state is set aside and kept (rule 29) |
| Puts it back (restores a mark with the same id and kind, marks it live) | Nothing more | Its state comes back exactly, with what a rest would have cleared already cleared |
| Deletes a thing for good (removes its mark, marks its id retired) | Refuses the build if the mark is gone and the id is still live, naming the id | Its state is dropped, with a line in the load's report (rule 30) |
| Adds a thing again after retiring it | Refuses the retired id; the thing must take a new id | It is a new thing and starts fresh. Besides a change of kind marked fresh (the next row), this is the one way a thing once taken can come back, and it is the project owner's choice, made knowingly |
| Changes a thing's kind and says so in the list | Accepts it only when the list also says which is meant. **Fresh**: the build warns, naming the id, that the thing starts fresh for every player. **Carried**: a step carries its state to the new kind (27's, ADR-0003 Decision 10) | Fresh: the old kind's state is set aside and the thing starts fresh as its new kind; changing back restores the old state. Carried: its state stays with it. Either way a thing that was removed for good stays removed (rule 36) |
| Changes a thing's kind without saying so | Refuses the build, naming the id and both kinds | |
| Changes the text of an id | Refuses the build: the old id is live with no mark and the new one is not listed | A wrong id is put right only by retiring it, listing the new one and a step that carries saved state across (27's, ADR-0003 Decision 10). Without the step the old state is dropped |
| Moves a mark into another area's layout | The same as changing its id, because an id names the area a thing is placed in | As the row above |
| Renames, splits or joins areas | Refuses unless the same step is supplied | With the step, every state comes home |
| Removes a whole area | Keeps the area's list of ids and ships it with no layout, every id marked retired or put away; refuses the build if the list is gone. Writes the area's name on the list of removed areas, and refuses any later area that takes that name (rule 13) | As for single things: state under a retired id is dropped, state under a put-away id is set aside. A thing made while playing that lies there is stranded (rule 29). A saved game whose party stood in it fails to load under rule 33's default: the one hand edit that can stop a saved game loading |

Nothing in this table can lose a thing the project owner did not delete,
and nothing can make one thing two. Two rows carry a cost the project
owner must know of: a change of kind marked fresh, which the build warns
of, fills a chest again for every player; and removing a whole area stops
the load of any saved game whose party stood in it (rule 33).

**8. The build refuses a mistake by name, and the game checks again.** Each
of these stops the build of an area with one line that names the id, says
what is wrong and says what to do: a mark that must have an id has none;
two marks or parts share an id; an id is not in the list; an id is retired
or put away and a mark still carries it; a live id has no mark or part; a
kind differs from the list's; an id does not begin with its area's name; an
id holds `#`; an id breaks the spelling rule of rule 3; a link (rule 9)
names an id that is not in any area's list, or is retired; an area that was
removed has no list left; a new area takes the name of a removed one; a
kind is changed in the list without the word fresh or carried (rule 7). A
link to an id that is put away is a warning, not a refusal, and so is a
change of kind marked fresh. An area whose list holds more
than `place_records_warn` (500) live ids is a warning too.

The first eight are the records' checks (ADR-0003, Decision 4), with "or
put away" added; the checks on spelling, on links, on removed areas and on
a change of kind ask the records for more (Open Questions). When a game is loaded the same checks run again on what the
build shipped, and a build that fails them is refused: a mistaken id that
slipped through would hand one thing's state to another, and nothing later
could see it.

**9. A link is an id held by another thing.** A lever that works a gate, a
person who stands at a spot, an item that lies in a chest, the shrine the
party returns to: each is one thing holding another's id, in its mark's
settings (an authored link) or in one of its fields (a saved link).

- A link holds an id and nothing else: never a position, a path in the
  editor's tree or a number.
- An authored link is checked by the build (rule 8).
- A saved link is declared as a link by its owning system, so that a step
  which changes ids (rule 7) can change it too. The record has no such
  declaration yet and is asked for one (Open Questions).
- A link whose thing is not in the world now (retired, put away, set aside
  under rule 29, removed, or never there) reads as **nothing there**. The
  holder then does what its own document says for nothing there. It never
  acts on another thing instead, and the game never stops for it. The first
  time each such link is read after a load, it is reported once.
- A thing with no identity (rule 2) cannot be linked to.

**10. A thing made while playing takes its id from its maker.** The id is
the maker's id, a word for what was made, and a number one higher than any
the maker has used (formula 3). The numbers a maker has used are kept for
good, apart from the maker's own record: they are not cleared by a rest,
and they survive the maker being set aside, put away or retired. So a made
id is never given twice within one line of play, even after the thing it
named was removed.

- Whether a thing was made is told from its id (it holds `#`), never from
  its kind: a creature raised by a shaman and a creature placed by hand may
  be of one kind.
- A made thing has an area of its own, where it is now, set by its owning
  system (rule 12).
- A made thing is kept by the classes of its own fields (rule 16). One with
  nothing but lost-on-unload state is gone when the party leaves its area.
- A made id must fit in a text field (`saved_text_max`, 256 characters), so
  that a link can hold it. A request that would make a longer id (a thing
  made by a thing made by a made thing, many times over) is refused and
  reported, and the asking system leaves things as they were.
- At most `made_records_max` (1,500) made things with a record may exist at
  once. At that limit a request to make another is refused and reported,
  and the asking system leaves things as they were (an item that cannot be
  dropped stays in the pack). This is a guard against a mistake that makes
  things without end, not a limit a player should meet. A system whose
  honest use could come near it (22's pack, 33's seen ground, 40's lines)
  says so in its own document, with a count, and the limit is then raised
  or kept for each maker instead of for the whole game. Both refusals ask
  the record for something it does not have (Open Questions).
- A list kept in a saved game (a hero's conditions, in order) is a set of
  made things, one for each entry, each with a field for its place in the
  list (ADR-0003, Decision 2). One bad entry is then set aside alone.
- Loading an earlier saved game abandons everything made since. Its numbers
  may be given again; that line of play no longer exists.

**11. Creatures placed by a rule are remembered on the rule's record,
unless 47 gives them ids.** Where creatures are placed not one by one but
by a rule ("five darters in this wood"), the rule's mark is the lasting
thing (rule 1). This system offers 47 Creature population two ways to
remember such creatures, and decides neither:

- **On the rule's record.** What must be remembered for the pack (how many
  are dead until the next rest, whether the pack is dealt with for good) is
  a field of the rule. The creatures themselves have no ids.
- **As made things.** The rule makes each creature under rule 10, with an
  id of its own (`wood/pack/darters#creature#2`), kept as the classes of
  its fields say.

The default until 47 is written is the first: creatures placed by a rule
are made each time the area is loaded and have no identity of their own,
which is what Creature behaviour's rule 40 and the roster's rule 24 do
today. A creature that must be remembered as itself is placed by hand, or
47 takes the second way.

Two things hold whichever 47 chooses. A thing made by a creature that has
no id of its own (a creature it summons, a thing it drops) is made under
the rule's id, which is its maker for rule 10. And a rule's mark is not a
creature's mark, so the build's checks on creatures do not see what a rule
places: how many a rule may place, counting them against ADR-0013's
`creatures_awake_max`, and checking the ground they are placed on are 47's
and the build's, and are asked of them (Open Questions).

**12. A placed thing never leaves its home area as itself.** A placed
thing is in the area its id names, its home, for as long as it is that
thing (ADR-0003, Decision 1). A request to move it to another area is
refused and reported. A made thing and a game-wide thing are where their
owning system last put them, or in no area; the owning system moves one in
the frame it moves, and before the party leaves when the thing travels
with the party (ADR-0008, Decision 9). Lost-on-unload state is cleared by
where a thing is.

A placed thing that can leave its home (a creature that follows the party
into the next area, if 47 allows one) leaves as a new thing. In the frame
it leaves, as one deed (rule 20), its owning system:

1. makes a made thing in its stead (rule 10), with the placed thing as its
   maker, carries over whatever must be kept, and puts it where it now is.
   If the make is refused, nothing is written: the thing stays at home and
   does not follow;
2. removes the placed thing's record for good (rule 36), so that in this
   game the home area no longer builds it from its mark.

The make comes first because it can be refused and a removal for good
cannot be undone. Both are written or neither is. From then on the thing
is the made one,
and it lies wherever its owning system puts it. If the made thing later
ceases to be, the placed thing stays removed in that game, as a placed
item picked up does. A new game, and any saved game in which it never
left, has it at home.

When an area is built, each owning system builds the placed things of its
kinds whose records are not removed, and the made and game-wide things of
its kinds that the store lists in that area (rule 35). So a thing is built
in exactly one area or in none: never twice, and never lost between two.

A thing meant from the start to live in more than one area (a person who
comes to live in the sanctuary) is better made a game-wide thing, and the
places it may stand are marked spots it links to. Whether any placed thing
of a kind may leave its home is its owning system's to say.

**13. An area and a region have identities too.** An area's identity is
its name; a region's is the name 3 gives it. A lasting fact about an area or
a region as a whole (that it has been entered, that its entrance has been
played, what of it the map shows) is kept in a game-wide record named after
it, one for each system that keeps such a fact, so that rule 6 holds. An
area that has never been entered has no such record, and reads as fresh.

Until ADR-0003 fixes the spelling, such a record's id is written `game`,
the system's word, `area` or `region`, and the name: `game/map/area/gorge`.
A step that renames an area (rule 7) renames these records with it, and
the old name joins the list of removed names: no later area may take it
while older saved games may still hold entries under it.

An area's or a region's name is never given to another area or region,
even after the first is removed. The build keeps the list of removed
areas and refuses a new area that takes one of their names (rule 8).
Otherwise a new chest in a new "gorge" could be handed what a player did
to an old chest in the old one.

**The store and what lasts**

**14. One store holds every record, for the whole kingdom.** A record is
found by its thing's id and by nothing else. The store holds the records of
areas that are not loaded as well as of the one that is. It is the only
thing a saved game is made from and the only thing a load fills. It gives
what it holds no meaning: it does not know that `open` on a gate matters
more than `open` on a barrel.

**15. Every field is declared by its owning system, once, when the game
starts.** A declaration gives the kind, the field's name, its class (rule
16), what sort of value it holds, and the value it has when nothing was
ever written (its **default**). A field that was not declared cannot be
written, kept or read.

- A value is checked when it is written, and a value that does not fit is
  refused and reported; a bad value never enters the store.
- A system that mends a saved value when it builds from the store (Heroes
  and party brings a number back into range and goes on; its Edge Cases)
  declares that field as wide as its sort of value allows. Otherwise a
  value it would have mended sets the whole record aside first (rule 29).
- A field holds one plain value. The sorts of value, and what each may
  hold, are ADR-0003's (Decision 2: yes or no, a whole number, a number, a
  text, a name, a point in space). There are no lists (rule 10).
- A text field holds an id or a key, never words, except words the player
  typed (a hero's name); it is at most `saved_text_max` (256) characters. A
  saved text never names a file, a script or anything that could be run
  (rule 40).
- A kind has at most `fields_per_kind_max` (24) fields. A kind that needs
  more is two kinds of thing.
- **A thing with no record is fresh**: every field reads as its default,
  and the thing is as the project owner placed it. A new thing, a thing in
  an area never entered and every thing in a new game are fresh.

**16. Three classes say when a field is cleared.** Clearing a field puts it
back to its default.

| Class | In a saved game | Cleared by | For example (each owning system decides its own) |
|---|---|---|---|
| **Permanent** (the record's "kept for good") | Yes | Its owning system only, by a rule in its own document | A gate opened; a chest emptied; a master found; where the party stands; a hero's record |
| **Reset on rest** | Yes | Its owning system, when it decides a rest (or another moment it names) resets it (rule 25) | A creature dead until the party next rests |
| **Lost on unload** | No | This system, when the party leaves the thing's area (rule 24); and by any load or new game | Where a creature stood; whom it was chasing; a raised creature |

These are the three of the systems index and of ADR-0003 (Decision 3), and
there is no fourth. A system need not declare lost-on-unload state at all:
whatever a system holds by itself and does not declare is lost in the same
way, and that is how every written document that says "nothing is saved"
works today. It declares such a field only when another system or a test
must read it from the store.

**17. State lives at one of three scopes.**

| Scope | What it is | Where it is kept | What clears it |
|---|---|---|---|
| The world | A fact about the game as a whole or about a thing no area holds | A game-wide record | Its class, by rule 16; never by leaving an area, unless its owning system has put the thing in that area (rule 12) |
| An area or a region | A fact about that area or region as a whole | A game-wide record named after it (rule 13) | Its class |
| A thing | A fact about one placed or made thing | That thing's record | Its class; lost-on-unload fields go when the party leaves the thing's area |

A reset may be asked for every thing of a kind at once, or thing by thing
(so: for one area, for one region, for one pack). Rule 35 gives the
questions an owning system uses to choose which.

**18. Only the owning system writes; any system may read.** A system
writes fields of the kinds it declared and no others, and the store refuses
anything else. A system that must remember something about another
system's thing has two ways, and no third:

- it asks the owning system to keep a field for it, written at its request;
  or
- it keeps records of its own that link to the thing (rule 9).

It never writes the other system's record, and two systems never declare
one kind.

**19. A fact is written when the deed is done; a running value is gathered
when it is needed.**

- A **fact** changes at one moment: a gate opened, a chest emptied, a
  creature killed for good, a person met. Its owning system writes it to
  the store in the frame the deed is done.
- A **running value** changes all the time: where the party stands, a
  hero's health, how long a condition has left. It lives in its owning
  system and is written to the store only at a **gathering**: just before a
  game is saved, and just before the party leaves an area. Nothing is
  written every frame.

Which of a system's values are facts and which are running values is said
in its own document (rule 22). The order of the gathering is 27 Save and
load's (ADR-0005, Decision 6).

**20. One deed, one frame.** Everything a deed changes is written within
the frame of the deed, by every owning system it touches. A game is saved
only between frames with the world stopped (27; the architecture, section
5.3), so no saved game can hold half a deed.

- Taking something from a thing is one deed with two sides and one order.
  First the giver's owning system asks the taker's whether it can take the
  thing; the question changes nothing. On no, nothing is written. On yes,
  the two facts are written together as one deed: the giver's (the chest
  emptied, or a placed item's record removed for good) and the taker's
  gain. The store applies both or neither, in that frame, and never
  through an answer that arrives later. Whatever carries the write out,
  the side that can be undone is written first and a removal for good is
  always written last, because a removal cannot be taken back (rule 36).
  The record has no write that spans two owning systems today and is asked
  for one (Open Questions).
- A thing that can be used up is used up at most once: its owning system
  checks and writes in one step, so a second request in the same frame
  finds it already used and gets nothing.
- A deed that takes time (a gate swinging open) is written as done at the
  moment its owning system names, and at no other. Saved a moment earlier,
  it has not happened; saved a moment later, it has, and the thing is shown
  in its finished state after a load. Where a mover stands in between is a
  running value, kept only if its owning system declares it.

**21. What never lasts.** Whatever a declared field does not hold is not in
a saved game. In particular: final values and modifiers of heroes (rebuilt;
Heroes and party, rule 20); hands and acts in progress (Hero actions, rule
30); shots (Hits, damage and defence, rule 28); granted immunities
(Conditions, rule 25); where each source of chance stands, of which only
the game's one seed is kept (ADR-0005, Decision 7); effects, sounds and the
HUD (rule 2); everything the build made of an area; and options and
bindings, which are Settings' and live in files of their own.

**22. Every system's document says what it keeps.** This is the systems
index's contract "What is saved". For each kind it declares, a system's
document states: each field, its class, its sort of value and its default;
whether it is a fact or a running value; whether the kind is **the
player's** or **the world's** (rule 31); and what the system does when a
link of its own reads nothing there (rule 9). A kind declared the player's
has at least one permanent field, so that nothing of the player's is ever
removed merely because the party left its area; a kind declared otherwise
is refused when the game starts. A document that keeps nothing
says "nothing", as several already do. This document keeps one thing of its own
(the numbers of rule 10) and holds no other system's data.

**The moments at which state changes**

**23. State changes at these moments and at no others.**

| Moment | What this system does | What it offers the owning systems |
|---|---|---|
| A deed is done | Checks and stores each fact written (rule 19) | The write itself |
| The party is about to leave an area | Nothing by itself; 27's gathering runs first (rule 19) | Their last chance to write running values and to move a thing that travels with the party (rule 12) |
| The party has left an area | Clears every lost-on-unload field of the things in that area, and removes the things that had nothing else (rule 24) | Nothing: they are not asked |
| The party rests | Nothing by itself (rule 25) | A reset of their reset-on-rest fields, by kind or thing by thing |
| The party is defeated and returns | Nothing by itself (rule 26) | The same reset, if 15 or 47 calls the return a rest |
| A staged moment plays | Nothing by itself (rule 27) | The write of the fact that it has played |
| A game is saved | Nothing: the store is read, not changed (27) | Their running values are gathered first |
| A game is loaded | Replaces everything it holds with what the saved game held, reconciled with the world as it is now (rules 28 to 34); tells every system once, afterwards | The report of what changed (rule 37) |
| A new game begins | Empties everything; tells every system once | Every thing fresh |

**24. Leaving an area.** The unit is the whole area, never a piece of it:
an area is loaded whole (ADR-0008, Decision 2), and if pieces of an area
ever come and go by themselves, nothing is cleared until the last piece has
gone (ADR-0003, Decision 3). The order is fixed (ADR-0008, Decision 8):
travelling things are moved, running values are gathered, every system is
told the area is left, and then this system clears. Permanent and
reset-on-rest state of the area's things stays in the store, unloaded and
untouched, until the party comes back or a game is loaded.

**25. A rest.** This system does nothing when the party rests. 15 Rest
shrines, defeat and return announces that the party rested; each system that
owns reset-on-rest fields hears it and asks for its own to be cleared, all
of a kind or thing by thing, as its document says. A system may ask for the
same reset at any other moment its document names.

The default until 15 and 47 are written: nobody asks for a reset, and no
creature keeps anything. Every creature is alive, whole and at home each
time its area is loaded, as Creature behaviour's rule 40 and the roster's
rule 24 say today. Whether the dead stay dead, until a rest or for good, is
47's to decide; both answers are one declared field away (reset on rest, or
permanent).

Why this default is no way to grow. Under it a creature can be fought
again by walking out of its area and in, at the cost of one Loading and no
rest. Today that earns nothing, because of the roster's rule 7: "Killing
earns nothing by itself. No experience, no growth and no coin is given for
a death." What a creature may carry is 23 Placed rewards and loot's to say
(the same rule), and nothing is said yet.

So one thing is binding while this default stands. **A find**, in this
document, is anything the player keeps for good and can gain only once: an
item or a reward set in the world by hand, a person or a master met, a
thing that opens the sealed heart, a shortcut opened, a fact learned.
Until 47 and 23 are written, anything at all that a creature gives is
given once, by a permanent fact on the creature itself if it was set down
by hand, or on the rule that placed it (rule 11). A find never hangs on a
creature that comes back. The concept rules out "respawn farming as the
best way to grow"; this is where that is kept until 47 and 23 write their
own rules.

**26. A defeat and the return.** This system does nothing when the party
is defeated. What a defeat does to the world is 15 Rest shrines, defeat
and return's, and what it costs is 24 Attrition and supplies'. This system
offers them three things: any owning system may write or clear its own
fields at that moment; a return may be treated as a rest (rule 25); and a
rolling back of the world, if either ever wants one, is a load of a saved
game and nothing else, since the store keeps no second copy of the past.

The default until 15 and 24 are written: a defeat changes nothing held
here. What the party did before it fell stays done: the gate it opened is
open, the chest it emptied is empty. This default is the concept's "Places
that killed you become routes".

**27. A staged moment.** That a staged moment (an entrance, a villain's
fall) has played is a fact like any other, written by its owning system at
the moment it names. A moment cut short before that write (the game was
closed, a game was loaded) has not played and plays again. This document
advises the write at the moment's end, so that nothing half seen counts as
seen; 39 Staged entrances decides.

**28. A new game and a load.** A new game empties the store. A load
replaces its whole content. Either way every system then starts from what
the store holds, in the same manner: fresh after a new game, as saved after
a load.

- A load whose reading fails for any reason leaves the store exactly as it
  was, never half filled (ADR-0003, Decision 12). A load that fails after
  the store was refilled (the area cannot be built) leaves the store
  refilled and the game at Loading's failure (Game flow, rule 18), never
  in play.
- After a load nothing remains of the play that was abandoned, the numbers
  of rule 10 included.
- The store is never swapped for another: every system keeps the one it was
  given when the game started.
- Filling the store is not a deed. No system announces, sounds or plays a
  deed because of a load or a new game: a gate that was open is shown open,
  with no swing and no sound.

**A saved game meets an edited world**

**29. Each record in a saved game has exactly one outcome when it is
loaded.** The world is what the build shipped: every area's list, read for
all areas at once, loaded or not.

| The record's id, in the world as it is now | Outcome | In words |
|---|---|---|
| Game-wide, and its kind is still declared | **Loaded** | |
| Made, and its kind is still declared | **Loaded**, whatever has become of its maker. If the area it lies in is no longer in the world, it is also **stranded** | A dropped item outlives the creature that dropped it |
| Placed, live, same kind | **Loaded** | The ordinary case, whatever was moved or renamed |
| Placed, live, another kind | **Set aside** under its old kind; the thing starts fresh as its new kind. A removal is the exception: a thing removed for good stays removed under any kind (rule 36) | A chest that became a barrel |
| Placed, put away | **Set aside** | Taken out for now |
| Placed, retired | **Dropped**, with a line in the report | Deleted for good |
| Placed, in no list (its area or its id is from a newer world, or the area was removed without retiring its ids) | **Set aside** | Kept for the world that knows it |
| Any id whose kind no system declares any more | **Set aside** | A kind withdrawn |
| Unreadable or holding a value that does not fit | **Set aside**, whole | Damage, or a hand edit gone wrong |

And each thing in the world:

| The thing | Outcome |
|---|---|
| Has a loaded record | As saved |
| Has no record, and an entry set aside under its id and its present kind | **Restored** from the set-aside: its permanent fields as they were, its reset-on-rest fields cleared (a simplification: rests are taken to have passed, whether or not one has) |
| Has neither | **Fresh** |

A game-wide thing that its owning system had put in an area no longer in
the world is stranded in the same way as a made one. An id may hold one
live record and entries set aside under other kinds at the same time; an
entry is restored only when no live record holds its id (ADR-0003,
Decision 6).

**30. Whole or not at all, and nothing vanishes without a line.** A record
is loaded whole or set aside whole, never in part. Every record in a saved
game is, after the load, loaded, set aside or dropped, and the load's
report says which for each one that is not simply loaded (formula 2). What
is set aside is written into every later save unchanged and tried again at
every load. The only ways out of the set-aside are to be restored, to be
dropped because its id was retired, or to be replaced by a newer entry for
the same id and kind; each leaves a line.

**31. The player's and the world's.** Each kind is declared the player's or
the world's (rule 22).

- **The player's** is what a player would count among what they have: the
  heroes, what the party carries and has put down, what it has learned,
  where it stands, the shortcuts it has opened, the people it has brought
  home. The concept names them as the player's investment.
- **The world's** is everything else: where a creature was, a door a
  creature left open, a chest never touched.

The report marks every line that concerns a record of a player's kind:
dropped, set aside, stranded, or holding a link that reads nothing there.
The mark is what this system offers 27 Save and load. What the player is
told, in which words and where, is 27's to decide.

The default this document asks for until 27 is written: the player is told
of the marked lines, in plain words, once, when the game is loaded, and of
no other line. If nothing of the player's was affected, the player is told
nothing, however much of the world changed.

The mark asks the record for one more property of a kind (Open Questions).

**32. The set-aside is kept without limit, and watched.** This system
never trims it. When a load ends with more than `set_aside_warn` (500)
entries set aside, the report says so in one line that is not for the
player. Whether and when old entries are trimmed is 27's (ADR-0003, "Not
decided here").

**33. Where the party stands after a load is not decided here.** Where the
party stands is the player's, and is held as links and points by the
systems that own them: the area (3's fact), and the point, the facing and
the last safe ground (Party movement and camera, rule 23). This system
keeps them, hands them back unchanged, and answers whether the area named
is still in the world (rule 35). An edited world can leave any of them
unusable: the area gone, the ground moved, a wall where the party stood.
What is done then is 27 Save and load's and 3's to decide, with Movement.

The default until 27 and 3 are written is what the written documents and
records already do. The party is placed at the saved game's own point by
Movement's rule 18: the nearest free ground within its `place_search`, or
else the placing is refused and reported. An area that is no longer in the
world fails the load (ADR-0008, Decision 4); the saved file is untouched
and the game follows Loading's failure (Game flow, rule 18).

This document thinks that default hard on a player after an update, and
puts a gentler order to 27 and 3 in Open Questions. It is a proposal and
decides nothing.

**34. Older and newer.**

- **A saved game from an older world** (the usual case after an update):
  rule 29. New things are fresh; things gone are dropped or set aside;
  everything else is as saved.
- **A saved game from a newer world of the same game** (a thing or an area
  this build does not have): its records are set aside, kept in every later
  save, and restored when a build that has them loads the game.
- **A saved game from a newer version of the game itself**: nothing is
  read and nothing in the store changes. It is never called damaged, and it
  is kept for the newer game (ADR-0003, Decision 8). What the player is
  shown is 27's.
- **A field added since the saved game was made**: reads as its default. A
  field removed, renamed, retyped or moved between classes needs a step
  that 27 owns (ADR-0003, Decision 10); without the step the build's own
  checks fail before any player sees it.

**Asking and hearing**

**35. Any system may ask.** Asking changes nothing.

- What a field of a thing holds (its default, if nothing was written), and
  whether the thing's record was removed for good.
- Which things of a kind have a record, and which records lie in an area.
- Whether an id names a thing that is in the world now, and its kind there.
  This is answered for every area, loaded or not.
- Whether a thing was made while playing (rule 10).
- What the last load changed: the report, as a whole or for the asker's own
  kinds.

The third question asks the record for an answer it does not offer yet
(Open Questions).

**36. Only an owning system may change, and only its own kinds.** It may:
declare a kind and its fields (when the game starts, and at no other
time); write a field; clear a field; remove a thing's record for good (a
placed item picked up stays gone; a made thing that is used up ceases to
be); move a made or game-wide thing to another area (rule 12); make a
thing (rule 10); and ask for its reset-on-rest fields to be cleared (rule
25). Each request is answered yes or no in the same frame, and a no is
reported with its reason.

A record removed for good is removed by id, not by id and kind. The thing
stays removed under any kind its id is later given, and is not built, so a
change of kind made by hand can never give back what a player took. Only
retiring the id ends the removal, and a retired id is never used again
(rule 5). The record keeps a removal by id and kind today and is asked to
change (Open Questions).

**37. The store announces one thing.** "The store was refilled", once
after every load that succeeds and once after every new game, with the
load's report (empty after a new game). Every system that keeps state
reads it then. A load that fails announces nothing.

The store announces no single fact. That a gate opened is announced by the
system that owns the gate, to whoever listens; the store is not a second
voice for the same news. A system that wants to know of another's deed
listens to that system or asks under rule 35.

**38. How much the game can afford to remember.** The size and time of a
saved game are ADR-0013's (Decision 6: at most 2 MB, written in at most 500
ms, never inside a frame of play), the store's share of memory is
ADR-0013's (32 MB), and the hard refusal of a file is ADR-0003's (64 MiB).
This document owns none of those figures. It owns the planning count that
keeps design inside them: at most `lasting_records_max` (6,000) records in
the store, set-aside entries included, at a planned
`record_bytes_planned` (300) bytes each (formula 1). Passing the count
refuses nothing in play: it is reported once at each gathering while it
lasts, and the build of the whole world warns when the live ids of all
areas together pass it. An area with more than `place_records_warn` live
ids is flagged by the build (rule 8).

**39. What a test can read.** Everything, and in a fixed order: the table
of every declared kind and field; every record with every field; every
entry set aside; the numbers of rule 10; and the last load's report, line
by line. Two stores that hold the same things read the same, character for
character. No test needs to open a saved file to learn what the game
remembers.

**40. A saved game holds plain values and can run nothing.** Nothing in a
record is, or can be turned into, a piece of the game's code, a file to
open or a thing to build. A saved text that refers to content is an id or a
key looked up in a fixed table (ADR-0003, Decision 9). A saved game may
have been edited by hand or come from a stranger, and loading it can at
worst set records aside.

### States and Transitions

**The status of an id** (rule 5). One for each id an area has ever used.

| Status | Entered when | Left when | What holds |
|---|---|---|---|
| Not listed | The id has never been used | A thing is added with it | The id is free |
| Live | A thing is added with it; or a put-away thing is put back | The project owner puts the thing away, or retires it | The thing is in the world. Exactly one mark or part carries the id |
| Put away | The project owner takes the thing out for now | It is put back (to Live), or retired | No mark carries the id. Saved state is set aside and kept |
| Retired | The project owner deletes the thing for good | Never | No mark carries the id, and none ever will. Saved state is dropped at the next load |

Not valid: Retired to anything; Live or Put away to Not listed; any change
of an id's text.

**The outcome of a record at a load** (rule 29). One for each record in the
saved game and each thing in the world.

| Outcome | Reached when | What follows |
|---|---|---|
| Loaded | The id is in the world with the same kind, or is made or game-wide with a declared kind | The thing has its state as saved |
| Stranded | Loaded, and the area the thing lies in is not in the world | Kept and saved again; never shown; its owning system decides where it goes. Reported |
| Set aside | Another kind holds the id; the id is put away or in no list; the kind is no longer declared; the record cannot be read | Kept in every later save, tried again at every load. Reported |
| Restored | An entry set aside now matches a thing in the world by id and kind, and no live record holds the id | As saved, with reset-on-rest fields cleared. Reported |
| Dropped | The id is retired | Gone. Reported |
| Fresh | A thing in the world has no record and nothing to restore | Every field at its default |

A record has exactly one of Loaded, Set aside and Dropped. Stranded is a
mark on a Loaded record. A record removed for good (rule 36) is a Loaded
record that reads removed: it holds under any kind its id is given, is set
aside while its id is put away, and is dropped only when its id is
retired. Restored and Fresh are said of things, not of
records in the saved game.

**The store.**

| State | Entered when | Left when | What holds |
|---|---|---|---|
| Unfilled | The game starts | A new game begins or a load succeeds | Kinds and fields are declared; no record exists. No system reads state |
| Filled | A new game begins; a load succeeds | The game closes | Records may be read and written by rules 35 and 36 |

Within Filled, a new game or a successful load refills the store at once
and whole. There is no state in which it is half filled: a load prepares
everything apart and puts it in the store in one step, or changes nothing
(rule 28). Declaring a kind or a field is valid only before the first
fill.

### Interactions with Other Systems

This system is at the bottom of the game: it takes almost nothing and is
asked by many. For every system below, "keeps" means declares fields under
rule 15 and writes them under rule 36. A star marks a system whose document
is not written yet; its row says what this system offers, and decides none
of that system's rules.

**Systems whose documents are written**

| System | What it keeps here, by its own rule | What it hears or asks | Rules here |
|---|---|---|---|
| 2 Party movement and camera | The party's point, facing and safe ground: permanent, running values, the player's (its rule 23). The area the party is in is 3's fact | Gathered before a save and before leaving an area. After a load the party is placed by Movement's own rule 18; rule 33 here decides nothing | 16, 19, 33 |
| 6 Game flow | Play time: permanent, a running value (its rule 21) | "The store was refilled": play time is read back, or set to nothing on a new game | 19, 37 |
| 7 Heroes and party | Each hero's record and nothing else: permanent, the player's (its rules 2 and 20). A hero is a game-wide thing, found by slot | Built again from the store after "the store was refilled" | 1, 21, 31 |
| 10 Conditions | Each hero's conditions, as a list of made things in order, with how long the hero is still steadied: permanent, running values, the player's (its rule 25) | Rebuilt from the store in the party's building step. A condition it can no longer put back is dropped by Conditions and reported by it; that is Conditions' rule, not an outcome of rule 29 | 10, 19 |
| 8 Hero actions; 9 Hits, damage and defence; 30 HUD; 31 Combat presentation and feedback; 36 Sound playback and mix | Nothing (their rules 30, 28, 42, 54 and 26). All they hold is lost on unload in this system's terms | Nothing from this system. They hear of an area left and of a new party from the systems that own those | 2, 16, 21 |
| 12 Creature behaviour; 13 Creature roster and threat reading | Nothing in their first pass (their rules 40 and 24). A creature's number and handle are not identities (rule 2) | Nothing yet. What a creature keeps is 47's to decide with them | 2, 11, 25 |
| 1 Input and bindings; 29 Interface foundation | Nothing. Bindings and options are Settings'. The interface's rule that a saved game holds keys, never words, except words the player typed, is rule 15 here | Nothing | 15, 21 |

Movement's document names its class. Game flow's, Heroes and party's and
Conditions' say what is kept and not in which class; "permanent" in their
rows is this document's reading of them and of ADR-0005 (Decision 5), and
each is asked to say so itself (Open Questions).

**Systems still to be written**

| System | What this system offers it | What it must say in its own document | Rules here |
|---|---|---|---|
| 3 World structure and area loading * | Identities for areas and regions; the fact of which area the party is in; ids for marked spots; the order of leaving an area; the answer to "is this area still in the world" | Which areas and regions exist; what it keeps about an area as a whole; with 27, where the party is put after a load into a changed world (rule 33) | 1, 12, 13, 24, 33 |
| 14 Shortcuts and mechanisms * | An id for every mechanism and every moving part; links from a lever to what it works; permanent facts, so that a shortcut stays open | Which fact makes a shortcut open, the moment it is written (rule 20), what a lever does when its link reads nothing there, and that its kinds are the player's | 9, 16, 20, 31 |
| 15 Rest shrines, defeat and return *; 24 Attrition and supplies * | The moment of a rest as something owning systems reset on; a link to the spot the party returns to; rule 26's three offers and its default that a defeat changes nothing held here | Whether a return after defeat counts as a rest; what a defeat does and costs; which spot the party returns to and what happens when that spot is gone | 25, 26 |
| 47 Creature population * | An id for each creature placed by hand and for each rule that places creatures; rule 11's two ways to remember a rule's creatures; the three classes, so that "dead until a rest" and "dealt with for good" are each one field; resets by kind or thing by thing; rule 12's way for a creature that leaves its home | Which creatures are placed which way, what each keeps and in which class, what a rest resets and where, how many a rule may place and how the build checks them | 11, 12, 16, 25 |
| 22 Items, equipment and inventory *; 23 Placed rewards and loot * | Ids for placed items and containers; made ids for items put down; rule 20's two-sided deed so that nothing is taken twice or lost between a chest and the pack; links from an item to what holds it | What is in the pack and how it is kept, with a count (rule 10); what becomes of an item whose holder or area is gone (stranded, rule 29); whether a creature carries anything (rule 25); that these kinds are the player's | 10, 20, 25, 29, 31 |
| 38 People and conversation *; 16 The sanctuary *; 18 Skills and masters * | An id for each person, game-wide if they move between areas, with marked spots to stand at; permanent facts for "met", "found", "taught" | What is kept about a person, and by which of the systems that deal with them (rule 18) | 12, 18 |
| 17 Villain encounters *; 21 The sealed heart *; 39 Staged entrances *; 33 Map *; 40 Journal * | Permanent facts about a thing, an area or a region: a villain defeated for good, an entrance played, ground seen, a line written down | Each fact, its moment and its class; for 33 and 40, how many records they need (rule 10) | 10, 13, 16, 27 |
| 27 Save and load * | The store as the only thing a saved game is made from and filled into; the report, with the player's lines marked; what the store holds of where the party stood (rule 33) | The file, the slots, when a game may be saved, the gathering's order, every step that carries state across a change of ids, kinds or fields, what the player is told and shown, where the party is put after a load into a changed world, and whether the set-aside is ever trimmed | 14, 28 to 34 |

## Formulas

This system does little arithmetic. Its three formulas are a planning
count, a check that nothing vanished, and the number of a made thing.
`max` takes the larger of two numbers.

### 1. How full the store is

The store_fill formula is defined as:

`store_fill = (records + set_aside) / lasting_records_max`

`save_estimate = (records + set_aside) × record_bytes_planned`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| records | int | 0 and up | calculated | Records in the store now, of every kind and area |
| set_aside | int | 0 and up | calculated | Entries set aside now (rule 30) |
| lasting_records_max | int | 2,000 to 6,500 | data file | The planning count of rule 38 (6,000) |
| record_bytes_planned | int | 200 to 300 | data file | The planned size of one record in a saved game (300 bytes). A planning figure: the test world measured 186 bytes for small records; replaced by a measured figure when the first real save exists |

**Output Range:** `store_fill` is 0.0 in a new game and 1.0 at the planning
count; above 1.0 is possible and is reported, never refused (rule 38).
`save_estimate` is 1,800,000 bytes at the planning count with the starting
values; more is possible and is reported. The two knobs are held together
by one relation: `lasting_records_max × record_bytes_planned` must not
pass the size ADR-0013 allows a saved game (2 MB, taken as 2,000,000
bytes). Every pair inside the two safe ranges keeps it (6,500 × 300 =
1,950,000). A measured size above 300 bytes means lowering the count
first: at 600 bytes it could be at most 3,333.

**Example:** the smallest shippable game of the concept (the sanctuary,
three regions and two dungeons), taken as eight areas of 300 live things
each, gives 2,400 records if every thing had been touched. Add the party
and four heroes (5), every hero carrying the most conditions Conditions
allows (4 × `max_conditions_per_bearer`, 12, so 48), 20 facts about areas
and the game, 200 things made while playing and 100 entries set aside:
2,773 in all. `store_fill` = 2,773 / 6,000 = 0.46. `save_estimate` = 2,773 ×
300 = 831,900 bytes, under half of what ADR-0013 allows.

Not counted, because their documents are not written: the items in the
pack (22), the ground the map has seen (33), the journal's lines (40) and
what the heroes have learned (18). With no lists (rule 15), each of these
is a set of made records. Each system is asked for a count (Open
Questions). As an illustration only, and not a budget: 600 more records
between them would give 3,373, a `store_fill` of 0.56.

**Boundaries:** with nothing in the store both results are 0. With
`lasting_records_max` at 0 the division has no answer; the knob's lowest
value is 2,000 and a value below it is refused when the data is read.

### 2. Nothing vanished

The unaccounted formula is defined as:

`unaccounted = (records_in + aside_in) - (loaded + restored + aside_out + dropped + replaced)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| records_in | int | 0 and up | calculated | Live records in the saved game |
| aside_in | int | 0 and up | calculated | Entries the saved game carried set aside |
| loaded | int | 0 and up | calculated | Live records of the saved game that are live in the store after the load (stranded ones included) |
| restored | int | 0 to aside_in | calculated | Entries that came back from the set-aside into the world |
| aside_out | int | 0 and up | calculated | Entries set aside after the load, old and new |
| dropped | int | 0 and up | calculated | Records and entries dropped because their id is retired |
| replaced | int | 0 to aside_in | calculated | Older entries replaced by a newer entry for the same id and kind |

**Output Range:** always 0. Any other value is a fault of this system. It
is reported as a fault with the count, the load goes on, and every test
that loads a game asserts 0.

**Example:** the test world's case of an older world (its finding 13). A
saved game with 11 records and nothing set aside was loaded into a world
that had lost a chest, lacked another area's door and had retired one
wolf: 8 loaded, 2 set aside, 1 dropped. `unaccounted` = (11 + 0) - (8 + 0 +
2 + 1 + 0) = 0. Saved there and loaded into a world that has the chest
again: `records_in` 8, `aside_in` 2; 8 loaded, 1 restored, 1 still aside:
(8 + 2) - (8 + 1 + 1 + 0 + 0) = 0.

**Boundaries:** an empty saved game gives 0 = 0. A saved game that holds
only placed things, every one with a retired id, gives `dropped` =
`records_in` + `aside_in`.

### 3. The number of a made thing

The made_number formula is defined as:

`made_number = max(made_count, highest_in_use) + 1`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| made_count | int | 0 to 2^53 | calculated | How many things this maker has made in this line of play, of every sort, kept for good and never cleared (rule 10) |
| highest_in_use | int | 0 to 2^53 | calculated | The highest number in any id made by this maker that is in the store or set aside; 0 if there is none |

**Output Range:** 1 for a maker's first thing, then rising by at least 1
with each. The ceiling is ADR-0003's limit on a whole number, 2^53; a maker
that made one thing a second would reach it in some 285 million years, so
no rule is written for it. This formula is ADR-0003's (Decision 5), stated
here so that rule 10 can be tested; this document owns no figure in it.

**Example:** the party has put down two items and picked the second up
again. `made_count` is 2; the only id in use is `game/party#drop#1`, so
`highest_in_use` is 1. The next item put down is number max(2, 1) + 1 = 3:
`game/party#drop#3`. Number 2 is never given again. If a saved game edited
by hand held a count of 1 and a live `game/party#drop#7`, the next would be
max(1, 7) + 1 = 8.

**Boundaries:** both at 0 gives 1.

## Edge Cases

`systems-designer` lens applied by the authoring agent to the finished
rules and formulas. Every case names its condition and its exact outcome.

**The project owner's edits**

- **If a thing is copied in the editor and both marks carry one id**: the
  build is refused, naming the id and both marks. Nothing is guessed about
  which is the first. When one is given a new id, that one is a new thing.
- **If a mark is deleted and its id is left live**: the build is refused,
  naming the id, and says the two ways on: mark it put away, or retired.
- **If a retired id is written on a new mark**: the build is refused. A
  retired id never returns, so a thing deleted for good and wanted again is
  a new thing, fresh for every player.
- **If a thing is put away and later retired**: its set-aside state is
  dropped at the next load of each saved game, with a line.
- **If a thing is put away, the player plays on for a year, and the thing
  is put back**: its permanent state returns exactly; its reset-on-rest
  state is cleared; a link to it that read nothing there in the meantime
  reads the thing again.
- **If a put-away or retired thing held things of the player's** (items in
  a chest): those items are records of their own and are loaded. Their link
  to the chest reads nothing there, the lines are marked the player's (rule
  31), and what becomes of them is their owning system's rule (22, 23).
  This system never drops them.
- **If a placed item the player picked up has its kind changed**: it stays
  removed under its new kind and is not built. A removal is kept by id
  alone (rule 36).
- **If a chest the player emptied has its kind changed**: the build makes
  the project owner say fresh or carried (rule 7). Carried keeps it
  emptied. Fresh fills it again for every player, and the build's warning
  names the id and says so.
- **If a whole area is removed**: its list of ids stays in the build with
  no layout, every id retired or put away, so each saved record under it
  is dropped with a line or set aside. Nothing of it waits under a name
  that a new area could take.
- **If a new area is given the name of a removed area**: the build is
  refused, naming the area (rule 13).
- **If a thing's kind is changed as fresh, the new thing is used, and the
  kind is changed back**: each state returns to its own kind and neither is lost
  (rule 29). While both exist the id holds one live record and one entry
  set aside.
- **If an id is typed with a capital letter, a space or a `#`**: the build
  is refused, naming the mark.
- **If the project owner moves a mark so that a thing's saved state no
  longer suits its new position** (a lift's cage saved half way up a shaft
  that has moved): identity and state are untouched; whether the state
  still makes sense is its owning system's to judge. Where the party
  itself is put is 27's and 3's (rule 33).
- **If a build with a mistaken id list reaches a player anyway**: the game
  refuses that build when a game is loaded (rule 8) and shows Loading's
  failure (Game flow, rule 18). The saved game is not touched and loads in
  a corrected build.

**Two claimants**

- **If two systems declare the same kind**: the second is refused when the
  game starts, the fault names the kind and both systems, and the game does
  not go on to the title. This can only be a mistake in the game.
- **If one system declares the same field twice, or in two classes**: the
  second declaration is refused in the same way.
- **If a system writes a field of a kind it did not declare**: refused and
  reported; the store is unchanged.
- **If two systems each need to remember something about one thing** (a
  person who is also a master): one of them owns the kind; the other keeps
  records of its own that link to the person, or asks the first to keep a
  field (rule 18). Neither writes the other's record.
- **If one id holds a live record and entries set aside under other
  kinds**: all are kept. An entry is restored only when no live record
  holds the id and the world has the id with the entry's kind.
- **If a made thing and a placed thing are of one kind**: both load; they
  are told apart by their ids.

**Writing and reading**

- **If a value does not fit its field** (a number that is not a number, a
  whole number beyond what ADR-0003 allows, a text longer than
  `saved_text_max`): the write is refused and reported, and the field keeps
  what it held.
- **If the same field is written twice in one frame**: both writes are
  checked and the later one stands. The order of systems within a frame is
  fixed (ADR-0004), so the result is the same every time.
- **If the same thing is taken twice in one frame** (two requests reach a
  chest): its owning system checks and writes in one step, so the first is
  served and the second finds it emptied and gets nothing (rule 20).
- **If the taker in a two-sided deed cannot take** (the pack is full): the
  question is answered no and nothing is written. The chest still holds
  the thing.
- **If the store refuses one half of a two-sided write** (only a mistake in
  the game can cause it): neither half is applied, and a fault is reported
  (rule 20).
- **If a field is written for a thing whose record was removed for good** (a
  placed item already picked up): refused and reported.
- **If a field is written for a placed id the world does not have** (a
  mistake in the game): it is not written, and it is reported as a fault.
  This asks the record for a check (Open Questions).
- **If a field is asked of a thing that has no record**: the field's default
  is answered. Asking never makes a record.
- **If a thing is destroyed or removed while a mechanism still links to
  it**: the link reads nothing there from that frame on; the mechanism does
  what its document says for nothing there, and never acts on another thing
  (rule 9).
- **If a maker is removed, set aside or retired while things it made
  remain**: the made things stay and load. The maker's numbers are kept, so
  a later thing of the same maker never takes a used id (formula 3).
- **If `made_records_max` is reached, or a made id would be longer than
  `saved_text_max`**: the request to make the thing is refused and
  reported, and the asking system leaves everything as it was.
- **If the store passes `lasting_records_max`**: nothing is refused. One
  line is reported at each gathering while it lasts (rule 38).

**The moments**

- **If state is asked for an area the party has never entered**: every
  thing there is fresh and every field answers its default; the area's own
  record does not exist yet (rule 13).
- **If the party leaves an area in the frame a fact is written there**: the
  fact was written in its own frame, before the leaving began, and stays.
- **If a made or game-wide thing travels with the party**: its owning
  system moves it to the new area before the old one is left, so its
  lost-on-unload state is not cleared with the old area (rule 12).
- **If a placed thing leaves its home with the party**: it cannot go as
  itself. A made thing is made in its stead and then its record is removed
  for good, as one deed (rule 12). If the make is refused the thing stays
  at home. The home area no longer builds it, and the
  made thing is built once, where it lies.
- **If the game is saved between a placed thing leaving and its made
  thing being made**: it cannot be. Both are one deed in one frame, and a
  game is saved only between frames (rule 20).
- **If a thing has only lost-on-unload state when its area is left**: its
  record is removed. A link to it reads nothing there.
- **If a rest resets things in areas that are not loaded**: they are reset
  all the same. The store holds every area, and a reset by kind reaches
  them all (rule 17).
- **If a fact and a reset touch one field in one frame** (a creature is
  killed in the frame the party rests): the later write in the frame's fixed
  order stands (ADR-0004 fixes that order; no system chooses it). The
  owning system therefore makes the outcome the same either way, for
  example by never letting a reset clear a field written in the same
  frame, and says so in its document.
- **If the game is saved while a deed that takes time is under way**: the
  deed is saved as not done or as done, by rule 20, and never as half done.
- **If the game is closed or a game is loaded in the middle of a staged
  moment**: the moment has not played, and plays again (rule 27).
- **If the party is defeated in the frame it empties a chest**: both stand.
  The chest is empty and the party has what it held (rule 26).
- **If a new game is begun while a game is in play**: the store is emptied,
  the set-aside and the numbers of rule 10 included. Nothing of the old game
  reaches the new one. Whether the old game was saved first is 27's.
- **If a load fails**: while reading, the store is exactly as it was; after
  the refill (the area cannot be built), the store stays refilled (rule
  28). Either way the game follows Loading's failure (Game flow, rule 18)
  and never returns to play on a half-made world.
- **If the same saved game is loaded twice into the same build**: the two
  stores read the same, character for character (rule 39).

**A saved game meets an edited world**

- **If a saved game holds a thing the world no longer has**: rule 29:
  dropped if its id is retired, otherwise set aside and kept.
- **If the world holds a thing the saved game never knew**: it is fresh.
- **If a saved game comes from a newer world of the same game**: what this
  build does not know is set aside, saved again unchanged, and restored by
  a build that knows it (rule 34).
- **If a saved game comes from a newer version of the game**: nothing is
  read and nothing changes (rule 34).
- **If the area the party was saved in is gone, or its ground has moved**:
  this system reads the party's area as nothing there and marks the line
  the player's. What happens next is 27's and 3's. By the default of rule
  33, moved ground is met by Movement's rule 18 and an area that is gone
  fails the load.
- **If a hero's record cannot be read**: it is set aside whole like any
  other record. Heroes and party then finds fewer than four heroes and
  refuses the build (its Edge Cases, "does not hold exactly four heroes");
  the game returns to the title and the
  saved file is untouched. A game-wide thing has no status and can never be
  retired, so nothing in this system can drop a hero.
- **If the record that holds the game's one seed is missing or cannot be
  read**: the load is refused (ADR-0003, Decision 12).
- **If a newer entry is set aside for an id and kind that already has an
  older entry set aside**: the newer replaces the older, with a line.
- **If more than `set_aside_warn` entries are set aside**: one line says
  so; nothing is trimmed here (rule 32).
- **If a made thing lies in an area that is no longer in the world**: it is
  loaded and marked stranded, kept and saved again, and shown nowhere until
  its owning system moves it. If its kind is the player's, the player is
  told.

**Players looking for an advantage**

- **Save, empty a chest, load**: the chest is full again and the pack is as
  it was. Nothing is doubled, because both sides of the deed are in one
  store and are replaced together.
- **Put an item down, leave the area, come back**: if 22 declares what is
  put down the player's, it is still there, because a kind of the player's
  has a permanent field (rule 22). If 22 declares it the world's it may be
  gone, and 22's document must tell the player so. Either way it exists
  once or not at all.
- **Walk out of an area and in again to fight its creatures once more**:
  under the default of rule 25 they are back, and that is allowed. It
  earns nothing: the roster's rule 7 gives no experience, growth or coin
  for a death, and anything a creature gives is given once by a permanent
  fact (rule 25), so the second fight gives no second find. Whether a
  creature may ever give something each time is 47's, 23's and 24's.
- **Rest again and again to bring creatures back**: what comes back is 47's
  to decide. What this system guarantees is that a permanent fact (a find
  taken, a shortcut opened) is not undone by any rest.
- **Edit the saved file by hand**: a player can give themselves what they
  like in a game played alone. This system prevents only harm: a bad value
  sets its record aside, and nothing in a file can run (rule 40).

## Dependencies

**What this system depends on**

| System | Direction | Nature |
|---|---|---|
| 10 Conditions | This depends on it | Soft, as the systems index records it: Conditions' rule 25 is the first list kept in a saved game, and rule 10's "a list is a set of made things" was shaped on it. This system works without Conditions |

It calls no other system. Two things are handed to it that it cannot work
without, and neither is a call it makes: the list of ids of every area,
which the build writes (ADR-0001) and 3 World structure and area loading
hands over when the game starts; and the news that the party has left an
area, which 3 gives it (ADR-0008, Decision 8). 3 depends hard on this
system, so on paper the two point at each other. The index lists no
dependency of 26 on 3 because this system can be built and tested with a
list and a call supplied by a test; the pair is named here so that the
claim is honest, and is put to the index in Open Questions. Where the
party is put after a load is not this system's (rule 33), so it takes
nothing from 2, 15 or 27.

It rests on five technical records, which are not systems: ADR-0003 (identity and the store), ADR-0001 (marks, ids
and the list), ADR-0008 (when an area is left), ADR-0005 (who keeps what,
and the gathering) and ADR-0013 (what a saved game may cost).

**What depends on this system**

| System | Nature | What it uses |
|---|---|---|
| 2 Party movement and camera | Soft, by its own document | Its rule 23's values are permanent in this system's terms |
| 3 World structure and area loading | Hard | Identities of areas, regions and spots; the party's area; leaving an area |
| 14 Shortcuts and mechanisms | Hard | Ids for mechanisms and parts; links; permanent facts |
| 15 Rest shrines, defeat and return | Hard | The rest as a moment of reset; the return spot; rule 26's offers |
| 16 The sanctuary | Hard | People and services found, kept for good |
| 17 Villain encounters | Hard | Permanent defeat |
| 18 Skills and masters | Hard | Masters found and what they taught |
| 21 The sealed heart | Hard | The things that open it, each found once |
| 23 Placed rewards and loot | Hard | Finds taken once; the two-sided deed |
| 27 Save and load | Hard | The store and the report |
| 33 Map | Hard | What has been seen, by area |
| 38 People and conversation | Hard | Ids for people; what was said and met |
| 39 Staged entrances | Hard | That a moment has played |
| 40 Journal | Hard | What has been written down |
| 47 Creature population | Hard | Ids for creatures and rules; the classes; resets |

These are the fifteen of the systems index. Four more keep state here or
will, and the index does not show it yet: 6 Game flow (play time), 7 Heroes
and party (each hero's record), 10 Conditions (rule 25's record; the index
shows the link only in the other direction) and 22 Items, equipment and
inventory (the pack and what is put down). Each is soft for a written
system, since ADR-0005 already carries it, and is proposed for the index
at its next mapping pass.

**Both directions.** Party movement and camera, Conditions, Hero actions,
Sound playback and mix, the roster and Creature behaviour already name this
system in their own Dependencies or Interactions. Game flow and Heroes and
party name 27 Save and load only; each is asked to add a line for this
system (Open Questions). Two pairs point both ways and neither stops
either side being built: 26 and 10, which is soft in both directions
(systems index), and 26 and 3, described above.

## Tuning Knobs

Every value is in a data file. None is fixed in code. All eight are
"Limit" values: they guard against mistakes and plan the size of a saved
game. None shapes how the game plays, and a player should never meet one.

**The system's own values**

| Knob | Starting value | Safe range | Too high | Too low |
|------|----------------|------------|----------|---------|
| `id_length_max` (Limit) | 96 characters | 64–128 | Ids too long to read in a report, or to type by hand without a slip | An honest id of area, kind and name is refused. Works together with `saved_text_max` |
| `saved_text_max` (Limit) | 256 characters | 128–1,024 | One text field can swell a saved game | A made id no longer fits in a link. Must be at least `id_length_max` + 64, and at least Heroes and party's `hero_name_max` (14) |
| `fields_per_kind_max` (Limit) | 24 | 12–48 | One record outgrows `record_bytes_planned` and formula 1 misleads | An honest kind (a hero's record) is refused |
| `made_records_max` (Limit) | 1,500 | 500–3,000 | A mistake that makes things without end fills a saved game before it is caught | A player who keeps or puts down many things is refused. Must stay below `lasting_records_max`. To be set again when 22, 33 and 40 give their counts (rule 10) |
| `lasting_records_max` (Limit) | 6,000 | 2,000–6,500 | Formula 1's estimate passes what ADR-0013 allows a saved game. Bound to `record_bytes_planned`: their product must not pass 2,000,000 | The warning sounds in an honest world and is ignored |
| `record_bytes_planned` (Limit) | 300 bytes | 200–300 | The plan allows fewer things than the game could hold. A measured size above 300 means lowering `lasting_records_max` first, so that their product stays within 2,000,000 | The estimate flatters; a real saved game passes its size unseen. Replaced by a measured figure when the first real save exists |
| `place_records_warn` (Limit) | 500 | 200–1,000 | An area crowded with lasting things passes unremarked | Every honest area warns, and a warning always shown is not read |
| `set_aside_warn` (Limit) | 500 | 100–2,000 | A saved game drags a growing tail nobody hears of | The line appears after every ordinary update and is ignored |

A knob outside its safe range, or a pair that breaks its stated relation,
is refused when the data is read: every knob the broken rule names goes
back to its starting value, and the fault is reported.

**Values owned elsewhere that bound this system.** They are not copied
here and are not knobs of this document.

| Value | Owner | What it does here |
|-------|-------|-------------------|
| A saved game of at most 2 MB, written in at most 500 ms, never inside a frame of play | ADR-0013, Decision 6 | The size that formula 1 plans for |
| The store's share of memory, 32 MB | ADR-0013 | What `lasting_records_max` must also fit |
| A saved file over 64 MiB is refused unread | ADR-0003, Decision 7 | The hard limit behind the plan |
| The sorts of value a field may hold, and the limit of a whole number (2^53 either way) | ADR-0003, Decision 2 | Rule 15; formula 3's ceiling |
| `creatures_awake_max` (24 living creatures in the area held) | ADR-0013, Decision 8 | The most living creatures an area may hold, however they were placed. Counting what a rule places against it is asked of 47 and the build (rule 11) |
| `place_search` (2 m) | Party movement and camera | Movement's own search for free ground when the party is placed after a load (rule 33's default) |
| `max_conditions_per_bearer` (12) | Conditions | The most made things a hero's conditions can be (formula 1's example) |
| `hero_name_max` (14) | Heroes and party | The longest text a player types into a saved game |

## Visual/Audio Requirements

Not required for a `Persistence` system, and this system draws and sounds
nothing. Three things it asks of others so that it stays unseen:

- **A load shows states, not deeds** (rule 28). After the store is
  refilled, every thing is shown as it is: an opened gate stands open, an
  emptied chest stands empty, with no movement and no cue. The owning
  systems do this; none of them may play a deed's picture or sound because
  of a load.
- **What the player is told after a load** (rule 31) is a few plain lines
  on a screen of 27 Save and load's, drawn with Interface foundation's kit.
  It has no sound of its own beyond that screen's.
- **What the project owner is told by the build** (rule 8) is one line of
  text for each mistake, in the editor's output and in the build's report:
  the id, what is wrong, what to do. No colour, picture or sound carries
  it.

## Game Feel

Not required for a `Persistence` system. The player never operates it.
Two targets keep it from being felt:

- **A deed is true in its frame.** The frame a chest is emptied, it reads
  as emptied to every system that asks (rule 19). There is no frame in
  which the pack has the find and the chest still offers it.
- **Remembering costs no hitch.** Writing a fact touches the store only,
  never the disk, and its cost is counted in the owning system's share of
  the frame (ADR-0013). Nothing is written to disk during play outside
  27's saving moment.

## UI Requirements

This system has no screen and no piece on the HUD. It supplies what two
other systems show:

- **To 27 Save and load**, after a load: the lines of the report that
  concern the player's own (rule 31). Each line gives the thing's kind, the
  key of its name where its owning system has one, and one of four words
  for what happened: `dropped`, `set_aside`, `stranded`, `nothing_there`.
  27 turns them into sentences under its own text keys and decides the
  screen, and may add words of its own (for where the party was put, rule
  33). Several lines of one kind and word may
  be shown as one sentence with a count. No id is ever shown to a player.
- **To a build that is not a release**: the whole of the last report, and
  the counts of formula 1, for whoever builds the developer's readout. A
  release build shows neither.

It asks one thing of the project owner's tools, which are ADR-0001's: when
the build refuses an id, the message says in plain words what to do next
(mark it put away, mark it retired, or give the copy its own id), and a
tool proposes a free id so that the project owner never has to invent one.

## Cross-References

| This document references | Target | Specific element | Nature |
|---|---|---|---|
| The party's point, facing, area and safe ground are saved and permanent | `design/gdd/party-movement-and-camera.md` | Rule 23; Edge Cases, "Falling" | Data dependency |
| Placing the party, and the search for free ground | `design/gdd/party-movement-and-camera.md` | Rules 17 and 18; `place_search` | Rule dependency |
| A hero's record is what is saved; final values are rebuilt; a hero is never lost for good | `design/gdd/heroes-and-party.md` | Rules 2 and 20; the owner's ruling in its Overview | Data dependency |
| A build from a saved game is refused without four heroes; a saved number out of range is mended | `design/gdd/heroes-and-party.md` | Edge Cases, "The party and its records"; rule 20 | Rule dependency |
| A hero's conditions are saved in order; one that cannot be put back is dropped by Conditions | `design/gdd/conditions.md` | Rule 25; AC-50f, AC-63 | Data dependency |
| A creature's conditions go with the creature | `design/gdd/conditions.md` | Rule 27 | Ownership handoff |
| "In this pass nothing is saved"; a loaded area's creatures are at home and fresh | `design/gdd/creature-behaviour.md` | Rule 40 | Ownership handoff |
| A creature's placement number; "nothing" saved; every creature alive when its area loads | `design/gdd/creature-roster-and-threat-reading.md` | Rules 2 and 24; AC-55 | Ownership handoff |
| "Killing earns nothing by itself"; what a creature carried is 23's | `design/gdd/creature-roster-and-threat-reading.md` | Rule 7 | Rule dependency |
| Loading's tasks and its failure; closing the game; play time | `design/gdd/game-flow.md` | Rules 18, 19 and 21 | State trigger |
| Nothing saved: hands, shots, the HUD, effects, sound | `design/gdd/hero-actions.md`, `hits-damage-and-defence.md`, `hud.md`, `combat-presentation-and-feedback.md`, `sound-playback-and-mix.md` | Rules 30, 28, 42, 54 and 26 | Ownership handoff |
| Bindings and options are not in a saved game | `design/gdd/input-and-bindings.md` | Rule 7 | Ownership handoff |
| A saved game holds keys, never words, except words the player typed | `design/gdd/interface-foundation.md` | Interactions, row 27 | Rule dependency |
| The pillars, the player's investment, "Places that killed you become routes" | `design/gdd/game-concept.md` | Pillars 1 and 3; Retention Hooks; Player Motivation Profile | Rule dependency |
| The contract "What is saved"; the three classes; who owns creature population and the cost of defeat | `design/gdd/systems-index.md` | Systems 26, 27, 47; the contracts | Ownership handoff |
| Ids, the three forms, the classes, reconciling, what a save may hold | `docs/architecture/adr-0003-what-a-save-can-identify.md` | Decisions 1 to 6, 9, 10, 12 | Rule dependency |
| Marks, the list of ids, what the project owner may do in the editor | `docs/architecture/adr-0001-how-places-are-made.md` | Decisions 2, 4, 8, 9 | Rule dependency |
| An area is loaded whole; the order of leaving; who moves a thing's area | `docs/architecture/adr-0008-scene-management-and-area-loading.md` | Decisions 2, 4, 8, 9 | State trigger |
| Who keeps what; facts written at once, running values gathered | `docs/architecture/adr-0005-state-and-dependency-injection.md` | Decisions 5 and 6 | Rule dependency |
| The size and time of a saved game; the store's memory | `docs/architecture/adr-0013-performance-budgets-and-the-reference-machine.md` | Decision 6 | Data dependency |
| What was proven: a saved game surviving fifteen edits of its world | `prototypes/save-identity-spike/README.md` | Findings 1, 4, 5, 6, 13, 14 | Data dependency |

## Acceptance Criteria

Each criterion names the kind of proof it needs. **Logic** is an automated
test of the store alone, with made-up kinds declared by stand-in systems.
**Integration** needs the engine running, with this system and another: the
build of a test area, a saved file, or a stand-in for an owning system.
**Config/Data** is a check run over the data and the declared table. None
needs a person's eye: this system shows nothing.

Words used in the criteria. "The test area" is a small area made for the
tests, with nine marks (three chests, three creatures placed by hand, a
gate, a lever linked to the gate, an arrival spot), its list of ids, and a
stand-in system for each kind. Each chest has a permanent field `opened`
(default no); each creature a reset-on-rest field `dead` (default no) and a
lost-on-unload field `stood_at`; the gate a permanent field `open`. "Saved
and loaded" means written to a file and read back through 27's stand-in.
"Reads the same" means rule 39's reading compared character for character.
"Reported" means a line in the load's report or the fault log that names
the id.

`qa-lead` lens applied by the authoring agent. Every rule and formula has
a criterion; the list of which covers which closes this section.

**Identity**

- [ ] **AC-01** (rule 1, Integration, with the build) **GIVEN** the test
  area with a part named by its script and a mark for a rule that places
  creatures added **WHEN** it is built **THEN** every mark and the part is
  in the area's list as live with its kind, and the store answers "in the
  world", with that kind, for each id while the area is not loaded.
- [ ] **AC-02** (rule 2, Integration) **GIVEN** a game saved while two
  shots fly, an effect plays, a sound loops and a creature placed by a rule
  holds placement number 3 **WHEN** the store is read by rule 39 **THEN**
  no record names a shot, an effect, a sound, a HUD piece or a placement
  number, and no field holds one.
- [ ] **AC-03** (rule 3, Logic) **GIVEN** the ids `gorge/chest/a`,
  `game/party#drop#3` and `game/party/hero/2` **THEN** they are told as
  placed, made and game-wide. **GIVEN** the written ids `Gorge/chest/a`,
  `gorge/chest a`, `gorge/chest#a`, `game/chest/a` on a mark, and one of
  `id_length_max` + 1 characters **WHEN** checked **THEN** each is refused
  by name, and one of exactly `id_length_max` characters is accepted.
- [ ] **AC-04** (rules 4 and 7, Integration, with the build and 27's
  stand-in) **GIVEN** the test area saved with one chest opened, one
  creature dead and the gate open **WHEN**, in turn, a mark is moved 34 m,
  two marks are renamed in the editor's tree, three are moved under a new
  group, the order of all marks is reversed, the layout is saved again by
  the engine, and the area is built again, and the game is loaded after
  each **THEN** in every case each of the nine things reads exactly what
  it read when saved, and nothing is reported.
- [ ] **AC-05** (rules 5 and 7, Integration; waits on put away, see the
  note under the coverage list) **GIVEN** the saved game of
  AC-04 **WHEN** the opened chest's mark is removed and its id marked put
  away, and the game is loaded **THEN** one entry is set aside and
  reported, and nothing is dropped. **WHEN** that game is saved, the mark
  restored with the same id and kind, the id marked live, and the game
  loaded **THEN** the chest reads opened.
- [ ] **AC-06** (rules 5 and 7, Integration) **GIVEN** the same saved game
  **WHEN** the opened chest's id is marked retired and the game is loaded
  **THEN** its record is dropped and reported. **WHEN** a new mark is given
  that retired id **THEN** the build is refused, naming the id. **WHEN**
  the list marks a retired id live or put away **THEN** the build is
  refused.
- [ ] **AC-07** (rule 6, Logic) **GIVEN** a stand-in system that has
  declared the kind `chest` **WHEN** a second system declares `chest`
  **THEN** the second is refused, one fault names the kind, and the start
  is reported as failed. **GIVEN** a mark whose kind is `barrel` and a list
  that says `chest` for its id **WHEN** built **THEN** the build is
  refused, naming the id and both kinds.
- [ ] **AC-08** (rule 7, Integration) **GIVEN** the saved game of AC-04
  **WHEN** the opened chest's mark is copied with its id **THEN** the build
  is refused, naming the id and both marks. **WHEN** one of the two is
  given a new listed id and the game is loaded **THEN** the mark that kept
  the id reads opened and the other reads not opened.
- [ ] **AC-09** (rule 7, Integration) **GIVEN** the saved game of AC-04
  **WHEN** the text of the gate's id is changed on its mark and nothing
  else **THEN** the build is refused twice over: the old id is live with
  no mark, and the new id is not in the list.
- [ ] **AC-10** (rule 8, Integration) **GIVEN** the test area **WHEN**
  each of these is made in turn: a placement mark with no id; two marks
  with one id; an id not in the list; a mark carrying a retired id; a mark
  carrying a put-away id; a live id with no mark; a kind that differs from
  the list's; an id that does not begin with the area's name; an id with
  `#`; an id with a capital letter; a lever linked to an id in no list
  **THEN** each build is refused with one line that names the id.
  **WHEN** the lever is linked to a put-away id **THEN** the build passes
  with one warning. The two put-away cases wait on put away (see the note
  under the coverage list).
- [ ] **AC-11** (rule 8, Integration) **GIVEN** a shipped build whose list
  for the test area holds one id twice **WHEN** a saved game in slot `t`
  is loaded **THEN**
  the load is refused before the store changes, the reason names the id,
  and the saved file is unchanged.
- [ ] **AC-12** (rules 8 and 38, Config/Data) **GIVEN** an area with
  `place_records_warn` live ids **WHEN** built **THEN** no warning.
  **GIVEN** one more **THEN** exactly one warning names the area and the
  count.
- [ ] **AC-13** (rule 9, Logic; waits on put away and on the link
  declaration) **GIVEN** the lever's saved link to the gate **WHEN** the
  gate is, in turn, retired, put away, set aside by a change of kind, and
  removed for good **THEN** in each case the link reads nothing there, the
  lever's stand-in records "nothing there" and changes no other thing, and
  after each load the link is read ten times and exactly one report names
  it.
- [ ] **AC-14** (rule 10 and formula 3, Logic) **GIVEN** a maker that
  makes 200 things over 50 rounds, each round saving and then loading the
  saved game just written, with a reset on rest asked for the maker's kind
  every fifth round and every tenth thing removed **THEN** all 200 ids
  differ, and none equals an id removed earlier. **GIVEN** a maker with a
  count of 2 whose `#drop#2` was removed **THEN** the next is `#drop#3`.
  **GIVEN** a count of 1 and a live `#drop#7` **THEN** the next is
  `#drop#8`. **GIVEN** a maker that has made nothing **THEN** the first is
  number 1.
- [ ] **AC-15** (rule 10, Logic) **GIVEN** `made_records_max` - 1 made
  records **WHEN** one more is asked for **THEN** it is made. **WHEN**
  another is asked for **THEN** it is refused and reported and the store
  reads the same as before the request.
- [ ] **AC-16** (rule 10, Logic) **GIVEN** a maker set aside by a change
  of kind while two things it made are loaded **WHEN** the game is saved
  and loaded **THEN** both made things are loaded, and the next thing the
  maker's id makes has a number above both. **GIVEN** a made creature and
  a placed creature of one kind **THEN** both load and only the first is
  told as made.
- [ ] **AC-17** (rule 10, Integration, with Conditions' stand-in) **GIVEN**
  a hero whose three conditions are kept as three made things with places
  1, 2 and 3, and the second made unreadable in the file **WHEN** loaded
  **THEN** the second alone is set aside, the other two are loaded in
  order, and a condition added afterwards takes a number none of the
  three used.
- [ ] **AC-18** (rule 11, Integration, with a stand-in for 47) **GIVEN** a
  rule's mark that places five creatures, with 2 written on the rule's
  record in a reset-on-rest field **WHEN** the area is left and loaded
  again **THEN** the rule's record still holds 2 and the store holds no
  record for any single creature of the five. **WHEN** the stand-in asks
  for a reset of the rule's kind **THEN** the field reads its default.
  **GIVEN** the stand-in instead makes each of the five under rule 10
  **THEN** their ids are the rule's id with `#creature#1` to `#creature#5`,
  and one with a permanent field set is still in the store after the area
  is left and loaded again. **GIVEN** a creature with no id that drops a
  thing **THEN** the thing's id begins with the rule's id.
- [ ] **AC-19** (rule 12, Logic) **GIVEN** a made thing with a
  lost-on-unload field set, lying in the test area **WHEN** its owning
  system moves it to another area and the test area is then left **THEN**
  the field keeps its value; **WHEN** the second area is left **THEN** the
  field is cleared. **GIVEN** a creature placed by hand in the test area
  **WHEN** its owning system asks to move it to another area **THEN** the
  request is refused and reported, and the store reads the same.
- [ ] **AC-20** (rules 13 and 15, Logic) **GIVEN** a new game and an area
  never entered **WHEN** any field of any thing there, or of the area
  itself, is asked **THEN** its default is answered, and afterwards the
  store holds no record it did not hold before. **WHEN** a stand-in for 3
  writes "entered" for the area and the area is left **THEN** the fact is
  still read, and its record's id is `game`, the stand-in's word, `area`
  and the area's name.

**The store and what lasts**

- [ ] **AC-21** (rule 14, Logic) **GIVEN** the test area not loaded
  **WHEN** a chest's `opened` is written and read **THEN** the write is
  accepted and the value read. **GIVEN** two areas with records **WHEN**
  one is left **THEN** every permanent and reset-on-rest field of both
  reads as before.
- [ ] **AC-22** (rule 15, Logic) **GIVEN** the kind `chest` with one
  declared field **WHEN** a field that was not declared is written
  **THEN** refused and reported. **WHEN** a whole number is written to a
  yes-or-no field **THEN** refused, and the field keeps its value.
  **WHEN** a text of `saved_text_max` characters is written to a text
  field **THEN** accepted; of one more **THEN** refused. **WHEN** a kind
  is declared with `fields_per_kind_max` fields **THEN** accepted; with
  one more **THEN** the last is refused.
- [ ] **AC-23** (rules 16 and 24, Integration, with 27's stand-in)
  **GIVEN** a creature with `dead` yes and `stood_at` set, and a chest
  opened **WHEN** the game is saved and loaded **THEN** `dead` and
  `opened` read yes and `stood_at` reads its default, and the saved file
  holds no `stood_at`. **GIVEN** the same before saving **WHEN** the area
  is left **THEN** only `stood_at` is cleared. **WHEN** the creatures'
  owning system asks for a reset **THEN** only `dead` is cleared, and
  `opened` is untouched.
- [ ] **AC-24** (rule 17, Logic) **GIVEN** creatures with `dead` yes in
  two areas, neither loaded **WHEN** a reset is asked for the kind
  **THEN** all read no. **GIVEN** the same **WHEN** the owning system
  clears `dead` only for the things the store lists in the first area
  **THEN** those read no and the second area's read yes.
- [ ] **AC-25** (rule 18, Logic) **GIVEN** the chests' and the gate's
  stand-in systems **WHEN** the gate's system writes a chest's `opened`,
  clears it, removes the chest or asks for a reset of the kind `chest`
  **THEN** each is refused and reported and the store reads the same.
- [ ] **AC-26** (rule 19, Integration) **GIVEN** play in the test area
  **WHEN** a chest is opened in frame N **THEN** `opened` reads yes to a
  question put later in frame N. **GIVEN** 600 frames of walking with no
  deed and no gathering **THEN** the store reads the same at the end as
  at the start. **WHEN** a gathering then runs **THEN** the party's point
  in the store is where the party stands.
- [ ] **AC-27** (rule 20, Logic; the joined write waits on the record)
  **GIVEN** a chest holding one item and stand-ins for the chest and the
  pack, each recording what it is asked **WHEN** the item is taken
  **THEN** the pack's stand-in was asked "can you take it" before any
  write, and in that frame `opened` is yes and the pack has the item.
  **GIVEN** a pack that answers no **THEN** the question was asked, no
  write was made, `opened` is no and the pack is unchanged. **GIVEN** a
  pack that answers yes and a store made to refuse the pack's half
  **THEN** neither half is applied, `opened` is no and one fault is
  reported. **GIVEN** two requests to take it in one frame **THEN** the
  first is served, the second gets nothing, and the pack holds the item
  once.
- [ ] **AC-28** (rule 20, Integration, with 27's stand-in) **GIVEN** a
  gate whose opening takes 2.0 s and whose owning system writes `open` at
  1.0 s **WHEN** the game is saved at every tenth frame of the opening
  and each save is loaded **THEN** after every load before 1.0 s the
  gate's stand-in reports its closed pose at rest and `open` reads no;
  after every load from 1.0 s on it reports its open pose at rest and
  `open` reads yes; and after none does it report a pose in between.
- [ ] **AC-29** (rule 21, Integration, with the written systems) **GIVEN**
  a game saved in the middle of a fight, with a hero in wind-up, a shot in
  flight, a granted immunity, a modifier on a hero and an option changed
  **WHEN** the store is read **THEN** it holds no final value, no
  modifier, no hand, no shot, no immunity, no option and no binding.
- [ ] **AC-30** (rule 22, Config/Data) **GIVEN** the game's start **WHEN**
  every declared kind is listed **THEN** each has exactly one owning
  system and a mark of the player's or the world's, and each of its
  fields has a class, a sort of value and a default. A kind declared with
  no mark is refused when the game starts, and so is a kind declared the
  player's with no permanent field.

**The moments**

- [ ] **AC-31** (rules 23 and 24, Integration, with stand-ins for 3 and
  27) **GIVEN** the party leaving the test area with a made follower **WHEN**
  the leaving runs **THEN** the recorded order is: the follower's area is
  moved, the gathering runs, the stand-ins are told the area is left, the
  store clears. **THEN** the follower's lost-on-unload field is kept and
  every other thing's in the area is at its default.
- [ ] **AC-32** (rule 24, Logic) **GIVEN** an area told to the store as
  three pieces **WHEN** they are unloaded one by one **THEN**
  lost-on-unload fields keep their values after the first and second and
  are cleared after the third. **GIVEN** a made thing with only
  lost-on-unload fields **THEN** its record is gone after the third.
- [ ] **AC-33** (rule 25, Integration) **GIVEN** a creature with `dead`
  yes and no system asking for a reset **WHEN** a rest is announced
  **THEN** the store reads the same. **GIVEN** a game in which no system
  has declared a field for any creature kind **WHEN** a creature is killed
  and its area left and loaded again **THEN** the store holds no record
  of it (the roster's AC-55 then finds it alive).
- [ ] **AC-34** (rule 26, Integration, with Game flow's stand-in Defeat)
  **GIVEN** a chest opened and a gate open **WHEN** the party falls, the
  defeat runs and the party is placed again **THEN** both still read yes;
  the chest's and the gate's records read the same, character for
  character, before the fall and after the party is placed again; and no
  record present before the fall is missing after it.
- [ ] **AC-35** (rule 27, Integration) **GIVEN** a stand-in staged moment
  that writes `played` at its end **WHEN** the game is saved and loaded
  half way through it **THEN** `played` reads no. **WHEN** it is saved
  and loaded one frame after its end **THEN** `played` reads yes.
- [ ] **AC-36** (rule 28, Logic) **GIVEN** a store with records, entries
  set aside and a maker's count of 5 **WHEN** a new game begins **THEN**
  the same store holds no record, nothing set aside and no count, "the
  store was refilled" is announced once with an empty report, and the
  declared table is unchanged.
- [ ] **AC-37** (rule 28, Integration, with 27's stand-in) **GIVEN** a
  filled store **WHEN** a load fails in each of these ways: no saved game;
  an empty file; one bit changed; a file cut short at each of six places
  (inside the heading, at the heading's last byte, at the first byte of
  the body, inside a record, one byte short of the end, and at half its
  length); a saved game from a newer version; the game's seed missing
  **THEN** in every
  case the store reads the same as before and nothing is announced.
  **WHEN** a good saved game is loaded **THEN** a reference to the store
  taken beforehand reads the loaded content, and "the store was refilled"
  is announced exactly once.
- [ ] **AC-38** (rule 28, Integration) **GIVEN** a saved game in which
  the gate is open **WHEN** it is loaded **THEN** the gate's stand-in
  announces no opening and asks for no sound, and the gate reads open.

**A saved game meets an edited world**

- [ ] **AC-39** (rule 29, Integration) **GIVEN** a saved game with a
  record for each row of rule 29's first table (game-wide; made; made and
  lying in an area since removed; placed and unchanged; placed with its
  kind changed; placed and put away; placed and retired; placed in an
  area this build lacks; of a kind no longer declared; holding a value
  that does not fit) **WHEN** loaded **THEN** the outcomes are, in that
  order: loaded, loaded, loaded and stranded, loaded, set aside, set
  aside, dropped, set aside, set aside, set aside; each but the plain
  loaded ones is reported; and a thing the saved game never held reads
  fresh.
- [ ] **AC-40** (rule 29, Integration) **GIVEN** a chest opened and saved
  **WHEN** its kind is changed to barrel in mark and list, the barrel is
  broken, and the game saved and loaded **THEN** the barrel reads broken
  and the chest's state is set aside under the same id. **WHEN** the kind
  is changed back and the game loaded **THEN** the chest reads opened and
  the barrel's state is set aside. **WHEN** changed to barrel again
  **THEN** the barrel reads broken. Nothing is dropped at any step.
- [ ] **AC-41** (rule 29, Logic) **GIVEN** a creature set aside with
  `dead` yes and a permanent field set **WHEN** it is restored **THEN**
  the permanent field reads as saved and `dead` reads its default.
- [ ] **AC-42** (rule 30 and formula 2, Integration) **GIVEN** a saved
  game of 11 records loaded into a world that lacks one chest's area, has
  one id put away and one retired **THEN** 8 are loaded, 2 set aside and
  1 dropped, `unaccounted` is 0 and the report has a line for each of the
  three. **GIVEN** an empty saved game **THEN** every term is 0. **GIVEN**
  a saved game whose every placed id is retired **THEN** `dropped` equals
  the count of placed records and `unaccounted` is 0.
- [ ] **AC-43** (rule 30, Logic) **GIVEN** a record with five good fields
  and one that cannot be read **WHEN** loaded **THEN** the whole record
  is set aside and none of its fields is applied. **GIVEN** an entry set
  aside **WHEN** the game is saved and loaded three times in a world that
  still lacks it **THEN** the entry is in each file unchanged.
- [ ] **AC-44** (rule 31, Integration, with 27's stand-in) **GIVEN** a
  saved game loaded into a world where two creatures placed by hand (the
  world's) were retired and nothing else changed **THEN** no line is
  marked the player's and 27's stand-in is handed none. **GIVEN** a world
  where a chest holding an item the party put down (the player's) was
  retired **THEN** exactly one line is marked the player's, with the word
  `nothing_there` and the item's kind, and the item is loaded.
- [ ] **AC-45** (rule 32, Logic) **GIVEN** a load that ends with
  `set_aside_warn` entries set aside **THEN** no line about their number.
  **GIVEN** one more **THEN** exactly one such line, not marked the
  player's, and every entry is still held.
- [ ] **AC-46** (rule 33, Integration, with 27's stand-in and stand-ins
  for 2 and 3) **GIVEN** a game saved with the party in the test area
  **WHEN** it is loaded into an unchanged world **THEN** the party's area,
  point, facing and safe ground read back the same, character for
  character, and "in the world" is answered yes for the area. **WHEN**
  the store is filled from it in a world where the test area is gone
  **THEN** the store itself refuses nothing; the four values are held
  unchanged; the area's link reads nothing there; exactly one line is
  marked the player's, with the word `nothing_there`; and no placing was
  asked for or made by this system.
- [ ] **AC-47** (rule 34, Integration) **GIVEN** a game saved in a world
  that has a cellar chest, opened **WHEN** it is loaded into a build
  without that chest's id in any list, saved there, and loaded into the
  first build again **THEN** the chest reads opened. **GIVEN** a saved
  game from a newer version of the game **WHEN** a load is tried **THEN**
  the store reads the same as before and the result says "newer", not
  "damaged". **GIVEN** a field declared since the saved game was made
  **THEN** it reads its default.

**Asking and hearing**

- [ ] **AC-48** (rule 35, Logic; the put-away case waits on put away)
  **GIVEN** a store holding: chest A opened, its area loaded; chest B
  with no record, its area not loaded; a placed item C removed for good;
  a made drop D; an id E that is retired; an id F that is put away
  **WHEN** each question of rule 35 is put 100 times **THEN** A's
  `opened` reads yes and B's reads no; C reads removed and A does not;
  the things of kind `chest` with a record are A alone; no record lies in
  B's area; "in the world" is yes with the kind `chest` for A and for B,
  and no for E, for F and for an id in no list; D reads made and A does
  not; the report equals the last load's; and the store reads the same
  afterwards.
- [ ] **AC-49** (rule 36, Logic) **GIVEN** a filled store **WHEN** a
  system declares a new kind **THEN** refused. **WHEN** an owning system
  removes a placed item's record and the game is saved and loaded
  **THEN** the item reads removed, and a write to it is refused. **WHEN**
  another system asks to move a made thing it does not own **THEN**
  refused. **THEN** every request of rule 36 is answered yes or no in the
  frame it is made.
- [ ] **AC-50** (rule 37, Logic) **GIVEN** listeners on the store **WHEN**
  ten facts are written, a reset is asked and an area is left **THEN**
  the store announces nothing. **WHEN** a load succeeds **THEN** exactly
  one "the store was refilled" with the report.
- [ ] **AC-51** (rule 38 and formula 1, Logic) **GIVEN** an empty store
  **THEN** `store_fill` is 0.0 and `save_estimate` 0. **GIVEN** 2,773
  records and entries **THEN** 0.46 (to two places) and 831,900 bytes.
  **GIVEN** `lasting_records_max` records **THEN** 1.0 and no line.
  **GIVEN** one more **THEN** one line at the next gathering, and the
  write that made it was accepted.
- [ ] **AC-52** (Tuning Knobs, Config/Data) **GIVEN** data in which
  `record_bytes_planned` is 400 **WHEN** read **THEN** it goes back to
  its starting value and one fault names the knob and its range.
  **GIVEN** `saved_text_max` of 128 with `id_length_max` of 96 **THEN**
  both go back to their starting values and one fault names the broken
  relation. **GIVEN** `made_records_max` of 3,000 with
  `lasting_records_max` of 2,500 **THEN** the same.
- [ ] **AC-53** (rule 39, Logic) **GIVEN** two stores filled with the
  same records in different orders **THEN** they read the same.
  **GIVEN** one saved game loaded twice into one build **THEN** the two
  readings are the same, and each lists the declared table, every record
  and field, every entry set aside, every maker's count and the report.
- [ ] **AC-54** (rule 40, Integration, with 27's stand-in) **GIVEN** a
  saved game crafted so that a text field holds the name of a script, a
  path to a file and an encoded object, each in a record of its own
  **WHEN** loaded **THEN** each text reads back unchanged as plain text,
  or its record is set aside and reported; a spy on file operations
  records no file opened but the slot's own; no script and no resource is
  loaded during the read; and the check of ADR-0003's Decision 9 passes
  over this system's code.

**Edge cases that could ship broken**

- [ ] **AC-55** (Edge Cases, Integration, with Heroes and party) **GIVEN**
  a saved game in which the record of the hero in slot 3 cannot be read
  **WHEN** loaded **THEN** that record is set aside, Heroes and party
  refuses the build for want of four heroes, the game returns to the
  title, and the saved file is byte for byte as it was.
- [ ] **AC-56** (Edge Cases, Logic) **GIVEN** a world with no id
  `gorge/chest/zz` **WHEN** a system writes a field for it **THEN**
  nothing is written and one fault names the id.
- [ ] **AC-57** (Edge Cases, Integration; waits on put away) **GIVEN** a
  chest that links two items the party put in it, all saved, and a
  stand-in for 22 that does nothing when a link reads nothing there
  **WHEN** the chest is put away and the game loaded **THEN** both items
  are loaded, each link reads nothing there, and two lines are marked the
  player's. **WHEN** the chest is put back and the game loaded **THEN**
  both links read the chest and nothing is marked. (If 22 brings such
  items home, it moves each one, link and area, and never copies it.)
- [ ] **AC-58** (Game Feel; rule 19, Integration) **GIVEN** 600 frames of
  play in which ten facts are written **THEN** a spy on file operations
  records no file opened or written by this system.
- [ ] **AC-59** (rule 38, Integration; advisory until it is measured on
  the reference machine) **GIVEN** a store of `lasting_records_max`
  records of the planned size **WHEN** saved **THEN** the file is within
  the size and time ADR-0013's Decision 6 allows.
- [ ] **AC-60** (rule 25, Integration) **GIVEN** a creature set down by
  hand that carries an item, a permanent field `given` (default no) on
  the creature, and the default of rule 25 **WHEN** the creature is
  defeated **THEN** the item is given and `given` reads yes. **WHEN** the
  party leaves the area, comes back and defeats the creature again
  **THEN** the creature is there again, nothing is given, and the pack
  holds the item once.
- [ ] **AC-61** (rule 12, Integration, with stand-ins for 3 and 47)
  **GIVEN** a creature placed by hand in area A whose stand-in lets it
  follow the party **WHEN** it follows the party into area B **THEN** in
  that frame its placed record reads removed and one made thing exists
  with the placed id as its maker, lying in B. **WHEN** the game is saved
  and loaded and A is built **THEN** no creature is built for its id in
  A; **WHEN** B is built **THEN** exactly one is built, the made one.
  **WHEN** a new game is begun and A is built **THEN** the creature is at
  home. **GIVEN** `made_records_max` reached **WHEN** the creature would
  follow **THEN** it does not follow, its placed record is not removed,
  and the store reads the same.
- [ ] **AC-62** (rules 7 and 36, Integration, with the build) **GIVEN** a
  placed item picked up and saved **WHEN** its kind is changed in mark and
  list as fresh and the game is loaded **THEN** the item reads removed
  and is not built. **GIVEN** a chest opened and saved **WHEN** its kind
  is changed in the list with neither word **THEN** the build is refused,
  naming the id. **WHEN** it is marked fresh **THEN** the build passes
  with one warning that names the id. **WHEN** it is marked carried and
  27's stand-in supplies the step **THEN** the chest reads opened under
  its new kind.
- [ ] **AC-63** (rules 7, 8 and 13, Integration, with the build) **GIVEN**
  the test area removed, its list kept with every id retired **WHEN** a
  saved game is loaded **THEN** its placed records are dropped and
  reported, and a made thing that lay there is loaded and stranded.
  **WHEN** a new area is given the test area's name **THEN** the build is
  refused, naming the area. **GIVEN** the test area removed and its list
  deleted **THEN** the build is refused.
- [ ] **AC-64** (rules 7 and 13, Integration, with the build and 27's
  stand-in) **GIVEN** the saved game of AC-04 and an "entered" fact kept
  for the area **WHEN** a chest's mark is moved into another area's
  layout with nothing else changed **THEN** the build is refused: the old
  id is live with no mark. **WHEN** the area is renamed with no step
  **THEN** the build is refused. **WHEN** it is renamed and the step is
  supplied, and the game loaded **THEN** each of the nine things reads
  what it read when saved under its new id, and "entered" reads yes under
  the area's new name.
- [ ] **AC-65** (rule 23, Integration, with 27's stand-in) **GIVEN** a
  filled store on which the gathering has run **WHEN** the game is saved
  **THEN** the store reads the same after the write as before it.
- [ ] **AC-66** (rule 10, Logic) **GIVEN** a maker whose id is so long
  that the next made id would have `saved_text_max` + 1 characters
  **WHEN** it asks to make a thing **THEN** it is refused and reported
  and the store reads the same. **GIVEN** one whose next made id would
  have exactly `saved_text_max` characters **THEN** the thing is made.

**Which criterion covers which rule.** 1: AC-01. 2: AC-02. 3: AC-03. 4:
AC-04. 5: AC-05, AC-06. 6: AC-07. 7: AC-04 to AC-09, AC-62 to AC-64. 8:
AC-10 to AC-12, AC-63. 9: AC-13, AC-57. 10: AC-14 to AC-17, AC-66. 11:
AC-18. 12: AC-19, AC-61. 13: AC-20, AC-63, AC-64. 14: AC-21. 15: AC-20,
AC-22. 16: AC-23. 17: AC-24. 18: AC-25. 19: AC-26, AC-58. 20: AC-27,
AC-28. 21: AC-29. 22: AC-30. 23: AC-31, AC-65. 24: AC-31, AC-32. 25:
AC-33, AC-60. 26: AC-34. 27: AC-35. 28: AC-36 to AC-38. 29: AC-39 to
AC-41. 30: AC-42, AC-43. 31: AC-44. 32: AC-45. 33: AC-46. 34: AC-47. 35:
AC-48. 36: AC-49, AC-62. 37: AC-50. 38: AC-51, AC-59. 39: AC-53. 40:
AC-54. Formula 1: AC-51. Formula 2: AC-42. Formula 3: AC-14.

**Criteria that wait on the technical records.** These cannot pass on
ADR-0001 and ADR-0003 as they stand today, and are not to be counted as
failures of the code until the records carry what Open Questions asks:

- on put away (ADR-0001, Decision 9; ADR-0003, Decisions 4 and 6): AC-05,
  the two put-away cases of AC-10, the put-away case of AC-13, AC-39's
  put-away row, AC-42's put-away record, the put-away case of AC-48, and
  AC-57;
- on a field declared as a link (ADR-0003, Decision 2): AC-13's "exactly
  one report";
- on a removal kept by id alone, and on fresh or carried in the list:
  AC-62;
- on a removed area's list and name: AC-63;
- on a write that spans two owning systems: AC-27's refused half;
- on the spelling check: AC-03's and AC-10's capital letter;
- on the refusals of rule 10: AC-15 and AC-66;
- on the player's mark and the questions of rule 35: AC-30, AC-44, AC-48
  and AC-56;
- on builders that skip a removed placed thing and build what the store
  lists (ask 16): AC-61;
- on a refusal to move a placed id (ask 18): AC-19's second case;
- on a field declared as a link (ask 12): AC-46's "the area's link reads
  nothing there".

Gaps left open on purpose: no criterion tests the saved file's own safety
(cut writes, older copies), which is 27's and ADR-0003's; none tests the
words shown to the player, or where the party is put after a load into a
changed world, which are 27's and 3's; rule 7's rows for splitting and
joining areas are covered by the renaming case of AC-64 alone, since all
three are one step of 27's; AC-59 cannot block until a reference machine
has run it.

## Open Questions

Each row of the first table was decided without asking the owner, and can
be struck by the owner in one word.

**Decisions made for the owner**

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| May a thing be taken out of the world for a while and set back later with every player's state for it kept (rule 5, "put away")? | Project owner | Before the first area is built by hand | Yes. Decided by the authoring agent for the owner on 2026-12-13; it stands until the owner overrules it. Without it, a chest taken out and set back is a new chest, full again for a player who emptied it |
| When the project owner copies a thing in the editor, which of the two keeps the id (rule 7)? | Project owner | Before the first area is built by hand | The build never guesses. It refuses and names both, and a tool proposes a free id for one of them. Decided by the authoring agent for the owner on 2026-12-13; it stands until the owner overrules it |
| Is a thing that was deleted for good and then added again the same thing (rule 5)? | Project owner | Before the first area is built by hand | No. A retired id is never given again; the thing added is new and starts fresh. To keep a thing's state, put it away instead. Decided by the authoring agent for the owner on 2026-12-13; it stands until the owner overrules it |
| Are ids written in small letters only (rule 3)? | Project owner | Before the first area is built by hand | Yes: a to z, digits, `_` and the stroke, at most `id_length_max` characters. Decided by the authoring agent for the owner on 2026-12-13; it stands until the owner overrules it |
| When a thing's kind is changed by hand, does it start again for every player (rule 7)? | Project owner | Before the first area is built by hand | The project owner must say which: fresh, with a warning that names the thing, or carried, with a step. What a player took for good stays taken either way. Decided by the authoring agent for the owner on 2026-12-13; it stands until the owner overrules it |
| May a removed area's name be used for a new area (rule 13)? | Project owner | Before the second area is built | Never. Decided by the authoring agent for the owner on 2026-12-13; it stands until the owner overrules it. Otherwise a new thing could be handed what a player did to an old one |
| What counts as "the player's" (rule 31)? | Project owner | Before 27 is designed | The heroes, what the party carries and has put down, what it has learned, where it stands, the shortcuts it has opened and the people it has brought home. A kind of the player's always has a permanent field (rule 22). Decided by the authoring agent for the owner on 2026-12-13; it stands until the owner overrules it |
| Is there a hard limit on what the game remembers that a player could meet in play (rule 38)? | Project owner | Before the first area is built by hand | No. The count is a planning figure and a warning. The one refusal is `made_records_max`, a guard against a mistake, to be set again when 22, 33 and 40 give their counts. Decided by the authoring agent for the owner on 2026-12-13; it stands until the owner overrules it |
| Can a thing placed by hand travel to another area (rule 12)? | Project owner; coordinator | Settled | Not as itself. It is removed for good in that game and a made thing takes its place, as one deed, so it is never doubled or lost. Ruled by the coordinator on 2026-12-13 after the review; ADR-0003's Decision 1 is kept |

**Defaults that stand until another system is written.** In each row this
system only offers; the system named decides.

| Question | Owner | Deadline | Default until then |
|----------|-------|----------|-----------|
| Does each creature placed by a rule have an id of its own (rule 11)? | 47 Creature population | When it is designed | No: the rule's record remembers for them. 47 may instead give each a made id |
| What comes back when the party walks out of an area and in again, or rests (rule 25)? | 47 Creature population; 15 Rest shrines, defeat and return | When each is designed | Every creature, whole and at home, as Creature behaviour's rule 40 says today. Anything a creature gives is given once, by a permanent fact |
| Does a defeat undo or reset anything (rule 26)? | 15 Rest shrines, defeat and return; 24 Attrition and supplies | When each is designed | No: a defeat changes nothing held here. A rolling back, if wanted, is a load |
| What is the player told when an update changed something of theirs (rule 31)? | 27 Save and load | When it is designed | The lines marked the player's, in plain words, once, and no other line |
| Where is the party put after a load into a changed world (rule 33)? | 27 Save and load; 3 World structure and area loading; 2 Party movement and camera | When 27 and 3 are designed | The saved game's own point, by Movement's rule 18. An area that is gone fails the load (ADR-0008, Decision 4) |
| Adopt rule 33's proposal, or another that never fails a load because the area the party stood in was removed or its ground walled in. Until then that is the one hand edit that can stop a saved game loading | 27 Save and load; 3 World structure and area loading | Before the first area is removed in a build players have | Open: no default keeps the owner's promise here |
| When has a staged moment "played" (rule 27)? | 39 Staged entrances | When it is designed | At its end; a moment cut short plays again. Advice only |

**A proposal to 27 and 3 for rule 33.** It decides nothing, and is the
reviewer's form of an order this document first wrote as a rule.

- First the area, chosen from the store and the areas' lists before any
  area is loaded: the saved area if it is in the world; else the area of
  the return spot 15 keeps, if any and in the world; else the area where a
  new game begins.
- Then the point, tried in the chosen area once it is loaded, each by
  Movement's rule 18, a refused placing passing to the next: the saved
  point and then the saved safe ground (only when the chosen area is the
  saved one); the return spot (only when it chose the area); the area's
  default arrival spot.
- Every placing after the first sets safe ground to the point placed, or
  the next fall would send the party back to ground that is gone. This
  would be an exception to Movement's rule 18 and ruling R51.
- If every point of the chosen area is refused the load fails with a named
  reason; a build check that every area's default arrival is free ground
  makes that a mistake found in testing.
- It would need: a default arrival spot for each area and one starting
  spot (3); a step between the read and the area load, and a placing that
  takes a list (ADR-0008, Decision 4); and a line marked the player's
  whenever the first point was not used.

**Asked of the technical records.** ADR-0001 and ADR-0003 are still
Proposed. None is changed by this document. Each ask is in the hand-back
note with the exact text of both sides.

| No. | What is asked | Of | Needed by | Status |
|-----|---------------|----|-----------|--------|
| 1 | A third status, put away, in an area's list of ids; the build passes a put-away id with no mark and refuses one with a mark; a load sets its record aside (rule 5) | ADR-0001 Decision 9; ADR-0003 Decisions 4 and 6 | Before ADR-0003 is accepted | Open |
| 2 | The build and the load check the spelling and length of every id (rule 3) | ADR-0001 Decision 9; ADR-0003 Decision 4 | Before ADR-0003 is accepted | Open |
| 3 | The build checks every link made by hand, across areas (rule 8) | ADR-0001 Decision 9 | Before the second area is built | Open |
| 4 | A request to make a thing may be refused: at `made_records_max`, and when the id would be longer than `saved_text_max` (rule 10) | ADR-0003 Decision 5 | Before ADR-0003 is accepted | Open |
| 5 | Each kind is declared the player's or the world's; a kind of the player's with no permanent field is refused; the load's report marks its lines so (rules 22 and 31) | ADR-0003 Decision 2 | Before 27 is designed | Open |
| 6 | Three answers the store does not give: whether an id names a thing in the world now and its kind there; whether a thing's record was removed for good; a fault when a field is written for a placed id the world lacks (rule 35, Edge Cases) | ADR-0003 Key Interfaces | Before ADR-0003 is accepted | Open |
| 7 | The report marks a thing as stranded, and says in one line when the set-aside has passed `set_aside_warn` (rules 29 and 32) | ADR-0003 Decision 6 | Before 27 is designed | Open |
| 8 | The spelling of the game-wide record of an area or a region (provisionally `game/<system>/area/<name>`), and that a step which renames an area renames these too (rule 13) | ADR-0003 Decisions 1 and 10 | Before the second area is built | Open |
| 9 | A removal is kept by id alone and survives a change of kind; it ends only when the id is retired (rule 36). The record's `remove(id, kind)` keeps it by id and kind | ADR-0003 Key Interfaces; Decision 6 | Before ADR-0003 is accepted | Open |
| 10 | A change of kind in the list says fresh or carried; the build refuses one that says neither and warns on fresh (rule 7) | ADR-0001 Decision 9; ADR-0003 Decisions 4 and 10 | Before ADR-0003 is accepted | Open |
| 11 | A removed area's list of ids is kept and shipped with no layout, every id retired or put away; the build keeps a list of removed area names and refuses a new area that takes one (rules 7 and 13). Today the list goes with the area and its records are set aside for good | ADR-0001 Decision 9; ADR-0003 Decisions 4 and 6 | Before any area is removed | Open |
| 12 | A text field may be declared a link; steps that change ids rewrite declared links; the first read of a link that reads nothing there after each load is reported once (rule 9) | ADR-0003 Decisions 2 and 10 | Before ADR-0003 is accepted | Open |
| 13 | One write that takes facts of two owning systems and applies both or neither (rule 20). If the record declines, the order becomes: the side that can be undone is written first, and a removal for good is always written last. If the second write is refused, the first is undone in the same frame and a fault is reported | ADR-0003 Key Interfaces; ADR-0005 Decision 5 | Before 22 and 23 are designed | Open |
| 14 | A rule's mark carries the kind and the most creatures it may place; the build counts that number against `creatures_awake_max` and runs the creature placement checks on the rule's ground (rule 11) | 47 Creature population; ADR-0001 Decision 7; ADR-0013 Decision 8 | When 47 is designed | Open |
| 15 | To confirm: a load sets aside a record whose kind no system declares (rule 29). Decision 6 says only "made or game-wide id: loaded" | ADR-0003 Decision 6 | Before ADR-0003 is accepted | Open |
| 16 | To confirm: whoever builds an area's things skips a placed thing whose record is removed, and builds the made and game-wide things the store lists in that area (rule 12) | ADR-0018 Decision 12; ADR-0008 | Before 47 is designed | Open |
| 17 | Is 300 bytes a fair planning size for a record (`record_bytes_planned`)? The test world measured 186 bytes for a small record. AC-59 is advisory until a reference machine has run it | Performance analyst; ADR-0013 | When the first area with real things is built | Open |
| 18 | A request to move a placed id to another area is refused (rule 12). The record's `set_place(id, kind, place)` does not refuse one today | ADR-0003 Key Interfaces; Decision 1 | Before ADR-0003 is accepted | Open |

**Asked of other design documents**

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| Game flow (rule 21) keeps the play time and names neither a class nor this system. Asked: say "permanent, kept by 26" and add a line for 26 to its Interactions | 6 Game flow | Its next revision | Open |
| Heroes and party (rule 20, Dependencies) names 27 only and no class. Asked: say the hero record is permanent and the player's, add a line for 26, and declare the fields it mends as wide as their sort allows (rule 15) | 7 Heroes and party | Its next revision | Open |
| Conditions (rule 25) says what is kept and not in which class. Asked: say "permanent" for a lasting condition's record | 10 Conditions | Its next revision | Open |
| The systems index does not list 26 as something 6, 7 and 22 depend on, though each keeps state here; and it shows no link between 26 and 3, though 3 hands this system the areas' lists and the news of leaving | Systems index, at its next mapping pass | Before `/review-all-gdds` | Open |

**Left to systems still to be written**

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| Do the dead stay dead until a rest, for good, or not at all? Which of rule 11's two ways is taken? May a creature leave its home area (rule 12)? | 47 Creature population | When it is designed | Open |
| Does the return after a defeat count as a rest? Is the place the party returns to kept, and under which id? | 15 Rest shrines, defeat and return | When it is designed | Open |
| Does a creature carry anything, and may it give something each time it is fought (rule 25)? | 23 Placed rewards and loot; 24 Attrition and supplies; 47 Creature population | When each is designed | Open |
| Is an item put down the player's (kept for good) or the world's? What becomes of an item the player put down in an area that is no longer in the world (stranded), or of a thing whose link reads "nothing there"? This document asks that nothing of the player's is lost: such an item should come back to the party or to the sanctuary, moved and never copied | 22 Items, equipment and inventory; 23 Placed rewards and loot | When each is designed | Open |
| How many records do the pack, the map, the journal and what heroes have learned need? Formula 1's example counts none of them, and `made_records_max` is one limit for the whole game. Should it be kept for each maker instead? | 22 Items, equipment and inventory; 33 Map; 40 Journal; 18 Skills and masters | When each is designed | Open |
| Are entries ever trimmed from the set-aside, and when? What words tell the player of the four report words, and on which screen? | 27 Save and load | When it is designed | Open |
| When may a put-away id be retired? Retiring it drops its state from every saved game at the next load, so the answer is a promise to players about how long an absent thing is remembered | Project owner; 27 Save and load | Before the first public build | Open |
| Which areas make a region (rule 13)? What does 3 keep about an area as a whole? | 3 World structure and area loading | When it is designed | Open |
| What does a person keep, and is a person who moves home a game-wide thing as rule 12 advises? | 38 People and conversation | When it is designed | Open |
| Is what the map shows of an area one record for the area, or many (rule 13)? | 33 Map | When it is designed | Open |

**The review of 2026-12-13.** An independent review returned NEEDS
REVISION with 8 blocking items, 16 recommended and 6 nice-to-have. All 8
blocking items were taken, in the direction the coordinator ruled. All 16
recommended items were taken; item 4 in part: the counts are asked of 22,
33, 40 and 18 and the example says what it leaves out, but whether
`made_records_max` becomes a limit for each maker is left open above.
Nice-to-have 1, 2, 3, 4 and 6 were taken. Nice-to-have 5 stands: the
alignment check in the heading was run by the authoring agent, and an
independent one is still owed.

**The confirming check of 2026-12-13.** It found all 8 earlier blocking
items fixed and two new ones made by the fixes. Both were taken as
written: a removal for good is now always written last (rules 12 and 20,
ask 13, AC-61); and the one hand edit that can still stop a saved game
loading, removing the area the party stood in, is stated in the Summary,
the Overview, the Player Fantasy and rule 7, with a row above asking 27
and 3 to close it. Its five recommended items were taken, with ask 18
added; the fifth is the alignment check still owed.
