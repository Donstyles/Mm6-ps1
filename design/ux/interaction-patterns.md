# Interaction Pattern Library

> **Status**: In Design (every pattern Draft; revised after independent review, 2026-12-12)
> **Author**: ux-designer (agent), on the owner's standing instruction to decide
> **Last Updated**: 2026-12-12
> **Version**: 1.1
> **Engine**: Godot 4.7
> **Platform**: PC (Steam, Epic). Keyboard and mouse, and controller, as equals; no touch
> **UI Framework**: Not decided. Which Godot node the kit is built on is for the architecture record on the interface layer (ADR-0011, not yet accepted)
> **Related Documents**:
> - `design/gdd/interface-foundation.md`: the kit, its rules and figures. This library is built on it and never restates its figures differently
> - `design/gdd/hud.md`, `design/ux/hud.md`: the HUD's patterns
> - `design/art/art-bible.md`: Section 7 and the amendment of 2026-12-12 (the look of every piece)
> - `design/accessibility-requirements.md`: the Standard tier these patterns serve
> **Template**: Interaction Pattern Library
> **GDDs as at**: commit `6cdc97d` (after ruling R95)

> **Why this document exists**: so that each screen spec can say "uses the
> Notice pattern" and mean one behaviour. Interface foundation (system 29)
> already fixes the kit's behaviour as rules; this library gives each
> recurring use a name, says when to use it and when not, and adds the few
> details no GDD settles. Where this library and Interface foundation seem to
> differ, Interface foundation's rule governs and the difference is a fault
> to report.

---

## Overview

**The game's interface in one paragraph.** Every screen and the HUD are made
of the same painted things: oak boards, bright and old brass, glass, leather
and vellum, lettered in ink by three outline faces (Interface foundation,
rules 6, 7, 35; art bible, amendment of 2026-12-12). They answer the hand at
once: a state changes in the frame, a screen is whole on its first frame and
settles in 0.12 s, it is gone in one frame, and every press acts or says why
(Interface foundation, rules 20, 21, 42, 44). A controller, the keyboard and
the mouse are equals: one focus, drawn by one brass hand, whichever device
moved last (rules 11 to 17). No meaning is carried by colour, by sound or by
movement alone.

**Scope today.** The combat room has four kinds of screen: the HUD over the
running world; two panels Game flow owns, the bare pause screen and the
stand-in Defeat's bare screen (Game flow, rule 11 notes and rule 11b); the
notices of Game flow's rules 17 and 18; and the loading screen. Patterns that
later screens will use (the hero sheet, the pack, shops, saving, the map,
the options and bindings screens) are written now so those screens start
from them, and are marked **Not yet used**.

**Ten rules every pattern obeys** (each is a GDD rule, cited):

1. Everything is a kit piece; a screen that needs a new one adds it to the
   kit with every state (Interface foundation, rule 6).
2. Every focusable piece is in one of five states, each told by shape as well
   as tone (rule 7).
3. One focus; whichever device moved last decides it (rule 11).
4. An unavailable piece keeps its place, takes focus and says why (rule 8).
5. Nothing by pointer alone, by hover alone or by drag alone (rule 17).
6. Every press on a screen answers in the frame it is read (rule 44).
7. A prompt names an action, never a key (rule 26).
8. Every word comes from a keyed table (rule 31).
9. Lettering always sits on a plate, never on the world (rule 37).
10. Nothing fades, blurs, bounces, overshoots, glows or pulses, and nothing
    spins continuously: the Working Mark turns in eight steps and keeps its
    brightness. Nothing flashes more than `flash_max`, 3, times a second
    (rule 42; HUD rule 37).

### How to Use This Library

**If you are designing a screen**: browse the Pattern Catalog Index first.
Name every piece's pattern in your spec. A screen spec states the eight
things of Interface foundation rule 19 (name, mode, form, first piece, what
`back` does at the last level, what `secondary` does, which prompt-row
actions it uses, whether focus is remembered); this library does not
replace that list. If no pattern fits, add one here, with all its states,
before the spec that uses it.

**If you are implementing a screen**: the pattern here, and the Interface
foundation rule it cites, are the whole behaviour. Figures are named by
their knob; the value is in the GDD's Tuning Knobs. Implementation notes are
deferred until the interface-layer record (ADR-0011) is accepted; until then
no entry names a Godot node.

**If you are reviewing a screen spec**: every interactive element names a
pattern from this library or carries its own full specification. The first
screen specs (the pause panel, the Defeat panel, the notices, the loading
screen) must each be checked against this library when written, and any
difference logged here or in the spec.

**If you are changing a pattern**: list its "Used In" screens, check each,
and change this document with the implementation. A pattern that rests on a
GDD rule changes only when the GDD does.

**Depth of entries.** Every entry has When to Use, When NOT to Use and
Accessibility. Patterns used in the combat room carry a full specification,
and those with states carry a state table. Entries marked "Not yet used" carry
one-line fields until their screens are designed, except Toggle, Stepper,
Slider and List row, which have state tables because the pause screen's
options will need them first.

---

## Pattern Catalog

### Pattern Catalog Index

Status: every pattern is **Draft** (specified, not yet built). "Used In" names
combat-room screens; "Not yet used" names the later screens that will use it.

| Pattern Name | Category | Description | Used In (Screens) | Status |
|-------------|----------|-------------|------------------|--------|
| **Placement and frames** | | | | |
| Edge-Anchored Piece | Layout | A piece laid over the world, anchored to an edge or corner of the edge frame | HUD | Draft |
| Sheet-Frame Layout | Layout | A screen laid out once inside the 640 by 360 sheet frame | Pause panel, Defeat panel, notices, loading screen | Draft |
| **Focus and acting** | | | | |
| Brass Hand Focus | Navigation | The one sign of focus on screens; on the HUD it means only the hero who is up | Pause panel, Defeat panel, notices; HUD yoke | Draft |
| Spatial Navigation | Navigation | How `navigate` moves focus, wraps and repeats | Pause panel, Defeat panel, notices | Draft |
| Pointer Focus and Click | Input | How the pointer takes focus and how a click acts | Pause panel, Defeat panel, notices, HUD (plates, corner key) | Draft |
| Choice | Input | A line of words that acts on `confirm` | Pause panel, Defeat panel, notices | Draft |
| Unavailable Piece with Reason | Feedback | A piece that cannot be used stays, takes focus and says why | Pause panel (draught rows) | Draft |
| Reason Line | Feedback | The one fixed line on a screen that says why, or shows shortened words in full | Pause panel, Defeat panel | Draft |
| Back and Escape | Navigation | What `back` closes, and the reserved inputs | Pause panel, Defeat panel, notices | Draft |
| **Prompts** | | | | |
| Button Picture | Feedback | The picture of the input bound to an action on the active device | Prompt rows, HUD yoke, HUD corner key, say line | Draft |
| Not Bound Mark | Feedback | The tile shown when an action has no input on the active device | Prompt rows, HUD yoke | Draft |
| Prompt Row | Navigation | The fixed row of action prompts at the foot of a screen | Pause panel, Defeat panel, notices | Draft |
| Inline Button Picture | Feedback | A button picture placed in running words by naming the action | Say line (interaction prompt); later, onboarding text | Draft |
| **Controls** | | | | |
| List | Layout / Input | A scrolling column of rows with "more" marks and an empty row | Pause panel | Draft |
| Toggle (Brass Bolt) | Input | On or off | Not yet used: options screen | Draft |
| Stepper | Input | One of a few named values, changed with left and right | Not yet used: options screen (text size, `aim_mark`, `bright_effects`) | Draft |
| Slider | Input | A value in whole steps | Not yet used: options screen (volumes, sensitivity, `view_fov`) | Draft |
| Option Row, Applied at Once | Input | An option whose effect is seen without leaving the screen | Not yet used: options screen | Draft |
| Grid | Layout / Input | Rows and columns of cells | Not yet used: pack, letter board, spell book | Draft |
| Tabs | Navigation | Pages of one sheet | Not yet used: hero sheet, options | Draft |
| Text Block | Layout | Wrapped reading text that scrolls | Not yet used: account of a blow, item text, journal | Draft |
| Text Field and Draft | Input | One line of typed words, kept or dropped | Not yet used: party creation, save names | Draft |
| Letter Board | Input | Typing on a controller | Not yet used: party creation, save names | Draft |
| Pick Up and Put Down | Input | The keyed equal of a drag | Not yet used: pack, equipment | Draft |
| Capture a Binding | Input | Waiting for the next input on the bindings screen | Not yet used: bindings screen | Draft |
| Shown Hero Switch | Navigation | Turning a hero screen to another hero | Not yet used: hero sheet, pack | Draft |
| Number with Breakdown | Data Display | A figure that can be asked about, showing what makes it up | Not yet used: hero sheet | Draft |
| Compare on Focus | Data Display | What a choice would change, shown before it is taken | Not yet used: pack, service screens | Draft |
| **Screens** | | | | |
| Panel | Modal / Overlay | A plate smaller than the sheet frame over the held world | Pause panel, Defeat panel | Draft |
| Sheet | Modal / Overlay | A screen that fills the display, a thing lying on a table | Not yet used: hero menus, map, journal, title | Draft |
| Screen Arrival and Leaving | Navigation | Whole on its first frame, settles, gone in one frame | Pause panel, Defeat panel, notices | Draft |
| Screen Swap | Navigation | One screen replaced by another with no running frame between | Not yet used: hero menus to map, conversation to service | Draft |
| Notice | Modal | A small panel that must be answered, with a safe choice | Load failed, load stalled | Draft |
| Any-Input Notice | Modal | A notice answered by the first meaningful input from any device | Controller lost | Draft |
| Confirm Before Loss | Modal | A notice raised before anything the player made is discarded | Not yet used: reset bindings (all), overwrite a save, drop an item | Draft |
| Working Mark | Feedback | A mark turning in eight steps while the game is busy | Loading screen | Draft |
| **Words over the world** | | | | |
| Message Slip | Feedback | Words that show and go without being answered | HUD | Draft |
| Answer Slip (Say Line) | Feedback | The answer to the player's own press, above the party | HUD | Draft |
| Look Tag (Read) | Data Display | The name and words of the thing looked at | HUD | Draft |
| **Game-specific displays** | | | | |
| Glass Tube with Tide Mark | Data Display | A level in a glass tube, with a rider marking a loss | HUD | Draft |
| Action Shape | Data Display | A hero's hand told by outline | HUD | Draft |
| Stepped Clock | Data Display | Time left in at most four steps; what is left is what is there | HUD (studs, collar, condition clocks) | Draft |
| Condition Mark with Tally | Data Display | A condition's shape, rank pips and clock; a tally for more | HUD (plates, read) | Draft |
| Band by Silhouette | Data Display | A state shown as a change of a board's outline | HUD | Draft |
| Picture Swap | Data Display | A portrait changes only by swapping one whole painting | HUD | Draft |
| Struck Piece (Movement with a Still Equal) | Feedback | A short knock, reel or jolt, each with a still sign that replaces it | HUD | Draft |
| Edge Mark | Feedback | A wedge at the picture's side for the side a blow came from | HUD (Combat presentation's piece) | Draft |
| Aim Mark | Feedback | A brass mark at the middle only while a press would aim | HUD | Draft |
| Harm Chip | Feedback | A figure on vellum at a blow, only with `harm_numbers` On | Over the world (Combat presentation's piece) | Draft |
| Corner Key | Input | A brass key tile on a vellum tag in a lower corner that opens a screen | HUD | Draft |
| **Standards** | | | | |
| Missing Key | Feedback | A key with no words shows itself in brackets | All (development fault) | Draft |

---

## Patterns

Each entry: what it is, the rules it rests on, what this library adds, when to
use it, when not, and its accessibility duty. "IF" is Interface foundation;
"HUD" is the HUD GDD; "CPF" is Combat presentation and feedback.

### Placement and frames

#### Edge-Anchored Piece

**Category**: Layout · **Used In**: HUD

**Description**: A piece laid over the running world is placed against the
**edge frame**: as tall as the canvas, as wide as the canvas up to sixteen
ninths of its height, centred, with pieces `edge_margin` in from its edges
and corners (IF rules 3 and 4, formula 3).

**Specification**:
- Anchored to an edge, a corner, or another HUD piece; never to screen
  pixels (HUD rule 4).
- Sizes in interface units; a unit is `ui_scale` screen pixels, which need
  not be whole (IF rule 2).
- On a taller screen the edge frame grows in height and each piece keeps its
  distance from its own edge; on a wider screen the frame stays 16:9 and
  centred (HUD Edge Cases). The edge frame's height is `canvas_h`, 360 to 480
  units on the supported shapes (IF rule 5; rulings R88 and R91).
- Over a running world no piece spans the width or height of the edge frame:
  the owner's "No full opaque bands" (IF rule 10).

**When to Use**: anything shown while the party explores or fights.
**When NOT to Use**: any screen; screens use Sheet-Frame Layout.
**Accessibility**: the frame keeps every piece near the middle on very wide
screens, so the plates and the map are never a turn of the head apart.

#### Sheet-Frame Layout

**Category**: Layout · **Used In**: pause panel, Defeat panel, notices, loading screen

**Description**: Every screen is designed once inside the **sheet frame**,
640 by 360 units, centred on the canvas (IF rule 4).

**Specification**:
- A sheet's ground runs on to the canvas edges; its content stays in the
  sheet frame (IF rule 10).
- A panel and a notice sit inside the sheet frame.
- Rows of one hand line are `hand_line_pitch`, 20 units (IF rule 35).

**When to Use**: every screen.
**When NOT to Use**: HUD pieces, which use Edge-Anchored Piece.
**Accessibility**: one layout scaled whole keeps every target and letter at
the same share of the screen on every display (IF rule 2).

### Focus and acting

#### Brass Hand Focus

**Category**: Navigation · **Used In**: pause panel, Defeat panel, notices; on the HUD, the yoke only

**Description**: The one sign of focus: a small brass drop with a point
(IF rule 7). Beside a line of words it lies at the left, pointing right, and
the words turn madder over one pen stroke. Above a tile, cell or picture it
points down and the piece's metal is brighter.

**Specification**:
- Exactly one piece has focus while a screen is open, on every device (IF
  rule 11). A covered screen keeps its focus in memory and draws it at Rest,
  so two hands are never seen (IF rule 23).
- Where focus starts, returns and is kept: IF rules 14 and 15. An empty list
  shows one Unavailable row with the list's "nothing here" words, and focus
  rests on it.
- On the HUD there is no focus. The brass hand there means one thing only,
  the hero who is up (HUD rule 23), and it is never drawn for the pointer (IF
  rule 11 and HUD rule 26, which say the same since ruling R95).

| State | Where | Look | Duration | Audio |
|-------|-------|------|----------|-------|
| On a line of words | A screen | Hand at the left pointing right; madder ink; one stroke under | While focused | Focus tick on arrival |
| On a tile, cell or picture | A screen | Hand above pointing down; metal brighter | While focused | Focus tick on arrival |
| Remembered, under a covering screen | A screen under another | Drawn at Rest; no hand | Until uncovered | None |
| Pressed | A screen | Hand driven up to the words, stroke heavy; or the tile set into its seat | `press_time` | The act's cue |
| "Up" on the HUD | The yoke, over a plate | Hand pointing down at the plate, between the two glyphs | While that hero is up | Up tick at the slot's note (HUD rule 38) |

**When to Use**: every screen; the HUD's yoke.
**When NOT to Use**: anything the pointer is over on the HUD (a key gets
brighter metal, a plate nothing; IF rule 11, HUD rule 26).
**Accessibility**: focus is told by a shape that moves, a change of ink and a
stroke, never by colour alone; drawn on both devices.

#### Spatial Navigation

**Category**: Navigation · **Used In**: pause panel, Defeat panel, notices

**Description**: Each fire of `navigate` moves focus one piece in that
direction (IF rule 12; Input and bindings rule 12).

**Specification**:
- A named neighbour wins; else the nearest piece that way (IF formula 4).
- A list or grid wraps only when nothing lies beyond it, and never on a fire
  marked `repeat` (ruling R63).
- Outside a list or grid with nothing that way, focus stays: one of the two
  silent cases (IF rule 44).
- Left and right on a Stepper or Slider change its value, not focus.
- Repeat: first fire, then `nav_repeat_delay`, then every
  `nav_repeat_interval` (Input and bindings, rule 12).
- The focus tick plays at most once in the gap in force (IF rule 41).

**When to Use**: every screen.
**When NOT to Use**: the HUD, where nothing is reached by `navigate` (HUD
rule 26).
**Accessibility**: every screen is fully usable from the keyboard alone and
the controller alone; the no-wrap-on-repeat rule stops a held key from
cycling past the end unseen.

#### Pointer Focus and Click

**Category**: Input · **Used In**: every screen; HUD plates and corner key

**Description**: On a screen the pointer moves the same focus. A click acts
on release. Over the running world, the pointer never takes focus.

**Specification**:
- Moving onto a focusable piece gives it focus, once `pointer_wake` units of
  movement have summed; a resting pointer never takes focus (IF rule 13).
- A click gives focus at once; it acts on release over the piece it went down
  on. A press dragged off does nothing (IF rule 16).
- Two acts in one frame: the earlier acts, the later is dropped with no cue
  (ruling R62).
- The pointer is the game's quill, moving by single screen pixels with no
  trail (IF rule 45). It changes shape only over a text field.
- Over the running world the pointer exists only while `free_pointer` is
  held or toggled (Input and bindings, rule 10). Then a corner key under it
  has its metal drawn brighter and no hand, and a plate shows nothing until
  it is clicked (IF rule 11 and HUD rule 26; ruling R95).

| State | On a screen | On a HUD corner key | On a HUD plate |
|-------|-------------|---------------------|----------------|
| Pointer away | Focus wherever the last device put it | Rest | Rest |
| Pointer over, moved `pointer_wake` | The piece takes focus: its Focused look, focus tick | Metal brighter; no hand; no sound | No change |
| Pressed (button down) | Pressed look for `press_time` | Tile set into its seat for `press_time` | Pressed look for `press_time` |
| Released over the same piece | Acts | Does what its action does (opens the pause panel) | Sends a pick of that slot (HUD rule 26) |
| Released elsewhere | Nothing | Nothing | Nothing |

**When to Use**: every screen, and the HUD's plates and keys while the
pointer is free.
**When NOT to Use**: as the only way to do anything (IF rule 17).
**Accessibility**: every click has a bound action that does the same; no
hover is ever needed to learn anything.

#### Choice

**Category**: Input · **Used In**: pause panel (resume, quit, draught rows), Defeat panel, notices

**Description**: A line of words in the hand face that acts on `confirm`.

**Specification**:

| State | Visual | Input | Response | Duration | Audio |
|-------|--------|-------|----------|----------|-------|
| Rest | Ink on vellum | | | | |
| Focused | Madder, one stroke under, brass hand at left | Focus arrives | Reason line and prompt row describe it | Instant | Focus tick |
| Pressed | Focused look, hand driven up to the words, stroke heavy | `confirm` down, or click down | `confirm` acts on the press; a click on release | `press_time` | Confirm cue, or the screen's own |
| Unavailable | Faded ink, one stroke through | | | | |
| Unavailable with focus | As Unavailable, with the hand | `confirm` | Nothing happens; reason line says why | Instant | Refusal cue |

Source: IF rule 7 and States and Transitions 1. A choice takes `text_growth`,
40%, more room than its English words; words that still do not fit end in an
ellipsis and show in full on the reason line (IF rule 37).

**When to Use**: any act on a screen.
**When NOT to Use**: a value (use Toggle, Stepper or Slider).
**Accessibility**: at least `min_target`, 16 units, high (IF rule 9); a row of
one hand line is 20.

#### Unavailable Piece with Reason

**Category**: Feedback · **Used In**: pause panel (draught rows refused with `nobody_up`, `no_draughts`, `at_limit`; Hero actions rule 24a)

**Description**: A piece that cannot be used now is drawn Unavailable, keeps
its place and takes focus; while it has focus the Reason Line says why
(IF rule 8).

**Specification**: `confirm` on it plays the refusal cue and does nothing
else. Its reason is a whole sentence from a text key (for the draught rows,
`act.draught.refused.<reason>`, Hero actions UI Requirements). States are
Choice's last two rows.

**When to Use**: any piece that exists on the screen but cannot act now.
**When NOT to Use**: hiding a piece that cannot be used; skipping it in
navigation.
**Accessibility**: the stroke, not the faded ink's 4.2:1, carries the state;
the reason is words, so it reaches a player who cannot tell the inks apart.

#### Reason Line

**Category**: Feedback · **Used In**: pause panel, Defeat panel

**Description**: One fixed place on every screen that says why the focused
piece cannot be used, or gives its full words when they were shortened (IF
rule 8, rule 37, UI Requirements).

**Specification**:
- **Place (decided here, P1)**: directly above the Prompt Row, the full width
  of the panel or sheet content, inside the same frame. Its room is kept
  whether or not it has words, so nothing moves when it fills.
- The reading face's italic in note ink, at the player's text size (IF rule
  35). It wraps; its kept room is one line at Standard, and grows upward when
  a reason needs more, never covering a focusable piece.
- Empty when the focused piece is usable and its words are whole.
- On the HUD the same job is done by the Answer Slip.

**When to Use**: every screen.
**When NOT to Use**: for help text that is not a reason; that belongs in a
Text Block.
**Accessibility**: note ink is 6.7:1 on vellum; the line follows the
player's text size; it is in one place, so the eye learns where to look.

#### Back and Escape

**Category**: Navigation · **Used In**: every screen

**Description**: `back` closes the topmost open thing: a notice if one shows,
else the letter board, else the screen (IF rule 16).

| Device | Input | Behaviour |
|-------|-------|---------|
| Keyboard | Esc (reserved); also `back`'s rebindable slots | In Menu, Conversation and Text entry: `back`. In Exploring and Watching: `open_system_menu` (Input and bindings, rule 7) |
| Mouse | Right button (default second slot of `back`) | `back` |
| Controller | Right face button; Menu button (reserved) | As keyboard |

**Rules**: every screen states what `back` does at its last level (IF rule
19). On a notice `back` chooses the safe choice (IF rule 24). `back` never
discards something the player made without a notice, except a draft (IF rule
16). On the bare pause panel `back` is resume (Game flow, UI Requirements);
on the Defeat panel it is "Try again" (Game flow, rule 11b).

**When to Use**: every screen.
**When NOT to Use**: to discard something the player made; that needs a
notice first, except a draft (IF rule 16).
**Accessibility**: Esc and the Menu button are reserved, so the way out can
never be unbound (Input and bindings, rule 7).

### Prompts

#### Button Picture

**Category**: Feedback · **Used In**: prompt rows, HUD yoke, HUD corner key, say line

**Description**: The picture of the first slot bound to an action on the
active device (IF rules 26, 27).

**Specification**:
- Families: keyboard (a brass key tile with the player's own layout's letter),
  mouse, controller by position (round brass studs), controller by maker
  where known and complete (IF rule 27).
- Changes within `device_swap_time` when the device changes; keeps the width
  of the widest picture any device has for that action (IF rule 29).
- No words ever name a key or button (IF rule 26).

**When to Use**: wherever the player must know which input does an action.
**When NOT to Use**: as a click target smaller than `min_target`; a picture on
the HUD is never clicked by itself (the plate or key is).
**Accessibility**: shows the player's own rebound input, so a remapped player
is never told the default.

#### Not Bound Mark

**Category**: Feedback · **Used In**: prompt rows, HUD yoke

**Description**: A blank key tile with one stroke cut across, in place of a
picture, when the action has no input on the active device (IF rule 28).
**Exception**: the HUD's pick key draws nothing when its pick is unbound (HUD
rule 26); both GDDs say so.

**When to Use**: in place of a Button Picture whose action has no input.
**When NOT to Use**: the HUD's pick keys.
**Accessibility**: the stroke is the kit's one "cannot" sign, so it reads the
same as an unavailable piece.

#### Prompt Row

**Category**: Navigation · **Used In**: pause panel, Defeat panel, notices

**Description**: At the foot of every screen, in one fixed place, a prompt
for each of `confirm`, `back`, `secondary` and the tab actions that the
screen's definition uses, and no other (IF rule 30).

**Specification**:
- **Order (decided here, P2)**, left to right: `confirm`, `secondary`,
  `tab_previous` and `tab_next` as a pair, then `back` at the right end. The
  row is set left-aligned within the frame's foot.
- Each prompt: a Button Picture and the hand face's words for what it does to
  the focused piece. Words change as focus moves.
- A prompt with nothing to do now is drawn Unavailable and stays.
- A prompt can be clicked and does what its action does.

**When to Use**: every screen.
**When NOT to Use**: on the HUD, which has no prompt row.
**Accessibility**: the player never has to remember an input; each prompt is
at least `min_target` high to click.

#### Inline Button Picture

**Category**: Feedback · **Used In**: the say line's interaction prompt (5 Interaction, later)

**Description**: A button picture placed in running words by naming the
action, `{action:use}` (IF rule 33). It follows the device like any picture.

**When to Use**: running words that tell the player to press something.
**When NOT to Use**: naming a key in words.
**Accessibility**: as Button Picture.

### Controls

#### List

**Category**: Layout / Input · **Used In**: pause panel (resume, quit, draught rows)

**Description**: A column of rows that scrolls (IF rule 6). Each row is a
Choice, Toggle, Stepper or Slider.

**Specification**:
- The list keeps the focused row in view with `scroll_lead` rows beyond it
  (IF formula 7). Wheel: `wheel_rows` a notch; stick: `scroll_rate` rows a
  second at a full push (IF rule 16).
- **"More above" and "more below" marks (placement decided here, P3)**: a
  small brass mark centred on the list box's upper or lower inner edge,
  shown only while there is more that way (IF UI Requirements). They take no
  focus and no click.
- Empty: one Unavailable row with the list's "nothing here" words, which
  takes focus (IF rule 15).
- A chosen row carries a drop of red wax (IF rule 7).

**List row states** (a row is the piece that takes focus; IF rule 7):

| State | Look | Notes |
|-------|------|-------|
| Rest | Ink | |
| Rest, chosen | Ink, a drop of red wax | The wax is a thing, not a colour alone |
| Focused | Madder, stroke under, hand at left | Scrolled into view with `scroll_lead` |
| Pressed | Hand driven up, stroke heavy, `press_time` | |
| Unavailable | Faded ink, struck through | Keeps its place |
| Unavailable with focus | Struck through, hand at left | Reason line says why |
| Empty list's row | Unavailable, "nothing here" words | Takes focus |

**When to Use**: any column of choices or options.
**When NOT to Use**: things laid out in two dimensions (use Grid).
**Accessibility**: the "more" marks are shapes; the scroll follows focus, so
no pointer is needed to see a row.

#### Toggle (Brass Bolt)

**Category**: Input · **Not yet used** (options screen)

A Choice that is on or off. The bolt is shot across and shows red when on;
drawn back when off (IF rule 7). `confirm` or a click flips it, with the step
cue. The state is the bolt's position, not its colour.

| State | Look |
|-------|------|
| Off | Bolt drawn back |
| On | Bolt shot across, red showing |
| Focused | As Choice, with the bolt as it stands |
| Pressed | Hand driven up; the bolt moves in the frame `confirm` is read, with no motion between (IF rules 16 and 42) |
| Unavailable | Faded ink, struck through; bolt dulled |

**When to Use**: a setting with two states. **When NOT to Use**: three or more
values (Stepper). **Accessibility**: the bolt's position carries the state.

#### Stepper

**Category**: Input · **Not yet used** (options: text size, `aim_mark`, `bright_effects`, `output_mode`)

One of a few named values; left and right change it and wrap round (IF rule
12). Arrow tiles at each side can be clicked (IF Visual/Audio, "Settings
pieces"). The step cue plays on each change (IF rule 41).

| State | Look |
|-------|------|
| Rest | Name, the value in words, arrow tiles |
| Focused | Choice's Focused look; left and right now step the value |
| Stepped | New value in the frame; step cue |
| Unavailable | Faded ink, struck through; arrows dulled |

**When to Use**: a few named values. **When NOT to Use**: a range of numbers
(Slider). **Accessibility**: the value is shown in words, never as a colour.

#### Slider

**Category**: Input · **Not yet used** (options: five volumes, look sensitivity, dead zones, `view_fov`)

A value in whole steps on a notched rod; left and right change it by one and
stop at the ends (IF rule 12). A volume slider plays a sample of its group
in place of the step cue, limited by the sample's `min_gap` (Sound playback
and mix, UI Requirements). How the pointer moves the knob is for the options
screen's spec, with the keyed equal of IF rule 17.

| State | Look |
|-------|------|
| Rest | Rod, notches, knob at the value |
| Focused | Choice's Focused look on the name; left and right step the knob |
| Stepped | Knob at the new notch in the frame; step cue or group sample |
| At an end | Knob at the last notch; a further left or right changes nothing and plays no step cue (IF rule 44 asks an answer only of `confirm`, `back`, `secondary` and tab presses) |
| Unavailable | Faded name, struck through; knob dulled |

**When to Use**: a range of whole steps. **When NOT to Use**: named values
(Stepper). **Accessibility**: the knob's place on the notched rod shows the
value; the options screen also shows it in words.

#### Option Row, Applied at Once

**Category**: Input · **Not yet used** (options screen, 28 and 35)

An option's change applies at once so it can be judged without leaving the
screen: text size with a sample text block beside it, plain lettering,
interface motion (IF UI Requirements); look and stick options (Input and
bindings, UI Requirements); `view_fov` with the picture changing behind it
(Party movement and camera). Each row has a name and one line saying what it
does (Combat presentation, UI Requirements). Options are not part of a save.

**When to Use**: any option. **When NOT to Use**: an act that loses something
(use Confirm Before Loss). **Accessibility**: the player sees the effect of a
text size or motion change before leaving the screen.

#### Grid

**Category**: Layout / Input · **Not yet used** (pack, letter board, spell book)

Rows and columns of cells (IF rule 6). Focus moves cell to cell; wraps only
when nothing lies beyond (Spatial Navigation). A cell's focus is the brass
hand above it.

**When to Use**: things in two dimensions. **When NOT to Use**: a single
column (List). **Accessibility**: each cell is at least `min_target`.

#### Tabs

**Category**: Navigation · **Not yet used** (hero sheet, options)

Page names on one sheet; the current tab is the leaf standing in front (IF
rule 7). `tab_previous` and `tab_next` wrap; a tab can be clicked; the new
page's focus is its remembered piece or its first (IF rule 16). The page cue
plays.

**When to Use**: pages of one sheet. **When NOT to Use**: separate screens
(Screen Swap). **Accessibility**: the front leaf is a shape, not a colour.

#### Text Block

**Category**: Layout · **Not yet used** (account of a blow, item text, journal)

Wrapped words in the reading face, set left, broken only at word breaks,
between `block_w_min` and `block_w_max` units wide (IF rule 37, formula 8).
Takes focus only when it scrolls, and then shows the "more" marks.

**When to Use**: reading of more than a line. **When NOT to Use**: a reason
(Reason Line). **Accessibility**: follows the player's text size.

#### Text Field and Draft

**Category**: Input · **Not yet used** (party creation, save names)

Typing starts on `confirm` or a click, not on focus; what is typed is a draft;
`confirm` keeps it, `back` drops it; a click elsewhere keeps a valid draft
(IF rule 39). An invalid draft cannot be kept: refusal cue and reason. The
text bar blinks once a second, under `flash_max`.

**When to Use**: a name the player types. **When NOT to Use**: a choice from a
set. **Accessibility**: on a controller it opens the Letter Board.

#### Letter Board

**Category**: Input · **Not yet used**

Opens under the field when typing starts on a controller; a Grid of keys in
the Menu context; `secondary` erases; tabs change page; `back` closes and
drops the draft; "done" keeps it (IF rule 40; ruling R30). Picking up the
keyboard closes it with the draft kept.

**When to Use**: typing on a controller. **When NOT to Use**: with the
keyboard. **Accessibility**: typing needs no keyboard.

#### Pick Up and Put Down

**Category**: Input · **Not yet used** (pack, equipment)

Everything a drag does can be done with `confirm` to pick up and `confirm` to
put down (IF rule 17). A press becomes a drag only after `drag_start` units.
While carried, the item is drawn on the pointer's or focus's cell; `back`
puts it back where it was.

**When to Use**: moving an item. **When NOT to Use**: as drag only.
**Accessibility**: no drag is ever required.

#### Capture a Binding

**Category**: Input · **Not yet used** (bindings screen)

The slot shows it is waiting, which device, the time left and, for four or
two buttons, the direction asked next; Esc or the Menu button cancels;
`capture_timeout` cancels by itself and leaves the old binding whole (Input
and bindings, rule 8 and UI Requirements). Clash and refusal messages stay
until the player's next input.

**When to Use**: the bindings screen. **When NOT to Use**: elsewhere.
**Accessibility**: a capture never strands the player; the time left is shown
in words.

#### Shown Hero Switch

**Category**: Navigation · **Not yet used** (hero menus)

`shown_hero_previous` and `shown_hero_next` turn a hero screen to the next
hero in slot order, keeping the page and, where it exists, the focused piece
(Input and bindings, rule 4; detail for 32 Hero menus).

**When to Use**: any screen about one hero. **When NOT to Use**: the HUD.
**Accessibility**: the place on the page is kept, so nothing is re-found.

#### Number with Breakdown

**Category**: Data Display · **Not yet used** (hero sheet)

A figure the player can ask about: on `confirm` (or `secondary`, as the
screen states) a panel lists base, each modifier with its label and value,
which count, and the result (Heroes and party, UI Requirements). A value
moved from its natural value is marked raised or lowered by shape.

**When to Use**: any figure made of parts. **When NOT to Use**: on the HUD,
which shows no figures. **Accessibility**: asked for by a press, never a
hover.

#### Compare on Focus

**Category**: Data Display · **Not yet used** (pack, service screens)

What a choice would change, shown while it has focus, before it is taken
(Heroes and party, UI Requirements). Shown on focus, so it never needs a
hover.

**When to Use**: an item or service that changes a hero. **When NOT to Use**:
a choice that changes nothing measurable. **Accessibility**: shown on focus,
so a player who cannot point or hover loses nothing (IF rule 17). How a rise
or a fall is marked is for the screen that uses it, and no state may be told
by colour alone (IF rule 7).

### Screens

#### Panel

**Category**: Modal / Overlay · **Used In**: bare pause panel, stand-in Defeat panel

**Description**: A plate smaller than the sheet frame, laid over the held
world, which stays in view around it, neither dimmed nor tinted
(`held_world_dim` 0; IF rule 10).

**Specification**:
- Under a panel the HUD shows the four plates only (HUD rule 7). **The panel
  stands clear of them (clearance decided here, P5)**: its lower edge is at
  least `edge_margin` above the plates' upper edge, and it is centred
  across the sheet frame. In the sheet frame's units a panel ends at or above
  y 268 on 16:9, 288 on 16:10 and 328 on 4:3 (`design/ux/hud.md`).
- A panel's title in the title face, its rows as a List, its Reason Line, its
  Prompt Row.
- The world held behind it is the sign that the world is held (IF rule 10);
  a creature's arm stopped in mid-air.

| State | Entry | Look | Input | Exit |
|-------|-------|------|-------|------|
| Arriving | Game flow enters its mode | Whole on the first frame, settling `settle_dist` over `arrive_time` | Live from the first frame | To Open after `arrive_time` |
| Open | | Still; focus on its first piece or the remembered one | Navigate, confirm, back | A choice that leaves; `back` at the last level |
| Covered | A notice raised over it | Drawn at Rest, no hand | None | The notice answered |
| Gone | Its mode left | Not drawn, in one frame | | |

**When to Use**: a short screen used in the middle of play (pause, defeat,
later rest).
**When NOT to Use**: a screen with more than a list of rows and a line of
reading (use Sheet).
**Accessibility**: the held world stays in view, so a player is never cut off
from where they were; the panel never covers a plate.

#### Sheet

**Category**: Modal / Overlay · **Not yet used** (hero menus, map, journal, title)

Fills the display; a thing lying on a table (a book, a map, a tray); the
table top runs to the canvas edges; the HUD is hidden beneath it (IF rules
10 and 23; HUD rule 7). Content is laid out in the sheet frame.

**When to Use**: a screen with much to read or do. **When NOT to Use**: a
short choice in play (Panel). **Accessibility**: the table top runs to the
canvas edges and the content stays in the sheet frame, so every target and
line keeps its size on every screen shape (IF rules 2 and 10); the HUD is
hidden beneath it, so nothing over the world draws the eye while the player
reads (HUD rule 7).

#### Screen Arrival and Leaving

**Category**: Navigation · **Used In**: every screen

| Pattern | Trigger | Motion | Stack | Focus |
|---------|---------|-----------|---------------|----------------|
| Arrive | Game flow enters the screen's mode | Drawn whole on the first frame, `settle_dist` above its place, settling over `arrive_time` (IF formula 9). Only a sheet's content settles; its ground is in place from the first frame | Its mode on top (IF rule 19) | Set on the first frame; input live from it |
| Leave | Owner asks, `back` at the last level, or closed from outside | Gone in one frame, no motion (IF rule 21) | Mode left | Returns to the piece beneath that had it (IF rule 14) |

**Motion reduction**: with interface motion off, a screen arrives in place.
The arrival cue plays only when no press on a screen opened it (IF rule 41).

**When to Use**: every screen. **When NOT to Use**: a fade or slide, which the
kit does not have. **Accessibility**: input is live from the first frame, so
a fast player is never made to wait; motion can be turned off.

#### Screen Swap

**Category**: Navigation · **Not yet used**

One screen replaced by another in one change, so the world never runs for a
frame between them (IF rule 22; Game flow rule 8). Which pairs offer it is
for their owners.

**When to Use**: going from one screen to its neighbour. **When NOT to Use**:
returning to play. **Accessibility**: the world does not run for a frame
between the two screens (IF rule 22; Game flow rule 8), so no blow can land
while a slow reader moves from one screen to the next.

#### Notice

**Category**: Modal · **Used In**: load failed ("try again" or "quit") and load stalled ("keep waiting" or "give up") over Loading (Game flow, rule 18)

**Description**: A small panel with a message and one to three choices that
must be answered before anything else takes input (IF rule 24).

**Specification**:
- Its own mode, Notice: overlay, Stopped, Menu context, priority 95 (IF rule
  24; Game flow rule 11).
- Every notice names one **safe choice**, the one that changes and loses
  nothing; focus starts on it; `back` chooses it.
- **Order (decided here, P4)**: the safe choice stands first in reading order
  (leftmost, or topmost), so focus begins where reading begins.
- **Place (decided here, P6)**: centred across the sheet frame, held clear of
  the plates by the Panel's clearance.
- Over a running world a notice shows only in answer to a press the player
  has just made; nothing the game does by itself may stop the world with one
  (IF rule 24).
- One shows at a time; up to `notice_queue_max` wait.
- The notice cue plays unless a press on a screen raised it.

| State | Entry | Look | Input | Exit |
|-------|-------|------|-------|------|
| Waiting | Raised while another notice shows | Not drawn | | Its turn comes |
| Arriving | Its turn | Whole, settling like any screen; notice cue | Live | To Open |
| Open | | Message, then choices; focus on the safe choice | Navigate, confirm, back (picks the safe choice) | A choice taken |
| Gone | A choice taken | Not drawn, in one frame; the next waiting notice may arrive | | |

**When to Use**: a question the player must answer before going on.
**When NOT to Use**: words that must not stop the world (use Message Slip).
**Accessibility**: never times out; `back` always gives the safe answer.

#### Any-Input Notice

**Category**: Modal · **Used In**: controller lost (Game flow, rule 17; ruling R42)

A Notice with exactly one choice, its safe choice, answered by the first
meaningful input from any device, as Input and bindings rule 9 counts it (IF
rule 24). The answering input does nothing else. Shown over the pause panel;
the pause panel stays open after it. Its cue is the one heard while paused.

**When to Use**: telling the player something that needs no decision but
must be seen. **When NOT to Use**: a question with two answers (Notice).
**Accessibility**: any device answers it, so a player whose controller is
gone can answer from the keyboard.

#### Confirm Before Loss

**Category**: Modal · **Not yet used** (reset all bindings, overwrite a save, drop an item)

A Notice raised before anything the player made is discarded (IF rule 16).
Two choices: the safe choice ("Keep", first, focused) and the act ("Reset",
"Overwrite"). Its message names exactly what will be lost. "Everything asks
first" on the bindings screen's reset (Input and bindings, UI Requirements)
uses it.

**When to Use**: before any loss. **When NOT to Use**: dropping a draft (IF
rule 16 lets `back` do that). **Accessibility**: the default is the safe one.

#### Working Mark

**Category**: Feedback · **Used In**: loading screen

A mark that turns one tick every `working_step`, eight positions to a turn,
on the interface clock, so a stall can be told from work (IF rule 6, Visual/
Audio Requirements; Game flow, Visual/Audio Requirements). It keeps its
brightness, so it is not a flash (IF rule 42). **Place (decided here, P7)**:
the lower right of the sheet frame, `edge_margin` in. No sound.

**When to Use**: while the game is busy and the player waits. **When NOT to Use**:
as a progress bar; Loading shows no share done. **Accessibility**: it
steps rather than spins and keeps its brightness, so it is safe under
`flash_max`.

### Words over the world

#### Message Slip

**Category**: Feedback · **Used In**: HUD messages (HUD rule 29)

Words that show for a time and need no answer (IF rule 25). A vellum slip
with torn or cut edges, never a rounded rectangle (HUD Visual/Audio
Requirements). Time from length (IF formula 6, `message_min` 2.0 s to
`message_max` 8.0 s); at most `message_lines_max`, 3, at once, fewer when the
stack's height is reached (HUD formula 8); the rest wait in order; an
identical message restarts its time. A message may wrap; it is never cut (HUD
rule 31). Waiting messages show after a sheet closes; any showing or waiting
are dropped when the base mode changes (ruling R88). The soft message cue
plays. On the HUD: upper left, newest lowest (HUD rule 29). At Largest a
single tall message may reach under the head of the left edge run; an edge
mark is drawn over it there (HUD rule 6; ruling R95).

**When to Use**: what the game says unasked. **When NOT to Use**: a question
(Notice) or an answer to the player's press (Answer Slip).
**Accessibility**: follows the player's text size; a history of past lines is
a forward commitment to system 35 (accessibility decision A6).

#### Answer Slip (Say Line)

**Category**: Feedback · **Used In**: HUD say line (HUD rule 28)

One slip above the party, with torn or cut edges, for what answers the
player's own press: a reason for a refused press, in note-ink italic, shown
for the message time; or an interaction prompt while 5 Interaction supplies
one. One thing at a time; a reason hides a prompt until its time ends; with
nothing to say it is not drawn. Words held to `reason_chars`, 35, characters
of English (HUD formula 7).

**When to Use**: an answer to the player's own press, over the running world.
**When NOT to Use**: anything the player did not ask for (Message Slip).
**Accessibility**: the refusal cue always has these words beside it.

#### Look Tag (Read)

**Category**: Data Display · **Used In**: HUD read (HUD rule 30)

A vellum tag with torn or cut edges at the head of the picture with the
looked-at creature's name, standing word and hurt word, then its condition
marks and the "steadied" pin; up from "read began" to "read ended"; never on
or beside the creature; no bar, number, colour of warning, sound or blink.
Grows downward when its words wrap.

**When to Use**: words about the thing looked at. **When NOT to Use**: on or
beside a creature (HUD rule 35). **Accessibility**: the hurt word carries
health in words, not a colour.

### Game-specific displays

#### Glass Tube with Tide Mark

**Category**: Data Display · **Used In**: HUD health and mana tubes

A level in a glass tube lying flat, measured in whole screen pixels (HUD
formula 2): never empty while the hero stands, full only at the limit. It
changes in the frame announced and does not slide. The health tube carries a
**tide mark**, a brass rider left at the level before a loss for
`tide_time`, 0.8 s, and gone in one frame (HUD rule 13); a run of losses is
one loss. The two tubes differ by end shape and sign, not by colour (HUD
rule 14). Added to IF's Bar by the HUD.

**When to Use**: a level the eye should take in without reading a number.
**When NOT to Use**: a value the player must know exactly (that is on the
hero sheet). **Accessibility**: the tubes are told apart by end shape and a
star; the tide rider is a still sign of a blow.

#### Action Shape

**Category**: Data Display · **Used In**: HUD plates

A brass lozenge in a seat with seven looks told apart by outline (HUD rule
19). Winding up is the one continuous motion on the HUD and tracks the hand
exactly (HUD formula 3). Added to the kit by the HUD.

| Look | Entry | Outline | Exit |
|------|-------|---------|------|
| Ready | "Hand changed" to Ready | Solid lozenge | "Act began"; "hero down" |
| Winding up | "Act began" | Brass rising from the foot by formula 3 | "Act released"; "act broken"; "hero down" |
| Held | "Act released" with a hold | Solid lozenge and the collar, losing a piece each step (formula 4) | The hold ends; "act broken"; "hero down" |
| Spent | Recovering, not broken | Empty seat and studs, by formula 4 | Ready; "hero down" |
| Broken | "Act broken" | Notched lozenge, brass where the wind-up stopped; studs by formula 4 | Ready; "hero down" |
| Down | "Hero down" | Empty seat, no studs | "Hero raised" (to Spent) |
| Barred | "Mark gained" for `no_acts` | The strap across the seat over any look but Down | "Mark lost" |

Source: HUD States and Transitions 3.

**When to Use**: a hero's hand. **When NOT to Use**: anything else.
**Accessibility**: seven outlines, no colour; to be confirmed at 720 lines
(`design/ux/hud.md`, UX-HUD-2).

#### Stepped Clock

**Category**: Data Display · **Used In**: HUD (studs for recovery, collar for a hold, a condition mark's clock)

Time left in `hand_steps`, 4, steps; one piece taken away at each step; the
last stays until the state ends (HUD rule 21, formula 4; Conditions formula
6). What is left is what is there. No piece moves; it is there, then not.

**When to Use**: time left on the HUD. **When NOT to Use**: seconds (never on
the HUD). **Accessibility**: a count of pieces, no motion.

#### Condition Mark with Tally

**Category**: Data Display · **Used In**: HUD plates' marks row, the read

A condition's own shape at `mark_size`, 12 units, one to three pips for rank,
a stepped clock (none for a lasting condition), a frame that differs for
harm and boon. At most `marks_shown`, 2, heaviest first; a brass tally bar
says "there are more" (HUD rule 27). Not pointed at; the full list is on the
hero sheet. **Added here (P8)**: the harm frame and the boon frame differ in
outline, not only in tone (accessibility requirement; the HUD says only
"the frame").

**When to Use**: a condition on a hero or the read creature. **When NOT to Use**:
on a creature in the world. **Accessibility**: shape, pips and frame
outline carry everything; 24 px at 720 lines.

#### Band by Silhouette

**Category**: Data Display · **Used In**: HUD plates

A state shown as a change of a board's outline against the world: bites
broken out of the upper edge, and a staple for Grave (HUD rule 15). Changes
in the frame announced.

**When to Use**: a state that must be seen at the edge of vision. **When NOT to Use**:
a fine value. **Accessibility**: Hurt and Grave are told by bites broken
out of the board's upper edge and an iron staple, a change of outline that
reads without colour; it is shown in the frame announced with no movement, so
it is the same with interface motion off (HUD rule 15).

#### Picture Swap

**Category**: Data Display · **Used In**: HUD portraits

A portrait changes only by swapping one whole painted picture for another,
chosen by HUD rule 11's order; the idle variants (rule 11a) are such swaps,
carry no information, and are not shown with interface motion off.

**When to Use**: a portrait's state. **When NOT to Use**: a tint or overlay on
the painting. **Accessibility**: no face carries meaning alone: Down also
shows the empty seat, hurt the tide mark, acting the wind-up fill, ailing or
addled the condition's mark (HUD rules 11, 13, 18 to 20, 27). The idle faces
carry nothing and are not shown with interface motion off (HUD rule 11a).

#### Struck Piece (Movement with a Still Equal)

**Category**: Feedback · **Used In**: HUD plates (knock, reel, jolt), the shield sign

A short movement a short way and back in at most three positions, within
0.15 s for a knock or jolt (HUD rules 16, 17, 24). One gap, `knock_gap`,
covers every movement of one piece, so it never begins more than `flash_max`
in a second (ruling R83). **Every movement has a still sign that is shown
whether or not it moves** (the tube and tide mark, the hurt picture, the
broken shape, the reason), and with interface motion off a still piece
replaces the one movement that has no other equal (the iron cleat for a
stagger, HUD rule 17).

**When to Use**: a hit on a thing the player owns.
**When NOT to Use**: as the only sign of anything.
**Accessibility**: off with interface motion off; never more than
`flash_max` a second.

#### Edge Mark

**Category**: Feedback · **Used In**: HUD (Combat presentation's piece, its rule 29)

A wedge of dark iron at the left or right edge, on the side a blow came from,
its height along the edge for how far round, its length for how cleanly,
barbed for behind, hollow for turned; stands `edge_hold`, 0.6 s; punches
`edge_punch`, 3 units, only with interface motion on. Never red; nothing
washes over the picture. Its outer end stands on the `edge_margin` line, 8
units in from the frame's side (`design/ux/hud.md`, H2); its middle runs from
`edge_run_top` 140 to `canvas_h` − `edge_run_foot` (CPF formula 3). Where it
meets a tall message at Largest it is drawn over the slip (ruling R95).

**When to Use**: the side of a blow that lands on a hero. **When NOT to Use**:
a blow with no source. **Accessibility**: the visible equal of a blow's
sound; barbed and hollow are shapes.

#### Aim Mark

**Category**: Feedback · **Used In**: HUD

Bright brass at the exact middle only while a press would aim or an aimed act
winds up; always, with `aim_mark` "Always" (HUD rule 32).

**When to Use**: aiming. **When NOT to Use**: as a crosshair at all times,
unless the player chose "Always". **Accessibility**: the "Always" option
keeps it for players who need a fixed point.

#### Harm Chip

**Category**: Feedback · **Used In**: over the world, only with `harm_numbers` On (Combat presentation, rule 28)

A figure on a small vellum chip at the place of a blow on a creature; rises
`num_rise` over `num_time` and is gone; still with interface motion off. Never
for harm to a hero. Its lettering is the reading face at the player's text
size, a glancing figure in round brackets, and the title face for a telling
blow (Combat presentation, rule 28; ruling R93). One chip per creature per
frame; at most `num_max` 6.

**When to Use**: only with the option on. **When NOT to Use**: for heroes.
**Accessibility**: off by default; when on, it follows the text size.

#### Corner Key

**Category**: Input · **Used In**: HUD lower left (`open_system_menu`)

A square brass key tile, 16 units, carrying the mark of what it opens, on a
vellum tag 28 by 18 with the Button Picture of its action: 1 unit of vellum,
the tile 16, 1 unit of vellum, a gap of 1, the 8-unit button picture, 1 unit
of vellum (1 + 16 + 1 + 1 + 8 + 1 = 28; HUD rule 34; rulings R93, R95). A
click while the pointer is free does what the action does; the same is always
reachable by the action itself. Drawn Unavailable when its action cannot be
taken now, and never removed. At most `corner_keys_max`, 2, to a corner.

| State | Look | Input | Response |
|-------|------|-------|----------|
| Rest | Tile as made, picture on the tag | | |
| Pointer over (pointer free) | Metal brighter; no hand (IF rule 11, HUD rule 26) | | No sound: the HUD's only sounds are the two refusal cues, the message cue and the up tick (HUD rule 38) |
| Pressed | Tile set into its seat, `press_time` | Click down | |
| Released over it | | Click up | Does its action |
| Unavailable | Tile dulled, one stroke cut across (HUD rule 34) | Click | Refusal cue and nothing else, as IF rule 8 gives for `confirm` on an unavailable piece (decided here, P9) |

**When to Use**: a way out of play to a screen, shown on the HUD.
**When NOT to Use**: an act in the fight. **Accessibility**: always also
reachable by its bound action; named by `ui.hud.key.*` for a reader.

### Standards

#### Missing Key

**Category**: Feedback · **Used In**: all

A key with no words in the player's language shows English; with none in
English, the key itself in square brackets; the fault is logged once (IF
rule 34). The slip is sized to it. Never meant to ship.

**When to Use**: never on purpose. **When NOT to Use**: as a placeholder in a
build that ships. **Accessibility**: a missing line still shows something
readable rather than nothing.

---

## Animation Standards

The template's table of eased slides, fades and flashes does not apply: Interface
foundation rule 42 and HUD rule 37 forbid fading, easing, bouncing and
glowing. This table is the whole of the interface's motion.

| Animation Type | Duration | Easing | Notes |
|---------------|--------------|----------------|-------|
| Focus, page, value, any change of state | Instant (one frame) | None | IF rule 42 |
| Pressed look | `press_time`, 0.06 s | None | IF rule 7 |
| Screen arrival | `arrive_time`, 0.12 s, from `settle_dist`, 6 units | IF formula 9: fastest at first, never passes its place | Off with interface motion off |
| Screen leaving | One frame | None | IF rule 21 |
| Message, slip, tag showing or going | One frame | None | IF and HUD |
| Text bar blink | 0.5 s on, 0.5 s off | None | Under `flash_max` |
| Working mark | One tick every `working_step`, 0.125 s, eight to a turn | None | Keeps its brightness: not a flash |
| HUD knock / jolt | `knock_time`, 0.12 s, at most three positions | Positions, no curve | HUD rules 16, 24; off with motion off |
| HUD reel | `plate_reel_time`, 0.3 s, three positions | Positions | HUD rule 17; the cleat with motion off |
| Wind-up fill | The act's own wind-up | Linear in time, exact | HUD rule 20 |
| Edge mark punch | 3 units, back within 0.1 s | Positions | Combat presentation rule 29 |
| Harm chip | Rises `num_rise` over `num_time` | Linear | Combat presentation rule 28 |

**Motion reduction overrides**: with interface motion off, screens arrive in
place, no piece moves or shakes, no idle face is shown, and the iron cleat
stands in for the reel (IF rule 42; HUD rules 11a, 17, 37). Nothing is
replaced by a fade; there are no fades.

---

## Sound Standards

The kit's ten Interface cues (IF rule 41), played by Sound playback and mix in
its Interface group. What each sounds like is the audio director's.

| Interaction Event | Cue | Notes |
|------------------|---------------|-------|
| Focus moved | Tick | At most once in the gap in force (smaller of `focus_cue_gap` and `nav_repeat_interval`) |
| Act confirmed | Confirm | A screen may replace it with its own (a purchase) |
| `back` | Close | |
| Refusal | Refusal | No screen may remove it. The HUD adds a softer one for `nobody_ready` (HUD rule 28) |
| Page changed | Page | |
| Value stepped | Step | A volume slider plays a sample of its group instead |
| Character typed | Key | |
| Screen arrived | Arrival | Only when no press on a screen opened it |
| Notice raised | Notice | Only when no press on a screen raised it |
| Message shown | Message | Soft |
| Who is up changed (HUD) | Tick at the new slot's `ready_steps` note | HUD rule 38; at most one a frame |

**One press, one cue** (IF rule 41): each press asks for one cue on the frame
it is read, and what it causes plays no cue of its own. **No cue is the only
sign of anything.**

---

## Gaps & Patterns Needed

| Gap | Needed by | Note |
|---|---|---|
| Caption slip for sounds | 42 Accessibility options | Keys exist (`sound.<name>`, Combat presentation rule 46; ruling R93); place must be asked of the HUD (HUD rule 36). Proposal in `design/accessibility-requirements.md` |
| Past lines (message history) | 35 Title and system menus | Forward commitment (`design/accessibility-requirements.md`, A6); a List of past message and reason lines on the pause screen once 35 replaces the bare one |
| Map piece in the HUD corner | 33 Map | One piece no larger than `map_slot`; not a dial (HUD rule 33). The inked sheet on an oak board is a proposal the owner has not seen |
| Conversation lines and choices | 38 People and conversation, 34 Conversation and service screens | Speaker named in words (accessibility decision A5) |
| Loading screen layout | 35 (or Game flow's stand-in) | Only the Working Mark is fixed here |
| Account of a blow page | 31, 32 | Text Block and List; "within two steps from the pause screen or a hero's sheet" (Hits, UI Requirements) |
| Save slot | 27 Save and load | Grid or List, with Confirm Before Loss on overwrite |

### Standard patterns this kit does not have, on purpose

| Standard pattern | Replaced by | Why |
|---|---|---|
| Dropdown | Stepper | A dropdown opens over other pieces and needs a second level of focus; a stepper does the same in one row with left and right |
| Tooltip | Reason Line; Compare on Focus; Number with Breakdown | Nothing by hover alone (IF rule 17); what a tooltip says is shown on focus or asked for by a press |
| Toast | Message Slip | The same job, in the kit's vellum |
| Progress bar | Working Mark | Loading shows no share done (Game flow); the mark only tells work from a stall |
| Button variants (primary, secondary, danger) | Choice; Prompt Row; Confirm Before Loss | One look for every act; weight comes from place and the safe choice, not from colour |

No two patterns here conflict. Brass Hand Focus and Pointer Focus and Click
agree with each other and with both GDDs on the HUD (IF rule 11 and HUD rule
26, ruling R95). Overview rule 10 and the Working Mark agree: the mark steps,
it does not spin. One overlap is deliberate: the brass hand is both focus on
screens and "up" on the HUD; the HUD has no focus, so they never show at once
on the same thing.

---

## Open Questions

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| Can the kit's painted pieces carry accessible names and roles for AccessKit? It depends on which Godot node they are | technical director | The interface-layer record (ADR-0011) | Open |
| The Harm Chip's lettering | 31 with 29 | | Answered 2026-12-12 (ruling R93): the reading face at the player's text size, a glancing figure in round brackets, the title face for a telling blow |
| What the free pointer shows on a HUD piece | 29 with the HUD | | Answered 2026-12-12 (ruling R95): a key's metal brighter, a plate nothing, never the hand (IF rule 11, HUD rule 26) |
| Reason Line placement (P1), Prompt Row order (P2), "more" marks (P3), safe choice first (P4), panel clearance (P5), notice place (P6), working mark place (P7), harm and boon frames differ in outline (P8), a click on an unavailable corner key plays the refusal cue (P9) | ux-designer, for the owner | The first menu proof | Decided here; to be judged on the menu proof. A decision the menu proof rejects goes back to Interface foundation as a rule change, by ruling |
| Does a long list cost too many presses with unavailable rows taking focus (IF Creative Director concern 3)? | ux-designer | The menu proof | Open |
