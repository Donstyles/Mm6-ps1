# PROTOTYPE - NOT FOR PRODUCTION

# Interface mock-up

Four still pictures of the interface kit that `design/gdd/interface-foundation.md`
(system 29) describes, drawn by a script. It is a paper prototype: nothing here
runs in the engine and none of it is the game's interface code.

## What it tests

Whether the decisions in the Interface foundation document look right as a
picture, which the owner has not been able to judge from words:

1. A hard-edged interface in whole units on a 640 by 360 grid, three screen
   pixels to a unit, lying over the smoothed 960 by 540 world picture.
2. The three voices at the document's sizes: hand face (capitals 12 units),
   title face (16), reading face (7, 10 and 14).
3. Separate plates with no band or frame: four hero plates together at bottom
   centre, a small map plate top right.
4. A panel over the held world with the world neither dimmed nor tinted.
5. A book screen on a Parchment ground, with a list, tabs, an inspection text
   and a prompt row.

## The pictures

| File | Shows |
|---|---|
| `shots/1_hud_exploring.jpg` | The HUD over the court: hero plates, map plate, two keys, a prompt and a message line. The four action-state shapes show ready, winding up, spent and harmed so that all four can be seen at once; a real exploring party would all be ready. |
| `shots/2_panel_camp.jpg` | A panel over the held world, undimmed. One choice has focus (Brass, between brackets), one is unavailable (Ash, with the barred mark). |
| `shots/3_sheet_journal.png` | A book screen. The row with focus is inverted. The barred row cannot be taken up and the hand-face line below the list is its reason line. |
| `shots/4_kit_sheet.png` | The three voices and the three reading sizes, each piece state on both grounds, bars, action-state shapes, prompts for each device family, a toggle, a stepper and a slider. |

## What is a stand-in

- **The lettering.** Three free fonts from Google Fonts, drawn with no
  smoothing: Lugrasimo for the hand face, Almendra Bold for the title face and
  Lunasima for the reading face. They are there to show size, weight and
  rhythm. They are not the game's faces, they are not in this repository, and
  their licences have not been checked for shipping. The art bible asks for
  faces drawn for this game or licensed for it.
- **The portraits.** Black outlines only, one shape class per hero. The art
  bible asks for painted portraits that read as an outline first; these are the
  outline and nothing else.
- **The words.** Every name and line is placeholder text written for this
  picture. None of it is the game's writing.
- **The map, the marks and the trim.** Drawn in a few lines each.

Nothing in the pictures is taken from the owner's reference screenshots: no
layout, glyph, name, picture or ornament.

## How to run

```sh
python3 -I prototypes/interface-mockup/mockup.py \
  --fonts <folder holding lugrasimo/font.ttf, almendra_b/font.ttf, lunasima/font.ttf> \
  --shots prototypes/look-test-room/shots \
  --out prototypes/interface-mockup/shots
```

It needs Python 3 with Pillow. The backdrops are read from the look-test
prototype's `shots/` folder and are not changed.

## Status

In progress. The pictures are waiting for the owner's eye.

## Findings so far

1. **An unavailable row needs its own mark.** The document gave an unavailable
   piece "a hollow mark" and a row that is not chosen a hollow chosen mark. On
   a book ground both rows are lettered in Ink, so they looked the same. Rule 7
   now names a barred mark for unavailable. Fixed in the document on
   2026-12-12.
2. **An outline font drawn without smoothing spaces badly.** Left to the font's
   own advances, letters open and close at random ("da wn", "T am"). The script
   places one glyph at a time on whole units and tucks a few pairs by hand.
   This supports the document's decision that the four faces are drawn as
   bitmap faces, each letter with a whole-unit width.
3. **The hand face is large on this grid.** A choice takes 17 units of 360. The
   journal's left page holds nine rows; a prompt or a message over the world
   takes a plate 22 units tall. This is the document's first standing concern
   as a picture. Whether it is right is the owner's call.
4. **The hero row is wide.** With 32-unit portraits the four plates take 374 of
   640 units. The portrait box size is the lever if the row should be smaller.
5. **Focus brackets on a book ground only read inside the inverted row.** Brass
   on Parchment is too faint to stand outside it.
6. **A panel has to be placed clear of the map plate and the keys.** The
   document does not yet say where a panel sits. Here it stands right of
   centre so that the fire stays in view.
