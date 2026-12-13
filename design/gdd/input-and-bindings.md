# Input and Bindings

> **Status**: Approved
> **Author**: project owner + agents
> **Last Updated**: 2026-12-12
> **Last Verified**: 2026-12-08
> **Implements Pillar**: Pillar 4: Free Feet, Four Committed Hands
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) 2026-12-08. The owner chose to leave both concerns as open questions. The check was run by the authoring agent against the pillars, as the design skill requires; no separate reviewer has read this document. Concerns: (1) Detailed Design, rule 3: Menu and Conversation carry no `move` or `look`, which works against Pillar 4 if the world keeps running in those modes; (2) Detailed Design, rule 5: the controller has no direct way to pick a hero while the keyboard has four, which bears on the concept's controller test. Both are in Open Questions. Concern (1) was settled later the same day: the owner chose that the world freezes in menus and conversations (`design/gdd/game-flow.md`).

## Summary

Input and bindings turns what the player does on a keyboard, a mouse or a
controller into named actions that every other system reads, so anything can
be rebound and every prompt shows the right button. For the player it means
moving, looking and committing an act at the same moment, on either device,
without a press ever being lost. It is designed first because Pillar 4 and the
concept's test that the controller plays as well as mouse and keyboard both
rest on it.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `None hard; soft on 6 Game flow, 7 Heroes and party and 29 Interface foundation`

## Overview

Input and bindings turns what the player's hands do on a keyboard, a mouse or a
controller into named actions, such as "attack" or "move", that every other
system reads. No other system reads a key, a button or a stick directly. That
single rule is what lets the player rebind anything, lets every on-screen prompt
show the right button, and lets the controller and the mouse and keyboard be
equals.

The system owns six things:

- **The list of actions** the game understands, grouped into contexts such as
  exploring, menu, conversation and text entry.
- **Default bindings** for both devices, and the rules for changing them.
- **Shaping of analog input**: stick dead zones and response curves, trigger
  thresholds, look sensitivity and inversion.
- **The active device**: which of the two the player is using right now, so
  prompts can follow.
- **The live context**: which set of actions is being listened for.
- **The mouse pointer's capture**: hidden while the mouse looks, free in menus
  and while a key is held.

It does not own what an action does. Attack and quick spell act through "the
hero who is up" (the owner's decision, 2026-12-08), but the rule for who is up
belongs to Hero actions. Turn speed belongs to Party movement and camera,
drawing a prompt to Interface foundation, and storing the player's bindings to
Settings.

The game needs this system first because Pillar 4, "Free Feet, Four Committed
Hands", asks one player to move, look and commit acts at the same moment, and
the concept's go/no-go requires that "the controller scores about as well as
mouse and keyboard". Without one shared input layer each system would read
devices its own way, and neither rebinding nor that parity could be promised.

Alternative considered: letting each system read devices itself and adding
rebinding later. Rejected, because the concept requires "rebindable input
treating keyboard and mouse and controller equally" from the start, and
retrofitting it touches every system.

## Player Fantasy

The player does not engage with this system; they feel what it makes possible.
The fantasy is indirect, and it is that **the controls disappear**.

The moment: the party is backing away from a pack, the view swings to keep the
biggest creature in sight, and a hero's blow lands on the beat the player meant
it to. At no point does the player think about the device in their hands. Pillar
4 promises that "the party moves as one body and can always reposition"; that
promise is kept or broken here, in whether a press is ever dropped, delayed or
sent to the wrong place.

A supporting line: **two fingers command four people**. Attack, attack, quick
spell, in rhythm, as heroes come up one after another against an enemy's tell.
Pillar 4 again: "each hero's attack or spell is a separate, committed, timeable
act with a price if mistimed". A price for mistiming is only fair if the press
itself is exact.

What this asks of the design:

- No input is ever lost while others are held.
- Mouse and keyboard and the controller are equals; neither is the "real" way
  to play.
- The player is never unsure which mode the game is in or which device it
  thinks they are using.
- Anything the player dislikes about the layout, they can change, and every
  prompt on screen changes with it. Pillar 5 says "usability always respects
  the player's time".

Alternatives considered: leading with the two-fingers rhythm, or with rebinding
("my hands, my layout"). The first is the fantasy of Hero actions more than of
this system; the second is a feature, not a feeling. The owner was asked to
choose and found the question unclear, so the recommended framing was written;
it changes no rule and can be replaced.

## Detailed Design

### Core Rules

Owner decisions this section carries (2026-12-08, verbatim):

- "Attacking or using a spell switches to the next ready character. I say attack
  and quick spell are the right shoulder Buttons."
- On which shoulder button: "We can also do right trigger attack left trigger
  spell. Doenst make a difference". The owner left the choice open; this
  document uses right trigger for attack and left trigger for quick spell.
- A ready hero can be stepped to or picked, "but unready Heroes can't be picked
  that way".
- Mouse and keyboard: "Mouse always looks".

**1. Devices.** The game supports two kinds of device: keyboard and mouse, and
a controller. There is no touch input. There is one player. Any number of
devices may be connected and all of them work at all times.

**2. Actions, not keys.** Every system reads named actions and never a key,
button or stick. An action is one of two kinds:

- A **button** action reports pressed, held and released, with the time of the
  press.
- An **axis pair** reports a two-dimensional value: `move` and `look`.

**3. Contexts.** Every action has a set of one or more contexts (rule 4) and
one set of slots for each device (rule 6), shared by all its contexts. So
`confirm` in Menu and `confirm` in Conversation are one action with one set of
bindings, and rebinding it changes it in every context it has. Exactly one
context is live at a time and only the actions whose set holds it fire. The
contexts are Exploring (which includes fighting), Menu, Conversation, Text entry, Capture (rule 8),
Watching, in which only the pause menu can be opened (a staged entrance, for
example), and only where the mode allows it, and Blocked, in which no action fires (a loading screen, for
example). States and Transitions says how one follows another. Watching was
added on 2026-12-08 with `design/gdd/game-flow.md`, which needs it. In
Watching, `open_system_menu` fires and is delivered to Game flow in every
Watching phase, but it opens the pause menu only where the mode states that
the pause menu may open (Game flow, rule 11). In Defeat's Watching phase the
mode does not allow it, so Game flow refuses it there and the press changes
nothing.

**4. The actions.** "Provisional" means the system that reads the action is not
designed yet and may rename or remove it.

| Context | Action | Kind | Read by | Standing |
|---|---|---|---|---|
| Exploring | `move` | Axis pair | Party movement and camera | Decided |
| Exploring | `look` | Axis pair | Party movement and camera | Decided |
| Exploring | `walk_slowly` | Button, held | Party movement and camera (its rule 7) | Decided with Party movement and camera |
| Exploring | `attack` | Button | Hero actions | Owner's decision |
| Exploring | `quick_spell` | Button | Hero actions | Owner's decision |
| Exploring | `hero_previous`, `hero_next` | Button | Hero actions | Owner's decision |
| Exploring | `hero_pick_1` to `hero_pick_4` | Button | Hero actions | Owner's decision |
| Exploring | `use` | Button | Interaction | Provisional |
| Exploring | `free_pointer` | Button, held | This system (rule 10) | Owner's decision |
| Exploring | `open_hero_menus` | Button | Hero menus | Provisional |
| Exploring | `open_map` | Button | Map | Provisional |
| Exploring, Watching | `open_system_menu` | Button | Game flow | Decided with Game flow |
| Menu, Conversation | `navigate` | Four directions, repeating (rule 12) | Interface foundation | Provisional |
| Menu, Conversation | `confirm`, `back` | Button | Interface foundation | Provisional |
| Menu | `tab_previous`, `tab_next` | Button | Interface foundation | Provisional |
| Menu | `shown_hero_previous`, `shown_hero_next` | Button | Hero menus | Provisional |
| Menu | `secondary` | Button | Interface foundation | Provisional |
| Menu | `scroll` | Axis pair | Interface foundation | Provisional |
| Text entry | typed characters, `confirm`, `back`, `delete` | Text and buttons | Interface foundation | Provisional |

An action named in more than one row (`confirm` and `back`) is one action; its
contexts are every row it appears in (rule 3).

"Quick spell" is the owner's working term. The name the player sees is the
writer's to choose and must be this game's own.

Not yet actions, because their systems have not decided they exist: jumping or
any other vertical movement, the journal, quick use of an item, resting.

**5. Default bindings.** Controller buttons are named by position so they hold
for any brand. All of these are starting values to be judged in the combat room.

| Action | Keyboard and mouse | Controller |
|---|---|---|
| `move` | W, A, S, D (second slot: arrow keys) | Left stick |
| `look` | Mouse movement | Right stick |
| `walk_slowly` | Left Shift, held | Left stick click, held |
| `attack` | Left mouse button | Right trigger |
| `quick_spell` | Right mouse button | Left trigger |
| `hero_previous` / `hero_next` | Mouse wheel up / down | Left bumper / right bumper |
| `hero_pick_1` to `hero_pick_4` | 1, 2, 3, 4 | Not bound |
| `use` | E | Bottom face button |
| `free_pointer` | Left Alt, held | Not applicable |
| `open_hero_menus` | Tab | Top face button |
| `open_map` | M | View button (left of centre) |
| `open_system_menu` | Esc (reserved) | Menu button (right of centre, reserved) |
| `navigate` | Arrow keys (second slot: W, A, S, D) | D-pad and left stick |
| `confirm` | Enter (second slot: Space) | Bottom face button |
| `back` | Esc (reserved); right mouse button | Right face button (Menu button reserved) |
| `delete` | Backspace (second slot: Delete) | Not bound (the letter board erases with `secondary`) |
| `tab_previous` / `tab_next` | Q / E | Left bumper / right bumper |
| `shown_hero_previous` / `shown_hero_next` | Z / C | Left trigger / right trigger |
| `secondary` | F | Left face button |
| `scroll` | Mouse wheel (second slot: Page Up, Page Down) | Right stick |

Why this layout:

- On a controller both thumbs stay on the sticks while the player attacks,
  casts and steps between heroes. That is "free feet".
- The two bumpers mean "step" in every context: step to another ready hero when
  exploring, step to another tab in a menu.
- On mouse and keyboard no finger that moves the party (W, A, S, D) is needed
  for an act: the right hand attacks, casts and steps heroes on the mouse.
- The d-pad, the right stick click and the left face button are left free in
  Exploring for systems not yet designed.
- A click on an interface piece is not a binding. It is Interface foundation's
  (`design/gdd/interface-foundation.md`, rule 16) and cannot be rebound.
- `delete` has no controller default. It belongs to Text entry, which runs
  only on keys; on a controller the letter board is in the Menu context and
  erases with `secondary`, the left face button (Interface foundation rule
  40). Decided 2026-12-12 at the cross-document review (ruling R30).

Alternatives considered: one button per hero (four shoulder buttons, or Shift,
Space and the two mouse buttons), which the owner set aside for the two-button
model; attack and quick spell both on the right hand, which the owner first
named and then left open; and the four face buttons, which take the right thumb
off the look stick for every act.

**6. Slots.** Each action has two binding slots for keyboard and mouse and two
for the controller. Either slot fires the action. A reserved input (rule 7)
sits outside the slots: it takes neither slot, is shown locked, and counts as a
binding for the essential rule.

**7. Rebinding.** The player can change any binding except the reserved ones.

- Rebinding is per device kind. Changing a keyboard binding never changes a
  controller binding.
- **Reserved inputs**: Esc on the keyboard and the Menu button on the
  controller always mean `open_system_menu` in Exploring and Watching, and
  `back` in Menu, Conversation and Text entry. They cannot be rebound or given
  to another action, so the player can never lock themselves out.
- **One input, one action, per context.** Within a context an input can drive
  only one action. The same input may be used in different contexts.
- **On a clash**, the two actions swap inputs and the screen says which action
  moved. If the slot being changed was empty, the other action loses that input
  instead, and the screen says so. A clash is checked in every context of both
  actions: two actions clash when they share at least one context (rule 3).
- **A swap that would make a new clash is refused.** In a swap the other
  action moves: it takes the input the changed slot held before. If another
  action already holds that input in any context the moved action lives in,
  the swap is refused, the message names that other action, and nothing
  changes. Example: `tab_next` (Menu) is given Backspace, which is allowed
  because `delete` lives only in Text entry; then the same slot is set to
  Enter. Enter is `confirm`'s, so `confirm` would move and take Backspace, but
  `confirm` also lives in Text entry, where Backspace is `delete`'s. The
  change is refused and the message names `delete` (ruling R54).
- **Essential actions** can never be left with no binding on a device: `move`,
  `look`, `attack`, `quick_spell`, `use`, `navigate`, `confirm`, `back`, and
  `delete` on keyboard and mouse only (it has no controller default, ruling
  R30). A change that would do so is refused with a message.
- **No typing key on `delete`.** A key that types a character cannot be
  given to `delete`: in Text entry it would type and never erase (ruling
  R55). Such a change is refused with a message, so `delete` always holds a
  key that can fire.
- **`delete`'s keyboard slots are fixed.** In Text entry the field does its
  own deleting on the keyboard: Backspace and Delete pass to the field, and
  `delete`'s keyboard slots are fixed to those two keys and not offered for
  rebinding. On a controller `delete` stays an action, which Interface
  foundation applies to the field (ADR-0009 Decisions 2 and 9; ruling R97).
- **What an axis action can be bound to** (ruling R56):
  - An action with two axes, `move`, `look` or `navigate`, takes either one
    stick or four buttons, one for each direction. Only `look` may take the
    mouse's movement; `move` and `navigate` cannot be bound to the mouse.
    `navigate` reads a stick four-way (rule 12), and four buttons on it fire
    one direction each.
  - Four buttons on `look` give, on each axis, -1, 0 or 1, scaled to length 1
    as the keys are for `move` (formula 6's `key_dir`). That direction is
    handled as a stick pushed fully: formula 3 with `stick_shaped` 1, so it is
    a rate, times `look_sens_stick`.
  - An action with one axis takes the wheel or two buttons, one for each
    direction. `scroll` is that action: rule 4 lists it as an axis pair, but
    it reads only up and down.
  - The exception the tables keep: on the controller `scroll` is bound by
    default to the right stick (rule 5), of which it reads only up and down.
    A stick may therefore be given to `scroll` as well.
  - Four buttons, or two, are captured one direction at a time, in the order
    up, down, left, right (rule 8).
  - The two sticks can be swapped.
- **No chords.** Shift, Ctrl and Alt are plain keys. Several inputs are held at
  once in normal play, so a binding made of two keys would misfire.
- **Reset** is offered for one action, one device, or everything. Resetting one
  action resets its slots, which serve all its contexts.
- A change applies at once. Bindings are stored by Settings with the player's
  options, not inside a saved game.

**8. Capture.** Choosing a slot on the bindings screen makes Capture the live
context. The next key, button, wheel notch or stick push past
`capture_stick_min` (the stick's length after formula 1) becomes the binding.
Esc or the Menu button cancels. If nothing is captured within
`capture_timeout` seconds of Capture starting, on the interface clock (rule
16), capture cancels by itself. An ignored input (one from the other kind of
device) does not restart that count.

For an axis action (rule 7) Capture takes what that action may hold. A stick
push past `capture_stick_min` captures the whole stick. For `look`, mouse
travel past `switch_mouse_min` within `switch_window` (formula 7) captures the
mouse's movement. That travel is counted only from the first frame
after Capture starts in which the mouse does not move, so the hand that
clicked the slot does not capture the mouse by accident. A key or button starts a capture of four buttons (two for
`scroll`): the screen asks for each direction in turn, up, down, left, right,
and `capture_timeout` counts again from each direction captured. An input
already given to an earlier direction of the same capture is refused with a
message, and that direction waits for another. The clash, reserved and
essential checks of rule 7 are made on all the captured inputs together when
the last direction is captured, and the change applies whole or not at all. A
capture given up part way, by Esc, the Menu button or the timeout, leaves the
old binding whole (ruling R56). An input the action may not hold (the mouse's
movement for `move` or `navigate`, the wheel for `move`, `look` or
`navigate`, a typing key for `delete`) is refused with a message and capture
goes on.

**9. The active device.** The active device is the one that last produced
meaningful input: a key or button press, a wheel notch, a stick pushed past
`switch_stick_min`, or the mouse moved past `switch_mouse_min` within
`switch_window` (see Formulas). The active device decides only two things: which
button pictures prompts show, and whether the pointer can be seen. It never
decides which device works. At launch the active device is keyboard and mouse
until a controller produces meaningful input. The active device does not change
during Capture.

**10. The pointer.** These rules apply while keyboard and mouse is the active
device. With a controller active the pointer is hidden everywhere.

- Exploring: the pointer is hidden and the mouse looks.
- Exploring with `free_pointer` held: the pointer appears at the centre of the
  screen and the mouse stops looking. Mouse buttons click interface pieces
  instead of firing `attack` and `quick_spell`. Keys still work, including
  movement. The wheel keeps its Exploring actions (`hero_previous` and
  `hero_next` by default).
- Menu, Conversation, Text entry, Capture: the pointer is free.

**11. Analog shaping.** A stick passes through a dead zone and a response curve
before any system reads it; a trigger becomes a button at a threshold; look can
be inverted on each axis and scaled by the player's sensitivity. The mouse is
read raw, with no smoothing and no acceleration added. See Formulas.

**12. Repeating navigation.** While `navigate` is held in one direction it
fires once, waits `nav_repeat_delay`, then fires every `nav_repeat_interval`.

- `navigate` has four directions: up, down, left and right. Each fire carries
  one of them, never two and never a diagonal.
- A diagonal push, from a stick, the D-pad or two keys, gives the direction of
  the larger absolute axis. On an exact tie, vertical wins. A D-pad or key
  diagonal is always a tie, so it gives up or down.
- Every fire carries a flag `repeat`: false for the first fire of a hold, true
  for each repeat while it is held. Interface foundation reads it to tell a
  held direction from a fresh press.
- When the winning direction changes, for example a diagonal sliding round to
  the other axis, that is a new hold (formula 8).

**13. Hold or toggle.** Every held button action has a player option to work as
a toggle instead. Today that is `free_pointer` and `walk_slowly`. Any system that adds a held
action gets the same option without asking.

**14. Keys by position.** Default keyboard bindings are defined by where a key
sits, not by the letter printed on it, so the movement keys are under the same
fingers on any keyboard layout. Prompts show the letter the player's own layout
prints there.

**15. What `move` and `look` deliver.**

- `move` is a direction with a length from 0 to 1. Two keys at once (a
  diagonal) still give length 1.
- If two opposite keys are held, the one pressed last wins.
- If keys and a stick both drive the same axis pair, the larger value is used.
  They are never added.
- `look` from a stick is a rate from -1 to 1 on each axis, times sensitivity.
  `look` from the mouse is a distance moved this frame, times sensitivity. The
  value is marked with which it is. Party movement and camera owns how fast the
  view turns for either.

**16. Timing.** Input is read every drawn frame. A press and a release inside
one frame are both delivered. Every press carries its time, so a system can
measure a hold without depending on frame rate. This system adds no delay of
its own and holds no press back.

The clock: every press and release is stamped with the interface clock
(`design/gdd/game-flow.md`, rule 5), which is real time and runs in every mode. This
system owns no world time. Its own timers (`hold_time` and the repeat timing of
formula 8, `switch_window` of formula 7, `capture_timeout`) all run on the
interface clock, so they work while the world is stopped. A system that runs on
the world clock, such as Hero actions with `press_memory`, reads the world
clock in the frame it receives the press and measures from there.

**17. Changing context.** When the live context changes, every held button of
the old context is released and marked as cancelled. A button already held when
the new context starts does not count as pressed until it is released and
pressed again. Axis pairs are read at once. `navigate` is the exception: an
input held into a new context is Waiting for `navigate` as for every button
action, so a held key does not move a menu's focus or start repeats when the
menu opens. Only `move`, `look` and `scroll` read held inputs at once
(ADR-0009 Decision 6; ruling R97).

**18. Losing a device or the window.** If the active controller disconnects, or
the game window loses focus, every held action is released and marked as
cancelled, and the system reports the event. What the game does next (pause, a
notice) belongs to Game flow.

When the window regains focus, or a lost controller comes back, every key and
button that is down counts as Waiting: it must be let go and pressed again.
This includes keys that drive `move` or `look`, because whether a key stayed
down while the window was away cannot be trusted. A stick counts at once,
because its position is read, not its press. So a player who Alt-Tabs back
with W held must press W again; a stick still pushed moves the party at once.
One platform limit is accepted: on Linux (X11) a key still held when the
window regains focus may act as a fresh press after the system's key-repeat
delay (about 0.4 s), because the platform reports nothing that marks it as
held (ADR-0009 Decision 7; ruling R97).

**19. Adding actions.** Another system adds an action by stating its name, its
context, its kind, a default for both devices and the key of its player-facing
name. Its bindings then follow every rule above.

**20. Vibration.** The system knows whether the active controller can vibrate
and holds the player's on or off choice and strength. It passes on vibration
asked for by other systems; it starts none itself.

### States and Transitions

The system holds four small sets of states. They are independent of each other
except where a row says otherwise.

**1. The live context.** Game flow names the base context. A mode may declare
named phases. A mode, or a phase of a mode, maps to exactly one of Exploring,
Menu, Conversation, Watching or Blocked at a time. The phase is part of the
mode state Game flow announces, and this system takes the base context from the
(mode, phase) pair. Defeat is the case today: its Watching phase maps to
Watching and its Menu phase to Menu (`design/gdd/game-flow.md`, rule 11). A
change of phase is a change of the live context and applies rule 17.
One case does not follow the mode: while Interface foundation has a letter
board open (its rule 40), the live context is Menu, whatever mode opened it,
so the board erases with `secondary` and turns its page with the tab actions
even when it was opened from Conversation. When the board closes, the live
context returns to the one the mode on top maps to. Interface foundation
tells this system when a board opens and closes (ruling R30, 2026-12-12).
If a change of base mode closes the screen that holds an open board
(`design/gdd/game-flow.md`, rule 10), the board ends first, as an overlay
does: Interface foundation closes it with its screen
(`design/gdd/interface-foundation.md`, States and Transitions 3, "the screen
closed from outside"), and the live context follows the new mode.
Text entry and Capture are overlays: short-lived contexts that sit on top of a
base context and return to it. There is at most one overlay at a time.

| State | Entry Condition | Exit Condition | Behavior |
|---|---|---|---|
| Exploring | Game flow enters a mode of play in the world | Game flow enters a mode that maps to another context | Exploring actions fire. The mouse looks (rule 10). |
| Menu | Game flow enters a mode that shows a screen: hero menus, the map, the system menu, a shop; or Interface foundation opens a letter board, from any mode | That mode ends, or an overlay starts; for a letter board, the board closes | Menu actions fire. The pointer is free. |
| Conversation | Game flow enters a conversation | The conversation ends, or it opens a screen | Conversation actions fire. The pointer is free. |
| Watching | Game flow enters a mode the player only watches, such as a staged entrance | Game flow enters another mode | Only `open_system_menu` fires. It is delivered to Game flow, which opens the pause menu only where the mode allows it; in Defeat's Watching phase Game flow refuses it and the press changes nothing. The pointer is hidden. Every other press is discarded, never saved up. |
| Blocked | The game launches; or Game flow enters a mode that takes no input, such as loading or a fade | Game flow enters another mode | No action fires. The pointer is hidden. Presses made here are discarded, never saved up. |
| Text entry (overlay) | Interface foundation asks for it when typing starts in a text field with keyboard and mouse active, from Menu or Conversation (`design/gdd/interface-foundation.md`, rule 39) | Interface foundation ends it: the draft was kept or dropped, or the controller became the active device and its letter board took over (its rule 40) | Keys type. A key that types a character types it, whatever it is bound to; Space is a typing key. Only `confirm`, `back` and `delete` fire, and only from keys that type nothing (by default Enter, Esc, Backspace and Delete) and from the controller (ruling R55). On the keyboard, `delete` is the field's own erasing: Backspace and Delete erase in the field itself (rule 7, `delete`'s fixed slots). While the player types, Input keeps the keys that type nothing bound to `confirm` and `back` (by default Enter, keypad Enter and Esc) and Tab, Shift+Tab, Up, Down, Page Up and Page Down, for which nothing fires; every other key belongs to the field (ruling R97). Returns to the context beneath. |
| Capture (overlay) | The player picks a slot on the bindings screen, from Menu | An input is captured, the player cancels, or `capture_timeout` passes | The next input becomes the binding (rule 8). No action fires. Returns to Menu. |

Transitions:

- Any base context may follow any other. Game flow decides.
- Text entry may start only from Menu or Conversation. Capture may start only
  from Menu.
- If Game flow changes the base context while an overlay is live, the overlay
  ends first as if cancelled, then the base changes. Capture binds nothing.
  What happens to half-typed text is Interface foundation's rule: the draft
  is dropped (`design/gdd/interface-foundation.md`, rule 39).
- Not valid: an overlay from Exploring, Watching or Blocked; an overlay on top
  of an overlay. Such a request is refused, nothing changes, and the refusal
  is logged for the developers.
- Every change of the live context applies rule 17.

**2. A button action.** Every button action is in one of three states.

| State | Entry Condition | Exit Condition | Behavior |
|---|---|---|---|
| Up | The start; or the action was released or cancelled | A bound input goes down while the action's context is live | Reports nothing. |
| Down | A bound input goes down | Every bound input is up (released); or the context changes, the window loses focus or the device is lost (cancelled) | Reports "pressed", with its time, on the first frame and "held" after. On exit reports "released" or "cancelled" once. |
| Waiting | A bound input was already down when the action's context became live, or when the window regained focus or the controller came back (rule 18) | That input goes up | Reports nothing, then returns to Up. This is the second half of rule 17. |

- With two slots bound, the action is Down while either input is down. Pressing
  the second while the first is held is not a second press.
- A reader must be able to tell "released" from "cancelled". A cancelled hold
  never completes whatever it was holding for.
- In toggle mode (rule 13) each press flips the action between Down and Up. A
  context change, focus loss or device loss sets it to Up, cancelled.

**3. The pointer.**

| State | Entry Condition | Exit Condition | Behavior |
|---|---|---|---|
| Looking | Keyboard and mouse is the active device, the context is Exploring and `free_pointer` is Up | Any of those three stops being true | The pointer is hidden and kept inside the window. Mouse movement drives `look`. Mouse buttons fire their actions. |
| Free | Keyboard and mouse is the active device, and either the context is Menu, Conversation, Text entry or Capture, or the context is Exploring and `free_pointer` is Down | That stops being true | The pointer is visible. Mouse movement drives nothing in the world. Mouse buttons click interface pieces. Coming from Looking, the pointer appears at the centre of the screen. |
| Hidden | The controller is the active device, or the context is Watching or Blocked | Keyboard and mouse becomes the active device and the context is neither Watching nor Blocked | The pointer is not shown. Mouse movement counts only toward becoming the active device (rule 9). Coming back, the pointer appears where it last was. |
| Let go | The game window loses focus | The window regains focus | The pointer belongs to the desktop and no mouse input is read. On return the state is worked out afresh from the rows above. The click that brings the window back fires nothing. |

**4. The active device.**

| State | Entry Condition | Exit Condition | Behavior |
|---|---|---|---|
| Keyboard and mouse | The game launches; or meaningful input arrives from the keyboard or mouse (rule 9) | Meaningful input from any controller | Prompts show keys and mouse buttons. The pointer follows the table above. |
| Controller | Meaningful input arrives from any controller | Meaningful input from the keyboard or mouse | Prompts show that controller's buttons. The pointer is hidden. Vibration goes to that controller. |

- The active device does not change during Capture (rule 9).
- A disconnect does not change it (rule 18). It stays Controller until other
  meaningful input arrives, so prompts are still right if the controller comes
  back.
- With several controllers connected, "that controller" is the one that last
  produced meaningful input.

### Interactions with Other Systems

Rows for 2 Party movement and camera, 6 Game flow, 7 Heroes and party, 8 Hero
actions, 29 Interface foundation, 30 HUD and 31 Combat presentation and
feedback are agreed with those written documents. Rows for 5
Interaction, 28 Settings and 42 Accessibility options are this document's side
only and are provisional until those documents are written. "Out" is what this
system hands over; "In" is what it is given.

| System | Out | In | Who owns what |
|---|---|---|---|
| 2 Party movement and camera | `move`: a direction with a length from 0 to 1. `look`: a value marked as a rate (stick) or a distance (mouse), already shaped, scaled by the player's sensitivity and inverted if chosen. | Nothing | This system owns shaping, sensitivity and inversion. System 2 owns how fast the party walks and turns, any easing of movement, whether the view can tilt up and down, and any vertical movement. |
| 5 Interaction | `use`: pressed, with its time. | Nothing | System 5 owns what is used and whether anything is in reach. |
| 6 Game flow | `open_system_menu`. The events of rule 18: active controller lost, controller back, window focus lost and regained. | The base context for the current mode and phase. | Game flow owns the list of modes, their phases and what each pauses. This system owns the list of contexts. Each mode, or each phase of a mode, names exactly one of them (States and Transitions 1). |
| 7 Heroes and party | Nothing | The number of party slots, `party_size` (4). | System 7 owns the slots. This system makes one `hero_pick` action for each slot (Dependencies). |
| 8 Hero actions | `attack`, `quick_spell`, `hero_previous`, `hero_next`, `hero_pick_1` to `hero_pick_4`: pressed, with times, in the order they happened. | Nothing | System 8 owns who is up, what "ready" means, moving to the next ready hero after an act, refusing a pick of a hero who is not ready, and whether a press made with nobody ready is remembered. This system does not know any hero's state. |
| 28 Settings | The list of player options this system defines, with their defaults and ranges (see Tuning Knobs), and the current bindings. | The stored values at launch; each change the player makes. | Settings owns storage, the options screen as a whole and "reset everything". This system owns the values, their ranges and the rebinding rules. |
| 29 Interface foundation | `navigate` (one of four directions, with its `repeat` flag), `confirm`, `back`, `delete`, `tab_previous`, `tab_next`, `secondary`, `scroll`, typed text. The active device. For any action, the inputs bound to it on the active device. The pointer's state. | Requests to start and end Text entry. The bindings screen's request to start Capture. | System 29 owns drawing button pictures, moving focus between pieces, what `secondary` does on each screen, and hover and click on pieces. This system says which device and which input; system 29 draws it. |
| 30 HUD | Whether the pointer is free, clicks on interface pieces, the active device, and the inputs bound to the acts, the picks and the `open_` actions. | Nothing | System 30 owns what the plates and prompts show. This system says which device and which input (Dependencies). |
| 31 Combat presentation and feedback | Nothing. It holds its first sound to this document's 50 ms target (its rule 13). | Requests to vibrate, with strength and length (its rule 33), passed on to the active controller (rule 20). | System 31 owns when to vibrate and how strongly. This system owns the player's on or off choice and strength, and drops a request it cannot carry out. |
| 42 Accessibility options | Full rebinding, no chords, hold or toggle for every held action, dead zone, sensitivity and inversion options. | Nothing yet | System 42 owns anything beyond these: for example a walk toggle, or ready-made layouts for one hand. Such additions come back here as new actions or options. |

Other relations:

- **31 Combat presentation and feedback** asks this system to vibrate the
  controller (rule 20), so 31 depends on this system. Its rule 33 lists seven
  causes, one running at a time. The systems index lists the relation.
- **6 Game flow** names contexts from this document's list and reads
  `open_system_menu`. Game flow depends on this system; its document
  (`design/gdd/game-flow.md`) says so.
- **32 Hero menus, 33 Map**: `open_hero_menus` and `open_map` are each read by
  the system that owns that screen, which then asks Game flow for its mode
  (`design/gdd/game-flow.md`, rule 16). Both actions stay provisional until
  those systems are designed.
- **44 Store platform integration** supplies only the store's own button
  pictures. If the store's software remaps the controller underneath the game,
  the game sees the result and cannot tell.

## Formulas

Every starting value below is a first setting from common practice. None has
been measured on the owner's own controller, mouse or keyboard. Each is judged
in the combat room and can be changed without touching code (see Tuning Knobs).

There are no feedback loops in this system: no output of a formula feeds back
into its own input.

### 1. Stick dead zone

The stick_scaled formula is defined as:

`stick_scaled = clamp((stick_raw - dz_inner) / (dz_outer - dz_inner), 0, 1)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| stick_raw | float | 0–1.42 | calculated | Length of the stick's raw reading. A stick with a square surround reaches about 1.41 in a corner. |
| dz_inner | float | 0.05–0.40 | data file | Below this the stick counts as centred. One value per stick; a player option. Starting value 0.15. |
| dz_outer | float | 0.80–1.00 | data file | At and above this the stick counts as fully pushed. Starting value 0.95. |

**Output Range:** 0 to 1. The stick's direction is kept and only its length
changes: the result handed on is direction × stick_scaled.
**Example:** stick_raw 0.50, dz_inner 0.15, dz_outer 0.95:
(0.50 - 0.15) / (0.95 - 0.15) = 0.35 / 0.80 = 0.4375.

Boundaries worked: stick_raw 0 gives a negative number, clamped to 0.
stick_raw equal to dz_inner gives exactly 0, so output rises from nothing with
no jump. stick_raw equal to dz_outer gives 1. stick_raw 1.42 is clamped to 1.
The smallest the divisor can be is 0.80 - 0.40 = 0.40, so it is never zero.

Why these choices: the dead zone is measured on the stick's length, a circle,
because a dead zone on each axis separately makes the stick cling to the four
main directions. 0.15 clears the resting position of a worn stick with some
margin and still leaves 80% of the travel in use; much higher and small
corrections become impossible. 0.95 is there because many sticks do not reach
1.0 in every direction, and without it full speed could be out of reach on a
diagonal.

### 2. Stick response curve

The stick_shaped formula is defined as:

`stick_shaped = stick_scaled ^ curve_exp`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| stick_scaled | float | 0–1 | calculated | The result of formula 1. |
| curve_exp | float | 1.0–3.0 | data file | How strongly small pushes are softened. One value for `move`, one for `look`. Starting values: `move` 1.0, `look` 1.5. |

**Output Range:** 0 to 1.
**Example:** stick_scaled 0.4375. For `move`, exponent 1.0: 0.4375. For `look`,
exponent 1.5: 0.4375 ^ 1.5 = 0.289.

Boundaries worked: 0 gives 0 and 1 gives 1 for any exponent in range, so the
ends never move. Exponent 1.0 is a straight line. Exponent 3.0 turns a half
push into 0.125. An exponent below 1.0 would make the centre more sensitive
than the edge and is outside the range.

Why these choices: `move` is a straight line so walking speed follows the
thumb. `look` is curved so a small push gives a fine correction while a full
push still gives full turn speed. At 1.5 a half push turns at 0.35 of full
speed. At 2.0 it would be 0.25, and the middle of the stick starts to feel
slow.

### 3. Look from a stick

The look_rate formula is defined as:

`look_rate = axis_dir * stick_shaped * look_sens_stick * invert`

It is worked once for each axis.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| axis_dir | float | -1 to 1 | calculated | The stick's direction on this axis: the x or y part of a direction of length 1. |
| stick_shaped | float | 0–1 | calculated | The result of formula 2 with the `look` exponent. |
| look_sens_stick | float | 0.2–3.0 | data file | The player's stick sensitivity. Starting value 1.0. |
| invert | int | -1 or 1 | data file | The player's choice for this axis on this device. Starting value 1, not inverted. |

**Output Range:** -3.0 to 3.0; -1 to 1 at the starting sensitivity. It is a
rate. Party movement and camera multiplies it by its own turn speed and by the
time that has passed, so the turn does not depend on frame rate.
**Example:** the stick points right and a little up, direction (0.8, -0.6),
with stick_shaped 0.289, sensitivity 1.0, nothing inverted. Sideways:
0.8 × 0.289 × 1.0 × 1 = 0.231. Up and down: -0.6 × 0.289 × 1.0 × 1 = -0.173.
With that axis inverted the second value is 0.173.

Boundaries worked: a centred stick gives stick_shaped 0 and so 0. Sensitivity
at its lowest, 0.2, makes a full push give 0.2: slow but usable. Sensitivity 0
would kill the view and is outside the range. `invert` can never be 0.

### 4. Look from the mouse

The look_distance formula is defined as:

`look_distance = mouse_moved * look_sens_mouse * invert`

It is worked once for each axis.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| mouse_moved | float | any; usually within -500 to 500 | calculated | How far the mouse moved on this axis since the last frame, in the units the mouse itself reports, with nothing smoothed or sped up. |
| look_sens_mouse | float | 0.1–5.0 | data file | The player's mouse sensitivity. Starting value 1.0. |
| invert | int | -1 or 1 | data file | The player's choice for this axis on this device. Starting value 1, not inverted. |

**Output Range:** not limited. A fast flick can give thousands in one frame and
is passed on whole, because limiting it would throw away part of the turn.
**Example:** the mouse moved 24 units right and 3 up (written -3), sensitivity
1.5, up and down inverted. Sideways: 24 × 1.5 × 1 = 36. Up and down:
-3 × 1.5 × -1 = 4.5.

Boundaries worked: no movement gives 0. A very large movement is passed on
unchanged. Sensitivity 0 is outside the range.

It is a distance, not a rate. Party movement and camera turns it into degrees.
The total turn then equals the total distance the mouse travelled, at any frame
rate.

### 5. Analog input as a button

The analog_down formula is defined as:

`analog_down = true if analog_raw >= press_at; false if analog_raw <= release_at; otherwise unchanged`

It is used for a trigger bound to a button action, for a stick direction bound
to a button action, and for `navigate` driven by a stick.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| analog_raw | float | 0–1 | calculated | How far a trigger is pulled; or, for a stick, the absolute size of the axis in that direction after formula 1 (the x or y part of direction × stick_scaled), so a stick inside its dead zone always reads 0. For `navigate`, only the larger axis is tested (rule 12). |
| press_at | float | 0.10–0.90 | data file | Where the button goes down. Triggers: `trig_press`, 0.10–0.90, starting value 0.25. Stick directions: `stick_press`, 0.30–0.90, starting value 0.50. |
| release_at | float | 0.05–0.85 | data file | Where the button comes back up. Triggers: `trig_release`, starting value 0.15. Stick directions: `stick_release`, starting value 0.30. Always at least 0.05 below press_at. |

**Output Range:** true or false. Between the two thresholds the last answer
stands, which stops the button flickering when a trigger hovers at one point.
**Example:** a trigger with the starting values. Pulled to 0.10: up. Pulled to
0.27: down, and the press time is recorded. Eased back to 0.20: still down.
Eased back to 0.14: up, released.

Boundaries worked: 0 is always up, because release_at is never below 0.05. 1 is
always down, because press_at is never above 0.90. A controller whose triggers
are simple on and off switches reports 0 or 1 and passes. One input breaks the
formula: stored values with release_at equal to or above press_at, where the
button would flicker or never come up. It is bounded when the values are
loaded: `release_at = min(release_at, press_at - 0.05)`.

Why these choices: attack and quick spell sit on the triggers and are timed
acts. Going down at a quarter of the pull means the act begins as the finger
commits, not at the end of the travel. Much lower and a resting finger could
fire it. A stick direction goes down at half a push so that it is always
deliberate.

### 6. Combining keys and a stick

The axis_out formula is defined as:

`axis_out = key_dir if length(key_dir) > length(stick_out); stick_out if length(stick_out) > length(key_dir); on a tie, the one from the active device`

with `key_dir = (key_x, key_y) scaled to length 1`, or (0, 0) when no key is
held. Two lengths within 0.001 of each other are a tie, so a diagonal of keys,
(0.707, 0.707) with a length a hair from 1, ties with a stick at full push.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| key_x, key_y | int | -1, 0 or 1 | calculated | Each axis from its two keys. When opposite keys are both held, the one pressed last counts (rule 15). |
| key_dir | vector | length 0 or 1 | calculated | The direction the keys give, scaled so a diagonal is no longer than a straight line. |
| stick_out | vector | length 0–1 | calculated | The stick's direction × stick_shaped from formula 2. |

**Output Range:** a direction with a length from 0 to 1. Never above 1, because
the sources are compared and never added.
**Example:** W is held, so key_dir is (0, -1) with length 1, while the stick is
pushed lightly left with length 0.44. The keys win: (0, -1). The player lets go
of W: the stick wins, length 0.44 to the left. W and D together give
(0.707, -0.707), length 1 and not 1.41.

Boundaries worked: no key and a centred stick give (0, 0). Scaling a (0, 0)
direction is defined as (0, 0), so nothing is divided by zero.

### 7. Switching the active device

The switch formulas are defined as:

`switch_to_mouse = mouse_travel >= switch_mouse_min`

`switch_to_controller = stick_raw >= max(switch_stick_min, dz_inner + 0.10)`

A key, a mouse button, a wheel notch, a controller button or a trigger going
down (formula 5) switches at once (rule 9). These two formulas cover the cases
with no clear moment of pressing.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| mouse_travel | float | 0 and up | calculated | The total distance the mouse moved during the last `switch_window` seconds of the interface clock (rule 16), in the mouse's own units. |
| switch_mouse_min | float | 10–400 | data file | How far the mouse must travel to count as use. Starting value 80. |
| switch_window | float | 0.05–1.00 s | data file | The stretch of time mouse travel is added up over. Starting value 0.25 s. |
| stick_raw | float | 0–1.42 | calculated | The raw length of either stick, as in formula 1. |
| switch_stick_min | float | 0.30–0.90 | data file | How far a stick must be pushed to count as use. Starting value 0.50. |
| dz_inner | float | 0.05–0.40 | data file | That stick's dead zone from formula 1. |

**Output Range:** true or false for each.
**Example:** the controller is active and the desk is knocked: the mouse moves
6 units, below 80, no switch. The player then moves the mouse 30 units a frame
for three frames: 90, a switch. With keyboard and mouse active, a worn stick
rests at 0.18: below 0.50, no switch. The player pushes it to 0.60: a switch.

Boundaries worked: no travel gives no switch. With dz_inner at its highest,
0.40, and switch_stick_min at its lowest, 0.30, a stick still inside its own
dead zone could switch the device. The `max` prevents it: the threshold becomes
0.50.

Why these choices: a knock moves a mouse a few units, while a hand moving it on
purpose passes 80 well inside a quarter of a second. How far a "unit" is
depends on the mouse, which is why the range is wide. 0.50 on a stick is far
above any resting drift.

### 8. Repeating navigation

The nav_fires formula is defined as:

`nav_fires = 1 + max(0, floor((hold_time - nav_repeat_delay) / nav_repeat_interval) + 1)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| hold_time | float | 0 s and up | calculated | How long `navigate` has been held in one direction, on the interface clock (rule 16), so it runs while the world is stopped. |
| nav_repeat_delay | float | 0.20–1.00 s | data file | The wait before repeating starts. Starting value 0.40 s. |
| nav_repeat_interval | float | 0.03–0.50 s | data file | The gap between repeats. Starting value 0.10 s. |

**Output Range:** a whole number, 1 or more: how many fires have fallen due
since the hold began. That is not always how many were delivered. At most one
fire is delivered per drawn frame; others that fall due in the same frame are
dropped, never saved up. So the delivered count is at most nav_fires, and
equals it whenever no frame is longer than `nav_repeat_interval`. The first
fire carries `repeat` false and every later one `repeat` true (rule 12).
**Example:** held for 1.05 s with the starting values:
floor((1.05 - 0.40) / 0.10) + 1 = 6 + 1 = 7, plus the first, makes 8. They fire
at 0, 0.40, 0.50, 0.60, 0.70, 0.80, 0.90 and 1.00 s. Held for 0.30 s: the inner
part is negative, `max` makes it 0, and the answer is 1.

Boundaries worked: hold_time 0 gives 1, so the first step is immediate. The
interval cannot go below 0.03 s, so nothing is divided by zero. With the
interval at 0.03 s and the game at 20 frames a second, more than one fire falls
due per frame; the one-per-frame limit keeps a menu from jumping two places at
once.

Changing direction starts a new hold: hold_time returns to 0 and the new
direction fires at once.

Why these choices: 0.40 s is long enough that a single tap never repeats and
short enough that holding feels prompt. 0.10 s gives ten steps a second, so a
list of thirty lines is crossed in three seconds with every step still seen.

## Edge Cases

**Several inputs at once**

- **If keys and a stick both drive `move` in the same frame**: the longer of
  the two is used; on a tie, the one from the active device (formula 6). They
  are never added, so two devices cannot walk faster than one.
- **If a stick and the mouse both drive `look` in the same frame**: both are
  delivered, each marked as a rate or a distance, and Party movement and camera
  applies both. They are different kinds of value and cannot be compared.
- **If two opposite movement keys are held**: the one pressed last counts. When
  it is let go while the first is still held, the first counts again.
- **If `attack` and `quick_spell` go down in the same frame**: both are
  delivered, in the order their presses arrived. Presses in one frame share
  that frame's time, and every input has an arrival order, so arrival order
  decides and no tie remains (ADR-0009 Decision 3; ruling R97). What a second act in one frame does is Hero actions' rule.
- **If both inputs bound to one action are down**: the action is down once.
  It is released only when both are up.
- **If the keyboard cannot report three keys held together** (some cannot, for
  certain combinations): the game cannot detect or repair it. The defaults
  keep acts on the mouse so the keyboard has to report only the movement keys
  and one other. Not yet checked on the owner's keyboard.

**Hero commands**

- **If `hero_pick_1` to `hero_pick_4` names a hero who is not ready**: the press
  is delivered like any other. Hero actions refuses it and gives the feedback;
  the owner's rule is that "unready Heroes can't be picked that way". This
  system does not know who is ready.
- **If `hero_previous` or `hero_next` is pressed with one ready hero or none**:
  the press is delivered. Hero actions decides; nothing changing is the
  expected result.
- **If `attack` or `quick_spell` is pressed over and over as fast as possible**:
  every press is delivered. This system gives rapid pressing no advantage and
  no penalty. Whether a press at the wrong moment costs anything is Hero
  actions' rule, and Pillar 4's "price if mistimed" suggests it should.

**The mouse wheel**

- **If the wheel turns one notch**: the action bound to it is pressed and
  released in the same frame, and both are delivered (rule 16).
- **If a free-spinning wheel reports several notches in one direction in one
  frame**: each notch is one press and one release of the button action bound
  to it, all delivered in that frame in order, so no notch is lost. `scroll`
  receives the full count. What several steps in one frame do is the reader's
  rule (Hero actions for `hero_next`).
- **If the player tries to bind the wheel to a held action or to a direction of
  `move` or `look`**: refused with a message. A notch cannot be held. `scroll`,
  an action with one axis, takes the wheel (rule 7).
- **If the player's mouse has no wheel**: `hero_previous` and `hero_next` can be
  rebound, and the number keys still pick a hero. Nothing essential is bound
  only to the wheel.

**Sticks and triggers**

- **If a stick rests off centre by less than `dz_inner`**: nothing happens.
- **If a stick rests off centre by more than `dz_inner`**: the party creeps or
  the view turns slowly, on whatever device the player is using, because every
  device always works (rule 1). The player raises that stick's dead zone, up to
  0.40, or unplugs the controller. The active device does not change, because
  the drift is below `switch_stick_min`.
- **If a stick is pushed into a corner of a square surround** (raw length above
  1): the output length is 1 (formula 1).
- **If stored trigger thresholds are the wrong way round**: `trig_release` is
  lowered to `trig_press` - 0.05 when they are loaded (formula 5).
- **If the controller's triggers are on and off switches**: they report 0 or 1
  and work as buttons.

**Devices coming and going**

- **If the active controller disconnects**: every held action is released and
  marked cancelled, and the loss is reported to Game flow, which decides what
  the player sees; a pause with a notice is expected. The active device stays
  Controller until other input arrives.
- **If that controller comes back**: it works at once with the same bindings. A
  button already held as it reconnects does not count until it is let go and
  pressed again.
- **If a controller that is not the active one disconnects**: nothing is
  released and play does not stop.
- **If several controllers are connected**: all of them drive the one player.
  For an axis pair the longer stick is used. Button pictures and vibration
  follow the controller that last produced meaningful input.
- **If the game window loses focus**: every held action is released and marked
  cancelled, and the pointer is let go. Mouse movement made while the window is
  out of focus is discarded. The click that brings the window back fires
  nothing.
- **If the store's software remaps the controller underneath the game**: the
  game sees only the result, so a prompt may show a different button from the
  one the player pressed. The game cannot detect this. It is an open question
  for Store platform integration.

**Changing context**

- **If a button is held while the context changes**: its old action is released
  and marked cancelled; whatever that input is bound to in the new context does
  not fire until the input is let go and pressed again (rule 17). Example: the
  player holds the right trigger for `attack` as a menu opens; the menu does
  not jump to the next hero.
- **If a menu closes while `confirm` is still held**: `use`, on the same
  button, does not fire.
- **If `free_pointer` is down when the context changes**: it is cancelled. On
  return to Exploring the mouse looks again, even if the key is still held, and
  even in toggle mode.
- **If the left mouse button is pressed with the pointer free and nothing under
  it**: nothing happens. It does not attack.
- **If a movement key is still held when the game returns to Exploring**: the
  party moves at once, because axis pairs are read at once (rule 17). This is
  for a change of context only; after the window regains focus a held key must
  be pressed again (rule 18).
- **If an overlay is asked for from Exploring, Watching or Blocked**: refused
  and logged; nothing changes.
- **If a press arrives during Blocked**: it is discarded. It is not replayed
  when Blocked ends.
- **If a press other than the pause input arrives during Watching**: it is
  discarded in the same way.

**Text entry**

- **If a key bound to an action is pressed during Text entry**: if the key
  types a character, it types it, whatever it is bound to. This holds for a
  key bound to `confirm`, `back` or `delete` too: Space, `confirm`'s second
  keyboard slot by default, types a space and `confirm` does not fire, and a
  letter the player gives to `delete` types that letter. Only `confirm`,
  `back` and `delete` act, and only from keys that type nothing (by default
  Enter, Esc, Backspace and Delete) and from the controller (ruling R55). On
  the keyboard, `delete` is the field's own erasing: Backspace and Delete
  erase in the field itself, and `delete`'s keyboard slots cannot be changed
  (rule 7; ruling R97).
- **If the player reaches a text field while using a controller**: Text entry
  does not start. Interface foundation's letter board opens in the Menu
  context instead, whatever mode opened it, Conversation included
  (`design/gdd/interface-foundation.md`, rule 40; ruling R30).

**Rebinding**

- **If the new input is already used by another action in a context the two
  actions share**: the two actions swap inputs and the screen names the action that moved. If
  the slot being changed was empty, the other action loses that input and the
  screen says so (rule 7).
- **If that swap or loss would leave an essential action with no binding on
  that device**: the change is refused with a message naming the action.
- **If the new input is already used by an action that shares no context with
  this one**: allowed, with no message. E is `use` when exploring and `tab_next` in a menu
  by default.
- **If the swap would give the action that moves an input another action
  already holds in a context the moving action lives in**: refused, the
  message names that other action, and nothing changes (rule 7; ruling R54).
- **If the new input is already in the other slot of the same action**: refused
  with a message; the slot is left as it was.
- **If a capture of four buttons is given up part way** (Esc, the Menu button
  or the timeout after two directions): the old binding is left whole; no
  direction is changed (rule 8; ruling R56).
- **If the player tries to bind `move` to the mouse's movement**: refused with
  a message; only `look` may take it (rule 7).
- **If the player presses a reserved input during Capture**: capture is
  cancelled and nothing is bound.
- **If input arrives from the other kind of device during Capture** (a
  controller button while a keyboard slot is waiting): it is ignored, capture
  goes on, and the screen says which device is expected.
- **If no input arrives during Capture**: it cancels by itself after
  `capture_timeout`, and the binding is left as it was.
- **If the stored bindings cannot be read**: the older copy that Settings
  keeps of the file is used, and the player is told nothing. Only when
  neither the file nor an older copy of it can be read are the defaults used,
  and the player is told once (ADR-0015; ruling R99).
- **If the stored bindings name an action or input the game no longer has**:
  that entry is dropped and the rest are kept.
- **If an update adds an action whose default input the player has already
  given to something else in that context**: the player's binding is kept. The
  new action is left unbound and marked on the bindings screen. If the new
  action is essential, it takes its default instead, the other action loses
  that input and is marked, and the player is told once.

**Keyboards and frame rate**

- **If the player's keyboard is not laid out as QWERTY**: the default movement
  keys sit under the same fingers (rule 14), and prompts show the letters that
  keyboard prints there. If the game cannot find out those letters, prompts
  show the QWERTY letters for the same positions.
- **If a press and its release fall inside one drawn frame**: both are
  delivered, press first, each with its time.
- **If the frame rate is so low that several `navigate` repeats fall due in one
  frame**: one is delivered and the rest are dropped (formula 8).

**Vibration**

- **If vibration is asked for while keyboard and mouse is the active device, or
  the controller cannot vibrate, or the player turned it off**: the request is
  dropped. It is not saved for later.

Degenerate uses looked for: holding two devices to move faster (not possible,
formula 6); rapid pressing by wheel or by hand (no advantage here, see above);
binding one input to both acts (not possible, one input drives one action per
context). None found that this system must prevent.

## Dependencies

This system depends hard on no other system. It needs only what the engine
provides for reading devices. It depends softly on three: 6 Game flow names the
base context, 29 Interface foundation asks for Text entry and Capture, and 7
Heroes and party gives the number of slots the pick actions serve. Without
them it still works, in Exploring alone, with the four pick actions of its
default table.

"Hard" means the other system cannot work without this one. "Soft" means it
works without, but is better with.

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 2 Party movement and camera | It depends on this | Hard. Reads `move` and `look`. |
| 5 Interaction | It depends on this | Hard. Reads `use`. |
| 8 Hero actions | It depends on this | Hard. Reads `attack`, `quick_spell`, the two step actions and the four pick actions. Its document (2026-12-12) makes every command a single press and holds no button (`design/gdd/hero-actions.md`, rules 7 to 10). |
| 28 Settings | It depends on this | Hard for Settings' input options: it stores the bindings and options this system defines. This system works on its defaults without Settings. |
| 29 Interface foundation | Each depends on the other | It depends on this, hard: reads the Menu, Conversation and Text entry actions, the active device, each action's bound inputs and the pointer's state. This depends on it, soft: its requests start and end Text entry and Capture. |
| 42 Accessibility options | It depends on this | Soft. Builds on rebinding, hold or toggle, and the analog options. |

These six match the systems index. Four more relations came out of this design
and the documents written since; the index lists them too (rows 1, 6, 30 and
31):

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 6 Game flow | Each depends on the other | It depends on this, hard: each mode, or phase of a mode, names a context from this document; Game flow reads `open_system_menu` and receives the device and focus events. This depends on it, soft: the base context and the interface clock (rule 16). Settled in `design/gdd/game-flow.md`, which names this document in return. |
| 31 Combat presentation and feedback | It depends on this | Soft. Asks for controller vibration (its rule 33), and holds its first sound to this document's 50 ms target (its rule 13). |
| 30 HUD | It depends on this | Soft. Reads whether the pointer is free, clicks, the active device and what is bound to the acts, picks and `open_` actions (`design/gdd/hud.md`, Dependencies). |
| 7 Heroes and party | This depends on it | Soft. There is one `hero_pick` action for each of its `party_size` (4) slots (`design/gdd/heroes-and-party.md`). |

Each of these documents must name this one. The written ones do: 2 Party
movement and camera, 6 Game flow, 7 Heroes and party, 8 Hero actions, 29
Interface foundation, 30 HUD and 31 Combat presentation and feedback. 5
Interaction, 28 Settings and 42 Accessibility options are not yet written.

## Tuning Knobs

All of these live in data, not in code. "Player" means the value is also an
option the player can change; "Design" means only the team changes it. The
reasons for each current value are in Formulas.

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|--------------|------------|-------------------|-------------------|
| `dz_inner`, one per stick (Player) | 0.15 | 0.05–0.40 | More of the stick's travel does nothing; small corrections get harder. Above `switch_stick_min` - 0.10 it also raises the device-switch threshold (formula 7). | A worn stick starts to move the party or the view by itself. |
| `dz_outer` (Design) | 0.95 | 0.80–1.00 | At 1.00 some sticks cannot reach full speed on a diagonal. | Full speed arrives earlier in the push, leaving less travel for fine control. |
| `curve_exp` for `move` (Design) | 1.0 | 1.0–3.0 | Slow walking is easier to hold; the middle of the stick feels slow. | Not possible; 1.0 is the floor. |
| `curve_exp` for `look` (Design) | 1.5 | 1.0–3.0 | Finer small corrections; the middle of the stick feels slow and the last part abrupt. | More direct; small corrections become twitchy. |
| `look_sens_stick` (Player) | 1.0 | 0.2–3.0 | The view turns faster for the same push. Multiplies Party movement and camera's turn speed. | Slower; at 0.2 a full turn takes five times as long. |
| `look_sens_mouse` (Player) | 1.0 | 0.1–5.0 | The view turns further for the same hand movement. | Finer aim; more desk space needed to turn round. |
| `invert`, per axis, per device (Player) | Off | Off or on | Not a range. | Not a range. |
| `trig_press` (Design) | 0.25 | 0.10–0.90 | Acts register later in the pull; timing gets harder. | A resting finger can fire an act. |
| `trig_release` (Design) | 0.15 | 0.05 to `trig_press` - 0.05 | Quick repeat presses are easier; closer to flicker. Capped by `trig_press`. | The finger must come almost off the trigger before it can press again. |
| `stick_press` (Design) | 0.50 | 0.30–0.90, measured after formula 1 | A stick direction needs a firmer push to count as a button. | Light pushes and diagonals fire directions by accident. |
| `stick_release` (Design) | 0.30 | 0.05 to `stick_press` - 0.05 | As `trig_release`. | As `trig_release`. |
| `switch_stick_min` (Design) | 0.50 | 0.30–0.90 | Light stick use no longer changes the prompts. | Stick drift flips prompts to the controller. Has no effect below `dz_inner` + 0.10. |
| `switch_mouse_min` (Design) | 80 | 10–400 | The mouse must move further before the pointer and prompts follow it. | A knock on the desk flips prompts to the mouse. |
| `switch_window` (Design) | 0.25 s | 0.05–1.00 s | Slow drifting movement adds up to a switch. Works as a pair with `switch_mouse_min`. | Only fast movement counts. |
| `nav_repeat_delay` (Design) | 0.40 s | 0.20–1.00 s | Holding a direction feels sluggish to start. | A single tap can step twice. |
| `nav_repeat_interval` (Design) | 0.10 s | 0.03–0.50 s | Long lists take long to cross. | Steps blur past and overshoot. Below the length of one frame it has no further effect, because of the one-per-frame limit. |
| `capture_stick_min` (Design) | 0.70 | 0.50–0.95, measured after formula 1 | Binding a stick direction needs a firm push. | A stick at rest can be captured by accident. |
| `capture_timeout` (Design) | 5 s, interface clock | 3–15 s | A capture started by mistake waits longer; cancelling still works. | Not enough time to find the key. |
| `vibration_enabled` (Player) | On | Off or on | Not a range. | Not a range. |
| `vibration_strength` (Player) | 1.0 | 0–1 | Stronger. | Weaker; at 0 it is the same as off, and `vibration_enabled` then has no effect. |
| Hold or toggle, for each held action (Player) | Hold | Hold or toggle | Not a range. | Not a range. |

Also data, though not single numbers: the default bindings (rule 5), the list
of essential actions and the reserved inputs (rule 7).

Knobs that act on each other:

- `dz_inner` and `switch_stick_min`: the switch threshold is never less than
  `dz_inner` + 0.10.
- `trig_press` and `trig_release`, and `stick_press` and `stick_release`: the
  release value is always at least 0.05 below the press value.
- `switch_mouse_min` and `switch_window`: together they set a speed. Doubling
  both leaves fast movement unchanged but lets slower movement count.
- `vibration_strength` at 0 makes `vibration_enabled` do nothing.
- `look_sens_stick` and `look_sens_mouse` multiply values owned by Party
  movement and camera (its turn speed, and its degrees for each unit of mouse
  travel). Those are not knobs of this system.

## Visual/Audio Requirements

This system draws nothing and plays nothing. The table lists its events that
need feedback and which system gives it. The look of each is the art bible's
(section 7) and the sound is Sound playback and mix's.

| Event | Visual Feedback | Audio Feedback | Priority |
|-------|----------------|---------------|----------|
| The active device changes | Every button picture on screen changes to the new device's (Interface foundation) | None | High |
| The pointer becomes free | The game's own pointer picture appears (art bible; not yet specified) | None | Medium |
| Capture starts | The slot shows that it is waiting, which device it expects and the time left (bindings screen) | A soft cue | Medium |
| An input is captured | The slot shows the new input (bindings screen) | A confirming cue | Medium |
| A clash moves or removes another binding | A message names the action affected (bindings screen) | The same confirming cue | High |
| A change is refused | A message gives the reason (bindings screen) | A refusal cue | High |
| The active controller is lost | A notice (Game flow and Interface foundation) | A cue that is heard even when the game is paused | High |
| An action on a prompt has no binding | A "not bound" mark in place of the button picture (Interface foundation) | None | Medium |

Nothing in this table is shown by colour alone.

## Game Feel

### Feel Reference

No particular game is named. The target is plain: looking with the mouse feels
like moving your own head, exactly as far as the hand moved, with no lag and no
easing; a button press feels like a switch, not a request. What it must not
feel like: a view that keeps gliding after the hand stops, a stick with a dead
middle, or a trigger that has to be squeezed to the end before anything happens.

### Input Responsiveness

The first row is this system's own promise. The others are whole-chain targets
that also depend on the systems named, and are provisional until those systems
confirm them.

| Action | Max Input-to-Response Latency (ms) | Frame Budget (at 60fps) | Notes |
|--------|-----------------------------------|------------------------|-------|
| Any press, to the moment other systems can read it | 0 added | 0 frames added | A press is readable in the same frame it is read from the device. This system never holds one back. |
| `attack`, `quick_spell`: press to first visible or audible response | 50 | 3 frames | Shared with Hero actions and Combat presentation and feedback. Provisional. |
| `look` with the mouse: hand movement to view movement | 33 | 2 frames | Shared with Party movement and camera. No smoothing anywhere in the chain. Provisional. |
| `move`: press to first movement | 50 | 3 frames | Shared with Party movement and camera, which owns any easing. Provisional. |
| `navigate`: press to focus moving | 50 | 3 frames | Shared with Interface foundation, which confirms it (`design/gdd/interface-foundation.md`, Game Feel). |
| Device change: input to new button pictures | 100 | 6 frames | Shared with Interface foundation, which confirms it as `device_swap_time` (its rule 29). |

These figures do not include the delay of the player's screen or device, which
the game cannot measure.

### Animation Feel Targets

None. This system has no animation.

### Impact Moments

None of its own. Controller vibration passes through this system (rule 20), but
when and how hard belongs to Combat presentation and feedback.

### Weight and Responsiveness Profile

- **Weight**: none. Any weight the game has comes from the acts themselves, in
  Hero actions and Combat presentation and feedback, never from the controls.
- **Player control**: complete. Movement and view respond at every moment,
  including while an act is under way.
- **Snap quality**: buttons are crisp and on or off. Sticks are smooth, with no
  step at the edge of the dead zone (formula 1).
- **Acceleration model**: this system adds none. The mouse is raw. The stick's
  curve shapes how far, not how fast it builds up.
- **Failure texture**: when a press does nothing, it must be because of a rule
  the player can see, such as no hero being ready. It must never be because the
  press was lost. That is what makes a "price if mistimed" fair.

### Feel Acceptance Criteria

These are questions for a playtest, not automated tests.

- [ ] Over a 30-minute session on each device, no tester reports a press that
      was dropped or arrived late.
- [ ] No tester describes looking, with mouse or stick, as "floaty", "laggy" or
      "slippery".
- [ ] No tester reports an act firing from a finger resting on a trigger.
- [ ] No tester notices the button pictures changing unless they changed device
      on purpose.
- [ ] The owner, playing the combat room on a controller and then on mouse and
      keyboard, rates both as about equally good. This is the concept's own
      go/no-go.

## UI Requirements

This system has no screen of its own. It needs these things from the screens
that Settings and Interface foundation will own.

| Information | Display Location | Update Frequency | Condition |
|-------------|-----------------|-----------------|-----------|
| The input bound to an action, as a picture for the active device | Every prompt, on every screen | When a binding or the active device changes | Always. A prompt is never written with a fixed key name. |
| A "not bound" mark | Prompts and the bindings screen | When a binding changes | The action has no binding on the active device |
| Every action, grouped by context, with its player-facing name and its two slots for each device. An action in several contexts is listed once, with all its contexts named, because it has one set of slots (rule 3) | Bindings screen | When a binding changes | Always |
| Which inputs are reserved | Bindings screen | Never changes | Shown, and visibly locked |
| Capture: that the slot is waiting, which device is expected, the time left, and for four or two buttons the direction asked for next (rule 8) | Bindings screen | Every frame during Capture | During Capture |
| The result of a clash: which action moved or lost its input, or which action a refused swap would have clashed with (rule 7) | Bindings screen | On each clash | Stays until the player's next input |
| The reason a change was refused | Bindings screen | On each refusal | Stays until the player's next input |
| Reset for one action, for one device, and for everything | Bindings screen | Not applicable | Always offered; "everything" asks first |
| Look sensitivity for mouse and for stick; invert for each axis on each device; dead zone for each stick; hold or toggle for each held action; vibration on or off and its strength | Options screen | When changed | Always. A change applies at once so it can be felt without leaving the screen. |
| That the active controller was lost | Game flow's pause | On the event | Until a device produces input |

Rules for those screens:

- Every step works on a controller alone, and on keyboard and mouse alone.
- Nothing depends on hovering.
- The bindings screen shows keyboard and mouse bindings and controller bindings
  whichever device is active, so a player can prepare one while using the
  other.
- Sizes, type and contrast follow the art bible, section 7.

## Cross-References

Rows with a file path name a written document. Rows for 5 Interaction and 28
Settings, which are not yet written, are claims those documents must confirm
or change.

| This Document References | Target GDD | Specific Element Referenced | Nature |
|--------------------------|-----------|----------------------------|--------|
| Attack and quick spell act through the hero who is up; one press makes one hero act | `design/gdd/game-concept.md` | Pillar 4's design test, as amended 2026-12-08 | Rule dependency |
| Controller and mouse and keyboard are equals | `design/gdd/game-concept.md` | The go/no-go line "the controller scores about as well as mouse and keyboard" | Rule dependency |
| Each mode, or each phase of a mode, names one context; Defeat has a Watching phase then a Menu phase | `design/gdd/game-flow.md` | Rule 11, the table of modes, and its phase wording | State trigger |
| Press times and this system's timers are on the interface clock | `design/gdd/game-flow.md` | Its clocks (rule 5 and the States table) | Rule dependency |
| Device and focus events lead to a pause | `design/gdd/game-flow.md` | Rule 17 | Ownership handoff |
| The world is stopped in every Menu and Conversation mode, so those contexts need no `move` or `look` | `design/gdd/game-flow.md` | Rule 11, the pause level of each mode | Rule dependency |
| `move` and `look` become walking and turning | `design/gdd/party-movement-and-camera.md` | Walk speed (its formula 3), turn speed (formula 1), degrees for each unit of mouse travel (formula 2), the tilt and its limit (rule 3) | Ownership handoff |
| `walk_slowly`, added under rule 19 | `design/gdd/party-movement-and-camera.md` | Its rule 7. Context Exploring; a held button; defaults in rule 5; player-facing name "Walk slowly", text key `action.walk_slowly.name`, in the form `design/gdd/interface-foundation.md` gives a key (its rule 32) | Ownership handoff |
| A pick of a hero who is not ready is refused | `design/gdd/hero-actions.md` | Rules 3, 4, 5 and 9: what "ready" means, who is up, stepping and picking | Rule dependency |
| A press with nobody ready is remembered for `press_memory` (0.15 s) and costs nothing; Hero actions reads the world clock in the frame it receives the press (rule 16) | `design/gdd/hero-actions.md` | Rule 8 | Rule dependency |
| `use` acts on something in reach | 5 Interaction (not yet written) | What can be used | Ownership handoff |
| Bindings and input options are stored | 28 Settings (not yet written) | The registry that systems join | Ownership handoff |
| Button pictures are drawn for the active device | `design/gdd/interface-foundation.md` | Rules 26 to 30: prompts, picture families, the "not bound" mark | Ownership handoff |
| Text entry and Capture start on request | `design/gdd/interface-foundation.md` | Rules 39 and 40: fields, drafts and the letter board. The bindings screen is system 35's | State trigger |
| Vibration is asked for | `design/gdd/combat-presentation-and-feedback.md` | Its rule 33: strength and length for seven causes; a stronger one replaces a weaker | Data dependency |
| Hero plates and button pictures | `design/art/art-bible.md` | Section 7, and section 9 item 6, which say every hero plate carries an input glyph | Rule dependency. Settled by the HUD's rules 23, 24 and 26 (Open Questions); the owner has not ruled. |

## Acceptance Criteria

Each criterion names the kind of proof it needs. **Logic** is an automated test
that feeds made-up device input and checks the result. **Integration** needs
this system and another running together, or a real device. **UI** needs a
kept screenshot. "Defaults" means a fresh install with no stored options.
Numbers are checked to within 0.001 unless a criterion says otherwise.

**Rules**

- [ ] **AC-01** (rule 1, Integration) **GIVEN** a keyboard, a mouse and a
  controller are connected and the context is Exploring, **WHEN** the player
  pushes the left stick forward, lets go, then holds W, changing no option in
  between, **THEN** the party moves forward both times.
- [ ] **AC-02** (rule 2, Logic) **GIVEN** the game's source, **WHEN** it is
  searched for reads of a key, a mouse button, a controller button or a stick
  outside this system, **THEN** none is found.
- [ ] **AC-03** (rule 3, Logic) **GIVEN** defaults and the context is Menu,
  **WHEN** the right trigger is pulled fully, **THEN** `attack` does not fire
  and `shown_hero_next` fires once.
- [ ] **AC-04** (rules 4 and 5, Logic) **GIVEN** defaults, **WHEN** every
  action's bindings are listed, **THEN** each action in the rule 4 table exists
  in its context and has exactly the inputs in the rule 5 table.
- [ ] **AC-05** (rule 5, Integration) **GIVEN** defaults and Exploring,
  **WHEN** the player presses, one at a time, the right trigger, the left
  trigger, the left mouse button and the right mouse button, **THEN** the
  actions fired are `attack`, `quick_spell`, `attack`, `quick_spell`, once
  each.
- [ ] **AC-06** (rule 6, Logic) **GIVEN** an action with two inputs bound,
  **WHEN** the first goes down, the second goes down, the first goes up, then
  the second goes up, **THEN** exactly one "pressed" is reported, at the first
  step, and exactly one "released", at the last.
- [ ] **AC-07** (rule 7, clash, Logic) **GIVEN** defaults, **WHEN** the player
  sets the first keyboard slot of `use` to the left mouse button, **THEN**
  `use` has the left mouse button, `attack` has E, and the result names
  `attack` as the action that moved.
- [ ] **AC-08** (rule 7, essential, Logic) **GIVEN** `attack` has the left
  mouse button as its only keyboard and mouse input and `open_map` has an empty
  second slot, **WHEN** the player sets that empty slot to the left mouse
  button, **THEN** the change is refused, the reason names `attack`, and no
  binding has changed.
- [ ] **AC-09** (rule 7, reserved, Logic) **GIVEN** the bindings list, **WHEN**
  the player tries to change or reuse Esc or the controller's Menu button,
  **THEN** the change is refused and both still mean `open_system_menu` in
  Exploring and Watching and `back` in Menu, Conversation and Text entry.
- [ ] **AC-10** (rule 7, device and context, Logic) **GIVEN** defaults,
  **WHEN** the keyboard binding of `use` is changed to F, **THEN** the
  controller binding of `use` is unchanged, `secondary` in Menu still has F,
  and no clash is reported.
- [ ] **AC-11** (rule 7, reset, Logic) **GIVEN** three changed bindings on each
  device, **WHEN** "reset keyboard and mouse" is chosen, **THEN** every
  keyboard and mouse binding equals its default and the three controller
  changes remain.
- [ ] **AC-12** (rule 8, Logic) **GIVEN** Capture is waiting on a keyboard
  slot, **WHEN** a controller button is pressed 2 s after Capture starts and
  then nothing, **THEN** the button is ignored, capture ends 5 s after it
  started (not 5 s after the button), the binding is as it was and the context
  is Menu. **AND WHEN** Esc is pressed during another capture,
  **THEN** it ends at once with nothing bound.
- [ ] **AC-13** (rule 9, Logic) **GIVEN** the controller is the active device,
  **WHEN** any key goes down, **THEN** the active device is keyboard and mouse
  in that same frame. **GIVEN** keyboard and mouse is active, **WHEN** a
  controller button goes down, **THEN** the active device is the controller in
  that same frame. **GIVEN** Capture is live, **WHEN** either happens, **THEN**
  the active device does not change.
- [ ] **AC-14** (rule 10, Integration) **GIVEN** keyboard and mouse is active
  in Exploring, **WHEN** Left Alt is held, **THEN** the pointer appears at the
  centre of the screen, moving the mouse does not change `look`, and a left
  click on empty screen fires no `attack`. **WHEN** Left Alt is let go,
  **THEN** the pointer is hidden and the mouse changes `look` again.
- [ ] **AC-15** (rule 12 and formula 8, Logic) **GIVEN** Menu, the starting
  values and 60 frames a second, **WHEN** `navigate` down is held for 1.05 s,
  **THEN** it fires exactly 8 times, each within one frame of 0, 0.40, 0.50,
  0.60, 0.70, 0.80, 0.90 and 1.00 s. **WHEN** it is held for 0.39 s, **THEN**
  it fires exactly once. **GIVEN** an interval of 0.03 s and 20 frames a
  second, **WHEN** it is held for 1 s, **THEN** no frame delivers more than
  one fire.
- [ ] **AC-16** (rule 13, Logic) **GIVEN** `free_pointer` is set to toggle,
  **WHEN** Left Alt is pressed and let go once, **THEN** the pointer stays
  free. **WHEN** it is pressed and let go again, **THEN** the mouse looks
  again.
- [ ] **AC-17** (rule 14, Integration) **GIVEN** defaults and the computer's
  keyboard layout set to AZERTY, **WHEN** the player presses the four keys in
  the positions of W, A, S and D on a QWERTY keyboard, **THEN** the party moves
  forward, left, back and right, and the prompts show Z, Q, S and D. This
  criterion waits on the first open question.
- [ ] **AC-18** (rule 15, Logic) **GIVEN** A is held, **WHEN** D goes down,
  **THEN** `move` points right. **WHEN** D goes up with A still held, **THEN**
  `move` points left.
- [ ] **AC-19** (rule 16, Logic) **GIVEN** a bound input goes down and up
  inside one frame, **WHEN** that frame is read, **THEN** "pressed" and
  "released" are both delivered, in that order, the press time earlier than the
  release time, and the action is readable by other systems in that same frame.
- [ ] **AC-20** (rule 17, Logic) **GIVEN** defaults and the right trigger held
  in Exploring, **WHEN** the context changes to Menu, **THEN** `attack` reports
  "cancelled" once and `shown_hero_next` does not fire. **WHEN** the trigger is
  let go and pulled again, **THEN** `shown_hero_next` fires once.
- [ ] **AC-21** (rule 18, Integration) **GIVEN** the left stick is held forward
  on the active controller, **WHEN** the controller disconnects, **THEN**
  `move` is (0, 0) in the next frame, one "active controller lost" event is
  reported, and the active device is still the controller. **GIVEN** W is
  held, **WHEN** the window loses focus and is brought back with a left click,
  **THEN** `move` is (0, 0) while out of focus and that click fires no
  `attack`.
- [ ] **AC-22** (rule 19, Logic) **GIVEN** a test action added by another
  system with a name, a context, a kind and a default for each device,
  **WHEN** the bindings are listed, **THEN** it is there, it can be rebound,
  and binding it to an input already used in its context produces the swap of
  AC-07.
- [ ] **AC-23** (rule 20, Logic) **GIVEN** vibration is turned off, or keyboard
  and mouse is the active device, **WHEN** vibration is asked for, **THEN**
  none is sent, and none is sent later when the setting or the device changes.

**States**

- [ ] **AC-24** (Blocked, Logic) **GIVEN** the context is Blocked, **WHEN** any
  input is pressed, **THEN** no action fires, and none fires because of that
  press when Blocked ends.
- [ ] **AC-25** (overlays, Logic) **GIVEN** the context is Exploring, **WHEN**
  Text entry or Capture is asked for, **THEN** the request is refused, a line
  is logged and the context is still Exploring.
- [ ] **AC-26** (Text entry, Logic) **GIVEN** defaults and a text field has
  focus, **WHEN** W is pressed, **THEN** the letter is typed and `navigate`
  does not fire. **WHEN** Space is pressed, **THEN** a space is typed and
  `confirm` does not fire. **WHEN** Enter is pressed, **THEN** `confirm` fires
  (ruling R55).
- [ ] **AC-45** (Watching, Logic) **GIVEN** the context is Watching, **WHEN**
  the inputs bound to `attack`, `move` and `use` are pressed, **THEN** none
  fires and none fires because of those presses when Watching ends. **WHEN**
  Esc or the controller's Menu button is pressed, **THEN**
  `open_system_menu` fires once.

**Formulas**

- [ ] **AC-27** (rule 11 and formula 1, Logic) **GIVEN** `dz_inner` 0.15 and
  `dz_outer` 0.95, **WHEN** stick_raw is 0, 0.15, 0.50, 0.95 and 1.42, **THEN**
  stick_scaled is 0, 0, 0.4375, 1 and 1.
- [ ] **AC-28** (formula 2, Logic) **GIVEN** an exponent of 1.5, **WHEN**
  stick_scaled is 0, 0.4375, 0.5 and 1, **THEN** stick_shaped is 0, 0.289,
  0.354 and 1. **GIVEN** an exponent of 1.0, **THEN** each output equals its
  input.
- [ ] **AC-29** (formula 3, Logic) **GIVEN** direction (0.8, -0.6),
  stick_shaped 0.289 and sensitivity 1.0, **WHEN** nothing is inverted,
  **THEN** look_rate is (0.231, -0.173). **WHEN** up and down is inverted,
  **THEN** it is (0.231, 0.173). **GIVEN** a full push right at sensitivity
  3.0, **THEN** it is (3.0, 0). **GIVEN** a centred stick, **THEN** it is
  (0, 0).
- [ ] **AC-30** (formula 4, Logic) **GIVEN** sensitivity 1.5 with up and down
  inverted, **WHEN** the mouse moves (24, -3), **THEN** look_distance is
  (36, 4.5). **WHEN** it moves 5000 sideways in one frame, **THEN** the value
  is 7500, not limited. **GIVEN** the same 1000 units of travel spread over 10
  frames or over 100 frames, **THEN** the summed look_distance is the same.
- [ ] **AC-31** (formula 5, Logic) **GIVEN** `trig_press` 0.25 and
  `trig_release` 0.15, **WHEN** the trigger reads 0.10, 0.25, 0.20, 0.15 in
  turn, **THEN** the button is up, down, down, up, with one "pressed" and one
  "released". **GIVEN** stored values of 0.25 and 0.30, **WHEN** they are
  loaded, **THEN** `trig_release` is 0.20.
- [ ] **AC-32** (formula 6, Logic) **GIVEN** W is held and the stick is pushed
  left with length 0.44, **THEN** `move` is (0, -1). **WHEN** W is let go,
  **THEN** it is (-0.44, 0). **GIVEN** W and D held and the stick centred,
  **THEN** its length is 1. **GIVEN** nothing held, **THEN** it is (0, 0).
- [ ] **AC-33** (formula 7, Logic) **GIVEN** the controller is active with the
  starting values, **WHEN** the mouse travels 6 units, **THEN** no switch.
  **WHEN** it travels 90 units inside 0.25 s, **THEN** a switch. **WHEN** it
  travels 90 units spread evenly over 1 s, **THEN** no switch. **GIVEN**
  keyboard and mouse is active, `dz_inner` 0.40 and `switch_stick_min` 0.30,
  **WHEN** stick_raw is 0.45, **THEN** no switch; **WHEN** it is 0.50,
  **THEN** a switch.

**Edge cases that could ship broken**

- [ ] **AC-34** (wheel, Logic) **GIVEN** defaults, **WHEN** the wheel turns one
  notch down, **THEN** `hero_next` is pressed and released in the same frame.
  **WHEN** five notches down arrive in one frame, **THEN** `hero_next` is
  pressed and released five times in that frame, in order.
- [ ] **AC-35** (same frame, Logic; ruling R97) **GIVEN** `attack` and
  `quick_spell` go down in one frame, the press of `quick_spell` arriving
  first, **THEN** both are delivered, `quick_spell` first. **GIVEN** the same
  frame with the press of `attack` arriving first, **THEN** `attack` is
  delivered first.
- [ ] **AC-36** (stored bindings, Logic) **GIVEN** a stored bindings file that
  cannot be read and no older copy of it that can, **WHEN** the game starts,
  **THEN** every binding is its default and one notice is raised; **AND
  GIVEN** a stored bindings file that cannot be read and an older copy that
  can, **THEN** the bindings are the older copy's and no notice is raised. **GIVEN** a stored file naming an action
  that does not exist, **THEN** that entry is dropped and the others are kept.
- [ ] **AC-37** (two devices, Logic) **GIVEN** W is held and the left stick is
  pushed fully forward, **THEN** the length of `move` is 1, not 2.

**Working with other systems**

- [ ] **AC-38** (with Party movement and camera and Hero actions, Integration)
  **GIVEN** defaults and Exploring, **WHEN** the player holds the left stick
  forward, turns with the right stick and pulls the right trigger, **THEN**
  `attack` fires and the party is still moving and turning in that frame and
  the next.
- [ ] **AC-39** (with Hero actions, Integration) **GIVEN** Hero actions reports
  that hero 3 is not ready, **WHEN** `hero_pick_3` is pressed, **THEN** this
  system delivers the press, the hero who is up does not change, and the
  player is shown why. Hero actions' AC-15 is the same test from its side.
- [ ] **AC-40** (with Interface foundation, UI) **GIVEN** a prompt for `use` is
  on screen with keyboard and mouse active, **WHEN** a controller button is
  pressed, **THEN** the prompt shows the bottom face button by the sixth drawn
  frame after the press (counted, not timed). ADVISORY: at 60 frames a second
  that is within 100 ms, Interface foundation's `device_swap_time` (0.1 s);
  the time stays advisory until the reference machine is named in the
  Milestone 1 architecture record (performance budget), as ruling R14 asks
  (ruling R57).
  **WHEN** the keyboard binding of `use` is changed to F and a key is pressed,
  **THEN** the prompt shows F. Evidence: a screenshot of each state.
- [ ] **AC-41** (controller parity, UI) **GIVEN** only a controller, **WHEN**
  the player opens the bindings screen, rebinds one action, resets it and
  returns to play, **THEN** every step can be done. **GIVEN** only a keyboard
  and mouse, **THEN** the same. Evidence: a screenshot of each step on each
  device.
- [ ] **AC-42** (with Game flow, Integration) **GIVEN** keyboard and mouse is
  the active device, **WHEN** Game flow moves from a mode mapped to Exploring
  to one mapped to Menu, **THEN** the pointer becomes free in that frame and
  Exploring actions stop firing. **GIVEN** the controller is the active device,
  **WHEN** the same happens, **THEN** the pointer stays Hidden and Exploring
  actions stop firing.

**Cost and data**

- [ ] **AC-43** (Logic) **GIVEN** every action bound and a controller
  connected, **WHEN** 1,000 frames run with input held steady after the first,
  **THEN** after the first frame this system makes no new memory allocations,
  reads each connected device once a frame, and sends no event when nothing
  changed. The time budget for this work is AC-56.
- [ ] **AC-44** (Logic) **GIVEN** `trig_press` is changed to 0.60 in the data
  and the game restarted with no change to code, **WHEN** the trigger reads
  0.55 and then 0.60, **THEN** the button is up and then down.

**Added at revision, 2026-12-12**

- [ ] **AC-46** (rules 3 and 7, one set of slots, Logic) **GIVEN** defaults,
  **WHEN** the controller's first slot of `confirm` is set to the right face
  button, **THEN** `confirm` has the right face button and `back` the bottom
  face button in Menu, Conversation and Text entry alike, the result names
  `back` as the action that moved, and `use` in Exploring still has the bottom
  face button. **WHEN** the context is then Conversation and the right face
  button is pressed, **THEN** `confirm` fires.
- [ ] **AC-47** (rule 16, the clock, Logic) **GIVEN** Menu, with Game flow's
  world clock stopped and the interface clock running, **WHEN** `navigate`
  down is held for 1.05 s at 60 frames a second, **THEN** it fires 8 times as
  in AC-15. **WHEN** Capture starts and nothing is pressed, **THEN** it ends 5 s
  later. **AND** two presses 1 s apart carry press times 1 s apart while the
  world clock has not moved.
- [ ] **AC-48** (rule 12, four directions, Logic) **GIVEN** Menu and defaults,
  **WHEN** the left stick is pushed so that after formula 1 it reads right
  0.60 and down 0.70, **THEN** `navigate` fires down. **WHEN** it reads right
  0.70 and down 0.60, **THEN** it fires right. **WHEN** it reads right 0.60 and
  down 0.60, **THEN** it fires down. **WHEN** the D-pad's up and right are held
  together, **THEN** it fires up. **GIVEN** down is held, **THEN** the first
  fire carries `repeat` false and the fire at 0.40 s carries `repeat` true.
  **WHEN** a held push slides from right-larger to down-larger, **THEN** down
  fires in that frame with `repeat` false.
- [ ] **AC-49** (States and Transitions 1, Defeat's phases, Integration)
  **GIVEN** keyboard and mouse is active and Game flow announces Defeat in its
  Watching phase, **WHEN** the inputs bound to `attack` and `use` are pressed,
  **THEN** none fires; **WHEN** Esc is pressed, **THEN** `open_system_menu`
  fires. **WHEN** Game flow announces Defeat's Menu phase while Enter is held,
  **THEN** the live context is Menu in that frame, the pointer is free, and
  `confirm` does not fire until Enter is let go and pressed again.
- [ ] **AC-50** (rule 18, held inputs after a return, Logic) **GIVEN** W held in
  Exploring, **WHEN** the window loses focus and regains it with W still held,
  **THEN** `move` is (0, 0) until W is let go and pressed again. **GIVEN** the
  left stick held forward, **WHEN** focus returns, **THEN** `move` points
  forward in that frame. **GIVEN** the active controller disconnects with the
  bottom face button held, **WHEN** it reconnects with the button still held,
  **THEN** `use` does not fire until the button is let go and pressed again.
- [ ] **AC-51** (rule 10, the wheel with the pointer free, Logic) **GIVEN**
  keyboard and mouse active, Exploring and Left Alt held, **WHEN** the wheel
  turns one notch down, **THEN** `hero_next` fires once.
- [ ] **AC-52** (States and Transitions 1, an overlay ended from outside,
  Logic) **GIVEN** Capture is live over Menu, **WHEN** Game flow changes the
  base context to Exploring, **THEN** Capture ends as cancelled, nothing is
  bound and the live context is Exploring in that frame. **GIVEN** Text entry
  is live over Conversation, **WHEN** the base context changes, **THEN** Text
  entry ends before the base changes.
- [ ] **AC-53** (the pointer's Let go state, Integration) **GIVEN** keyboard and
  mouse active in Exploring with the pointer Looking, **WHEN** the window loses
  focus, **THEN** the pointer is no longer kept inside the window and moving
  the mouse changes no `look`. **WHEN** focus returns by a left click, **THEN**
  the pointer is Looking again and the click fires no `attack`.
- [ ] **AC-54** (rule 13, `walk_slowly` as a toggle, Logic) **GIVEN**
  `walk_slowly` set to toggle, **WHEN** Left Shift is pressed and let go once,
  **THEN** `walk_slowly` stays Down; **WHEN** again, **THEN** it is Up. **GIVEN**
  it is Down, **WHEN** the context changes to Menu, **THEN** it reports
  "cancelled" and is Up on return to Exploring.
- [ ] **AC-55** (rule 11, no smoothing, Logic) **GIVEN** mouse sensitivity 1.0
  and nothing inverted, **WHEN** the mouse reports 10, 0, 40 and 0 units
  sideways on four frames in turn, **THEN** look_distance is 10, 0, 40 and 0 on
  those same frames.
- [ ] **AC-56** (cost in time, ADVISORY) **GIVEN** the target of 60 frames a
  second, **WHEN** this system's work is measured as in AC-43, **THEN** it
  averages under 0.2 ms a frame. ADVISORY until the reference machine is named
  in the Milestone 1 architecture record (performance budget).
- [ ] **AC-57** (rules 5 and 7, `delete`, Logic; ruling R97) **GIVEN**
  defaults and Text entry with keyboard and mouse active, **WHEN** Backspace
  is pressed, **THEN** the field erases one character and no `delete` action
  is delivered. **WHEN** a change to either keyboard slot of `delete` is asked
  for, **THEN** it is refused and the reason says the slot is fixed. **GIVEN**
  a controller button bound to `delete` and Text entry, **WHEN** it is
  pressed, **THEN** `delete` fires once.
- [ ] **AC-58** (rules 5 and 7 and States and Transitions 1, the letter
  board, Logic; ruling R30) **GIVEN** defaults, **THEN** `delete` has no
  controller binding; **WHEN** one is given and then cleared, **THEN**
  the change is not refused. **GIVEN** Conversation is the live context and Interface
  foundation reports a letter board open, **THEN** the live context is
  Menu; **WHEN** the left face button is pressed, **THEN** `secondary`
  fires; **WHEN** the right bumper is pressed, **THEN** `tab_next` fires.
  **WHEN** the board is reported closed, **THEN** the live context is
  Conversation again.

**Added after the second review, 2026-12-12**

- [ ] **AC-59** (rule 7, a swap that would make a new clash, Logic; ruling
  R54) **GIVEN** defaults, **WHEN** the first keyboard slot of `tab_next` is
  set to Backspace, **THEN** the change is made with no message, because
  `tab_next` (Menu) and `delete` (Text entry) share no context. **WHEN** the
  same slot is then set to Enter, **THEN** the change is refused, the message
  names `delete`, `tab_next` still has Backspace, `confirm` still has Enter
  and Space, and `delete` still has Backspace and Delete.
- [ ] **AC-60** (rules 7 and 8, capture of four buttons, Logic; ruling R56)
  **GIVEN** defaults and Capture on the second keyboard slot of `move`,
  **WHEN** I, K, J and L are pressed in turn, **THEN** `move` has I for up, K
  for down, J for left and L for right in that slot, and its first slot still
  has W, A, S and D. **GIVEN** a second Capture on that slot, **WHEN** U and O
  are pressed and then Esc, **THEN** the slot still has I, K, J and L. **GIVEN**
  Capture on that slot, **WHEN** the mouse travels 200 units in 0.1 s,
  **THEN** nothing is captured, a message says `move` cannot take the mouse,
  and Capture goes on. **GIVEN** the second keyboard slot of `look` holds I,
  K, J and L instead, with `look_sens_stick` 1.0 and nothing inverted,
  **WHEN** L is held, **THEN** `look` is a rate of (1, 0); **WHEN** L and I
  are held, **THEN** it is a rate of (0.707, -0.707).
- [ ] **AC-61** (rules 7 and 8, `navigate`, `delete` and the mouse on
  `look`, Logic; rulings R55 and R56) **GIVEN** Capture on a keyboard slot
  of `navigate`, **WHEN** I, K, J and L are pressed in turn, **THEN** that
  slot has I for up, K for down, J for left and L for right; **GIVEN**
  Capture on it again, **WHEN** the mouse travels 200 units in 0.1 s,
  **THEN** nothing is captured, a message says `navigate` cannot take the
  mouse, and Capture goes on. **GIVEN** the bindings screen, **THEN** no
  keyboard slot of `delete` is offered for Capture; **WHEN** a change of one
  to the X key is asked for directly, **THEN** it is refused as fixed
  (ruling R97). **GIVEN** Capture on the first slot of
  `look`, **WHEN** the mouse travels 200 units in 0.1 s from the frame
  Capture starts, with no frame between in which it is still, **THEN**
  nothing is captured; **WHEN** it is then still for one frame and travels
  200 units in 0.1 s, **THEN** the mouse's movement is captured.

**Not covered by a criterion, and why**

- A keyboard that cannot report three keys at once cannot be detected by
  software. It is checked by hand on the owner's keyboard (Open Questions).
- A store's software remapping the controller cannot be detected (Open
  Questions).
- "Feels right" is not testable here. Those questions are under Game Feel, for
  a playtest.
- AC-17 and AC-39 cannot be run until the question or the system they name is
  settled.

## Open Questions

The project has no dates, so each deadline is the piece of work that needs the
answer.

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| Can the pinned engine rebind at run time, bind a key by its position, report the letter a keyboard prints on that position, and tell controller makes apart for button pictures? NOT SOURCEABLE: `docs/engine-reference/godot/modules/input.md` does not cover any of the four. Rules 7, 9 and 14 assume yes. The record is a gate: no story for rules 7, 9 or 14, and no run of AC-17, starts before it. If an answer is no: without run-time rebinding, rule 7 and the bindings screen wait for a custom layer the record must size; without binding by position, rule 14 falls back to QWERTY letters and AC-17 is withdrawn; without the printed letter, prompts show QWERTY letters (the Edge Case under Keyboards); without makes told apart, rule 9's prompts use one neutral family of pictures. | Technical director, in an architecture decision record | Before the first story for this system | Open |
| Do the starting values in Formulas suit the owner's own controller, mouse and keyboard? None has been measured. | Owner | In the combat room | Open |
| Does the controller need a direct way to pick a hero? It has none by default; the d-pad is free. | Owner | In the combat room | Open |
| The art bible (section 7, and section 9 item 6) says every hero plate carries an input glyph. With two act buttons for the hero who is up, a plate needs a mark for who is up instead. Should the art bible change? | Owner and art director | Before the HUD is designed | Decided 2026-12-12 by the HUD's rules 23, 24 and 26: the yoke marks who is up and carries the two act buttons; each plate carries its own pick key where one is bound. The art bible's item is marked. The owner has not ruled |
| What does the player see as the name for "quick spell"? It must be this game's own term. | Owner and writer | Before Hero actions is approved | Open. Hero actions (2026-12-12) gives every hero a second act, not only the casters, and proposes "Strike" and "Art" as the player's words for the two; the owner has not seen it |
| Is a press made with nobody ready remembered, and for how long? Does a press at the wrong moment cost anything? | 8 Hero actions | When Hero actions is designed | Closed 2026-12-12 by Hero actions, rules 7 and 8: one press is remembered for 0.15 s. A press that begins an act costs the whole act; a press that begins nothing costs nothing. The owner may overrule |
| Is 50 ms from press to first response the right target for an act? | 8 Hero actions and 31 Combat presentation and feedback | When each is designed | Open. Hero actions adds no delay: the act begins in the frame of the press (its rule 7). The HUD and 31 both hold to 50 ms (31's rule 13, `sound_start_ms`). Whether the figure is right is the combat room's to say |
| The Menu and Conversation contexts carry no `move` or `look` (rule 3). If the world keeps running while a menu or a conversation is open, the party cannot step away, which works against Pillar 4's "can always reposition". Does the world stop in those modes, or should `move` and `look` stay live in them? | 6 Game flow, with the owner | When Game flow is designed | Resolved 2026-12-08. The owner chose "Yes, the world freezes (Recommended)" for menus, the map and conversations (`design/gdd/game-flow.md`). The contexts stay as they are. |
| Should Game flow list this system as a dependency? Do the three `open_` actions go to each menu or to Game flow? | 6 Game flow | When Game flow is designed | Resolved 2026-12-08. Game flow depends on this system and reads `open_system_menu`; each other `open_` action is read by the system that owns that screen. |
| Does a staged entrance need a context of its own, for example to skip it? | 39 Staged entrances | When it is designed | Partly resolved 2026-12-08. The Watching context was added; skipping is offered from the pause menu, so it needs no action. What skipping does stays with system 39. |
| Are there actions for jumping or other vertical movement, the journal, quick use of an item, or resting? | 2, 40, 22 and 15 | When each is designed | Open |
| How does a player on a controller type into a text field? | 29 Interface foundation | When it is designed | Resolved 2026-12-12: a letter board built from the kit, in the Menu context (`design/gdd/interface-foundation.md`, rule 40). |
| With the pointer free, does clicking a hero's plate pick that hero? | 30 HUD and 8 Hero actions | When each is designed | Answered 2026-12-12: yes (the HUD's rule 26). Hero actions' rule 9 lets another system ask for a pick by slot, refused for an unready hero like any pick |
| Should there be a walk toggle, ready-made one-handed layouts, or a way to lock button pictures to one device? | 42 Accessibility options | When it is designed | Open |
| What does the game's own pointer look like? | Art director | Before the first interface mock-up | Partly resolved 2026-12-12: `design/gdd/interface-foundation.md`, rule 45, proposes a plain worked wedge in Parchment with an Ink keyline. Nothing is drawn. |
| If the store's software remaps the controller, prompts can be wrong. Is anything to be done? | 44 Store platform integration | When it is designed | Open |
| Some keyboards cannot report certain three-key holds. Do the defaults work on the owner's keyboard? | Owner | In the combat room | Open |
| An action in several contexts: one action or one per context? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: one action, one set of slots shared by all its contexts; a clash is checked wherever the two actions share a context (rules 3 and 7). |
| What are `delete`'s defaults, and is it essential? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: Backspace and Delete; on the controller the left face button, the letter board's erase; essential (rules 5 and 7). Changed the same day by the next row. |
| On a controller's letter board, which action erases, and in which context is a board opened from Conversation? | This document with 29 Interface foundation | Now | Decided 2026-12-12 at the cross-document review (ruling R30): the board erases with `secondary` and turns its page with the tab actions; while a board is open the live context is Menu, whatever mode opened it. `delete` belongs to Text entry on keys, has no controller default and is essential on the keyboard only (rules 5 and 7; States and Transitions 1; AC-58). Stands until the owner overrules it. |
| Which clock do press times and this system's timers use? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: the interface clock; world-clock readers convert in the frame they receive a press (rule 16). |
| Which way does a diagonal `navigate` go? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: four directions, the larger absolute axis wins, vertical on a tie, with a `repeat` flag on each fire (rule 12). |
| How does a mode with two input contexts, such as Defeat, work? | This document with 6 Game flow | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: a mode may declare phases, each mapped to one context (States and Transitions 1). |
| Do several wheel notches in one frame give one press or several? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: one press for each notch, none lost (Edge Cases, the mouse wheel). The wheel keeps its Exploring actions while `free_pointer` is held (rule 10). |
| After the window regains focus or a controller returns, does a held key or stick count? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: keys and buttons wait for a fresh press, sticks count at once (rule 18). |
| Do the reserved inputs and pointer clicks take binding slots? Is the stick threshold for a button raw or after the dead zone? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: reserved inputs sit outside the slots, a click on a piece is Interface foundation's and no binding, right mouse button is `back`'s slot; `stick_press` (0.30–0.90) and `capture_stick_min` are measured after formula 1 (rules 5, 6, 8; formula 5). |
| Can a swap on a clash give the moving action an input a third action holds in another of its contexts? | This document | Now | Decided 2026-12-12 after the second review (ruling R54): no. Such a swap is refused, the message names the other action, and nothing changes (rule 7; Edge Cases, Rebinding; AC-59). Stands until the owner overrules it. |
| In Text entry, does Space, or any key that types, fire `confirm`, `back` or `delete` when bound to them? | This document | Now | Decided 2026-12-12 after the second review (ruling R55): no. A key that types a character types it, whatever it is bound to; the three actions fire only from keys that type nothing and from the controller; Space is a typing key (States and Transitions 1; Edge Cases, Text entry; AC-26). Stands until the owner overrules it. |
| What can each axis action be bound to, and how is a set of four buttons captured? | This document | Now | Decided 2026-12-12 after the second review (ruling R56): `move` and `look` take one stick or four buttons, and only `look` the mouse's movement; `scroll` takes the wheel or two buttons, and keeps its default right stick as the named exception; buttons are captured one direction at a time, up, down, left, right, and a capture given up part way leaves the old binding whole (rules 7 and 8; AC-60). Four buttons on `look` give a rate, as a stick pushed fully. Stands until the owner overrules it. |
| How is AC-40's prompt change measured? | This document | Now | Decided 2026-12-12 after the second review (ruling R57): by a count of drawn frames, six; the 100 ms figure is ADVISORY until a reference machine is named (ruling R14). Stands until the owner overrules it. |
| What does "the stored bindings cannot be read" mean, now that Settings keeps an older copy of each file? | This document with 28 Settings | Now | Decided 2026-12-13 by ruling R99 (ADR-0015): a damaged file with a readable older copy gives the older copy's bindings and no notice; only when neither can be read are the defaults used and the player told once (Edge Cases; AC-36). Stands until the owner overrules it. |
