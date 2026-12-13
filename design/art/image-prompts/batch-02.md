# Image prompts for the owner, batch 2 (2026-12-13)

The second ten. Batch 1 gave the heroes' faces; this batch gives the interface's painted
material: the oak, brass, glass and vellum that the screen's plates, keys, bars and map are cut
from, and the game's first screen. They come from the art bible (`design/art/art-bible.md`,
Section 7 and Section 9, "Not the references' screen"), the HUD (`design/gdd/hud.md`, rule 9a
and "What must be made"; `design/ux/hud.md`) and the interface kit
(`design/gdd/interface-foundation.md`, rules 6, 7 and 27).

Today the screen is drawn by a script from photographs of wood, brass and paper. These
pictures are meant to replace that with painted material that sits with the old-master
portraits: warm, muted, soft-edged, lit from the upper left.

## How to use it

Every prompt stands by itself: open a new chat, paste it, done.

1. New chat. Pick the shape written above the prompt (square, wide or tall). Paste the prompt
   as it is.
2. Save the picture under the name written below the prompt (for example `12-plate-board.png`).
3. If it comes back wrong: new chat, attach the picture, paste one of the mending prompts at the
   end ("If one comes back wrong").
4. Send each picture back to us with its number (for example "12" or "18").
5. Do as many as you like, in order. The first ones matter most.

Fuchsia stands for "see-through": where a prompt asks for a fuchsia background, we cut it away.
None of the pictures should hold any writing: the game sets every letter itself.

When they come back, the files are kept as `design/art/reference/generated/NN-short-name.webp`,
as in batch 1.

| Number | Picture | Use |
|---|---|---|
| 12 | The hero board | The oak board each hero's plate is made of. Also the board under a panel |
| 13 | The portrait frame | The frame each portrait sits in |
| 14 | Bright brass blanks | Name strips and buttons. The game cuts the names and letters in |
| 15 | The action shape | The brass diamond, its seat, and the brass pointer that shows who is up |
| 16 | The glass tubes | The health bar and the second bar, empty and full |
| 17 | Vellum | Panels, message slips, prompts and tags |
| 18 | The map board | The map at the top right. The game draws the map on the sheet |
| 19 | The compass rose | Laid on the map sheet to show north |
| 20 | Old brass trim | Corner pieces, edging, studs and the iron staple |
| 21 | The title painting | The game's first screen. We set the title on it |

## 12. The hero board

What it is for: the oak board behind each hero's portrait, name and bars (and stretched from its
corners, the board under a panel).

Shape: square (1024 by 1024).

```
A painting of one object seen exactly from the front, flat-on, with no tilt and no perspective. The object is a small board of dark oiled oak, very slightly taller than it is wide, with its four corners cut off at a small angle. A plain cut moulding runs round its edge. A small worn brass corner piece sits in each corner, fixed by two dark iron nails. The middle of the board is plain, even oak grain running from side to side, with no knots, carving or marks. Soft light from the upper left. Painted in oil in the manner of a sixteenth-century Northern European still life: warm, muted colours, soft edges, nothing glossy or modern. The board fills most of the picture with a clear margin all round. It sits on a perfectly flat, single-colour, pure fuchsia background (hex #FF00FF), with no shadow, no gradient and no texture on the background, and no fuchsia or pink anywhere in the object. No lettering, numbers, runes, symbols, signature or watermark.
```

Save as: `12-plate-board.png`

We check: square-on, the middle plain enough to lay a portrait, a name strip and two bars on it.

## 13. The portrait frame

What it is for: the jointed oak frame each hero's portrait sits in on the board.

Shape: tall (1024 by 1536).

```
A painting of one object seen exactly from the front, flat-on, with no tilt and no perspective. The object is an empty, narrow picture frame of dark oiled oak, about four parts wide to five tall. It is made of four plain lengths of wood with the joins showing at the corners, and its outer corners are cut off at a small angle. A thin slip of pale wood lines the inner edge. The wood of the frame is narrow, about one fifteenth of the frame's width. Not oval and not gilded. There is no glass, no picture and no backing: the opening shows the background straight through. Soft light from the upper left. Painted in oil in the manner of a sixteenth-century Northern European still life: warm, muted colours, soft edges, nothing glossy or modern. The frame fills most of the picture with a clear margin all round. The frame and its opening sit on a perfectly flat, single-colour, pure fuchsia background (hex #FF00FF), with no shadow, no gradient and no texture, and no fuchsia or pink anywhere in the wood. No lettering, numbers, runes, symbols, signature or watermark.
```

Save as: `13-portrait-frame.png`

We check: the opening is clean fuchsia, the corners are cut and jointed, and the frame is thin.

## 14. Bright brass blanks

What it is for: the hero's name strip and the buttons (a square key, a wide key for words, a
round stud for controller buttons); the game cuts the letters in.

Shape: wide (1536 by 1024).

```
A painting of four separate objects laid out apart, all seen exactly from the front with no tilt and no perspective. They are blank pieces of bright, polished, warm yellow brass, each a thick flat plate with a softly rounded bevel round its edge: a long narrow strip about nine times as long as it is tall; a square tile; a tile of the same height but twice as wide; and a small round flat stud. Their faces are smooth, plain and empty. Light from the upper left catches the upper and left bevels; the lower and right bevels are darker. Painted in oil in the manner of a sixteenth-century Northern European still life: warm, soft edges, nothing modern. Wide space between the pieces and round them. They sit on a perfectly flat, single-colour, pure fuchsia background (hex #FF00FF), with no shadow, no gradient and no texture, and no fuchsia or pink anywhere in the brass. No lettering, numbers, runes, symbols, engraving, signature or watermark.
```

Save as: `14-brass-blanks.png`

We check: the faces are empty and bright enough for dark lettering, and the brass is yellow, not
orange-brown.

## 15. The action shape

What it is for: the brass diamond that shows whether a hero is ready, its hollow seat in the oak,
and the small brass pointer that shows which hero is up.

Shape: square (1024 by 1024).

```
A painting of three separate objects laid out apart, all seen exactly from the front with no tilt and no perspective. On the left, a small block of dark oiled oak, a little taller than wide, with a diamond-shaped hollow cut into its face, the diamond taller than it is wide. The hollow is empty; its upper and left inner walls are in shadow and its lower and right inner walls catch the light. On the right, a diamond of bright, polished, warm yellow brass of the same shape, slightly smaller than the hollow, a thick flat plate with bevelled edges. Below them, a small brass pointer shaped like a drop of water with its point facing down. Light from the upper left. Painted in oil in the manner of a sixteenth-century Northern European still life: warm, muted colours, soft edges, nothing modern. Wide space between and round the objects. They sit on a perfectly flat, single-colour, pure fuchsia background (hex #FF00FF), with no shadow, no gradient and no texture, and no fuchsia or pink anywhere in the objects. No lettering, numbers, runes, symbols, signature or watermark.
```

Save as: `15-action-shape.png`

We check: the diamond fits its hollow, both are taller than wide, and nothing in it is round
(a round stone is what we must not have).

## 16. The glass tubes

What it is for: the health bar and the second bar, each as an empty tube and a full one; the
game shows as much of the full one as the hero has.

Shape: wide (1536 by 1024).

```
A painting of four separate objects stacked one above another with space between, all lying level and seen exactly from the front, with no tilt and no perspective. Each is a long, thin glass tube about fourteen times as long as it is thick, all four the same length and lined up at both ends. First: an empty tube with rounded brass end caps and a small brass drop shape on its left cap. Second: the same tube filled with dark madder-red liquid. Third: an empty tube with pointed brass end caps and a small four-pointed brass star on its left cap. Fourth: the same tube filled with deep blue liquid. The glass is thick and old, with a soft highlight along the top; the empty tubes are dark inside, so no background shows through them. Light from the upper left. Painted in oil in the manner of a sixteenth-century Northern European still life: warm, muted, soft edges, nothing modern. They sit on a perfectly flat, single-colour, pure fuchsia background (hex #FF00FF), with no shadow, no gradient and no texture, and no fuchsia or pink anywhere in the tubes. No lettering, numbers, scale marks, runes, signature or watermark.
```

Save as: `16-glass-tubes.png`

We check: each full tube lies exactly over its empty one, both lie flat, and no fuchsia shows
through the glass.

## 17. Vellum

What it is for: the ground of panels (the large sheet, stretched to any size) and of messages,
prompts and the creature's name tag (the long strip, stretched to its words).

Shape: wide (1536 by 1024).

```
A painting of two separate pieces of old cream vellum lying perfectly flat, seen exactly from straight above, with no tilt and no perspective. Above: a large rectangular sheet, wider than it is tall, its edges cut by hand, slightly uneven and softly worn. Below: a long narrow strip of the same vellum, about ten times as long as it is tall, with torn ends. Both are an even, warm cream all over, a little browner only at the very edges, with a faint even skin texture. No folds, creases, stains, spots, holes or writing anywhere on them. Soft, even light from the upper left. Painted in oil in the manner of a sixteenth-century Northern European still life: warm, muted, soft edges, nothing modern. Clear space between the pieces and round them. They sit on a perfectly flat, single-colour, pure fuchsia background (hex #FF00FF), with no shadow, no gradient and no texture, and no fuchsia or pink anywhere in the vellum. No lettering, numbers, runes, symbols, signature or watermark.
```

Save as: `17-vellum.png`

We check: the middles are even (no stain that would repeat when stretched), and the edges look
cut or torn, never rounded.

## 18. The map board

What it is for: the map at the top right of the screen; the game draws the land, the party and
the names on the empty sheet.

Shape: square (1024 by 1024).

```
A painting of one object seen exactly from the front, flat-on, with no tilt and no perspective. The object is a square board of dark oiled oak with its four corners cut off at a small angle, and a square sheet of old cream vellum fixed straight in the middle of it by a dark iron nail in each corner. The board shows as a narrow border round the sheet, about one twelfth of the board's width. A single border line is ruled by hand in brown ink a little in from the sheet's edge. Inside that line the vellum is empty: an even, warm cream with faint grain, no stains, no folds, no drawing. Soft light from the upper left. Painted in oil in the manner of a sixteenth-century Northern European still life: warm, muted colours, soft edges, nothing glossy or modern. The board fills most of the picture with a clear margin all round. It sits on a perfectly flat, single-colour, pure fuchsia background (hex #FF00FF), with no shadow, no gradient and no texture, and no fuchsia or pink anywhere in the object. No map, no compass, no lettering, numbers, runes, symbols, signature or watermark.
```

Save as: `18-map-board.png`

We check: the sheet is square-on and empty inside its ruled line, and the oak matches the hero
board's.

## 19. The compass rose

What it is for: north on the map, drawn in ink; we lay it over a corner of the map sheet.

Shape: square (1024 by 1024).

```
A drawing in brown ink with a light wash on a sheet of plain old cream vellum, seen flat from straight above, filling the whole picture. In the middle is a compass rose of eight points drawn with a fine pen, as on an old surveyor's map: four long points and four shorter ones between them, each point split down its middle, one half hatched with fine lines and the other half left plain. The point at the top is the longest and ends in a small three-lobed flower head, like a lily, and only that point is washed in dull madder red. A small plain ring at the centre. The rose takes about two thirds of the picture's width, with empty vellum all round. The vellum is an even cream with no stains, no border and nothing else drawn on it. Soft, even light. No letters, numbers, runes, symbols, signature or watermark anywhere.
```

Save as: `19-compass-rose.png`

We check: north can be told by its shape alone (longest, lily head), and there is no letter on it.

## 20. Old brass trim

What it is for: the worked trim on boards and panels (corner pieces, edging, studs), the boss
that shows a hero is covering, and the iron staple a badly hurt hero's board is held with.

Shape: square (1024 by 1024).

```
A painting of several separate small objects laid out in rows with space between them, all seen exactly from the front, with no tilt and no perspective. They are made of old, worn, warm brass, dulled and darker in the hollows, rubbed bright on the raised edges. First row: four matching L-shaped corner pieces with a simply cut, stepped outline and two dome-headed nails each, turned to fit the top left, top right, bottom left and bottom right corners. Second row: one long straight strip of brass edging with a row of small round studs along it. Third row: three round dome-headed studs of different sizes, one small round domed boss like the middle of a shield, and one dark iron staple, a flat bar bent down at both ends. Light from the upper left. Painted in oil in the manner of a sixteenth-century Northern European still life: warm, muted, soft edges, nothing modern. They sit on a perfectly flat, single-colour, pure fuchsia background (hex #FF00FF), with no shadow, no gradient and no texture, and no fuchsia or pink anywhere in the objects. No lettering, numbers, runes, symbols, engraving, signature or watermark.
```

Save as: `20-brass-trim.png`

We check: the four corners match each other, every piece stands apart from the others, and the
brass looks old beside number 14's bright brass.

## 21. The title painting

What it is for: the game's first screen; we set the title in the open sky.

Shape: wide (1536 by 1024).

```
An oil landscape painting on an oak panel in the manner of a sixteenth-century Northern European world landscape, wide format. A high view over a kingdom folded into deep wooded gorges, ridge behind ridge, each one paler in soft grey-green haze. In the foreground a gorge falls away, with an old pale stone bridge across it and a small ruined round tower on its far edge, trees growing from its top. A river shines far below. In the distance, a little right of centre, one great mountain stands above everything, and in its flank is a single dark, closed cleft, sealed and quiet, with no light coming from it. The mountain's peak stays below the upper third, which is a calm, pale, warm sky with soft clouds and nothing else in it. Soft late-afternoon light from the upper left; shade is cool grey-green, never black. Muted colours, soft edges, fine cracks in old varnish. No people, no creatures, no lettering, numbers, runes, symbols, signature, frame or border.
```

Save as: `21-title-painting.png`

We check: the upper third is quiet enough to carry the title, the mountain is plainly the goal,
and nothing is written in it.

## If one comes back wrong

New chat, attach the picture, paste one of these. One change for each chat.

Writing crept in:

```
The same picture, same objects, same materials, light and background. Only one thing changes: every letter, number, rune, symbol or mark of writing is removed, and those surfaces are left plain and empty.
```

It is seen at an angle (not for 21):

```
The same picture, same objects, same materials, light and background. Only one thing changes: every object is seen exactly from the front, with no tilt and no perspective, its edges parallel to the edges of the picture.
```

The background is not flat fuchsia, or there is a shadow on it:

```
The same picture, same objects, same materials and light. Only one thing changes: the background becomes one perfectly flat, single-colour, pure fuchsia (hex #FF00FF), with no shadow, no gradient and no texture, and there is no fuchsia or pink anywhere in the objects.
```

## Choices made here that the documents did not decide

Strike any of these and we will rewrite the prompt.

- **Which ten, and in what order.** The plate first (board, frame, brass, action shape, tubes),
  then vellum, the map, trim and the title painting. Item pictures wait, as items are not
  designed.
- **Every picture is painted like an old-master still life**, so the material sits with the
  portraits. The documents ask for made things under one light; the painting manner is ours.
- **No shadows in the pictures.** The art bible asks every piece to throw a soft shadow on the
  picture behind it. We add that shadow in the game, so the pictures carry none.
- **The hero board carries brass corner pieces**, and the same board, stretched from its
  corners, is the ground of a panel. How a ground is stretched is an open question in
  `interface-foundation.md`.
- **The bites and the staple are not painted on the board.** We break the bites out of the
  whole board ourselves and lay the staple from number 20 across them. If that looks poor, the
  bitten boards come in a later batch.
- **The frame is a separate picture from the board**, so the portrait can be changed under it.
- **The buttons are three shapes**: a square key, a key twice as wide (for words such as a
  space bar's), and a round stud for controller buttons; with the long name strip. The wide key
  is ours; the documents name the square tile and the round stud.
- **The brass pointer is a drop with its point down**, from the kit's "a small brass drop with a
  point". It is the same piece as the "brass hand" of focus.
- **The seat is painted as its own oak block** with a diamond hollow, to be laid on the board.
- **The tubes**: the empty and full tubes are drawn as two pictures that lie one over the
  other; the drop and the star sit on the left caps; the full tubes are madder red and deep
  blue. The documents name the caps, the drop and the star but not where they sit.
- **Vellum comes as one large sheet and one long strip**, with cut edges on the sheet and torn
  ends on the strip.
- **The map sheet is straight, not askew**, and carries only a ruled border. The mock-up's sheet
  is laid a little askew with the rose drawn on it; a straight, empty sheet is easier for the
  game to draw on. Four iron nails, as in the mock-up.
- **The compass rose is a picture of its own**, drawn on plain vellum (not on fuchsia, because
  thin ink lines cut badly from fuchsia), and laid over the map sheet by us. Eight points; north
  is the longest point with a lily head washed in madder. The art bible asks only for north
  marked in madder.
- **Old brass for trim, bright brass for anything lettered**, from the mock-up's finding that
  letters cannot be read on old brass.
- **The title painting**: a high view over folded gorges with the bridge and tower of the first
  place, and the sealed heart shown as a dark closed cleft in the mountain with no light. What
  the sealed heart looks like is undecided (your ruling of 2026-12-08), so this is only a
  placeholder for the title screen. Late afternoon light; the title goes in the open sky of the
  upper third.
- **Numbering continues from batch 1** (12 to 21) and files are saved as PNG.
