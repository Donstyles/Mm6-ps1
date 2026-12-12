# Image prompts for the owner, batch 1 (2026-12-12)

The owner offered to make pictures in ChatGPT from prompts we hand over ("If you make it easy
for me I prompt you images in chat gpt"; "Prompts max 10 in a row please. And if you need
transparent background in chat gpt images, I promise monochrome fuchsia"). This is the first
ten. They come from the art bible (`design/art/art-bible.md`), the HUD's six portrait pictures
(`design/gdd/hud.md`, States 2) and the first four creatures
(`design/gdd/creature-roster-and-threat-reading.md`, rule 25).

## How to use it

Every prompt here stands by itself: open a new chat, paste it, done. The owner asked for that
on 2026-12-12 ("Self contained prompts are faster because I can just open a new chat window.
Even when editing when picture one should use a new chat and pasted the picture with a new self
contained prompt on how to edit it").

1. New chat. Paste a prompt as it is. The shape to pick is written above each one.
2. For a hero's other seven faces: new chat, attach the finished portrait, paste one of the
   seven edit prompts below. One chat for each face.
3. To mend a picture that came out wrong: new chat, attach the picture, paste the mending
   prompt under its number.
4. Paste each picture back to us with its number (for example "2" or "2 hurt").
5. Do as many as you like, in order. The first ones matter most.

Fuchsia stands for "see-through": where a prompt asks for a fuchsia background, we cut it away.

What each picture is for:

| Number | Picture | Use |
|---|---|---|
| 1 to 4 | The four heroes, eight faces each | The portraits in the hero plates at the bottom of the screen. They replace the four museum paintings that stand in today |
| 5 to 8 | The first four creatures | Targets to model from. Not used in the game as they are |
| 9 | The first place | A target for the look of the first region |
| 10 | The map board | Cut out and used as the map's board at the top right |

When they come back, the files are kept as `design/art/reference/generated/NN-short-name.webp`
(WebP at quality 95, about a fifth of the size of the PNG; the owner keeps the first copies).

## The seven edit prompts for every portrait

Each in a new chat, with the finished portrait attached. They are short on purpose: the owner
found on 2026-12-12 that this form edits a picture well ("These prompt styles worked good for
editing pictures"). Every later edit prompt is written the same way: one sentence that says
what stays, one that says the single thing that changes.

`acting`:

```
The same painting, same sitter, same clothes, same crop, light and background. Only the face and the set of the head change: in the middle of a hard effort, jaw set, eyes narrowed and fixed on something ahead, head lowered a little and pushed forward.
```

`hurt`:

```
The same painting, same sitter, same clothes, same crop, light and background. Only the face and the set of the head change: just struck, wincing, head knocked to one side, eyes screwed nearly shut, teeth showing.
```

`ailing` (the sick face; the owner, 2026-12-12: "Sick prompt looks more like 'weak' state.", so the sickness is made plainer):

```
The same painting, same sitter, same clothes, same crop, light and background. Only the face and the set of the head change: poisoned and about to be sick. The skin of the face has a sickly grey-green cast, with sweat on the brow. Cheeks puffed out, lips pressed tight together, brow knotted, eyes half shut and watering, head drawn back a little and tilted. The sickness is plain to see even when the picture is shown very small.
```

`weak` (the earlier sick prompt, which reads as weak; a face already made with it is this one. Shown under the Weakened condition of `design/gdd/conditions.md`, a Vertical Slice condition):

```
The same painting, same sitter, same clothes, same crop, light and background. Only the face and the set of the head change: weak and drained, pale and sweating, eyes heavy and dull, mouth slack, head sagging a little.
```

`addled`:

```
The same painting, same sitter, same clothes, same crop, light and background. Only the face and the set of the head change: dazed, eyes wide and unfocused and looking past us, brows raised, mouth a little open.
```

`asleep` (the owner, 2026-12-12: "You can use the regular slack as sleeping faces." A slack
face already made without a black eye is this one; shown under the Asleep condition of
`design/gdd/conditions.md`, a Vertical Slice condition):

```
The same painting, same sitter, same clothes, same crop, light and background. Only the face and the set of the head change: asleep, eyes closed, head fallen forward and to one side, face slack and unhurt.
```

`down` (the owner, 2026-12-12: "Needs a black eye", then "The beaten unconscious edit needs more bruise, perhaps a bit of cut and a drop of blood on the mouth", then "Noo, I meant heavily bruised and knocked out"). One prompt, whichever picture of the hero is attached:

```
The same painting, same sitter, same clothes, same crop, light and background. Only the face and the set of the head change: the sitter is knocked out cold and heavily bruised. Eyes closed, mouth slack, head fallen forward and to one side. One eye is swollen shut and black, with dark purple-brown bruising over the cheekbone and along the jaw. A small split cut on the brow, and a split lip with one drop of blood at the corner of the mouth. Unconscious: not awake, not grimacing, not in pain. The bruising is plain to see even when the picture is shown very small.
```

We name the eight files `rest`, `acting`, `hurt`, `ailing`, `weak`, `addled`, `asleep` and `down`.

The plate today has one picture for every condition of the body (`ailing`) and one for every
condition of the mind (`addled`): `design/gdd/hud.md`, rule 11, and `design/gdd/conditions.md`,
rule 22. `weak` and `asleep` are two more that the owner's pictures gave us. Showing them under
Weakened and Asleep is a small change to those two rules, to be made after the design gate,
when those two Vertical Slice conditions come in.

## The four idle prompts for the resting portrait

The owner, 2026-12-12: "The base faces need very slight variation for \"idling\". MM6 has this
as well". So a plate at rest blinks and glances now and then (`design/gdd/hud.md`, ruling R82).
Each prompt goes in a new chat with the hero's `rest` picture attached. Four prompts, used once
for each hero. The variant must sit exactly over the resting picture, so each prompt says so.
If one comes back a little shifted it is still usable: only the eyes are taken from it and laid
over the resting picture.

`rest_left`:

```
The same painting, same sitter, same clothes, same crop, light and background. Only the eyes change: the sitter glances sideways towards the left-hand edge of the picture, as we look at it. The head, the mouth and everything else stay exactly where they are, so that this picture lines up with the first when one is laid over the other.
```

`rest_right`:

```
The same painting, same sitter, same clothes, same crop, light and background. Only the eyes change: the sitter glances sideways towards the right-hand edge of the picture, as we look at it. The head, the mouth and everything else stay exactly where they are, so that this picture lines up with the first when one is laid over the other.
```

`rest_blink`:

```
The same painting, same sitter, same clothes, same crop, light and background. Only the eyes change: the eyelids are closed, caught in the middle of a blink. The face stays calm and awake, not asleep. The head, the mouth and everything else stay exactly where they are, so that this picture lines up with the first when one is laid over the other.
```

`rest_shift`:

```
The same painting, same sitter, same clothes, same crop, light and background. Only the face changes, and only a very little: the sitter draws a slow breath, brows lifted a touch, lips pressed a little closer together. The head and everything else stay exactly where they are, so that this picture lines up with the first when one is laid over the other.
```

## What came back (2026-12-12)

Thirty-three pictures, kept in `design/art/reference/generated/`: for each of the four heroes
`rest`, `acting`, `hurt`, `weak`, `addled`, `asleep`, `battered` and `down`, and one gravestone.
`design/art/reference/generated/sheets/` shows them cut to the plate's picture, at the size a
plate has on a 1080p screen and at three times that; `tools/art/portrait_sheet.py` draws the
sheets from the cuts in `portrait-crops.json`.

- Every face can be told from the others at plate size, for all four heroes.
- `battered` is the first bruised picture: bruised, but awake and upright. It is not the
  knocked-out face, so it was kept under its own name. Proposed use, which the owner has not
  seen: the resting face of a hero in the lowest band of health (ruling R82, part f).
- `down` is the sleeping picture with the bruises added. It reads as knocked out, and apart
  from `asleep`, at plate size.
- `ailing`, the plainly sick face, was not among these thirty-three. The picture that the first
  sick prompt gave is `weak`. The four `ailing` faces came later the same day (see "The idle
  pictures and the sick faces" at the end).
- Clothes drift between a hero's pictures (the colour of Aldith's coat and the side her strap
  is on; the fastening of Corm's jerkin). All of it falls outside the plate's cut. Wenna's and
  Tobin's pictures hold their clothes best: they were made with the short edit prompts.
- The gravestone is not on a fuchsia ground and needs none: a plate shows it as a whole
  picture. The design has no dead state yet (a hero who is knocked down gets up or is brought
  back at a shrine), so the picture has no use until the owner wants death in the game.

## 1. Aldith, the Warden

Shape: tall (1024 by 1536).

```
An oil portrait on an oak panel, in the manner of a Flemish panel painting of about 1530. Head and shoulders of a sturdy woman of about forty, three-quarter view, turned slightly to our left, looking calmly at us. She wears a close white linen coif tied under the chin, which makes her head a smooth round shape, and a heavy quilted wool mantle with a high collar, which makes her shoulders wide and square. A worn leather shield strap crosses her chest. Plain dark green-brown background. Soft, even light from the upper left. Muted colours: ochre, brown leather, undyed wool, dull brass. Fine cracks in the old varnish. An invented person, not a likeness of anyone real. No lettering, no signature, no frame, no border.
```

To mend it (new chat, attach the picture, paste one of these):

```
The attached picture should look like an oil portrait on an oak panel from about 1530. Paint the same picture again, the same sitter, clothes, pose and crop, but less sharp and less modern: softer edges, duller colours, older cracked varnish, like a real panel painting in a museum. Not an illustration, not a photograph. No lettering, no signature, no frame, no border.
```

```
The attached picture is an oil portrait on an oak panel. Paint the same picture again, the same sitter, clothes, light and colours, but show head and shoulders only, with a little plain dark green-brown background above the head and at both sides. No lettering, no signature, no frame, no border.
```

## 2. Corm, the Hewer

Shape: tall (1024 by 1536).

```
An oil portrait on an oak panel, in the manner of a South German panel painting of about 1530. Head and shoulders of a big, heavy man of about thirty-five, three-quarter view, turned slightly to our right, looking at us with a level, patient stare. His head is cropped close and he has a thick short beard and a heavy neck. He wears a thick leather jerkin with one large leather shoulder guard, so one shoulder stands higher and broader than the other and his outline slopes like a bull's. Plain dark green-brown background. Soft, even light from the upper left. Muted colours: ochre, brown leather, undyed wool, dull brass. Fine cracks in the old varnish. An invented person, not a likeness of anyone real. No lettering, no signature, no frame, no border.
```

To mend it (new chat, attach the picture, paste):

```
The attached picture is an oil portrait on an oak panel in the manner of a sixteenth-century Northern European panel painting. Paint the same picture again, the same sitter, clothes and pose, with these changes: a plain dark green-brown background, soft even light from the upper left, head and shoulders only with a little background above the head, muted colours (ochre, brown leather, undyed wool, dull brass), fine cracks in the old varnish. Keep his cropped head, his beard and the one high shoulder guard. No lettering, no signature, no frame, no border.
```

## 3. Wenna, the Outrider

Shape: tall (1024 by 1536).

```
An oil portrait on an oak panel, in the manner of a North Italian panel painting of about 1550. Head and shoulders of a lean, weathered young woman of about twenty-five, three-quarter view, turned slightly to our left, glancing sideways at us, alert. She wears a wide-brimmed felt hat tilted to one side, so the brim is the widest thing in the picture, and a thick braid of hair falls forward over one shoulder. A light leather jerkin laced at the neck, a wool scarf. Plain dark green-brown background. Soft, even light from the upper left. Muted colours: ochre, brown leather, undyed wool, dull brass. Fine cracks in the old varnish. An invented person, not a likeness of anyone real. No lettering, no signature, no frame, no border.
```

To mend it (new chat, attach the picture, paste):

```
The attached picture is an oil portrait on an oak panel in the manner of a sixteenth-century Northern European panel painting. Paint the same picture again, the same sitter, clothes and pose, with these changes: a plain dark green-brown background, soft even light from the upper left, head and shoulders only with a little background above the head, muted colours (ochre, brown leather, undyed wool, dull brass), fine cracks in the old varnish. Keep her wide-brimmed hat with the whole brim inside the picture, and her braid. No lettering, no signature, no frame, no border.
```

## 4. Tobin, the Scrivener

Shape: tall (1024 by 1536).

```
An oil portrait on an oak panel, in the manner of a South German panel painting of about 1500. Head and shoulders of a slight, thoughtful young man of about twenty, three-quarter view, turned slightly to our right, looking at us with tired, clever eyes. He wears a deep wool hood pulled up over his head, rising to a soft point, so his outline is a narrow peak. A goose quill is tucked into the hood's edge by his temple and the strap of a leather satchel crosses his narrow shoulders. Plain dark green-brown background. Soft, even light from the upper left. Muted colours: ochre, brown leather, undyed wool, dull brass. Fine cracks in the old varnish. An invented person, not a likeness of anyone real. No lettering, no signature, no frame, no border.
```

To mend it (new chat, attach the picture, paste):

```
The attached picture is an oil portrait on an oak panel in the manner of a sixteenth-century Northern European panel painting. Paint the same picture again, the same sitter, clothes and pose, with these changes: a plain dark green-brown background, soft even light from the upper left, head and shoulders only with a little background above the head, muted colours (ochre, brown leather, undyed wool, dull brass), fine cracks in the old varnish. Keep his pointed hood and the quill, with the face clearly lit inside the hood. No lettering, no signature, no frame, no border.
```

## 5. The Needlejaw (the smallest creature)

Shape: wide (1536 by 1024).

```
A creature design sheet for a fantasy game, painted in soft gouache with slightly blurred edges. One creature, shown twice on the same sheet: on the left from the front and a little to one side, on the right in plain side view. It is a wild animal as high as a man's knee: a compact, low, scaly body on four short legs, with one thing made far too big for it: a long, narrow jaw full of needle teeth, as long as the rest of its head and neck together. Scales mottled in moss green, lichen grey and bark brown, uneven from one side to the other, with a little lichen growing along its back. Simple, solid forms that could be modelled crudely and still be recognised. A believable animal, not a cartoon and not cute. Flat, even light. Plain pale grey background. No text, no labels, no arrows, no border.
```

To mend it (new chat, attach the picture, paste):

```
The attached picture is a creature design sheet for a fantasy game, in soft gouache on a plain pale grey background, showing one creature from the front and from the side. Paint the same sheet again, the same creature in the same two views, with these changes: simpler and heavier, with fewer spikes and details, bigger plain shapes and duller colours. Keep the long needle jaw as its one big feature. Flat, even light. Plain pale grey background. No text, no labels, no arrows, no border.
```

## 6. The Hedge-slinger (the one that throws)

Shape: wide (1536 by 1024).

```
A creature design sheet for a fantasy game, painted in soft gouache with slightly blurred edges. One figure, shown twice on the same sheet: on the left from the front and a little to one side, on the right in plain side view. It is a squat, upright sentry about as tall as a short man, wrapped from head to foot in bound rags and quilted cloth, its face hidden in a squared rag hood. Its outline is straight-edged and boxy: a flat wicker frame on its back, a square satchel of stones at its hip. One long arm holds a leather sling hanging ready. Colours pale and scraped: mortar white, dusty ochre, a little dull grey metal. Nothing grows on it. Simple, solid forms that could be modelled crudely and still be recognised. Not a cartoon. Flat, even light. Plain pale grey background. No text, no labels, no arrows, no border.
```

To mend it (new chat, attach the picture, paste):

```
The attached picture is a creature design sheet for a fantasy game, in soft gouache on a plain pale grey background, showing one creature from the front and from the side. Paint the same sheet again, the same creature in the same two views, with these changes: simpler and squarer, with straighter edges and plainer cloth, no ornaments, no skulls, no spikes. Keep the long sling arm as its one big feature. Flat, even light. Plain pale grey background. No text, no labels, no arrows, no border.
```

## 7. The Mossback (the heavy one)

Shape: wide (1536 by 1024).

```
A creature design sheet for a fantasy game, painted in soft gouache with slightly blurred edges. One creature, shown twice on the same sheet: on the left from the front and a little to one side, on the right in plain side view. It is a slow, heavy wild beast as tall as a tall man at the top of its humped back, and twice as wide as a man. Its back is a thick mound of moss with small ferns growing in it, as if it had slept for years. One thing is made far too big: a massive, blunt, bony brow like the end of a battering ram, which it swings low. Short thick legs, small eyes. Moss green, lichen grey and bark brown, uneven from one side to the other. A man's outline in plain grey stands beside it for size. Simple, solid forms that could be modelled crudely. Not a cartoon. Flat, even light. Plain pale grey background. No text, no labels, no arrows, no border.
```

To mend it (new chat, attach the picture, paste):

```
The attached picture is a creature design sheet for a fantasy game, in soft gouache on a plain pale grey background, showing one creature from the front and from the side. Paint the same sheet again, the same creature in the same two views, with these changes: simpler and heavier, with bigger plain shapes, no horns or spikes, and duller colours. Keep the huge blunt brow as its one big feature and the moss on its back. Flat, even light. Plain pale grey background. No text, no labels, no arrows, no border.
```

## 8. The Fordbeast (the one too strong to fight)

Shape: wide (1536 by 1024).

```
A creature design sheet for a fantasy game, painted in soft gouache with slightly blurred edges. One creature, shown twice on the same sheet: on the left from the front and a little to one side, on the right in plain side view. It is an enormous wild beast that blocks a road by standing in it: twice the height of a man and wider than a cart track, top-heavy, with vast shoulders and forelimbs like tree trunks, a small low head and a narrow rump. Its hide is caked in dried river mud that cracks into large plain plates, grey-brown with a little moss green in the creases. Very large, very plain shapes and almost no detail. A stone gatepost and a man's outline in plain grey stand beside it for size. It looks patient and immovable, not angry. Not a cartoon. Flat, even light. Plain pale grey background. No text, no labels, no arrows, no border.
```

To mend it (new chat, attach the picture, paste):

```
The attached picture is a creature design sheet for a fantasy game, in soft gouache on a plain pale grey background, showing one creature from the front and from the side. Paint the same sheet again, the same creature in the same two views, with these changes: bigger and plainer, with fewer details, larger flat areas of cracked mud, a smaller head and wider shoulders. It should look like a hillside that stood up. Flat, even light. Plain pale grey background. No text, no labels, no arrows, no border.
```

## 9. The first place: a wooded gorge in spring

Shape: wide (1536 by 1024).

```
A painted view of a narrow wooded gorge in spring, mid-morning, clear weather. We stand on a trodden ochre footpath at the edge of the drop. Ahead, an old bridge of pale grey stone crosses the gorge, half taken by moss, and beyond it a ruined round tower stands on the far cliff with trees growing out of its top. A river shows far below. New yellow-green leaves everywhere, moss deep green on old stone, scraped pale stone only on the bridge's walking surface. Thin grey-green haze thickens with distance and the far cliffs fade into it. Soft, diffuse light with no hard shadows; shade is cool grey-green and never black. Painted like a background painting for a fantasy game of the late 1990s: soft, a little blurred, simple crude forms, nothing sharp or glossy. No people, no creatures, no text, no border.
```

To mend it (new chat, attach the picture, paste):

```
The attached picture is a painted view of a wooded gorge with an old stone bridge and a ruined tower, for a fantasy game of the late 1990s. Paint the same view again, softer and plainer: less detail, duller greens, more grey-green haze in the distance, soft diffuse light with no sunbeams, no glow and no dramatic clouds. It should feel quiet and old, not epic. No people, no creatures, no text, no border.
```

## 10. The map board

Shape: square (1024 by 1024).

```
A flat, straight-on painting of one object, like a small oil painting of a still life seen from directly in front. The object is a blank sheet of old cream vellum, slightly cockled, nailed with four dark iron nails to a dark oak board with its four corners cut off at an angle. The board shows as a border about one tenth of the picture's width all round the sheet. Near the sheet's edge a single border line is ruled by hand in brown ink, and in the lower left corner a small eight-pointed compass rose is drawn in brown ink with its north point in dull red. The rest of the sheet is empty. Soft light from the upper left. The object fills most of the picture and sits on a perfectly flat, single-colour, pure fuchsia background (magenta, hex #FF00FF), with no shadow, no gradient and no texture on the background, and no fuchsia or pink anywhere in the object. No lettering, no numbers, no watermark.
```

To mend it (new chat, attach the picture, paste):

```
The attached picture shows a blank sheet of old cream vellum nailed with four iron nails to a dark oak board with cut corners. Paint the same object again, seen exactly from the front with no tilt and no perspective, the board's edges parallel to the picture's edges. Keep the vellum empty except one hand-ruled border line in brown ink and a small compass rose in the lower left corner with its north point in dull red. Soft light from the upper left. The background is perfectly flat, single-colour, pure fuchsia (magenta, hex #FF00FF), with no shadow, no gradient and no texture, and there is no fuchsia or pink in the object. No lettering, no numbers, no watermark.
```

## 11. The gravestone (one picture for all four heroes)

Asked for by the owner on 2026-12-12 ("Tombstone (dead) state portrait? Only needs one prompt").
It takes a portrait's place on a hero's plate. The design has no dead state today: a hero
falls Down and is raised (`design/gdd/heroes-and-party.md`). The picture is kept for a death
state if one is added, and until then it may stand on the plates when the whole party has
fallen. File name: `dead`.

Shape: tall (1024 by 1536), as the portraits.

```
An oil painting on an oak panel in the manner of a sixteenth-century Northern European panel painting, tall format. In place of a sitter stands a single small weathered headstone of grey stone with a rounded top, leaning a little to one side, set in rough grass and seen from the front. It fills the picture the way a head-and-shoulders portrait would, the rounded top of the stone where a head would be. The face of the stone is blank and worn: no inscription, with patches of lichen and moss and one crack. A few dry wild flowers lie at its foot. Plain dark green-brown background, as behind a portrait. Soft light from the upper left. Muted colours: grey stone, dull green, ochre, brown. Visible brushwork and fine cracks in the old varnish. No lettering, no numbers, no symbols, no cross, no skull, no signature, no frame, no border.
```

To mend it (new chat, attach the picture, paste):

```
The same painting, same headstone, same grass, same crop, light and background. Only one thing changes: the face of the stone is blank, with no letters, numbers or symbols of any kind, only worn stone, lichen and one crack.
```

## Left for a second batch

An enclosed place lit by a light the party carries (the owner ruled on 2026-12-12 that a torch
spell and lit spell-shots are in the game), brass key tiles for buttons, the hero plate's oak
board, and item pictures.

## Choices made here that the documents did not decide

- What each hero looks like beyond their calling: age, build, and the outline feature that
  tells them apart (Aldith's coif and square mantle, Corm's cropped head and one high shoulder,
  Wenna's wide hat brim and braid, Tobin's pointed hood). The art bible asks only that the four
  outlines differ and that no hero is told by a colour.
- What the four creatures look like beyond their size, family, stuff and one oversized
  attacking part: the Needlejaw's jaw, the Hedge-slinger's sling arm, the Mossback's brow, the
  Fordbeast's shoulders and forelimbs.
- The creature sheets sit on pale grey, not fuchsia: they are targets to model from and are
  not cut out, and a grey ground shows their colours truly.

## The idle pictures and the sick faces (2026-12-12)

Twenty more pictures came back in three lots: one glance for each hero, then a blink, a glance
the other way and a sick face for each, then the slight shift for each. All twenty are kept.

**A mistake of mine, put right.** The first four glances were first filed as `rest_right`. They
look towards the LEFT-hand edge of the picture as we look at it. Large cuts of the eyes and a
measurement of where the dark of each eye sits both say so, for all four heroes. They are now
`rest_left`, and the second lot of glances, which look right, are `rest_right`.

**How an idle picture is used.** Outside the eyes the paint texture of a repainted picture comes
out a little different everywhere (about 6 levels in 255 at the plate's size), which would make
the whole portrait shimmer if the pictures were swapped whole. So `tools/art/idle_patch.py`
keeps the resting picture and lays in only the places that truly differ. The pictures as they
came are in `design/art/reference/generated/as-received/`; the ones a plate shows are beside
the other faces.

| Picture | Lines up with `rest` | Share of the picture taken from the new one |
|---|---|---|
| `rest_left`, all four | Yes, no shift | 0.5% to 0.8%: the eyes |
| `rest_right`, all four | Yes, no shift | 0.5% to 1.1%: the eyes |
| `rest_blink`, all four | Yes (Corm's is one pixel to the side) | 0.5% to 1.1%: the eyelids |
| `rest_shift`, Corm and Wenna | Yes | 1.3% and 1.1%: brows and mouth |
| `rest_shift`, Aldith and Tobin | The head moved a little | 6.8% and 5.5%: most of the face |

Aldith's and Tobin's shift are over the tool's own warning line (6% and close to it). On the
sheet they read as a small nod and are kept. If either looks like a twitch in the game, that
one picture is made again with the same prompt.

**The sick faces.** `ailing` for all four: cheeks puffed, skin gone greenish, eyes watering. At
the plate's size each is told at once from `weak` (drawn and grey) and from `hurt` (a wince).
They are whole pictures with their own cuts in `portrait-crops.json`.

**What exists now for each hero:** `rest` with its four idle pictures, `acting`, `hurt`,
`ailing`, `addled`, `battered`, `down`, and the two faces for later conditions, `weak` and
`asleep`. Nothing more is wanted for the portraits of the first room.

`design/art/reference/generated/sheets/idle-preview.gif` shows the four plates idling for forty
seconds at the timing of `design/gdd/hud.md` rule 11a: a blink of 120 ms every 3 to 7 seconds,
a glance or the shift held 0.9 seconds every 8 to 20 seconds, each plate on its own count.
`tools/art/idle_preview.py` draws it.
