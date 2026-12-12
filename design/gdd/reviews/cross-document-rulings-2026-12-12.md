<!-- The coordinating agent's rulings on points where two reviews, or two documents, pulled
apart during the review and revision of 2026-12-12. Each is also written into the documents it
touches, as a decision line the owner may overrule. Kept beside the review logs as the record
of what was accepted and why. -->

# Cross-document rulings (the coordinating agent's, 2026-12-12)

These settle points where two documents disagree or where a review's fix lands in a document
other than the one under revision. Follow them in your document. Where a ruling asks something
of ANOTHER document, put that in your asks file; do not edit the other document. More rulings
may be added to the end of this file while you work; check the file again before you finish.

## R1. Defeat has two input contexts (input-and-bindings, game-flow)
A mode may declare named PHASES. A mode, or a phase of a mode, maps to exactly one input
context at a time. Defeat declares two phases, Watching then Menu; the phase is part of the mode
state Game flow announces, and Input and bindings takes the context from the (mode, phase) pair.
Game flow keeps Defeat as one mode with two phases and says when the phase changes. Input and
bindings rewrites "each mode maps to exactly one context" as above. Nothing else about Defeat
changes. (Owner: game-flow adds the phase wording and the announcement; input-and-bindings
adopts it.)

## R2. A fallen party is never dropped (game-flow, interface-foundation)
Defeat is not a request that can be lost: the fall of the party is a fact. If a higher-priority
mode (Notice, priority 95) holds the moment the party falls, Defeat is not refused and forgotten;
it is held and entered in the frame the higher mode ends. Game flow words this once in rule 8
or 11 and in the States table. Notice keeps its priority 95; no change to interface-foundation.

## R3. Refusals are answered in the same frame (game-flow)
Rule 8's "answers yes or no in that frame" stands. A request that was accepted may later be
displaced by a higher-priority request; that is a separate event, "displaced", announced to the
mode that was displaced and not an answer to the asker. Fix the States table to say Displaced,
not Refused, and make AC-10 test both.

## R4. max_world_step stays at or under think_interval (game-flow, creature-behaviour)
The tighter bound wins: `max_world_step` safe range is 0.05 s to 0.20 s, default unchanged.
Game flow's Tuning Knobs and Formula 2 are corrected to it. The registry's `max_world_step`
note and `world_step` output_range follow (registry ask).

## R5. Press times and clocks (input-and-bindings, hero-actions)
Input and bindings stamps every press and release with the interface clock (real time). It owns
no world time. A consumer that runs on the world clock (Hero actions' `press_memory`) reads the
world clock in the frame it receives the press and measures from there. Input's own timers
(`hold_time`, `switch_window`, `capture_timeout`, `repeat` timing) run on the interface clock.
Input says this once, in its clock rule, and each formula names the clock.

## R6. navigate (input-and-bindings, interface-foundation)
`navigate` is four-way: up, down, left, right. A stick or D-pad push that is diagonal fires the
direction of the larger absolute axis; on an exact tie, vertical wins. Every `navigate` fire
carries a flag `repeat`: false for the first fire of a push, true for each auto-repeat fire while
it is held. Interface foundation reads `repeat` where it now guesses at held versus fresh.
Interface foundation's `focus_cue_gap` is clamped: the gap in force is the smaller of
`focus_cue_gap` and `nav_repeat_interval`; it is no longer required to stay below it by range.

## R7. delete (input-and-bindings, interface-foundation)
`delete` gets defaults: keyboard Backspace and Delete; controller, the face button the letter
board names for "erase" (Input and bindings picks and records it, with the Open Questions line
saying the owner may overrule). Interface foundation cites Input's default.

## R8. Catalogue key (heroes-and-party, hits-damage-and-defence, creature-roster-and-threat-reading)
Heroes and party's stat catalogue is keyed by name AND bearer kind (hero or creature): the same
stat name may exist once for each kind. Hits and Creature roster need no change for this.
Heroes and party's "change health" also answers whether the receiver went Down; Hits' "Take
harm" reads that answer.

## R9. Which sounds duck (sound-playback-and-mix, combat-presentation-and-feedback)
Ducking follows the cue's CLASS, not its bus. Sound playback and mix owns this. A cue of the
Critical class, or a Tell, lowers what its class says wherever it is played; the Interface bus
still lowers nothing by being on that bus. Sound's rule 19, Formula 5 and AC-21 are made to say
one thing. Combat presentation cites it (ask).

## R10. Registry is refreshed once, by the coordinating agent
No reviser edits `design/registry/entities.yaml`. Put every registry change in your asks file;
the coordinating agent applies them together.

## R11. The concept follows what has been decided (game-concept)
Where the concept says no engine is chosen, say Godot 4.7.2 is chosen and was run in the cloud
container. The renderer is a decision of the Milestone 1 architecture record (the look tests
ran in the Compatibility renderer; `project.yaml` says Forward+): the concept names the open
choice and does not pick one. Pillar 2 states the single sanctioned lock as the systems index
does (the sealed heart is the only door that keeps the party from ground, opened by things
found in the world). The MVP proofs are built as real pieces and not thrown away; the concept
keeps their content and their go or no-go and gains one line giving the build order of the
roadmap (walk, then fight, because the party must walk before it can fight; the combat go or
no-go still comes before any region is built on it). Calendar estimates in the concept are
marked "producer's first estimate; superseded by `production/roadmap.md` for planning".

## R12. Condition marks on the creature read (hud, creature-roster-and-threat-reading, combat-presentation-and-feedback)
The read tag carries words first, then condition marks, as combat presentation rule 42 and HUD
rule 30 decided. Creature roster's rule 18 and its UI row are amended from "words only" to
"words, then condition marks" (the creature-roster reviser does this). HUD keeps rule 30.

## R13. Hard or soft (hits-damage-and-defence, hud, hero-actions)
Hits and damage depends HARD on HUD for the account of which hero a blow fell on (hits revises
its Dependencies row). Hero actions replaces "doubled edge" with the HUD's collar look
(HUD rule 19) where it names the held plate (hero-actions reviser).

## R14. Performance and timing criteria
Several criteria are "NOT ASSESSED" because no reference machine is named. Do this for each in
your document: split it in two. One part counts something machine-independent (operations,
allocations, announcements or node counts per frame; a limit on work, not on time) and is a
normal criterion. The other states the time budget and is marked ADVISORY "until the reference
machine is named in the Milestone 1 architecture record (performance budget)". A criterion
that nobody can pass or fail is not allowed to stay as written.

## R15. Stale statements about other documents
Thirteen system documents now exist (systems 1, 2, 6, 7, 8, 9, 10, 12, 13, 29, 30, 31, 36). Where
your document says another of these "is not yet written", "does not exist", or lists a count that
no longer holds, correct it to the fact, and give each written dependency its row in
Dependencies. Systems still unwritten stay "not yet written".

## R16. Where two numbers disagree, count the checked ones
When the review shows a figure that another document states differently, the owner of the figure
is the document whose registry entry names it as `source`. Follow the owner. Where the owner is
the document under revision and the figure was wrong, fix it here and add the registry change to
your asks file.

## R17. Modes that stop the world (party-movement-and-camera, game-flow)
Game flow is right: in Staged (and any mode whose world clock is stopped) nothing in the world
moves, falls or rides. A body that was falling or riding when such a mode begins is HELD with
its speed kept (party movement rule 2) and goes on when the world clock does. Party movement
corrects its edge cases and AC-22 and AC-37 to say so. The party cannot walk during an
entrance; if the owner wants that, it is a change to game-flow rule 4 and the Entrance mode.

## R18. Same-frame order between hands, creatures and conditions (hero-actions)
Inside one world frame: hero releases happen first, then creature strikes, then condition ticks,
then movement. A release and a stagger or Down on the same hero in one frame therefore resolves
as: the release stands (it began in the frame before the blow landed). Hero actions states this
and adds an Integration criterion. Hits rule 27 and Creature behaviour's time and order rule
state the same order (asks).

## R19. Causes of a return (party-movement-and-camera, hits-damage-and-defence)
Party movement owns the closed list of causes of a return to a safe spot, each with a name:
for example `fell`, `drowned`, `stuck`, `ordered` (the exact list is the reviser's, but it is
closed, every cause has a name, and the stuck cause is named). Hits rule 23 charges by cause
and is aligned to these names after revision (ask).

## R20. Wind-up sounds and the slowed moment (combat-presentation-and-feedback, sound-playback-and-mix, game-flow)
When the world slows (the three moments of combat presentation rule 48), the sounds that belong
to running wind-ups (the Tell class) follow the WORLD clock, not real time, so the crest still
lands on the release. Sound rule 8 ("sounds keep real speed") gains this one exception (ask to
Sound and mix); every other sound keeps real speed. Combat presentation says so in rules 11 and
48 and drops the claim that nothing at all is changed by the slow: with the option
`slowed_moments` Off, the fight's outcome and its sounds are identical; with it On, the world
runs slower for the moment and Tell sounds with it.

## R20, widened (2026-12-12, after the revisions)
The exception of R20 covers every sound that belongs to a running wind-up on the world clock:
a creature's tell and its crest (Tell class) AND a hero's wind-up and crest
(`act.<look>.windup`, `act.crest`, Action class). The test is what the sound belongs to, not its
importance class. Combat presentation's revised rule 11 already says this and stands. Sound
rule 8's exception is reworded from "a Tell on the world clock" to "a wind-up sound, of a
creature or of a hero, on the world clock", with its edge case and AC-11 to match. Game flow's
line that says "Tell-class" is reworded the same way. The ask in the Sound asks file that says
hero wind-ups "keep real speed in a slowed moment" is NOT applied; this ruling replaces it.

## R21. Who applies the asks
The coordinating agent hands the asks to four applying agents, each with its own files and no
others: the registry; the systems index and the art bible; and two halves of the design
documents. Within its files an applying agent acts with the coordinating agent's hand (R10).
An ask that conflicts with another ask, with a ruling, or that needs a design decision is not
applied: it is listed in the agent's ledger for the coordinating agent.

## R22. The world clock in the index (2026-12-12, when the asks were applied)
Every written document that counts time on Game flow's world clock names 6 Game flow as a
dependency, and the index lists it. Game flow's earlier wording, that the clock was "an
obligation on the named documents, not an extra dependency", is withdrawn: the documents and
the index must say the same thing.

## R23. A crest lowered in pitch (combat-presentation-and-feedback, sound-playback-and-mix)
A crest asked at pitch p lasts `crest_lead / p`. It begins that long before the release, so its
peak is still the release (combat presentation formula 1, with `pitch` and `crest_span`). The
two crests are defined with a pitch spread of 0.

# Rulings after the cross-document review (2026-12-12)

Three independent reviewers read the thirteen revised documents against each other. Between
them they reported 8 blocking issues and 30 warnings, 28 of them separate
(`design/gdd/gdd-cross-review-2026-12-12.md`). The rulings below decide the ones that needed a
decision. They are the coordinating agent's; the owner may overrule any of them.

## R24. What "strike resolved" carries (hits-damage-and-defence; combat-presentation-and-feedback and hud read it)
Each hit in "strike resolved" also carries the point where the blow met the receiver's body (for
a direct strike, the receiver's middle), and the announcement carries the strike's reason word
(for example `fall`). Hits' rule 26 adds both. Combat presentation's rules 25, 26, 28 and 38 and
its Interactions row then read what is sent.

## R25. Which sounds follow world speed (sound-playback-and-mix, combat-presentation-and-feedback)
A sound definition gains one field, `follows_world_speed` (yes or no; no unless stated). Sound's
rule 2 lists it and rule 8 reads it: this field, and nothing else, is the test of "R20,
widened". Combat presentation's rule 46 sets it to yes on the four wind-up names:
`act.<look>.windup`, `act.crest`, `<kind>.<act>.windup` and `tell.crest`.

## R26. A striker that falls in the frame it strikes (hits-damage-and-defence)
A striker that went down or died in an earlier frame is refused. One that went down or died
earlier in the same frame, before it issued its strike, still strikes. Hits' rule 27 and its
edge case say this, and AC-42 tests both halves. Creature behaviour's rule 3 already says it.

## R27. The hollow edge mark (combat-presentation-and-feedback)
Hollow means "taken on the shield, or turned by armour". The words "and cost no health" are
dropped: outside immunity a landed blow always costs at least 1 (Hits, rule 19).

## R28. Gaps are counted on the sound's own clock (sound-playback-and-mix; Game flow's rule 5 stands)
A sound's waits, gaps and repeats are counted on its clock and in no other way, so on the world
clock they stretch with a slowed world. "At real speed" is withdrawn from Sound's rule 6, and
AC-11 follows: a `min_gap` of 0.5 s at world speed 0.2 has passed after 0.5 s of world time,
which is 2.5 s of real time. There are three clocks and no fourth way of counting.

## R29. The heroes' voice lines run on the interface clock (combat-presentation-and-feedback, sound-playback-and-mix)
The heroes' voice lines (the `voice.<set>.*` definitions) state the interface clock in their
definitions; Sound's rule 2 already lets a definition name a clock other than its group's. So
the last hero's fall line is heard through the start of Defeat, and a rise line asked for while
a menu is open is lawful. Every other sound of the Voices group stays on the world clock.

## R30. Erasing on the letter board (input-and-bindings, interface-foundation)
While a letter board is open the live input context is Menu, whatever mode opened it; the board
erases with `secondary` and turns its page with the tab actions. `delete` belongs to Text entry
on keys: it has no controller default, and it is essential on the keyboard only.

## R31. Conditions' pictures and sounds are the HUD's and Combat presentation's (conditions)
Conditions' Visual/Audio rows cite HUD rules 22, 27 and 37 and Combat presentation's rules 42 to
45 as the answers, and ask for nothing those rules do not give: no hollow shape on `no_acts`, no
mark that jolts or steps, the laying cue on "laid" only, and the creature effect every
`cond_fx_period`.

## R32. A read with no standing (hud)
The tag shows the name, and the hurt word if there is one (the roster's rule 18).

## R33. The drawn arrow joins the true path (combat-presentation-and-feedback)
The drawn arrow leaves from the hero's side and is brought onto the true path, in a straight
blend, over the first `shot_join` (3.0 m; safe range 1.0 to 6.0 m) of its flight. From there it
is drawn exactly where Hits says the shot is. A shot that ends sooner is drawn at its true end
in its last frame. Combat presentation owns `shot_join`.

## R34. A spent shot is not a whiff to the ear (combat-presentation-and-feedback)
The whiff cue plays for a reach or a burst that met nothing. A spent shot plays only
`shot.spent.*`.

## R35. A `think_interval` below `max_world_step` (game-flow yields to creature-behaviour)
Creature behaviour's rule 3 is the answer at run time: the value is reported and held to
`max_world_step`. Game flow's knob note keeps "lower `max_world_step` with it" as tuning advice
only, and cites that rule.

## R36. The party falls in the combat room (game-flow; heroes-and-party, hud, combat-presentation-and-feedback and creature-behaviour cite it)
Until 15 Rest shrines, defeat and return is written, Game flow itself adds the Defeat mode in
the combat room, as a stand-in, with the row the modes table already gives Defeat (overlay,
Staged, priority 90, two phases). Its Watching phase lasts `party_down_hold` (1.5 s; safe range
0.5 to 4.0 s), counted on the clock that runs in a Staged mode. Its Menu phase shows a bare
screen with two choices, like the bare pause screen: "Try again" and "Quit". "Try again" asks
for Loading from Defeat with the room's own tasks and Heroes and party's "restore party", and
Loading ends in Exploring. "Quit" closes the game (rule 19). So the combat room has Boot,
Loading, Exploring, Pause and this Defeat. The stand-in is removed when 15 adds its own Defeat.
Heroes and party's rule 21 names Game flow's stand-in as a second caller of "restore party".

## R37. Raising a fallen hero in the combat room (hero-actions; heroes-and-party, conditions and game-flow cite it)
The combat room tests raising, through a stand-in for the pack until 22 Items, equipment and
inventory is written. Hero actions gains rule 24a. Each attempt at the room starts with
`room_draughts` (2; safe range 0 to 6) draughts. The combat room's pause screen has one row for
each hero, "Draught for <name>". Choosing a row is a use from a menu (rule 24), charged to the
hero who is up. It asks Heroes and party to change the named hero's health by `draught_share`
(0.4; safe range 0.1 to 1.0) of that hero's health limit, rounded down and at least 1, which
raises a Down hero (its rule 9); the raised hero's hand then recovers for `rise_time` (rule 22).
The use is refused, and the reason shown, when rule 24 refuses the charge, when nobody is up,
when no draught is left, or when the named hero is at their health limit. The list of an act's
effects stays closed at two: an act that mends is still a question for 11 Spells and schools.
Heroes and party's Player Fantasy stands and names this rule as the way a hero is raised in the
first room. Conditions' rule 18 stands. Game flow's note on the bare pause screen names the rows.

## R38. Who is up is heard (hud)
The HUD's tick plays on every change of who is up, the automatic change after an act included,
at the new hero's slot, under the limits the tick already has. A knob, `up_cue_auto` (On; Off
allowed), lets the combat room turn the automatic one off. Combat presentation's rule 22 is
unchanged: the cue is the HUD's.

## R39. Two predictions the combat room must test (creature-roster-and-threat-reading, hero-actions)
Recorded with the first knob to turn, and no figure changed on paper. (a) Pressing at once kills
a Mossback in about 5 to 7 s for 20 to 40 harm, because the hew's jolt 70 beats its footing 60;
the first knob is the plodder's footing, to above 70. (b) Backing away and shooting costs nothing
against every kind slower than the party, and Tobin's whole pool (8 kindles, 176 harm) is more
than a Mossback's 160 health; the first knob is `feet` on shots (Hero actions, rule 19), the
second is what 24 Attrition and supplies charges for arrows.

## R40. Where shots and falls sit in a frame (hits-damage-and-defence; R18 extended)
The movement step of R18's order has an order of its own: bodies move, then shots in flight
step and resolve where their paths meet a receiver, then landings are charged (a fall's harm).
Hits' rule 27 says so, and its sentence that every strike of a frame is tested before that
frame's movement is narrowed to the strikes heroes, creatures and conditions issue. Heroes and
party's count at the end of the frame comes after all of it.

## R41. Why most sounds are not slowed (sound-playback-and-mix, game-flow)
The reasons are rewritten against the slowed moments that exist: 0.10, 0.30 and 0.40 s (Combat
presentation, rule 48), under `slow_max_duration` 1.0 s. No rule changes.

## R42. Who raises the "controller lost" notice (game-flow)
Game flow does, when it enters Pause for that reason (rule 17).

## R43. A stagger that came too late still starts the rest (hits-damage-and-defence, creature-behaviour)
Hits' `stagger_rest` runs from every stagger Hits announces, whatever the receiver's own system
made of it.

## R44. Formula names in the registry (registry; hero-actions, hits-damage-and-defence, conditions)
Where the registry gives a formula a longer name than its document does, the registry entry's
notes say "Named `<name>` in its document". A document that cites another document's formula
uses that document's own name: "formula 2, `edge`", not `attribute_edge`.
