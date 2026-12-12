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
