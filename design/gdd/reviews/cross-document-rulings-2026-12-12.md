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

# Rulings after the second reviews (2026-12-12)

Each of the fourteen documents was reviewed a second time by a reviewer who had not written or
revised it. The concept was approved. The other thirteen each came back NEEDS REVISION with one
to four blocking items, 25 in all; every blocking item of the first reviews was found answered.
Where a blocking item needed a decision, the coordinating agent ruled as below. Each stands
until the owner overrules it. An item whose fix is a plain correction has no ruling here; the
review logs carry it.

## R45. The way a barring creature stands across (creature-roster-and-threat-reading, creature-behaviour, party-movement-and-camera)
A creature is solid to the world, so it cannot stand in a way narrower than its body. Two
widths are told apart. The *road* is the trodden strip, and `bar_road_width` (2.8 m) stays what
it was for the check on data: a kind that `bars` must be wider than the road, twice its radius.
The *clear way* is the open width between the walls, banks or drops at the creature's body. A
barring creature may be placed only where the clear way is at least as wide as its body and
less than its body plus `bar_way_slack`, 0.6 m (safe range 0.0 to 0.7 m; it must stay under the
party's body, twice `body_radius`, 0.8 m). So the creature fits, and the party cannot pass on
either side wherever the creature stands in the way. The `loomer`, 3.0 m across, bars a clear
way of 3.0 m to under 3.6 m. `bar_way_slack` is Creature roster's knob. (This ruling first called it `bar_gap`; that name
is Creature behaviour's knob for the distance a barring creature keeps from the party, 0.1 m,
so the new one was renamed the same day.)

## R46. Creature bearers in the stat catalogue (heroes-and-party, creature-roster-and-threat-reading, creature-behaviour)
Heroes and party gains two calls. "Add creature bearer" takes a kind's stat bases, as that
kind's row in the roster gives them, and gives back a bearer. "Remove bearer" drops it with
every modifier on it. Creature behaviour makes the first call when a creature is made and the
second when its body is removed. For a creature bearer only "stat changed" is announced. Every
call about health, mana, Down, standing or restoring is for heroes and refuses a creature
bearer by name. Ruling R8 stands: the catalogue is keyed by stat name and bearer kind.

## R47. Which bearers a condition can lie on (conditions)
Every kind in the roster of conditions states its bearers: heroes, creatures, or both. A kind
is "both" only where the documents already say what it does to a creature (Creature behaviour,
rule 38, and this document's own modifiers). A modifier that names a hero's attribute bears on
heroes only. Cursed lowers Fortune, an attribute, so in this roster it lies on heroes only; a
curse on a creature waits for 11 Spells and schools. When Heroes and party refuses a modifier
for any reason, not only a full bearer, the condition is not laid and the refusal is announced
with its reason.

## R48. A return has its own reason word (hits-damage-and-defence, combat-presentation-and-feedback)
The harm of a return (Party movement and camera, rule 17) is a direct strike with the reason
`return`. A fall's is `fall`. Combat presentation's hard landing plays for the reason `fall`
only, so a return keeps "no sound of its own".

## R49. What the HUD counts as a blow (hud)
A blow is a hit of a reach, shot or burst strike whose harm taken is above 0. Only a blow knocks
a plate. A hit of a direct strike (a poison burn, a fall, a return, a trap) moves the tube, the
tide mark and the hurt picture and does not knock. A hit whose harm taken is 0 moves nothing on
the plate; Combat presentation tells it, by its edge mark or its cue for an immune hit. (The
hollow mark keeps the meaning ruling R27 gave it, a blow taken on the shield or turned by
armour, whatever it cost; this ruling does not make it the sign of harm 0.)

## R50. Walking down a drop does not depend on the frame (party-movement-and-camera)
The walk of one step is cut into pieces no longer than `ground_probe_step`, 0.1 m (safe range
0.05 to 0.2 m; a piece times the tangent of `max_slope` must stay under `step_height`). After
each piece the body is set down on walkable ground found within `step_height` below its feet.
If there is none, the body is in the air from that piece on. A sheer drop higher than
`step_height` is therefore a fall at any speed and any frame rate, and a walkable slope is
walked down at any speed.

## R51. Safe ground on loading (party-movement-and-camera)
A load restores the saved safe ground. Every other placing sets safe ground to the placed point.

## R52. A second push (party-movement-and-camera, hits-damage-and-defence)
Party movement's rule 15 stands: a new push replaces what is left of the old one only if it is
at least as fast, and an equal push does replace. A slower one is ignored. Hits says the same.

## R53. When a return happens and what the picture does (party-movement-and-camera)
The rules stand: on the step the cause is met the body is placed on safe ground and the return
is announced. The picture is dark on that frame and clears over `return_fade`, 0.15 s (safe
range 0.0 to 0.5 s), at the new place. The party can move while it clears. There is no fade
before the move, so there is no time in which the body is neither here nor there.

## R54. A swap that would make a new clash (input-and-bindings)
A swap is refused when it would give the moved action an input that another action already
holds in any context the moved action lives in. The refusal names that other action. Nothing
changes.

## R55. Keys that type, in Text entry (input-and-bindings)
In Text entry a key that types a character types it, whatever it is bound to. `confirm`, `back`
and `delete` fire there only from keys that type nothing, and from the controller. Space is a
typing key.

## R56. What Capture takes, by kind of action (input-and-bindings)
An action with two axes takes either one stick or four buttons, captured one direction at a
time in the order up, down, left, right. Only `look` may take the mouse's movement. An action
with one axis (`scroll`) takes the wheel or two buttons. A capture given up part-way leaves the
old binding whole. Where the document's own tables say otherwise for one action, the document's
table is kept and the general rule names the exception.

## R57. AC-40 of Input and bindings
The criterion is a count of frames (6). The 100 ms figure is ADVISORY until a reference machine
is named (ruling R14).

## R58. Defaults for a sound definition's limits (sound-playback-and-mix, combat-presentation-and-feedback)
A definition may leave out its limits and its spreads. A missing `max_instances` is
`default_max_instances`, 4 (safe range 1 to 8). A missing `min_gap` is `default_min_gap`,
0.05 s (safe range 0 to 0.5 s). A missing spread is none. Combat presentation's "Sound's
defaults hold" is then true.

## R59. Who may set `pitch` and `from` on a request (sound-playback-and-mix)
The limit is by definition, not by asker. A definition says whether it takes `pitch` and
whether it takes `from`; the default is no. A request that sets one on a definition that does
not take it is played without it and noted once. There is no owner field and no asker.

## R60. The combat room has six modes (game-flow)
Boot, Loading, Exploring, Pause, Defeat, and Notice, which Interface foundation adds at
start-up (its rule 24). The stall notice and the offer after a failed load are Notices.

## R61. Hero actions' "Up changed" row follows R38 (hero-actions)
The tick plays on every change of who is up, the one after an act included, unless
`up_cue_auto` is Off.

## R62. The later of two acts in one frame (interface-foundation)
It is dropped silently: no cue and no outcome. It is listed with the other silent cases of
rule 44.

## R63. Where a fresh `navigate` goes at the end of a list (interface-foundation)
A named neighbour wins. Failing that, the nearest piece in that direction by formula 4. Only
when neither gives a piece does a list wrap to its other end, and a grid to the far end of the
same column or row. A repeat never wraps.

## R64. A sleep that ends by time (creature-behaviour)
When `asleep` ends with nothing else rousing the creature, it becomes Wary if it is away from
home and Unaware if it is at home.

## R65. The sound of a whiff, by look (combat-presentation-and-feedback)
Each look's row names its whiff sound, `act.whiff.light` or `act.whiff.heavy`. A burst asks for
`burst.fire` at its release whether or not it meets anything, and a burst that meets nothing
adds no second sound. Ruling R34 stands for the rest: a spent shot plays only `shot.spent.*`.

# Rulings after the second cross-document run (2026-12-12)

The second run found every blocking issue of the first run settled, 3 new blocking issues (all
from walking scenarios) and 17 warnings. Its three findings files are kept with the session's
working notes; the report `design/gdd/gdd-cross-review-2026-12-12.md` carries the summary. The
rulings below answer what needed a decision. R77 is not a finding: it carries the owner's
ruling of the same day into the design documents.

## R66. What a blow is, in Combat presentation (combat-presentation-and-feedback)
Combat presentation takes ruling R49's definition into its rule 29: a blow is a hit of a reach,
shot or burst strike (reason words `blow`, `shot`, `blast`) with harm above 0. Its rules 29 to
33 (the hit sound, the cry, the view kick, vibration, the edge mark) apply to blows only. A
direct strike gets none of them: `fall` has rule 38, `return` has nothing of its own (R48),
`poison` has the condition's tick. The edge case that calls a fall and a condition a blow says
"a strike with no source" instead. What a trap's strike shows is decided in the traps'
document.

## R67. A creature's fall (creature-behaviour, hits-damage-and-defence, combat-presentation-and-feedback)
A creature's fall is charged by Hits' formula 7 on the creature's own health limit, and the
result is held to `harm_cap`. The direct strike carries the reason `fall`. Formula 7's
`max_health` says so: a hero's 1 to 999, a creature's up to `creature_health_max`, the result
never above `harm_cap`. Combat presentation's rule 38 plays the party's hard landing only when
the one struck is a hero. Every move of a creature's body, pushes and lunges included, is
tested for ground in pieces no longer than `ground_probe_step`, as Party movement's rule 9
tests the party's (R50).

## R68. Creature bearers do not depend on the party (heroes-and-party)
"Add creature bearer" and "remove bearer" are accepted in every state of the party: No party,
Building and Live. Only the calls about heroes are refused while there is no party. So a place
may make its creatures before, during or after the party is built.

## R69. "Try again" builds the party anew (game-flow, heroes-and-party, hero-actions)
The stand-in Defeat's "Try again" does not call "restore party". Its Loading tasks are the
combat room's launch tasks, in this order: build the party as at launch (Heroes and party's
building step, with the first party of its rule 22), then load the room and make its
creatures. So every attempt starts as the first did: every hand Ready, full health and mana,
no modifier, no stagger rest, no steadied time, draughts back to `room_draughts`. No "hero
raised" is announced, so no rise cue or line plays behind the loading screen. The launch of
the room uses the same tasks in the same order. Heroes and party's rule 21 no longer names
Game flow as a caller of "restore party".

## R70. Cues limited per hero have no gap in Sound (combat-presentation-and-feedback, hud)
A gap in a Sound definition counts by name, not by hero, so it must not be what limits a cue
that every hero is promised. Combat presentation's rule 46 states `min_gap` 0 for every name
it limits per hero: `act.crest`, the wind-up names, `act.break`, `hero.stagger`, the
`hero.band_*` names, `hero.rise`, `hero.heal` and `hero.fall`; the limit per hero stays
Combat presentation's own, as its rule 46 already says. "A fall is never held back by a gap"
stands, and the 0.5 s on `hero.fall` becomes a limit per hero. The HUD's tick states its own
limits: `min_gap` 0 and at most one tick a frame, for the last change of who is up in that
frame.

## R71. Landing on a creature (party-movement-and-camera, creature-roster-and-threat-reading)
The top of a creature is not ground, and touching it is not a landing. A body that comes down
on a creature slides off toward the place where it last stood on ground, and the fall goes on
until it reaches ground: one landing is announced, there, with the whole height from where the
fall began. So a creature never softens a fall, and a creature that bars a way cannot be
passed by dropping onto it. If there is no room for the body on that side, it is a return to
safe ground with the cause `stuck`. Creature roster's rule 20 adds advice for whoever lays out
a place: no ledge the party can reach should hang over a barring creature.

## R72. A receiver that died earlier in the same frame (hits-damage-and-defence)
A receiver that died or went Down earlier in a frame is still touched by that frame's later
strikes and takes nothing from them. Such a strike is not a whiff, as a strike on an immune
receiver is not.

## R73. The tick for who is up takes its slot's note (hud)
The HUD's tick is asked with the pitch of the new hero's slot, the same `ready_steps` note
Combat presentation's ready cue uses, so the ear hears the same four notes for "ready" and for
"up". Its definition takes `pitch` (R59).

## R74. The plates stay in view while the party's fall is watched (game-flow, hud)
The stand-in Defeat asks the HUD for its plates in its Watching phase, as the HUD's rule 7
allows a mode's owner to ask. The four Down plates are the visible equal of the fall cue for
the whole 1.5 s.

## R75. Two names used twice (creature-roster-and-threat-reading, creature-behaviour)
In Creature roster's formula 2 the variable `might_base` becomes `kind_might`: `might_base`
stays the name of Hits' formula for a hero. In Creature behaviour's formula for a pushed
creature the variable `slide_speed` becomes `push_slide`: `slide_speed` stays Party movement's
knob.

## R76. Game flow's two soft dependencies (game-flow, interface-foundation, hero-actions, systems-index)
Game flow depends softly on 29 Interface foundation (the notices of its rules 17 and 18 and
the combat room's bare screens are drawn with its kit) and softly on 8 Hero actions, in the
combat room only (the draught rows of its rule 24a). Both sides and the index's row 6 say so.

## R77. Lights that move (combat-presentation-and-feedback, systems-index)
The owner, 2026-12-12: "Torch spell / player light is needed. Spells and projectiles need to
be able to cast dynamic light." And: "Perhaps spell light and torch light doesnt need to cast
shadows if that's too computer heavy, but just cast light. You decide what's feasible and if
it will look fitting".

- A look in Combat presentation (a shot's, a burst's, an effect's) may carry a light. Its
  fields are data: `light_colour`, `light_reach` in metres, `light_strength`, and `light_fade`
  in seconds, the time it takes to go out when its carrier ends. The light follows its
  carrier. It casts no shadow.
- A light is never the only sign of anything. Every tell, hit and condition reads without it.
- At most `fx_lights_max` such lights are drawn at once: 6 to start, safe range 0 to 8. When
  more are asked for, the ones nearest the eye are drawn, and a light that loses its place
  goes out over its `light_fade`; none pops. How many lights the picture can afford is 4
  Period rendering's to settle, within what the rendering decision record measures.
- Looks of fire and of magic carry a light from the start; arrows and stones carry none.
- The light the party carries (a torch spell) belongs to 11 Spells and schools, and the
  systems index says so against that system. It is one more light, always drawn, outside
  `fx_lights_max`.

# Ruling after the confirmation checks of the second cross-document run (2026-12-12)

The three reviewers of the second run read the fixed text (commit `51627eb`) again. The
rules reviewer passed it; the other two left the notes this ruling answers. It stands until
the owner overrules it.

## R78. Lights and the rule on bright effects, and five smaller notes (combat-presentation-and-feedback, hud, systems-index, party-movement-and-camera, hits-damage-and-defence, heroes-and-party, hero-actions, game-concept)
Lights (Combat presentation, rules 10a and 49, new formula 9a):

- A look that carries a light is a bright effect of rule 49. The light is no beginning of its
  own: carrier and light count once toward `flash_max`, and the light has no cover of its own.
- A light follows its carrier's form. Beside a carrier drawn at full it reaches its
  `light_strength`. Beside one drawn dim (the fourth beginning in a second, over
  `bright_cover_max`, or under the option `bright_effects` Dimmed) it reaches
  `light_dim_share`, 0.3 (safe range 0 to 0.5), of it. At 0 a dim carrier has no light.
- A light never comes on in one frame. It rises over `light_rise`, 0.1 s (0.05 to 0.2 s), and
  goes out over its `light_fade`, as before.
- `light_strength` has a unit: a share of full sunlight on the same surface, so that 1.0 lights
  a surface at the carrier as brightly as the sun does. First value for `kindle`'s burst: 1.0,
  safe range 0.5 to 1.5, for the combat room to correct by eye. How the figure is drawn is 4
  Period rendering's, within the rendering decision record.
- "No flash of the whole picture, ever" stands. It is about what is drawn over the picture.
  What a light does to the place is held by the four points above.
- The light the party carries is steady. Rule 49 does not judge it and Dimmed does not change
  it. 11 Spells and schools is asked to light it and put it out over no less than `light_rise`.

Smaller notes:

- Combat presentation's rule 23: a creature that died earlier in the frame and is touched
  again (R72) gets nothing, no flinch, piece, puff or sound. It is not the immune row (AC-90).
  The HUD's rule 16 says the same of a hero who went Down earlier in the frame.
- The HUD depends softly on Combat presentation for the tick's notes (`ready_steps`, R73).
  Both documents and the index's row 30 say so, and the index lists the pair among its
  two-way relationships.
- A slide off a creature's top that ends in a `stuck` return (R71) costs nothing, as every
  `stuck` return does, and the fall it cut short is not charged. That is meant: the party is
  put back where it came from and gains no ground. Party movement's rule 14 and Hits' edge
  case say so.
- Heroes and party's Open Questions marks the second caller of "restore party" as withdrawn by
  R69. Hero actions no longer says the index "is being corrected".
- The concept's Open Questions no longer holds the carried light as open: the owner ruled it
  (R77).
- The registry gains `light_rise` and `light_dim_share`, and its lists of readers are brought
  into step for nine entries.

Added at the second confirmation check (after `964f3e5`), to R78's lights:

- A light's peak is worked once, as its carrier begins, as the carrier's own form is. A change
  of the option is followed by the carriers that begin after it.
- A light's step in a frame is at most half its peak, up or down, so at any frame rate it
  takes two frames to come on or go out.
- A light holds its place among the `fx_lights_max` until it is out. A nearer light that
  takes the place waits at 0 until then. So in no frame are more than `fx_lights_max` drawn
  (formula 9a; AC-87, AC-89).

# Rulings at the phase gate (2026-12-12)

The coordinating agent decided these three at the phase gate, after the creative director's
look. They stand until the owner overrules them.

## R79. Soft effect cards (combat-presentation-and-feedback, game-concept)
Why: the art director found at the gate that hard or dithered card edges with no fades are the
hard-edged look the owner has rejected three times ("You overdid it with the low poly and
pixelatedness. The references are not geometric, just crudely modelled. And textures are mushy
rather than pixelated"; "font too pixelated. not the style i was going for."; "Mushy wide
shadows sounds better."). The creative director agreed, with four amendments, which are (c) to
(f) below.

- (a) Soft things (dust, spray, smoke, fire, sparks, the streak of a swing) are flat cards that
  face the view, with soft edges that blend into the picture: smooth see-through blending for
  dust, spray and smoke; added light for fire, sparks and magic. Dithered edges are dropped.
- (b) Card pictures stay period-sized and are read with filtering, so they look soft and never
  pixelated or sharp. Pillar 5's limit for each object holds for a card.
- (c) A card or a piece is at full strength in the frame it begins. Nothing fades in. It may
  fade out over `fx_fade_out`, 0.12 s (safe range 0 to 0.3 s; at 0 it vanishes in one frame as
  before). This keeps the moment of a blow sharp for Pillar 4's timing.
- (d) The streak of a swing may be soft, and is gone within `fx_fade_out` of the swing's end.
  "No trail that smears" stays.
- (e) "No glow" is kept in this sense: nothing is drawn as a halo on or round a creature or an
  interface piece, there is no bloom over the whole picture, no wash and no flash of the whole
  picture. A card of fire or magic may itself be bright, and carries rule 10a's light.
- (f) Rule 49 (bright effects) still rules how much brightness there may be, and gains one case:
  a bright effect whose card lies over any part of a creature whose tell has begun and not yet
  ended, as seen from the eye, is drawn in its dim form for as long as it does. A bright card
  never hides a tell.

## R80. A shadow by smallest width (combat-presentation-and-feedback)
Why: the owner's wide soft shadow (an edge of about 24 cm at the chosen setting) leaves a 3 cm
spear's shadow too faint to see in the engine test. The creative director agreed: a shot is read
from the shot itself, its release and its sound, so the cost is small.

Whether a thing throws a shadow is judged by its smallest width, not its length. A thing whose
smallest width is under `shadow_min`, 0.15 m, throws none. So an arrow or a bolt in flight has
no shadow; a thrown stone 0.2 m across and every creature has one. No dark blob is drawn under a
shot. If players in the combat room lose track of shots, the shot is made easier to see or its
sound clearer; nothing is put under it.

## R81. Pillar 5's wording after the creative director's look (game-concept)
Why: the creative director's look owed since 2026-12-07 was given on 2026-12-12, with the
verdict CONCERNS and four fixes. This ruling applies all four, and brings two older lines of the
concept up to date.

1. The intended tension of Pillar 5 is this: each object is built to 1999 limits, while the
   number of objects, the effects and the light are not limited. So a scene can outgrow the look
   its objects promise, and staging has to hold them together as one picture.
2. An effect's card or piece is held to the same limits as any object (texture size, polygons).
   How many there are, how they blend and the light they carry belong to the scene, and may be
   modern.
3. The pillar says where its limits are given as numbers: the art bible's "## 8. Asset
   Standards".
4. The anti-pillar's allowed exceptions are dynamic shadows, lights that move (the owner,
   2026-12-12: "Spells and projectiles need to be able to cast dynamic light.") and modern scene
   scale.
5. The concept's review note and its Next Steps say the look was given and its fixes applied.
6. The concept's line on a mover's shadow follows the owner's ruling of 2026-12-12 ("Mushy wide
   shadows sounds better."): a mover's shadow is soft with a wide edge, no light other than the
   sun casts a shadow, and the figures are in `docs/architecture/adr-0002-rendering-path.md`.

## R82. Idle faces (hud)
Why: the owner, 2026-12-12: "The base faces need very slight variation for "idling". MM6 has
this as well". The coordinating agent wrote the ruling below to carry that out. Part (f) is the
coordinating agent's own proposal, which the owner has not seen and may strike.

- (a) The rest picture of a hero has four idle variants, each differing from it very slightly
  and lining up with it exactly: `rest_left` and `rest_right` (the eyes glance to one side),
  `rest_blink` (the eyelids closed) and `rest_shift` (a very slight change of the face).
- (b) While a plate shows the rest picture and nothing else asks for a picture, it shows an idle
  variant now and then: a blink held for `idle_blink_time`, 0.12 s (safe range 0.08 to 0.2 s),
  after a gap of between `idle_blink_gap_min`, 3 s, and `idle_blink_gap_max`, 7 s; a glance or
  a shift held for `idle_glance_time`, 0.9 s (0.5 to 1.5 s), after a gap of between
  `idle_glance_gap_min`, 8 s, and `idle_glance_gap_max`, 20 s. A blink never falls inside a
  glance.
- (c) The gaps are drawn from a seeded generator kept for each plate, seeded from the hero's
  slot, so that the four plates do not move together and a test with a given seed sees the same
  sequence every run. The time is counted on Game flow's interface clock, as the HUD's other
  timers are.
- (d) Any other picture (acting, hurt, a condition's face, down) takes the plate at once, in the
  frame it is asked for. Idle timing starts afresh when the rest picture returns. Idle variants
  carry no information and no sound.
- (e) With the interface motion option off, no idle variant is shown.
- (f) Proposed, not yet seen by the owner: a hero in the Grave band who would show the rest
  picture shows `battered` instead (the same sitter, awake, with a black eye, a cut brow and a
  split lip). It has no idle variants. If it stands, Heroes and party's "Grave is shown by the
  plate, not by a fifth picture" changes with it.

So each hero has eleven painted pictures: rest, acting, hurt, down, ailing, addled, the four
idle variants and `battered` (ten if (f) is struck). The registry gains the six idle knobs.

## R83. A reel shares the plate's gap (hud)
Why: the closing check found that one plate can begin four movements in a second (a knock, a
reel, and two more knocks) against `flash_max`, three, because a reel could begin from any state
and was outside `knock_gap`.

- (a) One gap for each plate covers the knock, the jolt, the reel and, with interface motion
  off, the cleat: none of them begins until `knock_gap` has passed since the last of them began
  on that plate.
- (b) A blow that staggers still reels in place of its knock, as before. A stagger that comes
  inside the gap (after an earlier blow or a refusal on the same hero) begins no reel and no
  cleat. It is still told by things that do not move: the hurt picture holds for
  `plate_reel_time` from the stagger, the action shape shows the act broken if one was, and
  Combat presentation's cue sounds.
- (c) In the plate's movement table, Reeling is entered from Still only, and the knock's and
  the jolt's entry count the last reel as well. Knocking and Jolting no longer leave for
  Reeling, since inside them the gap has not passed.
- (d) A criterion tests it: for blows, refusals and staggers at any timing on one plate, no
  second holds more than `flash_max` movements begun; and a stagger 0.1 s after a knock began
  begins no reel while the hurt picture holds for `plate_reel_time`.

## R84. The "steadied" pin on the read (hud)
Why: the closing check found the pin had no size or place, so nothing showed that the tag with
two marks, the tally and the pin fits inside `read_w_max`.

- (a) The pin is one small brass piece, 6 units wide and 12 high (the height of a mark), in one
  colour, with no lettering. It stands last on the tag: 2 units after the tally, or 2 units after
  the last mark when there is no tally, or 4 units after the words when the creature bears no
  condition.
- (b) The marks begin 4 units after the words and sit edge to edge; the tally, 2 wide, follows
  the last mark with no gap, as on a hero's plate.
- (c) The sum: `words_w + 4 + marks_shown × mark_size + 2 + 2 + 6 ≤ read_w_max`. With the
  starting values the marks, tally and pin take 38 units and the words have 162. At the
  narrowest `read_w_max`, 160, the words have 122. Words too long for their share are fitted by
  the HUD's rule 31. The sum joins the HUD's knob interactions.
- (d) The pin is one more picture in the HUD's asset list. AC-71 checks the places and the sum.

## R85. A faint sound does not lower the mix (sound-playback-and-mix)
Why: the closing check found that a Tell heard faintly from far away lowered everything else by
as much as one at the listener's feet.

- (a) A sound asks for lowering (formula 5) only while its own loudness at the ear, worked out
  before any lowering and before the player's sliders, is at or above `duck_gain_floor`, 0.05
  (safe range 0.02 to 0.2). That loudness is
  `10 ^ ((level_db + take_db + blocked_db) / 20) × distance_gain`. A sound with no place in the
  world has a `distance_gain` of 1.
- (b) It is judged every frame. A sound that comes nearer starts to lower the others when it
  crosses the floor, and the cut still arrives within `duck_attack` and lifts over
  `duck_release`, which keeps the mix from fluttering at the floor.
- (c) The registry gains `duck_gain_floor`. A criterion tests a Tell just under and just over
  the floor.

## R86. Several changes as one (heroes-and-party)
Why: the closing check asked what the call is named, whether groups nest, and what happens to a
group left open when building ends.

- (a) There is no group to open or close. A source that wants several changes made as one gives
  them in one call, as a list. So nothing nests and nothing can be left open.
- (b) The list is taken whole or refused whole. If any change in it would be refused, none is
  made, and the refusal names the first that failed.
- (c) When the whole list is in, final values are worked out once, lower tiers first, pools are
  cut once, and each announcement is made once for each stat that ended different from how it
  began.

## R87. A second step, and a floor under walking speed (party-movement-and-camera)
Why: three items were left from the second review.

- (a) Step smoothing. When a second rise or drop comes before the first has been smoothed away,
  what is left of the gap between the view and `eye_height` is added to the new one, and the
  sum shrinks to nothing as a straight line over a fresh `step_smooth_time`. The gap is never
  more than `step_height` up or down; anything over is taken at once.
- (b) The walking speed. Formula 3 becomes
  `target_speed = max(party_walk_speed × direction_factor × careful × ground_factor, speed_floor) × move_length`,
  with `speed_floor` 0.3 m/s (safe range 0.1 to 0.6). A stick held fully over never moves the
  party slower than the floor, whatever the factors; a stick held part way still scales it. The
  worked boundary uses the lowest ends of the ranges (1.5 × 0.5 × 0.2 × 0.2 = 0.03 m/s), which
  the floor lifts to 0.3.
- (c) The registry gains `speed_floor`. The ten movement knobs the second review listed as
  missing from it (`safe_ground_time`, `accel_time`, `stop_time`, `air_control`, `slide_speed`,
  `push_decay_time`, `place_search`, `fall_accel`, `fall_speed_max` and `wade_factor`) were
  checked on 2026-12-12 and are all there, with the document's values; nothing is added.

## R88. The tallest screen; a message that is waiting (interface-foundation)
Why: two items were left from the closing check.

- (a) The game is laid out and tested for screen shapes from 4:3 to 32:9, so for a canvas from
  640 by 480 to 1280 by 360 units. The edge frame is therefore 360 to 480 units high; the HUD
  and Combat presentation give `frame_h` that one range. On a shape outside these the game
  still runs and the world picture still fills the screen with no bars; every piece keeps its
  anchor by formula 3. Nothing more is promised there, and nothing is tested.
- (b) A message that is waiting when the base mode changes is dropped, as one that is showing
  is. A message waiting when a sheet opens still shows after the sheet closes.
- (c) Two choices the fixing agent made at the closing check stand: a held direction ticks at
  each step, and a step that comes one frame early may lose its tick (rule 41); and interface
  art is painted at 12 screen pixels to a unit, the size of a 4320-line screen, so that it is
  only ever scaled down.

## R89. How many effect lights (combat-presentation-and-feedback)
Why: the rendering path lights one piece of the world with at most eight lights other than the
sun, and the light the party carries is always one of them (ruling R77).

`fx_lights_max` keeps its starting value, 6, and its safe range becomes 0 to 7 (it was 0 to 8),
so that `fx_lights_max` + 1 is never more than eight. The rendering decision record states the
same sum.

## R90. Six small points from the confirming checks (hud, hits-damage-and-defence, game-flow, sound-playback-and-mix, party-movement-and-camera, combat-presentation-and-feedback)
Why: after rulings R79 to R89 were applied, each document's second reviewer read the changes.
Thirteen confirmed them; the HUD's found one test case left behind by R82 (f). Five others gave
one recommended point each. All six are settled here.

1. HUD, AC-17: a hero in the Grave band with nothing else to show shows `battered` (rest only
   if the owner strikes R82 (f)); a hero in the Whole band with nothing else shows rest or one
   of its idle variants. The registry gains the idle gap's formula, `idle_gap`.
2. Hits, rule 14 and two edge cases: a shot that meets the party in the very frame in which its
   last Standing hero went Down stops there, and the hero who went Down last in that frame is
   touched and takes nothing (R72). From the next frame on a shot flies on through.
3. Game flow, rule 2a: a phase request is judged as it is asked, and refused only if its mode
   is not on top at that moment or the asker is not its owner. Once granted, it may have to
   wait for a frame with no stack change and its mode on top; it is not refused for waiting,
   and it is dropped only if its mode is closed meanwhile.
4. Sound, formula 5: a sound of importance 3 or more that is defined under `duck_gain_floor`
   even at the listener's feet can never lower the rest. It is loaded and plays, and the load
   reports it to the team.
5. Movement, the states table: On ground becomes In the air only when no ground at all lies
   within `step_height`; ground found there that is too steep makes the body Sliding (rule 9).
   The registry's `target_speed` now carries `speed_floor` (R87).
6. Combat presentation, formula 9a and rule 49: a bright card drawn dim over a creature in its
   tell has its light at `light_dim_share` of its strength for those frames, and at full again
   after, moving at `light_fade` and `light_rise`. The return to full is not a beginning.

## R91. What the third check across documents found (hud, combat-presentation-and-feedback, heroes-and-party, game-flow, creature-behaviour, creature-roster-and-threat-reading, systems-index, the registry, ADR-0002)
Why: rulings R79 to R90 and the closing checks' revisions were each confirmed inside their own
document. Nobody had read them across documents. A third run of the cross-document check, on
everything changed since the second run's PASS (`366f603` to `1598697`), found 5 blocking
points and 12 warnings between its three areas (two of them found twice). All are settled
here.

1. HUD AC-25: the second strike in the frame is a direct strike that names the hero. Since R90
   (2), a creature's reach strike can no longer touch a hero who went Down earlier in the
   frame (Hits, rule 14), so the criterion could not be set up as written.
2. The height of the edge frame is `canvas_h` (Interface foundation, formulas 2 and 3), 360 to
   480 units on the supported screens. `frame_h` is the sheet frame's height and is always
   360. HUD formula 7, Combat presentation formulas 3 and 6 and their three registry entries
   wrote `frame_h` for the edge frame; they now write `canvas_h`. No value changes.
3. Combat presentation, formula 9a: a light falls by at most `light_from` × min(dt /
   `light_fade`, 0.5) a frame, where `light_from` is the strength it had in the frame it began
   to fall. So a light dimmed by a tell (R79, R90 (6)) reaches its new level within
   `light_fade`, and at `light_dim_share` 0 it goes out and gives up its place. Before, the
   fall was counted from the new, smaller peak: it took 0.7 s in place of 0.21 s, and never
   ended at a share of 0. AC-91 now tests the fall. The registry's `light_dim_share` names the
   tell case.
4. Heroes and party, rule 16 (R86): each change in a list is judged against the state the
   changes before it leave. A list that takes one modifier away and adds another fits at the
   limit of `max_modifiers_per_bearer`.
5. Combat presentation, rule 46: what is seen for `hero.stagger` is the plate's reel or the
   cleat and, inside `knock_gap`, the hurt picture (R83).
6. The HUD no longer quotes a line of Heroes and party that R82 (f) changed. Both documents
   carry the proposal of the `battered` picture; both go back if the owner strikes it.
7. Game flow's own header says Core, as the index has said since the mapping pass, and its
   open question on the layer is answered.
8. The index asks the art for eleven pictures for each hero (ten if `battered` is struck), not
   six, and four of its layer lines now say "softly" where its table does (17 on 8; 25 on 7;
   41 on 2, 8 and 30; 46 on 2).
9. ADR-0002 gives `fx_lights_max` the range 0 to 7 and states the sum `fx_lights_max` + 1 ≤ 8
   (R89 said it did; it did not).
10. Creature behaviour and the roster say the slinger's stone throws a shadow "at the starting
    `shadow_min`, 0.15 m": the knob is Combat presentation's, and at 0.25 m the stone would
    throw none.
11. The registry: `knock_gap` is also read by Combat presentation; `shadow_min` by Creature
    behaviour and the roster; four knobs that were in no entry are registered
    (`step_smooth_time`, `switch_stick_min`, `switch_mouse_min`, `switch_window`).
12. The thirteen documents' headers say "Approved", as the index does. Each was approved by
    its closing check and confirmed twice since; the last stamp after this ruling reads this
    change too.

Not changed: HUD formula 1's `frame_w`, 640, is the same figure for the sheet frame and the
edge frame, so it is right under either reading.

## R92. A bow's draw has a price (hero-actions, party-movement-and-camera, creature-behaviour, creature-roster-and-threat-reading, systems-index, the registry)

Asked again at the phase gate on 2026-12-12, the creative director read the concerns that five
documents' own pillar checks had left standing (Hero actions, Creature behaviour, the roster,
the HUD and Combat presentation) and found one that could not be left to play. The Outrider's
`loose` was quick, reached 40 m, cost nothing on a miss and left the feet at full speed, and
Pillar 4's design test picks the act "that can be punished" over "a quick safe attack". The
principle had to be settled on paper; the combat room tunes the amount.

Decided by the coordinating agent, on the owner's standing instruction to decide without
asking. The owner can strike it (`production/decisions-for-the-owner.md`, "The fight").

1. **A bow's draw slows the party by a quarter.** `loose` and `hamstring` have a `feet` of 0.75
   (Hero actions, rules 19 and 31). From the press of either to its release the party walks at
   3.75 m/s forwards and sideways and 2.81 backwards. No other act of the first party slows it.
   The mechanism is the one rule 19 already had: one modifier with the stack key `act_feet`,
   off at the release or when the act is broken. Nothing new is built.
2. **Why the feet and not a longer wait after a miss.** Whether a shot hit is not known when
   its recovery begins (rule 17), so a miss cannot lengthen it. The feet are the party's shared
   defence, so a draw begun while a blow is coming is the mistimed act Pillar 4 names: the
   whole party is a quarter slower to step out. The player looses between blows, not through
   them.
3. **What it does not settle.** A party that only backs away and looses still averages
   3.41 m/s, 0.41 faster than a `plodder` (it was 0.75), and `kindle` does not slow the feet,
   because its price is mana. The roster's prediction (b) stands with a smaller margin and is
   still the combat room's to test. The knobs left: `feet` itself, `kindle`'s `feet`, and what
   24 Attrition and supplies charges for arrows.
4. **A rule for later acts.** A shot that costs nothing else keeps its `feet` below 1.0 (Hero
   actions, Tuning Knobs).
5. Creature behaviour's two yardsticks say they are for a party with no bow being drawn and
   give the speeds during a draw. The first table was not stepped again at those speeds.
6. The same is said in Party movement and camera's row for Hero actions; the roster's
   prediction (b) and its open question; the registry's `act_loose`, `act_hamstring` and
   `feet_percent`; the index's two lines on system 8; and, in Hero actions, rule 19, rule 31,
   the yardstick, the edge case, the knob row, two feel lines, AC-30, the open question and
   the pillar check line.

The figures: backwards is `back_factor` 0.75 of the walking speed (Party movement and camera,
rule 4), so 5.0 x 0.75 x 0.75 = 2.81 m/s during a draw. Loosing without pause is a 0.5 s draw
and a 0.864 s recovery: (0.5 x 2.8125 + 0.864 x 3.75) / 1.364 = 3.41 m/s.

The creative director's reading of the other concerns, recorded here so that it is not lost:
none contradicts a pillar. Creature behaviour's (1), wearing a creature down by patience, and
the roster's (3), three hundred arrows, go to 24 Attrition and supplies. The roster's (1), the
"too strong" word, is the owner's call. The HUD's (4), a reward that shows as one passing line,
goes to the presentation work for progression. Combat presentation's (5), about 150
recordings, is a question of scope for the producer. The rest are for play.

## R93. What the first reader of the interface documents found (combat-presentation-and-feedback, game-flow, hud, the registry)

On 2026-12-12 the three interface documents were written from the design documents
(`design/accessibility-requirements.md`, `design/ux/interaction-patterns.md`,
`design/ux/hud.md`). Their author read the thirteen documents as a builder would and found
seven places where two of them disagree or one is silent. Five are settled here; two are the
art bible's and are settled there.

1. **Caption keys sit in the `sound.` group.** Interface foundation's rule 32 lists the groups
   of text keys, and `sound.` is "Sound playback and mix (caption keys)". Combat presentation's
   rule 46 and UI Requirements said `caption.<name>`, a group that does not exist. They now say
   `sound.<name>`. The longest name, `cond.lay.body.hero`, makes five words with the group,
   which is rule 32's limit.
2. **A figure for harm has no small size.** Combat presentation's rule 28 gave the chip's
   lettering three sizes, "small", "standard" and "large". Interface foundation's rules 35 and
   36 have no size below the reading face, and "standard" is there a choice the player makes.
   Now: the reading face at the player's text size for a glancing or a solid blow, a glancing
   figure in round brackets, and the title face for a telling one. A condition's tick shows as
   a glancing figure does. The three are told apart by brackets and by face, at every text
   size (at Largest the reading face's capitals are as tall as the title face's, 14 units).
3. **Game flow's table of what is seen** said how a held world is marked "is not yet
   specified". Interface foundation's rule 10 specified it, and Game flow's own Open Questions
   records that: behind a panel the world is shown as it was, and a sheet hides it.
4. **How much the HUD covers.** HUD formula 9's example counted three corner keys, and rule 36
   called the result, 10.6%, what the lasting pieces cover "today". In the combat room one
   corner key shows (rule 34), so today's figure is 23,432 of 230,400, 10.2%. Rule 34 now
   gives the size of a key on its tag, 28 by 18 units, which is what the example's 1,512
   already assumed. AC-59 tests both figures.
5. **Nine knobs that one document owns and another reads had no registry entry:**
   `flash_max`, `press_time`, `small_caps_min`, `message_base`, `message_per_char`,
   `message_min`, `message_max` (Interface foundation), `nav_repeat_interval` (Input and
   bindings) and the option `view_kick` (Combat presentation). They are registered with their
   starting values and safe ranges. Four options that only 28 Settings will read wait for that
   document (`harm_numbers`, `slowed_moments`, `bright_effects`, `aim_mark`).

For the art bible, done with its next change: Section 7's "interface scale setting with at
least three steps" becomes the three text sizes, as the accessibility document decides
(decision A3) and HUD rule 39 already says; and Section 7's line that the defeat screen
states what ended the party is marked as 15 Rest and defeat's, since the combat room's
stand-in (Game flow, rule 11b) has two choices and no such line.

## R94. What the fourth check across documents found (combat-presentation-and-feedback, creature-roster-and-threat-reading, creature-behaviour, hero-actions, hud, interface-foundation, the registry)

Rulings R92 and R93 were checked across the documents the same night (the fourth run, on
commit `07f1fd9`). Every figure R92 gives was worked again and holds. One blocking point and
seven smaller ones were found, all left by R92 or R93 themselves:

1. **Blocking.** R93 changed the harm figure's lettering in Combat presentation's rule 28 and
   left formula 4, AC-39 and the registry's `harm_chip` on "small, standard, large". Formula 4
   now gives a `chip_look`: bracketed (the reading face, in round brackets) for a glancing blow
   and for a condition's tick, plain for a solid blow, title for a telling one, and the look of
   the cleanest hit when several land on one creature in one frame. AC-39 tests each.
2. The roster's rule 11 and its yardstick 4, "Leaving the stamp", give the party's speeds with
   no word on a bow being drawn. Both now say they are for a party that is not drawing, as
   Creature behaviour's yardsticks do. Yardstick 4's table was not worked again for a draw.
3. The HUD gave a corner key two sizes, 16 square in rule 4's table and 28 by 18 in rule 34.
   The tile is 16 square and its tag is 28 by 18; both places say so, and rule 34 gives the
   layout (1 unit of vellum round the tile, the 8-unit button picture to its right).
4. The registry's `flash_max` and `view_kick` list the systems index, which names both.
5. The two interface documents carry R93's answers (`design/ux/interaction-patterns.md`, the
   open question on the chip; `design/ux/hud.md`, 10.2% in the combat room).
6. Creature behaviour's rule 21 gives the party's speeds "with no bow being drawn", as its
   yardsticks and the roster now do.
7. **"A quarter" is a modifier of -25, and percentages add.** Hero actions' rule 19 said the
   party "walks at three quarters of its speed" during a draw. That is so only with nothing
   else on the stat. Heroes and party's rule 14 adds percentages: with a hero hobbled at
   rank 1, -20, the party walks at 5.0 x 0.55 = 2.75 m/s during a draw, not 3.0. Rule 19 now
   says so. Where other documents say a draw "takes a quarter off" or slows the party "by a
   quarter", they mean this modifier.
8. Interface foundation's rule 35 fixes which piece speaks in which face. Its table now names
   the harm chip: the reading face for a glancing or a solid blow or a tick, the title face for
   a telling blow. The registry's `harm_chip` lists Interface foundation as a reader.

## R95. The pointer on a HUD piece, and three small leftovers (interface-foundation, hud, combat-presentation-and-feedback)

The first independent review of the three interface documents (2026-12-12) found that two
approved documents disagree, and the confirming looks at R94 left two small warnings. One more
case came from the same review.

1. **The pointer on a HUD piece.** Interface foundation's rule 11 said a HUD piece that can be
   clicked "shows its Focused look while the pointer is on it", and the Focused look of a tile
   is the brass hand above it. The HUD's rules 23 and 26 say the brass hand on the HUD means
   one thing only, the hero who is up, and is never drawn for the pointer: a corner key under
   the pointer has brighter metal and no hand, and a plate shows no hand. **The HUD's rule
   stands.** A hand that followed the pointer along the row of plates would say "this hero is
   up" four times a second about heroes who are not. Interface foundation's rule 11 now says
   what the HUD's rule 26 says, and names it.
2. **A tall message and the edge marks.** At the largest text size a single message may be
   taller than the message stack and end as low as 156 (the HUD's rule 6 and formula 8). The
   left edge's run of marks begins at 140. Where the two meet, the mark is drawn over the
   slip for its 0.6 s: a blow's side passes and the words stay. The HUD's rule 6 says so,
   Combat presentation's rule 29 names the exception, and its AC-43 tests it (the last added
   after the confirming look, which found the criterion still said no mark touches a message
   at any text size).
3. **The corner key's tag.** R94 gave the tag's parts as 1 + 16 + 1 + 8, which is 26 of its 28
   units. The other two are a unit between the tile's vellum and the button picture, and a
   unit of vellum at the tag's right end. The HUD's rule 34 gives all six parts.
4. **The foot of the edge marks' run.** Combat presentation's check on `edge_run_foot` cleared
   the corner key by its tile (8 + 16 + 4 = 28). The key stands on a tag 18 high, so the check
   is 8 + 18 + 4 = 30. It binds nothing today: the value is 44 and its range begins at 40.

No value in the registry changes. The note on `edge_run_foot` carries the new check.

## R96. The party's body is a plain cylinder (party-movement-and-camera, hits-damage-and-defence)

Found on 2026-12-12 by the engine test of world queries (`prototypes/world-query-spike/`), not
by any of the four cross-document checks: two approved documents gave the party's body two
shapes. Party movement and camera's rule 1 said the body has rounded ends. Hits, damage and
defence's rule 2 says every body, the party's among them, is an upright cylinder, and gives
Party movement and camera as the holder of the party's. Creature behaviour's rule 1 and the
creature roster say the same of a creature.

**The cylinder stands.** Party movement and camera's rule 1 now says a cylinder of radius
`body_radius` and height `body_height`, flat at both ends. Reasons:

1. Nothing in Party movement and camera uses the rounded ends. Steps are walked by rule 9's
   own test of the ground within `step_height`, not by a round foot riding over a lip. The
   distance kept from a roof (0.17 m, `body_height` less `eye_height` less the bob) and rule
   25's widths and heights for built places are worked from the flat-ended shape already.
   Edges and narrow gaps are decided by rule 9's test too, and not by the shape's foot: a
   flat foot left to itself would rest on an edge until the whole of it was past, and would
   bridge any gap under 0.8 m. So rule 9 now says where its test is made: on the body's
   middle line, with a gap under the middle narrower than `body_radius` counted as ground,
   which is what the Edge Cases already said happens (added after the confirming look).
2. Hits, damage and defence's formula 1 (whether a strike touches a body) is arithmetic on
   upright cylinders. One shape for moving and another for being struck would let a blow touch
   air the party cannot stand in, or miss a foot that blocks a doorway.
3. The engine test measured both shapes sweeping over a floor made of separate pieces: the
   cylinder had no false stops in 3,000 steps; the shape with rounded ends was stopped at the
   joins between pieces when it rested exactly on the floor. Measured in the agents' cloud
   container on test geometry, not on a built place; the collision record (ADR-0010) decides
   how the engine sweeps the body.

No value in the registry changes. The notes on `body_radius` and `body_height` name the shape.

## R97. What the foundation records settled (game-flow, input-and-bindings, conditions, hits-damage-and-defence, creature-behaviour, heroes-and-party, hero-actions, interface-foundation)

Found on 2026-12-12 and 2026-12-13 by the technical records (ADR-0004 to ADR-0007, ADR-0009 and
ADR-0011) and their reviews, not by a cross-document check. Each found a place where a design
document was silent, said two things, or needed one sentence more. Each point below was checked
against the committed record, which is the truth where the two differ.

**From ADR-0004 (frame order, modes and clocks)**

1. **Frame time has a ceiling.** Game flow's formulas 2 and 4 now say `frame_time` is real time
   since the last frame, never more than `max_play_step` (1.0 s): the engine cuts a longer frame
   there (Decision 6), so after a long hitch every clock loses the same time. Formula 4's
   sleeping machine now reads as one frame cut to 1.0 s. Input and bindings names no such
   variable.
2. **The stall notice and the tasks.** Game flow's rule 18: the tasks go on working under the
   stall notice; if the last one finishes while it shows, Loading ends when the notice is left.
3. **Leaving a place is not retried.** Game flow's rule 18: "try again" runs the load again,
   never the leaving. A failure while leaving, or giving up while leaving, goes to Title with the
   message, or, with no Title, to a notice that offers quit only.
4. **A press during the resume delay.** Game flow's rule 15: a play press that arrives during the
   resume delay is dropped, as one is while the world is stopped. The delay is 0, so nothing
   changes in play.
5. **An internal fault.** Game flow's rule 17 gains a case: when the cap on answers held back in
   one frame is reached (ADR-0006 Decision 8), play is unsound and it is handled as a failed
   leave.
6. **Timing before thinking.** Creature behaviour's rule 3: inside the creatures' step, the times
   of every creature's act move on first, then the creatures due a think think (Decisions 2
   and 11).

**From ADR-0006 (events)**

7. **"The change in hand" is settled.** Decision 7: a listener's answer is held and runs at the
   next drain point after the phase of the announcement, never inside the announcing step.
   Heroes and party's open question is closed with those words, and Conditions' rule 21 gives the
   same reading. Conditions had no open question of its own on this.
8. **A sleeper struck more than once.** Conditions, Edge Cases: blows that land in the same step
   are simultaneous; each finds the sleeper asleep, and it wakes at that step's drain.
9. **No stagger for the dead.** Hits, damage and defence's rule 21: a creature that dies of a hit
   is not also announced as staggered by that hit.
10. **Nothing is laid on the dead.** Conditions' rule 5, check 2, already answered `cannot bear`
    for a dead creature. Rule 18 now says so beside the Down hero, with no fault and nothing told.
11. **A creature's announcements in order.** Creature behaviour's rule 39 was silent. It now says
    one change announces in the order of its table, and a release is shaped like a hero's: the
    strike and Hits' reply first, then the creature's own announcements (Decision 11).
12. **"The party has rested".** Conditions' rule 19 agrees with ADR-0006's list of later
    records. No change.

**From ADR-0007 (data, configuration and text, Decision 8)**

13. **Data that cannot be read at start.** Game flow's rule 18: before any mode exists, the game
    says what is wrong and offers to try again or quit (the start-up failure screen). Game flow's
    notes on the Notice mode add the **data report**, a development aid: in a build that is not a
    release build only, one Notice over the first base mode entered after Boot, with the counts
    and one choice, Continue. It joins the Notices R60 lists; R60 itself is not edited.
14. **The one screen outside the kit.** Interface foundation's rule 31: the start-up failure
    screen is drawn with the engine's own font and theme and, if the text tables fail too, shows
    last-resort English lines written in code.
15. **An act's `id`.** Hero actions' rule 11: it starts with a letter and is at most 32
    characters. The eight acts of the first party fit.
16. **A short first party stops the start.** Heroes and party had no line for it. Its Edge Cases
    now say a first party left with fewer than four heroes refuses its file, and the game does
    not start.

**From ADR-0005 (state, Decision 7)**

17. **Chance after a load.** A question for the owner, in Hits, damage and defence's Open
    Questions: does play resume each source of chance where it was saved, or restart it from the
    master seed? In force: restart from the master seed. No rule changes. Conditions and Creature
    behaviour draw no chance (ADR-0005 Decision 7 says so), so they carry no line on it.

**From ADR-0009 (input)**

18. **A key held through a focus return on Linux.** Input and bindings' rule 18: on X11 such a
    key may act as a fresh press after the key-repeat delay (about 0.4 s). A platform limit,
    accepted.
19. **DESIGN CHANGE (small). `navigate` waits too.** Input and bindings' rule 17 read every axis
    pair at once. Now an input held into a new context is Waiting for `navigate` as for button
    actions; only `move`, `look` and `scroll` read it at once. A held arrow key no longer moves a
    menu's focus as the menu opens.
20. **DESIGN CHANGE (small). Arrival order decides.** Input and bindings, Edge Cases: `attack`
    and `quick_spell` pressed in one frame are delivered in the order they arrived; the old
    "`attack` first on equal times" no longer applies, as no tie remains.
21. **DESIGN CHANGE (small). `delete` on the keyboard.** Input and bindings' rule 7, the Text
    entry state and its Edge Case: on the keyboard `delete` is the field's own erasing, its
    keyboard slots are fixed to Backspace and Delete and not offered for rebinding; on a
    controller it stays an action applied to the field. While the player types, Input keeps the
    keys bound to `confirm` and `back` that type nothing (by default Enter, keypad Enter and Esc)
    and Tab, Shift+Tab, Up, Down, Page Up and Page Down, for which nothing fires; every other key
    belongs to the field.

**From ADR-0011 (the interface layer, Decision 6) and ADR-0004 Decision 9**

22. **Two askers of Notice.** Interface foundation's rule 24 and Game flow's notes on the Notice
    mode: Game flow owns the mode; each notice is owned by whoever asked for it. A notice of Game
    flow's own displaces an interface notice that is showing or waiting, which keeps the head of
    its queue and is asked for again when the top is free. An interface notice asked for while
    one of Game flow's shows waits in the queue.
23. Interface foundation says nothing about pieces being laid out again when a screen opens, so
    nothing was added.
24. **DESIGN CHANGE (small). No answer in a notice's first frame.** Interface foundation's rule 24
    and Game flow's notes on the Notice mode: a notice takes no answer in the frame it is first
    shown; the first press that can answer it is read in a later frame, after it has been drawn.
    An Enter pressed to keep a typed name cannot answer a notice not yet seen. This holds for both
    kinds of notice.

Acceptance criteria brought in line with items 20 and 21: input-and-bindings AC-35 (arrival
order, both ways round), AC-57 (Backspace erases in the field and delivers no `delete`; a change
to a keyboard slot of `delete` is refused as fixed; a controller's `delete` fires once) and
AC-61 (no keyboard slot of `delete` is offered for Capture).

No value in the registry changes.

## R98. What the last foundation records settled (party-movement-and-camera, creature-behaviour, creature-roster-and-threat-reading, combat-presentation-and-feedback, sound-playback-and-mix, game-flow, interface-foundation, hits-damage-and-defence, conditions, art bible)

Found on 2026-12-13 by the technical records (ADR-0010, ADR-0012, ADR-0013, ADR-0014, ADR-0002's
revision and ADR-0006), their probes and their reviews, not by a cross-document check. Each found a
place where a design document was silent, said two things, or needed one sentence more. Each point
below was checked against the committed record, which is the truth where the two differ.

**From ADR-0014 (figures)**

1. **The flinch is Creature behaviour's.** Combat presentation and feedback's rule 23 and
   Creature behaviour's rule 35: the flinch pose is laid over the act the creature is in and never
   replaces it; its size, solid or telling, is the quality of the blow that staggered, carried in
   Creature behaviour's view. A solid blow that does not stagger (a tell, or `stagger_rest`) shows
   no flinch; it shows by its pieces, its sound and its moment.
2. **Who asks for a creature's footsteps.** Figures knows each frame's footfalls; Combat
   presentation and feedback asks Sound to play them (its rule 46, with the step of the ground's
   kind that the party's footfall uses, placed at the creature, so no name is added to its list).
   Sound playback and mix's Interactions row for system 31 says so.

**From ADR-0010 (collision and navigation)**

3. **DESIGN CHANGE (small). The lip carry.** Party movement and camera, Edge Cases: once the
   body's middle is past an edge it has left the ground, is carried outward at `slide_speed` until
   its foot is clear of the lip (at most `body_radius`, within 0.1 s), then falls; its height counts
   from where the fall began (Decision 4). A flat body dropped at once would sink into the ledge.
4. **The narrower push.** Party movement and camera's rule 16: a mover moving up or down onto the
   body is blocked and its owner puts it back; a push aside is tried only along the mover's own flat
   movement; a blocked mover may stop up to one frame's travel short (Decision 6).
5. **Deep water's edge.** Party movement and camera's rule 13: the edge stops the party and
   creatures, walking, pushed or lunging; shots and sight pass over the water. A fall onto deep
   water is no landing and does no fall harm. Rule 17 already returned the party from a place it
   cannot stand and already announced no landing for a fall into deep water; it is not changed.
6. **Ruled: a creature at rest on deep water dies.** Creature behaviour's rule 23: deep water is
   ground a creature never walks onto. Rule 37: a creature that comes to rest on deep water anyway
   (a fall from above) dies, as one that falls out of the bottom of the area does (Decision 7).
7. **Parts push creatures.** Creature behaviour, Edge Cases ("The feet"): a moving part of a place
   pushes a creature as it pushes the party; a creature that cannot be pushed blocks the part, and
   the part's owner puts it back.
8. **Waiting for a path is not having none.** Creature behaviour's rules 17 and 23: the no-way
   timer does not run while a path request is queued or while the place is still loading. Paths
   are answered in the order asked, a few a frame, each within a fraction of a second (Decisions 12
   and 13 hold the numbers).
9. **Far goals are walked in legs.** Creature behaviour's rules 18 and 23: a goal more than about
   one 64 m square away is walked in legs, each to the nearest reachable point toward it. A leg that
   brings it no nearer counts as no path: Hunting, rule 17's timer runs; Returning, the Edge Case
   "If a Returning creature finds no path home" holds. A walk home can stop in a dead end that a
   whole-place search would have avoided; this is accepted, and the bake warns of a `leash_range`
   over one square. **Withdrawn**: the coordinator considered a rule that put a far Returning
   creature at its home in one step, and withdrew it. No creature is ever moved home without
   walking (rule 18).
10. **How many creatures may be awake.** Creature behaviour's open question on how many creatures
    may think in one place is closed by reference: 24 in a place, a proposed figure until the
    benchmark is run on the reference machine (ADR-0013 Decisions 3 and 8); a place with more is
    refused when it is baked (ADR-0001). Paths per body size: one map per size class (Decision 12).
    Creature roster and threat reading did not ask; its rule 2 gains the same line.

**From ADR-0012 (sound)**

11. **Three readings.** Sound playback and mix: (a) rule 3 and Tuning Knobs name `music_voices`
    (2; 1 to 4), the Music group's own voices outside rule 18's budget, a placeholder fixed by
    Decision 8 until system 37 states its need; (b) rule 21: a caption made from the announcement is
    drawn in the frame after its sound starts; (c) rule 23 and a new Open Questions row: what a
    device plugged in or pulled out during play does is not measured yet, a question for the first
    build on real hardware, not a rule.

**Left over from R97**

12. **Game flow owns the Notice mode.** Game flow's rule 11, its mode table, the summary after rule
    11b, its Interactions and Dependencies rows for system 29, and Interface foundation's rule 24
    first bullet, Interactions and Dependencies rows for system 6 no longer say Interface foundation
    adds the mode: Game flow owns it (ADR-0004 Decision 9; R97 point 22), each notice shown is owned
    by whoever asked for it, and the kit draws it.

**From ADR-0002's revision (Decision 6) and ADR-0014 Decisions 7 and 9**

13. **The shade patch is for figures.** Art bible, Section 2, "Recorded for this section", a line
    dated 2026-12-13: the soft dark patch under the feet and the widened soft edge belong to
    creatures and townspeople only; a lift, a gate or a thrown thing keeps the plain shadow in sun
    and has no patch in shade; a place part that must look grounded in shade is built as a baked
    part. A look decision the owner may overrule.

**From ADR-0006 (events, Decision 11) with ADR-0010 Decision 11**

14. **When a shot's condition is laid.** A reading, one frame not seen by the player, not a design
    change. Hits, damage and defence's rule 26: Hits' answer to the issuer is only recorded; a
    reach, burst or direct strike's issuer reads it in the same step and lays what the strike
    carries in the frame of the hit; a shot's answer comes in the shots' step, so what it carries is
    laid at the issuer's next step, one frame after the hit. The harm is done in the frame of the
    hit; the lay comes whether or not the striker still stands or lives, and never on a dead
    creature (R97 point 10). Conditions' rule 6 points to it, and its Input Responsiveness row ("the
    same frame as the blow's own mark") now adds "for a shot, one frame later".

**Added by the coordinator after the pass**

15. **Sound's count of voices (AC-35).** Sound playback and mix's AC-35 said the device never holds
    more than `max_voices` + `interface_voices` + the Music group's own. The States table already
    says a sound Fading out uses a voice but is no longer counted in rule 18, and ADR-0012
    (Decision 8, the pool shares) gives those fades `fade_spare_voices` (4) of their own. AC-35's
    last clause now adds them, so the criterion is true of the pool the record builds: 32 + 6 + 2,
    plus 4 fading. A correction of a criterion's words, not a design change.
16. **Creature footsteps use the ground's step sounds** (point 2's choice, confirmed): a creature's
    footfall plays the step sound of the ground kind under it, placed at the creature, so the count
    of sound definitions does not change. A creature kind's own step sound, if one is wanted, comes
    with that kind's content.
17. **Paths a frame.** The design documents give no number. ADR-0013 holds it and starts at 1 a
    frame (the coordinator's ruling of 2026-12-13, to keep rendering's share of the frame): with 24
    creatures hunting, each is answered within 24 frames, and keeps walking its present path while
    it waits.
18. **The party's count of world queries (AC-39).** Party movement and camera's AC-39 set a first
    count of 8 sweeps and ground probes a step and said the architecture may replace it. ADR-0010
    (Decision 3, probes P1 and P12) does: on open level ground a step makes 2 world queries plus 3
    for each piece of the walk (5 at 60 frames a second, 29 at 9.0 m/s in a 0.10 s step), and in no
    step more than 419 plus 2 for each part pushing the party. The worst case is a walk of 20
    pieces that slides, steps and retries at a wall's seam in every piece. What the criterion
    protects is unchanged: the count is the same with thirty creatures as with none, and nothing
    new is created. AC-39a's 0.5 ms stays advisory.

Two acceptance criteria's words changed (Sound playback and mix, AC-35, point 15; Party movement
and camera, AC-39, point 18). No value in the registry changes.

## R99. What the architecture review settled (sound-playback-and-mix, combat-presentation-and-feedback, hero-actions, hits-damage-and-defence, creature-behaviour, game-flow, hud, party-movement-and-camera)

Found on 2026-12-13 by the architecture review, which read the thirteen design documents against
the fourteen records, not by a cross-document check. Each point below was checked against the
committed record (commit e6cd6ca), which is the truth where the two differ. Points may be appended
as the records still being written (ADR-0015, ADR-0017, ADR-0018) are reviewed.

1. **A change of place ends loops at once.** Reading. Sound playback and mix's rule 26: on a change
   of place every world and stage sound, loops included, ends at once, because every change of
   place is behind Loading (ADR-0012 Decision 14). `unload_fade` still serves a source removed in
   play, so its knob row is unchanged.
2. **Wall rechecks can come late.** Reading. Sound playback and mix's rule 12: the line is tried
   again no more often than every `recheck_time`, with at most `wall_rays_max` (8) rechecks a frame,
   so a recheck can come some frames late (ADR-0012 Decision 10). AC-35 already held.
3. **A slowed moment begins next frame.** Reading. Combat presentation and feedback's rule 48: a
   slowed moment asked for in a frame begins with the next frame's world step, and formula 8's
   length counts from there (ADR-0004 Decision 5).
4. **Lights in a place.** Reading. Combat presentation and feedback's rule 10a and its Dependencies
   row for the rendering record: every place has one sun and at most eight lights without shadows
   (ADR-0002 Decision 4); `fx_lights_max` + 1 <= 8 (R89) already followed it.
5. **Hero actions' check 1 is the filter.** Reading. Hero actions' rule 7, check 1: Input does not
   know whether the world runs (ADR-0009 Decision 3); this check drops play presses while the world
   is not Running, the resume delay included (R97 point 4).
6. **Shots and deep water; accounts on a new party.** Readings. Hits, damage and defence's rule 8:
   a shot is spent at the surface of deep water and passes over its edge (ADR-0010 Decision 7; R98
   point 5). Rule 25: the kept accounts are emptied each time a party is made ready, on a new game, a
   load or "Try again" (ADR-0005 Decision 5).
7. **DESIGN CHANGE (small, unseen at 20 frames a second and above). Paths in frames; long frames.**
   Creature behaviour's rule 23: every asking creature is answered within 24 frames (0.4 s at 60,
   0.8 s at 30) and walks its present path meanwhile (ADR-0010 Decision 13; ADR-0013 Decision 8).
   Rule 37, with pointers in rule 30 and the gameplay-programmer note: a frame covers at most 12
   ground pieces of one creature's move (ADR-0010 Decision 9, probe P13); a push or lunge that needs
   more is carried into the next frames and covers its whole distance, its end coming one or two
   frames late only in frames longer than about 0.1 s; a path walk then may cover less ground.
8. **"A mode's owner asks for the plates" is a flag.** Reading. Game flow's rule 2a: each phase
   states `plates`, false unless stated, true today only for the stand-in Defeat's Watching phase.
   The HUD's rule 7 and its States table: the HUD reads that one flag for the mode on top and names
   no mode (ADR-0004 Decision 9; ADR-0011 Decision 7). Rule 2's list of seven things a mode states
   is unchanged: `plates` is a phase's.
9. **How a place says where the party cannot be.** Reading. Party movement and camera's rule 17:
   the lowest point is worked out when the place is built (its lowest solid point less a margin, 5 m
   to start; ADR-0001 `fall_out_height`), not marked by hand; a place the party cannot stand is
   ground painted with a kind that says so, deep water being one (ADR-0010 Decision 7; ADR-0001
   Decision 14). Rule 25's row and the Interactions and Dependencies rows for system 3 say the same.
10. **The barring and rank 4 or 5 placement checks.** Reading. Creature behaviour's Open Question
    "Placement check for barring creatures" is closed by reference: the bake fails a place that
    breaks the checks of the roster's rules 20 and 21 (ADR-0001 Decision 7, "Placement checks").
    The roster's rules did not say the check was still to be decided, so they are unchanged.
11. **DESIGN CHANGE (small). No aim mark while the view is away.** ADR-0017 (the party view) found
    that while the view is lent to a staged moment or gliding back to the eyes (Party movement and
    camera, rule 20, `view_return_time`), the middle of the picture is off the view line, so a mark
    there would point where a shot does not fly. The HUD's rule 32: while the view is lent or
    returning the middle is empty, whatever the `aim_mark` option, and the mark stands again in the
    frame the view is back at the eyes. The HUD's Interactions and Dependencies rows for system 2
    and Party movement and camera's Dependencies row for the HUD now say the HUD reads one fact,
    whether the view is at the eyes. New criterion: the HUD's AC-79. A dated row in the HUD's Open
    Questions records it.
12. **The kick's yardstick, corrected.** A correction, no change of behaviour: the kick is an angle,
    and the angle is the rule. Combat presentation and feedback's formula 6 now reads
    `kick_units = tan(kick) / tan(view_fov / 2) × canvas_h / 2`, because a camera turns; the old
    straight-line `kick / view_fov × canvas_h` overstated the shift (ADR-0017's probe: 24.5 pixels
    for 3° at 60° and 540 lines, where the old line gave 27). Corrected from it: the `kick_units`
    range (0 to 48 becomes about 45), the Output Range (at the starting values 0 to about 16 units),
    the example (a solid blow about 3.3 units, 6.5 pixels at 720 lines), its boundaries (telling 6.5
    units, stagger 10.9, fall 16.3 or about 33 pixels; 20.2 at 50° and 12.3 at 75°) and the
    yardstick row for a solid blow (3.3 units, 6.5 pixels). AC-48 follows: "0.6°, or about 3.3
    units" (the coordinator's edit; the angles it tests are unchanged).
13. **Three wordings from the reviews of the new records.** Readings.
    (a) Input and bindings, Edge Cases, "If the stored bindings cannot be read": Settings keeps an
    older copy of each file (ADR-0015), so a damaged bindings file with a readable older copy gives
    the older copy's bindings and no notice; only when neither can be read are the defaults used
    and the player told once. AC-36 is reworded to match, ruled by the coordinator. Rule 7's last
    bullet does not restate the case, and the Edge Case that drops an entry naming an action or
    input the game no longer has is unchanged. A dated row in its Open Questions records it.
    (b) Party movement and camera's rule 21: while the view is lent or returning (rule 20), the
    view line runs from the eyes along the party's facing and tilt, not through the middle of the
    picture, which is then elsewhere (ADR-0017). No Edge Case restates it for aim.
    (c) Party movement and camera: what Period rendering may cut away is a flat plane 0.1 m in front
    of the view, not a ball of 0.1 m round the eye. The Edge Case on a corner or low roof, the
    Tuning Knobs note on `body_height`, `eye_height` and `bob_height`, and the Dependencies row for
    4 Period rendering now say "in front of the view". No number changes. A dated row in its Open
    Questions records (b) and (c).

14. **Two silences ADR-0018 decided.** Readings: neither changes what a player can do or see.
    (a) **The draw for a `one` blow.** Hits, damage and defence's rule 14 and formula 2: one number
    is drawn to choose the hero whenever at least one hero can be chosen, also when exactly one can
    (one Standing, or one covering); none is drawn when none can. Why: where the source of chance
    stands must never depend on how many heroes are Standing or covering, or the same seed would
    give a different fight after one hero goes Down (ADR-0018 Decision 5, `pick_hero`). Formula 2's
    example gains the case of one. New criterion: Hits' AC-60. Hero actions' rule 23 (cover) says
    only where the blow falls, not how the choice is drawn, so it is unchanged.
    (b) **A saved condition that cannot be put back.** Conditions' rule 25 and Edge Cases: a saved
    condition whose kind exists but whose modifiers Heroes and party refuses when it is put back
    (for example `max_modifiers_per_bearer` lowered since the save) is dropped and reported as one
    whose kind the data no longer has; the hero's other conditions are put back, nothing is
    announced, and the build goes on (ADR-0018 Decision 9). New criterion: Conditions' AC-63.
    Heroes and party's rule 20, which lists what stops a build, gains a line saying this case does
    not stop it and pointing to Conditions' rule 25.

Acceptance criteria whose words changed: four. Three by the coordinator after points 11, 12 and
13 (b): Party movement and camera's AC-23 (the view line is the middle of the picture's "with the
view at the eyes"; lent or returning, it is the eyes' line),
Combat presentation's AC-48 (the solid blow's figure in units, 3.6 to about 3.3; its angles are
unchanged) and the HUD's AC-55 (with "Always" the mark shows whenever the HUD is whole "and the
view is at the eyes (AC-79)"). One by point 13 (a): Input and bindings' AC-36 (no older copy that
can be read gives the defaults and one notice; a readable older copy gives its bindings and no
notice). Three criteria were added: the HUD's AC-79 (point 11), Hits, damage and defence's AC-60
(point 14 (a)) and Conditions' AC-63 (point 14 (b)). No value in the registry changes.

## R100. What the owner's look test settled (combat-presentation-and-feedback, systems-index, the registry, the accessibility requirements, the art bible, ADR-0002, ADR-0001)

Found on 2026-12-13 by the look test `prototypes/owners-look-spike/` (throwaway code: one real
creature, the Needlejaw, in a corridor and a sunlit court, with the party's carried light, one
`kindle` burst and hits on the creature), by the art director's two judgements of it, the game
designer's advice and the technical director's rulings, not by a cross-document check. What it
measured, as the rise of the floor's brightness in a hit's first frame, in 255: with the design's
figures as written, 0 in every case; with the light whole in its first frame, 9.6 (corridor, full
form), 3.3 (corridor, dim form at fight distance), 22.4 (sun, full form) and 8.5 (sun, dim form).
Points 1 to 7 are carried into the design documents and the registry by this ruling. Point 8 is
a proposal that waits for the owner's yes before it enters the art bible. Point 9 is for the
record: the records' authors carried it out.

1. **A burst's light comes on with the burst.** Change. This amends ruling R78, whose text stands
   as it was written: R78 had every light rise over `light_rise` and never come on in one frame.
   Combat presentation and feedback's rule 10a and formula 9a: a look that carries a light gains a
   fifth field, `light_start_share`, the share of its peak the light has in the frame its carrier
   begins: 1.0 for the burst of fire, 0 for a look that flies, safe 0 to 1. `light_rise`, 0.1 s,
   stays for every other coming on: the light of a carrier drawn dim from its first frame (the
   fourth beginning in a second, cover above `bright_cover_max`, a card over a tell, or the option
   Dimmed), which starts at 0 and rises to `light_dim_share` of its strength as before this
   ruling; a light that waited for a place; a light returning to full after a tell; a flying
   shot's light; and the party's light. So a light starts in one frame only when its carrier is
   drawn at full as it begins, and every light that comes on in one frame is a counted beginning.
   The stricter form was taken after the independent check, because a dim burst is not counted and
   may come many times a second. It costs the dim form the 3.3 and 8.5 in 255 the test measured in
   the first frame, which the art director had already judged too little to carry a hit. Why the
   change at all: nothing fades in (rule 7), so the fire card was whole in its first frame while
   its light was 0, and the hit's first frame showed no light. A burst and its light are still
   one beginning, so `flash_max` counts it as before; a rise makes a flash softer, not fewer. Rule
   49 now says: a light comes on in one frame only with a burst drawn at full, and is one
   beginning with it; beside a dim burst and under Dimmed it rises over `light_rise`. From a start
   above 0 the light rises at the pace of `light_rise`, its whole peak in 0.1 s. `light_peak` and
   the form are taken as the carrier is drawn in the frame it begins (formula 9, then rule 49's
   case of a tell on top of it). Carried to: rule 10a's fields, bullets and table; rule 49;
   formula 9a (its first, third and fourth lines, a new variable row, the `light_peak` and
   `light_now` rows and the example); the Tuning Knobs (the `light_rise` row and a new row); the
   rows for 4 Period rendering and 11 Spells and schools in the Interactions and the Dependencies
   tables; two Edge Cases; the Animation Feel Targets row for the burst; and the Open Questions
   row for R78, which gains a dated amendment. Registry: `light_rise` (notes only; 0.1 s is
   unchanged) and new `light_start_share`, 1.0.
2. **Where a look's light stands.** Change. Rule 10a: one carrier has one light, however many
   creatures it strikes. The light stands clear of what it lights: never inside a body, a wall or
   the floor, on the eye's side of the carrier's middle, and never more than half the way from
   there to the eye. How far toward the eye is the rendering record's figure, not the
   design's: `light_stand_off`, 0.45 m to start, in ADR-0002. AC-86 tests the line. The look test's first
   figure, 0.15 m, was its own; no design document and no record held it. Nothing in the registry.
3. **A soft card's life; the Needlejaw's card.** Change. Rule 23: a soft card is removed
   `soft_card_life`, 0.3 s, after it was thrown (safe 0.2 to 0.6 s, never above `piece_life`), the
   last `fx_fade_out` of that as its fade. It had no life of its own; the look test's card lived
   0.12 s, which is `fx_fade_out`, so it spent its whole life fading. Rule 24: `scale` gains a
   soft card: the `rag` card as it is, a puff of dry dust and no thinner (so no new picture),
   thrown by a telling blow only; `grit` keeps none. Two relations hold the life: `soft_card_life`
   is at most `piece_life` and at least twice `fx_fade_out`, so a soft card is whole for at least
   half its life. Carried to: rules 23 and 24, the states of a thrown thing, the Tuning Knobs and
   what must hold between them, the asset list and the Animation Feel Targets. Registry: new `soft_card_life`,
   0.3 s. The creature roster names `scale` for the Needlejaw and says nothing of its card, so it
   is unchanged.
4. **What is never bright.** Reading, with one bound that is new. Rule 49 already said that a
   puff of dust is not bright. It now says so for all of them: the pieces of rule 23 other than a
   turned blow's sparks, the soft cards and the pale puff are never bright, whatever throws them,
   a burst's blow included; they have no dim form and are drawn alike beside a full effect, beside
   a dim one and under the option Dimmed. Formula 9 does not judge them, and they count toward
   neither `bright_frames` nor `cover`. The bound: a soft card is see-through, and at its thickest
   it covers no more than `soft_card_cover`, 0.5 (safe 0.3 to 0.5), of what lies behind it, so at
   least half shows and a tell behind it still reads (a first value; the art director gives the
   card's own figure; AC-08 tests it). The sparks of a turned blow stay a bright effect with a dim
   form, as rule 49 has named them from the start. Registry: `bright_full` (notes only) and new
   `soft_card_cover`, 0.5.
5. **No full first frame in the dim form.** Reading: nothing changes. The art director asked
   whether a dim burst may keep its first frame at full, since one frame hides no tell. Refused,
   and recorded so that it is not asked again. A frame at full and then dim is a flash by its
   shape. Dim effects are not counted by `bright_frames`, and four heroes can land more than three
   hits a second, so such frames would be flashes above `flash_max`; and it would break the option
   Dimmed outright. "One frame" is also 17 ms at 60 frames a second and 100 ms at 10. A hit at
   fight distance is to read by its flinch, its pieces, its soft card and its sound (rule 10a: a
   light is never the only sign of anything). If it still does not read in the clip, the lever is
   formula 9's cover sum, which works a burst lying on the ground as a disc facing the eye and so
   overstates it; changing that is the owner's call after the clip.
6. **Pieces at every distance.** Reading. Rule 23 never tied pieces to distance or to a bright
   effect's form; it now says so. Pieces and soft cards are thrown at every distance and beside
   every form; only the budgets of rule 47, shared out by rule 26 and formula 10, may lessen them.
   AC-31 gains the case. When the budget does cut, a telling blow's soft card is counted as one
   piece of its blow and is the last thing cut, because it is the telling blow's sign (rules 26 and 47, an
   Edge Case, and formula 10, which now counts the card in what a blow asks: its example asks
   forty-four for four telling blows where it said forty). No figure changes.
7. **The carried light in sun.** Reading: when the party's light is lit is the player's (a spell
   is cast and ends; R77's "always drawn" means while it is lit). Proposed, waiting for the
   owner's eye: the rest of this point. It is shown in the look test's clip. While the light is
   lit, its strength is multiplied by one less the party's sun share, the party's sun share being
   the baked sun share of the ground the party stands on, taken the way a mover takes its own
   (ADR-0014) and eased over `carried_light_ease`, 0.35 s. Standing in full sun it adds nothing; in full shade it is whole; between,
   it moves with the party's sun share and never in a step while the party walks. A mover's own
   ease (`figure_light_ease`, 0.15 s) proved too quick for a light that fills the picture: with
   it the look test measured a change of 6.8 in 255 in one frame at a doorway, and at 0.35 s
   the floor and the wall beside the party changed by no more than 3.5. When the party is set down (a place entered or
   loaded, a `stuck` return) the share is taken whole, as a mover's is, and the light with it. The
   game never switches it. It is one figure for the whole light: from shade it still falls on
   sunlit ground within reach, and from sun it lights nothing, a dark doorway included, until the
   party stands in shade. How fast it may swell and sink under striped shade is not bounded and is
   to be judged in the clip. Who works the party's sun share is for 4 Period rendering's document
   to say; ADR-0002 Decision 4 says for now that the game code hands the light its strength. The
   lights that looks carry are not changed by this. The rule is on the
   light's strength and not on each surface, by the technical director's ruling: under the
   Compatibility renderer the shader cannot tell one light from another. 4 Period rendering owns
   the rule when it is written; until then it stands in Combat presentation and feedback's rule
   10a and in the systems index's rows for systems 4 and 11. New criterion: Combat presentation's
   AC-92, which cannot be tested until a stand-in for the party's light exists.
8. **The value floor for a figure's skin.** Proposed, waiting for the owner's yes. The art
   director drafted it for the art bible's Section 5 and holds it back until the owner agrees,
   because the art bible is the owner's own direction; the same holds for the words it drafted
   for Section 2 on point 7. Nothing of this ruling is in the art bible yet. A figure's largest
   field has a mean of at least 0.32 as a display value;
   no field larger than a tenth of the sheet is under 0.25; and the test is a picture under the
   party's light alone at 3 m: the lit side reads at least 1.25 times the floor beside it.
   What the look test measured at 3 m under the party's light: the first skin, its largest field
   at 0.255, read 1.02 to 1.09 times the floor (two stagings); a skin with its green at 0.34 read
   1.57; the skin kept, lighter again, read 1.86.
9. **The fade round a door.** For the record; the technical director ruled it, and the records'
   authors amend them. `haze_blend_side` starts at 1.0 m and `haze_fade_edge` at 0.26 m (ADR-0002
   and ADR-0001).

Acceptance criteria whose words changed: seven, all Combat presentation's. AC-08 (a soft card
covers no more than `soft_card_cover` of what lies behind it), AC-31 (the soft card's life and how
long it is whole; the same pieces in four stated cases of distance and form; the Needlejaw's
card), AC-36 (four telling blows ask forty-four, and each keeps its card), AC-69 (pieces and a soft card beside a dim burst are not judged), AC-86 (one light for the
burst, where it stands on the line toward the eye, at its strength from the burst's first frame),
AC-89 (the light's strength frame by frame with `light_start_share` 1.0, 0.5 and 0, and from 0
when the burst is drawn dim or under Dimmed) and AC-91 (a burst that begins over a creature in its
tell; the pace of the return to full). One criterion was added: AC-92 (point 7), and the count in
the `qa-lead` paragraph went from seventy-eight to eighty. Seventy-eight was one short before this
ruling: the document then had 52 Integration and 27 Logic criteria, and has 53 and 27 now.
Registry: `light_rise`, `bright_full` and `piece_life` change in their notes only (`piece_life`'s
note said "Nothing fades", stale since R79); `light_start_share` (1.0), `soft_card_life` (0.3 s),
`soft_card_cover` (0.5) and `carried_light_ease` (0.35 s, proposed with point 7) are new; `last_updated` is 2026-12-13. ADR-0002 restates `light_rise`
and is its author's to amend, together with `light_stand_off`.

After an independent check on 2026-12-13 (five blocking faults, fifteen recommended, all taken;
one of them, the stricter start for a dim burst's light, changed point 1), this ruling reads as
above. The check also brought: where the light stands as a line that a test can fail (AC-86); the
party's sun share taken whole when the party is set down (point 7, AC-92); two relations for
`soft_card_life`; `soft_card_cover`; three Edge Cases; one sentence in the accessibility
requirements' flash row and one clause in its Flashes test; and formula 10 counting the soft card
as one piece of its blow. The word "thin" was dropped from the Needlejaw's card: it is the `rag`
card as it is.
