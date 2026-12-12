# PROTOTYPE - NOT FOR PRODUCTION

# Interface mock-up

Six still pictures of the game's interface, drawn by a script. It is a paper
prototype: nothing here runs in the engine and none of it is the game's
interface code.

## What it tests

**Second version, 2026-12-12.** The first version drew the interface the way
`design/gdd/interface-foundation.md` (system 29) then described it: flat plates
on a 640 by 360 grid with unsmoothed lettering. The owner's verdict on it, word
for word:

> i dont like the UI. its not beaitiful and diagetic. doesnt fit the game
> world. font too pixelated. not the style i was going for.

This version tests the opposite direction:

1. **Every piece is a made thing of the game's world.** An oak rail bound in
   brass, painted likenesses in oak frames, glass vials, vellum sheets and
   tags, a leather-bound book, brass key tiles. One light falls on all of it
   from the upper left, and every piece throws a shadow on what is under it.
2. **The lettering is smooth, and it is pen and book lettering.** It is drawn
   at the size it is shown, on a 1920 by 1080 picture. Nothing is drawn small
   and scaled up.
3. **State is shown with things, not with flat colour.** Focus is a brass hand
   laid beside the words, madder ink and a pen stroke under them. Chosen is a
   drop of wax. Unavailable is faded ink struck through. A fallen hero's frame
   has a band of black cloth across it.

The owner's interface references are screens from Might and Magic VI. This
mock-up takes one idea from them: an interface made of physical things, with
painted portraits and calligraphic lettering. It copies no layout, ornament,
picture, glyph or name from them.

The art bible (Section 9, "Avoid, by name") lists what that game's party row is
made of, so that ours is not it: oval portraits in gold rims, a small round gem
beside each, and a pair of thin upright bars. **The first pictures of this
version broke that list on all three counts** (brass ovals, a round amber
stone, two upright vials), and those pictures were sent to the owner before I
caught it. The pieces were redrawn the same day:

| The reference game's | Ours |
|---|---|
| An oval portrait in a gold rim | A rectangular painted panel in a dark oak frame with cut corners and a slip of pale wood |
| A small round gem that changes colour | The action shape: a brass lozenge 80 pixels across in a seat cut into the board. Its outline changes: solid when ready, filling from the foot while winding up, an empty seat when spent, a piece broken out of it when harmed |
| Two thin upright bars | Two glass tubes lying flat under the action shape. Blood has round caps with a drop cut in the first; mana has pointed caps with a star |

## The pictures

| File | Shows |
|---|---|
| `shots/1_hud_exploring.jpg` | The HUD over the court. The party rail along the foot of the view, the map in the top right corner (an inked sheet nailed to an oak board; redrawn after the owner's second verdict, below), a message on a ribbon of vellum and a prompt on a vellum tag. The four action shapes show ready, winding up, spent and harmed so that all four can be seen at once; a real exploring party would all be ready. |
| `shots/1b_hud_plaques.jpg` | The same HUD with no rail: each hero on a board of their own with the world showing between them, and the two keys on vellum tags in the corners. It is there because the owner asked on 2026-12-08 for "No full opaque bands", and the rail may read as one. |
| `shots/1c_map_close.jpg` | The top right corner of `1b_hud_plaques.jpg`, enlarged three times, to judge the map. |
| `shots/2_panel_camp.jpg` | A panel: an oak board with a sheet held under brass corners. The world is not dimmed. One choice has focus and one is unavailable, with its reason under it. |
| `shots/3_book_journal.jpg` | A sheet, where nothing of the world shows: the journal as a bound book lying open on a table. The left page lists errands, the right page holds the errand the hand is on. Leaves with the names of the book's parts stand up behind the pages. |
| `shots/4_kit_sheet.jpg` | The kit on one sheet: the voices and the three reading sizes, a choice in each of its six states, a hero's pieces, key pictures for keyboard, mouse and controller, and the four settings pieces. |

## What is a stand-in

Nothing below is in this repository. The script reads it from folders given on
the command line.

- **The lettering.** Five free families from Google Fonts, which lists each
  under the SIL Open Font License. I have not read the licence files myself.

  | Voice | Family |
  |---|---|
  | Title | Eagle Lake |
  | Hand: choices, prompts | Quintessential |
  | Reading, and notes in its italic | IM Fell English |
  | Lettering cut in brass | IM Fell English SC |
  | The mark on a one-letter key | Cinzel SemiBold |

  They show the kind of lettering, its size and its rhythm. They are not chosen
  as the game's faces.
- **The portraits.** Four paintings from the Art Institute of Chicago's open
  access collection, each marked public domain in the museum's own record. They
  stand in for portraits painted for this game.

  | Hero | Painting | Museum number |
  |---|---|---|
  | Aldith | "Portrait of a Woman", Flemish, possibly Antwerp, 1544 | 110869 |
  | Corm | "Portrait of a Man", attributed to Martin Schaffner, about 1525 | 59960 |
  | Wenna | "Portrait of a Lady", follower of Titian, about 1550 | 110872 |
  | Tobin | "Portrait of a Young Artist", South German, about 1500 | 59891 |

- **The materials.** Photographs published under CC0, shaped, toned and lit by
  the script.

  | Used for | Library | Asset |
  |---|---|---|
  | Oak, table top | Poly Haven | `wood_table_worn` |
  | Iron nails | Poly Haven | `rusty_metal_02` |
  | Brass | ambientCG | `Metal007` |
  | Vellum | ambientCG | `Paper002`, `Paper003` |
  | Book cover | ambientCG | `Leather014` |

- **The words.** Every name and line is placeholder text written for these
  pictures. "Food for three nights" and the camp choices are not rules of the
  game.
- **The map.** Our own court, its road, a stream and the woods round it, drawn
  by the script as pen lines and washes on the vellum. The woods are scattered
  by a seeded draw. It is a picture of a map; 33 Map owns what a map shows.

## How to run

```sh
python3 -I prototypes/interface-mockup/mockup.py \
  --fonts <fonts folder> --materials <materials folder> \
  --portraits <portraits folder> \
  --shots prototypes/look-test-room/shots \
  --out prototypes/interface-mockup/shots
```

It needs Python 3 with Pillow and NumPy, and takes about seven seconds.

- The fonts folder holds one static TTF per face as `<name>/font.ttf`, with the
  names `eaglelake`, `quintessential`, `imfell`, `imfell_it`, `imfell_sc` and
  `cinzel`.
- The materials folder holds the colour map of each asset in the table above at
  1K, as `<asset>.jpg`.
- The portraits folder holds each painting as `<museum number>.jpg`, 843 pixels
  wide, which is the width the museum's image service gives out.
- The backdrops are read from the look-test prototype's `shots/` folder and are
  not changed.
- `--only hud`, `plaques`, `panel`, `book` or `kit` draws one picture.

## Status

In progress. The pictures were sent to the owner on 2026-12-12. The owner's
verdict on them, the same day, word for word:

> map and compass looks bad. rest is really cool

So the made-thing direction stands: the boards, the painted likenesses, the
brass action shape, the tubes, the vellum slips, the panel, the book and the
lettering. The map was redrawn the same day and `1_hud_exploring.jpg` and
`1b_hud_plaques.jpg` were drawn again with it; the other three pictures are
unchanged. The owner has not yet seen the new map.

What the map was: a round of vellum in a brass ring, hung from the top of the
view on a leather strap, with north cut into the ring and three studs for the
other points; on it a square, eleven small rings for trees, a dotted line and
a flat red arrow. My reading of why it failed: it was a dial, not a map (the
ring of small circles read as holes in a clock face), the drawing was a
diagram and not a drawing, and the strap hung it from nothing.

What it is now: a square sheet of vellum, cut straight and laid a little
askew, held by four iron nails on an oak board of the same make as the
heroes' boards. The map is drawn as a surveyor would: walls as two lines with
the stone left bare between them, woods as clumps of small trees each heavier
on its shaded side, rising ground as rows of short strokes, a road as two
ruts, a path as a broken line, water as a wash between two banks, a name in
the italic hand, a ruled border. North is a rose drawn on the sheet with its
north point in madder. There is no separate compass. The party is an
arrowhead in madder edged in ink. The ink is darkest near the party and
thinner further off.

## Findings

These are my own readings of the pictures. The owner's eye decides.

1. **Lettering cut in brass needs bright brass.** On old, patchy brass a name
   set at 24 pixels could not be read. The pieces that carry letters (key tiles,
   name plates) are now kept bright, and the frames, straps and corners are
   left old.
2. **Focus needs no bracket and no inverted row.** The brass hand, the madder
   ink and the stroke under the words are three cues, and one of them is a
   shape. The first version's finding that focus was too faint on a book ground
   does not arise.
3. **A hero with no mana has no second vial.** An empty pair of brass rings in
   its place read as something broken.
4. **Keeping clear of the reference made the row better.** The lozenge is the
   largest thing after the face and can be read from its outline alone, which
   the round stone could not. This is the art bible's own point: "ours is a
   row of four hands, not four faces with meters".
5. **The rail is large, and it may read as a band.** It is 1312 of 1920 pixels
   wide and 146 high, and the frames stand another 77 pixels above it. The
   corners of the view stay open. The owner asked for "No full opaque bands",
   so `1b_hud_plaques.jpg` shows the same pieces on four separate boards, 270
   pixels wide with 74 pixels of the world between them. Which of the two it
   is to be is the owner's call.
6. **A panel must end above the rail's frames.** Here the panel is 640 by 770
   and stops 31 pixels above them. `interface-foundation.md` did not say where
   a panel sits.
7. **A book page holds nine errands in the hand at 35 pixels,** and an entry of
   fifty-five words with two steps in the reading face at 28, with room left
   for about as much again.
8. **The reading sizes are the document's; the hand's are not yet.** At 1080
   lines the reading face is drawn with bodies of 30, 45 and 59 pixels
   (Standard, Large, Largest; measured from the top of the tallest letter to
   the bottom of the lowest), notes and reasons at Standard in the italic, and
   lettering cut in brass with capitals 18 pixels tall. The document gives the
   hand one size (capitals 9 units, 27 pixels); here its capitals are 28
   pixels in a panel's choices and 22 to 26 in prompts, settings rows and the
   book. Scaled down to 1280 by 720, all of it can still be read; the
   words cut on the rail's end straps are the smallest thing there (capitals 12
   pixels). I looked at a scaled-down copy and did not draw the pieces at that
   size. The captions on the kit sheet are the sheet's own and are smaller.
9. **Ink on vellum has contrast to spare; faded ink does not.** Worked out from
   the script's own tones: ink 10.0 to 1, note ink 6.7, madder 5.4, the faded
   ink of an unavailable line 4.2. The first three clear 4.5 to 1.
10. **Still true from the first version:** an unavailable row needs its own mark
   (here the strike-through), and a panel has to be placed clear of the map and
   the keys.

11. **The map is 216 pixels square and the drawing still reads.** That is
   `map_slot`, 72 units, from `design/gdd/hud.md`. At that size a wall, a
   wood, a road, water and a name can each be told apart; a single tree cannot
   and need not be. A map that turns with the party would need the name and the
   rose to stay upright; this one keeps north up and turns the arrowhead.

The first version's other findings were about whole-unit bitmap lettering on a
640 by 360 grid. That direction is withdrawn, and so are they.

## Known rough spots

- The brass is one photograph, toned. It reads more orange-brown than yellow.
- The four portraits are by four hands and do not match each other in light,
  scale or finish.
- Every picture is 16:9. Nothing shows how the rail, the panel or the book sit
  on a wider or narrower window.
- Nothing moves. Opening, closing, focus moving and a vial draining are not
  shown.
- The settings pieces and the controller buttons are first sketches.
- The art bible asks for "an input glyph on every plate". None is drawn: Input
  and bindings found that two act buttons serve whoever is up, and the
  question is open in `interface-foundation.md`.
- A viewer has not been shown the interface with the world covered and asked
  to name a game, which is the art bible's test.

## What it costs

Every piece here is a small painting. The first version's plates could be drawn
from a few flat colours and a nine-slice border. This version needs painted art
for each piece and each of its states, portraits painted for the game, and
vellum pieces that can grow with the three text sizes without their ragged
edges stretching.
