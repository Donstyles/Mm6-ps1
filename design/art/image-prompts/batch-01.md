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
2. For a hero's other five faces: new chat, attach the finished portrait, paste one of the
   five edit prompts below. One chat for each face.
3. To mend a picture that came out wrong: new chat, attach the picture, paste the mending
   prompt under its number.
4. Paste each picture back to us with its number (for example "2" or "2 hurt").
5. Do as many as you like, in order. The first ones matter most.

Fuchsia stands for "see-through": where a prompt asks for a fuchsia background, we cut it away.

What each picture is for:

| Number | Picture | Use |
|---|---|---|
| 1 to 4 | The four heroes, six faces each | The portraits in the hero plates at the bottom of the screen. They replace the four museum paintings that stand in today |
| 5 to 8 | The first four creatures | Targets to model from. Not used in the game as they are |
| 9 | The first place | A target for the look of the first region |
| 10 | The map board | Cut out and used as the map's board at the top right |

When they come back, the files are kept as `design/art/reference/generated/NN-short-name.png`.

## The five edit prompts for every portrait

Each in a new chat, with the finished portrait attached:

```
The attached picture is an oil portrait on an oak panel in the manner of a sixteenth-century Northern European panel painting. Paint this same picture again, keeping the same sitter, the same clothes and headwear, the same crop, the same dark background, the same soft light from the upper left, the same muted colours, brushwork and cracked varnish. Change only the face and the set of the head: in the middle of a hard effort, jaw set, eyes narrowed and fixed on something ahead, head lowered a little and pushed forward. No lettering, no signature, no frame, no border.
```

```
The attached picture is an oil portrait on an oak panel in the manner of a sixteenth-century Northern European panel painting. Paint this same picture again, keeping the same sitter, the same clothes and headwear, the same crop, the same dark background, the same soft light from the upper left, the same muted colours, brushwork and cracked varnish. Change only the face and the set of the head: just struck, wincing, head knocked to one side, eyes screwed nearly shut, teeth showing. No lettering, no signature, no frame, no border.
```

```
The attached picture is an oil portrait on an oak panel in the manner of a sixteenth-century Northern European panel painting. Paint this same picture again, keeping the same sitter, the same clothes and headwear, the same crop, the same dark background, the same soft light from the upper left, the same muted colours, brushwork and cracked varnish. Change only the face and the set of the head: sick, pale and sweating, eyes heavy and dull, mouth slack. No lettering, no signature, no frame, no border.
```

```
The attached picture is an oil portrait on an oak panel in the manner of a sixteenth-century Northern European panel painting. Paint this same picture again, keeping the same sitter, the same clothes and headwear, the same crop, the same dark background, the same soft light from the upper left, the same muted colours, brushwork and cracked varnish. Change only the face and the set of the head: dazed, eyes wide and unfocused and looking past us, brows raised, mouth a little open. No lettering, no signature, no frame, no border.
```

```
The attached picture is an oil portrait on an oak panel in the manner of a sixteenth-century Northern European panel painting. Paint this same picture again, keeping the same sitter, the same clothes and headwear, the same crop, the same dark background, the same soft light from the upper left, the same muted colours, brushwork and cracked varnish. Change only the face and the set of the head: knocked unconscious, eyes closed, head fallen forward and to one side, face slack, and a black eye on the eye nearer to us: the lid swollen shut, a dark purple-brown bruise round the whole eye socket and onto the cheekbone, yellowing at its edge, broad and dark enough to be seen plainly when the picture is shown very small. The bruise is painted soberly in the same old manner as the rest of the face. No blood, no cuts, no wounds. No lettering, no signature, no frame, no border.
```

The fallen face carries a black eye (the owner, 2026-12-12: "Needs a black eye"). If a fallen face was already made without one, this mends it, in a new chat with that picture attached:

```
The attached picture is an oil portrait on an oak panel in the manner of a sixteenth-century Northern European panel painting, showing an unconscious sitter with closed eyes and the head fallen to one side. Paint this same picture again, keeping everything as it is: the same sitter, the same pose and fallen head, the same clothes and headwear, the same crop, the same dark background, the same soft light from the upper left, the same muted colours, brushwork and cracked varnish. Change one thing only: give the sitter a black eye on the eye nearer to us: the lid swollen shut, a dark purple-brown bruise round the whole eye socket and onto the cheekbone, yellowing at its edge, broad and dark enough to be seen plainly when the picture is shown very small. The bruise is painted soberly in the same old manner as the rest of the face. No blood, no cuts, no wounds. No lettering, no signature, no frame, no border.
```

A fallen face made before the black eye was asked for is not thrown away: it is the sleeping face (the owner, 2026-12-12: "You can use the regular slack as sleeping faces."). It is shown when a hero carries the Asleep condition (`design/gdd/conditions.md`, a Vertical Slice condition). For a hero who has no such picture yet, this makes one, in a new chat with the finished portrait attached:

```
The attached picture is an oil portrait on an oak panel in the manner of a sixteenth-century Northern European panel painting. Paint this same picture again, keeping the same sitter, the same clothes and headwear, the same crop, the same dark background, the same soft light from the upper left, the same muted colours, brushwork and cracked varnish. Change only the face and the set of the head: asleep, eyes closed, head fallen forward and to one side, face slack and unhurt. No bruises, no wounds. No lettering, no signature, no frame, no border.
```

We name the seven files `rest`, `acting`, `hurt`, `ailing`, `addled`, `asleep` and `down`.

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
