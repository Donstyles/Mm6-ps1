# HUD

> **Status**: Approved
> **Author**: the owner and the studio's agents (authoring agent, 2026-12-12)
> **Last Updated**: 2026-12-12
> **Last Verified**: 2026-12-12
> **Implements Pillar**: Pillar 4, Free Feet, Four Committed Hands; Pillar 5, A 1999 Showpiece; secondarily Pillar 2, Danger Is the Only Gate
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) 2026-12-12. The check was run by the authoring agent against the pillars, as the design skill requires, and the concerns were accepted by the same agent on the owner's standing instruction to decide without asking; no separate reviewer has read this document and the owner has not seen it. Nothing was found that contradicts a pillar. Four concerns stand, and each is in Open Questions: (1) the whole document: the owner refused the first interface and then said of the second mock-up, on 2026-12-12, "map and compass looks bad. rest is really cool", so the made-thing look is the style meant; but no picture exists of this layout, whose boards stand closer together than the mock-up's, and the redrawn map is unseen; (2) rules 19 to 21: Pillar 4's reading rests on seven looks of one small shape being told apart from the corner of the eye, which only the combat room can show; (3) rule 10: no numbers on the plates departs from the party games this one looks back to; (4) rule 29: a permanent rise of an attribute, the reward Pillar 3 is built on, shows as one passing line.

## Summary

The HUD is four small oak boards at the foot of the picture, one for each
hero, and a few slips of vellum that come and go: no frame, no band, no
numbers, nothing in the middle. Each board shows a painted face, a glass
tube of health, and a brass shape that says by outline alone whether that
hero's hand is ready, winding up, held, spent, broken or barred, so that
four acts can be timed from the corner of the eye. Words have three fixed
places: what answers the player's own press, what the game says, and the
name and standing of the creature looked at.

> **Quick reference** — Layer: `Presentation` · Priority: `MVP` · Key deps: `Heroes and party, Hero actions, Conditions, Interface foundation`

## Overview

The HUD is everything drawn over the world while the party explores and
fights: the four heroes' plates at the foot of the picture, the few lines of
words the game says without stopping, the name and word of the creature the
player is looking at, and the place the map will hang. It is built only from
Interface foundation's kit, on that system's over-world layer, and it keeps
no figure of its own: every level, shape and word it shows is read from the
system that owns it at the moment it is shown.

Its first job is Pillar 4's. "Each hero's attack or spell is a separate,
committed, timeable act", and the player times four of them with their eyes
on the fight. The HUD makes each hero's hand readable from the corner of the
eye, by outline alone. Its second job is Pillar 5's: the picture is the
subject, and the HUD stays small, low and out of the middle.

What it owns:

- **Where every over-world piece sits**, and in which of Game flow's modes
  it shows.
- **The hero plate**: what it holds and how each thing on it behaves.
- **The action shape**, a piece this document adds to the kit.
- **The places for words**: the say line, the message lines and the read.
- **The aim mark**, the corner keys, and the corner kept for the map.
- **What the HUD never shows.**

What it does not own:

- **The pieces themselves and how they are made** (29 Interface foundation;
  the art bible, Section 7 and its amendment of 2026-12-12).
- **Any figure it shows**: health and mana (7), hands and who is up (8),
  blows (9), conditions and faces (10), the read (13).
- **What is seen and heard in the world** when a blow lands, and the marks
  at the edge of the picture that say where it came from (31 Combat
  presentation and feedback).
- **What the map shows** (33 Map), **what a prompt says** (5 Interaction),
  and **every screen that stops the world** (32 to 35).
- **The exact drawing of each plate**: `design/ux/hud.md`, written by
  `/ux-design` from this document, and then the art.

**How the owner's rulings bear on it.** The layout is the owner's, of
2026-12-08: "The fixed view port is not modern. We will do the 4 hero
portraits with health bars on the bottom. Map most likely in the top right.
Some nice trims and buttons. No full opaque bands". The look is bound by the
verdict of 2026-12-12: "i dont like the UI. its not beaitiful and diagetic.
doesnt fit the game world. font too pixelated." Every piece here is therefore
a made thing in the world's own materials, with smooth lettering, as
Interface foundation and the art bible now say. The owner has been sent two
pictures of this HUD, one with the party on a single oak rail and one with
four separate boards, and has answered neither.

**Decided here with no question to the owner**, on the standing instruction
to decide and write it down. Each is open to being overruled, and each is in
Open Questions.

- **Four separate boards, standing together**, and no rail. The four are
  drawn close at bottom centre and take less than half the screen's width.
- **No numbers on the HUD.** Health and mana are levels in glass. The
  numbers are on the hero sheet.
- **A hero with no mana has no second tube.** Heroes and party asked for an
  empty one; the mock-up showed that it reads as something broken.
- **Words have three places**: what the game says, at the top left; the
  creature looked at, at the top centre; and what the player's own press
  met, directly above the party.
- **An aim mark only when a press would aim.** The middle of the picture is
  otherwise empty.
- **The two act glyphs are on the plate of the hero who is up, and on no
  other.** Every plate carries its own pick key where one is bound.
- **The map's corner is kept and is empty** until 33 Map exists.
- **The HUD is put away whenever the world is being staged**, and under a
  sheet. Under a panel only the plates stay, and in a staged mode whose
  owner asks for them: today the combat room's stand-in Defeat, while the
  party's fall is watched (rule 7).
- **Nothing reddens, darkens or frames the picture** when the party is hurt.

## Player Fantasy

The feeling is **four hands at the edge of my eye**.

The moment: the Mossback has lowered its shoulder. The player is watching
that shoulder and nothing else. At the foot of the picture, without looking
down, they know three things. Corm's brass is a hair from full: his hew is
about to land. Wenna's seat is empty with one stud left: she is nearly
back. Tobin has a strap across his: dazed, out of it. The player steps
left, the charge goes by, and Corm's blow goes in. Nothing on the HUD was
read. All of it was seen.

That is Pillar 4 from the player's seat: "each hero's attack or spell is a
separate, committed, timeable act". Timing four acts is only possible if
four states can be taken in at once, and the art bible's own line for the
hero row is the test: "ours is a row of four hands, not four faces with
meters".

The second moment is its opposite. The party comes over the lip of the
terrace and the valley opens. There are four small boards at the foot of
the picture and nothing else on the screen: no compass, no marker, no bar
across the top, no ring in the middle. Pillar 5 asks for "a 1999 showpiece"
and the owner asked for the picture: "The fixed view port is not modern."
The HUD's part in a showpiece is to stay out of it.

The third is the smallest. Something stands in the ford. The player looks
at it, and at the top of the picture, on a slip of vellum the size of a
luggage tag, are its name and two words. They look away and the slip is
gone. Pillar 2's "must read as too strong before it is fought" arrives as
one line and leaves.

What this asks of the design:

- Every state of a hero's hand has its own outline, readable at the size of
  a thumbnail and without colour.
- The heroes stand together, so that four states are one glance.
- Nothing sits in the middle of the picture unless the player is aiming.
- Words come only when something has happened, and go by themselves.
- A change shows in the frame it happens. A HUD that lags the fight by a
  tenth of a second teaches the wrong count.
- The pieces look like things the party might carry: oak, brass, glass,
  vellum. They are small paintings, not a control panel.

## Detailed Design

### Core Rules

Sizes are in Interface foundation's units; at 1080 lines a unit is 3 screen
pixels. Every size is a *starting figure* for the UX spec and the art to
move inside the limits the rules give. "Lasting" means a piece that shows
whenever the HUD is whole. "Passing" means a piece that shows for a time
and goes.

#### What the HUD is

**1. One layer, and only the kit's pieces.** The HUD is everything drawn on
Interface foundation's over-world layer. It is built only from that
system's kit. Where the kit lacked a piece, this document adds it to the
kit (rules 13 and 19), so nothing here is a one-off.

**2. It keeps no figure of its own.** Every level, shape and word is read
from the system that owns it when the frame is drawn: health and mana from
Heroes and party, hands and who is up from Hero actions, conditions and
faces from Conditions, the read from Creature roster and threat reading.
The HUD copies none of them and smooths none of them. A tube shows the
level now, not a level on its way there.

What the HUD does keep is small and is its own: a few short timers for the
things rules 11, 13, 16, 17, 24 and 28 show for a moment.

**3. A change shows in the frame it is announced.** The HUD is drawn after
every system has made its announcements for the frame. A change announced
in a frame is in that frame's picture.

Why: Pillar 4. A plate that runs one frame behind the hand teaches the
player a count that is one frame wrong.

#### Where things are

**4. The pieces and their places.** Every piece is anchored to an edge or a
corner of Interface foundation's edge frame, `edge_margin` in, or to
another HUD piece. None is placed against screen pixels.

| Piece | Kind | Where | Size | Shows |
|---|---|---|---|---|
| The four hero plates | Lasting | The foot of the frame, centred, in one row | Each `plate_w` by `plate_h`, 74 by 76, `plate_gap`, 6, apart | Always (rule 8) |
| The yoke | Lasting | Standing on the upper edge of the plate of the hero who is up, flush with the plate's right edge, over the action shape (rule 9a) | 3 × `glyph_size`, 36, by `yoke_h`, 12: two glyphs with the brass hand between | While a hero is up (rule 23) |
| The shield sign | Passing | In the yoke's place on a covering hero's plate, centred over the seat (rule 9a) | 12 by 12 | While that hero covers (rule 25) |
| The say line | Passing | Centred over the row. Its lower edge is `yoke_h` + `say_gap`, 14, above the row's upper edge, whether or not a yoke shows | Up to `say_w_max`, 300, wide | Rule 28 |
| The read | Passing | The head of the frame, centred | Up to `read_w_max`, 200, wide | Rule 30 |
| The messages | Passing | The upper left corner, stacked downward | Up to `msg_w_max`, 200, wide and `msg_stack_max`, 120, tall | Rule 29 |
| The map corner | Lasting, when 33 Map exists | The upper right corner | `map_slot`, 72, square | Rule 33 |
| The corner keys | Lasting | The two lower corners | Each key tile `min_target`, 16, square, on a tag of 28 by 18 | Rule 34 |
| The aim mark | Passing | The exact middle of the picture | `aim_size`, 6 | Rule 32 |
| The edge marks | Passing | The left and right edges of the frame, in a run from 140 below its head to 44 above its foot | Up to 24 by 8 each; at most 4 at once | For 0.6 s after a blow lands on a hero, while the HUD is whole. They are 31 Combat presentation and feedback's (its rule 29), given a place here under rule 36 |

On a 16:9 screen the edge frame is 640 by 360. The row is then 314 wide,
from 163 to 477, and its upper edge is 276 down from the top.
`prototypes/interface-mockup/shots/1b_hud_plaques.jpg` is the nearest
picture of it, with the boards further apart than this rule puts them.

**5. Lasting pieces keep to the foot and the corners.** This is the owner's
"No full opaque bands", and Interface foundation's rule 10: over a world
that is running, no piece spans the width or the height of the edge frame.
The HUD holds itself tighter than that.

- The four plates are four separate boards. There is no rail, shelf or strip
  joining them, and the world is seen between them.
- The row is at most `row_share_max`, one half, of the edge frame's width
  (formula 1). Today it is 49%.
- The plates stand together. The art bible's Section 9 asks that "the four
  plates stand together at bottom centre", and Player Fantasy needs four
  states in one glance.
- No lasting piece stands anywhere but the foot of the frame and its four
  corners.

Why four boards and not the mock-up's rail: the rail was one board two
thirds of the screen wide. It kept the letter of "no bands" and not, in the
authoring agent's reading, the meaning. This is a decision made without the
owner and is in Open Questions.

**6. The clear middle.** A box `clear_w` by `clear_h`, 240 by 96, centred on
the picture, holds nothing but the aim mark. No plate, word, key or mark
stands in it, lasting or passing.

Two cases break it and are accepted: with the reading face at Large or
Largest, a reason or a prompt that needs two lines lifts the say line into
the box by 6 or 18 units for as long as it shows (formula 7); and at
Largest, a single message taller than `msg_stack_max` is shown whole
(formula 8) and may reach into the box's upper left. The player who chose
the larger lettering chose words over picture. Such a message, ending as
low as 156, also reaches under the head of the left edge's run of marks,
which begins at 140: a mark that falls there is drawn over the slip for
its 0.6 s (ruling R95).

**7. What shows in which mode.** The HUD follows Game flow's level and the
form of the screen on top. It never asks which mode by name.

The rows are read in order and the first that holds decides, so every
pairing of level, screen on top and base mode has one answer.

| Order | The game is | Shown |
|---|---|---|
| 1 | In a base mode other than Exploring, whatever the level or the screen | Nothing |
| 2 | Staged, whatever is on top | Nothing. A staged picture is shown whole. The one exception is a mode whose owner asks for the plates (below): then the four plates only, as in row 4 |
| 3 | Under a sheet | Nothing (Interface foundation, rule 23) |
| 4 | Under a panel or a notice (a notice is a small panel, Interface foundation rule 24) | The four plates only, drawn from what the systems say now, with the HUD's own timers dropped. A panel stands clear of them (Interface foundation, rule 10) |
| 5 | Stopped, with no screen on top | The four plates only, as in row 4 |
| 6 | Running, with no screen open | The whole HUD, each piece by its own rule |

- Pieces are put away and brought back in one frame, with no arriving
  motion. They are the same things in the same places.
- Under a panel the plates are a picture and nothing more. They take no
  clicks, and nothing on them moves (rule 37).
- The say line's reason and the read are dropped when the HUD stops being
  whole. Messages are Interface foundation's: they are hidden under a
  screen and shown after it closes (its rule 25).
- A mode's owner may ask for the plates to be shown in a staged mode. One
  asks today: Game flow's stand-in Defeat asks for them in its Watching
  phase (Game flow, rule 11b; ruling R74). So the four Down plates stay in
  view for the whole of `party_down_hold`, 1.5 s, as the visible equal of
  the fall cue. Nothing else asks. To ask is for the phase's row in Game
  flow to state `plates` true (Game flow, rule 2a); the HUD reads that one
  flag for the mode on top and names no mode (ADR-0011 Decision 7).

#### The hero plate

**8. Four plates, in slot order, that never move.** Plate 1 is the leftmost
and belongs to the hero in slot 1; plate 4 is the rightmost. A plate is
never removed, re-ordered, resized or moved, whatever happens to its hero.
A hero who is Down keeps a plate in the same place (rule 18).

**9. What a plate holds.** Each plate is one oak board with:

| Part | Place on the board | Size | Rule |
|---|---|---|---|
| The name strip, with the pick key at its left end | Across the head | 8 high | 10, 26 |
| The portrait, in its frame | Left, under the name strip | A picture of about 4 by 5, 38 by 47, in a frame 2 thick | 11 |
| The action shape, in its seat | Right, beside the portrait | The seat 26 by 34 | 19 to 22 |
| The marks row | Right, under the seat | Two marks of `mark_size`, 12, and the tally | 27 |
| The health tube | Across the foot | 70 long, 5 thick | 12, 13 |
| The mana tube | Under the health tube | 70 long, 5 thick | 14 |

The four plates have one layout. The action shape is the largest thing on a
plate after the portrait, as the art bible asks (Section 9, "the
action-state shape leads").

**9a. The plate's layout.** Every part has this place on the 74 by 76
board. x runs from the board's left edge and y down from its upper edge, in
units; "2–44" means from 2 up to 44. A part set on or in another (the key
and the lettering on the strip, the picture in its frame, the lozenge, studs,
collar and strap in the seat, the staple and the cleat on the upper edge) lies
wholly within it. No other two parts overlap; parts that touch share an
edge.

| Part | x | y | Size |
|---|---|---|---|
| The upper edge, where the bites are broken out (rule 15) | 0–74 | 0–3 | Each bite 6 wide and 3 deep, at x 4–10 and 16–22; the staple spans 10–16 |
| The cleat, with motion off (rule 17) | 24–38 | 0–3 | 14 by 3 |
| The name strip | 2–72 | 3–11 | 70 by 8 |
| The pick key, on the strip's left end | 2–10 | 3–11 | 8 by 8 |
| The name's lettering | 11–71 | 3–11 | 60 wide |
| The portrait's frame | 2–44 | 12–63 | 42 by 51 |
| The portrait's picture | 4–42 | 14–61 | 38 by 47 |
| The seat | 46–72 | 12–46 | 26 by 34 |
| The lozenge, centred in the seat | 48–70 | 14–44 | 22 by 30 |
| The studs and the collar's pieces | The seat's four corners, outside the lozenge's outline | | 3 each |
| The strap, while barred (rule 22); the one part drawn over others in its seat | 46–72 | 26–32 | 26 by 6, across the seat's middle |
| The first mark | 46–58 | 48–60 | 12 by 12 |
| The second mark | 58–70 | 48–60 | 12 by 12 |
| The tally | 70–72 | 48–60 | 2 by 12, a brass bar |
| The health tube | 2–72 | 64–69 | 70 by 5 |
| The mana tube, or plain oak | 2–72 | 70–75 | 70 by 5 |
| Off the board: the yoke | 38–74 | −12–0 | 36 by 12, standing on the upper edge |
| Off the board: the shield sign | 53–65 | −12–0 | 12 by 12 |

The sums. Across: margin 2, frame 42, gap 2, seat 26, margin 2 = 74.
Down: edge 3, strip 8, gap 1, frame 51, gap 1, tube 5, gap 1, tube 5,
margin 1 = 76. The marks row: 12 + 12 + 2 = 26, the seat's width; it ends
at y 60, above the portrait frame's foot at 63. The yoke's left edge, 38,
is right of the last bite's, 22, so no bite is ever under the yoke, and
the yoke never leaves the plate. Tuning Knobs checks these sums when the
data is loaded.

To make the parts fit, the picture was cut from 48 high to 47, the marks
sit edge to edge with no gap, and the tally is a narrow bar (Open
Questions).

**10. Names, and no numbers.** The name strip is bright brass with the
hero's name cut in the reading face's small capitals. Heroes and party
allows a name of 14 characters (`hero_name_max`). The strip holds about
twelve beside a pick key, so a long name in wide letters may not fit. A
name too long for the strip ends in the ellipsis mark; the hero sheet shows
it whole.

The HUD shows no number: no health, no mana, no harm, no seconds. Levels
are levels and clocks are steps. Every number is on the hero sheet, within
one press.

Why: a number is read, and Player Fantasy asks that the plates be seen.
The party games this one looks back to put numbers beside the faces, and
some players will want them. That choice is in Open Questions.

**11. The portrait.** A portrait is a painting in a jointed frame with
chamfered corners, never an oval and never in a gold rim (the art bible's
fence). It changes only by swapping one whole painted picture for another.
Each hero has eleven pictures: the four of Heroes and party (rest, acting,
hurt, down), the two of Conditions (ailing, addled), the four idle variants
of the rest picture (rule 11a) and `battered` (row 5, proposed). The first
whose condition holds is shown:

| Order | Picture | When |
|---|---|---|
| 1 | Down | The hero is Down |
| 2 | Hurt | For `hurt_face_time`, 0.4 s, after the hero loses health, and for `plate_reel_time` after a stagger |
| 3 | Acting | The hero's hand is Winding up or Holding |
| 4 | Ailing or addled | Conditions says so (its rule 22) |
| 5 | Battered | The hero is in the Grave band (Heroes and party, rule 11). *Proposed by the coordinating agent in ruling R82 (f); the owner has not yet seen it and may strike it* |
| 6 | Rest | Otherwise |
| 7 | An idle variant | In place of rest, now and then, by rule 11a. It is always the lowest |

This is the weighing Conditions left to the HUD. A band does not choose a
picture, except in the proposed row 5. Heroes and party already carries
the proposal (its Visual/Audio Requirements name `battered` beside the
plate for Grave; ruling R82, part f). If the owner strikes row 5, both
documents go back to "Grave is shown by the plate" and each hero has ten
pictures.

`battered` is the same sitter as the rest picture, awake, with a black eye,
a cut brow and a split lip. It has no idle variants.

**11a. Idle faces.** The owner, 2026-12-12: "The base faces need very
slight variation for "idling". MM6 has this as well" (ruling R82).

- The rest picture has four **idle variants**. Each differs from it very
  slightly and lines up with it exactly: `rest_left` and `rest_right` (the
  eyes glance to one side), `rest_blink` (the eyelids closed) and
  `rest_shift` (a very slight change of the face).
- While a plate shows the rest picture and nothing else asks for a picture,
  it shows an idle variant now and then (formula 10):
  - a **blink**: `rest_blink`, held for `idle_blink_time`, 0.12 s, after a
    gap of between `idle_blink_gap_min`, 3 s, and `idle_blink_gap_max`,
    7 s;
  - a **glance**: one of `rest_left`, `rest_right` and `rest_shift`, each as
    likely, held for `idle_glance_time`, 0.9 s, after a gap of between
    `idle_glance_gap_min`, 8 s, and `idle_glance_gap_max`, 20 s.
- A blink never falls inside a glance. A blink that comes due while a
  glance shows waits, and shows from the frame the glance ends. A glance
  that comes due while a blink shows waits in the same way. Each next gap is
  counted from the end of its own variant.
- Each plate keeps its own seeded generator for the gaps. It is seeded with
  the hero's slot, 1 to 4, when the HUD is made, and is never seeded again.
  So the four plates do not keep time together, and a test with a given
  seed sees the same sequence every run.
- The time is counted on Game flow's interface clock, as the HUD's other
  timers are (rule 37). Like them it is dropped when the HUD is put away or
  shows the plates only (States 1); there a plate shows the rest picture
  itself.
- Any other picture (acting, hurt, a condition's face, down, battered)
  takes the plate at once, in the frame it is asked for, whatever idle
  variant is showing. Idle timing starts afresh, with new gaps drawn, when
  the rest picture returns.
- With the interface motion option off, no idle variant is shown. The rest
  picture stands.
- Idle variants carry no information and no sound. Nothing may be read from
  them, and no other system asks for one.

**12. The health tube.** Health is a level of madder in a glass tube lying
flat, with round caps and a drop for its sign. The level is the hero's
health as a share of the limit, measured in whole screen pixels along the
tube (formula 2).

- A Standing hero's tube is never drawn empty, and a tube is drawn full only
  when health is at its limit. One pixel is kept back at each end for that.
- The level changes in the frame "health changed" or "stat changed" for
  `max_health` is announced. It does not slide.
- The tube's length never changes. A hero with a higher limit has the same
  tube.

**13. The tide mark.** This document adds one part to the kit's Bar: a
**tide mark**, a thin brass rider on the tube's rail.

- When a hero loses health, the rider stays at the level the tube showed
  before the loss, for `tide_time`, 0.8 s, and then is gone in one frame.
  The length between the rider and the level is what the blow took.
- A further loss while the rider is showing leaves the rider where it is and
  starts its time again, so a run of blows shows as one loss.
- A gain of health shows no rider.

This is the art bible's "a notch" for a hit on a hero. It is how a blow's
size is read with no number on the screen.

**14. The mana tube.** Mana is a level of woad in a second tube with
pointed caps and a star for its sign, so the two are told apart by end
shape and sign and not by colour alone. It obeys formula 2 and shows no
tide mark.

A hero whose mana limit is 0 has no mana tube. The board is plain oak where
the tube would lie, and the plate keeps its size. If the limit later rises
above 0 the tube is there from that frame.

Why: Heroes and party asked for an empty tube "marked as unavailable, so
the four plates keep one layout". The mock-up drew that and it read as
something broken (its README, finding 3). The plates keep one layout
without it, because nothing else moves into the room. Heroes and party's
row is marked.

**15. The band, on the board.** A hero's health band is shown by the
outline of the board itself, so it is seen as a change of silhouette
against the world:

| Band | The board |
|---|---|
| Whole | Its upper edge is unbroken |
| Hurt | One bite is broken out of the upper edge |
| Grave | Two bites are broken out, and an iron staple holds the split between them |
| Down | Rule 18 |

- The bites are over the portrait, never under the yoke (their places are
  in rule 9a).
- The board changes in the frame "band changed" is announced, and changes
  back when the band does.
- The cue on entering Hurt or Grave is 31's to define.

Why not on the action shape: the art bible's "harmed is notched" is used
twice by the documents this one serves. Hero actions gives the notch to a
broken act, and Heroes and party gives it to a hurt hero. Here the action
shape's notch is the hand's (rule 21) and the board's bite is the body's.

**16. A blow on a hero.** When a strike lands on a hero, that hero's plate
shows it in the same frame, and no other plate does:

- the tube drops and the tide mark stands (rules 12 and 13);
- the portrait shows the hurt picture for `hurt_face_time`;
- the whole plate takes a **knock**: it is driven down by `knock_dist` and is
  back in place within `knock_time`, 0.12 s, in at most three positions. The
  distance follows how cleanly the blow landed: 1 for glancing, 2 for solid,
  4 for telling.

A plate begins a knock only if its last movement, a knock, a jolt
(rule 24) or a reel (rule 17), began at least `knock_gap`, 0.34 s, before.
The three share the one gap, and with interface motion off the cleat
shares it too (rule 17; ruling R83). Blows that fall between still move
the tube and the rider at once. That keeps a pack on one hero under
Interface foundation's `flash_max`.

The plate says which hero and how hard. Which side the blow came from is
said at the edge of the picture, and that mark is 31's.

**What is a blow.** The HUD learns of harm from Hits, damage and defence's
"strike resolved". For each hit it reads the receiver, the quality, the harm
taken, the strike's shape (reach, shot, burst or direct) and the strike's
reason word (Hits, rules 5 and 26). A **blow** is a hit of a reach, shot or
burst strike whose harm taken is above 0. Only a blow knocks a plate.

A hit of a direct strike is a loss of health with no blow behind it: a
condition's burn (reason `poison` and the like), a fall (`fall`), a return
to safe ground (`return`) or a trap. It drops the tube, stands the tide
mark and shows the hurt picture. It does not knock the plate, and it does
not count as the plate's last movement for `knock_gap`.

A hit whose harm taken is 0, of any shape (an immune receiver, Hits
rule 18), moves nothing on the plate: no tube change, no tide mark, no hurt
picture and no knock. Combat presentation and feedback tells it where it
has a sign for it: on a creature, its pale puff and its cue for an immune
hit (its rule 23). On a hero it makes nothing, since its rules 29 to 33
are for blows only and a blow's harm is above 0 (its rule 29; rulings R49
and R66). A hero takes such a hit from a strike whose highest harm is 0,
or when the hero went Down earlier in the same frame and a later strike of
that frame touches them and takes nothing (Hits, rule 27; ruling R72).
Heroes have no immunities (Hits, rules 2 and 18).

**17. A stagger.** When Hits, damage and defence announces that a hero is
staggered, the plate **reels** in place of the knock: it is driven down
`plate_reel_dist`, 6, and is back within `plate_reel_time`, 0.3 s, in three
positions. The hurt picture holds for `plate_reel_time`. If the stagger broke
an act, the action shape shows it broken (rule 21).

A plate begins a reel only if its last movement, a knock, a jolt or a
reel, began at least `knock_gap` before (rule 16; ruling R83). A stagger
that comes inside the gap, after an earlier blow or a refusal on the same
hero, begins no reel. It is still told by things that do not move: the
hurt picture holds for `plate_reel_time` from the stagger, the action
shape shows the act broken if one was, and 31's cue sounds.

The reel is half as far again as the hardest knock and more than twice as
long. With motion off, a stagger that broke an act is told from a hit by
the broken shape and the message; one that broke nothing costs the hero
nothing (Hero actions, rule 20) and would be told only by 31's cue.

So with interface motion off a staggered hero's plate carries an **iron
cleat** across its upper edge for `plate_reel_time`, in place of the reel.
It appears whole and is gone; it does not move. System 31 asked for it
(its rule 34, tested by its AC-51): it is the still, visible equal of the
stagger cue when the plate cannot reel. With motion on there is no cleat.
The cleat keeps the plate's one gap (rule 16; ruling R83): with motion off
nothing else on the plate begins, so a cleat begins only if `knock_gap` has
passed since the last cleat began. A stagger inside the gap shows no cleat
and is told as above.

**18. Down and raised.** On "hero down", in that frame: the portrait is the
down picture, the action shape is the empty seat of rule 19, the health
tube is empty, the marks row is as Conditions has it, and the board keeps
the two bites of Grave. Nothing is greyed, shrunk or removed. On "hero
raised", in that frame, the plate is as its figures say.

#### The action shape

**19. The action shape.** This document adds a piece to the kit: the
**action shape**. It is a brass lozenge, taller than wide, in a seat cut
into the board. It takes no focus. It has these looks, and each differs
from every other in outline, not in tone:

| Look | The hand is | What is seen |
|---|---|---|
| Ready | Ready | The lozenge whole and solid in its seat |
| Winding up | Winding up | The lozenge's outline, with solid brass risen from its foot as far as the wind-up has run (rule 20) |
| Held | Holding | The lozenge solid, with a collar standing round it in four pieces (rule 21) |
| Spent | Recovering | The seat empty, with studs at its corners (rule 21) |
| Broken | Recovering, after "act broken" | The lozenge in its seat with a notch broken out of it and its brass where the wind-up stopped, with studs at the seat's corners (rule 21) |
| Down | Down | The seat empty, with no studs |
| Barred | Any, while the hero carries `no_acts` | A leather strap across the seat, over whichever look is under it (rule 22) |

This is the art bible's grammar on a made thing: "ready is solid, winding
up fills along one axis, spent is hollow, harmed is notched". It answers
Interface foundation's open question on the shape, and it keeps the art
bible's fence: a hero's state is never a small round gem that changes
colour.

**20. The fill is exact.** While a hand is Winding up, the brass stands at
the share of the wind-up that has run, as Hero actions gives it for that
frame (formula 3). It rises on the world clock, because the hand does. In
the frame of the release the look changes to Spent or Held. The shape is
never drawn full and waiting.

This is the one continuous motion on the HUD, as the art bible allows:
"The one continuous motion is the wind-up fill, which must track the real
timing of the act exactly."

**21. Stepped clocks.** A hold and a recovery are shown as time left, in
`hand_steps`, 4, steps (formula 4): the collar's pieces for a hold, the
seat's studs for a recovery. One piece or stud is taken away at each
quarter. The last stays until the state ends.

- So a Spent or Broken look always has at least one stud, and a Down look
  has none. That is how the two empty seats are told apart.
- The Broken look lasts the whole recovery that follows a broken act, as
  Hero actions asks. A hand that is Recovering for any other reason shows
  Spent.
- Hero actions left to the HUD "whether it shows how long is left, in at
  most four steps". It does: the player is timing four hands, and "soon"
  and "not soon" are worth four studs.

Every stepped clock on a plate reads the same way: what is left is what is
there. A condition's mark empties by the same rule (rule 27).

**22. Barred.** While a hero carries `no_acts`, a strap lies across the
seat from the frame Conditions announces the mark gained to the frame it
announces it lost. The look under the strap goes on changing, because the
hand's clock goes on running. The strap is the kit's barred mark, the one
stroke for "cannot be used", made as a thing. A hero who is Down shows
the Down look and no strap.

**23. The yoke: who is up.** The hero who is up carries the **yoke** on the
upper edge of their plate: a small brass bracket holding the kit's brass
hand, pointing down at the action shape, with a button picture at each
side. That plate's brass is drawn brighter, as the kit's Focused look
asks.

- The yoke is on the new plate in the frame "up changed" is announced. It
  does not travel between plates.
- When nobody is up, no plate carries the yoke.
- The brass hand on the HUD means one thing only: this hero is up. It is
  never drawn for the pointer (rule 26).

**24. The two glyphs.** The yoke's left picture is the button for `attack`
and its right is the button for `quick_spell`, from the active device's
family, `glyph_size`, 12, each. They follow the device as every prompt
does. They carry no words; what each button does for this hero is on the
hero sheet.

- A glyph is drawn in the kit's Unavailable look, dulled with the stroke
  across it, while Hero actions says its press would be refused now:
  `no_act`, `hushed` or `no_mana`.
- An action with no input on the active device shows the kit's "not bound"
  tile.
- When a press is refused, the plate of the hero concerned takes a **jolt**:
  `jolt_dist`, 2, toward the centre of the row and back (plates 1 and 2 to
  the right, plates 3 and 4 to the left), once, within `knock_time`. A
  plate begins a jolt only if its last movement, a knock, a jolt or a
  reel, began at least `knock_gap` before (rule 16; ruling R83). A
  refusal that concerns nobody moves no plate.

The glyphs are on the plate of the hero who is up and on no other. The art
bible's Section 9 asks for "an input glyph on every plate"; rule 26 gives
every plate its own.

**25. The shield sign.** While a hero's hand is Holding an act whose effect
is cover, a brass shield boss stands on that hero's plate in the yoke's
place. A covering hero is never up, so the two never want the place at
once. When a blow falls on the covering hero, the sign takes one knock
with the plate. It is gone in the frame the hold ends.

Hero actions asked for a sign "over the row of plates". It is put over the
covering hero's plate, because that says who will take the blow.

**26. Pick keys and the pointer.**

- Each plate's name strip carries, at its left end, the button picture for
  that slot's `hero_pick` action, 8 high. If the action has no input on the
  active device, nothing is drawn there. The controller's defaults bind no
  picks, and four "not bound" tiles would say four times what the bindings
  screen says once.
- While the pointer is free, a click on a plate sends Hero actions a pick of
  that slot. The plate shows the kit's Pressed look for `press_time`. A pick
  of a hero who is not ready is refused like any other (rule 24).
- A plate under the pointer shows no hand. A corner key under the pointer
  has its metal drawn brighter, and no hand. Interface foundation's rule 11
  says the same since ruling R95.
- Nothing on the HUD can be reached with `navigate`. While exploring there
  is no focus (Interface foundation).

#### Conditions on a plate

**27. Marks.** The marks row holds the hero's `marks_shown`, 2, heaviest
conditions, in the order Conditions lists them.

- A mark is the condition's own shape, with one to three pips for its rank
  and a clock that empties in the steps Conditions works out (its formula
  6). A lasting condition shows no clock. Harm and boon are told apart by
  the frame the mark sits in.
- If the hero carries more than `marks_shown`, a small brass tally stands
  at the end of the row: a bar 2 by 12 (rule 9a). It says "there are more"
  and not how many.
- A mark appears, changes and goes in the frame Conditions announces it.
- A mark on a plate cannot be pointed at. The whole list, with every figure,
  is on the hero sheet.

Why two: the board is 74 wide, and a mark smaller than 12 cannot hold three
pips and a clock on a 720-line screen. The heaviest kinds are the two that
bar a hero, and those are also shown by the strap.

#### Words

**28. The say line.** One slip of vellum directly above the party holds
what answers the player's own hands. It shows one thing at a time:

| Order | What | For how long |
|---|---|---|
| 1 | A **reason**: the sentence for a refused press, from Hero actions' `act.refused.` keys, in the reading face's italic | Interface foundation's message time (its formula 6) |
| 2 | An **interaction prompt**: the button picture and words that 5 Interaction supplies for the thing in front of the party | While that system says so |

- A reason shows in the frame "press refused" is announced, with the kit's
  refusal cue. For `nobody_ready` the cue is the softer one Hero actions
  asks for.
- The same reason again starts its time again. A different reason replaces
  it. One reason shows at a time and none waits.
- While a reason shows, a prompt waits under it and returns when the
  reason's time ends.
- A prompt's words are held to `reason_chars` characters of English, as a
  reason's are, so that a prompt too keeps to one line at Large (formula 7).
  5 Interaction must write its prompts to that length.
- With nothing to say, the slip is not drawn.

**29. Messages.** What the game says without being asked is shown in
Interface foundation's message lines, in the upper left corner, each on
its own slip, newest lowest. That system owns their time, their number and
their queue. The HUD owns where they sit, and raises these itself:

| On | The line names | Key |
|---|---|---|
| "Condition laid" or "condition replaced" on a hero | The hero, the condition with its rank word, and what laid it | `ui.hud.cond_laid`, `ui.hud.cond_replaced` |
| A cure that answers "too strong" | The hero and the condition | `ui.hud.cure_weak` |
| "Act released" that fizzled | The hero and why | Hero actions' `act.fizzled` |
| "Act broken" | The hero, the act and the cause | Hero actions' `act.broken.<cause>` |
| "Attribute raised" | The hero, the attribute and the amount | `ui.hud.attr_raised` |
| "Condition not laid" on a hero, because the hero is immune or steadied | The hero, the condition and which of the two | `ui.hud.cond_immune`, `ui.hud.cond_steadied` |

Any other system asks for a line through Interface foundation's rule 25.
The last row was asked for by system 31 (its rule 43): a hero's plate
carries no mark for either, so the line is the visible equal of 31's two
cues. A condition that slipped off with a glancing blow raises no line.
Nor does one that was not laid because a modifier was refused (Conditions'
`modifier refused`, ruling R47): that is a full bearer or a fault in data,
and system 31's rule 43 shows nothing for it either.

Never a line: a blow given or taken, an amount of harm, a condition
renewed, ticked or ended, a hero going Down or being raised, a change of
who is up, and anything about a creature. The plates, the world and the
sounds say those.

**30. The read.** When Creature roster and threat reading announces "read
began", a vellum tag at the head of the picture shows, on one line: the
creature's name; its standing word; and its hurt word, if it is Hurt or
Failing. On "read changed" the words change in that frame. On "read ended"
the tag is gone in that frame.

- The tag is always in the same place. It is never on, beside or joined to
  the creature.
- It carries no bar, number, level, colour of warning or sound, and no
  picture but the condition marks of the next point. It does not blink or
  grow. "Not today" is lettered exactly as "Slight" is.
- **A creature's conditions.** After the words the tag carries the marks
  of the conditions the creature bears: Conditions' own marks, at
  `mark_size`, heaviest first, at most `marks_shown`, 2, and the tally for
  more, exactly as on a hero's plate (rule 27). The marks begin 4 units
  after the words and sit edge to edge; the tally, 2 wide, follows the last
  mark with no gap. While the creature is steadied the tag also carries
  the **"steadied" pin**: one small brass piece, 6 units wide and 12 high
  (the height of a mark), in one colour, with no lettering. It stands last:
  2 units after the tally, or 2 after the last mark when there is no tally,
  or 4 after the words when the creature bears no condition. A creature
  that bears nothing shows no mark. System 31 asked for this (its rule 42;
  tested here by AC-71), because nothing is drawn on or over a creature
  and Conditions had asked for marks above it. Everything stands inside
  `read_w_max`: the words' width + 4 + `marks_shown` × `mark_size` + 2 + 2
  + 6 ≤ `read_w_max` (ruling R84). At the starting values the marks, the
  tally and the pin take 38 units and the words have 162; at the narrowest
  `read_w_max`, 160, they have 122. Words too long for their share are
  fitted by rule 31.
  The read is therefore words first, then condition marks; Creature roster
  and threat reading's rule 18 and UI row are amended to say the same.
- If a read carries no standing, the tag shows the name, and the hurt word
  if there is one (Creature roster and threat reading, rule 18).
- The HUD adds no time of its own. How long a look takes to bring the tag,
  and how long it lingers, are that system's `read_time` and `read_linger`.

The art bible's art view keeps the upper third clear but for the map. A
passing tag is let in. The art bible is marked.

**31. Fitting the words.** Every slip and tag is as wide as its words, up
to its limit in rule 4. Words that outrun the limit go on to a further
line of the same slip. They are never cut, never shrunk and never run under
another piece. This holds at all three text sizes and with the 40% that
Interface foundation allows for longer languages.

- The say line grows upward and the read and the messages grow downward, so
  none moves a lasting piece.
- The message stack is at most `msg_stack_max` tall. A message that would
  take it past that waits its turn (formula 8).
- Interface foundation called a message "one line". Its rule 25 now says a
  message may wrap.

#### The rest

**32. The aim mark.** A small mark of bright brass stands at the exact
middle of the picture, where the view line passes, while either holds:

- the hero who is up has, in a slot whose press would not be refused now,
  an act whose strike is a shot or an aimed burst; or
- any hero's hand is Winding up such an act.

At every other time the middle is empty. With the player's `aim_mark`
option at "Always", the mark stands whenever the HUD is whole. While the
view is lent or returning (Party movement and camera, rule 20) the middle is
empty, whatever the option: the middle of the picture is then not on the
view line, so a mark there would point where a shot does not fly. The mark
stands again in the frame the view is back at the eyes (ruling R99).

The ring on the ground for an aimed burst is in the world and is 31's. The
aim mark says only "a press now flies along here".

**33. The map corner.** The upper right corner, `map_slot` square, is kept
for the map, as the owner laid it out: "Map most likely in the top right".
Until 33 Map exists nothing is drawn there and no other piece may use the
room. When it exists it fills the corner with one piece no larger than the
slot. What that piece shows is 33's. It is not an arch and not stained
glass (the art bible's Section 9).

Nor is it a dial. The second mock-up drew the map as a round of vellum in a
brass ring, hung on a strap, with north cut into the ring. The owner's
verdict on 2026-12-12: "map and compass looks bad. rest is really cool". The
mock-up now shows a square sheet of vellum, drawn on in ink and wash and
nailed to an oak board of the plates' make, with north as a rose drawn on
the sheet and no separate compass
(`prototypes/interface-mockup/shots/1c_map_close.jpg`). The owner has not
yet seen it. A compass that is a piece of its own would have to ask for a
place under rule 36.

**34. The corner keys.** These are the owner's "buttons". Each is the kit's
Key, a square brass tile carrying the mark of what it opens, on a small
vellum tag that also carries the button picture of its action. The tag is
28 by 18 units: the tile, 16 units square, at its left with 1 unit of
vellum round it, then 1 unit, the 8-unit button picture, and 1 unit of
vellum at the tag's right end: 1 + 16 + 1 + 1 + 8 + 1 = 28 (rulings R93
and R95; the layout is the interface spec's, `design/ux/hud.md`).

| Corner | Key | Shown |
|---|---|---|
| Lower right | `open_hero_menus`, `open_map` | When the screen it opens is in the build |
| Lower left | `open_system_menu` | Always |

- While the pointer is free, a click on a key does what its action does.
- A key whose action cannot be taken now is drawn Unavailable. It is not
  removed.
- There are at most `corner_keys_max`, 2, keys to a corner.

**35. What the HUD never shows.** These are decisions, not gaps.

- A number of health, mana or harm.
- Anything on, over or beside a creature: a bar, a name, a level, a mark, a
  number. Creature roster and threat reading decided there is no bar and no
  number; the read is all there is.
- A compass, a marker for a quest or a place, a distance, or an arrow to
  anywhere. The concept's anti-pillar: no quest markers.
- A sign that "a fight has begun". Nothing on the HUD changes because
  creatures are near.
- A tint, a darkened edge, a pulse or a red wash on the picture, at any
  health. The art bible forbids regrading a place.
- A mark in the middle of the picture when no press would aim, except as
  the player chose with `aim_mark` (rule 32).
- A second copy of the four hands near the middle. Hero actions left that
  to the combat room.
- A clock, a count of days, food, light or coin. Each may ask (rule 36).

**36. A new piece must ask.** A later system that needs something on the
HUD adds a row to rule 4's table in this document. The row says whether
the piece is lasting or passing, and where it sits. A lasting piece goes
at the foot or in a corner and nowhere else, and never in the clear middle.
All the lasting pieces together cover at most `lasting_cover_max`, 15%, of
the smallest edge frame (formula 9); in the combat room they cover 10.2%,
and 10.6% once all three corner keys are built.
42 Accessibility options will ask for a place for captions and for the
marks that stand for sounds. None is given here.

**37. Motion and time.**

- The HUD's own timers (the hurt picture, the tide mark, the knock, the
  reel, the jolt, the reason, the idle gaps of rule 11a) run on Game flow's
  interface clock. What the
  HUD reads from others runs on their clocks: a wind-up, a hold, a recovery
  and a condition stand still when the world is stopped.
- Every change of state is instant. The only movements are the knock, the
  reel, the jolt and the shield sign's knock with its plate (rule 25), each a short way and back in at
  most three positions, and the wind-up fill. An idle variant (rule 11a)
  is a swap of one whole painted picture, as every change of picture is,
  and not a movement.
- Nothing on the HUD fades, eases, bounces, glows, pulses or blinks. The
  closed eyes of `rest_blink` are a painted picture shown for a moment
  (rule 11a), not a piece that blinks.
- With the player's interface motion option off, no plate moves and no idle
  variant is shown (rule 11a). Every
  knock, reel and jolt is then told by something else that is seen: the
  tide mark and the hurt picture, the broken shape, the reason.
- When the HUD is put away, its timers are dropped. A plate that comes back
  is still.

**38. Sound.** The HUD plays only Interface sounds, through the kit: the
refusal cue, the softer refusal, the cue for a message shown, and a soft
tick when who is up changes. The read, the say line's prompt and the marks
make no sound.

- **The tick.** It plays on every change of who is up: a step, a pick, and
  the automatic change after an act (Hero actions, rule 5). It plays at the
  new hero's slot, so the ear knows whose press is next without looking at
  the plates.
- **Its note.** The tick is asked for with the pitch of the new hero's
  slot: the same `ready_steps` note that Combat presentation and feedback's
  ready cue uses (its rule 12), slot 1 lowest and slots 2, 3 and 4 at 3, 7
  and 10 semitones above it. So the ear hears the same four notes for
  "ready" and for "up". Its definition takes `pitch` (Sound playback and
  mix's rule 1a; rulings R59 and R73).
- **Its limits.** A gap in Sound counts by name, not by slot (ruling R70),
  so the tick's definition states `min_gap` 0, and the HUD keeps its own
  limit: at most one tick a frame, for the last change of who is up in that
  frame, at that hero's slot. Its `max_instances` is Sound's default, 4.
- **`up_cue_auto`**, On at the start, Off allowed, is a value of the HUD's
  data, not a player's option. Off, the automatic change after an act makes
  no tick, and a step or a pick still does. It lets the combat room compare
  the two.
- Combat presentation and feedback's rule 22 stands: the cue is the HUD's,
  and that system makes nothing for a change of who is up.

Every sound of a hero's state (ready, break, hurt, the bands, down, raised)
is 31's, and each has a shape on a plate as its visible equal, as Sound
playback and mix requires.

**39. Options.** The HUD asks 28 Settings for one option of its own,
`aim_mark`: "When aiming" (the default) or "Always". Everything else it
obeys is the kit's: text size, plain lettering, interface motion.

There is no option to scale, fade or hide the HUD. The four hands are the
game's instrument panel, and Hero actions requires them "at all times".

**40. Names for the pieces.** So that 41 Onboarding and the UX spec can
point at them, the pieces are named `hud.plate.1` to `hud.plate.4`,
`hud.yoke`, `hud.say`, `hud.read`, `hud.messages`, `hud.map`, `hud.keys`
and `hud.aim`. The HUD's own words are in Interface foundation's `ui.`
group, under `ui.hud.`.

**41. What it costs.** Nothing on the HUD is worked out twice in a frame,
and a plate that has not changed is not drawn again. These are limits on
work and hold on any machine (AC-65). The whole HUD's work is at most
`hud_frame_ms`, 0.5 ms, in a frame on the machine the game is tuned for.
That figure is a *proposal* for the technical director, and its test
(AC-70) is advisory until the reference machine is named in the Milestone
1 architecture record (performance budget).

**42. What is saved.** Nothing. A HUD that is built again shows what the
other systems say in its first frame.

**Lenses.** `game-designer`: the action shape leads, because the four
hands are the fight; numbers, bars on creatures and danger signs are left
out on purpose (rules 10 and 35). `ux-designer`: three places for words,
sorted by who spoke (the player's own press, the game, the thing looked
at), so the eye learns where an answer will come; every state has a shape
and every movement has a still equal (rule 37). `ui-programmer`: the HUD
reads at draw time and owns no figures (rule 2), so there is nothing to
fall out of step; its only state is a few timers; nothing is redrawn that
has not changed (rule 41). `art-director`: four boards and not a rail;
oak, brass, glass and vellum under one light; the three fenced pieces are
kept out (rules 11, 12, 14 and 19); the band is a change of silhouette and
not a colour (rule 15). `technical-artist`: every piece is drawn on the
interface layer at screen resolution; the fill and the tube levels are
clips of one picture, measured in whole screen pixels (formulas 2 and 3),
and need no shader.

### States and Transitions

The HUD holds seven small sets of states. Only the first, the fourth, the
fifth and the sixth are the HUD's own; the others mirror a state another
system owns and are listed so that every look has a row.

**1. The HUD as a whole.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Whole | Rule 7's row 6: Exploring, Running, no screen open | A screen opens; the level leaves Running; the base mode changes | Every piece shows by its own rule. Clicks are taken while the pointer is free |
| Plates only | Rule 7's rows 4 and 5: Exploring, not Staged, no sheet on top, and either a panel or notice on top or the level Stopped. Or rule 7's row 2 with its exception: Staged by a mode whose present phase states `plates` true (today the stand-in Defeat's Watching phase; rule 7) | The panel or notice closes and the level is Running (to Whole); a sheet opens, the level becomes Staged by a mode whose phase states `plates` false, the phase changes to one that states it false, or the base mode changes (to Away) | The four plates are drawn from what the systems say now. No other piece is drawn. No clicks are taken. The HUD's timers are dropped |
| Away | Rule 7's rows 1 to 3: the base mode is not Exploring; or the level is Staged by a mode whose present phase states `plates` false; or a sheet is on top | The cause ends (to whichever row of rule 7 then holds) | Nothing is drawn |

Each change takes one frame and has no arriving or leaving motion.

**2. A portrait's picture.** One of eleven; rule 11's order decides.

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Down | "Hero down" | "Hero raised" | The down picture. Nothing else is weighed |
| Hurt | The hero loses health, or is staggered, while Standing | `hurt_face_time` has passed since the last loss, and `plate_reel_time` since the last stagger | The hurt picture. A further loss starts the time again |
| Acting | The hand enters Winding up, and no Hurt time is running | The hand leaves Winding up and Holding; or a loss of health (to Hurt, and back here after it if the hand is still Winding up or Holding) | The acting picture |
| Ailing or addled | Conditions announces "face changed" to it, and none of the above holds | "Face changed" to neither; or any of the above begins | Conditions' picture |
| Battered (proposed, ruling R82 (f)) | The hero is in the Grave band, and none of the above holds | The hero leaves Grave; or any of the above begins | The battered picture. No idle variants |
| Rest | None of the above holds | Any of the above begins; an idle variant's gap ends (to Idle) | The rest picture. Idle gaps are counted, unless interface motion is off or the HUD shows the plates only |
| Idle | A blink or glance comes due in Rest (rule 11a, formula 10) | Its time has passed (to Rest, and the next gap of that kind is drawn); or any of the above begins, in that frame (to it, and the idle gaps are dropped) | `rest_blink`, `rest_left`, `rest_right` or `rest_shift`. No sound |

**3. The action shape's look.** It mirrors the hand (Hero actions, States 1
and 2) and has no state of its own but one: whether the present recovery
followed a broken act.

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Ready | "Hand changed" to Ready | "Act began"; "hero down" | Solid lozenge |
| Winding up | "Act began" | "Act released"; "act broken"; "hero down" | The fill of formula 3, each frame |
| Held | "Act released" with a hold | The hold ends; "act broken"; "hero down" | Solid lozenge and the collar, by formula 4 |
| Spent | "Hand changed" to Recovering with no "act broken" in the same change | "Hand changed" to Ready; "hero down" | Empty seat and studs, by formula 4 |
| Broken | "Act broken" | "Hand changed" to Ready; "hero down" | Notched lozenge, its brass where the wind-up stopped (full, if a hold was broken), and studs by formula 4 |
| Down | "Hero down" | "Hero raised" (to Spent: the raise is a recovery of `rise_time`, so the seat starts at four studs and follows formula 4) | Empty seat, no studs |

The strap of rule 22 lies over any of these but Down, from "mark gained" to
"mark lost" for `no_acts`.

**4. A plate's movement.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Still | The start; a movement ends; the HUD leaves Whole | Each only if `knock_gap` has passed since the last knock, jolt or reel began: a stagger (to Reeling; a stagger in the frame of its blow reels in place of the knock); a blow lands on the hero (to Knocking); a refused press that concerns this hero (to Jolting) | The plate is in its place |
| Knocking | See Still | `knock_time` has passed | Down by `knock_dist` for the blow's quality and back, in at most three positions. A further blow changes nothing here. A refusal is not shown by movement. A stagger begins no reel, since the knock began less than `knock_gap` before (ruling R83) |
| Reeling | A stagger in Still (see Still) | `plate_reel_time` has passed | Down by `plate_reel_dist` and back, in three positions. Blows, refusals and staggers during it start no movement |
| Jolting | See Still | `knock_time` has passed | Toward the centre of the row by `jolt_dist` and back, once. A blow or a stagger during it starts no movement, since the jolt began less than `knock_gap` before |

With interface motion off, every plate is always Still. The cleat of rule
17 keeps the same gap, counted from the last cleat (ruling R83).

**5. The tide mark on a health tube.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| None | The start; `tide_time` has passed; "hero down"; the HUD leaves Whole | The hero loses health while Standing | No rider |
| Showing | The hero loses health | `tide_time` has passed since the last loss; health rises to the rider's level or above; "hero down" | The rider stands at the level shown before the first loss of this showing. A further loss starts the time again and does not move it |

**6. The say line.**

| State | Entry Condition | Exit Condition | Behavior |
|-------|-----------------|----------------|----------|
| Empty | The start; nothing to say; the HUD leaves Whole | A prompt is supplied; "press refused" | The slip is not drawn |
| Prompt | Interaction supplies a prompt and no reason is showing | Interaction withdraws it (to Empty); "press refused" (to Reason) | The prompt |
| Reason | "Press refused" | Its time has passed (to Prompt if one is supplied, else Empty); a different refusal (stays, with the new words and a new time) | The reason. A prompt supplied or withdrawn meanwhile is noted and not shown |

**7. Mirrors with no state of their own.** The yoke is on the plate of the
hero Hero actions says is up, or on none. The shield sign is on each plate
whose hero is covering. The read tag is up from "read began" to "read
ended". The aim mark stands while rule 32 holds. A mark is on a plate while
Conditions lists it among the hero's first `marks_shown`. Each is worked
out afresh every frame from what its owner says.

### Interactions with Other Systems

The HUD takes from many systems and gives almost nothing back. "Rule" is
the rule above that the join rests on. Systems marked * were not listed
against this one in the systems index when this document was written; the
index lists them now (see Dependencies).

| System | Sends in | Takes out | Rule |
|--------|----------|-----------|------|
| 1 Input and bindings * | Whether the pointer is free; clicks; the active device; which input is bound to `attack`, `quick_spell`, the four `hero_pick` actions and the three `open_` actions | Nothing. The HUD reads no action of its own | 24, 26, 34 |
| 2 Party movement and camera * | Whether the view is at the eyes (its rule 20): while it is lent or returning, the aim mark does not stand. Otherwise the aim mark stands at the middle of the picture, which is where that system's view line passes | Nothing | 32 |
| 5 Interaction * | The prompt for the thing in front of the party, and when it is withdrawn | A place for it: the say line | 28 |
| 6 Game flow * | The level (Running, Staged, Stopped); the base mode; the interface clock. As a mode's owner, a request for the plates in a staged mode: the stand-in Defeat asks in its Watching phase (its rule 11b; ruling R74) | Nothing | 7, 37 |
| 7 Heroes and party | Each hero's slot and name; health and mana against their limits; the band; Standing or Down; "health changed", "mana changed", "stat changed", "band changed", "hero down", "hero raised", "attribute raised" | Nothing | 8 to 18, 29 |
| 8 Hero actions | Each hand's state, how far into it and how long it lasts; who is up; what is in each slot and whether its strike is aimed; whether a press of either button would be refused now and why; which hero is covering; "act began", "act released", "act broken", "hand changed", "up changed", "press refused" | A pick by slot, when a plate is clicked | 19 to 26, 28, 29, 32 |
| 9 Hits, damage and defence * | "Strike resolved", with each hit's receiver, quality and harm taken, and the strike's shape and reason word (only a hit of a reach, shot or burst whose harm taken is above 0 is a blow and knocks a plate); "staggered" for a hero | Nothing | 16, 17 |
| 10 Conditions | Each hero's list of conditions, heaviest first, with rank and clock steps; which face; "condition laid", "condition replaced", "condition ended", "mark gained", "mark lost", "face changed"; a cure's answer | Nothing | 11, 22, 27, 29 |
| 13 Creature roster and threat reading * | "Read began", "read changed", "read ended", each with the name key, the standing and the hurt state | Nothing | 30 |
| 28 Settings * | The value of `aim_mark` | One option to keep | 39 |
| 29 Interface foundation | The kit, the edge frame, units, the three text sizes, button pictures, the message lines, the pointer, the cues, the interface motion option | Two additions to the kit: the action shape, and the tide mark on the Bar. A place for the message lines. Text keys under `ui.hud.` | 1, 4, 13, 19, 29, 31 |
| 31 Combat presentation and feedback | Four asks, each taken up on 2026-12-12: a row for its edge marks (rule 4), the cleat (rule 17), two messages (rule 29) and condition marks on the read (rule 30) | The HUD's part of a blow on a hero is fixed here (the plate), so that 31's part (the edge of the picture, the sounds) does not repeat it. Whether the HUD is whole; `marks_shown` and `plate_reel_time` | 4, 16, 17, 29, 30, 38 |
| 32 Hero menus * | Nothing | Nothing directly. Every number the HUD leaves out is that system's to show | 10, 27 |
| 33 Map | One piece for the map corner | The corner, and its size | 33 |
| 36 Sound playback and mix * | Nothing | Requests for Interface sounds, through the kit; the tick's definition, which states `min_gap` 0 and takes `pitch` (ruling R70, R73) | 38 |
| 41 Onboarding | Nothing | The names of the pieces, to point at | 40 |
| 42 Accessibility options * | In time, a request for a place for captions and sound marks | Rule 36's terms | 36 |

Three joins need saying plainly.

- **Who shows a blow on a hero.** The plate shows which hero and how hard
  (30). The edge of the picture shows from where, and the sounds say the
  rest (31). Neither repeats the other.
- **Who words a line.** A refusal's sentence and a broken act's are Hero
  actions' keys. A condition's name and rank word are Conditions'. The
  sentences that join a hero to a condition or an attribute are the HUD's
  (`ui.hud.`), because no other system has a key for them. No sentence is
  glued together from parts.
- **Who counts time.** The HUD counts only its own short timers, on the
  interface clock. It never counts a wind-up, a hold, a recovery or a
  condition. It asks, every frame.

## Formulas

The HUD decides no outcome, so its arithmetic is small. It exists so that
two programmers draw the same pixel, and so that a later change can be
checked against the owner's layout. Lengths are in units unless a name
ends in `_px`, which is whole screen pixels.

### 1. The row's share of the width

The row_share formula is defined as:

`row_w = party_size × plate_w + (party_size − 1) × plate_gap`
`row_share = row_w / frame_w`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| party_size | int | 4 | Heroes and party | Heroes in the party |
| plate_w | int | 60–90 | data file | Width of one plate. Starting value 74 |
| plate_gap | int | 4–16 | data file | Room between two plates. Starting value 6 |
| frame_w | float | 640 | Interface foundation, formula 3 | Width of the edge frame. Always 640: the edge frame is 16:9 and one of its sides is always its frame figure, so a taller screen adds height and a wider one is fitted to 640 |

**Output Range:** `row_w` 314 with the starting values, and 252 to 408
across the safe ranges of `plate_w` and `plate_gap`. `row_share` 0.39 to
0.64 across those ranges. It must not pass `row_share_max`, 0.5; data that
would is refused when it is loaded.
**Example:** 4 × 74 + 3 × 6 = **314**. On a 16:9 screen, 314 / 640 =
**0.49**. The row runs from 163 to 477 and the world is seen on both sides
of it and between the boards.

### 2. A tube's level

The level_px formula is defined as:

`level_px = 0 if value = 0; len_px if value = limit; otherwise clamp(round(len_px × value / limit), 1, len_px − 1)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| value | int | 0–999 | Heroes and party | The hero's health or mana now |
| limit | int | 1–999 | Heroes and party | `max_health` or `max_mana`. A mana limit of 0 draws no tube (rule 14) |
| len_px | int | 140–840 | calculated | `tube_len`, 70, × Interface foundation's `ui_scale`, 2.0 to 12.0 on a supported screen. 210 at 1080 lines, 140 at 720, 840 at 4320 |

`round` is to the nearest whole pixel, halves upward.

**Output Range:** 0 to `len_px`. It is 0 only at a value of 0 and `len_px`
only at the limit.
**Example:** Aldith, limit 108, at 1080 lines. At 54: round(105.0) = **105**
of 210. At 107: round(208.06) = **208**, short of full by two pixels. At
1: round(1.94) = **2**.

Boundaries worked: a limit of 999 at a value of 998 gives round(209.79) =
210, held to **209**, so a hero one point short is not drawn full. A value
of 1 of 999 gives round(0.21) = 0, held to **1**, so a hero on their last
point is not drawn empty. The tide mark stands at the `level_px` drawn
before the loss.

### 3. The wind-up fill

The fill_px formula is defined as:

`fill = clamp(elapsed / wind_up, 0, 1)`
`fill_px = floor(shape_px × fill)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| elapsed | float | 0–10.0 | Hero actions | How far into the wind-up the hand is, in world seconds |
| wind_up | float | 0.1–10.0 | Hero actions | The length of this wind-up |
| shape_px | int | 60–360 | calculated | The lozenge's height, 30, × `ui_scale`, 2.0 to 12.0 on a supported screen. 90 at 1080 lines |

**Output Range:** 0 to `shape_px` − 1 while the hand is Winding up. The
brass is measured by height from the lozenge's foot, not by area.
**Example:** Corm's `hew`, wind-up 1.1 s. At 0.55 s: fill 0.5, **45** of 90
pixels. At 1.09 s: floor(89.2) = **89**. In the frame of the release the
look is no longer Winding up, so a full lozenge is never drawn waiting
(rule 20).

### 4. The steps of a hold or a recovery

The steps_left formula is defined as:

`steps_left = clamp(ceil(hand_steps × time_left / full_time), 1, hand_steps)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| time_left | float | 0.001–60.0 | Hero actions | The state's length less how far into it the hand is |
| full_time | float | 0.1–60.0 | Hero actions | The state's length as it stands now. A use from a menu can lengthen a recovery |
| hand_steps | int | 2–4 | data file | Starting value 4, the art bible's most for a stepped change |

**Output Range:** 1 to `hand_steps` while the state lasts.
**Example:** Corm's recovery after `hew`, 1.8 s. With 1.36 s left: ceil(3.02)
= **4** studs. With 1.35 s left: **3**. With 0.45 s left: **1**, which
stays until the hand is Ready. Aldith's hold of 1.5 s loses a collar piece
every 0.375 s.

This is Conditions' formula 6 with the hand's times, so a hand and a
condition empty the same way.

### 5. The marks shown

The marks formula is defined as:

`shown = min(count, marks_shown)`
`more = count > marks_shown`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| count | int | 0–12 | Conditions | Conditions the hero carries. 12 is that system's `max_conditions_per_bearer` |
| marks_shown | int | 1–3 | data file | Starting value 2 |

**Output Range:** `shown` 0 to `marks_shown`; `more` true or false.
**Example:** a hero who is Dazed, Poisoned and Hobbled: **2** marks, the two
heaviest, and the tally.

### 6. The height of a slip of words

The slip_h formula is defined as:

`slip_h = max(slip_h_min, lines × line_gap + 2 × slip_pad)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| lines | int | 1–6 | calculated | Lines the words take inside the slip's limit of width |
| line_gap | int | 12, 18 or 24 | Interface foundation, rule 36 | Lines apart for the reading face at Standard, Large and Largest |
| slip_pad | int | 1–4 | data file | Vellum above and below the words. Starting value 2 |
| slip_h_min | int | 0 or 24 | data file | 24 for the say line, which must also hold a prompt in the hand face; 0 for the read and the messages |

**Output Range:** 16 to 148.
**Example:** a reason of one line at Standard: max(24, 16) = **24**. The
read at Standard: **16**. A message of two lines at Largest: **52**.

### 7. How far the say line enters the clear middle

The intrusion formula is defined as:

`say_top = canvas_h − edge_margin − plate_h − yoke_h − say_gap − slip_h`
`intrusion = max(0, canvas_h / 2 + clear_h / 2 − say_top)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| canvas_h | float | 360–480 | Interface foundation, formulas 2 and 3 and rule 5 (rulings R88 and R91) | Height of the canvas, which is the height of the edge frame, on the screens from 4:3 to 32:9. It is not Interface foundation's `frame_h`, the sheet frame's height, which is always 360 |
| edge_margin | int | 4–16 | Interface foundation | Starting value 8 |
| plate_h | int | 60–90 | data file | Starting value 76 |
| yoke_h | int | 8–16 | data file | Starting value 12 |
| say_gap | int | 0–6 | data file | Starting value 2 |
| slip_h | int | 24–148 | formula 6 | The say line's height now |
| clear_h | int | 60–140 | data file | Starting value 96 |

**Output Range:** 0 to 114. It must be 0 for every slip of one line, at
every text size, on every supported screen; data that breaks that is
refused when it is loaded.
**Example:** on a 16:9 screen `say_top` is 262 − `slip_h` and the clear
middle ends at 228.

| Text size | One line | Two lines |
|---|---|---|
| Standard | slip 24, top 238, **0** | slip 28, top 234, **0** |
| Large | slip 24, top 238, **0** | slip 40, top 222, **6** |
| Largest | slip 28, top 234, **0** | slip 52, top 210, **18** |

On a 16:10 screen the frame is 400 tall and every case is 0.

How often two lines are needed: the say line holds about 76 characters to
a line at Standard, 50 at Large and 38 at Largest. A reason or a prompt
written in at most `reason_chars`, 35, characters of English therefore
keeps to one line at Large in any language Interface foundation allows for
(35 × 1.4 = 49), and at Largest in English. The writer is held to that
length.

### 8. How many messages show

The messages_shown formula is defined as:

`messages_shown = the largest k ≤ message_lines_max for which h₁ + … + h_k + (k − 1) × msg_gap ≤ msg_stack_max, and never less than 1 when a message is waiting`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| hᵢ | int | 16–148 | formula 6 | Height of the i-th message's slip, oldest first |
| message_lines_max | int | 1–5 | Interface foundation | Starting value 3 |
| msg_gap | int | 0–4 | data file | Room between two slips. Starting value 2 |
| msg_stack_max | int | 60–160 | data file | Starting value 120, a third of the smallest frame's height |

**Output Range:** 0 to `message_lines_max`.
**Example:** three one-line messages at Standard: 16 + 16 + 16 + 4 = 52, so
**3** show. Three two-line messages at Largest: 52 + 52 + 2 = 106 fits and a
third would make 160, so **2** show and the third waits its turn. A single
message taller than the stack still shows, whole: at Largest a message of
six lines is 148 tall, ends at 156 and reaches into the clear middle, the
second case rule 6 accepts.

### 9. How much of the picture the lasting pieces cover

The lasting_cover formula is defined as:

`lasting_cover = (sum of the areas of every lasting piece) / (640 × 360)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| areas | int | 0–230,400 | rule 4 | Width × height of each lasting piece, in square units, on the smallest edge frame |

**Output Range:** 0 to 1. It must not pass `lasting_cover_max`, 0.15.
**Example:** four plates, 4 × 74 × 76 = 22,496; the yoke, 432; three corner
keys on their tags, 3 × 28 × 18 = 1,512. Together 24,440 of 230,400:
**10.6%**. With the map corner, 5,184 more: **12.9%**. Those are the
figures once Hero menus and the map are built. In the combat room only one
corner key shows (rule 34), 504: 23,432 of 230,400, **10.2%**.

With every passing piece showing at once at Standard (a reason, the read
and three messages), the whole HUD covers about 22% for a few seconds. No
limit is set on that; each passing piece has its own.

### 10. An idle gap

The idle_gap formula is defined as:

`idle_gap = gap_min + u × (gap_max − gap_min)`

| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| gap_min | float | 2–12 s | Tuning Knobs | `idle_blink_gap_min` for a blink, `idle_glance_gap_min` for a glance |
| gap_max | float | 5–40 s | Tuning Knobs | `idle_blink_gap_max` for a blink, `idle_glance_gap_max` for a glance |
| u | float | 0 to under 1 | the plate's generator | The generator's next number, each value as likely. The generator is seeded with the slot, 1 to 4 (rule 11a) |
| idle_gap | float | gap_min to under gap_max | calculated | Seconds of the interface clock until the next blink or glance |

The draws are made in a fixed order, so that a seed gives one sequence:
when the rest picture begins, the blink gap and then the glance gap; when a
blink ends, the next blink gap; when a glance comes due, which of the three
it is, by `floor(3 × u)` (0 left, 1 right, 2 shift); when it ends, the next
glance gap.

**Output Range:** 3 to under 7 s for a blink and 8 to under 20 s for a
glance, at the starting values.

**Example:** with u = 0.5 the blink gap is 3 + 0.5 × 4 = 5 s. With u = 0.25
the glance gap is 8 + 0.25 × 12 = 11 s, and a next u of 0.7 makes that
glance `rest_shift` (floor(2.1) = 2). A blink due at 11.05 s, while that
glance shows from 11 s to 11.9 s, shows from 11.9 s to 12.02 s.

### Yardstick: the smallest things at the smallest window

The game's smallest window is 1280 by 720, where a unit is 2 screen pixels.
What must still be told apart there:

| Thing | Units | At 720 lines | At 1080 lines |
|---|---|---|---|
| The lozenge | 22 by 30 | 44 by 60 px | 66 by 90 px |
| A stud, a collar piece | 3 | 6 px | 9 px |
| A condition's mark | 12 | 24 px | 36 px |
| A glyph on the yoke | 12 | 24 px | 36 px |
| A pick key | 8 | 16 px | 24 px |
| Capitals on the name strip | 6 | 12 px | 18 px |
| The aim mark | 6 | 12 px | 18 px |
| A tube | 70 by 5 | 140 by 10 px | 210 by 15 px |

24 pixels is the size Conditions gives as the least at which a mark is
"legible as a filled shape". A stud of 6 pixels is the smallest thing on
the HUD, and nothing depends on it alone: the solid, hollow and notched
looks are told apart at 44 by 60. The combat room must confirm the table by
eye at 720 lines.

## Edge Cases

- **If two heroes are struck in the same frame**: each plate shows its own
  blow by rule 16. Nothing is shared and nothing is queued.
- **If one hero is struck several times within `knock_gap`**: the tube drops
  for each blow in its own frame, the tide mark stays at the level before
  the first, and the plate knocks once, for the first. Its distance is the
  first blow's.
- **If a blow puts a hero Down**: the plate goes to rule 18 in that frame.
  The knock still plays, the tide mark is not shown, and the hurt picture is
  not shown, because Down is weighed first.
- **If a blow lands on every hero at once** (a stamp that falls on all):
  four plates knock in the same frame, each by its own blow's quality. This
  is the one time the row moves as a whole, and it is meant to be felt.
- **If health rises while the tide mark is showing**: the tube rises at
  once. If the level reaches the rider, the rider is gone in that frame.
- **If a hero's health limit falls below their health, or rises**: Heroes
  and party changes the value and the limit and announces both. The tube is
  drawn from what it says in that frame. A fall of the limit that takes
  health with it counts as a loss and shows the tide mark.
- **If a hero's mana limit becomes 0 while a tube is showing**: the tube is
  gone in that frame and the board is plain there. If it rises from 0, the
  tube is there in that frame, at its level.
- **If a hero's limit is so small that one point is many pixels** (a limit
  of 3 on a tube of 210): each point is 70 pixels. The level is still
  formula 2. Nothing is smoothed.
- **If a stagger arrives in the same frame as the blow that caused it**: the
  plate reels and does not also knock.
- **If a stagger arrives while the hand is Ready or Recovering**: the plate
  reels if `knock_gap` allows (rule 17), the hurt picture shows, and the
  action shape does not change. Hero actions' rule 20: it costs nothing.
- **If an act is broken by a mark and not by a stagger** (the hero is dazed
  in mid-swing): the shape shows Broken with the strap over it, the message
  names the cause, and the plate does not reel, because nothing staggered
  it.
- **If a hero goes Down in a wind-up**: the look is Down, not Broken. Hero
  actions announces "act broken" and then the hand's change; the HUD draws
  the last of them. The message for the broken act is still raised.
- **If a hero is raised**: the look is Spent. The raise is a recovery of
  `rise_time` (Hero actions), so the seat starts at four studs and follows
  formula 4: with `rise_time` 3.0 s, three studs from 0.75 s, two from
  1.5 s, one from 2.25 s. A raised hero shows no strap: Conditions ends
  every passing condition at Down, and every kind that carries `no_acts` is
  passing, so only the marks of lasting conditions remain.
- **If nobody is up**: no plate carries the yoke, and the aim mark's first
  condition cannot hold. A press then is remembered or refused by Hero
  actions; if refused with `nobody_ready`, the say line says so and no plate
  moves.
- **If the hero who is up has no second act**: the right glyph is drawn
  Unavailable for as long as that hero is up. It is not removed, so the yoke
  keeps its shape.
- **If `attack` or `quick_spell` is not bound on the active device**: its
  glyph is the kit's "not bound" tile. The yoke keeps its width, which is
  that of the widest picture any device has.
- **If the player changes device with the HUD showing**: every button
  picture on it changes within Interface foundation's `device_swap_time`.
  Pick keys appear or go; nothing else moves.
- **If the same press is refused again and again** (the player hammers a
  button with nobody ready): the reason stays, its time starting again at
  each refusal. The plate concerned jolts at most once in `knock_gap`. The
  refusal cue is Interface foundation's to limit.
- **If a refusal names a hero whose plate is knocking or reeling**: the jolt
  is not shown. The reason and the cue still are.
- **If knocks and jolts come mixed** (a blow at 0, a refusal at 0.13, a
  blow at 0.34): the plate knocks at 0 and at 0.34 and does not jolt at
  0.13, because knock, jolt and reel share `knock_gap` (rule 16). A plate
  never begins more than `flash_max` knocks, jolts and reels together in a
  second (ruling R83).
- **If a stagger comes inside the gap** (a blow at 0, a stagger at 0.1,
  blows at 0.44 and 0.78): the plate knocks at 0, begins no reel at 0.1,
  and knocks at 0.44 and at 0.78. The stagger is told by the hurt picture,
  held for `plate_reel_time` from 0.1, by the broken shape if an act was
  lost, and by 31's cue. With motion off it shows no cleat if a cleat began
  less than `knock_gap` before (rule 17; ruling R83).
- **If the player clicks a plate while the pointer is free and that hero is
  Down or barred**: Hero actions refuses the pick with `not_ready`. The
  plate shows Pressed, then jolts, and the say line says why.
- **If the player clicks between two plates**: nothing happens. The room
  between the boards is world.
- **If a creature is read while a reason or a message is showing**: all
  show. They are in three different places and none waits for another.
- **If the read's creature dies**: Creature roster and threat reading ends
  the read, and the tag is gone in that frame. The HUD shows no word for a
  death.
- **If a creature's name is too long for the tag's limit**: the name takes
  the first line and the standing and hurt words go to a second. The tag
  grows downward. It is never cut.
- **If a hero carries more conditions than `marks_shown`**: the heaviest
  show and the tally stands. If a heavier one is laid, it takes the first
  place in that frame and the lightest shown gives up its place.
- **If a condition on a Down hero is ended or kept**: the marks row shows
  whatever Conditions lists for that hero. The HUD does not clear it by
  itself.
- **If a panel opens while a plate is in mid-knock**: the plate is drawn in
  its place from that frame, and the knock is dropped. The hurt picture's
  time is dropped too, so the plates under a panel show rest, acting, down
  or a condition's face, never a flinch held for the length of a
  conversation.
- **If a panel opens while a hand is Winding up**: the world is stopped, so
  the brass stands where it was for as long as the panel is open, and goes
  on when it closes.
- **If a sheet opens and closes**: the HUD is whole again in the frame the
  sheet is gone, drawn from what the systems say then. Nothing is replayed:
  no knock for a blow that fell before the sheet, no tide mark.
- **If the game becomes Staged while a reason or the read is showing**: both
  are dropped. When the HUD is whole again the read returns only if Creature
  roster and threat reading still has one up.
- **If the party is down**: four plates show Down. What happens next is the
  Defeat mode, which is Staged. In the combat room it is Game flow's
  stand-in Defeat (its rule 11b): in its Watching phase it asks for the
  plates (rule 7; ruling R74), so the four Down plates stay drawn for the
  whole of `party_down_hold`; in its Menu phase it asks for none and the
  HUD is put away, and a bare screen offers "Try again" and "Quit". "Try
  again" builds the party anew, as at launch (ruling R69): the plates
  after it show that party, every hero Standing and full, and no raise is
  shown. After the combat room, the Defeat of 15 Rest shrines, defeat and
  return replaces the stand-in when it is written, and asks for the
  plates or not as it decides.
- **If who is up changes twice in one frame** (an act passes it on by
  itself and the player steps or picks in the same frame): the tick is
  asked for once, at the slot of the hero who is up at the end of the
  frame and at that slot's note (rule 38). Two changes in two frames give
  two ticks: the tick's `min_gap` is 0, so Sound drops neither.
- **If the screen is taller than 16:9**: every piece keeps its distance from
  its own edge or corner, so the open view grows and the clear middle is
  further from every piece.
- **If the screen is wider than 16:9**: the edge frame stays 16:9 and is
  centred, so the corner pieces stand in from the screen's own corners and
  the row is no further from the map than on a 16:9 screen.
- **If the reading face is at Largest and three long messages arrive**:
  formula 8 shows as many as fit in `msg_stack_max` and the rest wait.
  Nothing is cut. The stack reaches the clear middle only when a single
  message is taller than `msg_stack_max` (formula 8; rule 6's second case).
- **If a text key is missing**: Interface foundation's rule 34 shows the key
  itself in the slip. The slip is sized to it.
- **If `marks_shown`, `plate_w` or any size here is set so that the parts of
  a plate no longer fit the board** (the sums of rule 9a and Tuning Knobs):
  the data is refused when it is loaded,
  and the starting values are used and reported. A plate is never drawn
  with parts overlapping.
- **If 33 Map does not exist in the build**: the corner is empty world and
  the `open_map` key is not shown.
- **If a later system asks for a lasting piece that would take the lasting
  cover past `lasting_cover_max`**: its document may not add the row until
  this one is changed. That is rule 36's purpose.
- **If an idle variant is showing when a blow lands**: the hurt picture
  takes the plate in that frame, and the idle variant and its gaps are
  dropped. When the rest picture returns, new gaps are drawn (rule 11a).
  The same holds for any other picture that begins.
- **If the game is paused** (a panel or notice on top, or the level
  Stopped): the HUD shows the plates only, its timers are dropped, and a
  resting plate shows the rest picture itself. An idle variant that was
  showing is gone in that frame. When the HUD is whole again, new gaps are
  drawn.
- **If interface motion is turned off while an idle variant shows**: the
  rest picture shows in the next frame and no idle variant is shown after.
  When it is turned on again, idle timing starts afresh with new gaps.
- **If a hero is in the Grave band** (proposed, ruling R82 (f)): the plate
  shows `battered` in place of rest, with no idle variants. When the hero
  leaves Grave upward, rest returns and idle timing starts afresh.

## Dependencies

| System | Direction | Nature |
|--------|-----------|--------|
| 7 Heroes and party | This depends on it | Hard. Slots, names, the two pools, bands, Standing and Down. Without it there is nothing to put on a plate |
| 8 Hero actions | This depends on it | Hard. Every hand's state and progress, who is up, refusals, cover. It takes a pick by slot back |
| 10 Conditions | This depends on it | Hard. The marks, the faces and the barred mark |
| 29 Interface foundation | This depends on it | Hard. The kit, the frames, units, text, button pictures, message lines, the pointer, cues, motion. This document adds two things to its kit |
| 9 Hits, damage and defence * | Both | This depends on it, hard, for rules 16 and 17: which hero a blow fell on, how cleanly, and a stagger. It depends on this, hard, on rules 16 and 17 for the account of which hero a blow fell on: the plate is where that is shown. The index lists it (row 30) |
| 13 Creature roster and threat reading * | This depends on it | Hard for rule 30: the read. That document already names 30 as the system that shows it |
| 12 Creature behaviour * | This depends on it | Soft. May read what that document's rule 39 offers about a creature |
| 6 Game flow * | This depends on it | Hard. The level and base mode decide what shows; the interface clock times it |
| 1 Input and bindings * | This depends on it | Soft. Whether the pointer is free, clicks, the active device and what is bound. Reached through the kit except for the pointer on a plate |
| 5 Interaction * | This depends on it | Soft. Supplies the prompt the say line holds. The HUD works with no prompt |
| 28 Settings * | This depends on it | Soft. Keeps the `aim_mark` option. Without it the default holds |
| 36 Sound playback and mix * | This depends on it | Soft, through the kit: Interface sounds only |
| 31 Combat presentation and feedback | Each depends on the other | It depends on this, hard: it builds the rest of a blow's telling around what the plate already shows, and owns every hero-state sound whose visible equal is here. This depends on it, soft: the tick of rule 38 takes its slot's note from that document's `ready_steps` (ruling R73); without it the tick has one pitch |
| 33 Map | It depends on this | Hard. It fills the corner this document keeps, at the size given |
| 41 Onboarding | It depends on this | Soft. It points at pieces by the names of rule 40 |
| 32 Hero menus * | It depends on this | Soft. It must show every number the HUD leaves out, and the whole list of a hero's conditions |
| 42 Accessibility options * | It depends on this | Soft. It must ask for a place for captions and sound marks under rule 36 |
| 2 Party movement and camera * | This depends on it | Soft. Reads one fact, whether the view is at the eyes (its rule 20); while it is lent or returning the aim mark does not stand. Otherwise the aim mark stands where that system's view line passes (rule 32; ruling R99) |

Both directions are stated. The index lists these (row 30): 7, 8, 10 and
29, which it gave first, and the eight this document found on the way in
(6, 9 and 13 hard; 1, 5, 12, 28 and 36 soft). Rows 31, 33 and 41 list 30,
and so do rows 32 and 42, the two this document found on the way out, as
soft.

The documents on the other side say the same: Heroes and party, Hero
actions, Hits, damage and defence, Conditions, and Creature roster and
threat reading each name 30 in their UI Requirements; Interface foundation
names the HUD in its rules 4, 10, 18 and 25 and leaves it four open
questions, which this document answers; Game flow gains a row for 30 with
this document.

## Tuning Knobs

Every knob is a line in the HUD's data file, in units or seconds, and none
is written into code. All are *starting figures*.

| Knob | Starting value | Safe range | Too high | Too low |
|------|----------------|------------|----------|---------|
| `plate_w` | 74 | 74–90 with the parts of rule 9a at their starting sizes; below 74 only if those parts are made smaller (the across sum) | The row passes half the width; refused above what formula 1 allows | The seat and two marks no longer fit beside the portrait |
| `plate_h` | 76 | 60–90 | The party covers more of the foot of the picture and lifts the say line | The portrait must drop to the 32 size |
| `plate_gap` | 6 | 4–16 | The four stop reading as one glance | The boards read as one rail |
| `row_share_max` | 0.5 | 0.4–0.6 | Above 0.5 the row begins to be the band the owner refused | Smaller plates than the parts allow |
| `mark_size` | 12 | 12 with the seat at its starting 26 wide; larger only with a wider seat (the marks-row and right-column sums) | Fewer marks fit | Below 12 the pips and clock cannot be read at 720 lines |
| `marks_shown` | 2 | 1–2 with the seat at its starting 26 wide; 3 needs a seat of at least 38 (the marks-row sum) | 3 needs a wider plate | 1 hides a second condition behind the tally too often |
| `hand_steps` | 4 | 2–4 | Above 4 breaks the art bible's "at most four discrete steps" | "Soon" and "not soon" cannot be told apart |
| `glyph_size` | 12 | 10–16 | The yoke, 3 × `glyph_size` wide and flush right, reaches over the bites or leaves the plate (rule 9a) | A key's letter falls below the kit's `small_caps_min` |
| `yoke_h` | 12 | 8–16 | Lifts the say line toward the middle | The glyphs do not fit |
| `hurt_face_time` | 0.4 s | 0.2–0.8 s | A hero looks hurt long after the blow; the acting picture is hidden | The hurt picture is missed |
| `tide_time` | 0.8 s | 0.4–2.0 s | The rider is still there for the next exchange and muddles it | The size of a blow cannot be read |
| `knock_time` | 0.12 s | 0.06–0.15 s | 0.15 s is the art bible's limit for a settle | Below two frames at 30 a second the knock is one position |
| `knock_dist` | 1, 2, 4 for glancing, solid, telling | Each 1–6, and each larger than the one before | The party jumps about the foot of the picture | The three cannot be told apart |
| `knock_gap` | 0.34 s | The larger of 0.34 s and 1 / `flash_max`, to 1.0 s | A second blow, refusal or stagger soon after the first shows no movement | Below 0.34 s a plate can begin more than `flash_max` knocks, jolts and reels a second; not allowed. One gap is shared by all three, and by the cleat with motion off (rules 16 and 17; ruling R83) |
| `plate_reel_dist` | 6 | Above the largest `knock_dist`, to 10 | Reads as the plate falling off | Cannot be told from a telling knock |
| `plate_reel_time` | 0.3 s | 0.2–0.5 s | The plate is still moving when the next blow lands | Cannot be told from a knock |
| `jolt_dist` | 2 | 1–4 | A refusal looks like a blow | Not seen |
| `say_w_max` | 300 | 200–314 | Wider than the row under it | Reasons wrap sooner and enter the clear middle |
| `say_gap` | 2 | 0–6 | Lifts the say line | The slip touches the yoke |
| `read_w_max` | 200 | 160–240 | Reaches the messages or the map corner | Names wrap |
| `msg_w_max` | 200 | 160–200 | Reaches the read | Messages wrap and the stack grows |
| `msg_stack_max` | 120 | 60–160 | The stack nears the clear middle | Fewer messages at once at the larger sizes |
| `msg_gap`, `slip_pad` | 2, 2 | 0–4, 1–4 | Slips take more room | Lettering touches the vellum's edge |
| `reason_chars` | 35 | 27–35 | Reasons and prompts wrap at Large in longer languages: above 35, × 1.4 passes the 50 a line holds | The writer has too little room to say why |
| `map_slot` | 72 | 48–96 | The corner covers the sky | The map cannot be read |
| `corner_keys_max` | 2 | 1–3 | A column of buttons at the foot of the picture | Not enough for the screens that exist |
| `aim_size` | 6 | 4–8 | A mark in the middle of every view Wenna is up in | Lost against a bright sky |
| `clear_w`, `clear_h` | 240, 96 | 200–320, 60–140 | Larger than the pieces can keep out of | The promise is worth little |
| `lasting_cover_max` | 0.15 | 0.13–0.20 | The picture is no longer the subject | Today's pieces would not pass |
| `hud_frame_ms` | 0.5 ms | 0.25–1.0 ms | The HUD eats the frame | Cannot be met |
| `idle_blink_time` | 0.12 s | 0.08–0.2 s | A slow, sleepy blink that draws the eye | The blink is a flicker, or is missed at a low frame rate |
| `idle_blink_gap_min`, `idle_blink_gap_max` | 3 s, 7 s | 2–5 s, 5–12 s; the least below the most | The faces look dead | Four faces blinking keep catching the eye at the foot of the picture |
| `idle_glance_time` | 0.9 s | 0.5–1.5 s | A held look seems to mean something | A twitch |
| `idle_glance_gap_min`, `idle_glance_gap_max` | 8 s, 20 s | 5–12 s, 12–40 s; the least below the most | The faces seldom stir | The row of faces is always moving and looks nervous |
| `up_cue_auto` | On | On or Off | On: the tick sounds after nearly every act, and the ear may tire of it in a long fight | Off: the automatic change of who is up is silent, and a player who does not watch the plates cannot tell whose press is next (rule 38) |

**What must hold between them.** Checked when the data is loaded; data that
breaks one is refused, the starting values are used, and the fault is
reported.

- `row_w` / 640 ≤ `row_share_max` (formula 1).
- The parts of a plate fit the board, by the sums of rule 9a. The parts'
  sizes in rule 9a's table are lines of the data file like the knobs, and
  are held by these sums:
  - across: 2 + the portrait frame's width (picture + 2 × 2) + 2 + the
    seat's width + 2 ≤ `plate_w` (today 2 + 42 + 2 + 26 + 2 = 74);
  - down: 3 + 8 + 1 + the portrait frame's height (picture + 2 × 2) + 1 +
    5 + 1 + 5 + 1 ≤ `plate_h` (today 3 + 8 + 1 + 51 + 1 + 5 + 1 + 5 + 1 =
    76);
  - the marks row: `marks_shown` × `mark_size` + the tally's width, 2 ≤ the
    seat's width (today 2 × 12 + 2 = 26);
  - the right column: 12 + the seat's height + 2 + `mark_size` ≤ the
    portrait frame's foot (today 12 + 34 + 2 + 12 = 60 ≤ 63);
  - the yoke: `plate_w` − 3 × `glyph_size` ≥ 22, the last bite's right
    edge (today 74 − 36 = 38).
- `knock_dist` rises from glancing to telling, and `plate_reel_dist` is
  above the largest of them.
- `knock_time` ≤ Interface foundation's `arrive_time` limit of 0.15 s, and
  `plate_reel_time` > `knock_time`.
- `knock_gap` ≥ 1 / `flash_max`.
- `hurt_face_time` ≥ `knock_time`.
- `idle_blink_gap_min` < `idle_blink_gap_max`, `idle_glance_gap_min` <
  `idle_glance_gap_max`, `idle_blink_time` < `idle_blink_gap_min` and
  `idle_glance_time` < `idle_glance_gap_min`.
- 8 + `msg_w_max` + 12 ≤ 320 − `read_w_max` / 2, so that the messages and
  the read never touch; and 320 + `read_w_max` / 2 + 12 ≤ 640 − 8 −
  `map_slot`.
- The read (rule 30; ruling R84): 4 + `marks_shown` × `mark_size` + 2 + 2
  + 6 < `read_w_max`, and the words have what is left (today 200 − 38 =
  162; at the narrowest `read_w_max`, 160, they have 122). Words longer
  than their share are fitted by rule 31.
- Formula 7's intrusion is 0 for every slip of one line.
- Formula 9's cover is at most `lasting_cover_max`.

**Knobs owned elsewhere that act here.**

| Knob | Owner | Effect here |
|------|-------|-------------|
| `edge_margin`, `min_target`, `ui_scale` | Interface foundation | How far in the pieces sit; the least size of a plate or key that is clicked; pixels to a unit |
| `press_time`, `device_swap_time`, `flash_max`, `small_caps_min` | Interface foundation | The Pressed look; how fast pictures follow the device; the limit `knock_gap` keeps; the name strip's lettering |
| `message_lines_max`, `message_base`, `message_per_char`, `message_min`, `message_max` | Interface foundation | How many messages, and how long a message or a reason shows |
| Text size and its three line gaps | Interface foundation | Formula 6 |
| `hurt_pct`, `grave_pct` | Heroes and party | When the board takes its bites |
| `rise_time`, every act's wind-up, hold and recovery | Hero actions | What the action shape counts |
| `clock_steps` | Conditions | The steps of a mark's clock |
| `read_range`, `read_time`, `read_linger` | Creature roster and threat reading | When the read tag shows and for how long |

## Visual/Audio Requirements

Required: this is a `UI` system, and it is the first thing the owner judged
and refused. The `art-director` lens was applied from the art bible's
Section 7 and its amendment of 2026-12-12, and from Section 9's "Not the
references' screen". What follows is what must be seen and heard; the
drawing of each piece is the UX spec's and then the art's.

**Principles that apply**

- *Made things* (the amendment): every piece is a thing of the world in
  oak, old brass, iron, glass, leather or vellum, painted under one light
  from the upper left, throwing a soft shadow on the picture behind it. No
  keyline, no flat fill, no gradient that is not a painted surface.
- *Smooth lettering*: the name strip is the reading face's small capitals
  cut in bright brass; every slip is ink or note ink on vellum. Nothing is
  set in a bitmap face.
- *Not the reference game's screen* (Section 9): no frame, column or strip;
  no oval and no gold rim; no gem that changes colour; no pair of thin
  upright bars; no stone. The four boards must not be mistaken for that
  game's row at a glance. The mock-up's first pictures were, and were
  redrawn.
- *State by shape* (Section 3): every look of the action shape, both tubes,
  every band and every mark is told apart with the colour taken away.
- *Small paintings, not a control panel*: the owner's word was "beautiful".
  A plate is judged as a picture first.

**Events**

| Event | Seen | Heard | Priority |
|-------|------|-------|----------|
| A hero loses health to a blow | That plate: the tube drops, the tide mark stands, the hurt picture, a knock sized to the blow's quality (rule 16) | 31's: the blow and the hero's cry | Highest |
| A hero loses health with no blow (a direct strike: a condition's burn, a fall, a return, a trap) | The tube drops, the tide mark stands, the hurt picture. No knock | 31's | High |
| A hit on a hero whose harm taken is 0 | Nothing on the plate (rule 16) | 31's: its edge mark and sounds | Medium |
| A hero gains health or mana, or spends mana | The tube changes in that frame. No rider, no movement | 31's, or the owner of what healed | Medium |
| A hero's band changes | The board's upper edge takes or loses a bite (rule 15) | 31's cue on entering Hurt and Grave | High |
| A hero is staggered | The plate reels; the hurt picture holds; the shape goes Broken if an act was lost (rule 17) | 31's Tell | Highest |
| A hero goes Down | The down picture, the empty seat with no studs, the empty tube. The plate stays where it is after the knock of the blow that downed the hero | 31's | Highest |
| A hero is raised | The plate as its figures say; the seat Spent, starting at four studs and following formula 4 over `rise_time` | 31's | High |
| An act begins | The brass starts to rise in the lozenge; the acting picture; the yoke leaves that plate | 31's wind-up sound | Highest. In the frame of the press |
| An act is released | The seat is empty with four studs, or the collar stands for a hold | 31's | High |
| An act is broken | The notched lozenge, its brass where it stopped, and studs; a message names hero, act and cause | 31's break cue; the kit's message cue | Highest |
| A hero is ready | The lozenge is whole and solid in that frame | 31's ready cue for that slot | High |
| A hero is barred or freed | The strap lies across the seat, or is gone | Conditions' and 31's | High |
| Who is up changes | The yoke is on the new plate and that plate's brass is brighter | A soft tick at the new hero's slot, at that slot's `ready_steps` note, on every change: a step, a pick, or the automatic change after an act. With `up_cue_auto` Off, nothing for the automatic change. Limits: `min_gap` 0 in Sound, and at most one tick a frame, for the last change of who is up in that frame (rule 38) | High to see, medium to hear |
| A hero begins or ends cover | The shield sign stands in the yoke's place, or is gone | 31's | High |
| A press is refused | The reason on the say line; the plate concerned jolts once | The kit's refusal cue; the softer one for `nobody_ready` | Medium |
| A condition is laid on a hero | Its mark in the marks row, with pips and a full clock; a message. The face changes if Conditions says so | Conditions' and 31's; the kit's message cue | High |
| A condition's clock loses a step, or it ends | The mark's clock drops a step, or the mark is gone | Nothing | Low |
| A creature is looked at | The read tag at the head of the picture | Nothing | Medium |
| The looked-at creature's standing or hurt state changes | The tag's words change in that frame | Nothing | Medium |
| A press would aim | The aim mark at the middle | Nothing | Medium |
| The party can act on something in front of it | The prompt on the say line | Interaction's, if any | Medium |
| The HUD is put away or brought back | In one frame, with no motion | Nothing | Low |

Nothing in this table is shown by colour alone, and nothing is heard that
is not also seen.

**What must be made**

| Asset | Count | Notes |
|-------|-------|-------|
| The hero board | 1, with three upper edges: whole, one bite, two bites and a staple | Oak with brass and iron. Not stone, and not one rail |
| The portrait frame | 1 | Jointed, chamfered corners. Never an oval, never a gold rim |
| Portraits | 11 pictures for each hero: rest, acting, hurt, down, ailing, addled; the four idle variants `rest_left`, `rest_right`, `rest_blink` and `rest_shift`, each lining up with rest exactly (rule 11a); and `battered` (proposed, ruling R82 (f)) | Painted smooth, by one hand. Today's are stand-ins from public-domain museum paintings |
| The name strip | 1 | Bright brass; old brass cannot be lettered |
| The action shape | 7 looks of one piece: ready, winding up, held, spent, broken, down, and the strap | The seat, the lozenge, a notch, four collar pieces, four studs, a leather strap |
| The health tube and the mana tube | 1 each | Glass. Round caps and a drop; pointed caps and a star. The tide mark's rider on the health tube's rail |
| Condition marks | One for each kind, with a frame for harm and one for boon, pips, a clock of `clock_steps` steps; the tally | Counted in Conditions; drawn at 12 units here |
| The "steadied" pin | 1 | Brass, 6 by 12 units, in one colour, with no lettering. Last on the read tag (rule 30; ruling R84) |
| The yoke | 1 | A brass bracket, the brass hand, two places for button pictures |
| The shield sign | 1 | A brass boss |
| Slips and the tag | 1 vellum slip that stretches to its words; 1 tag for the read | Torn or cut edges, never a rounded rectangle |
| The aim mark | 1 | Bright brass with its own shadow, so it reads on sky and on shade |
| Corner keys | 3 marks on the kit's key tile: the party's book, the map, the system menu | The tile and tag are the kit's |
| Interface sounds | 2 of the HUD's own: the tick for who is up, the softer refusal | Interface group. The rest are the kit's or 31's |

> **📌 Asset Spec** — Visual/Audio requirements are defined. After the art
> bible is approved, run `/asset-spec system:hud` to produce per-asset
> visual descriptions, dimensions, and generation prompts from this section.

## Game Feel

Required: this is a `UI` system that the player reads many times a second
in a fight.

### Feel Reference

A good instrument panel: glanced at, never studied, and trusted because it
has never once been late. Closer to home, the corner of the eye at a card
table, where one knows whose turn it is without looking up. Under it lies a
modern floor: the picture fills the screen, nothing sits in the middle of
it, and nothing has to be read to be understood.

What it must not feel like: the reference game's screen, where a stone
frame holds the view and the party is a strip of faces with meters; a
modern action game's HUD, with numbers leaping off everything and a red
haze closing in; or a panel of status lights.

### Input Responsiveness

| Action | Max Input-to-Response Latency (ms) | Frame Budget (at 60fps) | Notes |
|--------|-----------------------------------|------------------------|-------|
| `attack` or `quick_spell`: press to the brass beginning to rise | 50 | 3 frames | Shared with Input and bindings and Hero actions. The HUD adds no frame of its own (rule 3) |
| The same press, refused: to the reason and the jolt | 50 | 3 frames | |
| A step or a pick: press to the yoke on the new plate | 50 | 3 frames | |
| A click on a plate: to the Pressed look and the pick | 50 | 3 frames | |
| A click on a corner key: to its screen being drawn | 100 | 6 frames | Shared with Game flow and Interface foundation |
| A blow resolved: to the tube, the tide mark and the knock's first position | 17 | 1 frame | Not an input, but the same promise: the frame it happens |
| "Read began": to the tag | 17 | 1 frame | The waiting is `read_time`, and is that system's |
| A screen closed: to the HUD whole again | 17 | 1 frame | |

These figures do not include the delay of the player's screen or device.

### Animation Feel Targets

| Animation | Startup Frames | Active Frames | Recovery Frames | Feel Goal | Notes |
|-----------|---------------|--------------|----------------|-----------|-------|
| The wind-up fill | 0 | The length of the wind-up, to the frame | 0 | A vessel filling to a line the player can lead | The one continuous motion. Never ahead of or behind the hand |
| A knock | 0 | 7 (0.12 s), in at most three positions | 0 | A board struck: down and back, and still | Its first position is drawn in the frame of the blow |
| A reel | 0 | 18 (0.3 s), in three positions | 0 | A board nearly knocked from its pegs | Plainly not a knock |
| A jolt | 0 | 7 (0.12 s), one position and back | 0 | A shake of the head | Sideways, where a blow is downward |
| A stud or a collar piece going | 0 | 1 | 0 | Counted off | No motion: there, then not |
| The yoke changing plate | 0 | 1 | 0 | A hand already on the next thing | It does not travel |
| A picture swapping | 0 | 1 | 0 | A different painting | Nothing in a face moves |
| A slip or the tag showing or going | 0 | 1 | 0 | A note set down, a note taken up | |

Frame counts are at 60 frames a second. The times in Tuning Knobs govern;
the frames follow from them.

### Impact Moments

| Impact Type | Duration (ms) | Effect Description | Configurable? |
|-------------|--------------|-------------------|---------------|
| A blow on a hero | 120 | The plate's knock, 1, 2 or 4 units by quality; the tide mark stands 800 ms; the hurt picture holds 400 ms | The movement obeys the interface motion option. The rest does not |
| A stagger | 300 | The reel, 6 units; the Broken look for the whole recovery | As above |
| A blow on all four | 120 | Four knocks in one frame | As above |
| A hero ready | 0 | The lozenge is whole. No flash, no bounce | No |
| A hero Down | 0 | The picture, the seat and the tube change at once and stay | No |
| A refusal | 120 | The jolt, with the reason | The movement obeys the option |

The HUD never shakes the picture, slows the world or tints the view. If
any of those is wanted for a blow, it is 31's to ask for.

### Weight and Responsiveness Profile

- **Weight**: a plate has the weight of a small board on pegs. It can be
  struck and comes straight back. Nothing else on the HUD has any.
- **Player control**: nothing on the HUD ever holds the player. No piece
  must finish moving before a press is taken.
- **Snap quality**: every state is there in one frame. The fill is the one
  thing that moves in time, and it moves with the hand it shows.
- **Acceleration model**: none. A knock is positions, not a curve.
- **Failure texture**: a press that does nothing always says why, directly
  above the party, and the plate concerned shakes its head. The player
  never has to wonder whether the button was read.

### Feel Acceptance Criteria

These are questions for a playtest in the combat room, not automated
tests.

- [ ] With the plates shown for half a second and then covered, a tester
      names which of the four heroes are ready, at least nine times in ten.
- [ ] After ten minutes, a tester says which hero is up without looking
      away from the creature, at least nine times in ten.
- [ ] A tester releases Corm's `hew` into the Mossback's opening by
      watching the fill or by ear, and says the fill "matched" the blow.
- [ ] Every tester, asked "which of yours was just hit, and was it bad?",
      answers correctly from the plate alone with the sound off.
- [ ] No tester asks where a creature's health bar is more than once; each
      finds the read by themselves.
- [ ] No tester describes the HUD as "busy", "in the way" or "gamey", and
      none reports looking down and losing the fight.
- [ ] No tester reads a stagger as an ordinary hit, with motion on.
- [ ] With the colour taken out of the picture, a tester still names every
      hand's state and both tubes.
- [ ] The owner, shown the HUD over a valley and over a fight, judges that
      it looks like things of the game's world and does not spoil the
      picture.
- [ ] A viewer shown the HUD with the world covered does not name the
      reference game.

## UI Requirements

This document is the HUD's rules. Its drawing is the UX spec's.

| Screen | Owner | What it needs from this document | What it must do |
|--------|-------|----------------------------------|-----------------|
| The HUD | `design/ux/hud.md`, by `/ux-design` | Every rule, formula and knob here | Draw each piece at its size and place, for every look in rules 11, 15 and 19 and every text size, at 720 and 1080 lines, on 16:9, 16:10 and a very wide screen |
| The hero sheet | 32 Hero menus | Nothing | Show every number the HUD leaves out: health and mana as two numbers each, every condition with its figures, each act's times in seconds |
| The options screen | 28 Settings, 35 Title and system menus | The `aim_mark` option and its two values | Show it among the interface options, with the kit's text size, plain lettering and interface motion |
| The bindings screen | Input and bindings, with 29 | Nothing | Unchanged. The HUD shows what is bound and binds nothing |
| The map | 33 Map | The corner and `map_slot` | Fill the corner with one piece, and say what it shows |

**Text.** The HUD's own keys are under `ui.hud.`:

- `ui.hud.cond_laid` and `ui.hud.cond_replaced`: whole sentences with
  `{hero}`, `{condition}`, `{rank}` and `{source}` in them.
- `ui.hud.cure_weak`: a whole sentence with `{hero}` and `{condition}`.
- `ui.hud.attr_raised`: a whole sentence with `{hero}`, `{attribute}` and
  `{amount}`.
- `ui.hud.cond_immune` and `ui.hud.cond_steadied`: whole sentences with
  `{hero}` and `{condition}`. Conditions gives one answer, `steadied`, both
  for a hero resting after a bar and for a hero that is barred already, so
  `ui.hud.cond_steadied` must read true in both cases and must not say the
  hero is resting or free; for example "{hero} cannot be {condition} again
  yet".
- `ui.hud.key.heroes`, `ui.hud.key.map`, `ui.hud.key.system`: the names of
  the three corner keys, for a reader that speaks them.

Every other word it shows is another system's key: `hero.` for names,
`act.refused.`, `act.broken.` and `act.fizzled`, `cond.` for a condition's
name and rank word, `creature.` for the read. Each refusal sentence is at
most `reason_chars` characters in English.

**Controls.** The HUD has none of its own. With the pointer free, a plate
and a corner key can be clicked; everything a click does can also be done
with a bound action, as Interface foundation's rule 17 requires. On a
controller nothing on the HUD is pointed at.

**Reading without colour, without sound and without motion.** Each of the
three can be taken away and the HUD still says everything: shapes carry
the states, every sound has a shape beside it, and every movement has a
still sign beside it (rule 37).

> **📌 UX Flag — HUD**: This system is the HUD. In Pre-Production, run
> `/ux-design` to create `design/ux/hud.md` from this document **before**
> writing epics, and `/ux-review` on it before `/team-ui`. Stories that
> touch the HUD should cite `design/ux/hud.md`, not this document directly.

## Cross-References

| This Document References | Target GDD | Specific Element Referenced | Nature |
|--------------------------|------------|-----------------------------|--------|
| Pillars 2, 4 and 5; the anti-pillars "not quest markers" and "not enemy scaling" | `design/gdd/game-concept.md` | "each hero's attack or spell is a separate, committed, timeable act"; "must read as too strong before it is fought"; "a 1999 showpiece" | Rule dependency |
| The owner's layout of 2026-12-08 and verdict of 2026-12-12 | `design/art/art-bible.md`, Section 7 and its amendment | "No full opaque bands"; made things; smooth lettering | Ownership handoff: the art bible owns the look |
| "Not the references' screen", items 1 to 11 | `design/art/art-bible.md`, Section 9 | No oval, gem, upright bars, stone, arch; the action shape leads; the four stand together | Rule dependency |
| The state grammar and the one continuous motion | `design/art/art-bible.md`, Sections 3 and 7 | "ready is solid, winding up fills along one axis, spent is hollow, harmed is notched"; "The one continuous motion is the wind-up fill" | Rule dependency |
| The kit, its states and its fences | `design/gdd/interface-foundation.md` | Rules 6, 7, 8 and 9; the kit gains the action shape and the tide mark | Data dependency |
| Frames, units and layers | `design/gdd/interface-foundation.md` | Rules 2, 4, 10, 18 and 23; formula 3; `edge_margin`, `ui_scale` | Data dependency |
| Message lines, prompts and button pictures | `design/gdd/interface-foundation.md` | Rules 25 to 29; formula 6 | Data dependency |
| Text keys, voices and sizes | `design/gdd/interface-foundation.md` | Rules 31 to 37 | Data dependency |
| Cues, motion and the interface clock | `design/gdd/interface-foundation.md` | Rules 41, 42 and 43; `flash_max`, `press_time`, `arrive_time` | Rule dependency |
| Pools, bands, Standing and Down | `design/gdd/heroes-and-party.md` | Rules 7 to 11 and 19; formula 5; the first party of rule 22 | Data dependency |
| What a plate must show for a hero | `design/gdd/heroes-and-party.md` | Visual/Audio Requirements and UI Requirements | Rule dependency. One row is changed here: the mana tube of a hero with no mana |
| Hands, who is up, refusals, cover | `design/gdd/hero-actions.md` | Rules 2 to 5, 7, 9, 14, 20 to 23 and 28; States 1 to 3 | State trigger |
| What a plate must show for a hand | `design/gdd/hero-actions.md` | Visual/Audio Requirements and UI Requirements | Rule dependency. The shield sign is placed over the covering hero's plate, not over the row |
| Who takes a blow, quality, stagger | `design/gdd/hits-damage-and-defence.md` | Rules 14, 15, 21 and 26; UI Requirements | State trigger |
| Conditions on a hero | `design/gdd/conditions.md` | Rules 20, 21 and 22; formula 6; UI Requirements | Data dependency |
| The read | `design/gdd/creature-roster-and-threat-reading.md` | Rules 17, 18, 19 and 23; UI Requirements | State trigger |
| Levels, modes and clocks | `design/gdd/game-flow.md` | The mode table; Running, Staged and Stopped; the interface clock | State trigger |
| Actions, devices and the free pointer | `design/gdd/input-and-bindings.md` | `attack`, `quick_spell`, `hero_pick_1` to `hero_pick_4`, `open_hero_menus`, `open_map`, `open_system_menu`, `free_pointer`; the controller's defaults | Data dependency |
| Nothing by sound alone | `design/gdd/sound-playback-and-mix.md` | Rule 21; the Interface group | Rule dependency |
| The tick's note | `design/gdd/combat-presentation-and-feedback.md` | Rule 12's `ready_steps`, the four notes of the ready cue (ruling R73) | Data dependency |
| The first pictures of this HUD | `prototypes/interface-mockup/README.md` | `shots/1_hud_exploring.jpg`, `shots/1b_hud_plaques.jpg`; finding 3 | Evidence, not a rule |

## Acceptance Criteria

Each criterion names the rule or formula it proves and its type: **Logic**
(an automated unit test), **Integration** (an automated test across
systems, or a documented playtest), **Visual** (a retained screenshot and
a lead's sign-off) or **UI** (a retained screenshot of the screen). Sizes
are in units and positions are on a 16:9 screen of 640 by 360 units unless
a criterion says otherwise.

**Where things are**

- [ ] **AC-01** (rule 1, UI) **GIVEN** the HUD whole in the combat room
  **WHEN** every piece on screen is listed **THEN** each is a piece of
  Interface foundation's kit, the action shape and the tide mark included,
  and all are drawn on the over-world layer.
- [ ] **AC-02** (rule 2, Logic) **GIVEN** a stand-in for Heroes and party
  that answers 108 of 108 for Aldith **WHEN** its answer becomes 54 with no
  announcement and the next frame is drawn **THEN** the tube shows 105 of
  210 pixels, and no frame shows a level between the two.
- [ ] **AC-03** (rule 3, Integration) **GIVEN** a solid blow on Corm resolved
  in a frame **WHEN** that frame is drawn **THEN** it shows the dropped
  tube, the tide mark, the hurt picture and the knock's first position.
- [ ] **AC-04** (rule 4, UI) **GIVEN** the whole HUD at 1080 lines **WHEN**
  it is measured **THEN** the row runs from 163 to 477 with its upper edge
  276 down and its lower edge 8 from the foot; each plate is 74 by 76 with
  6 between; the messages start at 8, 8; the read is centred with its upper
  edge 8 down; the map corner is from 560 to 632 across and 8 to 80 down.
- [ ] **AC-05** (formula 1, Logic) **GIVEN** the starting values **WHEN**
  the row is worked out **THEN** `row_w` is 314 and `row_share` is 0.49 on
  the frame, 640 wide; and with `plate_w` 60 and the starting gap, `row_w`
  is 258 and `row_share` 0.40 (a case of the formula only: with the parts
  of rule 9a at their starting sizes, load refuses a `plate_w` of 60).
- [ ] **AC-06** (formula 1, rule 5, Logic) **GIVEN** data with `plate_w` 80
  and `plate_gap` 8 **WHEN** it is loaded **THEN** it is refused, because
  344 / 640 is 0.54, the starting values are used, and the fault is
  reported.
- [ ] **AC-07** (rule 5, Visual) **GIVEN** the HUD over a lit view **WHEN**
  a screenshot is taken **THEN** world is seen between every two plates,
  nothing joins them, and no lasting piece stands anywhere but the foot and
  the corners.
- [ ] **AC-08** (rule 6, UI) **GIVEN** the reading face at Standard, with a
  reason, the read, three messages, the yoke and the aim mark all showing
  **WHEN** the box from 200 to 440 across and 132 to 228 down is examined
  **THEN** it holds the aim mark and no other piece.
- [ ] **AC-09** (formula 7, Logic) **GIVEN** a frame 360 tall **WHEN** the
  intrusion is worked out for one and two lines at each text size **THEN**
  it is 0, 0, 0, 6, 0 and 18 in the order Standard one and two, Large one
  and two, Largest one and two; and on a frame 400 tall all six are 0.
- [ ] **AC-10** (rule 7, Integration) **GIVEN** the whole HUD with a reason,
  the read and the yoke showing **WHEN** a panel opens **THEN** in that
  frame only the four plates are drawn, a click on a plate does nothing,
  and no plate is moving; **WHEN** a sheet opens **THEN** nothing of the
  HUD is drawn; **WHEN** the level is Staged by a mode that has not asked
  for the plates **THEN** nothing is drawn.
- [ ] **AC-11** (rule 7, Integration) **GIVEN** Corm's `hew` 0.55 s into its
  wind-up, the brass at 45 pixels **WHEN** a panel is opened for five
  seconds and closed **THEN** the brass stands at 45 throughout and rises
  from 45 after.
- [ ] **AC-12** (rule 7, Integration) **GIVEN** a blow landed and a sheet
  opened in the next frame **WHEN** the sheet is closed two seconds later
  **THEN** the HUD is whole in that frame, no plate knocks and no tide mark
  shows.

**The hero plate**

- [ ] **AC-13** (rule 8, UI) **GIVEN** the first party **WHEN** the plates
  are read left to right **THEN** they are Aldith, Corm, Wenna and Tobin;
  and when Corm goes Down his plate holds the same rectangle as before.
- [ ] **AC-14** (rules 9 and 9a, UI) **GIVEN** any plate, with a hero up,
  covering, staggered with motion off, Grave and carrying three conditions
  in turn, and barred **WHEN** its parts are measured **THEN** each is at
  the x, y and size of rule 9a's table, all on the board lie inside it,
  none overlaps another except a part set in another as rule 9a lists (the
  strap over the seat's lozenge, studs and collar among them), and the action shape's seat is the largest part after the
  portrait.
- [ ] **AC-15** (rule 10, UI) **GIVEN** a recorded fight of one minute
  **WHEN** every frame is searched **THEN** no number of health, mana, harm
  or time appears on the HUD. The only digits are those on button pictures.
- [ ] **AC-16** (rule 10, UI) **GIVEN** a hero named with fourteen of the
  letter M **WHEN** the plate is drawn **THEN** the name ends in the
  ellipsis mark inside the strip, and the hero sheet shows it whole; and
  the first party's four names are shown whole.
- [ ] **AC-17** (rule 11, Logic) **GIVEN** each of these cases **WHEN** the
  picture is chosen **THEN** it is as stated: Down and poisoned, down; Ready
  and poisoned, ailing; Winding up and poisoned, acting; Winding up and
  struck 0.2 s ago, hurt; the same struck 0.5 s ago, acting; Grave and
  nothing else, battered (rule 11, row 5; rest only if the owner strikes
  that row, ruling R82 (f)); Whole and nothing else, rest or one of its
  idle variants (rule 11a).
- [ ] **AC-18** (formula 2, Logic) **GIVEN** a tube of 210 pixels **WHEN**
  the level is worked out **THEN** 54 of 108 is 105; 107 of 108 is 208; 1
  of 108 is 2; 998 of 999 is 209; 1 of 999 is 1; 0 is 0; 108 of 108 is 210.
  On a tube of 140, 54 of 108 is 70 and 1 of 108 is 1.
- [ ] **AC-19** (rule 12, UI) **GIVEN** Aldith at 108 of 108 **WHEN** her
  limit becomes 120 **THEN** the tube is the same length and its level is
  189 of 210 in the frame "stat changed" is announced.
- [ ] **AC-20** (rule 13, Logic) **GIVEN** Aldith at 108 of 108 **WHEN** she
  loses 20, and 0.5 s later 10 more **THEN** the level is 171 and then 152;
  the rider stands at 210 from the first loss until 0.8 s after the second;
  and a gain of health at any time shows no rider.
- [ ] **AC-21** (rule 13, Logic) **GIVEN** the rider at 210 and the level at
  171 **WHEN** Aldith is healed to 108 **THEN** the level is 210 and the
  rider is gone in that frame.
- [ ] **AC-22** (rule 14, UI) **GIVEN** the first party **WHEN** the plates
  are drawn **THEN** Aldith, Corm and Wenna have no mana tube and plain oak
  in its place, their plates are the size of Tobin's, and Tobin's tube is
  full; **WHEN** Tobin spends 8 of 66 **THEN** its level is 185 of 210 and
  no rider shows.
- [ ] **AC-23** (rule 14, Logic) **GIVEN** Aldith with a mana limit of 0
  **WHEN** a modifier makes it 10 **THEN** a mana tube is drawn from that
  frame, at the level of her mana.
- [ ] **AC-24** (rule 15, Visual) **GIVEN** Aldith, limit 108 **WHEN** her
  health is 55, 54, 27 and 55 again **THEN** the board's upper edge is
  whole, has one bite, has two bites and a staple, and is whole, each in
  the frame "band changed" is announced; and the three edges are told apart
  as black shapes on white.
- [ ] **AC-25** (rule 16, Integration) **GIVEN** a solid blow that falls on
  Corm alone **WHEN** it resolves **THEN** plate 2 is driven down 2 units
  and is back within 0.12 s in at most three positions, and no other plate
  moves; a glancing blow drives it 1 and a telling blow 4. And **GIVEN** a
  reach strike that takes Corm Down, and in the same frame a later direct
  strike that names Corm, which touches him and takes nothing, since Corm
  went Down earlier in that frame (Hits, rules 10, 14 and 27; rulings R72
  and R91) **WHEN** the second resolves **THEN** it is not a blow, and it
  changes nothing on plate 2: no tube change, no tide mark, no hurt picture
  and no knock.
- [ ] **AC-26** (rule 16, Logic) **GIVEN** blows on Corm at 0, 0.1, 0.2 and
  0.34 s **WHEN** they resolve **THEN** the tube drops four times, each in
  its own frame, and a knock begins at 0 and at 0.34 s only.
- [ ] **AC-27** (rule 16, Logic) **GIVEN** Wenna Poisoned **WHEN** the
  condition ticks **THEN** her tube drops, the rider stands and the hurt
  picture shows, and her plate does not move. And **GIVEN** the party
  lands after a fall of 6 m (a direct strike with the reason `fall`)
  **WHEN** it resolves **THEN** each Standing hero's tube drops, the rider
  stands and the hurt picture shows, and no plate moves. And **GIVEN** a
  return to safe ground that costs health (a direct strike with the reason
  `return`) **WHEN** it resolves **THEN** the same holds: tubes drop, riders
  stand, hurt pictures show, and no plate moves.
- [ ] **AC-28** (rule 17, Integration) **GIVEN** Corm 0.55 s into `hew`
  **WHEN** a blow staggers him **THEN** plate 2 is driven down 6 units and
  is back within 0.3 s in three positions, it does not also knock, the
  action shape is the notched lozenge with brass at 45 pixels and four
  studs, and a message names Corm, the act and the cause.
- [ ] **AC-29** (rule 17, Logic) **GIVEN** Corm Ready **WHEN** he is
  staggered **THEN** the plate reels, the hurt picture holds 0.3 s, and the
  action shape stays Ready.
- [ ] **AC-30** (rule 18, UI) **GIVEN** Wenna **WHEN** she goes Down
  **THEN** in that frame her plate shows the down picture, an empty seat
  with no studs, an empty tube and two bites, in the same rectangle;
  **WHEN** she is raised, with `rise_time` 3.0 s **THEN** in that frame the
  tube shows her health and the seat is Spent with four studs; 1.0 s later
  it has three and 2.0 s later two; and no strap shows.

**The action shape**

- [ ] **AC-31** (rule 19, Visual) **GIVEN** the seven looks drawn at 44 by
  60 pixels as black shapes on white **WHEN** a viewer who has seen the
  table once is shown each **THEN** every look is named correctly.
- [ ] **AC-32** (formula 3, rule 20, Logic) **GIVEN** `hew`, wind-up 1.1 s,
  on a lozenge of 90 pixels **WHEN** the fill is worked out **THEN** it is
  0 at 0 s, 45 at 0.55 s and 89 at 1.09 s; in the frame of the release the
  look is Spent; and no frame shows 90 while the hand is Winding up.
- [ ] **AC-33** (rule 20, Integration) **GIVEN** the same act run at 30 and
  at 144 frames a second **WHEN** the frame nearest 0.55 s of world time is
  examined in each **THEN** the brass is within one pixel row of formula 3
  for that frame's own elapsed time.
- [ ] **AC-34** (formula 4, Logic) **GIVEN** a recovery of 1.8 s **WHEN**
  the steps are worked out **THEN** they are 4 with 1.8 and with 1.36 s
  left, 3 with 1.35, 1 with 0.45 and 1 with 0.01; and for a hold of 3.0 s
  they are 2 with 0.76 s left and 1 with 0.75.
- [ ] **AC-35** (rule 21, UI) **GIVEN** a hand Recovering **WHEN** any
  frame is examined **THEN** at least one stud shows; a Down hero shows
  none; the Broken look lasts from "act broken" to "hand changed" to
  Ready; and the recovery after that hero's next unbroken act shows Spent.
- [ ] **AC-36** (rule 21, Logic) **GIVEN** a recovery of 1.8 s with 1.0 s
  left, showing 3 studs **WHEN** a use from a menu makes it 2.8 s with
  2.0 s left **THEN** the studs follow formula 4 with the new figures: 3.
- [ ] **AC-37** (rule 22, Integration) **GIVEN** Tobin Recovering **WHEN**
  he is Dazed **THEN** the strap is over the seat in the frame "mark
  gained" is announced and the studs go on counting under it; **WHEN**
  "mark lost" is announced **THEN** the strap is gone in that frame; and a
  Down hero shows no strap.
- [ ] **AC-38** (rule 23, Integration) **GIVEN** Aldith up **WHEN** "up
  changed" names Corm **THEN** in that frame the yoke is on plate 2 and on
  no other and plate 2's brass is brighter; **WHEN** nobody is up **THEN**
  no plate carries the yoke; and no frame shows two brass hands.
- [ ] **AC-39** (rule 24, UI) **GIVEN** Tobin up **WHEN** his mana is 5
  **THEN** the right glyph is Unavailable with the stroke and the left is
  not; **WHEN** his mana is 8 **THEN** both are at rest; **WHEN** the
  active device changes **THEN** both pictures change within 0.10 s and
  the yoke keeps its width.
- [ ] **AC-40** (rule 24, Integration) **GIVEN** Tobin up with 5 mana
  **WHEN** `quick_spell` is pressed **THEN** plate 4 moves 2 units to the
  left, toward the centre of the row, and back once within 0.12 s, the say line shows the `no_mana`
  sentence, and the refusal cue is asked for; **WHEN** it is pressed ten
  times in one second **THEN** no more than three jolts begin; **WHEN** a
  blow lands on Tobin at 0, a press is refused at 0.13 and a blow lands at
  0.34 **THEN** knocks begin at 0 and 0.34 and no jolt begins, and in any
  second no more than three knocks and jolts together begin.
- [ ] **AC-41** (rule 25, Integration) **GIVEN** Aldith's `stand_over`
  **WHEN** it is released **THEN** the shield sign is on plate 1 and the
  collar has four pieces; a piece goes every 0.375 s; a blow that falls on
  Aldith knocks the plate and the sign together; and the sign is gone in
  the frame the hold ends.
- [ ] **AC-42** (rule 26, UI) **GIVEN** keyboard and mouse active **WHEN**
  the plates are drawn **THEN** each name strip carries its pick key;
  **GIVEN** a controller with the default bindings **THEN** no pick key and
  no "not bound" tile is drawn on any plate.
- [ ] **AC-43** (rule 26, Integration) **GIVEN** the pointer free and Wenna
  ready **WHEN** plate 3 is clicked **THEN** Hero actions receives a pick
  of slot 3, the plate shows Pressed for 0.06 s and the yoke is on plate
  3; **WHEN** a Down hero's plate is clicked **THEN** the pick is refused,
  the plate jolts and the say line says why; **WHEN** the room between two
  plates is clicked **THEN** nothing happens; and `navigate` moves nothing
  on the HUD.

**Conditions and words**

- [ ] **AC-44** (formula 5, Logic) **GIVEN** a hero with 0, 1, 2, 3 and 10
  conditions **WHEN** the marks are worked out **THEN** 0, 1, 2, 2 and 2
  show, and the tally stands for the last two only.
- [ ] **AC-45** (rule 27, Integration) **GIVEN** Tobin Dazed, Poisoned and
  Hobbled **WHEN** his plate is drawn **THEN** it shows the two that
  Conditions lists first, each with the pips of its rank and the clock
  steps Conditions gives in that frame, and the tally; and a click on a
  mark is a click on the plate.
- [ ] **AC-46** (rule 28, Integration) **GIVEN** a prompt on the say line
  **WHEN** a press is refused **THEN** the reason replaces it in that frame
  and shows for Interface foundation's message time; the same refusal
  again starts the time again; a different one replaces the words; and
  when the time ends the prompt is back. With nothing to say, no slip is
  drawn.
- [ ] **AC-47** (rule 29, Integration) **GIVEN** each of "condition laid"
  on a hero, "condition replaced" on a hero, a cure answered "too strong",
  a fizzled release, "act broken", "attribute raised", and "condition not
  laid" on a hero because immune and because steadied **WHEN** it is
  announced **THEN** one message is asked for, with the key and the values
  of rule 29's table; and "condition renewed", "condition ticked",
  "condition ended", a blow, "hero down" and "up changed" ask for none.
- [ ] **AC-48** (rule 29, UI) **GIVEN** three messages **WHEN** they show
  **THEN** they are stacked from 8, 8 downward, the newest lowest, each on
  its own slip, none wider than 200.
- [ ] **AC-49** (rule 30, Integration) **GIVEN** a Hedge-slinger that is
  Hale **WHEN** "read began" is announced **THEN** in that frame the tag
  shows its name and its standing word and no hurt word; **WHEN** "read
  changed" says Hurt **THEN** the hurt word is added in that frame;
  **WHEN** "read ended" is announced **THEN** the tag is gone in that
  frame. The tag is in the same place wherever the creature is on screen,
  and no sound is asked for.
- [ ] **AC-50** (rule 30, Visual) **GIVEN** the tag for a creature whose
  standing is "Not today" and the tag for one that is "Slight" **WHEN**
  the two are compared **THEN** they differ only in their words.
- [ ] **AC-51** (formula 6, Logic) **GIVEN** these cases **WHEN** the
  height is worked out **THEN** one line at Standard on the say line is
  24; one line at Standard on the read is 16; two lines at Largest on a
  message are 52; two lines at Large on the say line are 40; one line at
  Largest on the say line is 28.
- [ ] **AC-52** (rule 31, UI) **GIVEN** the reading face at Largest and
  words 40% longer than the English **WHEN** a reason, the read and three
  messages show **THEN** no word is cut, shrunk or under another piece;
  the say line has grown upward and the others downward; and no lasting
  piece has moved.
- [ ] **AC-53** (formula 8, Logic) **GIVEN** message slips of these heights
  **WHEN** the number shown is worked out **THEN** 16, 16, 16 gives 3; 52,
  52, 52 gives 2; 28, 52, 28 gives 3; 40, 40, 40 gives 2; and a single slip
  of 148 gives 1.
- [ ] **AC-54** (rule 28, Logic) **GIVEN** the English table **WHEN** every
  `act.refused.` sentence is measured with the longest hero name of the
  first party in it **THEN** none is longer than `reason_chars`.

**The rest**

- [ ] **AC-55** (rule 32, Integration) **GIVEN** the option at "When
  aiming" **WHEN** Wenna is up and ready **THEN** the aim mark shows;
  **WHEN** Aldith is up and no hero is winding up a shot or an aimed burst
  **THEN** it does not; **WHEN** Aldith is up and Tobin is winding up
  `kindle` **THEN** it shows; **WHEN** Tobin is up with 5 mana **THEN** it
  does not. With the option at "Always" it shows whenever the HUD is
  whole and the view is at the eyes (AC-79).
- [ ] **AC-79** (rule 32, Integration with Party movement and camera)
  **GIVEN** the option at "Always" and a view that is returning to the eyes
  after a staged moment (Party movement and camera, rule 20) **WHEN** the
  HUD presents in any frame of the return **THEN** no aim mark is drawn;
  **AND** in the frame after the return ends the aim mark is drawn.
- [ ] **AC-56** (rule 33, UI) **GIVEN** a build with no map **WHEN** the
  HUD is examined in every state, the reading face at Largest included
  **THEN** no HUD piece is drawn from 560 to 632 across and 8 to 80 down,
  and no `open_map` key is shown.
- [ ] **AC-57** (rule 34, Integration) **GIVEN** the pointer free **WHEN**
  the system menu's key is clicked **THEN** what `open_system_menu` does
  happens; the key is at least 16 by 16; and a key whose action cannot be
  taken is drawn Unavailable in its place.
- [ ] **AC-58** (rule 35, UI) **GIVEN** a recorded fight of five minutes
  against all four kinds **WHEN** it is checked against rule 35's list
  **THEN** none of its eight things appears in any frame.
- [ ] **AC-59** (formula 9, rule 36, Logic) **GIVEN** the starting pieces
  with all three corner keys **WHEN** the cover is worked out **THEN** it
  is 0.106 without the map corner and 0.129 with it; and a further lasting
  piece of 6,000 square units is refused, because 35,624 / 230,400 is
  0.155. **GIVEN** the combat room's pieces, with one corner key, **THEN**
  it is 0.102.
- [ ] **AC-60** (rule 37, Integration) **GIVEN** interface motion off
  **WHEN** a hero is struck, staggered in a wind-up, and refused a press
  **THEN** no plate moves by a pixel, and the tide mark, the hurt picture,
  the Broken look and the reason all show.
- [ ] **AC-61** (rule 37, Integration) **GIVEN** a plate in mid-knock with
  the hurt picture showing **WHEN** a panel opens **THEN** from that frame
  the plate is in its place and shows no hurt picture, and it is still
  when the panel closes.
- [ ] **AC-62** (rule 38, Integration) **GIVEN** a recorded fight **WHEN**
  every sound the HUD asked for is listed **THEN** each is in the
  Interface group; and a step, a pick and a change of who is up caused by
  an act each asked for the tick, at the new hero's slot.
- [ ] **AC-63** (rule 39, UI) **GIVEN** the options screen **WHEN** the
  interface options are read **THEN** `aim_mark` is there with two values
  and "When aiming" chosen, and there is no option to scale, fade or hide
  the HUD.
- [ ] **AC-64** (rule 40, Logic) **GIVEN** the names of rule 40 **WHEN**
  each is asked for **THEN** each answers with one piece and its place on
  screen; and every `ui.hud.` key of UI Requirements has words in the
  English table.
- [ ] **AC-65** (rule 41, Integration) **GIVEN** the combat room, on any
  machine, with the test hook counting the HUD's work **WHEN** a fight of
  one minute is run **THEN** in every frame each plate is drawn again only
  if something it shows changed in that frame, so a frame in which nothing
  changed draws no plate again; and each value the HUD shows is asked of
  its owner at most once in a frame.
- [ ] **AC-66** (rule 42, Integration) **GIVEN** a save made in a fight
  **WHEN** it is examined **THEN** it holds nothing of the HUD's; and when
  it is loaded the first frame's HUD matches what the systems say.
- [ ] **AC-67** (the yardstick, Visual) **GIVEN** a window of 1280 by 720
  **WHEN** the HUD is examined **THEN** the lozenge is 44 by 60 pixels, a
  mark and a glyph are 24, and a tester told the looks once names each
  hand's state from a screenshot.
- [ ] **AC-68** (Tuning Knobs, Logic) **GIVEN** data that breaks each line
  of "What must hold between them" in turn **WHEN** it is loaded **THEN**
  each is refused and reported, and the starting values are used.
- [ ] **AC-69** (Edge Cases, Integration) **GIVEN** the Fordbeast's stamp,
  which falls on all **WHEN** it lands on four Standing heroes **THEN**
  four plates begin a knock in the same frame, each by its own blow's
  quality.
- [ ] **AC-70** (rule 41, Integration, ADVISORY until the reference machine
  is named in the Milestone 1 architecture record (performance budget))
  **GIVEN** the combat room on the reference machine **WHEN** the HUD's work
  is measured over a fight of one minute **THEN** no frame's is above
  `hud_frame_ms`, 0.5 ms.
- [ ] **AC-71** (rule 30, Integration) **GIVEN** a read of a creature that
  bears three conditions and is steadied **WHEN** the tag shows **THEN**
  4 units after the words it carries the two heaviest conditions' marks at
  `mark_size`, edge to edge, the tally for the third, 2 wide, with no gap
  after them, and the "steadied" pin, 6 by 12, 2 units after the tally;
  and the words' width + 38 is no more than `read_w_max`. **GIVEN** a
  steadied creature that bears one condition **THEN** the pin stands 2
  units after its mark; **GIVEN** a steadied creature that bears none
  **THEN** the pin stands 4 units after the words. **GIVEN** a read of a
  creature that bears none and is not steadied **THEN** the tag carries no
  mark. **GIVEN** a read that carries no standing, of a
  creature that is Hurt **WHEN** the tag shows **THEN** it shows the name
  and the hurt word; of one that is not hurt, the name alone.
- [ ] **AC-72** (rule 38, Integration) **GIVEN** `up_cue_auto` On **WHEN**
  Corm, who is up, releases an act and who is up passes by itself to
  Wenna in slot 3 **THEN** the tick is asked for once, at slot 3, in the
  frame of the change. **GIVEN** `up_cue_auto` Off **WHEN** the same
  happens **THEN** no tick is asked for; **WHEN** the player then steps to
  the next hero **THEN** the tick is asked for at that hero's slot.
- [ ] **AC-73** (rule 28, Integration; blocked until 5 Interaction is
  written) **GIVEN** every interaction prompt that 5 Interaction supplies,
  in English **WHEN** each is measured **THEN** none is longer than
  `reason_chars`, 35 characters.
- [ ] **AC-74** (rule 38, Integration) **GIVEN** Aldith up, and who is up
  changed to Wenna in slot 3 and, two frames later, to Tobin in slot 4
  **WHEN** the requests reach Sound **THEN** the tick is asked for twice,
  once in each frame, the first at slot 3 with the pitch of slot 3's
  `ready_steps` note (7 semitones above slot 1: 1.50) and the second at
  slot 4 with slot 4's (10 semitones: 1.78), and both play: neither is
  dropped by a gap. **GIVEN** two changes of who is up in one frame
  **THEN** one tick is asked for, at the slot and note of the hero up at
  the end of the frame. **GIVEN** the tick's definition **THEN** it states
  `min_gap` 0 and takes `pitch`.
- [ ] **AC-75** (rule 7, Integration) **GIVEN** the combat room and the
  last Standing hero put Down **WHEN** Game flow's stand-in Defeat is in
  its Watching phase **THEN** the four plates, each in its Down shape, are
  drawn in every frame of the whole `party_down_hold`, 1.5 s, and no other
  piece of the HUD is drawn; **WHEN** Defeat moves to its Menu phase
  **THEN** nothing of the HUD is drawn; **WHEN** "Try again" has loaded
  the room **THEN** the plates show the party built anew, every hero
  Standing with full health and mana, and no plate shows a raise.
- [ ] **AC-76** (rule 11a, formula 10, Logic; ruling R82) **GIVEN** plate 2
  resting, with interface motion on and its generator seeded 2 **WHEN** the
  HUD runs for 120 s of the interface clock, twice **THEN** the two lists of
  idle variants and the frames they begin in are the same; every blink
  lasts `idle_blink_time` and every glance `idle_glance_time`; every blink
  gap is 3 to 7 s and every glance gap 8 to 20 s; no blink shows while a
  glance shows; and no sound is asked for. **GIVEN** plates 1 and 2, seeded
  by their slots **THEN** their lists differ. **GIVEN** `rest_left` showing
  and a blow on that hero **THEN** the hurt picture shows in the frame of
  the blow; **GIVEN** `rest_blink` showing and the hero's hand entering
  Winding up **THEN** the acting picture shows in that frame. **GIVEN**
  interface motion off **THEN** over 120 s only the rest picture shows.
- [ ] **AC-77** (rule 11a, UI; ruling R82) **GIVEN** each hero's plate at
  the smallest window **WHEN** each of the rest picture, `rest_left`,
  `rest_right`, `rest_blink`, `rest_shift` and, while it is proposed,
  `battered` is shown on it **THEN** a retained screenshot of each is in
  `production/qa/evidence/`; laid over the rest picture, each idle variant
  lines up with it exactly and differs only in the eyes, the lids or a very
  slight change of the face; and a lead signs that the change is very
  slight.
- [ ] **AC-78** (rules 16, 17 and 24, States 4, Logic; ruling R83)
  **GIVEN** a fixed script, kept as a test fixture, of 200 blows, refusals
  and staggers on Corm's plate at uneven times over 60 s, with interface
  motion on **WHEN** the movements begun are listed **THEN** no two begin
  less than `knock_gap` apart and no span of 1.0 s holds more than
  `flash_max`, 3. **GIVEN** a blow at 0, a stagger at 0.1 s and blows at
  0.44 and 0.78 s **THEN** the plate knocks at 0, 0.44 and 0.78 and begins
  no reel, and the hurt picture shows from 0.1 s for at least
  `plate_reel_time`. **GIVEN** the same with motion off and staggers at 0
  and 0.2 s **THEN** the cleat shows from 0 for `plate_reel_time` and no
  second cleat begins at 0.2 s.

**What the `qa-lead` lens found**

- Fifty-two of the criteria can be automated, because the HUD reads everything
  from other systems and those can be stood in for. The tests need a way
  to ask the HUD what it drew: each piece's rectangle, look and level in a
  frame. That is rule 40's naming and must be built with the HUD, not
  after it.
- AC-24, AC-31, AC-50 and AC-67 depend on drawings that do not exist. They
  are written so that the art can fail them: black shapes on white, at the
  smallest size.
- AC-65 counts work and passes or fails on any machine. AC-70 holds the
  time budget and is advisory until the reference machine is named in the
  Milestone 1 architecture record (performance budget); it is not counted
  among the passable criteria until then.
- AC-15 and AC-58 are checks of absence over a recording. A tester's
  checklist is enough; an automated search for digits would also catch
  the pick keys.
- Nothing here tests whether the HUD is "beautiful". That is the owner's
  judgement, and Game Feel's last two criteria ask for it.

## Open Questions

The project has no dates, so each deadline is the piece of work that needs
the answer. The first ten are the owner's: each is a decision made here
without asking, on the standing instruction to decide and write it down.

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|------------|
| Does a hero in the Grave band show `battered` in place of rest (rule 11, row 5)? | The owner | Before the portraits are painted | Open. Proposed by the coordinating agent in ruling R82 (f), not yet seen by the owner. Heroes and party already carries the proposal; if the owner strikes it, both documents go back to "Grave is shown by the plate" |
| Four separate boards, or one rail? This document chooses four, standing together and under half the width (rule 5). Both pictures were sent and neither was answered | The owner | Before `/ux-design` for the HUD | Open. Decided here as four boards |
| Is this HUD "beautiful" and of the game's world? The owner refused the first interface. No picture exists of this layout: the mock-up's boards stand further apart and it has no yoke, studs, bites or tide mark | The owner, with the art director | Before `/ux-design`: a new picture of the HUD by these rules | Partly answered 2026-12-12. Of the second mock-up the owner said "map and compass looks bad. rest is really cool": the boards, the painted likenesses, the brass shape, the tubes and the slips are the style meant. Still open: this layout has no picture of its own, and the redrawn map is unseen |
| No numbers on the plates (rule 10). The party games this one looks back to show them. Keep them off, or add an option that letters health and mana on the tubes? | The owner | The combat room's first playtest | Open. Decided here as none |
| A hero with no mana has no second tube (rule 14), against Heroes and party's first ask | The owner | Before `/ux-design` | Open. Decided here; Heroes and party's row is marked |
| The band is shown by bites broken out of the board (rule 15). Is a broken board a thing the owner wants to look at for a whole fight? The other way is a second frame round the portrait | The owner, with the art director | The new picture | Open |
| The read is one line of words at the head of the picture and nothing else (rule 30). Creature roster and threat reading's first concern stands here too: the owner's verdict on the interface may overrule a word on vellum | The owner | The combat room's first playtest | Open |
| An aim mark only when a press would aim (rule 32), with "Always" as an option | The owner | The combat room's first playtest | Open. Decided here |
| The corner keys (rule 34) are this document's reading of "some nice trims and buttons". Which buttons, if any? | The owner | Before `/ux-design` | Open. Decided here as three |
| The map in the upper right (rule 33). The owner said "most likely" | The owner | When 33 Map is designed | Open. The corner is kept |
| The plates stay in view under a panel and go under a sheet or a staged mode (rule 7) | The owner | When the first panel is built (15 or 38) | Open. Decided here |
| Are the seven looks of the action shape told apart at 44 by 60 pixels, in the corner of the eye, in a fight? The whole of Pillar 4's reading rests on it | The art director, in the combat room | The combat room's first playtest (AC-31, AC-67) | Open |
| Are two marks enough (rule 27)? A third needs a wider plate and a row over half the width | `ux-designer` | The first fight with three conditions on one hero | Open |
| With no words on the yoke (rule 24), does a new player learn what each button does for each hero? The other way is the act's name beside each glyph | 41 Onboarding, with `ux-designer` | When 41 is designed | Open |
| A stagger that breaks no act has no still sign on the HUD when motion is off (rule 17). Is 31's cue and its visible equal enough? | 42 Accessibility options, with 31 | When 31 is designed | Answered 2026-12-12 by `design/gdd/combat-presentation-and-feedback.md`, rule 34: with motion off the plate carries an iron cleat for `plate_reel_time`, written into rule 17 here. No picture of the cleat exists |
| Where do captions and the marks that stand for sounds go (rule 36)? | 42 Accessibility options | When 42 is designed | Open |
| The cues for a hero ready, a broken act and the two bands, and the mark at the edge of the picture for a blow's side | 31 Combat presentation and feedback | When 31 is designed | Answered 2026-12-12 by `design/gdd/combat-presentation-and-feedback.md`: the ready cue at four pitches (its rules 12 and 21), the break cue (19), the two band cues, each once on entering its band (35), and the edge mark, an iron wedge on the left or right edge (29), which has a row in rule 4 here |
| Heroes and party allows a name of 14 characters. The strip holds about twelve small capitals beside a pick key. Shorten `hero_name_max`, or accept the ellipsis mark on a few names? | Heroes and party, with 19 Party creation | When the UX spec has measured the lettering | Open. Names that do not fit end in the ellipsis mark |
| Eleven painted pictures for each hero (six before ruling R82's four idle variants and its proposed `battered`). How many heroes can a player choose from, and who paints them? Today's are stand-ins from museum paintings in the public domain | The art director, with 19 | Before the vertical slice | Open |
| Not drawing a pick key that is not bound (rule 26) departs from Interface foundation's rule 28, which draws the "not bound" tile | 29 Interface foundation's next review | `/design-review` of both documents | Open. Deliberate; both documents say so |
| A message may now wrap (rule 31). Interface foundation's rule 25 was amended with this document | 29 Interface foundation's next review | `/design-review` of both documents | Open |
| While a reason shows, an interaction prompt is hidden for two to four seconds (rule 28). Is that ever in the player's way at a door in a fight? | 5 Interaction | When 5 is designed | Open |
| `hud_frame_ms`, 0.5 ms, and the machine it is measured on | The technical director | The Milestone 1 architecture record (performance budget) | Open. A proposal; AC-70 is advisory until the machine is named, and AC-65 counts work on any machine |
| How the interface layer is drawn at screen resolution over the world picture, and how a test asks the HUD what it drew | The technical director | An architecture decision record before the HUD's first story | Open |
| Should the plates show in Defeat, so the four Down faces are the last thing seen? | 15 Rest shrines, defeat and return | When 15 is designed | Open for 15's Defeat. Rule 7 lets a mode ask. In the combat room the stand-in Defeat asks, in its Watching phase (ruling R74; see the row below) |
| The refusal sentences and the interaction prompts must fit `reason_chars`, 35 characters, in English (formula 7) | The writer | When the `act.` table is written | Open |
| A permanent rise of an attribute is the reward Pillar 3 is built on, and here it is one passing line among lines about poison (rule 29). Should the hero's plate carry a sign until the hero sheet is next opened? | 23 Placed rewards and loot, with the owner | When 23 is designed | Open |
| A read with no standing (rule 30) | Cross-document review | — | Decided 2026-12-12 at the cross-document review (ruling R32); it stands until the owner overrules it: the tag shows the name, and the hurt word if there is one, as Creature roster and threat reading's rule 18 says |
| Who is up is heard (rule 38) | Cross-document review | — | Decided 2026-12-12 at the cross-document review (ruling R38); it stands until the owner overrules it: the tick plays on every change of who is up, the automatic change after an act included, at the new hero's slot; `up_cue_auto` (On; Off allowed) lets the combat room turn the automatic one off. Combat presentation and feedback's rule 22 is unchanged |
| What follows the party's fall in the combat room (Edge Cases) | Cross-document review | — | Decided 2026-12-12 at the cross-document review (ruling R36); it stands until the owner overrules it: Game flow's stand-in Defeat (its rule 11b), until 15 Rest shrines, defeat and return adds its own |
| The plate's layout (rule 9a): every part placed on the 74 by 76 board; to fit, the portrait's picture is 38 by 47 (was 48 high), the two marks sit edge to edge, and the tally is a brass bar 2 by 12 at the row's end | The owner, with `ux-designer` | Before `/ux-design` for the HUD | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| The yoke stands flush with the plate's right edge, and the bites are 6 wide and 3 deep at x 4–10 and 16–22, so no bite is ever under the yoke (rules 4, 9a, 15) | `ux-designer` | Before `/ux-design` for the HUD | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| A raised hero's seat starts at four studs and follows formula 4 over `rise_time`; a raised hero shows no strap (States 3, Edge Cases) | Hero actions, with `ux-designer` | Before `/ux-design` for the HUD | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| Knock, jolt and reel share one `knock_gap` per plate (rules 16, 17 and 24), so a plate begins at most `flash_max` of them in a second | `ux-designer` | The combat room's first playtest | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule. Widened 2026-12-12 at the closing check (ruling R83); it stands until the owner overrules it: the reel and, with motion off, the cleat share the gap too; a stagger inside the gap begins no reel and no cleat and is told by the hurt picture, the broken shape and 31's cue (AC-78) |
| What size and place has the "steadied" pin on the read, and does the tag fit `read_w_max` (rule 30)? | Coordinating agent | — | Decided 2026-12-12 at the closing check (ruling R84); it stands until the owner overrules it: brass, 6 by 12 units, no lettering, last on the tag; the words' width + 4 + `marks_shown` × `mark_size` + 2 + 2 + 6 ≤ `read_w_max` (AC-71) |
| How tall can the edge frame be (formula 7)? | Coordinating agent | — | Decided 2026-12-12 at the closing check (ruling R88): the edge frame is `canvas_h` high, 360 to 480 units, the screens from 4:3 to 32:9 (Interface foundation, rule 5 and formula 3). Named `canvas_h` since ruling R91: `frame_h` is the sheet frame's height, always 360 |
| Rule 7 is read in order, first row that holds, so every level, screen and base mode has one answer; under a panel or notice, or with the world Stopped and no screen, the plates are drawn from what the systems say now | The owner | When the first panel is built | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| A prompt is held to `reason_chars` as a reason is, and `reason_chars` is lowered from 36 to 35 so that 35 × 1.4 = 49 fits the 50 a line holds at Large (rule 28, formula 7) | 5 Interaction, with the writer | When 5 is designed | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| A single message taller than the stack is shown whole and may reach into the clear middle at Largest; rule 6 now names it as its second accepted case | `ux-designer` | Before `/ux-design` for the HUD | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| The "Always" aim option is an accepted exception to rule 35's "no mark in the middle" | The owner | The combat room's first playtest | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| No aim mark while the view is lent or returning (rule 32; AC-79): the middle of the picture is then off the view line (ADR-0017) | Coordinating agent | Before the HUD's first story | Decided 2026-12-13 by ruling R99, a small design change; the owner may overrule |
| What the HUD counts as a blow (rule 16) | Coordinating agent | — | Decided 2026-12-12 after the second review (rulings R49 and R48): a blow is a hit of a reach, shot or burst strike whose harm taken is above 0, and only a blow knocks a plate; a hit of a direct strike (a condition's burn, a fall with the reason `fall`, a return with the reason `return`, a trap) moves the tube, the tide mark and the hurt picture and does not knock; a hit whose harm taken is 0 moves nothing on the plate. It stands until the owner overrules it |
| AC-65 split per the coordinating agent's ruling: AC-65 counts redraws and asks per frame on any machine; AC-70 holds the 0.5 ms budget, advisory until the reference machine is named | The technical director | The Milestone 1 architecture record (performance budget) | Decided 2026-12-12 at revision after independent review, by the agent team; the owner may overrule |
| What limits the tick for who is up (rule 38)? | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R70); it stands until the owner overrules it: a gap in Sound counts by name, so the tick's definition states `min_gap` 0 and the HUD keeps its own limit, at most one tick a frame, for the last change of who is up in that frame (AC-74) |
| At what pitch is the tick for who is up (rule 38)? | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R73); it stands until the owner overrules it: at the new hero's slot's `ready_steps` note, the note Combat presentation and feedback's ready cue uses (its rule 12), so the ear hears the same four notes for "ready" and "up"; the definition takes `pitch` (AC-74) |
| Are the plates shown while the party's fall is watched (rule 7)? | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R74); it stands until the owner overrules it: yes; the stand-in Defeat asks for the plates in its Watching phase, so the four Down plates are the visible equal of the fall cue for the whole `party_down_hold` (AC-75) |
| What do the plates show after "Try again" (Edge Cases)? | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R69); it stands until the owner overrules it: "Try again" builds the party anew, as at launch, so the plates show every hero Standing and full and no raise is shown (AC-75) |
| What does Combat presentation and feedback show for a hit of harm 0 on a hero (rule 16)? | Coordinating agent | — | Decided 2026-12-12 after the second cross-document run (ruling R66, read with R49); it stands until the owner overrules it: nothing, since its rules 29 to 33 are for blows and a blow's harm is above 0; on a creature its immune cue and puff (its rule 23) still tell it. AC-25's harm-0 case is a test act whose highest harm is 0, since heroes have no immunities |
