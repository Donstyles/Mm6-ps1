## Cross-GDD Review Report
Date: 2026-12-12
GDDs Reviewed: 13 of 13 present
Not read: none
Focus: full
Standing verdict: PASS, by the fourth run of the same day (the part "Fourth run" near the end), which read everything changed since the third run's PASS; one ruling came after it (R96, the part "After the fourth run" at the end), read across the documents by one reviewer: PASS. The third run (the part "Third run") read everything changed since the second run's PASS. The first run's verdict, FAIL, is kept further down as the record of that run.
Systems Covered: 1 Input and bindings; 2 Party movement and camera; 6 Game flow; 7 Heroes and party; 8 Hero actions; 9 Hits, damage and defence; 10 Conditions; 12 Creature behaviour; 13 Creature roster and threat reading; 29 Interface foundation; 30 HUD; 31 Combat presentation and feedback; 36 Sound playback and mix

**How this review was run.** The thirteen documents were written and revised in one long
session, so that session could not review them itself. Three reviewers that had seen none of
the writing each read the documents, the registry and the rulings R1 to R23
(`design/gdd/reviews/cross-document-rulings-2026-12-12.md`) and reported separately:

| Reviewer | Checks | Found |
|---|---|---|
| Dependencies and references | Dependencies both ways, stale references, who owns each figure and knob, all 355 registry entries against their sources, all 654 numbered cross-references | 4 blocking, 12 warnings |
| Rules and formulas | Rule contradictions, formulas that feed each other, acceptance criteria that test another document's rule | 2 blocking, 11 warnings |
| Design and scenarios | Progression loops, attention, dominant strategies, economy, difficulty, pillars, fantasy; five cross-system walkthroughs | 2 blocking, 7 warnings |

Every phase ran and every reviewer returned a written findings file. Two warnings were each
found by two reviewers (a `think_interval` below `max_world_step`, and the stale reason for a
slowed moment's length, which is listed below under two headings), so the totals are 8 blocking
issues and 28 separate warnings.

**Not assessable yet**, because the systems are not written: progression loops, the economy
beyond a single fight, and difficulty as a curve over the game. These are named here so that
nobody reads their absence below as a pass.

---

### Consistency Issues

#### Blocking (must resolve before architecture begins)

🔴 "Strike resolved" does not carry what Combat presentation reads from it
Hits, damage and defence (rule 26) sends each hit's receiver, quality, harm and outcome, with
the shape, the kind and the source. Combat presentation and feedback (rules 25, 26, 28 and 38)
expects the place of each blow and the reason of a fall. A fall and a trap are both sourceless
direct strikes, so a listener cannot tell them apart. Hits must add the point of impact and the
reason word.

🔴 Sound's wind-up exception has no data to act on
Sound playback and mix (rule 8) lets a wind-up sound follow world speed, "by what the sound
belongs to, not its importance". No field in a sound definition says what a sound belongs to,
and Combat presentation's list of definitions sets none. Sound must add a field and Combat
presentation must set it.

🔴 Heroes and party denies a dependency that Input, the index and its own table record
Heroes and party says Input and bindings neither depends on it nor is depended on by it. Input
and bindings depends on it softly (one `hero_pick` action for each party slot), the index says
so, and Heroes and party's own Cross-References lists it.

🔴 Hits does not name the HUD's hard dependency on it
The HUD depends hard on Hits for which hero a blow fell on. Hits lists the HUD only as
something Hits depends on.

🔴 Sound gives Combat presentation's count of sounds as 131; the owner of the figure says 142
A stale figure in a document that does not own it.

🔴 Combat presentation still gives `interface_voices` as 4; its owner, Sound, set it to 6
A stale figure in a document that does not own it.

#### Warnings (should resolve, but won't block)

⚠️  Hits refuses a strike that Creature behaviour requires
Hits' rule 27 refuses a striker "already down or dead when it issues a strike". Under the
same-frame order (R18) a creature killed by a hero's release in the frame its own tell ends is
dead when it issues, and Creature behaviour's rule 3 says it still strikes.

⚠️  The hollow edge mark means "cost no health", which no blow on a hero can be
Combat presentation's rule 29 against Hits' rule 19 (the least harm is 1) and Hero actions'
rule 23 (cover takes nothing off the blow).

⚠️  Sound counts gaps "at real speed", a fourth way of measuring time
Game flow's rule 5 allows three clocks and no other measure.

⚠️  Heroes' voice lines are on the world clock, so two lawful moments lose them
The last hero's fall line is cut when Defeat begins, and a rise line asked for from a menu is
refused as a fault.

⚠️  Game flow still states the wording that ruling R22 withdrew

⚠️  Who erases on the controller's letter board is not decided
`delete` has a controller binding that can never fire; the board erases with `secondary`; a
board opened from a conversation has no context that takes either.

⚠️  Conditions' Visual/Audio rows contradict the HUD and Combat presentation
A hollow shape on `no_acts`, marks that jolt or step, the laying cue on renewal, and a 1 s loop
against a 1.5 s period.

⚠️  A read with no standing: the HUD shows the name alone, the roster says name and hurt state

⚠️  The arrow is drawn off its true path, and nothing says how it joins it

⚠️  A spent arrow plays the whiff cue as well as its own

⚠️  A `think_interval` below `max_world_step` is answered two ways
Creature behaviour holds the value; Game flow's knob note lowers the step. (Found by two
reviewers.)

⚠️  Two-way pairs recorded one way
Game flow and Interface foundation each record only the hard half of their pair with Input and
bindings.

⚠️  Game flow calls the Creature roster's dependency "Narrow"; the roster and the index call it hard

⚠️  Heroes and party says it depends on no system, and lists one (29, softly)

⚠️  Six statements that another document "does not yet" name this one are no longer true

⚠️  Twelve documents describe the systems index as it was before it was updated

⚠️  Index rows of systems not yet written lag what the written documents say about them
Twenty dependencies, most marked "would" or "proposed" by their documents.

⚠️  The HUD cites two Combat presentation criteria that do not test its read marks

⚠️  Conditions names system 26 "Save and persistence"; the index calls it "World state and object identity"

⚠️  Hits still says "Sounds are not bent", against ruling R20

⚠️  The reasons given for the length of a slowed moment describe moments that no longer exist
Game flow and Sound speak of a twentieth to a tenth of a second; Combat presentation's rule 48
sets 0.10, 0.30 and 0.40 s.

⚠️  The registry's `referenced_by` lists are incomplete, one note cites the wrong formula, and three documents cite a registry label as if it were a document's own name

---

### Game Design Issues

#### Blocking

🔴 Two documents promise a raise in the middle of a fight that the act rules forbid
Heroes and party's Player Fantasy ("spend another hero's act on raising them") and Conditions'
rule 18 assume a fallen hero can be raised during a fight. Hero actions closes an act's effects
at strike and cover, and no written system can add health. In the combat room a hero who goes
Down stays Down. Decide whether the combat room tests raising, and give it a way if it does.

#### Warnings

⚠️  Who acts next is not heard
The concept's go or no-go asks testers to play "without watching the hero plates". After each
act who is up moves on by itself with no sound, picks are not bound on the controller, and the
four acts take 1.36 to 2.9 s, so the order keeps changing. Only a mark on a plate shows which
act the next press starts. Give the automatic change a cue at the new hero's slot.

⚠️  Pressing at once beats waiting against the Mossback, on the documents' own figures
The hew's jolt of 70 beats its footing of 60, so it reels open and dies in about 5 to 7 s after
one or two blows. Rank 3 says "its blows must be answered".

⚠️  Backing away and shooting is free against every kind slower than the party
Sideways and backward movement is fast, shots do not slow the feet and never whiff, and every
rank 4 and 5 kind is slower than the party by rule. One hero's whole mana pool (176 harm) is
more than a Mossback's health (160).

**Attention at the busiest moment the rules allow:** four tracks are actively managed at once
(movement, reading tells, sequencing the four hands, aim), which is at the limit of three to
four, and each has several things in it. The documents' own limit of "at most two creatures to
watch at once" holds for tells; stones in flight are outside it, which Creature behaviour
accepts.

**Difficulty, worked from the registry's first figures:**

| Kind (rank) | The party kills one in | It downs the party, unanswered, in | Fits its rank? |
|---|---|---|---|
| Darter (1) | about 1.5 to 3 s | about 70 s | Yes |
| Slinger (2) | about 5 s | about 90 s | Yes |
| Mossback (3) | 5 to 7 s | about 40 s | No (second warning above) |
| Loomer (5) | about 110 s in reach; about 7 minutes from range | about 30 s | In reach yes; from range no (third warning above) |

**Pillars and fantasy:** every Player Fantasy maps to a pillar, and the thirteen describe one
identity, a commander of four read by eye and ear. No anti-pillar is broken.

---

### Cross-System Scenario Issues

Scenarios walked: 5
1. A hero's release and a creature's strike in the same world frame
2. The last hero falls while a notice or a menu is open
3. A fall off a ledge during a creature's tell, the world then slowed
4. The controller is lost in the middle of a wind-up
5. A hero raised while carrying a lasting condition

#### Blockers

🔴 The last hero falls (scenario 2) — Game flow, Heroes and party, Creature behaviour, HUD, Combat presentation
In the combat room only Boot, Loading, Exploring and Pause exist. Defeat belongs to 15 Rest
shrines, defeat and return, which is not written, and four documents each pass the question to
another. After the last hero falls the world runs on with four Down plates and no mode, notice,
restart or restore. Game flow must give the combat room a stand-in.

#### Warnings

⚠️  Same-frame release (scenario 1) — Hits, Creature behaviour
A stagger that arrives in the frame a tell ends adds nothing. Whether it still starts
`stagger_rest` is not said.

⚠️  Same-frame release and the fall (scenarios 1 and 3) — Hits, Party movement, Hero actions, Conditions
Where a shot in flight and a fall's harm sit in the frame order is not stated.

⚠️  The slowed fall (scenario 3) — Sound, Combat presentation
Sound's reason for not slowing sounds assumes moments far shorter than the 0.40 s the fall's
moment lasts.

⚠️  The lost controller (scenario 4) — Game flow, Interface foundation, Input and bindings
Each gives the "controller lost" notice to another; none says who raises it.

#### Info

ℹ️  A hero raised with a lasting condition (scenario 5) — Conditions, Heroes and party, Hero actions, HUD
Decided by the four documents. It cannot be reached in the combat room until raising exists
there (the blocking design issue above), and Fevered is not in the first room.

---

### GDDs Flagged for Revision

| GDD | Reason | Type | Priority |
|-----|--------|------|----------|
| hits-damage-and-defence.md | "Strike resolved" lacks the point of impact and the reason; the HUD's dependency is not named | Consistency | Blocking |
| sound-playback-and-mix.md | No field for the wind-up exception; stale count of 131 | Consistency | Blocking |
| combat-presentation-and-feedback.md | Sets no wind-up field; stale `interface_voices` 4 | Consistency | Blocking |
| heroes-and-party.md | Denies Input's dependency; promises a raise nothing can give | Consistency, Design Theory | Blocking |
| hero-actions.md | No way to raise a fallen hero in the first room | Design Theory | Blocking |
| game-flow.md | Nothing follows the party's fall in the combat room | Scenario | Blocking |
| conditions.md | Visual/Audio rows against the HUD and Combat presentation; a wrong system name | Consistency | Warning |
| input-and-bindings.md | `delete` on the controller | Consistency | Warning |
| interface-foundation.md | The letter board's erase; stale sentences | Consistency | Warning |
| hud.md | The read with no standing; a wrong citation; who is up is not heard | Consistency, Design Theory | Warning |
| creature-behaviour.md | Stale sentences; the late stagger | Consistency, Scenario | Warning |
| creature-roster-and-threat-reading.md | Stale sentences; two predictions to record | Consistency, Design Theory | Warning |
| party-movement-and-camera.md | Stale sentences about the index | Consistency | Warning |

---

### Verdict: FAIL

PASS: No blocking issues and no warnings.
NOT ASSESSED: One or more review phases could not run — named below.
CONCERNS: Warnings present that should be resolved, but nothing blocking.
FAIL: One or more blocking issues must be resolved before architecture begins.

This is the verdict on the documents as the three reviewers found them. What was done about it
the same day is under "After the review" below; that section does not change this verdict. A
second run on the corrected documents gives the next one.

### If FAIL — required actions before re-running:

1. hits-damage-and-defence.md, rule 26: add the point of impact for each hit and the strike's
   reason word to "strike resolved".
2. sound-playback-and-mix.md, rules 2 and 8: add a definition field that marks a sound as
   following world speed. combat-presentation-and-feedback.md, rule 46: set it on the four
   wind-up names.
3. heroes-and-party.md, Dependencies: add the row for 1 Input and bindings and drop the denial.
4. hits-damage-and-defence.md, Dependencies: name 30 HUD as depending on it, hard.
5. sound-playback-and-mix.md, Cross-References: 131 becomes 142.
6. combat-presentation-and-feedback.md, rule 46 area: `interface_voices` is 6.
7. hero-actions.md and heroes-and-party.md: decide whether the combat room tests raising a
   fallen hero, and give it a way or withdraw the promise.
8. game-flow.md, rule 11: say what follows the party's fall in the combat room.

---

## After the review

The coordinating agent ruled on every finding that needed a decision: rulings R24 to R44, in
`design/gdd/reviews/cross-document-rulings-2026-12-12.md`. The rulings are the agent's, made
under the owner's instruction to decide and act; the owner may overrule any of them. Applying
agents then made the changes, each in its own files.

| Blocking issue | Ruling | What was decided |
|---|---|---|
| "Strike resolved" lacks the place and the reason | R24 | Each hit carries its point of impact; the announcement carries the reason word |
| The wind-up exception has no data | R25 | A definition field, `follows_world_speed`, set on the four wind-up names |
| Heroes and party denies Input's dependency | none needed | The row is added |
| Hits does not name the HUD | none needed | The pair is recorded both ways |
| 131 against 142 | none needed | 142, the owner's figure |
| `interface_voices` 4 against 6 | none needed | 6, the owner's figure |
| A raise nothing can give | R37 | The combat room tests raising: two draughts an attempt, given from the pause screen by the hero who is up, which restore two fifths of a hero's health and raise a fallen one. The list of an act's effects stays closed at two |
| Nothing follows the party's fall | R36 | Game flow adds a stand-in Defeat in the combat room: a short hold, then "Try again" or "Quit" |

The warnings were answered by R26 to R35 and R38 to R44 or by plain corrections. Three are
recorded and left open on purpose, for the combat room to test, with the first knob to turn
named: pressing at once against the Mossback, backing away and shooting (both R39), and the
attention count. No figure was changed on paper for them.

**Not yet done when this part was written:** a second run of this review on the corrected
documents. It has since run: see the next part.

---

## Second run (2026-12-12)

Three fresh reviewers read the thirteen corrected documents, the index and the registry, each
in one area: rules, formulas and criteria; references, dependencies and ownership; design and
scenarios. Between the first run and this one the documents had also been through their second
individual reviews (rulings R45 to R65).

### The first run's blocking issues

All eight are settled. Each reviewer checked the ones in its area against the text and found
the ruling carried on both sides.

### As found

| Area | Blocking | Warnings | Notes |
|---|---|---|---|
| Rules, formulas, criteria | 0 | 7 | 0 |
| References, dependencies, ownership | 0 | 6 | 0 |
| Design and scenarios | 3 | 4 | 5 |
| **Together** | **3** | **17** | **5** |

The three blocking issues, all from walking scenarios across documents:

1. **"Try again" in the combat room** did not say whether the party is built anew or restored,
   and the two readings start the next attempt differently (Game flow, Heroes and party, Hero
   actions).
2. **Sound's default gap between two plays of one name** dropped the second of two per-hero
   cues that fall inside 0.05 s, so cues promised for every hero were lost without a word
   (Sound, Combat presentation, HUD).
3. **A creature that bars the way could be passed over its top**, and a body sliding off it
   had no lawful landing in the way it fills (Party movement, Creature roster, Hits).

A verdict on the text as found would have been FAIL, by the three blocking issues.

### What was done

The coordinating agent ruled on every finding that needed a decision: rulings R66 to R77, in
`design/gdd/reviews/cross-document-rulings-2026-12-12.md`. R77 carries a ruling of the owner's
(lights that move). The others are the agent's, made under the owner's instruction to decide
and act; the owner may overrule any of them. Three applying agents made the changes (commit
`51627eb`).

| Blocking issue | Ruling | What was decided |
|---|---|---|
| "Try again": build or restore | R69 | It builds the party anew, as the room's launch does: party first, then room and creatures. "Restore party" is not called |
| Per-hero cues dropped by the gap | R70 | The cues that are limited per hero carry a gap of 0 in Sound; the asker keeps the per-hero limit. The HUD's tick has a gap of 0 and sounds at most once a frame |
| Passing a barring creature over its top | R71 | A creature's top is not ground and touching it is not a landing. The body slides back toward where it last stood on ground and the whole height is charged. With no room there, it is returned with the cause `stuck` |

The warnings were answered by R66 to R68 and R72 to R76 or by plain corrections. Two notes
were left on purpose: the combat room has no bindings screen (it comes with system 35), and a
draught is refused when nobody is up (it stands as priced).

### Confirmation

The same three reviewers read the fixed text again, three times, until nothing was left.

| Check | Rules | References | Scenarios | Then |
|---|---|---|---|---|
| After `51627eb` | PASS, one small warning | CONCERNS (minor), two small warnings | CONCERNS, one new warning and two notes | Ruling R78 (commit `964f3e5`) |
| After `964f3e5` | PASS, two small warnings in the new formula 9a | PASS, nothing open | CONCERNS, one new warning | Formula 9a and its criteria corrected (commit `366f603`) |
| After `366f603` | PASS, one note, corrected with this part | not run again: nothing in its area changed | PASS, one note, corrected with this part | |

The new warning of the first check was that the lights of R77 stood outside the limits on
bright effects and the setting that reduces flashes. R78 puts them under both: a look that
carries a light is a bright effect and counts once with its light; a dimmed look's light
reaches three tenths of its strength; a light rises over a tenth of a second and never comes
on in one frame; a light keeps its place among the few that are drawn until it is out.

### Verdict of the second run: PASS

In the reviewers' words at their last checks: rules, formulas and criteria PASS;
references, dependencies and ownership PASS, "Nothing is left open"; design and scenarios
PASS. No blocking issue is open. Every cross-document issue of both runs is settled by a
ruling or a correction, or left on purpose and recorded as such.

Left open on purpose, for the combat room to test, as after the first run: pressing at once
against the Mossback, backing away and shooting (both R39), and the attention count.

Not checked by this review, as the reviewers listed: whether the sound figures are heard as
the documents hope (a pan step of 0.3, a dip of 4 dB) and how a fight feels, which are the
combat room's to show; the HUD's and Input's formulas in depth; citations written in words
with no number. The verdict is the reviewers', given area by area; no single reviewer read
all three areas.

---

## Third run (2026-12-12)

After the second run's PASS (commit `366f603`) the documents changed again: each document's
closing check gave recommended revisions, which were applied; the phase gate's directors raised
points, answered by rulings R79 to R90; the systems index had a mapping pass. Each document was
then confirmed alone by its own second reviewer. Nobody had read those changes across
documents, so the check was run a third time, on what had changed and not on everything:
`git diff 366f603 1598697` for the thirteen documents, the index and the registry, with
rulings R79 to R90. Unchanged text stands on the second run.

The reviewers of rules and of scenarios were those of the second run; the reviewer of
references was new.

### As found

| Area | Blocking | Warnings |
|---|---|---|
| Rules, formulas, criteria | 2 | 3 |
| References, dependencies, ownership | 3 | 7 |
| Design and scenarios (nine moments walked) | 0 | 4 |
| **Together, counting each once** | **5** | **12** |

Two matters were found twice: the two meanings of `frame_h` (blocking for rules, a warning for
references) and the HUD's quotation of a changed line (all three areas). A third, the slow fall
of a dimmed light, was a warning in two areas.

The five blocking issues:

1. **HUD AC-25 could not be set up.** It tested a second reach strike touching a hero who went
   Down earlier in the frame; since R90 a reach strike never chooses such a hero (Hits, rule 14).
2. **`frame_h` meant two things.** Interface foundation's `frame_h` is the sheet frame, always
   360 units; the HUD and Combat presentation used the name for the edge frame, 360 to 480.
   A reader taking it from its source would place the say line and the edge marks wrongly on
   exactly the screens R88 added.
3. **ADR-0002 gave `fx_lights_max` the range 0 to 8**, against R89's 0 to 7, and did not state
   the sum R89 said it stated.
4. **Game flow's own header still said Foundation layer**; the index's mapping pass had moved
   it to Core.
5. **The index still asked the art for six pictures for each hero**; R82 made it eleven.

A verdict on the text as found would have been FAIL, by the five blocking issues. All five came
from the same evening's late changes.

### What was done

Ruling R91 settles all seventeen findings (commit `7f95b04`). Beyond the five above: a light
dimmed by a creature's warning move now falls within its `light_fade` (formula 9a counted the
fall from the new, smaller peak, so it took three times as long and never ended at a share of
0); a list of stat changes is judged in order (Heroes and party, rule 16); the table of sounds
names the hurt picture as what is seen of a stagger inside `knock_gap`; the HUD no longer
quotes a line that R82 changed; the slinger's stone throws a shadow "at the starting
`shadow_min`"; four knobs that were in no registry entry are registered and two reader lists
completed (402 entries); the index's layer lines say "softly" where its table does; and the
thirteen documents' headers say Approved, as the index does.

### Confirmation

The same three reviewers read the fixed text (`git diff 1598697 7f95b04`) and worked the new
figures.

| Area | After `7f95b04` |
|---|---|
| Rules, formulas, criteria | PASS: both blocking issues and all three warnings settled; "the fixes broke nothing in my area" |
| References, dependencies, ownership | PASS: all three blocking issues and all seven warnings settled; the registry validates clean at 402 entries; nothing broken by the fixes |
| Design and scenarios | PASS: all four warnings settled; the dimmed light walked again (down to three tenths within 0.21 s, out 0.3 s after its burst ends, the seventh light waits and no frame draws more than six) |

### Verdict of the third run: PASS

In the reviewers' words at their confirmation: rules, formulas and criteria PASS; references,
dependencies and ownership PASS; design and scenarios PASS. No blocking issue is open.

This run read what changed, not the whole of every document. It shows that a document
confirmed alone can still disagree with its neighbours: any later change to these documents is
followed by a check across them before it is built on.

Left open on purpose, as before, for the combat room to test: pressing at once against the
Mossback, backing away and shooting, and the attention count.

Not checked by this run, as the reviewers listed: the art bible beyond its lines on effects and
shadows; whether ADR-0002's "8 lights on a mesh" counts the sun (the record says it does not);
whether a `hero.fall` sound defined in data sits above the ducking floor (no level is set
yet); the idle pictures themselves; the review logs.

## Fourth run (2026-12-12)

After the third run's PASS (commit `7f95b04`) two rulings changed the documents: R92, a price
on the bow's draw, decided after the creative director's look at the phase gate; and R93, five
small disagreements found by the first reader of the new interface documents. Both are in
commit `07f1fd9`. The third run had said that any later change is followed by a check across
the documents before it is built on, so the check was run a fourth time, on what had changed:
`git diff 3a1929e 07f1fd9` for the thirteen documents, the index and the registry (the design
documents are the same at `7f95b04` and `3a1929e`). Unchanged text stands on the earlier runs.
The three reviewers were those of the third run.

### As found

| Area | Blocking | Warnings |
|---|---|---|
| Rules, formulas, criteria | 1 | 1 |
| References, dependencies, ownership | 0 | 4 |
| Design and scenarios | 1 (the same one) | 4 |
| **Together, counting each once** | **1** | **7** |

The blocking issue: R93 changed the harm figure's lettering in Combat presentation's rule 28
and left its formula 4, its AC-39 and the registry's `harm_chip` on the three sizes rule 28
no longer has. Two reviewers found it independently. Every figure R92 gives (2.81, 3.41, 0.41,
37%, 0.94, 1.25, 0.59) was worked again from the documents' own rules and holds, and the nine
new registry entries agree with their owners.

The warnings: two speed tables with no word on a bow being drawn; "three quarters of its
speed" where percentages on the stat add; the corner key's two sizes in the HUD; two reader
lists in the registry; Interface foundation's table of faces without the harm figure; the
interface documents not yet carrying R93.

### What was done

Ruling R94 (commit `f3f0a21`) answers all eight.

### Confirmation

The same three reviewers read the fixed text (`git diff 07f1fd9 f3f0a21`).

| Area | After `f3f0a21` |
|---|---|
| Rules, formulas, criteria | PASS: the blocking issue and the warning settled; nothing broken |
| References, dependencies, ownership | CONCERNS, nothing blocking: all four warnings settled; one new warning (the tag's parts add to 26 of its 28 units) |
| Design and scenarios | CONCERNS, nothing blocking: all five findings settled; one new warning (the check on `edge_run_foot` still cleared the key's tile, not its tag) |

Ruling R95 answers both new warnings. It also settles a disagreement the independent review
of the interface documents found the same night, which none of the four runs had caught:
Interface foundation's rule 11 asked a HUD piece under the free pointer to show the brass
hand, and the HUD's rules 23 and 26 refuse it. The reviewer of rules, formulas and criteria
read R95 across the documents (`git diff f3f0a21 6cdc97d`): PASS, with one warning (Combat
presentation's AC-43 named no text size), corrected with this part.

### Verdict of the fourth run: PASS

No blocking issue is open. In the reviewers' words: rules, formulas and criteria PASS after
R94 and again after R95; references CONCERNS and scenarios CONCERNS after R94, each with one
warning and nothing blocking, and both warnings are answered by R95.

What this run does and does not show:

- It read what changed, not the whole of every document.
- R95 was read across the documents by one reviewer, not three. The corrected AC-43 was read
  by nobody but its writer before each document's own stamp.
- The disagreement between rule 11 and rule 26 stood through four runs and was found by a
  reader of other documents. A run that reads changes cannot find what was already wrong
  before them; the first run read everything, and missed it.
- Each of R92, R93 and R94 left something behind that the next look found. Any later change
  to these documents is followed by a check across them, as before.

Left open on purpose for the combat room to test, as before: pressing at once against the
Mossback, backing away and shooting (now at a price; the creative director asks that the room
check whether it still costs nothing), and the attention count.

Not checked by this run, as the reviewers listed: the three interface documents beyond the
lines the rulings touch (they have their own review); the art bible; the review logs.

## After the fourth run: ruling R96 (2026-12-12)

One more disagreement between two approved documents was found the same night, and not by
any of the four runs: an engine test of world queries (`prototypes/world-query-spike/`)
compared two body shapes, and its reader noticed that Party movement and camera's rule 1 gave
the party's body rounded ends while Hits, damage and defence's rule 2 and Creature
behaviour's rule 1 say every body is an upright cylinder. Ruling R96 makes the party's body a
plain cylinder. The reviewer of rules, formulas and criteria read R96 across the documents on
the working files: PASS, nothing blocking, one warning (rule 9 did not say where under the
body its ground test is made, which a flat foot makes matter at edges and narrow gaps),
answered the same night by a sentence in rule 9 and a clause in R96. No figure changed.

What this shows about the runs: each run after the first read what had changed, so a
disagreement that stood in unchanged text from the start could pass all four. The first
run read every document whole and missed this one. A fifth run was not made for a change of
one phrase; the confirming look above is what it has.
