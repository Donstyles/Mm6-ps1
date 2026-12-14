# Interface Foundation

> **Status**: Approved
> **Author**: project owner + agents
> **Last Updated**: 2026-12-14 (a status line that takes focus and cannot act, and read lettering on vellum: rules 6, 7, 11, 41 and 44, Edge Cases, AC-08, AC-11, AC-71 and AC-72; from story 044's art-director review)
> **Last Verified**: 2026-12-12
> **Implements Pillar**: Pillar 5: A 1999 Showpiece (an interface of made things and pen lettering, and its line on usability); Pillar 4: Free Feet, Four Committed Hands (controller and mouse and keyboard as equals)
> **Creative Director Review (CD-GDD-ALIGN)**: REVISED 2026-12-12, twice. Both checks were run by the authoring agent against the pillars, as the design skill requires; no separate reviewer has read this document. First pass, found and fixed: (a) Player Fantasy promised a screen "gone in the same frame", a prompt that "never" shows the wrong device and words that are never "cut off", each stronger than rules 21, 29 and 37 deliver; the sentences now say what the rules do. (b) Core Rules, rule 24: any system could stop a fight with a notice, against Pillar 4 and Game flow's rule 13; a notice over a running world now needs the player's own press. Second pass, after the owner saw the first mock-up and rejected its look ("i dont like the UI. its not beaitiful and diagetic. doesnt fit the game world. font too pixelated. not the style i was going for."): the hard-edged 640 by 360 lettering grid, the bitmap faces, the flat plates and the stepped motion are withdrawn. Rules 1 to 3, 5 to 7, 10, 20, 35 to 38, 42 and 45, formulas 1 to 3, 5, 8 and 9, and their criteria are rewritten for an interface of made things with smooth lettering; how focus, screens, notices, prompts, keys and typing behave is unchanged. Standing concerns: (1) the owner has been sent the second mock-up and has not answered, so the new look is the authoring agent's reading of the verdict. (2) Every piece is now a small painting, which costs more art than flat plates did (Visual/Audio Requirements). (3) Core Rules, rule 8: letting focus rest on pieces that cannot be used costs extra presses in a long list, a small price in the player's time paid for clarity; to be judged in the menu proof. (4) Core Rules, rule 10: the mock-up's party rail takes two thirds of the screen's width; whether that keeps the owner's "No full opaque bands" is the owner's to say.

## Summary

Interface foundation is the shared kit that the HUD and every screen are built
from: the measure the interface is laid out in, the pieces (plates, choices,
lists, bars, prompts, notices), how focus moves on a controller, on keys and
under the pointer, the button pictures that follow the device in use, and the
rule that every word the player reads comes from a keyed table. For the player
it means every screen works the same way on a controller as on mouse and
keyboard, and every screen is made of the same oak, brass and vellum, lettered
by the same pen. It exists so that these rules are settled once, before ten
other systems each build a screen.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Input and bindings, Game flow`

## Overview

Interface foundation is the kit of parts and rules that the HUD and every
screen in the game are built from. It draws nothing of its own that the player
would call a screen. Ten other systems build on it: the HUD, hero menus, the
map, conversation and service screens, the title and system menus, party
creation, the journal, accessibility options, localisation and store
integration.

The system owns nine things:

- **The canvas**: the measure the interface is laid out in and how it is fitted
  to any screen.
- **The pieces**: plates, labels, choices, keys, lists, grids, tabs, bars,
  prompts, text fields, notices and the pointer, each with a fixed set of
  states.
- **Focus**: which piece the player is on, and how a stick, a key or the
  pointer moves it.
- **Screens on the display**: how a screen arrives, stacks, is swapped and
  leaves, in step with Game flow's modes.
- **Notices and the message line**: words that must be answered, and words that
  must not stop the game.
- **Button pictures**: every prompt shows the input bound to an action on the
  device now in use.
- **Text**: every word comes from a keyed table; the three voices of the
  lettering; text size; how text is made to fit.
- **Typing**: text fields, and a letter board for typing on a controller.
- **The kit's cues and motion**: what a press, a step of focus and a refusal
  look and sound like, timed on the interface clock.

It does not own what any screen shows or where the HUD's plates sit (those
belong to the systems that build them), which options exist (Settings and
Accessibility options), the binding rules (Input and bindings), which modes
exist or what they stop (Game flow), how a cue is played and mixed (Sound
playback and mix), or the delivery of other languages (Localisation
readiness).

Owner decisions this system carries, verbatim:

- The layout, 2026-12-08: "The fixed view port is not modern. We will do the 4
  hero portraits with health bars on the bottom. Map most likely in the top
  right. Some nice trims and buttons. No full opaque bands".
- The lettering, 2026-12-08: "I will provide you reference images how I want
  the fonts to look exactly". The 21 screenshots in `references/interface/`
  are of a game drawn at 640 by 480, so their lettering shows its pixels. This
  document first read that as a call for bitmap lettering on a pixel grid.
  That reading was wrong.
- The look, 2026-12-12, on the first mock-up, which was built to that reading:
  "i dont like the UI. its not beaitiful and diagetic. doesnt fit the game
  world. font too pixelated. not the style i was going for." What the
  references carry is the kind of thing: an interface made of physical
  materials, painted portraits, calligraphic lettering. The pixels were their
  screen's, not their style. This document reads "diegetic" as "made of the
  things of the game's world". It does not read it as an interface placed
  inside the 3D scene. The owner has not said which in words, but on
  2026-12-12 called the mock-up built on this reading "really cool", its map
  apart.
- The world picture, 2026-12-08 and 2026-12-10: "You overdid it with the low
  poly and pixelatedness" and "textures are mushy rather than pixelated". The
  world is now a smoothed picture with no visible pixel grid (art bible,
  amendment of 2026-12-10).
- Menus stop the world, 2026-12-08: "Yes, the world freezes (Recommended)".

How the interface sits over the world picture is settled by rule 1: the two
are separate layers. The world picture is drawn small and smoothed up to the
screen. The interface is drawn over it at the screen's own resolution, every
piece and every letter at the size it is shown. Neither shows a pixel grid.
`prototypes/interface-mockup/` shows this in pictures. The owner's verdict on
them, 2026-12-12: "map and compass looks bad. rest is really cool". The map
was redrawn the same day as an inked sheet on an oak board; the rest stands.

The game needs this system early for three reasons. The concept's go/no-go
asks that "the controller scores about as well as mouse and keyboard", and that
is decided screen by screen unless focus is settled once. The systems index
gives this system the text contract: "every name and line comes from a keyed
table, from the first piece of content". And the concept's fifth MVP step is "a
menu proof: one hero's equipment and spell screen driven entirely by
controller", which is built from this kit.

Alternatives considered:

- *Each screen builds its own controls.* Rejected: ten systems would each
  settle focus, prompts and text fitting differently, and the controller would
  be good on some screens and poor on others.
- *Draw the interface into the world picture.* Rejected: the world picture is
  drawn at 960 by 540 and smoothed when it is scaled up, so lettering inside
  it would be blurred.
- *Hard-edged bitmap lettering and flat plates on a 640 by 360 grid.* This was
  the document's first design. Rejected by the owner on the first mock-up.
- *An interface placed inside the 3D scene* (a book held in a hand, a map on a
  table in the world). Not taken: every screen would need a place in every
  scene, and the hero row has to be readable in the middle of a fight. It
  stays open as a reading of the owner's word "diegetic".

This document describes behaviour only. How the engine is made to do it is for
an architecture decision record.

## Player Fantasy

The player never meets this system. They feel what it guarantees: **every
screen answers the hand the same way, at once, and is made of the same oak,
brass and vellum as the world behind it**.

The moment: a fight is going badly. The player, on a controller, opens a
hero's pack, and the world holds (Game flow's promise). The pack is there
before the thumb has left the button. Each push of the d-pad lands exactly
where the eye expected, with a tick. A small brass hand lies beside the line
the player is on, and the line is written in red, so there is never a question
of where they are. A remedy that cannot be used is still in its place, faded
and struck through, and says why when the player stops on it. The foot of the sheet shows what each
button does, drawn as the buttons of the controller in their hands. The
description beside the list is a plain upright book hand, comfortable to read.
They choose, close the pack, and it is gone by the next frame.

Later the same player sits at a desk with a mouse. Nothing has to be learned
again. The pointer moves the same brass hand, the wheel scrolls the same list,
and the foot of the sheet now shows keys and mouse buttons.

This is Pillar 5's line: "For scene scale, effects, dynamics and usability,
modern is fine; usability always respects the player's time." The made
things and their lettering are the period object; how they answer the hand is
modern. Where
the two pull apart, the pillar's own test decides: the look of a single piece
is period, the way it is used is not.

The fence around it is the concept's go/no-go: "the controller scores about
as well as mouse and keyboard". Nothing in the kit may be reachable by
pointer alone, by hovering, or by dragging.

What this asks of the design:

- The player always knows which piece they are on, on either device, without
  relying on colour.
- Every press on a screen gets an answer in the same frame: the act, or a
  refusal with its reason. A press never does nothing in silence, except in
  the two silent cases of rule 44.
- A screen is usable from the frame it appears, and is gone on the frame after
  it is closed.
- A prompt shows the buttons of the device in the player's hands, and catches
  up within a tenth of a second when they change device.
- No word is clipped or hidden by its box, in any language, at any text size.
  Words that cannot fit are shortened with a mark and can always be read in
  full.
- What works on one screen works the same on every other.

Alternatives considered: leading with "a book you are glad to open", the
pleasure of the made things and their lettering (Pillar 5, "A 1999
Showpiece"), which is kept as the standard for the look but does not lead,
because a handsome sheet that is slow to use fails the same pillar's line on
the player's time; and leading with "both hands are equals", which is kept as
the fence above.

## Detailed Design

### Core Rules

Sizes in this document are in **interface units** (rule 2) unless a line says
screen pixels. Figures marked *starting figure* are first values, taken from
the interface mock-up where it shows them, to be checked in the engine.

#### The canvas

**1. Two layers, each fitted to the screen in its own way.** The world picture
and the interface are separate layers. The world picture is drawn small and
smoothed up to fill the screen (art bible, amendment of 2026-12-10). The
interface is drawn over it at the screen's own resolution: every piece and
every letter is drawn at the size it is shown, with smooth edges. Nothing in
the interface is drawn small and scaled up, and nothing in it shows a pixel
grid. Neither layer is drawn into the other.

**2. Interface units.** Everything the interface draws is placed and sized in
interface units. A unit is a measure, not a pixel. One unit is `ui_scale`
screen pixels, and `ui_scale` is the number that makes the sheet frame fit the
screen (formula 1). It need not be whole: it is 2 at 1280 by 720, 3 at 1920 by
1080, 4 at 2560 by 1440, 6 at 3840 by 2160, and 2.625 at 1680 by 1050. A piece
therefore takes the same share of the screen on every display. Where a
straight edge of a piece falls between two screen pixels it is drawn on the
nearer one, so that edges stay sharp.

**3. The canvas.** The canvas is the screen measured in units (formula 2). It
is at least 640 by 360 units, and exactly that in one direction: 640 by 360 on
a 16:9 screen, wider on a wider screen, taller on a taller one. On the
supported shapes (rule 5) it runs from 640 by 480 units (4:3) to 1280 by 360
(32:9). The world picture always fills the whole screen. There are never
bars.

**4. Two frames.** A piece is placed against one of two frames, never against
screen pixels.

- The **sheet frame** is exactly 640 by 360 units, centred on the canvas. Every
  screen is designed once inside it.
- The **edge frame** is as tall as the canvas and as wide as the canvas up to
  sixteen ninths of its height, centred (formula 3). Pieces laid over the
  world, such as the HUD's plates, are anchored to its edges and corners,
  `edge_margin` units in.

On a 16:9 screen the two frames are the same. On a taller screen the edge
frame is taller than the sheet frame. On a very wide screen the edge frame
keeps the HUD inside the middle of the picture, so the hero plates and the map
are never a turn of the head apart.

**5. Supported screens.** The game window is at least `min_window`, 1280 by 720
screen pixels, and cannot be made smaller. On a display smaller than that the
game still runs, with a unit of less than 2 screen pixels, and the options
screen says that the lettering is below a comfortable size.

The game is laid out and tested for screen shapes from 4:3 to 32:9, so for a
canvas from 640 by 480 to 1280 by 360 units. The edge frame is therefore 360
to 480 units high. On a shape outside these (taller than 4:3 or wider than
32:9) the game still runs, the world picture still fills the screen with no
bars, and every piece keeps its anchor by formula 3. Nothing more is promised
there, and nothing is tested (ruling R88).

#### The pieces

**6. Everything is a piece from the kit.** A screen or HUD is built only from
the kit's pieces. A system that needs something the kit lacks adds a piece to
the kit, with every state of rule 7, so the next system can use it too.
Nothing is drawn as a one-off.

| Piece | What it is | Takes focus |
|---|---|---|
| Plate | An opaque ground that is a made thing (a sheet of vellum, an oak board, a piece of brass, a leather cover), with optional trim, holding other pieces | No |
| Label | One line of words | No |
| Status line | One line of words that takes focus only so that it is read, and spoken by a screen reader where one is on; it cannot be chosen and cannot act (rule 7; added 2026-12-14, story 044's art-director review) | Yes (drawn as Rest) |
| Text block | Wrapped words in the reading face; scrolls when longer than its box | Only when it scrolls |
| Choice | A line of words that can be chosen | Yes |
| Key | A square brass tile carrying one mark or a short word | Yes |
| Toggle | A choice that is on or off | Yes |
| Stepper | One of a few named values, changed with left and right | Yes |
| Slider | A value in whole steps, changed with left and right | Yes |
| List | A column of rows that scrolls | Its rows |
| Grid | Rows and columns of cells, such as pack slots | Its cells |
| Tabs | A row of page names on one sheet | No; changed with the tab actions or a click |
| Bar | A value shown as a level: a glass tube that fills, or a length along a notched rod. It may carry a **tide mark**, a brass rider that stands for a moment at the level shown before a loss (added by the HUD, its rule 13) | No |
| Action shape | A brass lozenge in a seat that shows the state of a hero's hand by its outline: ready, winding up, held, spent, broken, down, and barred by a strap (added by the HUD, its rule 19) | No |
| Picture | A portrait or an item picture | No |
| Mark | A small sign for a state, a resource or a category, made as a thing: a shape of brass in a seat, a drop of wax, a sign cut in metal or drawn in ink | No |
| Prompt | A button picture with a few words saying what it does | No; the pointer can click it |
| Text field | One line of typed words | Yes |
| Working mark | A mark that turns, a tick at a time, while the game is busy | No |
| Notice | A small plate with a message and one to three choices that must be answered (rule 24) | Its choices |
| Message line | A line of words that shows and goes without being answered (rule 25) | No |
| Pointer | The game's own pointer picture (rule 45) | Not applicable |

The look of each piece is the art bible's (Section 7, under its amendment of
2026-12-12): every piece is a made thing of the game's world, in oak, brass,
iron, glass, leather and vellum, painted under one light from the upper left
and throwing a shadow on what is under it. Trim is from the built-and-kept
family. `prototypes/interface-mockup/shots/4_kit_sheet.jpg` shows the kit this
way. Pictures use fixed boxes (`picture_sizes`: heights of 16, 24, 32, 48, 64
and 96 units, *starting figures*; a portrait's box is four wide to five high,
an item's is square); which size a portrait or an item takes is decided by the
HUD and Hero menus.

Three pieces are fenced by the art bible (Section 9, "Avoid, by name"), so
that the hero row is never the reference game's: a portrait is never an oval
in a gold rim, a hero's state is never a small round gem that changes colour,
and a hero's bars are never a pair of thin uprights. The mock-up's first
pictures broke all three and were redrawn.

**7. States of a piece.** Every piece that takes focus is in exactly one of
these states, and each differs from the others by shape as well as by tone,
except on a piece that cannot act (below). They are listed here so that every screen shows them the same way.

| State | A line of words (a choice, a toggle, a stepper, a row) | A tile, a cell or a picture |
|---|---|---|
| Rest | Ink | The piece as made |
| Focused | Madder ink, one pen stroke under the words, and the brass hand lying at their left and pointing at them | The brass hand above the piece and pointing down at it, and the piece's metal brighter |
| Pressed | The Focused look with the hand driven up against the words and the stroke heavy, for `press_time` | The piece set down into its seat, for `press_time` |
| Unavailable | Faded ink, struck through with one stroke | The piece dulled, with one stroke cut across it |
| Unavailable with focus | The Unavailable look with the brass hand beside it | The Unavailable look with the brass hand above it |

A **piece that cannot act** has no Focused look. The status line is the kit's
one such piece (rule 6): with focus it is drawn as at Rest, with no brass
hand, no madder and no stroke, and since `confirm` does nothing on it, it has
no Pressed look either. The hand is shown only where `confirm` can do
something. Every other piece that takes focus can act, an Unavailable one
included: `confirm` on it is refused (rule 8), and it keeps its hand. Decided
2026-12-14, from story 044's art-director review
(`production/epics/interface-kit/story-044-the-loading-screen.md`,
"Art-director review (2026-12-14)", Concern 2): on the Loading sheet the hand
beside a line that could not be chosen drew a one-item menu, and taught the
player that the hand can point at something that does not answer.

The **brass hand** is the kit's one sign of focus: a small brass drop with a
point. It is the same piece that marks which hero is up on the HUD, and it
says the same thing there: this is where the player's hands are.

A piece that can be on or off shows it as a thing as well. A toggle is a brass
bolt, shot across and showing red when on. A chosen row carries a drop of red
wax, and a row not chosen carries none. The current tab is the leaf that
stands in front of the others. The art bible's grammar, "ready is solid ...
spent is hollow", holds: on a made thing, solid is a piece in its seat or a
tube that is full, and hollow is an empty seat or an empty tube.

The **barred mark** is the stroke: a pen stroke through words, a cut across a
tile. It is the kit's one sign for "cannot be used", and the "not bound" key
of rule 28 carries it too. A row that is unavailable and a row that is merely
not chosen are both lettered on vellum, so the stroke is what tells them
apart. The first mock-up drew the two alike and they could not be told apart.

Lettering appears only in these pairs:

| Lettering | On | For | Contrast |
|---|---|---|---|
| Ink | Vellum | Everything read | 10.0 to 1 |
| Note ink | Vellum | Notes and reasons, in the reading face's italic | 6.7 to 1 |
| Madder | Vellum | The line with focus, the first letter of a title, small headings | 5.4 to 1 |
| Faded ink | Vellum | An unavailable line, and nothing else | 4.2 to 1 |
| Dark, cut in | Bright brass | Names on plates, marks and words on key tiles | Not measured |

The figures are worked out from the mock-up's own tones and are *starting
figures*. The kit offers no other pair. Lettering is cut only in brass that is
kept bright: on old, patchy brass the mock-up's names could not be read.

Read lettering sits on vellum: ink on vellum is the one pair for everything
read, and no lettering is put straight on a table top's oak. So a line that
is read on a sheet whose table top is bare, such as a status line on the
Loading sheet, sits on a slip of vellum lying on the table, a plate under
rule 10. Recorded 2026-12-14 from story 044's art-director review, Concern 1:
the Loading sheet lettered its line in madder straight on oak, at 1.22 to 1.

**8. An unavailable piece keeps its place and takes focus.** A piece that
cannot be used now is not removed and not skipped. It is drawn Unavailable,
focus can rest on it, and while it has focus the screen's reason line says why
in one line. `confirm` on it plays the refusal cue and does nothing else.

Why: a piece that vanishes makes the layout jump, and a piece that is skipped
hides the rule from the player.

**9. Target size.** No piece that takes focus or a click is smaller than
`min_target`, 16 units, in either direction. That is 48 screen pixels at 1080
lines, the art bible's floor.

**10. Plates, sheets and panels.** A screen takes one of two forms.

- A **sheet** fills the display. Its content is laid out in the sheet frame and
  its ground runs on to the edges of the canvas, so the world is not seen while
  a sheet is open. A sheet is a thing lying on a table (a book, a map, a
  tray), and the table top is its ground.
- A **panel** is a plate smaller than the sheet frame, laid over the held
  world, which stays in view around it. A panel stands clear of the HUD pieces
  that stay in view under it.
- In the combat room two screens are panels of this kit owned by Game flow:
  the bare pause screen, with resume, quit and the draught rows of Hero
  actions' rule 24a, and the stand-in Defeat's bare screen, with "Try
  again" and "Quit" (`design/gdd/game-flow.md`, rules 11 and 11b; rulings
  R36 and R37). Game flow owns what they offer; this system owns how they
  are drawn.

Over a world that is running, no piece spans the width or the height of the
edge frame. A piece spans it when it reaches from one `edge_margin` to the
other: at least `edge_w - 2 × edge_margin` wide, or `canvas_h - 2 ×
edge_margin` high. That is the owner's "No full opaque bands". A sheet does not break
it, because the world is stopped behind a sheet and the sheet is the subject.
The mock-up's party rail is one board two thirds of the screen's width. That
keeps the letter of this rule; whether it keeps the owner's meaning is the
owner's to say, and `shots/1b_hud_plaques.jpg` shows the same row as four
separate boards. The choice belongs to the HUD, which chose four boards
standing together (its rule 5, 2026-12-12); the owner has not ruled.

Behind a panel the held world is shown as it was, neither dimmed nor tinted
(`held_world_dim` is 0). Why: plates are opaque and throw a shadow, so they
read over any view; the art bible forbids regrading a place; and a creature's
arm stopped in mid-air is itself the sign that the world is held. This is the
authoring agent's choice on a question Game flow left for the owner and the
art director. `shots/2_panel_camp.jpg` shows it. The owner saw that picture
on 2026-12-12 and faulted only the map ("rest is really cool"), but was not
asked about the undimmed world and did not speak of it.

#### Focus

**11. One focus.** While a screen is open, exactly one of its pieces has focus,
whichever device is in use. Focus is always drawn, on both devices, by the
brass hand of rule 7 on a piece that can act. A status line, which cannot
act, has focus but shows it no way: it looks as at Rest (rule 7; 2026-12-14,
story 044's art-director review). There is one focus, not one for the pointer and another
for the keys: whichever device moved last decides where it is.

While exploring there is no focus, and the brass hand is never drawn for the
pointer. If the player holds `free_pointer`, a HUD piece that can be clicked
answers the pointer as the HUD's rule 26 says: a corner key's metal is drawn
brighter while the pointer is on it, and a plate shows nothing until it is
clicked. On the HUD the hand means one thing only, the hero who is up (the
HUD's rule 23). Decided 2026-12-12 (ruling R95): this paragraph asked for the
whole Focused look, hand and all, and the HUD's rule 26 refused the hand; the
HUD's rule stands.

**12. Moving focus with `navigate`.** Each fire of `navigate` moves focus one
piece in that direction.

- A screen may name the neighbour of a piece for a direction, and a named
  neighbour wins. Failing that, the kit finds the nearest piece that way by
  position (formula 4), whether it lies inside the list or grid or beyond it.
- Only when neither gives a piece does a list or a grid wrap: a list to its
  other end, a grid to the far end of the same column (for up and down) or
  the same row (for left and right). A fire that Input and bindings marks as a
  repeat (its `repeat` flag is true: the direction is being held) never
  wraps; where nothing lies beyond, it stops at the last row or cell. So a fresh press down on a list's
  last row goes to a piece below the list if there is one, and wraps to the
  first row only if there is none (decided 2026-12-12 after the second review,
  ruling R63).
- Outside a list or a grid, if no piece lies that way, focus stays where it
  is.
- `navigate` has four directions. Input and bindings turns a diagonal push
  into one of them before it fires.
- Left and right on a stepper or a slider change its value and do not move
  focus. A stepper wraps round its values; a slider stops at its ends.

**13. Moving focus with the pointer.** When the pointer moves onto a piece that
takes focus, that piece takes focus. When it moves onto nothing, focus stays
where it was.

- A pointer at rest never takes focus. Only movement of at least
  `pointer_wake` units does, summed since the screen opened or focus was last
  moved by anything but the pointer, whichever is later. A list that scrolls under a resting pointer, or a
  screen that opens under one, leaves focus where the rules put it.
- When keys or a controller move focus, the pointer does not move.
- A click on a piece that takes focus gives it focus at once, whatever the
  pointer's rest; `pointer_wake` governs movement only. This is the "click
  gives focus first" of States and Transitions 1.

**14. Where focus starts.** When a screen opens, focus goes to the piece the
screen names as its first. When the screen above it closes, focus returns to
the piece that had it. A screen may ask for its last focus and page to be
remembered between openings; this is kept for the session and is not saved.

**15. Focus is never lost.** If the piece with focus is removed or hidden,
focus moves to the next piece in the same list, grid or plate, or else the one
before it, or else the screen's first piece. An empty list shows one
Unavailable row with the list's "nothing here" words, and that row takes
focus. An open screen always has at least one piece that takes focus.

**16. Acting.**

- `confirm` acts on the piece with focus, on the press. A click acts on the
  piece under the pointer, on the release, and only if the release is over the
  piece that was pressed. A press dragged off a piece and released does
  nothing.
- `back` closes the topmost open thing: a notice if one is showing, since
  nothing beneath it takes input (rule 24); otherwise the letter board;
  otherwise the screen. Every screen states what `back` does at its last level. `back`
  never discards something the player made without a notice first (rule 24).
  A draft is the one exception: `back` drops it with no notice, because the
  field's kept words are unchanged (rule 39).
- `secondary` is the one extra act a screen may give the piece with focus, such
  as "drop" in a pack. Each screen states what it does.
- `tab_previous` and `tab_next` change the page of a tabbed sheet and wrap
  round. A tab can also be clicked. The new page's focus is its remembered
  piece, or its first.
- `scroll` moves the scrolling piece that holds the focus, or else the screen's
  main scrolling piece. The mouse wheel moves the scrolling piece under the
  pointer, `wheel_rows` rows a notch; a stick at a full push moves it
  `scroll_rate` rows a second. A list also scrolls by itself to keep the row
  with focus in view, with `scroll_lead` rows showing beyond it (formula 7).
- At most one act happens on a screen in a frame. If two acts arrive in one
  frame, the one with the earlier time acts and the other is dropped:
  `confirm` by its press time, a click by its release time, since that is
  when each acts. On equal times `confirm` acts. The later of the two is
  dropped silently: no cue and no outcome (rule 44; decided 2026-12-12 after
  the second review, ruling R62).

**17. Nothing by pointer alone.** Every act on every screen can be done with a
controller alone and with keys alone. Nothing is shown on hover that is not
also shown on focus. Anything that can be done by dragging can also be done by
`confirm` to pick up and `confirm` to put down. Where a piece can be dragged, a
press becomes a drag only after the pointer has moved `drag_start` units.

#### Screens

**18. Layers.** The interface draws in four layers, back to front:

1. **Over-world**: the HUD and any prompt shown while exploring.
2. **Screens**: sheets and panels, stacked.
3. **Notices.**
4. **The pointer.**

**19. One screen, one mode.** Every screen is bound to one of Game flow's
modes, and the display follows Game flow's announcements: when a mode with a
screen comes into effect its screen is shown, and when the mode is left its
screen is removed. A screen is never drawn without its mode, and a mode never
lacks its screen.

A system that wants its screen open asks this system, and this system asks
Game flow for the mode. Systems that own screens do not ask Game flow
themselves. Each still adds its own mode to Game flow at start-up and reads
its own `open_` action (Game flow, rules 12 and 16).

A screen's definition states: its name, its mode, its form (sheet or panel),
its first piece, what `back` does at its last level, what `secondary` does if
anything, which of the prompt row's actions it uses (rule 30), and whether its
focus is remembered.

**20. Opening.** When Game flow says yes, the mode takes effect at the start of
the next frame, and on that frame the screen is drawn, focus is set and input
is live. The screen is drawn whole on that frame, a little short of its place,
and settles into place over `arrive_time` (formula 9). It never fades in. The
player can act during the arrival. If Game flow says no, nothing is drawn and the asking
system is told why. A screen whose yes is displaced in the same frame, before
its mode takes effect (Game flow, rule 8), is treated as refused: nothing is
drawn and its owner is told "displaced".

**21. Closing.** A screen closes when its owner asks, when the player backs out
of its last level, or when Game flow closes it from outside. It is removed in
one frame with no leaving motion, so the world is seen, and runs, at once. A
screen closed from outside drops any draft (rule 39) and any notice it had
raised, and applies nothing half-done.

**22. Swapping.** This system may ask Game flow to replace the mode on top with
another in one change (Game flow's swap, added with this document). The level
in force does not drop between the two, so the world does not run for a frame
while the player goes from one screen to another. Whether any two screens
offer this is for the systems that own them.

**23. Stacking on the display.** Screens stack as their modes stack. Only the
top one takes input. A sheet hides everything beneath it, the HUD included. A
panel leaves what is beneath it in view. A screen that is not on top keeps its
focus in memory but draws it at Rest, so the display never shows two brass
hands for focus.

**24. Notices.** A notice is a small panel with a message and one to three
choices. It must be answered before anything else on the display takes input.

- A notice is shown in a mode of its own, **Notice**, which Game flow owns
  (ADR-0004 Decision 9); each notice shown is owned by whoever asked for it.
  The mode is an overlay, Stopped, with the Menu input context, enterable from every
  mode except Boot, with no pause menu over it, at priority 95. A notice
  therefore stops the world like any menu, and can be answered even over a
  loading screen, whose own input context takes no input.
- While the world is running, a notice is shown only in answer to a press the
  player has just made, such as `use` on a shrine; the asker names the press.
  "Just made" means read on the frame of the ask or on the frame before.
  Nothing the game does by itself may stop a running world with a notice. It
  uses the message line, or waits for the next screen. Why: Pillar 4, and Game
  flow's rule 13, "No system may add a mode that the game enters by itself
  because a fight begins or ends".
- Every notice names one **safe choice**, the one that changes and loses
  nothing. `back` chooses it, and focus starts on it. A notice without a safe
  choice cannot be built.
- One notice shows at a time. Others wait in the order raised, up to
  `notice_queue_max`; a notice asked for beyond that is refused and the asker
  told.
- If the screen that raised a notice is closed from outside, the notice is
  dropped unanswered. Nothing changes, and its owner is told it was dropped.
- A notice may ask to be answered by **any input**: the first meaningful input
  from any device answers it and does nothing else. Meaningful input is what
  Input and bindings' rule 9 counts: a key or button press, a wheel notch, a
  stick pushed past `switch_stick_min`, or the mouse moved past
  `switch_mouse_min` within `switch_window`. Smaller stick or mouse movement
  does not answer it. This is for "controller
  lost" (Game flow, rule 17), where the player may have no working controller
  to choose with. An any-input notice has exactly one choice, and that choice
  is its safe choice.
- **Two askers.** Game flow owns the Notice mode (its priority, level and
  stack rule); each notice shown is owned by whoever asked for it. A notice
  of Game flow's own (a stall, a failure, quit only, a lost controller)
  displaces a notice of this system that is showing or waiting; that notice
  keeps its place at the head of its queue and is asked for again when the
  top is free. A notice of this system asked for while one of Game flow's
  shows waits in the queue (ADR-0004 Decision 9; ruling R97).
- **No answer in the first frame.** A notice takes no answer in the frame it
  is first shown. The first press that can answer it is one read in a later
  frame, after it has been drawn, so an Enter pressed to keep a typed name
  cannot answer a notice the player has not yet seen. This holds for this
  system's notices and for Game flow's (ADR-0011 Decision 6; ruling R97).

Words that must not stop the world do not go in a notice. They go in the
message line.

**25. The message line.** A message is one slip of words that shows for a time
and needs no answer, such as "The door is barred from the other side". It
never takes focus and never stops the world.

- A message shows for a time worked out from its length (formula 6), measured
  on the interface clock.
- At most `message_lines_max` messages show at once, counted in messages (one
  slip each), not in lines of lettering. The HUD may show fewer when its
  height bound is reached (its formula 8). Later ones wait their turn in the
  order asked. A message identical to one now showing restarts that one's time
  instead of showing twice.
- Where the line sits is the HUD's to decide. Its lettering sits on a plate
  like all lettering. The HUD puts messages in the upper left corner (its
  rule 29).
- A message whose words outrun the slip the HUD gives it goes on to a
  further line of that slip. It is never cut (the HUD's rule 31, added
  2026-12-12).
- A message waiting when a sheet opens is shown after the sheet closes. A
  message showing or waiting when a base mode changes is dropped (ruling
  R88).

#### Prompts and button pictures

**26. A prompt names an action, never a key.** A prompt is built from the name
of an action. The kit asks Input and bindings which inputs are bound to that
action on the active device and draws the picture of the first slot that has
one. No screen, and no line of text, ever names a key or a button in words.
Running text places a button picture by naming the action (rule 33).

**27. Picture families.** A family is a full set of pictures for one kind of
device.

- *Keyboard*: a square brass key tile from the kit carrying the letter or word
  the player's own layout prints on that key, cut in the kit's lettering. No
  picture is drawn per key.
- *Mouse*: left, right and middle button, wheel up and down, and movement.
- *Controller, by position*: round brass studs, where a key is a square tile.
  The four face buttons as a diamond with one filled, the bumpers, the triggers, each stick and its click, the four d-pad
  directions and the two centre buttons. This family names no maker and is
  always present.
- *Controller, by maker*: added only where the controller's make can be told
  and a full family for it exists. Store platform integration may supply the
  store's own.

A family that lacks a picture for any input is not used. When the make is not
known, the family by position is shown, so the game never shows another
maker's signs.

**28. Not bound.** If the action has no input on the active device, the prompt
shows the "not bound" mark, a blank key tile with a stroke cut across it, and
keeps its words, except where a piece's owner states otherwise: the HUD draws
no pick key on a hero's plate when that pick is not bound (its rule 26), and
both documents say so.

**29. Following the device.** When the active device changes, every button
picture on the display changes within `device_swap_time`, 0.10 s. A prompt
keeps the width of the widest picture any device has for its action, so
nothing else on the screen moves when the pictures change.

**30. The prompt row.** Every screen shows, in one fixed place at the foot of
the sheet frame or panel, a prompt for each of `confirm`, `back`, `secondary`
and the tab actions that its definition says it uses (rule 19), and for no
other, with words for what it does on the piece with focus. A prompt with nothing to do now is drawn Unavailable. It
is not removed, so the row does not jump. A prompt can be clicked and then does
what its action does.

#### Text

**31. Every word comes from a keyed table.** No system writes words the player
reads into its rules, its data or its code. It writes a **text key**, and the
table gives the words for the player's language. This holds from the first
piece of content, test content in the combat room included. The one exception
is words the player typed, such as a hero's name, which are stored as typed.
The start-up failure screen (Game flow, rule 18) is the other exception, to
this rule and to the kit: it is drawn with the engine's own font and theme,
and if the text tables cannot be read either it shows last-resort English
lines written in code, because the kit, the fonts or the tables may be what
failed (ADR-0007 Decision 8; ruling R97).

**32. Keys.** A key is two to five words in lower-case letters, digits and
underscores, joined by dots, at most 64 characters: for example
`action.walk_slowly.name` or `ui.notice.controller_lost.body`. The first word
is the group, and each group has one owning system:

| Group | Owner |
|---|---|
| `ui.` | The kit and each screen's own fixed words |
| `action.` | Input and bindings (names of actions) |
| `hero.`, `stat.` | Heroes and party |
| `cond.` | Conditions |
| `act.` | Hero actions |
| `creature.` | Creature roster and threat reading |
| `item.`, `spell.`, `skill.` | The systems that own each |
| `place.`, `person.`, `line.`, `journal.` | World structure; People and conversation; Journal |
| `sound.` | Sound playback and mix (caption keys) |
| `sys.` | Game flow, Save and load, Settings |

A key is an identity. Once content uses a key it is never renamed; its words
may change freely. Each key carries a note for whoever translates it, saying
where it is shown and what any value in it stands for.

**33. Values, counts and pictures inside words.**

- A value is named in braces, `{name}` or `{amount}`, never given by position,
  and a sentence is never glued together from parts, so another language can
  put the parts in its own order.
- Where a count changes the form of a word (one arrow, two arrows), the table
  holds one entry for each form the language needs. English needs two.
- A button picture is placed in running text by naming its action:
  `{action:use}`.
- Numbers are written by the player's language: its mark for thousands and
  for decimals.

**34. A missing key shows itself.** If a key has no words in the player's
language, the English words are shown. If it has none in English either, the
key itself is shown in square brackets. The fault is written once to the
developers' log for each key. The display is never left blank and the game
never stops for it.

**35. Three voices.** The art bible gives the lettering three voices. The kit
fixes which piece speaks in which, so no screen chooses a face. All three are
outline faces, drawn smooth at the size they are shown (rule 1).

| Voice | Used by | Capitals | Lines apart | Body |
|---|---|---|---|---|
| Hand face | Labels, choices, toggles, steppers, text fields and the words of a prompt | 9 | 20 | 17 |
| Title face | A screen's title; the name at the head of an inspection panel or a notice; the figure on a harm chip for a telling blow (Combat presentation, rule 28) | 14 | 28 | 25 |
| Reading face | Text blocks: anything longer than one line; the figure on a harm chip for a glancing or a solid blow or a condition's tick (Combat presentation, rule 28) | 7 | 12 | 10 |

"Body" is the height from the top of the tallest letter to the bottom of a
letter that hangs below the line, the measure the text floors use (formula 5).
All nine figures are *starting figures*, measured on the mock-up's stand-in
faces at 1080 lines and rounded to the unit. A list row of one hand line is
`hand_line_pitch` high: the hand face's lines apart, 20 units.

The reading face has two more settings. They are not voices of their own.

- Its **italic**, at the reading size and in note ink, for notes, the reason
  line and the message line.
- Its **small capitals**, for one to three words: a name cut on a plate, a word
  cut on a key tile, the name on a tab, a small heading. Their capitals are at
  least `small_caps_min`, 6 units, tall.

The first letter of a title is written in madder.

The **plain lettering** option, off by default, replaces the hand face and the
italic with the upright reading face, the hand at its Large size. It is for
players who cannot read a pen hand comfortably.

Numerals in the reading face are all the same width, so columns of numbers
line up.

**36. Text size.** The player chooses one of three sizes for the reading face,
its italic included:

| Size | Capitals | Lines apart | Body |
|---|---|---|---|
| Standard | 7 | 12 | 10 |
| Large | 10.5 | 18 | 15 |
| Largest | 14 | 24 | 20 |

Each is the same outline face set larger, by half and by two. The hand face, the title face and
the small capitals do not change size. So three faces are needed in all: the
hand, the title, and the reading face with its italic and its small capitals.

Standard is the default wherever it meets the text floor (formula 5, which is
the rule). At the starting values it does on every supported screen that is at least 1.42 times as wide as it is tall,
which covers 16:9, 16:10 and 3:2. On a squarer screen the default is Large.

Nothing the player reads as running text is set smaller than the reading face
at Standard. Small capitals are the one thing smaller, and they are never more
than three words.

**37. Fitting words.** Every piece that holds words holds them at every text
size and in every language.

- A text block wraps at word breaks and scrolls when its words outrun its box.
  Its lines are set left, never stretched to both edges, and never broken
  inside a word.
- A text block is between `block_w_min` and `block_w_max` units wide, 190 to
  288. At Standard that gives 49 to 74 characters to a line, inside the art
  bible's 45 to 75, and at Largest never fewer than 24 (formula 8).
- A label or a choice is given room for `text_growth`, 40%, more characters
  than its English words, because other languages run longer.
- If words still cannot fit a one-line piece, they end in an ellipsis mark and
  the full words are shown in the reason line while the piece has focus. Words
  are never clipped by the edge of a box and never run under another piece.
- Lettering always sits on a plate, never directly on the world.

**38. Languages and letters.** The base language is English. The three faces
cover the Latin letters with the accents of western and central European
languages. Text runs left to right. A language that needs other letters needs
new faces, and that is decided with Localisation readiness.

#### Typing

**39. Fields and drafts.** A text field starts taking typed words when the
player uses `confirm` on it or clicks it. Focus alone does not start typing.

- What is typed is a **draft**. It starts as the field's kept words, with the
  text bar at their end. The kept words change only when the draft is kept.
- `confirm` keeps the draft. `back` drops it and the field shows what it held
  before.
- Clicking another piece keeps the draft, if it is valid, and then the click
  acts. If the draft is not valid, the field returns to what it held before.
- If the screen is closed from outside, the draft is dropped.
- A field states its longest length, and whether it may be left empty. Spaces
  at either end are removed when a draft is kept. A character the faces cannot
  draw is refused with the refusal cue.
- A draft that is not valid cannot be kept with `confirm`: the refusal cue
  plays and the reason line says why.

With keyboard and mouse active, typing uses Input and bindings' Text entry
context. There `delete` removes the character before the text bar; its keys
are Input and bindings' defaults (Backspace and Delete).

**40. The letter board.** When typing starts while a controller is the active
device, a letter board opens under the field: a grid of keys from the kit for
letters, digits, space, delete and "done", with pages for capitals and for
accented letters.

- The board is an ordinary grid in the Menu context. `navigate` moves over it,
  `confirm` types the key with focus, `secondary` deletes the last character
  (the board's "erase"; `delete` belongs to Text entry on keys and has no
  controller default),
  the tab actions change page, and `back` closes the board and drops the
  draft. "Done" keeps the draft.
- While the board is open the live input context is Menu, whatever mode
  opened it, Conversation included, so erasing and turning the page work
  wherever the field is. This system tells Input and bindings when a board
  opens and closes (its States and Transitions 1). Decided 2026-12-12 at
  the cross-document review (ruling R30).
- If the player starts using the keyboard while the board is open, the board
  closes, the draft stays, and typing goes on in the Text entry context. The
  key that woke the keyboard is not typed.
- If the player picks up the controller while typing on the keyboard, Text
  entry ends, the draft stays and the board opens.
- Where the store offers its own on-screen keyboard, Store platform
  integration may put it in the board's place.

#### Cues, motion and time

**41. The kit's cues.** The kit asks Sound playback and mix for an Interface
sound at each of these moments, the same on every screen: focus moved; an act
confirmed; `back`; a refusal; a page changed; a value stepped; a character
typed; a screen arrived; a notice raised; a message shown.

- A screen may replace the cue of one of its acts with its own, such as the
  sound of a purchase. No screen may remove the refusal cue.
- The focus cue plays at most once in the gap in force, however focus moved.
  The gap in force is the smaller of `focus_cue_gap` and Input and bindings'
  `nav_repeat_interval`, so a held direction ticks at each step; a step that
  falls one frame early, inside the gap, may lose its tick to that frame's
  jitter.
- **One press, one cue.** Each `confirm`, click, `back`, `secondary` or tab
  press asks for one cue, on the frame it is read, except a press dropped by
  rule 16, and a `confirm` or click on a status line (rule 7), which ask for
  none (rule 44): the refusal cue if it is
  refused; otherwise the page cue for a tab press, the key cue for a key of
  the letter board, and the confirm or back cue (or the screen's own, above)
  for the rest. What the press then causes plays no cue of its own: no focus
  cue for focus set by a page change, by a screen opening or closing, or by a
  notice going; no arrival cue for a screen it opened; no notice cue for a
  notice it raised. The arrival and notice cues play only when no press on a
  screen caused them, such as a screen opened by an `open_` action while
  exploring.
- No cue is the only sign of anything. Each one goes with something the player
  can see.

**42. Motion.** The pieces are things, and they move as things do: a short
way, quickly, and then they are still.

- A change of state is instant: focus, a page, a value.
- A screen is drawn whole from its first frame, `settle_dist` units above its
  place, and settles down into place over `arrive_time` (formula 9), as a
  sheet is set down on a table. It leaves in one frame. Only a sheet's
  content settles; its ground stays in place to the canvas edges from the
  first frame, so no world shows (rule 10).
- A pressed piece shows its Pressed look for `press_time` and returns.
- Nothing fades in or out, blurs, bounces, overshoots, spins or glows.
- Nothing flashes more than `flash_max`, three, times in a second, and no flash
  is larger than the piece it belongs to. A flash is a piece, or a part of it,
  going brighter and back, or showing and hiding, as the text bar in a field
  blinks. A mark that turns or moves and keeps its brightness, such as the
  working mark, is not a flash.
- With the player's **interface motion** option off, screens arrive in place
  and no piece moves or shakes.

The owner's verdict was on the look and said nothing of motion. This rule
follows from the look: things that are made do not jump between positions on a
grid. It is the authoring agent's choice and is open to the owner.

**43. The interface clock.** Every time in this document is measured on Game
flow's interface clock, which never stops. A held world never holds a menu,
and a slowed world never slows a prompt.

**44. Every press answers.** Every `confirm`, `back`, `secondary` and tab press
on an open screen gives the player something to see and to hear on the frame
it is read: the act, or the refusal with its reason. The silent cases, the
only presses that may do nothing, are these: `navigate` toward an edge with no
piece beyond it and no wrap (rule 12); the later of two acts in one frame,
which is dropped with no cue and no outcome (rule 16; ruling R62); and
`confirm` or a click on a status line, which cannot act and gives no look, no
cue and no outcome (rule 7; 2026-12-14, story 044's art-director review).

#### The pointer

**45. The pointer.** While Input and bindings says the pointer is free, the
kit draws the game's own pointer in the top layer and the desktop's pointer is
not shown inside the window.

- It is a piece from the kit: a quill, with the tip of its nib as the spot that
  clicks, in a box of `pointer_size` units. *Proposal*: the art director has
  not drawn it.
- It is drawn in units like every other piece, but it moves by single screen
  pixels, with no easing and no trail, so it is never behind the hand.
- It changes shape only over a text field, to a text bar. It does not change
  colour to say that something can be clicked; the brass hand says that.

### States and Transitions

The system holds five small sets of states. They are independent of each other
except where a row says otherwise.

**1. A piece that takes focus.** The looks are in rule 7.

| State | Entry Condition | Exit Condition | Behavior |
|---|---|---|---|
| Rest | The start; or focus moved away | Focus arrives; or the piece becomes unavailable | Drawn at Rest. Takes no press. |
| Focused | Focus arrives (rules 12 to 15) | Focus moves away; `confirm` or a click goes down on it; it becomes unavailable | Drawn with the brass hand. The reason line and the prompt row describe it. |
| Pressed | `confirm` goes down, or a click goes down on it | For `confirm`, `press_time` has passed. For a click, the button is released or dragged off, but not before `press_time` has passed | Drawn Pressed. A `confirm` acts on entry; a click acts on release over the piece. Returns to Focused. |
| Unavailable | The screen that owns it says it cannot be used now | The screen says it can; or focus arrives | Drawn Unavailable. Stays in its place. |
| Unavailable with focus | Focus arrives on an Unavailable piece; or a Focused piece becomes unavailable | Focus moves away; or it becomes usable (to Focused) | The reason line says why. `confirm` plays the refusal cue. |

Not valid: Pressed from Rest without passing through Focused (a click gives
focus first, rule 13); Pressed from either Unavailable state.

**2. A screen.**

| State | Entry Condition | Exit Condition | Behavior |
|---|---|---|---|
| Closed | The start; or it was closed | Its owner asks for it, or Game flow enters its mode | Not drawn. Its remembered focus and page are kept if it asked for that. |
| Asked | Its owner asked this system, which asked Game flow | Game flow answers in the same frame: yes (to Arriving on the next frame) or no (to Closed); or the yes is displaced later in the same frame by a request of higher priority (to Closed; Game flow, rule 8) | Nothing is drawn yet. On a displaced yes its owner is told "displaced" and treats it as a no. |
| Arriving | Its mode came into effect | `arrive_time` has passed (to Open); or a notice or another screen goes on top (to Covered; it goes on settling beneath for what is left of `arrive_time`); or it is closed | Drawn whole, settling into place (formula 9). Focus is set and input is live from the first frame. |
| Open | The arrival is done | Another screen or a notice goes on top (to Covered); or it is closed | On top. Takes input. |
| Covered | A screen or notice is above it | Everything above it has closed (to Open); or it is closed from outside | Takes no input. A sheet above hides it; a panel or notice above leaves it in view with its focus drawn at Rest. |

Closing is a single frame from any state but Closed, with no state of its own.
Not valid: Open without Arriving first; two screens Open at once.

**3. A text field.**

| State | Entry Condition | Exit Condition | Behavior |
|---|---|---|---|
| Resting | The start; or typing ended | `confirm` or a click on the field | Shows its kept words. Behaves as any piece that takes focus. |
| Typing on keys | Typing starts with keyboard and mouse active; or the keyboard wakes while the board is open | `confirm`, `back`, a click elsewhere, the screen closed from outside, or the controller becoming active (to Typing on the board) | Input and bindings' Text entry context is live. Shows the draft and a text bar that blinks no faster than `flash_max`. |
| Typing on the board | Typing starts with a controller active; or the controller wakes while typing on keys | "Done", `back`, the screen closed from outside, or the keyboard becoming active (to Typing on keys) | The Menu context is live, whatever mode opened the board (rule 40). The letter board is open and holds the focus. |

On every exit the draft is kept or dropped by rule 39. The draft passes
unchanged between the two typing states.

**4. A notice.**

| State | Entry Condition | Exit Condition | Behavior |
|---|---|---|---|
| Waiting | It was asked for while another notice was showing | The notices ahead of it are answered or dropped | Not drawn. Holds its place in the order. |
| Showing | It was asked for with none showing, or its turn came, and Game flow entered the Notice mode | A choice is made, `back` is pressed, any input arrives (for an any-input notice), or its screen is closed from outside | Drawn on the notice layer. Focus starts on the safe choice. Nothing beneath takes input. |
| Answered | A choice was made | Not applicable | Its owner is told the choice. The Notice mode is left, unless another notice is waiting, in which case that one shows in the same mode. |
| Dropped | Its screen was closed from outside; or the queue was full when it was asked for; or it was asked for over a running world with no press of the player's | Not applicable | Nothing changes. Its owner is told it was dropped. |

**5. A message.**

| State | Entry Condition | Exit Condition | Behavior |
|---|---|---|---|
| Waiting | It was asked for while `message_lines_max` were showing, or while a sheet was open | A line is free and no sheet is open (to Showing); or the base mode changes (to Gone; ruling R88) | Not drawn. Keeps its order. |
| Showing | A line is free | Its time has passed (formula 6); or the base mode changes | Drawn on its plate. Its time runs on the interface clock, so it also runs behind a panel. |
| Gone | Its time passed, or it was dropped (while Showing or Waiting, when the base mode changed) | Not applicable | Removed in one frame, or, if it was Waiting, never drawn. |

A message asked for again while it is Showing restarts its time and does not
show twice.

### Interactions with Other Systems

Input and bindings, Game flow, Sound playback and mix, the HUD and Combat
presentation and feedback have design documents, as do Heroes and party, Hero
actions, Conditions and Creature roster, which use the keyed table (see
Dependencies). Every row for a system not yet written is this document's side
of the agreement and is provisional. "Out" is what this system hands over; "In" is what it is given.

| System | Out | In | Who owns what |
|---|---|---|---|
| 1 Input and bindings | Requests to start and end Text entry. The bindings screen's request to start Capture, passed on. Word that a letter board has opened or closed (rule 40). | `navigate` (four directions, each fire with its `repeat` flag), `confirm`, `back`, the tab actions, `secondary`, `scroll`, typed characters and `delete`, each press with its time. The active device. The inputs bound to any action on the active device. The pointer's state and place. | Input and bindings owns which device and which input. This system owns drawing the picture, moving focus, hover and click on pieces, and the letter board. |
| 6 Game flow | Requests to enter, leave and swap the modes of screens. Requests for its own notices in the Notice mode, which Game flow owns. The kit, with which Game flow's notices (its rules 17 and 18) and the combat room's bare pause and Defeat screens are drawn (rule 10; ruling R76). | Every announcement. The interface clock. A yes or no to each request. Game flow's requests for its notices (rule 24). | Game flow owns the stack and what each mode stops. This system owns what is drawn for a mode and makes the display follow the stack. |
| 28 Settings | Three player options with their defaults: text size, plain lettering, interface motion. | The stored values at launch; each change. | Settings owns storage. This system owns the options and what they do. |
| 36 Sound playback and mix | Requests for Interface sounds, one for each cue of rule 41. | Nothing | Sound playback owns how a cue is played and its volume option. What each cue sounds like is the audio director's. |
| 4 Period rendering | The rule that the interface is a separate layer over the finished world picture (rule 1). | The world picture, filling the screen beneath the interface. | Period rendering owns the world picture and how it is fitted to the screen. Nothing of the interface is drawn into it. |
| 30 HUD | The kit, the edge frame, the over-world layer, the message line, prompts. | Where its pieces sit, and in which modes they show. | The HUD owns its layout and what it shows. This system owns the pieces it is built from. |
| 31 Combat presentation and feedback | The edge frame, the kit's vellum, ink and text sizes, interface motion, `flash_max`. | One addition to the kit: the edge mark, an iron wedge in four forms and three sizes (its rule 29). A vellum chip for a figure (its rule 28). | Added 2026-12-12. System 31 owns when its pieces show; the HUD gives the edge mark its place. This system owns what they are made of. |
| 5 Interaction | A prompt for `use`; the message line. | The words to show, as keys. | Interaction owns when a prompt shows and what it says. |
| 19, 32, 33, 34, 35, 40 (Party creation, Hero menus, Map, Conversation and service screens, Title and system menus, Journal) | The kit, the sheet frame, opening, closing, swapping, notices, focus and the prompt row. | Each screen's definition (rule 19) and its layout. | Each owns what its screen shows and does. Whether two screens can be swapped is theirs. |
| 42 Accessibility options | The text floors, text size, plain lettering, interface motion, and the rule that nothing is told by colour, by sound or by hover alone. | Further options, when it is designed. | System 42 owns anything beyond these, such as reading the screen aloud. |
| 43 Localisation readiness | The keyed-table rule, the form of a key, values and counts in words, room for longer languages, the letters the faces cover. | Nothing yet | System 43 owns delivery: the files, adding a language, checking one. |
| 44 Store platform integration | The places where a picture family or an on-screen keyboard can be supplied. | The store's own button pictures; the store's keyboard where one exists. | System 44 owns only what the store supplies. |
| 27 Save and load | Nothing. This system saves nothing. | Nothing | A saved game stores keys and values, never words, except words the player typed. |
| Every system that shows words (7, 9, 10, 11, 13, 18, 22, 38 and others) | The keyed table and the rule. | Its words, under keys in its own group (rule 32). | Each owns its words. This is a rule on each document, not a new dependency in the index. |

Relations the systems index does not list. Each is flagged for the index's next
mapping pass:

- **36 Sound playback and mix**: this system asks it for cues. A soft
  dependency of this system on 36; the kit works in silence without it.
- **28 Settings**: stores this system's three options, by the registry
  contract. Settings does not list this system.
- **5 Interaction**: its prompt and its messages are built from this kit, so 5
  depends on this system.
- **4 Period rendering**: shares rule 1 with this system. The index says the
  shared rule lives in the art bible; it now lives here, and the art bible's
  amendment points to it.

## Formulas

All sizes are in interface units unless a row says screen pixels. All times
are in seconds on the interface clock. Every value marked "data file" is a
tuning knob (see Tuning Knobs).

### 1. The size of a unit

The ui_scale formula is defined as:

`ui_scale = min(screen_w / frame_w, screen_h / frame_h)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| screen_w | int | 640–7680 screen pixels | the display | The width of the game's window or screen. |
| screen_h | int | 360–4320 screen pixels | the display | Its height. |
| frame_w | int | 640 | fixed by this design | The width of the sheet frame. |
| frame_h | int | 360 | fixed by this design | Its height. |

**Output Range:** a number from 1.0 to 12.0, not rounded. On a supported screen
(rule 5) it is 2.0 or more.
**Example:** 1920 by 1080: min(3.0, 3.0) = 3.0. 1680 by 1050: min(2.625, 2.917) =
2.625. 3440 by 1440: min(5.375, 4.0) = 4.0.

Boundaries worked: 1280 by 720 gives exactly 2.0; 1279 by 719 gives 1.997. The
smallest screen in range, 640 by 360, gives 1.0.

Why it is not a whole number: the first design rounded it down, so that every
pixel of bitmap lettering was the same size. Smooth lettering does not need
that, and rounding down left a sheet filling as little as two thirds of a
screen's height.

### 2. The canvas

The canvas formulas are defined as:

`canvas_w = screen_w / ui_scale`

`canvas_h = screen_h / ui_scale`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| screen_w, screen_h | int | as formula 1 | the display | The screen, in screen pixels. |
| ui_scale | float | 1.0–12.0 | formula 1 | Screen pixels to a unit. |

**Output Range:** canvas_w is 640 or more and canvas_h is 360 or more, and one
of the two is exactly its frame's figure. Neither is rounded. On the
supported shapes, 4:3 to 32:9 (rule 5), canvas_h is 360 to 480 and canvas_w
is 640 to 1280. Outside them the formulas still hold and give a taller or
wider canvas; nothing is tested there.
**Example:** 2560 by 1080 with ui_scale 3.0: canvas 853.3 by 360. 1680 by 1050
with ui_scale 2.625: canvas 640 by 400. 1366 by 768 with ui_scale 2.133: canvas
640.3 by 360.

Boundaries worked: because ui_scale is the smaller of the two ratios, the
direction that set it comes out at exactly 640 or 360 and the other is never
less. No screen pixel is left over, so the canvas has no offset. At the ends
of the supported shapes: 1920 by 1440 (4:3) with ui_scale 3.0 gives 640 by
480; 5120 by 1440 (32:9) with ui_scale 4.0 gives 1280 by 360.

### 3. The two frames

The frame formulas are defined as:

`edge_w = min(canvas_w, canvas_h * 16 / 9)`

`edge_x = (canvas_w - edge_w) / 2`

`sheet_x = (canvas_w - frame_w) / 2`

`sheet_y = (canvas_h - frame_h) / 2`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| canvas_w, canvas_h | float | 640 and up; 360 and up (640 to 1280; 360 to 480 on the supported shapes, rule 5) | formula 2 | The canvas. |
| frame_w, frame_h | int | 640; 360 | fixed by this design | The sheet frame. |

**Output Range:** edge_w is always 640: formula 2 makes one side of the
canvas exactly its frame figure, so either canvas_w is 640 or canvas_h is
360 and canvas_h × 16 / 9 is 640. The edge frame is edge_w by
canvas_h units with its left edge at edge_x; on the supported shapes it is
360 to 480 units high, and edge_x runs from 0 (4:3) to 320 (32:9). Outside
them the formulas still hold. The sheet frame is 640 by 360
with its top left at (sheet_x, sheet_y). All four results are 0 or more.
**Example:** 3440 by 1440 (canvas 860 by 360): edge_w = min(860, 640) = 640,
edge_x = 110; sheet_x = 110, sheet_y = 0. 1280 by 800 (canvas 640 by 400):
edge_w = min(640, 711.1) = 640, edge_x = 0; sheet_x = 0, sheet_y = 20. 1680 by
1050 has the same canvas as 1280 by 800 and gives the same four figures.

Boundaries worked: at 4:3 (canvas 640 by 480) edge_w = min(640, 853.3) =
640, edge_x 0, sheet_x 0, sheet_y 60. At 32:9 (canvas 1280 by 360) edge_w =
min(1280, 640) = 640, edge_x 320, sheet_x 320, sheet_y 0. On every 16:9
screen both frames are the whole canvas. The
edge frame is never narrower than the sheet frame, because canvas_h is at
least 360 and 360 x 16 / 9 is 640.

### 4. The nearest piece in a direction

The nav_score formula is defined as:

`ahead = max(0, c_near - f_far)`

`side = max(0, c_lo - f_hi, f_lo - c_hi)`

`nav_score = ahead + nav_side_weight * side`

It is written for "right". For the other three directions the same formula is
used with the axes turned. A piece is a candidate only if it takes focus, is on
the top screen, is in view or in a list that can scroll to it, and its centre
lies further in the direction than the centre of the piece with focus. The
candidate with the lowest score takes focus. Ties go to the smaller `side`,
then to the piece nearer the top, then to the one nearer the left.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| f_far | float | 0–canvas_w | calculated | The edge of the piece with focus that faces the direction (its right edge). |
| c_near | float | 0–canvas_w | calculated | The candidate's edge that faces back (its left edge). |
| f_lo, f_hi | float | 0–canvas_h | calculated | The top and bottom of the piece with focus. |
| c_lo, c_hi | float | 0–canvas_h | calculated | The top and bottom of the candidate. |
| nav_side_weight | float | 1.0–4.0 | data file | How much a step sideways counts against a candidate. Starting value 2.0. |

**Output Range:** 0 and up, in units. Inside the sheet frame it cannot pass
640 + 4.0 x 360 = 2080.
**Example:** the piece with focus has its right edge at 160 and spans rows 100
to 117. Candidate A has its left edge at 180 and spans rows 100 to 117: ahead
20, side 0, score 20. Candidate B has its left edge at 162 and spans rows 130
to 147: ahead 2, side 13, score 2 + 26 = 28. A takes focus, although B is
nearer. With a weight of 1.0, B would score 15 and take it: a press of "right"
would jump down a row.

Boundaries worked: pieces that overlap give ahead 0, never a negative score. A
candidate straight ahead always has side 0. With no candidate, focus stays
(rule 12).

Why 2.0: a press of a direction should stay in its row or column whenever
anything is there, and leave it only when nothing is.

### 5. The text floor

The floor_met formula is defined as:

`text_px = body * ui_scale`

`floor_met = text_px >= max(screen_h / body_floor_div, body_px_min)`

`default_size = the first of Standard, Large, Largest for which floor_met is true; Largest if none`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| body | int | 10, 15 or 20 for the reading face; 17 for the hand face; 25 for the title face | rules 35 and 36 | The body height of the face at that size, in units. |
| ui_scale | float | 1.0–12.0 | formula 1 | Screen pixels to a unit. |
| screen_h | int | 360–4320 screen pixels | the display | The screen's height. |
| body_floor_div | int | 30–60 | data file | The art bible's floor: body text no smaller than this share of the screen's height. Starting value 45. |
| body_px_min | int | 14–24 screen pixels | data file | A second floor in screen pixels, for small displays, where a share of the height is too little. Starting value 18. |

**Output Range:** text_px from 10 to 300 screen pixels; floor_met true or
false; default_size one of the three sizes.
**Example:** 1920 by 1080, Standard: 10 x 3.0 = 30 against max(24, 18), met.
1680 by 1050, Standard: 10 x 2.625 = 26.25 against max(23.3, 18), met. 1280 by
1024 (ui_scale 2.0), Standard: 20 against max(22.8, 18), not met; Large: 30,
met, so the default there is Large.

Boundaries worked: while the screen's share governs, Standard meets the floor
exactly when the screen is at least 640 / 450 = 1.42 times as wide as it is
tall, and Large when it is at least 0.95 times as wide, which is every screen
wider than it is tall. The floor in screen pixels governs only below 810 lines.
At 1280 by 720, Standard is 20 against max(16, 18), met. On a display smaller
than rule 5's minimum: at 1024 by 600 (ui_scale 1.6) Standard is 16, not met,
and Large is 24, met; at 640 by 360 (ui_scale 1.0) only Largest, 20, is met.
The hand face (body 17) meets the floor on every supported screen that is
wider than it is tall.

Why a second floor: the art bible's floor is a share of the screen, so it lets
lettering shrink without limit as the display shrinks. `body_px_min` is the
authoring agent's addition and a *starting figure*.

### 6. How long a message shows

The message_time formula is defined as:

`message_time = clamp(message_base + chars * message_per_char, message_min, message_max)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| chars | int | 1–120 | calculated | The number of characters in the message as shown, in the player's language. |
| message_base | float | 1.0–3.0 s | data file | Time to notice the line at all. Starting value 1.5 s. |
| message_per_char | float | 0.03–0.10 s | data file | Reading time for each character. Starting value 0.06 s. |
| message_min | float | 1.0–4.0 s | data file | The shortest any message shows. Starting value 2.0 s. |
| message_max | float | 4.0–15.0 s | data file | The longest. Starting value 8.0 s. |

**Output Range:** message_min to message_max, 2.0 to 8.0 s with the starting
values.
**Example:** "The door is barred from the other side." is 39 characters: 1.5 +
39 x 0.06 = 3.84 s. A message of 5 characters: 1.8, raised to 2.0 s. One of 120
characters: 8.7, cut to 8.0 s.

Why these values: 0.06 s a character is about 17 characters a second, near 170
words a minute. Most adults read faster, but this reader is also watching the
world.

### 7. Keeping the row with focus in view

The first_row formula is defined as:

`lead = min(scroll_lead, floor((visible - 1) / 2))`

`first_row = clamp(first_before, focus - visible + 1 + lead, focus - lead)`

`first_row = clamp(first_row, 0, max(0, rows - visible))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| rows | int | 0–9999 | calculated | Rows in the list. |
| visible | int | 1–32 | calculated | Rows the list's box can show at once. |
| focus | int | 0 to rows - 1 | calculated | The row with focus, counting from 0. |
| first_before | int | 0 and up | calculated | The first row shown before focus moved. |
| scroll_lead | int | 0–3 | data file | Rows kept in view beyond the row with focus. Starting value 1. |

**Output Range:** 0 to max(0, rows - visible): the first row to show.
**Example:** 30 rows, 10 visible, lead 1, first_before 0. Focus moves to row 9:
the first clamp is clamp(0, 1, 8) = 1, so rows 1 to 10 show and one row is in
view below the focus. Focus jumps to row 29: clamp(1, 21, 28) = 21, then the
second clamp cuts it to 20, so rows 20 to 29 show and the focus is on the last.

Boundaries worked: with focus 0 the first clamp gives -1 and the second raises
it to 0. With one visible row, lead is 0. With fewer rows than the box holds,
first_row is 0. The lower bound never passes the upper one, because lead is at
most half of (visible - 1).

### 8. Characters to a line

The line_chars formula is defined as:

`line_chars = floor(block_w / avg_advance)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| block_w | int | 190–288 | each screen's layout | The width of a text block (`block_w_min` to `block_w_max`). |
| avg_advance | float | 3.85, 5.78 or 7.71 for the reading face at Standard, Large and Largest | measured on the mock-up's stand-in reading face | The average width a character takes, space included. *Starting figures*: the game's own face is not chosen. |

**Output Range:** 24 to 74 characters.
**Example:** a block 210 units wide, the width of the journal's right page on
the mock-up, holds 54 characters to a line at Standard, 36 at Large and 27 at
Largest. A block 288 wide holds 74 at Standard.

Boundaries worked: the narrowest block at Largest holds 190 / 7.71 = 24.6,
which is 24. The widest at Standard holds 288 / 3.85 = 74.8, which is 74, just
inside the art bible's 45 to 75. When the game's own face is chosen,
`block_w_min` and `block_w_max` are set again from this formula.

### 9. A screen's arrival

The settle formula is defined as:

`settle = settle_dist * (1 - min(1, t / arrive_time))^2`

If `arrive_time` is 0, or the interface motion option is off, settle is 0 from
the first frame.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t | float | 0 s and up | calculated | Time since the screen's mode came into effect. |
| settle_dist | float | 0–12 units | data file | How far above its place the screen is first drawn. Starting value 6. |
| arrive_time | float | 0–0.15 s | data file | How long the arrival lasts. Starting value 0.12 s. |

**Output Range:** 0 to settle_dist units: how far above its place the screen is
drawn at time t. The whole screen is drawn at every t.
**Example:** with the starting values, at t = 0 the screen is 6.0 units above
its place; at 0.04 s, 6 x (2/3)^2 = 2.67; at 0.08 s, 6 x (1/3)^2 = 0.67; at
0.12 s and after, 0.

Boundaries worked: at t = 0 the screen is whole, so there is something to act
on from the first frame. The figure depends only on the time, so a long frame
shows the screen further along and nothing is played late: at 10 frames a
second the screen is drawn at 6.0 and then at 6 x (1/6)^2 = 0.17. The screen
moves fastest at first and comes to rest without passing its place, so it
never overshoots. The art bible's limit is 0.15 s, the top of the range.

## Edge Cases

**The canvas**

- **If the screen is not 16:9** (1680 by 1050, for example): the unit is set by
  the tighter direction (2.625 screen pixels), the canvas is larger than the
  sheet frame in the other (640 by 400), a sheet's ground runs to the canvas
  edges, and HUD pieces sit at the edges of the edge frame. Nothing is
  stretched and there are no bars.
- **If the window is resized or moved to another display while a screen is
  open**: the unit and the canvas are worked out again on that frame. Focus,
  the page and the scroll position by row are kept. No arrival is replayed.
- **If the resize changes whether Standard text meets the floor**: the
  player's chosen text size does not change. Only a size the player has never
  set follows the new default.
- **If the screen is very wide** (3440 by 1440): the canvas is 860 by 360 and
  the edge frame is the middle 640 units, so the HUD stays in the middle
  sixteen ninths. The world picture still fills the whole screen.
- **If the screen is taller than 4:3 or wider than 32:9** (2048 by 2048, or
  7680 by 1080): the game runs. The world picture fills the screen with no
  bars, the canvas is taller than 480 or wider than 1280 units by formula 2,
  the sheet frame is centred and every piece keeps its anchor on the edge
  frame by formula 3. Nothing more is promised, and nothing is tested there
  (rule 5; ruling R88).
- **If the display is smaller than 1280 by 720**: the unit is less than 2
  screen pixels, the default text size is the smallest that meets the floor
  (formula 5), and the options screen carries a line saying the lettering is
  below a comfortable size.

**Focus**

- **If a screen opens under a resting pointer**: focus goes to the screen's
  first piece, not to the piece under the pointer, until the pointer moves
  `pointer_wake` units.
- **If a list scrolls under a resting pointer**: focus does not change.
- **If `navigate` and pointer movement arrive in the same frame**: `navigate`
  wins. It is the deliberate one.
- **If `confirm` and a click arrive in the same frame**: the one with the
  earlier time acts, `confirm` by its press and the click by its release, and
  the other is dropped silently, with no cue and no outcome (rule 16; ruling
  R62).
- **If `navigate` is pressed toward an edge with nothing beyond**: focus stays
  and no cue plays. In a list or grid a fire with `repeat` false wraps, when
  neither a named neighbour nor formula 4 gives a piece beyond; one with
  `repeat` true never wraps (rule 12; ruling R63).
- **If `navigate` is pressed down on a list's last row with a button below the
  list**: focus goes to the button, by a named neighbour or by formula 4, and
  the list does not wrap (rule 12; ruling R63).
- **If the piece with focus is removed** (an item is sold): focus moves to the
  row after it, or else the row before, or else the screen's first piece
  (rule 15).
- **If a list becomes empty**: it shows one Unavailable row with its "nothing
  here" words, and that row takes focus.
- **If the piece with focus becomes unavailable while the player is on it**: it
  changes to Unavailable with focus at once and the reason line says why.
- **If a screen names a first piece that is hidden or missing**: focus goes to
  the first piece that takes focus in reading order, and the fault is written
  to the developers' log.
- **If a screen has no piece that takes focus at all**: it is refused when it
  is defined, at start-up, and reported. It is never opened. A status line
  takes focus (rule 6), so a screen whose only such piece is a status line,
  as the Loading sheet's is, satisfies this and is not refused (2026-12-14,
  story 044's art-director review).
- **If two pieces score the same for a direction**: the tie rules of formula 4
  decide, so the answer is the same every time.

**Screens and notices**

- **If Game flow refuses a screen**: nothing is drawn, no cue plays, and the
  owner is told the reason Game flow gave. A screen whose yes is displaced
  in the same frame by a higher request (Game flow, rule 8) is treated the
  same way: nothing is drawn, no cue plays, and the owner is told
  "displaced".
- **If a screen is asked for while it is already open or arriving**: the
  request is refused by Game flow's rule that no mode is on the stack twice.
- **If a screen is closed from outside while arriving**: it is removed on that
  frame.
- **If a press arrives during the arrival**: it acts. Input is live from the
  first frame.
- **If the active controller is lost while exploring**: Game flow enters
  Pause with the reason "controller lost" and asks for an any-input notice
  over the pause screen as soon as Pause has taken effect (Game flow, rule 17;
  ruling R42). The first input from any device answers it, and the pause
  screen stays.
- **If a notice is asked for while exploring, in answer to a press the player
  just made**: it is shown and the world stops, because Notice is a Stopped
  mode.
- **If a notice is asked for while exploring with no such press**: it is
  refused, nothing is drawn and the asker is told. The asker uses the message
  line instead (rule 24).
- **If a notice is asked for while Game flow's stack is full**: Game flow
  refuses the mode, the notice is Dropped and its owner is told. A notice that
  must never be lost (a failed load) is raised by Game flow itself from a base
  mode, where the stack has room.
- **If more than `notice_queue_max` notices wait**: the next one asked for is
  refused and its asker told. None already waiting is lost.
- **If the active controller is lost while a notice is showing**: the notice
  stays. "Controller lost" joins the queue as an any-input notice.
- **If the window loses focus while a screen is open**: Input and bindings
  cancels held inputs and lets the pointer go. The screen stays as it is, and
  the click that brings the window back acts on nothing.
- **If a swap is refused**: the old screen stays open and its owner is told.
- **If a sheet opens while messages are showing**: they are hidden with the
  HUD and their time goes on. A message still waiting is shown after the
  sheet closes.

**Prompts and pictures**

- **If the active device changes while a screen is open**: every picture
  changes within `device_swap_time`, and no piece moves, because each prompt
  keeps its widest width (rule 29).
- **If the controller's make cannot be told**: the family by position is
  shown.
- **If a family has no picture for an input** (an unusual key): the keyboard
  family draws the key's name as words on a key cap; a controller family
  missing any picture is not used at all (rule 27).
- **If an action has two slots bound**: the first slot's picture is shown. If
  the first is empty, the second.
- **If an action in running text has no binding**: the "not bound" mark is
  placed in the text where the picture would be.
- **If a key cap's words are too long for its box** (a long key name): the cap
  widens. It is never cut off.

**Text**

- **If a key has no words in the player's language**: the English words show.
  If none exist there either, the key shows in square brackets, and the fault
  is logged once (rule 34).
- **If the words name a value that was not supplied**: the name of the value
  shows in braces as written, and the fault is logged. Nothing else in the
  line is lost.
- **If translated words outrun a one-line piece even with its growth room**:
  they end in an ellipsis mark and the reason line shows them in full
  (rule 37).
- **If a word is longer than a text block is wide**: it is broken at the edge
  of the block. This is the only case in which a word is broken.
- **If the text size changes while a screen is open**: the words are set again
  on that frame. A text block keeps the line that was at its top in view.
- **If plain lettering is on and the text size is Largest**: labels use the
  reading face at Large, as rule 35 says, and text blocks use Largest. The two
  options do not act on each other.
- **If the player's language is changed while a screen is open**: every word on
  the display changes on that frame, and no screen has to be reopened.

**Typing**

- **If the player types a character the faces cannot draw**: it is refused
  with the refusal cue and the draft is unchanged.
- **If the draft is at its longest length**: further characters are refused
  the same way.
- **If a field that may not be empty holds an empty draft at `confirm`**: the
  draft is not kept, the refusal cue plays, and the reason line says a name is
  needed.
- **If text is pasted in**: it is treated as typed, one character at a time,
  under the same rules.
- **If the device changes during typing**: the draft passes unchanged between
  the keyboard and the letter board (rule 40).
- **If a letter board opens over a field in a conversation**: the live context
  is Menu while the board is open, so `secondary` erases and the tab actions
  turn the page; when the board closes, the context is Conversation again
  (rule 40).
- **If the screen is closed from outside during typing**: Text entry ends, the
  board closes and the draft is dropped (rule 39).

**Time and motion**

- **If the world is stopped or slowed**: nothing in the interface changes
  speed (rule 43).
- **If a frame is very long**: an arriving screen is drawn as far along as the
  time says (formula 9), a message's time still runs out when it should, and
  at most one step of focus happens in the frame (Input and bindings, formula
  8).
- **If interface motion is off**: screens arrive in place, the brass hand does
  not move when a piece is pressed (the stroke under the words still
  thickens), and nothing shakes. Cues still play.

## Dependencies

"Hard" means the system cannot work without the other. "Soft" means it works
without, but is better with.

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 1 Input and bindings | Each depends on the other | This depends on it, hard: reads the Menu, Conversation and Text entry actions, the active device, each action's bound inputs and the pointer's state. It depends on this, soft: this system's requests start and end Text entry and Capture, and say when a letter board opens and closes (`design/gdd/input-and-bindings.md`, Dependencies). The index lists both halves (rows 1 and 29). |
| 6 Game flow | Each depends on the other | This depends on it, hard: hears every announcement; uses the interface clock; asks for the modes of screens; asks for its own notices in Game flow's Notice mode. It depends on this, soft: the notices of its rules 17 and 18 and the combat room's bare screens (the bare pause screen with its draught rows, and the stand-in Defeat's screen, its rules 11 and 11b) are drawn with this kit (rule 10); without it Game flow still works, but they have no look (`design/gdd/game-flow.md`, Dependencies). Decided 2026-12-12 after the second cross-document run (ruling R76); the index's rows 6 and 29 name both halves under that ruling. |
| 19 Party creation | It depends on this | Hard. A screen, with text fields for names. |
| 30 HUD | It depends on this | Hard. Built from the kit on the over-world layer and the edge frame. |
| 31 Combat presentation and feedback | It depends on this | Hard for its two interface pieces, the edge mark and the chip for a figure, and for `flash_max`, which it keeps for bright effects in the world as well (its rule 49). Found by its document on 2026-12-12. The index lists it (row 31). |
| 32 Hero menus | It depends on this | Hard. Sheets, lists, grids, tabs. |
| 33 Map | It depends on this | Hard. A corner piece and a sheet. |
| 34 Conversation and service screens | It depends on this | Hard. Panels and sheets. |
| 35 Title and system menus | It depends on this | Hard. Sheets, notices, the options and bindings screens. |
| 40 Journal | It depends on this | Hard. A book sheet; its words come from keys. |
| 42 Accessibility options | It depends on this | Hard for anything that changes the interface: it builds on text size, plain lettering and interface motion. |
| 43 Localisation readiness | It depends on this | Hard. Delivers other languages into the keyed table this document defines. |
| 44 Store platform integration | It depends on this | Soft. May supply the store's button pictures and on-screen keyboard. |

These thirteen match the systems index. More relations came out of this
design and of the documents written since. The index lists those with 36
(row 29), 7, 8 and 10 (rows 7, 8 and 10). Those with 28 and 5, not yet
written, are not in it, and 4 and 13 are shared rules, not dependencies:

| System | Direction | Nature of Dependency |
|--------|-----------|---------------------|
| 36 Sound playback and mix | This depends on it | Soft. The kit's cues are Interface sounds. The kit works in silence without it. `design/gdd/sound-playback-and-mix.md` names this system in return. |
| 28 Settings | It depends on this | Hard for three options (text size, plain lettering, interface motion), which it stores. This system works on its defaults without Settings. |
| 5 Interaction | It would depend on this | Hard. Its prompt and its messages are kit pieces. |
| 4 Period rendering | Neither depends on the other | A shared rule: the interface is a separate layer over the finished world picture (rule 1). |
| 7 Heroes and party | It depends on this | Soft. Owns the `hero.` and `stat.` key groups (rule 32). `design/gdd/heroes-and-party.md` names this system in return. |
| 8 Hero actions | It depends on this | Soft. Owns the `act.` key group; its refusals use the Unavailable look, the barred mark and the reason line (rules 7, 8 and 32). `design/gdd/hero-actions.md` names this system in return. |
| 10 Conditions | It depends on this | Soft. Owns the `cond.` key group; its marks are kit pieces and it writes to the message line (rules 6, 25 and 32). `design/gdd/conditions.md` names this system in return. |
| 13 Creature roster and threat reading | Neither depends on the other | A shared rule: every word comes from the keyed table, and the `creature.` group is its own (rule 32). `design/gdd/creature-roster-and-threat-reading.md` names this system in return. |

Every system that shows words follows the text rule (rule 31). That is a rule
on each document, not a dependency in the index.

Input and bindings, Game flow, Sound playback and mix, the HUD, Combat
presentation and feedback, Hero actions, Conditions, Creature roster and
Heroes and party each name this document in return. The documents of
the other systems are not yet written; each must name this one when it is
written.

## Tuning Knobs

All of these live in data, not in code. "Player" means the value is also an
option the player can change; "Design" means only the team changes it.

| Parameter | Current Value | Safe Range | Effect of Increase | Effect of Decrease |
|-----------|--------------|------------|-------------------|-------------------|
| Text size (Player) | Standard, or the default of formula 5 | Standard, Large, Largest | Reading text is larger; a text block holds fewer lines and scrolls sooner. | Not a range below Standard. |
| Plain lettering (Player) | Off | Off or on | Not a range. On replaces the hand face with the reading face. | Not a range. |
| Interface motion (Player) | On | Off or on | Not a range. Off makes screens arrive in place and pieces not move. | Not a range. |
| `min_window` (Design) | 1280 by 720 screen pixels | 1280 by 720 to 1920 by 1080 | Small displays are shut out. | Below 1280 by 720 the unit falls under 2 screen pixels and Standard lettering falls toward `body_px_min`. |
| `edge_margin` (Design) | 8 | 4–16 | HUD pieces sit further in from the edges and cover more of the view. | Pieces crowd the edge of the screen. |
| `min_target` (Design) | 16 | 16–24 | Easier to hit with the pointer; fewer rows to a sheet. | Not possible below 16: the lower bound is the art bible's floor of 48 screen pixels at 1080 lines (rule 9). |
| `nav_side_weight` (Design) | 2.0 | 1.0–4.0 | Focus holds harder to its row or column and may refuse a near diagonal. | Focus jumps diagonally to a nearer piece. |
| `pointer_wake` (Design) | 2 | 1–8 | A nudge of the mouse no longer steals focus; the pointer feels slow to take hold. | A knock on the desk moves focus. |
| `scroll_lead` (Design) | 1 row | 0–3 | More of the list shows beyond the focus; the list starts scrolling sooner. | At 0 the focus sits on the last visible row and what follows cannot be seen. |
| `wheel_rows` (Design) | 3 rows a notch | 1–5 | Long lists are crossed faster; easier to overshoot. | Slower. |
| `scroll_rate` (Design) | 12 rows a second at a full push | 6–24 | The stick scrolls faster. | Slower. |
| `settle_dist` (Design) | 6 | 0–12 | A screen comes further into place; above 12 it reads as a slide. | At 0 a screen is in place at once. |
| `arrive_time` (Design) | 0.12 s | 0–0.15 s | The settling is easier to see; 0.15 s is the art bible's limit. | At 0 there is no arrival. |
| `press_time` (Design) | 0.06 s | 0.03–0.12 s | A press is easier to see; fast repeated presses blur. | Below one frame at 30 frames a second the Pressed look may not be seen. |
| `held_world_dim` (Design) | 0 | 0–0.5 | The held world behind a panel is darkened by this share, in one frame, never a fade. | At 0 it is shown as it was. |
| `notice_queue_max` (Design) | 4 | 2–8 | More notices can wait; a fault that raises many is noticed later. | A real run of notices loses one. |
| `message_lines_max` (Design) | 3 | 1–5 | More of the view is covered by messages. | Messages wait longer for their turn. |
| `message_base` (Design) | 1.5 s | 1.0–3.0 s | Every message stays longer. | Short messages are missed. |
| `message_per_char` (Design) | 0.06 s | 0.03–0.10 s | Long messages stay longer. | Long messages go before they are read. |
| `message_min` (Design) | 2.0 s | 1.0–4.0 s | As `message_base`, for the shortest. | A one-word message flickers past. |
| `message_max` (Design) | 8.0 s | 4.0–15.0 s | A long message can hold a line for longer. | A long message is cut short. |
| `focus_cue_gap` (Design) | 0.05 s | 0.03–0.15 s | Fewer ticks when focus moves fast. Above `nav_repeat_interval` it has no further effect on a held direction: the gap in force is the smaller of the two (rule 41). | Sweeping the pointer down a list rattles. |
| `device_swap_time` (Design) | 0.10 s | 0.05–0.25 s | Pictures change later after the player changes device. | Not a cost; it is a limit, shared with Input and bindings. |
| `flash_max` (Design) | 3 a second | 1–3 | Not allowed above 3. | Blinking marks are calmer. |
| `text_growth` (Design) | 0.40 | 0.30–0.60 | One-line pieces are wider; fewer fit side by side. | Longer languages are cut to an ellipsis more often. |
| `block_w_min`, `block_w_max` (Design) | 190, 288 | Set from formula 8 | Wider blocks hold more characters to a line; above 75 a line is hard to follow. | Narrower blocks hold too few at Largest. |
| `body_floor_div` (Design) | 45 | 30–60 | A weaker floor: smaller text passes. | A stronger floor: Large becomes the default on more screens. |
| `body_px_min` (Design) | 18 screen pixels | 14–24 | Small displays default to a larger size sooner. | Small displays show Standard lettering too small to read with ease. |
| `small_caps_min` (Design) | 6 | 5–8 | Names and key words are larger; plates and key tiles grow with them. | Below 6 their capitals are under 12 screen pixels at 720 lines. |
| `pointer_size` (Design) | 12 | 8–16 | A pointer that is easier to find and covers more. | Harder to find on a busy view. |
| `drag_start` (Design) | 3 | 2–8 | A shaky hand does not start a drag by accident; drags feel slow to start. | A click with a small slip becomes a drag. |
| `picture_sizes` (Design) | Heights of 16, 24, 32, 48, 64, 96 | A fixed list | Not a range. | Not a range. |
| `working_step` (Design) | 0.125 s | 0.08–0.25 s | The working mark turns more slowly. | Faster; below 0.08 s it nears the flash limit. |

Also data, though not single numbers: the lettering pairs allowed (rule 7),
which voice each piece speaks in (rule 35), the groups of keys and their
owners (rule 32), and every screen's definition (rule 19).

Not knobs: the sheet frame's 640 by 360 and the body heights of the three
faces. They are the design, and every screen is drawn against them.

Knobs that act on each other:

- `settle_dist` and `arrive_time`: together they set how fast a screen moves as
  it lands. With the starting values it comes 6 units in 0.12 s, seven frames
  at 60 frames a second.
- `focus_cue_gap` and Input and bindings' `nav_repeat_interval` (0.10 s): the
  gap in force is the smaller of the two (rule 41), so a held direction ticks
  at each step, whatever either is set to inside its range. A step that falls
  one frame early may lose its tick to that frame's jitter (rule 41).
- `block_w_min`, `block_w_max` and the reading face: all three are set together
  by formula 8.
- `body_floor_div` and `body_px_min`: the larger of the two floors governs
  (formula 5). With the starting values the one in screen pixels governs only
  below 810 lines.
- `body_floor_div` and the default text size: a stronger floor moves more
  screens to Large by default (formula 5).
- `message_lines_max` and the four message times: together they set how long a
  message can wait behind others. At the starting values the worst wait for
  the fourth message is 8 s.
- `min_target` and the hand face's 20 units between lines (17 of body): a
  list row of one hand line is `hand_line_pitch`, 20 units, high and clears
  the target; if `min_target` were raised above 20, every list row would
  grow.

## Visual/Audio Requirements

The look of every piece is the art bible's (Section 7, under its amendment of
2026-12-12). The sound of
every cue is the audio director's, and is played by Sound playback and mix in
its Interface group. This table fixes only which event gets which kind of
feedback, so that every screen gives the same.

| Event | Visual Feedback | Audio Feedback | Priority |
|-------|----------------|---------------|----------|
| Focus moves | The brass hand and the Focused look on the new piece, at once; a status line keeps its Rest look (rule 7) | A tick | High |
| An act is confirmed | The piece shows its Pressed look for `press_time` | A confirming cue | High |
| `back` | The innermost open thing is gone in one frame | A closing cue | High |
| A refusal | The reason line says why; the piece shows no Pressed look | A refusal cue, which no screen may remove | High |
| A page changes | The chosen mark moves to the new tab and the page is replaced at once | A page cue | Medium |
| A value steps | The stepper or slider shows the new value | A step cue. On a volume slider, the sample sound that Sound playback and mix asks for takes its place | Medium |
| A character is typed | It appears in the draft | A key cue | Low |
| A screen arrives | It is drawn whole and settles into place over `arrive_time` | An arrival cue, unless a press on a screen opened it (rule 41) | Medium |
| A notice is raised | The notice appears whole in one frame, with focus on its safe choice | A notice cue, unless a press on a screen raised it (rule 41) | High |
| A message shows | The line appears in one frame on its plate | A soft cue | Medium |
| The active device changes | Every button picture changes | None | High |
| An action on a prompt has no binding | The "not bound" mark | None | Medium |
| The game is busy | The working mark turns one tick every `working_step` | None | High |
| The active controller is lost while a screen is open | An any-input notice | The cue that is heard even when the game is paused (Input and bindings) | High |
| A key has no words | The key in square brackets | None | Low. A fault for developers, never meant to ship. |

Nothing in this table is told by colour alone or by sound alone.

**What must be drawn or made.** Every piece is painted as a made thing under
one light from the upper left, by the art bible's rules. Each is painted once
at 12 screen pixels to a unit, the size for 4320 lines and the largest
`ui_scale` of formula 1, and scaled down smoothly for smaller screens, so it
is never scaled up (rule 1) (*starting figure*). This is more art than the
first design's flat plates needed: every piece, and every state of it, is a
small painting.

| Asset | Count | Notes |
|---|---|---|
| Faces | 3 | Hand; title; reading, with its italic and its small capitals. Outline faces, drawn smooth at any size. Each covers the Latin letters with western and central European accents, numerals, punctuation and the ellipsis mark. Drawn for this game or licensed for shipping in it. Chosen for the character of a pen hand and a book face; no glyph traced and no font file from any game (art bible, Section 9). The mock-up's five families are stand-ins. |
| Grounds | 4 materials | Vellum (a loose sheet, a bound page, a tag, a ribbon); an oak board; brass, both old and kept bright for lettering; leather. Each must be made to fit any size a screen needs without its edge or its grain being stretched. |
| Trim | 4 kinds | A cut moulding, a metal corner, a row of studs, a stitched edge (art bible, Section 7). |
| The brass hand | 2 | Pointing right, for a line of words; pointing down, for a tile, a cell or a picture. |
| Marks | About 12 | Chosen (the drop of wax), the stroke for unavailable, not bound, more above, more below, the ellipsis, the text bar, and the working mark in 8 positions. |
| Key tile | 3 widths | For the keyboard family; the letter or word is cut in small capitals. |
| Mouse pictures | 6 | Left, right and middle button, wheel up, wheel down, movement. |
| Controller pictures, by position | About 20 | Round studs. Four face buttons, two bumpers, two triggers, two sticks, two stick clicks, four d-pad directions, the whole d-pad, two centre buttons. |
| Settings pieces | 4 | The bolt of a toggle, off and on; the arrow tiles of a stepper; the rod and knob of a slider; the strip of a text field. |
| Pointer | 2 | The quill and the text bar. |
| Interface cues | 10 | Tick, confirm, close, refusal, page, step, key, arrival, notice, message. |

Still the art director's to settle: the three faces, the trim's drawing, the
pointer's drawing, and how each ground is made to fit any size.

📌 **Asset Spec**: Visual/Audio requirements are defined. After the art bible
is approved, run `/asset-spec system:interface-foundation` to produce
per-asset visual descriptions, dimensions and generation prompts from this
section.

## Game Feel

### Feel Reference

No particular game is named. The target is a well-made thing in the hand: a
book whose page is there the moment it is turned, a bolt that goes across with
a click. Every press is answered at once with a tick, and nothing goes on
moving after the hand has stopped. Under it lies a modern floor: no lost
press, a pointer that works everywhere, a prompt that is always right. What it
must not feel like: a web page, where things appear on hover and fade in; or a
list that goes on easing after the thumb has stopped.

### Input Responsiveness

The first two rows are shared with Input and bindings and with Game flow, and
this document confirms their figures. The rest are this system's own.

| Action | Max Input-to-Response Latency (ms) | Frame Budget (at 60fps) | Notes |
|--------|-----------------------------------|------------------------|-------|
| `navigate`: press to the brass hand on the new piece | 50 | 3 frames | Shared with Input and bindings. Confirmed here. |
| An `open_` press to the screen being drawn | 100 | 6 frames | Shared with Game flow. A mode takes effect on the next frame; the screen is drawn whole on that frame (rule 20). |
| `confirm`: press to the Pressed look and its cue | 50 | 3 frames | The act itself happens on the frame the press is read. |
| A click: release to the act | 50 | 3 frames | |
| `back` at a screen's last level: press to the screen gone | 50 | 3 frames | One frame to ask, one for the mode to be left. |
| Device change: input to new button pictures | 100 | 6 frames | Shared with Input and bindings. Confirmed here as `device_swap_time`. |
| The pointer: hand movement to pointer movement | 17 | 1 frame | One frame at the display's rate: the pointer is drawn from the latest sample of the mouse. How is for the architecture decision record. |
| A change of text size or language: to the words set again | 100 | 6 frames | |

These figures do not include the delay of the player's screen or device. The
frame counts are the criterion (AC-68): a count of frames from the frame an input is
read, which holds on any machine. The times in milliseconds are ADVISORY until
the reference machine is named in the Milestone 1 architecture record
(performance budget).

### Animation Feel Targets

The interface has little motion, and all of it is short. "Startup" and
"recovery" do not apply to most rows.

| Animation | Startup Frames | Active Frames | Recovery Frames | Feel Goal | Notes |
|-----------|---------------|--------------|----------------|-----------|-------|
| A screen arriving | 0 | 7 (0.12 s) | 0 | A sheet set down on a table | Whole from the first frame, and input is live from it. |
| A screen leaving | 0 | 1 | 0 | Gone | No leaving motion (rule 21). |
| A pressed piece | 0 | 4 (0.06 s) | 0 | A bolt shot home | The Pressed look, then back. |
| The working mark | 0 | 8 ticks of 0.125 s, turning once a second | 0 | Steady work | Runs on the interface clock, so it turns while the world is stopped. |
| The text bar in a field | 0 | 30 on, 30 off | 0 | Waiting for the hand | One blink a second, under `flash_max`. |
| A message appearing or going | 0 | 1 | 0 | A line set down | One frame each way. |

Frame counts are at 60 frames a second. The times in Tuning Knobs govern; the
frames follow from them.

### Impact Moments

| Impact Type | Duration (ms) | Effect Description | Configurable? |
|-------------|--------------|-------------------|---------------|
| A refusal | 0 | The refusal cue and the reason line. No shake and no flash. | No |
| A notice | 0 | The notice appears whole, with its cue. | No |

The kit has no shake of its own. The shake of a hero plate when that hero is
hit belongs to the HUD and to Combat presentation and feedback, and it
obeys the interface motion option. So does the small punch of 31's edge
mark (its rule 29).

### Weight and Responsiveness Profile

- **Weight**: little. A screen has the weight of a sheet set down; nothing
  else has any.
- **Player control**: complete. No motion ever locks the player out; a screen
  can be acted on while it arrives.
- **Snap quality**: focus, pages and values change at once. Only a screen's
  arrival takes time, and it never passes its place.
- **Acceleration model**: none on focus. Scrolling with a stick is in
  proportion to the push, with no build-up.
- **Failure texture**: a press that cannot act always says why, in the reason
  line, with the refusal cue. The player never has to guess whether the press
  was read.

### Feel Acceptance Criteria

These are questions for a playtest, not automated tests.

- [ ] On the menu proof (one hero's equipment and spell screen), driven by a
      controller alone, no tester loses track of which piece has focus.
- [ ] No tester reports a press on a screen that did nothing without saying
      why.
- [ ] No tester describes the menus as "floaty", "slow" or "laggy".
- [ ] A tester who changes device in the middle of a screen never sees a
      button picture for the device they put down, once their first input on
      the new one has landed.
- [ ] After reading a description of 200 words at Standard, at 1080 lines and
      at desk distance, no tester reports strain or moves closer to the
      screen.
- [ ] The owner, shown the kit sheet, judges that it looks like a thing of the
      game's world and that the lettering is the style asked for.
- [ ] A viewer shown the interface with the world covered does not name the
      reference game (the art bible's test in Section 9).

## UI Requirements

This system has almost no screen of its own. It needs these things shown, on
screens that other systems own.

| Information | Display Location | Update Frequency | Condition |
|-------------|-----------------|-----------------|-----------|
| Text size, plain lettering and interface motion, each applied at once so it can be judged without leaving the screen | Options screen (system 35) | On change | Always |
| A sample text block beside the text size option | Options screen | On change | Always |
| A line saying the lettering is below a comfortable size on this display | Options screen | When the display changes | The display is smaller than `min_window` |
| The reason line: why the piece with focus cannot be used, or its full words if they were shortened | Every screen, in one fixed place | When focus moves | The piece is Unavailable or shortened |
| The prompt row | Every screen, at the foot of the sheet frame or panel | When focus moves, and when the device changes | Always |
| Marks for "more above" and "more below" | Every list, grid and text block that scrolls | When it scrolls | There is more that way |
| The kit sheet: every piece in every state, at each text size, with each picture family | A developers' screen | Not applicable | Development builds only. It is where this system's screenshots are taken. |

Rules for every screen built from the kit:

- Every step works on a controller alone, and on keyboard and mouse alone.
- Nothing depends on hovering or on dragging.
- Nothing is told by colour alone or by sound alone.
- Sizes, type and contrast follow the art bible, Section 7, as fixed in rules
  7, 9, 35 and 36.

> **📌 UX Flag — Interface Foundation**: This system has UI requirements. In
> Pre-Production, run `/ux-design` to create the interaction pattern library
> (`design/ux/interaction-patterns.md`) from this document, and the project's
> accessibility requirements (`design/accessibility-requirements.md`), which
> confirm or change the floors used here, **before** writing epics. Stories
> that reference UI should cite `design/ux/[screen].md`, not this document
> directly.

## Cross-References

| This Document References | Target GDD | Specific Element Referenced | Nature |
|--------------------------|-----------|----------------------------|--------|
| The Menu, Conversation and Text entry actions, and `navigate`'s repeat | `design/gdd/input-and-bindings.md` | Rule 4 (the actions), rule 12 and formula 8 (repeating navigation) | Data dependency |
| The active device decides which pictures show | `design/gdd/input-and-bindings.md` | Rule 9; States and Transitions, table 4 | State trigger |
| The pointer is free, looking, hidden or let go | `design/gdd/input-and-bindings.md` | Rule 10; States and Transitions, table 3 | State trigger |
| Text entry starts from a field; Capture starts from the bindings screen | `design/gdd/input-and-bindings.md` | Rule 8; States and Transitions, table 1 | State trigger |
| A button held while a screen opens or closes does not fire | `design/gdd/input-and-bindings.md` | Rule 17 | Rule dependency |
| The name of an action is a text key in the `action.` group | `design/gdd/input-and-bindings.md` | Rule 19, which asks for "the key of its player-facing name" | Ownership handoff |
| One open screen is one mode; a yes takes effect on the next frame | `design/gdd/game-flow.md` | Rules 3 and 8 | Rule dependency |
| Swapping the mode on top | `design/gdd/game-flow.md` | Rule 8, the swap added on 2026-12-12 | Rule dependency |
| The Notice mode | `design/gdd/game-flow.md` | Rule 11's table and rule 12 | Ownership handoff |
| "Controller lost" and a stalled or failed load are shown as notices | `design/gdd/game-flow.md` | Rules 17 and 18 | State trigger |
| Every time here is on the interface clock | `design/gdd/game-flow.md` | Rule 5 | Rule dependency |
| A screen closed from outside | `design/gdd/game-flow.md` | Rule 10 | State trigger |
| The kit's cues are Interface sounds | `design/gdd/sound-playback-and-mix.md` | Its Interface group and `interface_voices` | Data dependency |
| A volume slider plays a sample sound in place of the step cue | `design/gdd/sound-playback-and-mix.md` | UI Requirements | Rule dependency |
| A caption key is a text key in the `sound.` group | `design/gdd/sound-playback-and-mix.md` | The caption key of a sound's definition | Ownership handoff |
| The names of callings and stats are text keys in the `hero.` and `stat.` groups | `design/gdd/heroes-and-party.md` | Its hero and stat definitions | Ownership handoff |
| The looks of pieces, the palette and the measured pairs | `design/art/art-bible.md` | Section 3 (Interface shape grammar), Section 4 (Interface palette; Measured), Section 7 | Rule dependency |
| The open point on the lettering grid, settled by rule 1 | `design/art/art-bible.md` | The amendment of 2026-12-10, "Open" | Rule dependency |
| The text floors | `design/art/art-bible.md` | Section 7, UX view, Accessibility floor | Rule dependency |
| Controller and mouse and keyboard are equals | `design/gdd/game-concept.md` | The go/no-go line "the controller scores about as well as mouse and keyboard" | Rule dependency |
| The menu proof | `design/gdd/game-concept.md` | MVP step 5 | Rule dependency |
| The HUD's layout, the message line's place, the plates | `design/gdd/hud.md` | Rules 5, 28, 29 and 31; formula 8 (the message stack's height) | Ownership handoff |
| `navigate`'s four directions and `repeat` flag; `delete`'s defaults, on keys only | `design/gdd/input-and-bindings.md` | Rule 12; the Text entry context | Data dependency |
| While a letter board is open the live context is Menu, whatever mode opened it | `design/gdd/input-and-bindings.md` | States and Transitions 1 | State trigger |
| Each screen's definition | 19, 32, 33, 34, 35, 40 (not yet written) | Their screens | Ownership handoff |
| Three options are stored | 28 Settings (not yet written) | The registry that systems join | Ownership handoff |
| Other languages are delivered into the keyed table | 43 Localisation readiness (not yet written) | Its delivery rules | Ownership handoff |

## Acceptance Criteria

Each criterion names its rule or formula and the kind of story that proves it.
Logic criteria are automated unit tests. Integration criteria are automated
tests across systems, or a documented run. UI and Visual criteria are retained
screenshots in `production/qa/evidence/`, taken from the kit sheet unless the
criterion names another screen. Times are on the interface clock and are
checked to within one frame.

**The canvas**

- [ ] **AC-01** (formula 1, Logic) **GIVEN** screens of 1280 by 720, 1920 by
  1080, 2560 by 1440 and 3840 by 2160, **THEN** ui_scale is 2.0, 3.0, 4.0 and
  6.0. **GIVEN** 1680 by 1050, 1366 by 768, 3440 by 1440 and 2560 by 1080,
  **THEN** it is 2.625, 2.133, 4.0 and 3.0. **GIVEN** 1279 by 719, **THEN** it
  is 1.997. Figures are checked to three decimal places.
- [ ] **AC-02** (formula 2, Logic) **GIVEN** 2560 by 1080, **THEN** the canvas is
  853.3 by 360. **GIVEN** 1366 by 768, **THEN** 640.3 by 360. **GIVEN** 1680 by
  1050, **THEN** 640 by 400.
- [ ] **AC-03** (formula 3, Logic) **GIVEN** 3440 by 1440, **THEN** edge_w is 640,
  edge_x 110, sheet_x 110 and sheet_y 0. **GIVEN** 1280 by 800, **THEN** edge_w
  640, edge_x 0, sheet_x 0 and sheet_y 20. **GIVEN** 1680 by 1050, **THEN** the
  same four figures.
- [ ] **AC-04** (rules 1 to 3, UI) **GIVEN** the kit sheet over a world view at
  1920 by 1080 and at 1680 by 1050, **WHEN** a screenshot is taken, **THEN**
  the sheet frame is 1920 and 1680 screen pixels wide; at 1680 by 1050 it is
  945 high with 52.5 above and below it; magnified four times, no letter shows
  a square step larger than one screen pixel; the straight edge of a plate is
  sharp to within one screen pixel; the world picture reaches all four edges
  of the screen; and there are no bars.
- [ ] **AC-05** (rule 4, Logic) **GIVEN** 3440 by 1440 and a test piece 100 units
  wide anchored to the edge frame's top right corner, **THEN** its right edge
  is at 742 units (110 + 640 - 8) and its top at 8. **GIVEN** the same piece
  anchored bottom centre, **THEN** its centre is at 430 units across.
- [ ] **AC-06** (rule 5, Integration) **GIVEN** the game window, **WHEN** it is
  dragged smaller than 1280 by 720, **THEN** it stays at 1280 by 720.
- [ ] **AC-07** (Edge Cases, Integration) **GIVEN** a sheet open at 1920 by 1080
  with focus on row 12 of a list, **WHEN** the window becomes 1600 by 900,
  **THEN** on that frame ui_scale is 2.5, focus is still on row 12, row 12 is
  in view, and no arrival plays.

**Pieces**

- [ ] **AC-08** (rule 7, UI) **GIVEN** the kit sheet, **THEN** every piece that
  takes focus, except a status line (AC-71), is shown in each of the five states, and in a greyscale copy of
  the screenshot each state shows its shape signs and no other's: Rest, no
  brass hand and no stroke; Focused, the brass hand and (for words) the stroke
  under them; Pressed, the hand driven against the words and a heavy stroke,
  or the piece set down in its seat; Unavailable, the stroke through or
  across with no hand; Unavailable with focus, that stroke and the hand.
- [ ] **AC-09** (rule 7, Logic) **GIVEN** a piece defined with lettering in a
  pair that rule 7's table does not hold (faded ink for a line that can be
  used, or lettering cut in old brass), **WHEN** definitions are checked at
  start-up, **THEN** it is refused and reported.
- [ ] **AC-10** (rule 8, Integration) **GIVEN** a list of three rows whose second
  row is Unavailable, with focus on the first, **WHEN** `navigate` down fires
  twice, **THEN** focus rests on the second row and then on the third.
  **WHEN** focus is on the second row, **THEN** the reason line shows that
  row's reason, and `confirm` asks for the refusal cue once and nothing else
  happens.
- [ ] **AC-11** (rules 9 and 19, Logic) **GIVEN** a screen definition with a key
  15 units wide, or with no piece that takes focus, or naming a mode Game flow
  does not know, **WHEN** definitions are checked at start-up, **THEN** each is
  refused and reported, and the screen cannot be opened. **GIVEN** a screen
  definition whose only piece that takes focus is a status line, **THEN** it
  is not refused (AC-72).
- [ ] **AC-12** (rule 10, Logic) **GIVEN** a 16:9 canvas and `edge_margin` 8,
  **WHEN** over-world pieces 624 and 640 units wide, and one 344 units high,
  are checked, **THEN** each is reported; one 623 units wide is not.
- [ ] **AC-13** (rule 10, Visual) **GIVEN** a held world and `held_world_dim` 0,
  **WHEN** a panel opens, **THEN** every screen pixel outside the panel is the
  same as on the frame before. **GIVEN** `held_world_dim` 0.25, **THEN** those
  pixels are darker on the panel's first frame and unchanged one second later.

**Focus**

- [ ] **AC-14** (formula 4, Logic) **GIVEN** the example of formula 4, **THEN**
  candidate A scores 20, candidate B scores 28, and "right" moves focus to A.
  **GIVEN** `nav_side_weight` 1.0, **THEN** B scores 15 and takes focus.
- [ ] **AC-15** (formula 4, Logic) **GIVEN** two candidates with the same score
  and the same `side`, one above the other, **THEN** the upper takes focus.
  **GIVEN** two such candidates side by side, **THEN** the left one does.
- [ ] **AC-16** (rule 12, Logic) **GIVEN** a list of five rows with focus on the
  last, **WHEN** `navigate` down fires with `repeat` true, **THEN** focus stays
  on the last row. **WHEN** it fires with `repeat` false, **THEN** focus is on
  the first row. **GIVEN** the same list with a button below it and focus on
  the last row, **WHEN** `navigate` down fires with `repeat` false, **THEN**
  focus is on the button; **WHEN** it fires with `repeat` true, **THEN** focus
  is on the button too, since a repeat stops only where nothing lies beyond.
  **GIVEN** a grid of three columns and three rows with nothing around it and
  focus in the bottom cell of the middle column, **WHEN** `navigate` down
  fires with `repeat` false, **THEN** focus is on the top cell of the middle
  column (ruling R63).
- [ ] **AC-17** (rule 12, Logic) **GIVEN** focus on a stepper showing the last of
  three values, **WHEN** `navigate` right fires, **THEN** it shows the first
  value and focus has not moved. **GIVEN** a slider at its highest step,
  **WHEN** `navigate` right fires, **THEN** its value does not change.
- [ ] **AC-18** (rule 13, Integration) **GIVEN** the pointer resting where a
  list's fourth row will be, **WHEN** the screen opens, **THEN** focus is on
  the screen's first piece. **WHEN** the pointer moves 1 unit, **THEN** focus
  has not moved. **WHEN** it has moved 3 units in all and is still over the fourth
  row, **THEN** focus is on the fourth row.
- [ ] **AC-19** (rule 13, Integration) **GIVEN** a resting pointer over a list,
  **WHEN** `navigate` scrolls the list under it, **THEN** focus is where
  `navigate` put it on every frame.
- [ ] **AC-20** (rule 14, Integration) **GIVEN** a screen with focus on its third
  piece, **WHEN** a notice is raised and answered, **THEN** focus is on the
  third piece again. **GIVEN** a screen that asks to be remembered, closed on
  its second page, **WHEN** it is reopened in the same session, **THEN** it
  shows its second page. **WHEN** the game has been restarted, **THEN** it
  shows its first.
- [ ] **AC-21** (rule 15, Logic) **GIVEN** a list of rows a, b and c with focus on
  b, **WHEN** b is removed, **THEN** focus is on c. **WHEN** c is removed,
  **THEN** focus is on a. **WHEN** a is removed, **THEN** one Unavailable row
  with the list's "nothing here" words has focus.
- [ ] **AC-22** (rule 16, Integration) **GIVEN** two keys A and B, **WHEN** the
  mouse button goes down on A and is released on B, **THEN** neither acts.
  **WHEN** it goes down and is released on A, **THEN** A acts once, on the
  release.
- [ ] **AC-23** (rule 16, Logic) **GIVEN** a `confirm` pressed at 10.000 s and a
  click pressed at 9.990 s and released at 10.004 s on another piece, both
  read in one frame, **THEN** only the act of `confirm` happens. **GIVEN** a
  click released at 9.998 s and a `confirm` pressed at 10.000 s, read in one
  frame, **THEN** only the click acts. **GIVEN** both at 10.000 s, **THEN**
  only `confirm` acts. In each case only the press that acts asks for a cue;
  the dropped one asks for none and changes nothing (ruling R62).
- [ ] **AC-24** (formula 7, Logic) **GIVEN** 30 rows, 10 visible, `scroll_lead` 1
  and first row 0, **WHEN** focus moves to row 9, **THEN** the first row shown
  is 1. **WHEN** focus moves to row 29, **THEN** it is 20. **WHEN** focus
  moves to row 0, **THEN** it is 0. **GIVEN** 5 rows and 10 visible, **THEN**
  it is always 0.
- [ ] **AC-25** (rule 17, Integration) **GIVEN** the menu proof screen, **WHEN**
  every act in its definition is carried out by a run that uses controller
  inputs only, and again by a run that uses keys only, **THEN** every act
  completes, and no run moved the pointer.

**Screens, notices and messages**

- [ ] **AC-26** (rules 19 and 20, Integration) **GIVEN** Exploring and a test
  sheet bound to a test mode, **WHEN** its owner asks for it on frame N,
  **THEN** on frame N nothing of it is drawn. On frame N+1 its mode is on top,
  the whole sheet is drawn, focus is on its first piece, and a `confirm`
  pressed on that frame acts.
- [ ] **AC-27** (formula 9, Logic) **GIVEN** `settle_dist` 6 and `arrive_time`
  0.12 s, **THEN** settle is 6.0 at 0 s, 2.67 at 0.04 s, 0.67 at 0.08 s, and 0
  at 0.12 s and at 0.5 s. **GIVEN** frames drawn at 0 and 0.1 s only, **THEN**
  the figures drawn are 6.0 and 0.17. **GIVEN** interface motion off, or
  `arrive_time` 0, **THEN** it is 0 at 0 s.
- [ ] **AC-28** (rule 21, Integration) **GIVEN** a test sheet open over
  Exploring, **WHEN** `back` is pressed at its last level on frame N, **THEN**
  on frame N+1 the sheet is not drawn and the world clock moves.
- [ ] **AC-29** (rule 21, Integration) **GIVEN** a screen with a field that holds
  "Ann" and a draft "Annb", and a notice it raised, **WHEN** the base mode
  changes, **THEN** the screen and the notice are gone on that frame, the
  field's kept words are "Ann", the notice's owner is told it was dropped, and
  no Text entry context is live.
- [ ] **AC-30** (rule 22, Integration) **GIVEN** Exploring with test sheet A on
  top, **WHEN** a swap to test sheet B is asked, **THEN** on the next frame
  the stack is Exploring then B, the level in force was Stopped on every
  frame, and the world clock moved 0 s.
- [ ] **AC-31** (rule 23, UI) **GIVEN** a panel open over another panel, **THEN**
  the screenshot shows one brass hand, on the upper panel, and the lower
  panel's remembered piece is drawn at Rest.
- [ ] **AC-32** (rule 24, Integration) **GIVEN** Loading, whose input context is
  Blocked, **WHEN** a notice is raised with the choices "keep waiting" (safe)
  and "go back", **THEN** focus is on "keep waiting". **WHEN** `back` is
  pressed, **THEN** its owner is told "keep waiting" and the Notice mode is
  left. **WHEN** instead `navigate` and `confirm` choose "go back", **THEN**
  its owner is told "go back".
- [ ] **AC-33** (rule 24, Logic) **GIVEN** a notice built with no safe choice, or
  with four choices, **THEN** it is refused and reported.
- [ ] **AC-34** (rule 24, Logic) **GIVEN** `notice_queue_max` 4, one notice
  showing and four waiting, **WHEN** another is asked for, **THEN** it is
  refused and its asker told, and the five are shown in the order they were
  raised.
- [ ] **AC-35** (rule 24, Integration) **GIVEN** an any-input notice showing over
  a test sheet, **WHEN** the key bound to `navigate` down is pressed, **THEN**
  the notice is answered and focus on the sheet has not moved.
- [ ] **AC-61** (rule 24, Integration) **GIVEN** Exploring and no press read on
  this frame or the last, **WHEN** a system asks for a notice, **THEN** nothing
  is drawn, the world clock goes on and the asker is told it was dropped.
  **GIVEN** the same request naming a `use` press read on this frame, **THEN**
  the notice shows on the next frame and the world clock stops. **GIVEN** the
  same request naming a `use` press read on the frame before, **THEN** the
  same. **GIVEN** a `use` press read two frames before, **THEN** nothing is
  drawn and the asker is told it was dropped.
- [ ] **AC-36** (formula 6, Logic) **GIVEN** the starting values, **THEN** a
  message of 39 characters shows for 3.84 s, one of 5 characters for 2.0 s and
  one of 120 characters for 8.0 s.
- [ ] **AC-37** (rule 25, Logic) **GIVEN** `message_lines_max` 3, **WHEN** four
  different messages are asked for in one frame, **THEN** three show, and the
  fourth shows when the first has gone. **WHEN** a message now showing is
  asked for again, **THEN** one line shows and its time starts again.

**Prompts**

- [ ] **AC-38** (rules 26 and 29, Integration) **GIVEN** a prompt for `use`
  showing the key E with keyboard and mouse active, **WHEN** a controller
  button is pressed, **THEN** within 0.10 s the prompt shows the bottom face
  button of the family by position, the prompt is as wide as before and no
  other piece has moved. **WHEN** `use` is then bound to another button,
  **THEN** the prompt shows that button.
- [ ] **AC-39** (rule 28, UI) **GIVEN** an action with no binding on the active
  device, **THEN** its prompt shows the "not bound" mark and keeps its words.
- [ ] **AC-40** (rule 27, Logic) **GIVEN** a maker's family that lacks one
  picture, and a controller of that make, **THEN** the family by position is
  shown for every input.
- [ ] **AC-41** (rule 30, UI) **GIVEN** focus on a piece with a `secondary` act
  and then on one without, **THEN** in the second screenshot the `secondary`
  prompt is drawn Unavailable and every prompt is where it was in the first.

**Text**

- [ ] **AC-42** (rules 31 and 34, Logic) **GIVEN** a key with words in the
  player's language, **THEN** those words show. **GIVEN** a key with English
  words only, **THEN** the English words show. **GIVEN** `ui.test.missing`
  with no words at all, shown on 100 frames, **THEN** `[ui.test.missing]`
  shows and the log holds one line for it.
- [ ] **AC-43** (rule 33, Logic) **GIVEN** words with `{name}` and `{amount}` in
  one order in English and the other order in a test language, **THEN** each
  language shows both values in its own order. **GIVEN** no value supplied for
  `{name}`, **THEN** `{name}` shows as written and the fault is logged.
  **GIVEN** a counted entry in English, **THEN** a count of 1 gives the "one"
  form and a count of 2 the "other" form.
- [ ] **AC-44** (rule 33, UI) **GIVEN** running text containing `{action:use}`,
  **THEN** the button picture for `use` on the active device is drawn in the
  line, and it changes when the device does.
- [ ] **AC-45** (rule 31, UI) **GIVEN** a test language in which every entry is
  its own key in square brackets, **WHEN** the HUD and every screen are shown,
  **THEN** no word appears outside square brackets except words the player
  typed.
- [ ] **AC-46** (formula 5, Logic) **GIVEN** the starting values and a first
  launch at 1920 by 1080,
  **THEN** the text size is Standard. **GIVEN** 1680 by 1050, **THEN**
  Standard. **GIVEN** 1280 by 720, **THEN** Standard. **GIVEN** 1280 by 1024,
  **THEN** Large. **GIVEN** 1600 by 1200, **THEN** Large. **GIVEN** a display
  of 1024 by 600, **THEN** Large; of 800 by 450, Large; of 640 by 360, Largest.
- [ ] **AC-47** (rules 35 and 36, UI) **GIVEN** the kit sheet at 1920 by 1080 at
  each text size, **THEN** the reading face's body measures 30, 45 and 60
  screen pixels with lines 36, 54 and 72 apart, each to within 2 pixels; the
  hand face's body measures 51 with lines 60 apart and the title face's body
  75, at all three sizes; and no small capital is under 18 pixels tall.
- [ ] **AC-48** (rule 37, UI) **GIVEN** a test language whose entries are 40%
  longer than the English, **WHEN** the kit sheet and the menu proof are
  shown at each text size, **THEN** no word is clipped by a box or runs under
  another piece. **GIVEN** an entry 60% longer in a one-line piece, **THEN**
  it ends in an ellipsis mark and the reason line shows it in full while the
  piece has focus.
- [ ] **AC-49** (formula 8, Logic) **GIVEN** the starting figures, **THEN** a
  block 210 units wide holds 54, 36 and 27 characters to a line at the three
  sizes, one 288 wide holds 74 at Standard, and one 190 wide holds 49 at
  Standard and 24 at Largest.
- [ ] **AC-50** (Edge Cases, Integration) **GIVEN** a text block scrolled so that
  its fortieth line is at the top, **WHEN** the text size changes, **THEN**
  the first word of that line is in view on the next frame.

**Typing**

- [ ] **AC-51** (rule 39, Integration) **GIVEN** a field that holds "Ann",
  **WHEN** typing starts, "b" is typed and `back` is pressed, **THEN** the
  field holds "Ann". **WHEN** typing starts, "b" is typed and `confirm` is
  pressed, **THEN** it holds "Annb". **GIVEN** a draft of two spaces, "Cy" and
  two spaces, **WHEN** it is kept, **THEN** the field holds "Cy". **GIVEN** a
  field that may not be empty and an empty draft, **WHEN** `confirm` is
  pressed, **THEN** the draft is not kept, the refusal cue is asked for and
  the reason line says why.
- [ ] **AC-52** (rule 39, Logic) **GIVEN** a field whose longest length is 12 and
  a draft of 12 characters, **WHEN** another is typed, **THEN** the draft is
  unchanged and the refusal cue is asked for. **GIVEN** a character the faces
  do not cover, **THEN** the same.
- [ ] **AC-53** (rule 40, Integration) **GIVEN** a controller active and focus on
  an empty field, **WHEN** `confirm` is pressed, **THEN** the letter board
  opens with focus on its first key and the Menu context is live. **WHEN**
  "A" and "b" are typed on the board and `secondary` is pressed, **THEN** the
  draft is "A". **WHEN** the keyboard key x is pressed, **THEN** the board
  closes, the draft is "A", and Text entry is live. **WHEN** a controller
  button is then pressed, **THEN** the board is open and the draft is "A".
  **WHEN** "done" is chosen, **THEN** the field holds "A".
- [ ] **AC-54** (rule 39, Integration) **GIVEN** a valid draft in a field,
  **WHEN** another key on the screen is clicked, **THEN** the draft is kept
  and that key acts.

**Cues, motion and time**

- [ ] **AC-55** (rule 41, Integration) **GIVEN** each of the ten moments of rule
  41 in turn, each caused as follows: focus moved by `navigate` down a test
  list; an act confirmed by `confirm` on a usable button; `back` by `back` on
  a test sheet; a refusal by `confirm` on an Unavailable button; a page
  changed by a tab press; a value stepped by right on a stepper; a character
  typed by a key of the letter board; a screen arrived by an `open_` action
  while exploring; a notice raised by a `use` press while exploring; a
  message shown by a test system's ask, **THEN** Sound playback and mix is
  asked for exactly one Interface sound. **GIVEN** focus moved three times within 0.04 s, **THEN**
  one focus cue is asked for. **GIVEN** a screen definition that removes the
  refusal cue, **THEN** it is refused.
- [ ] **AC-56** (rule 43, Integration) **GIVEN** a panel open and the world
  Stopped, **THEN** a message of 39 characters is gone 3.84 s after it showed
  and the working mark turns one tick every 0.125 s. **GIVEN** the world slowed to a
  quarter speed, **THEN** the same times hold.
- [ ] **AC-57** (rule 42, UI) **GIVEN** interface motion off, **THEN** a screen is
  in its place on its first frame, the brass hand beside a pressed piece is
  drawn where it was, and the cues of rule 41 are still asked for. **GIVEN**
  interface motion on, **THEN** in a capture of a sheet arriving every frame
  shows the whole sheet, none shows its content below its place, and no world
  pixel is visible inside the canvas on any arrival frame.
- [ ] **AC-58** (rule 42, Logic) **GIVEN** every piece in the kit, **THEN** none
  is defined to blink or flash more than three times in a second, counting
  as a flash what rule 42 counts. The working mark, which turns 8 times a
  second and keeps its brightness, passes.
- [ ] **AC-59** (rule 44, Integration) **GIVEN** each piece on the kit sheet, in
  its usable and its Unavailable state, **WHEN** `confirm`, `back`,
  `secondary` and a tab action are pressed in turn, **THEN** each press
  produces a visible change on the frame it is read and exactly one cue, the
  one rule 41 names: the page cue alone for a tab press, the refusal cue alone
  for a refused press. **GIVEN** a `confirm` that raises a notice, and a
  `confirm` that opens a test sheet, **THEN** over that frame and the next
  only the confirm cue is asked for.
- [ ] **AC-60** (rule 45, Integration) **GIVEN** the Menu context with keyboard
  and mouse active, **THEN** the game's pointer is drawn and the desktop's is
  not. **WHEN** the mouse moves by one screen pixel, **THEN** the pointer
  moves by one screen pixel. **WHEN** it is over a text field, **THEN** it is
  the text bar. **WHEN** a controller becomes active, **THEN** it is not
  drawn.

**Added at revision, 2026-12-12**

- [ ] **AC-62** (rule 16, Integration) **GIVEN** a sheet with three tabs on its
  third page, **WHEN** `tab_next` is pressed, **THEN** the first page shows
  with focus on its remembered piece, or its first. **GIVEN** a list of 30
  rows, 10 visible, `wheel_rows` 3 and the first row shown 0, **WHEN** the
  wheel turns one notch down over it, **THEN** the first row shown is 3.
  **GIVEN** `scroll_rate` 12, **WHEN** `scroll` is held at a full push for
  1.0 s, **THEN** the list has moved 12 rows, to within one row.
- [ ] **AC-63** (rule 17, Integration) **GIVEN** two pack cells A and B, an item
  in A and focus on A, **WHEN** `confirm` is pressed, `navigate` moves focus
  to B and `confirm` is pressed, **THEN** the item is in B and no pointer
  input was used. **GIVEN** `drag_start` 3, **WHEN** the mouse button goes
  down on A and the pointer moves 2 units before release over A, **THEN** A
  acts as a click and no drag began; **WHEN** it moves 3 units, **THEN** a
  drag begins.
- [ ] **AC-64** (rule 25, Integration) **GIVEN** `message_lines_max` 3, three
  messages showing and a fourth waiting, **WHEN** a test sheet opens, stays
  open for 10 s and closes, **THEN** no message is drawn while it is open and
  the fourth shows on the frame after it closes.
- [ ] **AC-65** (rule 35, UI) **GIVEN** plain lettering on, at 1920 by 1080,
  **THEN** the kit sheet's labels, choices and prompt words are in the upright
  reading face with a body of 45 screen pixels, to within 2; notes and the
  reason line are upright, not italic; and the title face is unchanged.
- [ ] **AC-66** (rule 5, UI) **GIVEN** a display of 1024 by 600, **THEN** the
  options screen shows the line saying the lettering is below a comfortable
  size. **GIVEN** 1280 by 720, **THEN** it does not.
- [ ] **AC-67** (rule 40, a board opened from a conversation, Integration,
  with Input and bindings; ruling R30) **GIVEN** a controller active and a
  test Conversation mode on top with a text field in it, **WHEN** `confirm`
  is pressed on the field, **THEN** the letter board opens and the live
  context is Menu. **WHEN** "A" and "b" are typed and the left face button
  is pressed, **THEN** the draft is "A"; **WHEN** the right bumper is
  pressed, **THEN** the board shows its next page. **WHEN** `back` is
  pressed, **THEN** the board closes and the live context is Conversation.
- [ ] **AC-68** (Game Feel, Input Responsiveness, Integration) **GIVEN** a
  test sheet open, counting frames from the frame an input is read, **THEN**
  the brass hand is on the new piece within 3 frames of a `navigate` press;
  the Pressed look and its cue show within 3 frames of a `confirm` press; a
  click acts within 3 frames of its release; the sheet is gone within 3
  frames of `back` at its last level; and the words are set again within 6
  frames of a change of text size or language. **GIVEN** exploring, **THEN**
  a screen opened by an `open_` press is drawn within 6 frames of it.
- [ ] **AC-69** (rules 3 and 5, formulas 2 and 3, the supported shapes,
  Logic; ruling R88) **GIVEN** 1920 by 1440 (4:3), **THEN** ui_scale is 3.0,
  the canvas 640 by 480, edge_w 640, edge_x 0, sheet_x 0 and sheet_y 60, so
  the sheet frame is centred; and the test piece of AC-05 anchored to the
  edge frame's top right corner has its right edge at 632 units and its top
  at 8, and anchored bottom centre has its bottom at 472 and its centre at
  320. **GIVEN** 5120 by 1440 (32:9), **THEN** ui_scale is 4.0, the canvas
  1280 by 360, edge_w 640, edge_x 320, sheet_x 320 and sheet_y 0; the same
  piece anchored top right has its right edge at 952 units and its top at
  8, and anchored bottom centre has its centre at 640.
- [ ] **AC-70** (rule 25, a waiting message and the base mode, Integration;
  ruling R88) **GIVEN** `message_lines_max` 3, three messages showing and a
  fourth waiting, **WHEN** the base mode changes, **THEN** all four are
  dropped, and the fourth is never drawn, then or later. **GIVEN** the same
  four, **WHEN** a test sheet opens and closes instead, **THEN** the fourth
  still shows after it closes (AC-64).

**Added at revision, 2026-12-14** (story 044's art-director review)

- [ ] **AC-71** (rules 6, 7 and 11, a status line, UI) **GIVEN** the kit sheet
  showing a status line at Rest and the same status line with focus, **WHEN**
  a screenshot is taken, **THEN** within the line's box the focused look is
  the same as the rest look: ink lettering, no brass hand, no madder and no
  stroke.
- [ ] **AC-72** (rules 7, 41 and 44, Edge Cases, a status line, Integration)
  **GIVEN** a test sheet whose only piece that takes focus is a status line,
  **WHEN** definitions are checked at start-up, **THEN** it is not refused;
  **WHEN** it opens, **THEN** the status line has focus. **WHEN** `confirm` is
  pressed, and when the line is clicked, **THEN** nothing happens: no Pressed
  look, no outcome, and no cue of any kind is asked for over that frame and
  the next.

## Open Questions

The project has no dates, so each deadline is the piece of work that needs the
answer.

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| Can the pinned engine draw the interface as a separate smooth layer at the screen's own resolution over a 3D picture that is scaled and smoothed separately; draw outline faces sharp at any `ui_scale`, one that is not a whole number included; keep one focus for the pointer and the keys; and draw the game's own pointer so that it never trails the hand? `docs/engine-reference/godot/modules/ui.md` records that since 4.6 "Mouse/touch focus is now SEPARATE from keyboard/gamepad focus", which rule 11 has to be built over. NOT SOURCEABLE for the other three: that page does not cover them. Rules 1, 2, 11, 35 and 45 assume yes. | Technical director, in an architecture decision record | Before the first story for this system | Open |
| The owner saw the first mock-up and rejected its look on 2026-12-12: "i dont like the UI. its not beaitiful and diagetic. doesnt fit the game world. font too pixelated. not the style i was going for." The second mock-up (made things, smooth lettering, `prototypes/interface-mockup/shots/`) was sent the same day. Is it the style the owner was going for? | Owner | Before the HUD is designed | Open. No answer yet. |
| "Diegetic" is read here as "made of the things of the game's world", drawn over the picture, and not as an interface placed in the 3D scene. Is that the owner's meaning? | Owner | Before the HUD is designed | Open |
| Three outline faces are needed: a hand, a title face, and a reading face with its italic and its small capitals. Are they drawn for this game or licensed, and by whom? The mock-up's stand-ins are free families whose licence files have not been read. | Owner and art director | Before the first story for this system | Open |
| Behind a panel, is the held world shown as it was (chosen here) or dimmed? | Owner | On the mock-up | Open. Was Game flow's question; answered here as a proposal, and drawn in `shots/2_panel_camp.jpg`. The art bible's mood table, row "Menus and inventory" (`design/art/art-bible.md`), says instead that "any world behind dims to its shadow tone and never blurs"; that line changes if the owner keeps this choice. |
| Of five things in the owner's lettering references that the art director's first reading did not take, two are taken since the owner's verdict: textured grounds, and red, as madder ink for the line with focus and for first letters. Three are still not taken: blue for a name, yellow for headings and numerals, and blackletter. Does the owner want any of them? | Owner | On the mock-up | Open. Recorded in the art bible, Section 7 and its amendment of 2026-12-12. |
| The text size option changes the reading face only. The art bible's floor asked for "an interface scale setting with at least three steps". Is that enough? | Whoever writes `design/accessibility-requirements.md`, and 42 Accessibility options | When each is written | Open |
| On a screen that is not a whole multiple of 360 lines, a sheet's content could fill as little as two thirds of the height. Is that acceptable? | This document | Now | Resolved 2026-12-12: the unit is no longer a whole number (formula 1), so a sheet fills the screen in one direction on every display. |
| Which controller makes can be told apart, and may the game show a maker's own signs? | Technical director and 44 Store platform integration | When 44 is designed | Open. Until then only the family by position ships. |
| Should the store's on-screen keyboard replace the letter board where one exists? | 44 Store platform integration | When it is designed | Open |
| Is the screen read aloud for players who cannot see it? The engine reference says Control nodes work with a screen reader since 4.5. | 42 Accessibility options | When it is designed | Open |
| Are languages that need other letters (Cyrillic, Greek, Chinese, Japanese, Korean) wanted? Each needs new faces. | Owner and 43 Localisation readiness | When 43 is designed | Open |
| No frame budget is set for the interface, because the project has no minimum machine. | Technical director | Before the first story for this system | Open |
| Where do the reason line and the message line sit? | 30 HUD, and the interaction pattern library | When each is written | Answered for the HUD 2026-12-12 (`design/gdd/hud.md`, rules 28 and 29): a refusal's reason on the say line directly above the party; messages in the upper left corner. Open for the screens' own reason lines |
| Can the player go from Hero menus to the Map without returning to exploring? The swap of rule 22 makes it possible. | 32 Hero menus and 33 Map | When each is designed | Open |
| The HUD needs a piece the kit does not hold yet: the action-state shape. The mock-up draws a proposal: a brass lozenge in a seat, solid when ready, filling from its foot while winding up, an empty seat when spent, and with a piece broken out when harmed. | 30 HUD, which adds it to the kit by rule 6 | When the HUD is designed | Answered 2026-12-12 by the HUD's rules 19 to 22: seven looks of one lozenge, added to rule 6's table. The art director has not drawn them |
| The party's pieces: one oak rail, or four separate boards? Both are drawn (`shots/1_hud_exploring.jpg` and `shots/1b_hud_plaques.jpg`). The rail is two thirds of the screen wide and may break the owner's "No full opaque bands". | Owner, and 30 HUD | When the HUD is designed | Decided 2026-12-12 by the HUD's rule 5: four separate boards, standing together and under half the width. The owner has not ruled |
| The art bible (Section 9) asks for "an input glyph on every plate"; Input and bindings found that two act buttons serve whoever is up. | Owner and art director | Before the HUD is designed | Decided 2026-12-12 by the HUD's rules 24 and 26: every plate carries its own pick key where one is bound, and the two act buttons ride a yoke on the plate of the hero who is up. Carried from `design/gdd/input-and-bindings.md`. The owner has not ruled |
| Is the game's English written with British or American spelling, and what are this game's own words for its terms? | Owner and writer | Before the first content is written | Open |
| How does a player on a controller type into a text field? | This document | Now | Resolved 2026-12-12: the letter board of rule 40. |
| What does the game's own pointer look like? | Art director | Before the first story for this system | Partly resolved 2026-12-12: rule 45 proposes a quill; nothing is drawn. |
| Do screens ask Game flow directly or through Interface foundation? | This document | Now | Resolved 2026-12-12: through this system (rule 19). |
| How does the 640 by 360 lettering grid sit over a 960 by 540 world picture? | This document | Now | Resolved 2026-12-12 as two layers, and changed the same day after the owner's verdict: there is no lettering grid, and the interface is drawn smooth at the screen's own resolution (rule 1). |
| Small capitals 6 units tall are 12 screen pixels at 720 lines. Can a name cut in brass be read at that size? On the mock-up scaled down to 1280 by 720 the words on the rail's strap were the hardest to read; no piece was drawn at that size. | Owner and UX | On a mock-up drawn at 1280 by 720 | Open |
| Dark lettering cut in bright brass has no measured contrast, because the brass is a picture and not one tone. What is its floor, and how is it checked? | Art director and UX | Before the first story for this system | Open |
| How is each ground made to fit any size a screen needs without its grain or its edge being stretched? | Art director and technical artist | Before the first story for this system | Open |
| Every piece, in every state, is now a small painting. Who paints them, and how many are there once the HUD and the screens have added theirs? | Owner and art director | Before production of the kit | Open |
| The art bible's test, the interface shown with the world covered to a viewer who must not name the reference game, has not been run on the second mock-up. | Owner | On the second mock-up | Open |
| How is a held direction told from a fresh press (rule 12)? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: by the `repeat` flag Input and bindings puts on each `navigate` fire. |
| When `confirm` and a click arrive in one frame, which acts (rule 16)? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: the earlier time, `confirm` by its press and a click by its release; `confirm` on a tie. |
| How many cues does one press ask for (rule 41)? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: one, on the frame it is read; what the press causes plays none. |
| How does `focus_cue_gap` sit with `nav_repeat_interval` (rule 41)? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: the gap in force is the smaller of the two. |
| Does a sheet's ground settle with its content (rule 42)? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: no; only the content settles. |
| How is `pointer_wake` measured (rule 13)? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: movement summed since the screen opened or focus last moved by other means. |
| What does `message_lines_max` count (rule 25)? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: messages (slips), not lines of lettering. |
| Which prompts does a screen's prompt row hold (rule 30)? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: those its definition says it uses (rule 19), and no other. |
| What is the safe choice of an any-input notice (rule 24)? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: it has one choice, and that is its safe choice. |
| Does `back` on a draft need a notice (rule 16)? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: no; a draft is the one exception, since the kept words are unchanged. |
| How long does a click's Pressed look last (States, table 1)? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: until release or drag-off, and never less than `press_time`. |
| When does a piece span the edge frame (rule 10)? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: when it reaches from one `edge_margin` to the other. Whether a narrower board keeps the owner's meaning stays the owner's. |
| Are the latency figures criteria (Input Responsiveness)? | This document | Now | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule: the frame counts are; the milliseconds are advisory until the reference machine is named. |
| How does the letter board erase, and which context is live when a board is opened from a conversation? | Coordinating agent | At the cross-document review | Decided 2026-12-12 at the cross-document review (ruling R30): `secondary` erases and the tab actions turn the page; the live context is Menu while a board is open, whatever mode opened it; `delete` belongs to Text entry on keys (rule 40, AC-67). Stands until the owner overrules it. |
| Who raises the "controller lost" notice, and is it shown over Pause? | Coordinating agent | After the second review | Decided 2026-12-12 after the second review, following ruling R42: Game flow enters Pause with the reason and asks for an any-input notice over the pause screen; the first input answers it and Pause stays (Edge Cases, Screens and notices). Stands until the owner overrules it. |
| What happens to the later of two acts in one frame? | Coordinating agent | After the second review | Decided 2026-12-12 after the second review (ruling R62): it is dropped silently, with no cue and no outcome, and is one of the silent cases of rule 44 (rules 16, 41 and 44; AC-23). Stands until the owner overrules it. |
| Where does a fresh `navigate` go at the end of a list or grid? | Coordinating agent | After the second review | Decided 2026-12-12 after the second review (ruling R63): a named neighbour wins, then the nearest piece by formula 4; only when neither gives a piece does a list wrap to its other end and a grid to the far end of the same column or row; a repeat never wraps (rule 12; AC-16). Stands until the owner overrules it. |
| Does Game flow depend on this system, and which screens of the combat room are this kit's? | Coordinating agent | After the second cross-document run | Decided 2026-12-12 after the second cross-document run (ruling R76): each depends on the other. Game flow depends on this system softly: the notices of its rules 17 and 18 and the combat room's bare screens are drawn with this kit (Dependencies). The bare pause screen with its draught rows and the stand-in Defeat's bare screen are panels of this kit, owned by Game flow (its rules 11 and 11b; rulings R36 and R37; rule 10 here). Stands until the owner overrules it |
| What is the tallest and the widest screen the interface is laid out for, and what happens to a message that is waiting when the base mode changes? | Coordinating agent | After the closing check | Decided 2026-12-12 after the closing check (ruling R88): shapes from 4:3 to 32:9, so a canvas from 640 by 480 to 1280 by 360 units and an edge frame 360 to 480 units high; outside them the game runs and pieces keep their anchors, with nothing more promised or tested (rules 3 and 5, formulas 2 and 3, Edge Cases, AC-69). A waiting message is dropped when the base mode changes, as a showing one is (rule 25, States table 5, AC-70). Two choices made at the closing check stand by R88: a held direction ticks at each step and a step one frame early may lose its tick (rule 41), and interface art is painted at 12 screen pixels to a unit so that it is only ever scaled down (Visual/Audio Requirements). Stands until the owner overrules it. |
| Does a piece that cannot act, such as the Loading sheet's status line, draw the brass hand when it has focus? | Game designer | After story 044's art-director review | Decided 2026-12-14 by the game designer, the lead accepting the art director's recommended route (`production/epics/interface-kit/story-044-the-loading-screen.md`, "Art-director review (2026-12-14)", Concern 2): no. The status line takes focus so that its words are read, is drawn as at Rest with focus, and cannot act; the hand is drawn only on a piece that can act; `confirm` or a click on it is silent (rules 6, 7, 11, 41 and 44; Edge Cases; AC-11, AC-71, AC-72). Rejected: a screen with no piece that can act opening with no focus and announcing its title, which would change the Edge Cases refusal, AC-11 and ADR-0011 Decision 6.1 for the same picture. Read lettering sits on vellum, so a status line on a bare table sits on a vellum slip (rule 7, Concern 1). Stands until the owner overrules it. |
