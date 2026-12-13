# Game Flow

> **Status**: Approved
> **Author**: project owner + agents
> **Last Updated**: 2026-12-12
> **Last Verified**: 2026-12-12
> **Implements Pillar**: Pillar 4: Free Feet, Four Committed Hands; Pillar 5: A 1999 Showpiece (its line on usability)
> **Creative Director Review (CD-GDD-ALIGN)**: REVISED 2026-12-08. The owner chose "Fix the sentence, keep the rest open": concern (3) was corrected in Player Fantasy; concerns (1) and (2) stay in Open Questions. The check was run by the authoring agent against the pillars, as the design skill requires; no separate reviewer has read this document. Concerns: (1) Detailed Design, rule 14: what an act made from a menu costs is handed to Hero actions, whose rule 24 now prices it (2.0 s of recovery per use, a fourth use refused). (2) Detailed Design, rule 11: during an entrance the party cannot move, against Pillar 4's "can always reposition"; acceptable only if entrances are short, harmless and can be skipped, which is system 39's to ensure. (3) Player Fantasy: "only when you ask it to" overstates; defeat, an entrance, a crossing and a lost controller also stop the world.

## Summary

Game flow decides which mode the game is in (playing, a menu, a conversation,
loading, a staged entrance, defeat) and what is stopped in each. For the
player it means the world freezes the moment a menu, the map or a conversation
opens and goes on exactly where it was when the screen closes, while fights
themselves are never paused or queued by the game. It exists so that one
system, not every system separately, guarantees that a stopped world is
completely stopped.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Input and bindings`

## Overview

Game flow keeps track of which mode the game is in (playing, a menu, a
conversation, loading, a staged entrance, defeat) and decides what is stopped
in each. Every other system asks Game flow before it takes over the screen,
and every system that lives in the game world measures time by a clock Game
flow owns. When that clock stops, the whole world holds still at once, without
each system needing a pause rule of its own.

The system owns five things:

- **The modes**: a short list of its own, the rule by which other systems add
  theirs, and the rule for which mode may follow which.
- **The pause rule**: three levels (running, staged, stopped) and which one is
  in force.
- **The world clock**: the only measure of passing time that things in the
  game world may use, with a limit on how far it can jump in one frame.
- **What happens when play cannot go on as it is**: the window loses focus, the
  controller is lost, loading fails.
- **The announcement** of every change of mode, which other systems listen to.

It does not own what any screen shows, what a conversation says, how an
entrance is staged, what defeat costs, how an area is loaded or what is saved.
Those belong to the systems that add the modes.

The owner's decision of 2026-12-08 sets the central rule. Asked whether a fight
should freeze while a hero's inventory, the map or a conversation is open, the
owner chose "Yes, the world freezes (Recommended)".

The game needs this system early because the concept rules out "turn-based or
pause-and-queue party combat" and says "fights are always real time". Without
one owner for pausing, each menu, conversation and entrance would stop the
world in its own way, and some creature or timer would always be missed.

Alternative considered: each system pauses itself when a screen opens.
Rejected, because one forgotten timer means a hero is hurt while the player
reads a menu, and that kind of fault is found late and one case at a time.

This document describes behaviour only. How the engine is made to do it is for
an architecture decision record.

## Player Fantasy

The player never meets this system. They feel what it guarantees: **when you
open a screen the world waits for you, and nothing moves behind your back**.

The moment: a fight is going badly and one hero is nearly down. The player
opens that hero's pack. Everything holds: the creature's raised arm, the bolt
in the air, the other heroes' readiness. The player chooses, closes the pack,
and the fight goes on from exactly where it stopped. Nothing moved behind the
screen and nothing was lost. Pillar 5 says "usability always respects the
player's time"; a party of four with packs, skills and spells needs room to
think.

The fence around it: the game never stops a fight so that acts can be lined
up. Pillar 4 says each act is "a separate, committed, timeable act with a
price if mistimed", and the concept rules out "pause-and-queue party combat".
So a stopped world is for looking and deciding, never for preparing acts to
fire when it starts again. The world also stops without being asked, for
defeat, a staged entrance, a crossing between regions and a lost controller or
window; in none of those can the player act on the fight either.

What this asks of the design:

- When the world stops, all of it stops, in the same frame.
- Starting again is exact: no jump, no lost press, no act the player did not
  make.
- The player always knows which mode the game is in.
- Nothing the player does while the world is stopped can be queued for later.
- The game never leaves the player stuck: every mode has a way out, or an
  owner that must end it.

Alternatives considered: leading with "real time means real time", which is
the fence here and belongs more to Hero actions; and "never lost", the promise
that the player always knows what state the game is in, which is kept as one
of the demands above.

## Detailed Design

### Core Rules

Owner decision this section carries (2026-12-08, verbatim). Question: "You are
in the middle of a fight and open a hero's inventory, the map, or talk to
someone. Should the fight freeze while that screen is open?" Answer: "Yes, the
world freezes (Recommended)".

**1. Modes.** A mode is a named state of the whole game, such as Exploring or
Conversation. At every moment exactly one mode is on top, and it decides what
the player can do.

**2. What a mode states.** Every mode states seven things, as data:

- its **name**;
- its **kind**: base or overlay (rule 3);
- its **pause level** (rule 4);
- its **input context**, one of those in Input and bindings, or one for
  each of its phases (rule 2a);
- the modes it **may be entered from**;
- whether the **pause menu** may open over it;
- its **priority**, used only when two modes are asked for in one frame
  (rule 9).

**2a. Phases.** A mode may declare named phases, in order. A mode, or a
phase of a mode, has exactly one input context at a time. A mode with phases
is entered in its first phase. The system that entered it asks Game flow to
move it to its next phase; Game flow answers in that frame. The request is
judged as it is asked: it is refused only when its mode is not on top at
that moment ("not on top", rule 11a) or the asker is not the mode's owner
("not its owner"). A yes takes effect at the start of the next frame as
that frame's one change (rule 8), with no change to the stack or the level
in force. If a stack change takes effect at the start of that frame
instead, the phase change, already granted, waits for the next frame in
which no stack change is made and its mode is on top; it is not refused
for having to wait. If its mode is closed while it waits, the change is
dropped with the mode. The phase is part of what rule 20 announces, and the
announcement is made on the frame the phase change takes effect, with the
mode on top. Today only Defeat has phases: Watching, then Menu. Defeat
moves to Menu when system 15 asks; no press can end its Watching phase, so
system 15 must end it by itself. In the combat room, where Game flow adds
Defeat as a stand-in, Game flow ends it after `party_down_hold` (rule 11b).
Each phase also states `plates`, true or false: whether the HUD shows its
four plates in that phase (false unless stated; only the stand-in Defeat's
Watching phase is true today). "A mode's owner asks for the plates" means
that its phase says so; the HUD reads that one flag for the mode on top and
names no mode (ADR-0004 Decision 9; ADR-0011 Decision 7).

**3. The stack.** Modes form a stack. The bottom is always a base mode.
Overlays sit on top of it, each opened from the one beneath.

- Entering an overlay puts it on top. Leaving it returns to the mode beneath,
  exactly as that mode was.
- Entering a base mode replaces the whole stack.
- No mode can be on the stack twice.
- The stack holds at most `max_stack_depth` modes.

Example: Exploring, then Conversation on top of it, then a shop screen on top
of that. Closing the shop returns to the conversation; ending the conversation
returns to exploring.

**4. Pause levels.** There are three, from least to most stopped:

- **Running**: the world goes on.
- **Staged**: the world holds still, except for the things the mode names as
  its performers. A villain's entrance is the example: the villain, a door and
  the view move; the party and every other creature do not.
- **Stopped**: everything in the world holds still.

The level in force is the most stopped level of any mode on the stack
(formula 1). A pause menu over an entrance therefore stops the performers too.

**5. Three clocks.** Time in the game is measured by one of three clocks, and
nothing may measure it any other way.

| Clock | Runs when the level in force is | Used by |
|---|---|---|
| World clock | Running | Everything in the game world: the party's movement, each hero's readiness, creatures, conditions, anything in flight, mechanisms, weather, world animation and the timing of world sounds |
| Stage clock | Running or Staged | The performers of a staged mode |
| Interface clock | Always | Screens, the HUD, prompts, the pointer and interface sounds |

Because every world system uses the world clock, stopping it stops all of them
in the same frame. A world system that reads the machine's own time instead is
a fault (see Acceptance Criteria).

**6. Step limit.** The world clock and the stage clock never move forward by
more than `max_world_step` in one frame (formula 2). After a slow frame, the
world loses time instead of jumping, so nothing passes through a wall or skips
a creature's tell.

**7. World speed.** A system may ask for the world clock to run slower for a
moment, for example to mark a heavy blow. A request gives a speed from 0 to 1
and a length of time on the interface clock, cut to `slow_max_duration`. With
several live, the slowest wins (formula 3). The world never runs faster than
normal. Game flow owns the clock; the system that asks owns when and why.

**8. Asking for a mode.** A system asks Game flow to enter a mode, or to leave
the one it entered. Game flow answers yes or no in that frame. A yes takes
effect at the start of the next frame, so no system ever sees two modes in one
frame. At most one change happens per frame.

A request to enter is refused, and the asker told why, if:

- the mode on top is not in the new mode's "may be entered from" list;
- the mode is already on the stack;
- the stack is full;
- another request with higher priority was already accepted for this frame.

A refused request is not kept for later, except Defeat (rule 8a). The asker must be ready for "no": a
menu that is refused simply does not open.

A yes is not undone as an answer, but it may be **displaced**: if a request of
higher priority is accepted later in the same frame, it takes the place of the
one already accepted. That is a separate event, announced in the same frame
to the asker of the displaced request with the reason "displaced", not a
second answer. The displaced mode is never entered, and the asker treats it
as it would a no.

**Swap** (added 2026-12-12 with `design/gdd/interface-foundation.md`, its
rule 22). The system that entered the mode on top may ask to leave it and
enter another in one change. Game flow checks the new mode as if the old one
were already gone: against the mode beneath, the stack and the priorities of
rule 9. A yes replaces the top mode at the start of the next frame, as that
frame's one change, so the level in force never drops for a frame between the
two. A no leaves the old mode in place.

For a screen's mode, Interface foundation is the system that asks to enter,
leave and swap, on behalf of the screen's owner (its rule 19). Pause is
entered by Game flow itself and left by Game flow when the pause screen asks.

**8a. Defeat is never lost.** The fall of the party is a fact, not a request
that can be dropped. If Defeat is refused because a request of higher
priority won that frame, or because the mode on top is not Exploring (a
Notice, priority 95, over Exploring), Game flow holds it and tells its asker
"held", not no. It is entered in the change that makes Exploring the mode on
top again, which is the leave of the Notice (if more notices wait in the same
Notice mode, Defeat waits until that mode is left): that leave and Defeat's entry take effect at the start of the same
frame as one change, as a swap does, so the world never runs for a frame in
between. Only a change of base mode drops a held Defeat, because the world it
belongs to is gone.

**9. Two requests in one frame.** The one with the higher priority wins. The
other is refused if it is asked after the winner, or displaced if it was
accepted before it (rule 8). With equal priority, the one asked first wins.

**10. Leaving.** Only the mode on top can be left, and only by the system that
entered it. The exception is a change of base mode: every overlay is closed,
from the top down, and each one's owner is told it was "closed from outside"
so it can tidy up.

**11. The modes.** Game flow owns Boot, Loading, Exploring and Pause, and in
the combat room the stand-in Defeat (rule 11b). The others are expected from
the systems named and are provisional until those are designed. In the combat
room six modes exist: Boot, Loading, Exploring, Pause, Defeat and Notice.
Defeat there is Game flow's stand-in (rule 11b), and Notice is Game flow's,
asked for by Game flow and by Interface foundation (its rule 24). The "controller lost" notice
of rule 17, the stall notice and the offer after a failed load of rule 18 are
each a Notice (decided 2026-12-12 after the second review, ruling R60).

| Mode | Kind | Pause level | Input context | May be entered from | Pause menu over it | Priority | Added by |
|---|---|---|---|---|---|---|---|
| Boot | Base | Stopped (no world yet) | Blocked | Launch only | No | 100 | Game flow |
| Loading | Base | Stopped | Blocked | Boot, Title, Pause, Defeat, Crossing | No | 100 | Game flow |
| Exploring | Base | Running | Exploring | Loading | Yes | 100 | Game flow |
| Pause | Overlay | Stopped | Menu | Any mode that allows the pause menu | Not applicable | 60 | Game flow; the screen is 35 Title and system menus |
| Title | Base | Stopped (no world) | Menu | Boot, Loading, Pause, Defeat | No | 100 | 35 Title and system menus |
| Defeat | Overlay | Staged | By phase (rule 2a): Watching, then Menu | Exploring | No | 90 | 15 Rest shrines, defeat and return; in the combat room, until 15 is written, Game flow as a stand-in (rule 11b) |
| Crossing | Overlay | Stopped | Blocked | Exploring | No | 80 | 3 World structure and area loading, if a crossing needs a load |
| Entrance | Overlay | Staged | Watching | Exploring | Yes | 70 | 39 Staged entrances |
| Conversation | Overlay | Stopped | Conversation | Exploring | No | 50 | 38 People and conversation |
| Rest | Overlay | Stopped | Menu | Exploring | No | 50 | 15 Rest shrines, defeat and return |
| Service screen | Overlay | Stopped | Menu | Conversation | No | 40 | 34 Conversation and service screens |
| Hero menus | Overlay | Stopped | Menu | Exploring | No | 30 | 32 Hero menus |
| Map | Overlay | Stopped | Menu | Exploring | No | 30 | 33 Map |
| Notice | Overlay | Stopped | Menu | Every mode except Boot | No | 95 | Game flow; each notice is owned by whoever asked for it, and 29 Interface foundation's kit draws it |

Notes on the table:

- Exploring is the only mode in which the world runs. It is therefore the only
  mode in which the party can be hurt.
- "Watching" is an input context in which no press acts except
  `open_system_menu`, and that opens the pause menu only where the mode allows
  it. In Defeat's Watching phase it does not, so no press acts there.
  Input and bindings gains Watching with this document (see Cross-References).
- A crossing that needs a load is Crossing, then Loading: Crossing holds the
  world while the crossing begins, and system 3 then asks for Loading from it
  with "load an area" tasks. Loading ends into Exploring in the new area.
- Where the pause menu cannot open over a mode in the Menu or Conversation
  context, nothing is lost: the world is already stopped there, and Esc means
  "back".
- For the combat room a bare pause screen is enough: resume, quit, and the
  draught rows of Hero actions' rule 24a, one row "Draught for <name>" for
  each hero (`design/gdd/hero-actions.md`; ruling R37, 2026-12-12). It is a
  panel over the world picture, not a sheet, so the HUD's four hero plates
  stay in view beneath it (`design/gdd/interface-foundation.md`, rule 10). System 35
  replaces the screen, and 22 Items, equipment and inventory replaces the
  draught rows.
- Defeat in the combat room is Game flow's stand-in, with the same row
  (rule 11b). Its Menu phase shows a bare screen like the bare pause screen.
  When 15 adds its own Defeat, the stand-in is removed.
- Notice was added on 2026-12-12 with `design/gdd/interface-foundation.md`
  (its rule 24). It gives the notices of rules 17 and 18 an input context of
  their own, so one can be answered over Loading, whose own context takes no
  input. Over a running world a notice is shown only in answer to a press the
  player just made, so it is not a mode the game enters by itself (rule 13).
  Game flow owns the Notice mode (its priority, level and stack rule); each
  notice shown is owned by whoever asked for it. A notice of Game flow's own
  (the stall notice, the offer after a failed load, the notice that offers
  quit only, the "controller lost" notice) displaces an interface notice that
  is showing or waiting; the interface notice keeps its place at the head of
  its queue and is asked for again when the top is free. An interface notice
  asked for while one of Game flow's shows waits in the queue. A notice takes
  no answer in the frame it is first shown: the first press that can answer
  it is read in a later frame, after it has been drawn, so an Enter pressed
  to keep a typed name cannot answer a notice not yet seen. This holds for
  Game flow's notices as for the interface's (ADR-0004 Decision 9, ADR-0011
  Decision 6; ruling R97).
  **Data report (development builds only).** When values in the game's data
  were refused, held or reported at start, a build that is not a release
  build shows one Notice over the first base mode entered after Boot (Title;
  Loading in the combat room) with the counts and where the list is, and one
  choice, Continue. A release build never shows it. It is a development aid
  (ADR-0007 Decision 8; ruling R97).

**11a. Reasons.** These are data beside the mode table, and the only reasons
Game flow gives.

| Where | Reasons |
|---|---|
| Why the mode on top is there (rule 20) | "asked by the player" (Pause on `open_system_menu`); "asked by its owner" (any other mode entered on request, a held Defeat included); "controller lost" and "window in the background" (rule 17; both may be given at once); "returned to" (the mode above it was left or closed); "by itself" (Boot at launch, and the base mode Loading ends into) |
| Why a request is refused (rule 8; a phase request, rule 2a, only "not on top" and "not its owner") | "not from this mode", "already on the stack", "stack full", "lower priority", "same priority, asked later" (rule 9), "not on top", "not its owner", "unknown mode" |
| Events told to an asker or owner | "displaced" (rule 8); "held" (rule 8a); "closed from outside" (rule 10) |

**11b. The party falls in the combat room (a stand-in).** Until 15 Rest
shrines, defeat and return is written, Game flow itself adds the Defeat mode
in the combat room, with the row rule 11's table gives Defeat: an overlay,
Staged, with the phases Watching then Menu (rule 2a), entered from
Exploring, with no pause menu over it, at priority 90. The stand-in is
removed when 15 adds its own Defeat. Decided 2026-12-12 at the
cross-document review (ruling R36).

- Game flow listens for Heroes and party's "party down" (its rule 10). When
  it hears it, Game flow asks for Defeat, as that mode's owner, in the same
  frame. Rules 8, 8a and 9 apply as to any asker: Defeat wins over Pause and
  every menu, and a Defeat that loses to a Notice is held. The reason
  announced is "asked by its owner" (rule 11a).
- Defeat is entered in its Watching phase. No press acts there (rule 11's
  notes). The level in force is Staged and the stand-in names no
  performers, so the whole world holds still.
- In its Watching phase the stand-in, as the mode's owner, asks the HUD to
  show its plates, as the HUD's rule 7 allows a mode's owner to ask
  (`design/gdd/hud.md`). The four Down plates are the visible equal of the
  fall cue for the whole of `party_down_hold`. Decided 2026-12-12 after
  the second cross-document run (ruling R74).
- Watching lasts `party_down_hold` (1.5 s), counted on the stage clock, the
  clock that runs in a Staged mode (rule 5). When that time has passed,
  Game flow moves Defeat to its Menu phase (rule 2a), at the start of the
  next frame. If a Stopped mode is entered over Defeat, the stage clock
  holds and so does the count.
- In the Menu phase a bare screen shows, like the bare pause screen, with
  two choices: "Try again" and "Quit". Focus starts on "Try again", and
  `back` chooses it, so `back` leads out of the screen as on every Menu
  screen.
- "Try again" asks for Loading from Defeat (rule 11's table allows it) with
  the combat room's launch tasks, in this order: first build the party as
  at launch (Heroes and party's building step, its rule 20, with the first
  party of its rule 22); then load the room and make its creatures. No task
  calls "restore party". Loading is a base mode, so Exploring and Defeat
  are closed (rule 10). Loading ends in Exploring. If a task fails or
  stalls, rule 18 applies: the offer to try again or quit. Decided
  2026-12-12 after the second cross-document run (ruling R69).
- So every attempt starts as the first did: every hand Ready (Hero
  actions' rule 30), full health and mana, no modifier but those the
  building step adds, no stagger rest, no steadied time, and the draughts
  back to `room_draughts` (Hero actions' rule 24a). No "hero raised" is
  announced, so no rise cue or line plays behind the loading screen.
- **The room's launch.** When Boot ends in the combat room, it asks for
  Loading with the same launch tasks in the same order: build the party,
  then load the room and make its creatures. Loading ends in Exploring.
- "Quit" closes the game (rule 19).

So the combat room has six modes: Boot, Loading, Exploring, Pause, this
Defeat, and Notice, which Game flow owns and Interface foundation also asks
for (its rule 24; ruling R60). What defeat costs, where the party wakes and what it looks like are
still 15's; the stand-in decides none of them for the finished game.

**12. Adding a mode.** A system adds a mode at start-up by stating the seven
things of rule 2. A mode with a missing field, an unknown input context or a
"may be entered from" entry that names no known mode is refused and reported.
The exception is Game flow's own modes (Boot, Loading, Exploring, Pause, and
the stand-in Defeat): their entries name modes other systems add (Title,
Defeat, Crossing), and an entry for one that was not added, as in the combat
room, is ignored.
Game flow never needs to know what a mode is for.

**13. No fight mode.** A fight is Exploring. No system may add a mode that the
game enters by itself because a fight begins or ends. The concept says "fights
are always real time". What this forbids is a mode whose entry reads whether
any creature is aware of the party or fighting it. Defeat (entered because the
party is down) and Entrance (entered because the party reaches a place) do not
read that, so they are outside the rule, even when a fight is going on.

**14. Nothing is queued while the world is stopped.** In a Stopped or Staged
mode the player may look, read and change things that take effect at once,
such as moving an item. Nothing done there may line up an act to happen when
the world runs again. Whether using an item or changing equipment from a menu
during a fight costs that hero their next act is Hero actions' rule; the owner
was told it would.

**15. Starting again.** Call R the first frame in which the level in force is
Running again. The world clock first moves in the first frame, from R on,
whose start is at least `resume_delay` (0 s today) of interface time after the
start of frame R; at 0 that is frame R itself. Its first step obeys the
step limit. Input and bindings'
rule 17 already ensures that a button held while a screen closes does not fire
an act. A play press that arrives during the resume delay is dropped, as one
is while the world is stopped (rule 14); with the delay at 0 this changes
nothing in play (ruling R97).

**16. The pause menu.** Game flow reads `open_system_menu` itself. When it
fires in a mode that allows the pause menu, Pause is entered. Every other
`open_` action is read by the system that owns that screen, which then asks
for its mode like any other system.

**17. When play cannot go on.**

- **The active controller is lost**, as reported by Input and bindings. If the
  mode on top allows the pause menu, Pause is entered with the reason
  "controller lost", and Game flow raises the "controller lost" notice: it
  asks Interface foundation for an any-input notice (its rule 24) over the
  pause screen, as soon as Pause has taken effect. The first input from any
  device answers it, and the pause screen stays open (decided 2026-12-12 at
  the cross-document review, ruling R42). If it does not, no mode changes; the reason is announced
  at once, so a screen that is open can show a notice, and it is looked at
  again each time the mode on top changes. If the reason still holds then and
  the new mode allows the pause menu, Pause is entered. The reason holds until
  any device produces input.
- **The window loses focus.** If the player's option `pause_on_focus_loss` is
  on, which it is by default, the same steps are followed with the reason
  "window in the background". That reason holds until the window has focus
  again. If the option is off, the game goes on.
- **Loading fails or stalls** (rule 18).
- **An internal fault leaves play unsound** (the cap on answers held back in
  one frame is reached; ADR-0006 Decision 8). It is handled as a failed leave
  (rule 18): to Title with a message, or, with no Title, the notice that
  offers quit only (ruling R97).

**18. Loading.** Loading is given a list of tasks by other systems (read a
saved game, load an area) and a base mode to enter when all are done. It ends
by itself.

- If a task reports failure, Loading returns to Title with a message. With no
  Title mode, as in the combat room, the game shows the message and offers to
  try again or quit, as a Notice over Loading with those two choices (ruling
  R60). "Try again" leaves the Notice and starts the same tasks again, from
  the first, inside the same Loading, with no other change to the stack;
  "quit" closes the game (rule 19).
- If no task reports progress for `loading_stall_time`, a Notice over Loading
  offers to keep waiting or to give up. Giving up is treated as a failure: to
  Title, or, with no Title, the offer to try again or quit. The player is never left on a
  loading screen with no way out. The tasks go on working under the stall
  notice; if the last one finishes while it shows, Loading ends when the
  notice is left (ruling R97).
- Leaving a place is not retried. "Try again" runs the load again, never the
  leaving. A failure while leaving, or giving up while leaving, cannot be
  retried: it goes to Title with the message, or, with no Title, to a notice
  that offers quit only (ruling R97).
- **Data that cannot be read at start.** If a data file the game needs is
  missing or refused at start, no mode is entered: before any mode exists,
  the game says what is wrong and offers to try again or quit, as for a
  failed load (the start-up failure screen, ADR-0007 Decision 8; ruling R97).

**19. Closing the game.** A request to close the window is never refused and
never waits on a mode. What is written to disk on the way out is Save and
load's rule.

**20. Announcing changes.** Each time the stack changes, Game flow announces,
in this order: what changed (a mode entered on top, a mode left, a mode
replaced on top by a swap or by a held Defeat, with the mode left and the
mode entered, or the whole stack replaced), the level now in force if it changed, and the mode now on top
with its phase if it has phases, its input context and the reason it is
there (rule 11a). A change of phase (rule 2a) is announced the same way, as
"phase changed", with no stack change and no level change. Other systems listen
and act: Input and bindings switches context, Sound playback holds or releases
world sounds, the HUD shows or hides itself. Game flow does not know who is
listening.

**21. Play time.** Game flow counts the time spent with the level in force at
Running or Staged (formula 4). Save and load may show it; nothing in the game
depends on it.

### States and Transitions

**1. Game flow's own modes.** The other modes are in rule 11's table; their
entry and exit conditions belong to the systems that add them.

| State | Entry Condition | Exit Condition | Behavior |
|---|---|---|---|
| Boot | The game launches | Start-up is done: to Title if a Title mode exists, otherwise to Loading | Systems add their modes (rule 12). No world exists. Never entered again. |
| Loading | A base mode is asked for that needs work first: a new game, a saved game, a return after defeat, a crossing that needs a load | Every task reports done: to the base mode named. A task fails: to Title (rule 18) | Stopped, input Blocked. Shows that it is working. |
| Exploring | Loading finishes | A change of base mode. Overlays come and go on top of it without ending it. | The world runs. The only Running mode. |
| Pause | `open_system_menu` fires in a mode that allows it; or rule 17 | The player resumes: back to the mode beneath. The player loads or quits: a change of base mode | Stopped. Shows the reason it opened. |
| Title | Boot finishes; or the player quits to it; or Loading fails | The player starts or loads a game: to Loading | No world exists. Provisional until system 35 is designed. |

Every mode has a way out, or an owner that must end it. Boot and Loading end
by themselves; Loading has rule 18 for the case where it does not. Every
overlay can be left by its owner and is closed by any change of base mode. A
mode or phase that takes no input and has no pause menu over it (Crossing,
Defeat's Watching phase) is ended only by its owner, and its owner must end it (rule 2a); a
fault in that owner can leave the player waiting with the world held.

**2. Base modes follow each other only in these ways.**

| From | To | When |
|---|---|---|
| Boot | Title | Start-up is done and a Title mode exists |
| Boot | Loading | Start-up is done and no Title mode exists (the combat room), with the room's launch tasks: build the party, then load the room and make its creatures (rule 11b) |
| Title | Loading | The player starts or loads a game |
| Loading | Exploring | Every task is done |
| Loading | Title | A task failed, or the player gave up on a stalled load |
| Exploring, with Pause on top | Loading | The player loads a game from the pause menu |
| Exploring, with Pause on top | Title | The player quits to the title |
| Exploring, with Defeat on top | Loading or Title | Whatever defeat leads to; system 15's rule. In the combat room, Loading when the player chooses "Try again" on the stand-in Defeat (rule 11b) |
| Exploring, with Crossing on top | Loading | A crossing needs a load (system 3; rule 11's notes) |

Not valid: Title to Exploring without Loading; anything to Boot; Exploring to
Exploring.

**3. The level in force.**

| State | Entry Condition | Exit Condition | Behavior |
|---|---|---|---|
| Running | Every mode on the stack is Running. Today that means Exploring alone. | A Staged or Stopped mode is entered | The world clock, the stage clock and the interface clock run. |
| Staged | The most stopped mode on the stack is Staged | A Stopped mode is entered; or the Staged mode is left | The world clock is stopped. The stage clock and the interface clock run. |
| Stopped | Any mode on the stack is Stopped | The last Stopped mode is left | Only the interface clock runs. |

Every change between these three is valid, in either direction, and takes
effect at the start of a frame together with the mode change that caused it.

**4. A request.**

| State | Entry Condition | Exit Condition | Behavior |
|---|---|---|---|
| Asked | A system asks to enter or leave a mode | Game flow answers in the same frame | Checked against rules 8 to 10. |
| Accepted | It passed every check and no higher request was accepted this frame. The asker is told yes in this frame. | The start of the next frame; or Displaced | Nothing has changed yet. |
| Displaced | A request of higher priority is accepted later in the same frame (rule 8) | Not applicable | The asker is told "displaced" in the same frame, as an event, not as a second answer. Nothing is kept. |
| Held | A Defeat request is refused for priority or because Notice is on top (rule 8a) | It is entered in the change that makes Exploring the mode on top again, the leave of the Notice; or a change of base mode drops it | The asker is told "held". The fallen party never sits in a running world. |
| In effect | The start of the next frame | Not applicable | The stack changes and rule 20's announcements go out. |
| Refused | A check failed, or a higher request was already accepted this frame | Not applicable | The asker is told no and the reason, in the same frame. Nothing is kept, except a Defeat, which is Held instead. |

### Interactions with Other Systems

Rows for systems 1, 7, 8, 29, 30, 31 and 36, and the world-clock row for the
written world systems (2, 9, 10, 12, 13), match written design documents
(Dependencies). Every other row is this document's side of the agreement and
is provisional. "Out" is what Game flow
hands over; "In" is what it is given.

| System | Out | In | Who owns what |
|---|---|---|---|
| 1 Input and bindings | The input context of the mode on top, with every announcement. | `open_system_menu`. The events of its rule 18: active controller lost, controller back, window focus lost and regained. | Input and bindings owns the list of contexts and what fires in each. Game flow owns which context is live. |
| Every system in the game world (2, 8, 9, 10, 12, 14, 45, 47 and others) | The world clock. | Nothing | Game flow owns the clock. Each world system owns the duty to use it and nothing else. Each names Game flow as a dependency, and the index lists it (Dependencies). |
| 3 World structure and area loading | The Crossing mode's place on the stack; Loading's task list. | A request for Crossing, if a crossing needs a load. Tasks for Loading, with progress and a result. | System 3 owns whether a crossing is seamless. If it is, there is no Crossing mode. |
| 7 Heroes and party | In the combat room only: a request for the building step of the first party (its rules 20 and 22), as the first task of the room's launch and of the Loading that "Try again" asks for (rule 11b; ruling R69). No call of "restore party". | "Party down", which starts the stand-in Defeat. | Heroes and party owns when the party is down and how a party is built. Game flow owns the stand-in until 15 is written. |
| 8 Hero actions | The world clock, on which readiness is measured. A place on the combat room's bare pause screen for the draught rows (its rule 24a). | In the combat room, the draught rows of its rule 24a, which the bare pause screen shows. | Hero actions owns what an act made from a menu costs (rule 14), and the draughts. |
| 15 Rest shrines, defeat and return | Places on the stack for Rest and Defeat; a yes, "held" or no to a Defeat request (rule 8a). | Requests for those modes. The request to move Defeat from Watching to Menu (rule 2a). The base mode that follows defeat. | System 15 owns what defeat and rest do, and when Defeat's Watching phase ends. |
| 27 Save and load | The mode on top, so it can decide when saving is allowed. Play time. | Tasks for Loading. | Save and load owns when a save may be made and what closing the game writes. |
| 28 Settings | The option `pause_on_focus_loss` and its default. | The stored value. | Settings owns storage. |
| 29 Interface foundation | Every announcement. The interface clock. A yes or no to each request. A request for the any-input "controller lost" notice when Pause is entered for that reason (rule 17). | Requests to enter, leave and swap the modes of screens. Requests for its own notices in the Notice mode, which Game flow owns. Its kit, with which the notices of rules 17 and 18 and the combat room's bare screens (the pause screen and the stand-in Defeat's screen) are drawn (ruling R76). | Interface foundation owns how screens appear and stack on the display, and makes the display follow the stack. One open screen is one mode on Game flow's stack (`design/gdd/interface-foundation.md`, rules 19 to 24). |
| 30 HUD | Every announcement. In the combat room, the stand-in Defeat's request to show the plates in its Watching phase (rule 11b; the HUD's rule 7; ruling R74). | Nothing | The HUD owns in which modes it shows. |
| 31 Combat presentation and feedback | The world clock, slowed as asked. | Requests to slow the world (rule 7). | System 31 owns when and how much. |
| 32, 33, 34, 35, 38, 39 (Hero menus, Map, Conversation and service screens, Title and system menus, People and conversation, Staged entrances) | A yes or no to each request; a "closed from outside" notice. | Their modes at start-up; requests to enter and leave. | Each owns its screen or scene and reads its own `open_` action (rule 16). A request for a screen's mode reaches Game flow through Interface foundation (its rule 19). System 39 names an entrance's performers and decides what skipping does. |
| 36 Sound playback and mix | Every announcement, with the level in force. | Nothing | Sound playback owns what world sounds do when the world stops and starts, and whether music changes in a menu. |

## Formulas

The starting values are first settings. None has been tried in a running game.
There are no feedback loops: no formula's output feeds its own input.

### 1. The level in force

The level_in_force formula is defined as:

`level_in_force = max(level of every mode on the stack)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| level | int | 0–2 | data file | A mode's pause level from rule 11's table: Running is 0, Staged is 1, Stopped is 2. |
| stack | list of modes | 1 to `max_stack_depth` modes | calculated | The modes now on the stack. |

**Output Range:** 0 to 2.
**Example:** Exploring (0) with Entrance (1) on top gives 1, Staged. The player
opens the pause menu (2): the result is 2, Stopped, and the performers hold.
Exploring alone gives 0.

Boundaries worked: one mode gives that mode's level. The stack is never empty,
because the bottom is always a base mode; if a fault ever emptied it, the
result is taken as 2, the safe answer.

### 2. The world step

The world_step formula is defined as:

`world_step = min(frame_time, max_world_step) * world_speed * world_running`

The stage clock uses the same limit without the speed:
`stage_step = min(frame_time, max_world_step) * stage_running`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| frame_time | float | 0–1.0 s | calculated | Real time since the last frame, never more than `max_play_step` (1.0 s): the engine itself cuts a longer frame there (ADR-0004, Decision 6), so after a long hitch every clock loses the same time. |
| max_world_step | float | 0.05–0.20 s | data file | The most the world may move forward in one frame. Starting value 0.10 s. Must stay at or under Creature behaviour's `think_interval`. |
| world_speed | float | 0–1 | calculated | The result of formula 3. |
| world_running | int | 0 or 1 | calculated | 1 when level_in_force is 0 and at least `resume_delay` of interface time has passed since the start of the first frame of this spell at Running (rule 15); otherwise 0. |
| stage_running | int | 0 or 1 | calculated | 1 when level_in_force is 0 or 1; otherwise 0. |

**Output Range:** 0 to `max_world_step`, in seconds added to the clock this
frame.
**Example:** at 60 frames a second, running at full speed:
0.0167 × 1 × 1 = 0.0167 s. After a hitch of 0.75 s: min(0.75, 0.10) = 0.10 s,
and 0.65 s is dropped. With a menu open: 0. At a world speed of 0.2:
0.0167 × 0.2 = 0.0033 s.

Boundaries worked: frame_time 0 gives 0. world_speed 0 gives 0, a held frame.
With `max_world_step` at its lowest, 0.05 s, the world runs slower than real
time below 20 frames a second. A value below one ordinary frame, for example
0.01 s at 60 frames a second, would slow the world all the time, which is why
the range stops at 0.05 s. The range stops at 0.20 s above because Creature
behaviour thinks once every `think_interval` (0.2 s) and a longer step would
drop thinks in slow frames (`design/gdd/creature-behaviour.md`, Tuning Knobs).

Why 0.10 s: it is six ordinary frames, so dips down to 10 frames a second lose
no time, and it is short enough that a creature's tell lasting half a second is
still drawn in several frames after a hitch.

### 3. World speed

The world_speed formula is defined as:

`world_speed = min(1, the lowest speed among live slow requests)`

and 1 when no request is live. A request is live while the interface time
since it was made is less than `min(asked_duration, slow_max_duration)`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| speed | float | 0–1 | calculated | The speed a request asks for. Values outside the range are brought to its nearest end. |
| asked_duration | float | 0 s and up | calculated | How long the request asks for, on the interface clock. |
| slow_max_duration | float | 0.1–3.0 s | data file | The longest any one request can last. Starting value 1.0 s. |

**Output Range:** 0 to 1.
**Example:** two requests are made in the same frame: speed 0.2 for 0.08 s and
speed 0.5 for 0.30 s. The world runs at 0.2 for 0.08 s, then at 0.5 until
0.30 s, then at 1.

Boundaries worked: speed 0 holds the world for at most `slow_max_duration`. A
request for speed 1.5 becomes 1 and one for -1 becomes 0. A duration of 0 is
never live. A request for 60 s is cut to 1.0 s.

Why 1.0 s: the slowed moments that exist are Combat presentation and
feedback's three (its rule 48): 0.40 s for a hero's fall, 0.30 s for the
death of a creature that mattered and 0.10 s for a telling blow on an open
creature. One second is more than twice the longest of them; the limit
exists so a fault cannot freeze the world for good (ruling R41,
2026-12-12).

### 4. Play time

The play_step formula is defined as:

`play_step = min(frame_time, max_play_step) if level_in_force < 2; otherwise 0`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| frame_time | float | 0–1.0 s | calculated | Real time since the last frame, never more than `max_play_step` (1.0 s): the engine itself cuts a longer frame there (ADR-0004, Decision 6), so after a long hitch every clock loses the same time. |
| max_play_step | float | 1.0 s | constant | A guard for the machine going to sleep and waking. Not a design value, so it is fixed. |
| level_in_force | int | 0–2 | calculated | The result of formula 1. |

**Output Range:** 0 to 1.0 s added to play time each frame.
**Example:** two hours exploring, entrances included, and half an hour in
menus: play time rises by two hours.

Boundaries worked: a stopped world adds nothing. A machine that sleeps for
eight hours with the game running produces one frame, cut to 1.0 s, which
adds 1 s.

### 5. A stalled load

The load_stalled formula is defined as:

`load_stalled = time_since_progress >= loading_stall_time`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| time_since_progress | float | 0 s and up | calculated | Interface time since any Loading task last reported progress. |
| loading_stall_time | float | 10–120 s | data file | How long without progress before the player is offered a way out. Starting value 30 s. |

**Output Range:** true or false.
**Example:** 12 s without progress: false. 30 s: true, and the notice of rule
18 appears.

Boundaries worked: a Loading with no tasks ends at once and never stalls. When
the player chooses to keep waiting, time_since_progress starts again from 0.

Why 30 s: no loading time has been measured yet. The value is set properly
once areas and saved games exist to be loaded.

## Edge Cases

**Requests**

- **If two systems ask to enter a mode in the same frame**: the higher
  priority wins and the other is refused; with equal priority the first asked
  wins (rule 9). Example: the party falls in the frame the player opens the
  map; Defeat (90) is entered and the map does not open.
- **If the player opens the pause menu in the frame the party falls**: Defeat
  (90) wins over Pause (60). The pause menu does not open.
- **If a request is refused**: the asker is told the reason, nothing changes,
  and the request is not tried again by Game flow. The one exception is
  Defeat (rule 8a).
- **If a request of priority 30 is accepted and one of priority 90 arrives
  later in the same frame**: the first asker was told yes, and is then told
  "displaced" in the same frame; the 90 is entered (rule 8).
- **If the party falls in the frame a Notice (95) is accepted, or while a
  Notice is open over Exploring**: Defeat is held, not lost. When the Notice
  is left, Defeat is entered in that same change, so the world does not run
  for a frame with the party down (rule 8a).
- **If a stall check asks for a second Notice while one is open**: refused,
  because Notice is already on the stack (rule 3).
- **If a system asks for a mode that is already on the stack**: refused.
- **If the stack is full**: refused and logged. Six deep has no known use, so
  this points to a fault.
- **If a system asks to leave a mode that is not on top**: refused. The modes
  above it must be left first.
- **If a system asks to leave a mode it did not enter**: refused and logged.
- **If a base mode is entered while overlays are open**: every overlay is
  closed from the top down, each owner is told "closed from outside", and then
  the base mode changes. All of it happens in one frame and counts as one
  change.
- **If a system adds a mode with a missing field, an unknown input context or
  an unknown "may be entered from" entry**: the mode is refused at start-up
  and reported. Requests for it are then refused.
- **If a request to enter is accepted and its asker asks to leave again in the
  same frame**: the leave is refused, because the mode is not on top yet. The
  asker may leave on the next frame.

**The clocks**

- **If a frame takes longer than `max_world_step`**: the world moves forward by
  `max_world_step` and the rest is dropped (formula 2). The world loses time;
  it does not jump.
- **If the machine sleeps and wakes with the game running**: the first frame is
  very long. The world moves by `max_world_step` at most, play time by 1 s at
  most, and if the window lost focus the focus rule applies.
- **If a slow request is made while the world is stopped**: it is accepted and
  its time runs on the interface clock. It has no effect while the world is
  stopped and may have ended before the world starts again.
- **If a slow request asks for more than `slow_max_duration`**: it is cut to
  that length.
- **If a slow request asks for a speed outside 0 to 1**: it is brought to the
  nearest end and logged.
- **If the pause menu opens during an entrance**: the level in force becomes
  Stopped and the performers hold with everything else. When the menu closes
  the entrance goes on from the same point.
- **If a world system measures time by the machine's clock**: it keeps moving
  while the world is stopped. That is a fault in that system, and AC-06 is the
  test that finds it.
- **If the frame rate is so low that every frame exceeds `max_world_step`**:
  the world runs slower than real time for as long as that lasts. The
  interface keeps real time.

**Stopping and starting**

- **If the player opens and closes a menu again and again during a fight**:
  each time the world stops and starts exactly where it was. The player gains
  time to think and nothing else: no press made while stopped is kept, and a
  button held as the menu closes does not fire (Input and bindings, rule 17).
  This is allowed. If the combat room shows it is being used to take the
  timing out of fights, `resume_delay` can be raised above 0.
- **If the world starts again with a movement key or stick still held**: the
  party moves at once (Input and bindings, rule 17).
- **If a creature's blow was about to land when the world stopped**: it lands
  after the world starts again, at the same point on the world clock. Stopping
  never cancels or delays anything in world time.

**Losing the controller or the window**

- **If the active controller is lost while exploring**: Pause is entered with
  the reason "controller lost" (rule 17).
- **If it is lost while a menu or conversation is open**: no mode changes. The
  reason is announced so the open screen can show a notice. If the controller
  is still lost and no device has produced input when the player returns to
  Exploring, Pause is entered then.
- **If it is lost during Loading or Crossing**: nothing is shown until that
  mode ends; then the same check is made.
- **If the window loses focus with `pause_on_focus_loss` on**: as for a lost
  controller, with the reason "window in the background". When the window has
  focus again the pause menu stays open; the player resumes by choice.
- **If the window loses focus with the option off**: no mode changes and the
  world goes on. Input and bindings still lets go of every held action.
- **If the window loses focus while the pause menu is already open**: nothing
  more happens.
- **If both reasons arise in the same frame**: Pause is entered once and both
  reasons are announced.

**Loading and closing**

- **If a Loading task reports failure**: Loading returns to Title with a
  message; with no Title mode, the message offers to try again or quit
  (rule 18).
- **If no Loading task reports progress for `loading_stall_time`**: a notice
  offers to keep waiting or to give up. Choosing to wait starts the count
  again; giving up is treated as a failure (rule 18).
- **If a crossing needs a load**: Crossing is on top, then system 3 asks for
  Loading from it, and Loading ends into Exploring in the new area. A failed
  or abandoned crossing load goes to Title like any other.
- **If Defeat is in its Watching phase**: no press acts, the pause menu
  included. System 15 must move it to Menu by itself (rule 2a); in the
  combat room the stand-in moves it after `party_down_hold` (rule 11b).

**The party falls in the combat room (the stand-in Defeat, rule 11b)**

- **If the last hero falls in frame F**: Heroes and party announces "party
  down" at the end of F, and Game flow asks for Defeat in F. Defeat is on
  top at the start of F+1, in Watching, and the world clock does not move
  from F+1 on. `party_down_hold` later, on the stage clock, the Menu phase
  shows "Try again" and "Quit".
- **If the last hero falls while a Notice is open, or in the frame one is
  accepted**: Defeat is held and entered in the change that closes the
  Notice (rule 8a), exactly as outside the combat room.
- **If the player opens the pause menu, or a draught row is open, in the
  frame the party falls**: Defeat (90) wins over Pause (60), and the pause
  screen with its draught rows does not open. No draught can be used once
  the party is down.
- **If a Stopped mode is entered over Defeat during Watching**: the stage
  clock holds, so the count of `party_down_hold` waits and goes on when
  that mode is left.
- **If "Try again" is chosen**: Loading replaces the stack and runs the
  room's launch tasks: the party is built anew as at launch, then the room
  is loaded and its creatures made; Loading ends in Exploring. No hero is
  raised and no "hero raised" is announced, so no hand starts in
  Recovering: Hero actions makes every hand Ready when the party is built
  (its rule 30). Every hero has full health and mana, and the draught count
  is back to `room_draughts` (Hero actions, rule 24a). No rise cue or line
  plays behind the loading screen (ruling R69).
- **If the stand-in Defeat is in its Watching phase**: the HUD shows the
  four Down plates, because the stand-in asks for them (rule 11b; ruling
  R74), though nothing else of the HUD shows in a Staged mode.
- **If the load that "Try again" asks for fails or stalls**: rule 18
  applies. With no Title mode the message offers to try again or quit.
- **If the controller is lost during the stand-in Defeat**: Defeat does not
  allow the pause menu, so no mode changes and the reason is announced
  (rule 17). The Menu phase's screen can show it.
- **If Loading is given no tasks**: it ends on the next frame.
- **If the player closes the window in any mode, Loading included**: the game
  closes. No mode can refuse (rule 19).
- **If an overlay's owner never leaves its mode** (a fault): the world stays
  stopped. In any Menu or Conversation mode the player can still press "back";
  each owning system must make "back" lead out. This is a rule on those
  systems' documents.

Degenerate uses looked for: stopping the world to line up acts (ruled out by
rule 14); stopping to dodge a blow (not possible, see above); slowing the
world for good through repeated slow requests (each is cut to
`slow_max_duration`, but a system that asks every frame could still hold the
world slow; that would be a fault in the asking system and is listed in Open
Questions for system 31, which answered it with `slow_gap`, its rule 48).

## Dependencies

"Hard" means the system cannot work without the other. "Soft" means it works
without, but is better with.

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 1 Input and bindings | Each depends on the other | This depends on it, hard: every mode names one of its input contexts; Game flow reads `open_system_menu` and receives its controller and focus events. It depends on this, soft: Game flow names the base context and supplies the interface clock (`design/gdd/input-and-bindings.md`, rule 16 and its Dependencies). Its document names Game flow in return. The index lists both halves (rows 1 and 6). |
| 2 Party movement and camera | It depends on this | Hard. Moves on the world clock; a stick's turn uses `max_world_step`. Written: `design/gdd/party-movement-and-camera.md` names this document in return. |
| 5 Interaction | It depends on this | Hard. Uses things only in Exploring. |
| 27 Save and load | It depends on this | Hard. Hands tasks to Loading; reads the mode to decide when saving is allowed. |
| 29 Interface foundation | Each depends on the other | It depends on this, hard: it hears every announcement, uses the interface clock, asks for the modes of screens and asks for its own notices in Game flow's Notice mode. This depends on it, soft: the notices of rules 17 and 18 and the combat room's bare screens (the pause screen and the stand-in Defeat's screen, rules 11 and 11b) are drawn with its kit; without it Game flow still works, but they have no look. Written: `design/gdd/interface-foundation.md` names both halves in return. Decided 2026-12-12 after the second cross-document run (ruling R76). |
| 35 Title and system menus | It depends on this | Hard. Adds Title; draws the pause screen. |
| 38 People and conversation | It depends on this | Hard. Adds Conversation. |
| 39 Staged entrances | It depends on this | Hard. Adds Entrance and names its performers. |

The seven systems that depend on this one match the systems index. This
system itself depends on four written systems: on 1 Input and bindings,
hard; on 29 Interface foundation, softly; and, in the combat room only,
softly on 8 Hero actions and on 7 Heroes and party. Under ruling R76 the
index's row 6 names all four. More
relations came out of this design. The index lists those with 7, 8, 9, 10,
12, 13, 30, 31 and 36 (rows 6, 8, 9, 10, 12, 13, 30, 31 and 36). Those with
3, 15, 28 and 32 to 34, none of them written yet, are not in it:

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 3 World structure and area loading | It would depend on this | Hard. Hands tasks to Loading; adds Crossing if a crossing needs a load. |
| 12 Creature behaviour | It depends on this | Hard. Every time of a creature's is counted on the world clock, and nothing of a creature's is kept to happen when the world runs again (rules 5 and 14). Written 2026-12-12: `design/gdd/creature-behaviour.md`. |
| 15 Rest shrines, defeat and return | It would depend on this | Hard. Adds Rest and Defeat. |
| 31 Combat presentation and feedback | It depends on this | Soft. Asks for the world to slow, in three cases only (its rule 48), and counts its timers on the two clocks (its rule 51). |
| 32 Hero menus, 33 Map, 34 Conversation and service screens | They would depend on this | Hard. Each adds a mode. They reach Game flow only through Interface foundation (settled 2026-12-12 in `design/gdd/interface-foundation.md`, rule 19). |
| 36 Sound playback and mix | It depends on this | Hard, by its own document. Its rules 6 to 9 need the announcements, the level in force and the three clocks. Written: `design/gdd/sound-playback-and-mix.md`. |
| 28 Settings | This would use it | Soft. Stores `pause_on_focus_loss`. Under the index's rule that systems join Settings' registry, this adds nothing to Settings' own list. |
| 13 Creature roster and threat reading | It depends on this | Hard, and narrow. The times of its read, how long a creature is looked at and how long the words stay, are counted on the world clock. Written 2026-12-12: `design/gdd/creature-roster-and-threat-reading.md`, rule 18. |
| 30 HUD | It depends on this | Hard. What the HUD shows follows the level in force and the form of the screen on top: whole while Running, the four plates only under a panel, nothing under a sheet or while Staged, except the plates a staged mode's owner asks for, as the stand-in Defeat does in its Watching phase (rule 11b; ruling R74). Its own short timers run on the interface clock. Written 2026-12-12: `design/gdd/hud.md`, rules 7 and 37. |
| 9 Hits, damage and defence | It depends on this | Hard, by its own document (added 2026-12-10; `design/gdd/hits-damage-and-defence.md`, rule 27). Shots fly on the world clock, the rest after a stagger is measured on it, and a strike issued while the world is not Running is refused. The index now lists it. |
| 8 Hero actions | Each depends on the other | It depends on this, hard, by its own document. The index lists it. Readiness and recovery run on the world clock; a use from a menu is priced under rule 14 (its rule 24); a remembered press is emptied when the world stops (its rule 26). This depends on it, soft, in the combat room only: the bare pause screen shows the draught rows of its rule 24a; without them the screen has resume and quit alone. Written: `design/gdd/hero-actions.md`, which names both halves. Decided 2026-12-12 after the second cross-document run (ruling R76). |
| 10 Conditions | It depends on this | Hard, by its own document. The index lists it. Every condition counts down on the world clock and holds while the world is stopped. Written: `design/gdd/conditions.md`. |
| 7 Heroes and party | This depends on it | Soft, for the stand-in Defeat in the combat room only, until 15 is written: Game flow hears "party down", and its "Try again", like the room's launch, asks for the building step of the first party (rule 11b; `design/gdd/heroes-and-party.md`, rules 10, 20 and 22, which names this document in return). No "restore party" is called. Without it Game flow works, but the combat room has no Defeat. Decided 2026-12-12 at the cross-document review (ruling R36); "Try again" builds the party anew since the second cross-document run (ruling R69). |

The world clock is used by every system in the game world. Each world
system's document says that it measures time by the world clock and names
Game flow as a dependency for it, and the index lists it. An earlier wording
here, that this was "an obligation on the named documents, not an extra
dependency", is withdrawn (decided 2026-12-12 when the cross-document
changes were applied, by the agent team; the owner may overrule): the
written documents already named Game flow as a hard dependency for the
clock, and the index must show what the documents say.

Of the systems above, 1, 2, 7, 8, 9, 10, 12, 13, 29, 30, 31 and 36 are
written, and each names Game flow in return. Input and bindings' pairing holds: its
States and Transitions (the live context) map a mode, or a phase of a mode, to
one context, and name Defeat's two phases (rule 2a here). The others are not
yet written.

## Tuning Knobs

All of these live in data. "Player" means the value is also an option the
player can change; "Design" means only the team changes it.

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|--------------|------------|-------------------|-------------------|
| `max_world_step` (Design) | 0.10 s | 0.05–0.20 s | After a hitch the world moves further in one frame; fast things may pass through thin ones and a short tell may be missed. | The world slows down sooner when the frame rate drops. Below one ordinary frame it would slow the world all the time. |
| `slow_max_duration` (Design) | 1.0 s | 0.1–3.0 s | A faulty request can hold the world slow for longer. | Long intended slow moments are cut short. |
| `resume_delay` (Design) | 0 s | 0–1.0 s | The player has time to get their hands back on the controls; closing a menu feels sluggish. | At 0 the world moves in the first frame the level in force is Running again (rule 15). |
| `max_stack_depth` (Design) | 6 | 4–10 | A runaway chain of screens is caught later. | A real chain of screens is refused. The deepest known today is 4: Exploring, Conversation, Service screen, and a Notice over it. |
| `loading_stall_time` (Design) | 30 s | 10–120 s | The player waits longer before being offered a way out. | The notice appears during loads that are merely slow. |
| `pause_on_focus_loss` (Player) | On | Off or on | Not a range. | Not a range. |
| `party_down_hold` (Design; combat room stand-in only, rule 11b) | 1.5 s | 0.5–4.0 s | The player watches the fallen party longer before the choices show; each retry of the room starts later. At 4.0 s it reads as the game having stopped. | The fall is hardly seen before the screen covers it, and the cues of the last fall (Combat presentation and feedback, rule 36) are cut short. |

Also data, though not single numbers: rule 11's table of modes, with each
mode's level, input context, "may be entered from" list, pause-menu flag and
priority.

Knobs that act on each other:

- `max_world_step` and world speed: the step limit is applied before the
  speed, so a hitch during a slow moment still loses time.
- `max_world_step` and Creature behaviour's `think_interval` (0.2 s, range
  0.1–0.5 s): `max_world_step` must stay at or under it. At run time a
  `think_interval` set below `max_world_step` is reported when the data is
  read and held to `max_world_step` (`design/gdd/creature-behaviour.md`,
  rule 3); that is the answer, not this note. As tuning advice only: if
  `think_interval` is meant to go below 0.20 s, lower `max_world_step` with
  it (ruling R35, 2026-12-12).
- `resume_delay` applies only when the level in force returns to Running. It
  does nothing when one stopped screen follows another.
- A mode's priority matters only when two requests arrive in one frame.

Not a knob: `max_play_step` (1.0 s) is fixed. It only guards play time against
the machine sleeping.

## Visual/Audio Requirements

Game flow draws nothing and plays nothing. The table lists its events that
need feedback and which system gives it.

| Event | Visual Feedback | Audio Feedback | Priority |
|-------|----------------|---------------|----------|
| The world stops under a screen | The world is seen held still behind the screen. The art bible rules out full opaque bands; behind a panel it is shown as it was, neither dimmed nor tinted, and a sheet hides it (Interface foundation, rule 10; `held_world_dim` 0). | World sounds are held; what music does is Sound playback and mix's and Music's choice | High |
| The world starts again | The mark is removed in the same frame the world moves | World sounds go on from where they were held | High |
| Loading | A screen that shows the game is working, with motion on the interface clock so a stall can be told from work | Not yet specified | High |
| Loading stalls or fails | A notice with the choices of rule 18 (Interface foundation) | A cue | High |
| The pause menu opens for a reason other than the player's own press | The reason is shown in words on the pause screen | A cue that is heard with the world stopped | High |
| A request is refused | Nothing from Game flow. The asking system decides whether the player should be told. | The same | Low |
| The world is slowed | Nothing from Game flow. The asking system owns the look of the moment. | World sound follows the world clock or not: Sound playback and mix's choice | Medium |

Nothing in this table is shown by colour alone.

## Game Feel

### Feel Reference

No particular game is named. The target: opening a screen in a fight feels
like pressing "hold" on a film, and closing it like pressing "play". The
picture does not lurch, nothing has crept forward, and the player's hands are
back in control at once. What it must not feel like: a menu that slides open
while the fight carries on for a few more frames, or a fight that stutters as
it starts again.

### Input Responsiveness

| Action | Max Input-to-Response Latency (ms) | Frame Budget (at 60fps) | Notes |
|--------|-----------------------------------|------------------------|-------|
| Any request that stops the world: press to the world holding still | 33 | 2 frames | The press is read in one frame and the change takes effect at the start of the next (rule 8). This is Game flow's own promise. |
| Press to the screen being visible | 100 | 6 frames | Shared with Interface foundation, which owns how a screen appears and confirms the figure: the screen is drawn whole on the frame its mode takes effect (`design/gdd/interface-foundation.md`, rule 20). The world is already stopped while the screen arrives. |
| Closing a screen to the world moving | 33 | 2 frames | With `resume_delay` at 0. |
| A lost controller or window to the world holding still | 33 | 2 frames | From the frame Input and bindings reports it. |

### Animation Feel Targets

None. Game flow has no animation.

### Impact Moments

| Impact Type | Duration (ms) | Effect Description | Configurable? |
|-------------|--------------|-------------------|---------------|
| Slowing or holding the world | Set by the system that asks; never more than 1000 | Game flow provides the means (rule 7). Combat presentation and feedback owns every use of it. | Yes, `slow_max_duration` |

### Weight and Responsiveness Profile

- **Weight**: none of its own.
- **Player control**: the player decides when the world stops, except for
  defeat, an entrance and a crossing, which the world decides.
- **Snap quality**: crisp. The world is either moving or held; there is no
  easing in or out of a stop.
- **Acceleration model**: none. The world clock starts and stops at full rate.
- **Failure texture**: if a screen does not open, it is because something more
  important happened in that frame, and the player sees that thing instead.

### Feel Acceptance Criteria

These are questions for a playtest, not automated tests.

- [ ] No tester reports being hurt, or seeing anything move, while a menu,
      the map or a conversation was open.
- [ ] No tester reports a lurch, a stutter or a lost press when a screen
      closes during a fight.
- [ ] Asked after each playtest session, no tester says they were unsure
      whether the game was paused.
- [ ] In no playtest session is a tester left on a screen with no way out
      and no owner ending it.

## UI Requirements

Game flow has no screen of its own. It needs these from the screens other
systems will own.

| Information | Display Location | Update Frequency | Condition |
|-------------|-----------------|-----------------|-----------|
| That the game is paused | Pause screen (system 35; a bare one for the combat room) | On entering Pause | Always while Pause is on top |
| Why it paused, when the player did not ask: "controller lost" or "window in the background" | Pause screen, or a notice on whatever screen is open | On the event | Until any device produces input, or the window has focus again |
| Resume; quit; later, options, load and quit to title | Pause screen | Not applicable | Resume is always first and is what "back" does |
| "Skip this scene" | Pause screen | Not applicable | Only when an Entrance is beneath the pause menu. What skipping does is system 39's rule. |
| That the party has fallen; "Try again" and "Quit" | A bare Defeat screen in the combat room (rule 11b), replaced by 15's | On entering Defeat's Menu phase | Until the player chooses |
| The draught rows, "Draught for <name>", with the draughts left and why a row is refused | The combat room's bare pause screen (Hero actions, rule 24a) | On entering Pause, and after each use | While Pause is on top in the combat room |
| That the game is loading, and that it is still working | Loading screen | Every frame, on the interface clock | During Loading |
| A stalled or failed load, with the choices of rule 18 | Loading screen | On the event | Until the player chooses |

Rules for those screens:

- Every one works on a controller alone and on keyboard and mouse alone.
- "Back" always leads out of a Menu or Conversation mode.
- A screen over a stopped world must make plain that the world is held.

## Cross-References

| This Document References | Target GDD | Specific Element Referenced | Nature |
|--------------------------|-----------|----------------------------|--------|
| Every mode names an input context | `design/gdd/input-and-bindings.md` | Rule 3, the list of contexts, and the first table of States and Transitions | Rule dependency |
| Entrance and Defeat's first phase need a context in which only the pause menu can be opened, where the mode allows it | `design/gdd/input-and-bindings.md` | A new context, Watching, added to that document together with this one | Rule dependency |
| A button held as a screen closes does not fire | `design/gdd/input-and-bindings.md` | Rule 17 | Rule dependency |
| A lost controller or window leads to Pause | `design/gdd/input-and-bindings.md` | Rule 18, its events | State trigger |
| Game flow reads the pause action | `design/gdd/input-and-bindings.md` | `open_system_menu` in rule 4 | Data dependency |
| Fights are real time; nothing is queued | `design/gdd/game-concept.md` | Pillar 4, and the line "NOT turn-based or pause-and-queue party combat" | Rule dependency |
| A stopped world is for the player's convenience | `design/gdd/game-concept.md` | Pillar 5, "usability always respects the player's time" | Rule dependency |
| Game flow defines modes that systems extend, with a pause rule for each | `design/gdd/systems-index.md` | "Contracts each design document must state", the Modes line | Rule dependency |
| A use from a menu costs that hero 2.0 s of hand, three uses at most; a remembered press is emptied when the world stops | `design/gdd/hero-actions.md` | Rules 24 and 26 | Ownership handoff |
| What a held world looks like behind a screen | `design/art/art-bible.md` | Section 7; the owner's "No full opaque bands" | Rule dependency |
| Performers of an entrance; what skipping does | 39 Staged entrances (not yet written) | Its staging rules | Ownership handoff |
| What defeat and rest do | 15 Rest shrines, defeat and return (not yet written) | Its Defeat and Rest modes | Ownership handoff |
| When saving is allowed; what closing writes | 27 Save and load (not yet written) | Its rules | Ownership handoff |
| Whether a crossing needs a load | 3 World structure and area loading (not yet written) | Its open decision | Rule dependency |
| World sounds when the world stops | `design/gdd/sound-playback-and-mix.md` | Rules 6 to 9 | Ownership handoff |
| A mode or a phase maps to one context; Defeat is Watching, then Menu | `design/gdd/input-and-bindings.md` | States and Transitions: a mode, or a phase of a mode, maps to one context, and Defeat's two phases are named (rule 2a) | Rule dependency |
| "Party down" starts the stand-in Defeat; "Try again", like the room's launch, builds the first party anew (ruling R69) | `design/gdd/heroes-and-party.md` | Rules 10, 20 and 22 | State trigger |
| The draught rows on the combat room's bare pause screen | `design/gdd/hero-actions.md` | Rule 24a | Ownership handoff |
| The any-input notice Game flow raises for "controller lost" | `design/gdd/interface-foundation.md` | Rule 24 | Rule dependency |
| `max_world_step` stays at or under `think_interval`; a lower `think_interval` is held to `max_world_step` | `design/gdd/creature-behaviour.md` | Rule 3; Tuning Knobs, `think_interval` and the `max_world_step` row | Data dependency |
| Requests to slow the world | `design/gdd/combat-presentation-and-feedback.md` | Its rule 48: a hero's fall (0.25 for 0.40 s), the death of a creature that mattered (0.35 for 0.30 s) and a telling blow on an open creature (0.50 for 0.10 s); formula 8 | Data dependency |
| The stand-in Defeat asks for the four plates in its Watching phase | `design/gdd/hud.md` | Rule 7: a mode's owner may ask for the plates in a staged mode (ruling R74) | State trigger |
| The notices of rules 17 and 18 and the combat room's bare screens are drawn with the interface kit | `design/gdd/interface-foundation.md` | Rules 10 and 24 (ruling R76) | Rule dependency |

## Acceptance Criteria

Each criterion names the kind of proof it needs. **Logic** is an automated
test with made-up modes, requests and frame times. **Integration** needs Game
flow and another system running together, or a real device. "Test mode" means
a mode added only for the test. Times are checked to within 0.0001 s unless a
criterion says otherwise.

**Rules**

- [ ] **AC-01** (rules 1 and 3, Logic) **GIVEN** Exploring with a test
  Conversation mode on top and a test Service mode on top of that, **WHEN**
  Service is left, **THEN** Conversation is on top. **WHEN** Conversation is
  left, **THEN** Exploring is on top. In every frame exactly one mode is on
  top.
- [ ] **AC-02** (rules 2 and 12, Logic) **GIVEN** a test mode added with no
  pause level, and another with the input context "Flying", **WHEN** start-up
  finishes, **THEN** neither is added, a report names each mode and the fault,
  and a request to enter either is refused.
- [ ] **AC-03** (rules 3 and 10, Logic) **GIVEN** Exploring, a test overlay T
  that may be entered from Exploring and allows the pause menu, and Pause on
  top of T, **WHEN** Loading is asked for from Pause, **THEN** on the next
  frame the stack holds Loading alone, and Pause's owner and then T's owner
  were each told "closed from outside", in that order, exactly once. **GIVEN** Pause
  is on the stack, **WHEN** Pause is asked for again, **THEN** it is refused.
  **GIVEN** `max_stack_depth` 4 and four modes on the stack, **WHEN** a fifth
  is asked for, **THEN** it is refused.
- [ ] **AC-04** (rule 4 and formula 1, Logic) **GIVEN** Exploring alone,
  **THEN** the level in force is Running. **WHEN** a Staged test mode is
  entered, **THEN** Staged. **WHEN** Pause is entered over it, **THEN**
  Stopped. **WHEN** Pause is left, **THEN** Staged. **WHEN** the Staged mode is
  left, **THEN** Running.
- [ ] **AC-05** (rule 5, Logic) **GIVEN** the level in force is Staged for 2 s
  of frames, **THEN** the world clock moved 0 s and the stage and interface
  clocks 2 s each. **GIVEN** Stopped for 2 s, **THEN** the world and stage
  clocks moved 0 s and the interface clock 2 s.
- [ ] **AC-06** (rule 5, Integration) **GIVEN** the combat room with a creature
  part-way through an attack, a hero part-way to ready, a condition counting
  down and something in flight, **WHEN** the pause menu is held open for 10 s
  and closed, **THEN** in the last frame before the world starts again each of
  those four values equals its value in the first frame the world was stopped.
  Evidence: the logged values and a screenshot of each of the two frames. This
  test is repeated for every world system as it is built.
- [ ] **AC-07** (rule 6 and formula 2, Logic) **GIVEN** `max_world_step`
  0.10 s, full speed and a running world, **WHEN** frame_time is 0.0167, 0.75
  and 0, **THEN** world_step is 0.0167, 0.10 and 0. **GIVEN** a stopped world,
  **THEN** it is 0. **GIVEN** world speed 0.2 and frame_time 0.0167, **THEN**
  it is 0.0033. **GIVEN** ten frames of 0.2 s each, **THEN** the world clock
  moves 1.0 s while the interface clock moves 2.0 s.
- [ ] **AC-08** (rule 7 and formula 3, Logic) **GIVEN** requests for speed 0.2
  for 0.08 s and speed 0.5 for 0.30 s made in one frame, **THEN** world speed
  is 0.2 at 0.05 s, 0.5 at 0.20 s and 1 at 0.35 s. **GIVEN** a request for
  speed 1.5, **THEN** it counts as 1; for -1, as 0. **GIVEN** a request for
  60 s, **THEN** it ends at 1.0 s.
- [ ] **AC-09** (rule 8, Logic) **GIVEN** Exploring, **WHEN** a test overlay
  that may be entered from Exploring is asked for in frame N, **THEN** the
  answer in frame N is yes, Exploring is still on top in frame N, the overlay
  is on top in frame N+1, and the world clock does not move in frame N+1 if
  the overlay is Stopped. **GIVEN** a test Conversation mode on top, **WHEN**
  an overlay that may be entered only from Exploring is asked for, **THEN** it
  is refused with that reason and nothing has changed in frame N+1.
- [ ] **AC-10** (rules 8, 8a and 9, Logic) **GIVEN** Exploring, **WHEN** test
  modes of priority 90 and then 30 are asked for in frame N, **THEN** the 90's
  asker is told yes and the 30's asker is told no, "lower priority", both in
  frame N. **WHEN** they are asked for as 30 then 90, **THEN** in frame N the
  30's asker is told yes and then "displaced", the 90's asker is told yes, and
  each asker gets exactly one answer. In both orders the 90 is on top in frame
  N+1. **GIVEN** two of priority 30, **THEN** the one asked first is entered.
  **GIVEN** Exploring, **WHEN** Notice (95) and Defeat (90) are asked for in
  frame N, **THEN** Notice is on top in N+1 and Defeat's asker was told
  "held"; **WHEN** Notice is left in frame M, **THEN** Defeat is on top in
  frame M+1, the level in force was never Running from N+1 to M+1, and the
  world clock did not move. **GIVEN** the same held Defeat and a test base
  mode that may be entered from Notice, **WHEN** that base mode is entered
  in frame M, **THEN** Exploring and Notice are closed from outside, and
  Defeat is not on top in M+1 or in any later frame (rule 8a: a change of
  base mode drops a held Defeat).
- [ ] **AC-11** (rule 10, Logic) **GIVEN** Exploring, a test Conversation and a
  test Service mode stacked in that order, **WHEN** Conversation's owner asks
  to leave Conversation, **THEN** it is refused. **WHEN** any system other
  than Service's owner asks to leave Service, **THEN** it is refused.
- [ ] **AC-12** (rule 11, Logic) **GIVEN** the combat room's mode data,
  **WHEN** it is listed, **THEN** it holds exactly six modes, Boot, Loading,
  Exploring, Pause, Defeat and Notice (ruling R60), and each carries exactly
  the values in rule 11's table, Defeat its two phases and priority 90 and
  Notice priority 95.
- [ ] **AC-13** (rule 13, Integration) **GIVEN** the combat room, **WHEN** a
  creature notices the party, attacks and is defeated, **THEN** Exploring is
  on top throughout and no announcement is made.
- [ ] **AC-14** (rule 14, Integration) **GIVEN** the pause menu is open during
  a fight, **WHEN** the player presses the inputs bound to `attack` and
  `quick_spell` several times and then resumes without touching them again,
  **THEN** no hero acts.
- [ ] **AC-15** (rule 15, Logic) **GIVEN** Pause over Exploring and
  `resume_delay` 0, **WHEN** the leave of Pause is asked for in frame N,
  **THEN** frame N+1 is the first at Running (frame R) and the world clock
  moves in it by no more than `max_world_step`. **GIVEN** `resume_delay`
  0.5 s and frames of 0.1 s, **THEN** the world clock moves 0 in frames R to
  R+4 and first moves in frame R+5, the first frame whose start is 0.5 s of
  interface time after the start of frame R.
- [ ] **AC-16** (rule 16, Integration) **GIVEN** Exploring, **WHEN**
  `open_system_menu` is pressed, **THEN** in the next frame Pause is on top,
  the input context is Menu and the level in force is Stopped. **GIVEN** a
  test overlay in the Menu context that does not allow the pause menu,
  **WHEN** Esc is pressed, **THEN** Pause is not entered.
- [ ] **AC-17** (rule 17, controller, Integration) **GIVEN** Exploring on a
  controller, **WHEN** the controller disconnects, **THEN** within two frames
  Pause is on top with the reason "controller lost" and the world clock has
  stopped. **GIVEN** a test Menu overlay on top, **WHEN** the controller
  disconnects, **THEN** no mode changes and the reason is announced once.
- [ ] **AC-18** (rule 17, focus, Integration) **GIVEN** Exploring with
  `pause_on_focus_loss` on, **WHEN** the window loses focus, **THEN** within
  two frames Pause is on top with the reason "window in the background".
  **WHEN** focus returns, **THEN** Pause is still on top. **GIVEN** the option
  off, **THEN** Exploring stays on top and the world clock keeps moving.
- [ ] **AC-19** (rule 17, remembered, Logic) **GIVEN** Loading is on top and
  the controller is reported lost, **WHEN** Loading ends into Exploring and no
  device has produced input, **THEN** Pause is on top within two frames of
  Exploring beginning. **GIVEN** a key was pressed before Loading ended,
  **THEN** Pause is not entered.
- [ ] **AC-20** (rule 18 and formula 5, Logic) **GIVEN** a Loading task that
  reports failure and a Title mode, **THEN** Title is on top with a message.
  **GIVEN** no Title mode, **THEN** a message offers to try again or quit.
  **GIVEN** a task that reports nothing, **THEN** the notice appears at 30 s
  and not at 29 s; after "keep waiting" it appears again 30 s later.
  **GIVEN** no tasks, **THEN** Loading ends on the next frame.
- [ ] **AC-21** (rule 19, Integration) **GIVEN** each of Boot, Loading,
  Exploring and Pause in turn, **WHEN** the window is asked to close,
  **THEN** the game begins closing in that frame and no mode refuses.
- [ ] **AC-22** (rule 20, Logic) **GIVEN** a listener and Exploring, **WHEN**
  Pause is entered, **THEN** the listener receives, in order: "Pause entered
  on top", "level in force: Stopped", and "on top: Pause, context Menu,
  reason: asked by the player". Each arrives once.
- [ ] **AC-23** (rule 21 and formula 4, Logic) **GIVEN** 100 frames of
  0.0167 s at Running, 100 at Staged and 100 at Stopped, **THEN** play time
  rose by 3.34 s. **GIVEN** one frame of 28,800 s at Running, **THEN** it rose
  by 1.0 s.

**Edge cases that could ship broken**

- [ ] **AC-24** (pause over an entrance, Logic) **GIVEN** Exploring with a
  Staged test mode on top and a performer moving on the stage clock, **WHEN**
  Pause is held for 5 s, **THEN** the stage clock and the performer do not
  move; when Pause is left they go on from the same point.
- [ ] **AC-25** (slow request while stopped, Logic) **GIVEN** a stopped world,
  **WHEN** a request for speed 0.2 for 0.5 s is made and the world starts
  again 1 s later, **THEN** world speed is 1.
- [ ] **AC-26** (empty stack, Logic) **GIVEN** a fault that leaves the stack
  empty, **THEN** the level in force is Stopped.
- [ ] **AC-27** (stopping is prompt, Logic) **GIVEN** Exploring, **WHEN** a
  Stopped mode is accepted in frame N, **THEN** the world clock moves in frame
  N and by 0 in every frame from N+1 until that mode is left.

**Working with other systems**

- [ ] **AC-28** (with Input and bindings, Integration) **GIVEN** Exploring
  with the right trigger held, **WHEN** Pause is entered, **THEN** in the
  frame the stack changes the input context is Menu and `attack` reports
  "cancelled" once. **WHEN** Pause is left with the trigger still held,
  **THEN** `attack` does not fire until the trigger is let go and pulled
  again.
- [ ] **AC-29** (with Input and bindings, Integration) **GIVEN** a Staged test
  mode in the Watching context on top, whose row allows the pause menu over
  it, **WHEN** the inputs bound to `attack`,
  `move` and `use` are pressed, **THEN** none fires. **WHEN**
  `open_system_menu` is pressed, **THEN** Pause is entered.

**Cost and data**

- [ ] **AC-30** (Logic) **GIVEN** 1,000 frames with a change of mode every
  tenth frame, **THEN** Game flow makes exactly one set of rule 20
  announcements in each of the 100 frames after a change and none in the
  other 900, and the number of objects it holds after frame 1,000 equals the
  number after frame 10: it keeps nothing new per frame. The time this takes
  is AC-34.
- [ ] **AC-31** (Logic) **GIVEN** `max_world_step` is changed to 0.05 s in the
  data with no change to code, **WHEN** a frame takes 0.75 s, **THEN**
  world_step is 0.05 s.
- [ ] **AC-32** (rule 8, the swap, Logic) **GIVEN** Exploring with a Stopped
  test overlay A on top, and a second Stopped test overlay B that may be
  entered from Exploring, **WHEN** the system that entered A asks to swap it
  for B, **THEN** on the next frame the stack is Exploring then B, the level in
  force was Stopped on every frame, and the world clock moved 0 s. A listener
  receives one announcement of a mode replaced on top, naming A as left and B
  as entered, and no announcement of the level in force (rule 20). **GIVEN** B
  may be entered only from Title, **THEN** the swap is refused and A is still
  on top.
- [ ] **AC-33** (rule 11, Notice, Logic) **GIVEN** Loading on the stack,
  **WHEN** Notice is entered, **THEN** the input context announced is Menu and
  the level in force is Stopped. **WHEN** Notice is left, **THEN** the context
  announced is Blocked again.
- [ ] **AC-34** (time budget, ADVISORY until the reference machine is named in
  the Milestone 1 architecture record (performance budget)) **GIVEN** AC-30's
  1,000 frames at the target of 60 frames a second, **THEN** Game flow's own
  work averages under 0.05 ms a frame.
- [ ] **AC-35** (rules 2a and 20, Defeat's phases, Logic) **GIVEN** Exploring,
  **WHEN** Defeat is entered, **THEN** the announcement names phase Watching
  and context Watching, and `open_system_menu` does not enter Pause. **WHEN**
  its owner asks for the next phase in frame N, **THEN** in frame N+1 "phase
  changed" is announced once with phase Menu and context Menu, the stack is
  unchanged and no level change is announced.
- [ ] **AC-36** (rule 18, giving up and trying again, Logic) **GIVEN** a
  stalled Loading and a Title mode, **WHEN** the player gives up, **THEN**
  Title is on top on the next frame. **GIVEN** no Title mode, **WHEN** the
  player gives up, **THEN** the offer to try again or quit is shown as a
  Notice over Loading; "try again" leaves the Notice, Loading is still the
  base mode with no other change to the stack, and its tasks start again from
  the first; "quit" closes the game.
- [ ] **AC-37** (rule 17, Logic) **GIVEN** Exploring, **WHEN** the controller
  is lost and the window loses focus in the same frame, **THEN** Pause is
  entered once and the announcement gives both reasons. **GIVEN** a test Menu
  overlay that does not allow the pause menu, **WHEN** the window loses focus,
  **THEN** no mode changes and "window in the background" is announced once;
  **WHEN** the overlay is left and focus has not returned, **THEN** Pause is
  on top within two frames.
- [ ] **AC-38** (rule 8, one change a frame, Logic) **GIVEN** Exploring with a
  Stopped test overlay A on top, **WHEN** in frame N A's owner asks to swap A
  for a test overlay B of priority 40 and another system asks for a test
  overlay C of priority 30, **THEN** the C's asker is told no, "lower
  priority", in frame N, and in frame N+1 the stack is Exploring then B and
  nothing else changed.
- [ ] **AC-39** (rule 11's notes, a crossing that loads, Logic) **GIVEN**
  Exploring with a test Crossing on top, **WHEN** Loading is asked for with
  one task, **THEN** it is accepted, and when the task is done Exploring alone
  is on the stack.
- [ ] **AC-40** (rule 11b, the stand-in Defeat, Integration, with Heroes and
  party) **GIVEN** the combat room in Exploring with three heroes Down and
  `party_down_hold` 1.5 s, **WHEN** the fourth goes Down in frame N,
  **THEN** "party down" is announced at the end of N, and in frame N+1
  Defeat is on top in phase Watching, the level in force is Staged, the
  reason is "asked by its owner", and the world clock moves 0 s from N+1
  on. **WHEN** 1.4 s of stage clock have passed, **THEN** the phase is
  still Watching; **WHEN** 1.5 s have passed, **THEN** "phase changed" is
  announced once with phase Menu and context Menu, and the screen shows
  "Try again" with focus and "Quit". **WHEN** "Try again" is chosen,
  **THEN** on the next frame the stack holds Loading alone, its first task
  builds the party (Heroes and party's rule 20) and the room's tasks follow
  it, and when its tasks are done Exploring is on top, every hero's health
  and mana equal their limits, "restore party" was never called and no
  "hero raised" was announced (ruling R69). **GIVEN** the Menu phase, **WHEN** "Quit" is chosen,
  **THEN** the game begins closing in that frame. **GIVEN** a Stopped test
  overlay entered over Defeat 0.5 s into Watching and left 2 s later,
  **THEN** the Menu phase begins 1.0 s of stage clock after it was left.
- [ ] **AC-41** (rule 17, the "controller lost" notice, Integration, with
  Interface foundation) **GIVEN** Exploring on a controller, **WHEN** the
  controller disconnects, **THEN** Pause is on top with the reason
  "controller lost", and Game flow asks for an any-input notice, which is
  on top of Pause within three frames of the loss. **WHEN** a key on the
  keyboard is pressed, **THEN** the notice is left, Pause is on top, and
  nothing else happens.
- [ ] **AC-42** (rule 11b, an attempt starts as the first did, Integration,
  with Heroes and party and Hero actions) **GIVEN** the combat room after
  its launch, **WHEN** the order of Loading's tasks is logged, **THEN** the
  party is built before the room is loaded and its creatures made. **GIVEN**
  a party that fell with two draughts used and one hero staggered, **WHEN**
  "Try again" is chosen and Loading ends, **THEN** the same tasks ran in the
  same order, in the first frame of Exploring every hand is Ready, every
  hero has full health and mana, no hero has a modifier but those the
  building step adds, the draughts left are `room_draughts` (2), and no
  rise cue or rise line was asked for during Loading (ruling R69).
- [ ] **AC-43** (rule 11b, the plates in Watching, UI, with the HUD)
  **GIVEN** the combat room, **WHEN** the fourth hero goes Down and the
  stand-in Defeat is in its Watching phase, **THEN** a retained screenshot
  taken 0.1 s into Watching and one taken on its last frame (one frame
  before `party_down_hold` has passed, whatever the knob is set to) each
  show the HUD's four plates in their Down shape over the still world
  (ruling R74). **WHEN** the Menu phase begins, **THEN** a retained
  screenshot of its first frame shows the bare Defeat screen with "Try
  again" and "Quit" over the still world, and no plates, since the stand-in
  asks for them only in Watching (the HUD's rule 7, row 2).

**Not covered by a criterion, and why**

- That every world system uses the world clock can only be shown system by
  system. AC-06 is the test, run again as each is built.
- That "back" always leads out of another system's screen is a rule on that
  system's document.
- Whether the pinned engine can do what rules 5, 6 and 18 describe has not been
  checked (Open Questions).
- "Feels right" is under Game Feel, for a playtest.

## Open Questions

The project has no dates, so each deadline is the piece of work that needs the
answer.

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| Can the pinned engine hold the world still while the interface runs, keep three clocks, hold and release sounds, and load in the background while reporting progress? NOT SOURCEABLE: `docs/engine-reference/godot/modules/` has no page for this domain, so feasibility was not checked. Rules 5, 6 and 18 assume yes. | Technical director, in an architecture decision record | Before the first story for this system | Open |
| Does using an item or changing equipment from a menu during a fight cost that hero their next act? The owner was told it would when choosing that the world freezes. | 8 Hero actions and 22 Items, equipment and inventory | When each is designed | Closed in part 2026-12-12 by Hero actions, rule 24: each use adds 2.0 s to that hero's recovery when the world runs again, and a use is refused once more than 4.0 s is owed. Which uses are charged is 22's |
| What does a held world look like behind a screen: dimmed, tinted or unchanged? | Owner and art director | On the first interface mock-up | Answered as a proposal 2026-12-12: unchanged behind a panel, and hidden by a sheet (`design/gdd/interface-foundation.md`, rule 10). The owner has not seen it. |
| Is `resume_delay` of 0 right, or should a fight take a moment to start again? | Owner | In the combat room | Open |
| What are an entrance's performers, what does skipping do, and can an entrance begin while creatures are attacking? | 39 Staged entrances | When it is designed | Open |
| What happens in Defeat, which base mode follows it, and should the pause menu open over it? | 15 Rest shrines, defeat and return | When it is designed | Open for 15. In the combat room a stand-in answers it until then (rule 11b) |
| Is a crossing seamless? If so there is no Crossing mode. | 3 World structure and area loading | When it is designed | Open. If it is not, the route is Crossing then Loading (rule 11's notes) |
| When may the game be saved, what is written when the window closes, and is play time shown? | 27 Save and load | When it is designed | Open |
| What do world sounds and music do when the world stops, and does world sound follow a slowed clock? | 36 Sound playback and mix and 37 Music and signature sounds | When each is designed | Answered for sound by `design/gdd/sound-playback-and-mix.md`, 2026-12-08: world sounds are held and go on from the same place (its rule 6), music goes on and is lowered (rule 9), and sound does not follow a slowed clock (rule 8), except the sounds of running wind-ups, a creature's or a hero's (Combat presentation and feedback, rule 11), which follow the world clock so the crest lands on the release (ruled 2026-12-12; Sound's rule 8 gains that exception). What music plays is still open for 37. |
| Should a system be limited in how often it may slow the world? A system asking every frame could hold it slow. | 31 Combat presentation and feedback | When it is designed | Answered 2026-12-12 by 31's rule 48: 31 limits itself. No slowed moment begins within `slow_gap`, 3 s, of the end of the last, a hero's fall apart, so at most 9% of play can be slowed (its formula 8). Game flow adds no limit of its own |
| Do Hero menus, Map and service screens ask Game flow directly or through Interface foundation? Can the player go from Hero menus to the Map without returning to Exploring? | 29, 32 and 33 | When each is designed | First part resolved 2026-12-12: through Interface foundation (its rule 19). Second part open: the swap of rule 8 makes it possible; whether the two screens offer it is for 32 and 33. |
| Can a conversation begin while a creature is attacking the party? | 38 People and conversation | When it is designed | Open |
| The systems index puts Game flow in the Foundation layer, "no dependencies". It now depends on Input and bindings. Should its layer change? The design order is not affected. | Technical director, at the next `/map-systems` pass | Before `/gate-check` for systems design | Answered 2026-12-12 by the mapping pass: yes, Core, for its hard dependency on 1 Input and bindings (ruling R91) |
| `loading_stall_time` has no measured basis. | Whoever builds loading | When areas and saved games exist | Open |
| When is a request answered if a higher one comes later in the frame? | Game flow | Revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: every answer is given in its frame; a later higher request "displaces" an accepted one, as a separate event (rules 8 and 9; States table 4) |
| What happens to Defeat that loses to a Notice? | Game flow | Revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: it is held and entered in the change that next leaves Exploring on top (rule 8a); Notice keeps priority 95 |
| How does Defeat have two input contexts? | Game flow | Revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: Defeat is one mode with two phases, Watching then Menu, changed when system 15 asks (rule 2a); the pause menu stays No |
| What is `max_world_step`'s safe range? | Game flow | Revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: 0.05 to 0.20 s, at or under `think_interval` (formula 2, Tuning Knobs) |
| How does a crossing that needs a load reach Loading? | Game flow | Revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: Loading may be entered from Crossing and ends into Exploring (rule 11's notes); giving up a stalled load is treated as a failure (rule 18) |
| What does rule 13 forbid? | Game flow | Revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: a mode whose entry reads whether a creature is aware of the party; Defeat and Entrance are outside it |
| From which frame is `resume_delay` counted? | Game flow | Revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: from the start of the first frame at Running (rule 15, AC-15) |
| Which reasons does Game flow give? | Game flow | Revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: the list of rule 11a |
| How is Game flow's cost tested with no reference machine? | Game flow | Revision | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: AC-30 counts announcements and kept objects; the 0.05 ms budget is AC-34, advisory until the reference machine is named |
| What happens when the party falls in the combat room? | Coordinating agent | At the cross-document review | Decided 2026-12-12 at the cross-document review (ruling R36): Game flow adds Defeat there as a stand-in (rule 11b), Watching for `party_down_hold` (1.5 s) on the stage clock, then a bare screen with "Try again" (Loading with the room's tasks and "restore party") and "Quit". Removed when 15 adds its own Defeat. Stands until the owner overrules it |
| How is a fallen hero raised in the combat room? | Coordinating agent | At the cross-document review | Decided 2026-12-12 at the cross-document review (ruling R37): by the draught rows of Hero actions' rule 24a on the bare pause screen (rule 11's notes). Stands until the owner overrules it |
| What does Game flow do when `think_interval` is set below `max_world_step`? | Coordinating agent | At the cross-document review | Decided 2026-12-12 at the cross-document review (ruling R35): nothing; Creature behaviour's rule 3 holds it to `max_world_step` at run time. Lowering `max_world_step` is tuning advice only (Tuning Knobs). Stands until the owner overrules it |
| Why is `slow_max_duration` 1.0 s? | Coordinating agent | At the cross-document review | Decided 2026-12-12 at the cross-document review (ruling R41): the reason now cites Combat presentation and feedback's three slowed moments, 0.40, 0.30 and 0.10 s (formula 3). No rule changed. Stands until the owner overrules it |
| Who raises the "controller lost" notice? | Coordinating agent | At the cross-document review | Decided 2026-12-12 at the cross-document review (ruling R42): Game flow, when it enters Pause for that reason (rule 17, AC-41). Stands until the owner overrules it |
| Which modes does the combat room have? | Coordinating agent | After the second review | Decided 2026-12-12 after the second review (ruling R60): six, Boot, Loading, Exploring, Pause, Defeat (the stand-in) and Notice, which Interface foundation adds at start-up (its rule 24). The "controller lost" notice, the stall notice and the offer after a failed load are Notices (rules 11, 11b and 18; AC-12, AC-36). Stands until the owner overrules it |
| What do the tasks of "Try again" do to the party? | Coordinating agent | After the second cross-document run | Decided 2026-12-12 after the second cross-document run (ruling R69): "Try again" calls no "restore party". Its Loading tasks are the combat room's launch tasks in the same order: build the party as at launch (Heroes and party's building step, with the first party of its rule 22), then load the room and make its creatures. Every attempt starts as the first did: every hand Ready, full health and mana, no modifier, no stagger rest, no steadied time, draughts back to `room_draughts`, and no "hero raised" (rule 11b; AC-40, AC-42). This replaces the "restore party" of the R36 row above. Stands until the owner overrules it |
| What shows while the stand-in Defeat is in its Watching phase? | Coordinating agent | After the second cross-document run | Decided 2026-12-12 after the second cross-document run (ruling R74): the stand-in asks the HUD for its plates, as the HUD's rule 7 allows a mode's owner to ask, so the four Down plates show for the whole of `party_down_hold` (rule 11b; AC-43). Stands until the owner overrules it |
| Which written systems does Game flow itself depend on? | Coordinating agent | After the second cross-document run | Decided 2026-12-12 after the second cross-document run (ruling R76): besides 1 Input and bindings (hard) and 7 Heroes and party (soft, combat room), softly on 29 Interface foundation, whose kit draws the notices of rules 17 and 18 and the combat room's bare screens, and softly on 8 Hero actions in the combat room only, for the draught rows of its rule 24a (Dependencies). Stands until the owner overrules it |
