# HUD Design

> **Status**: In Design (revised after independent review, 2026-12-12)
> **Author**: ux-designer (agent), on the owner's standing instruction to decide
> **Last Updated**: 2026-12-12
> **Version**: 1.1
> **Template**: HUD Design
> **Platform Target**: PC (Steam, Epic); keyboard and mouse primary, controller
> in full; no touch
> **Governing GDD**: `design/gdd/hud.md` (Approved, as it stands at commit
> `6cdc97d`, after ruling R95). This spec draws that document. It adds no rule
> except H2 and H4, which are layout choices the GDD leaves open, and it
> changes no figure. Every figure here is a knob of that GDD, of
> `design/gdd/interface-foundation.md` or of
> `design/gdd/combat-presentation-and-feedback.md`, named where it is used.
> **Related**: `design/ux/interaction-patterns.md` (the patterns named below),
> `design/accessibility-requirements.md` (the Standard tier),
> `design/gdd/combat-presentation-and-feedback.md` (the edge mark, harm chips
> and the four fight options), `design/art/art-bible.md` (Section 9, Section 7,
> the amendment of 2026-12-12)
> **Nearest picture**: `prototypes/interface-mockup/shots/1b_hud_plaques.jpg`,
> with the boards further apart than rule 4 puts them

Units throughout are interface units: one unit is `ui_scale` screen pixels,
2 at 720 lines and 3 at 1080 (Interface foundation, rule 2). "HUD rule n" and
"HUD formula n" are `design/gdd/hud.md`; "IF" is Interface foundation; "CPF" is
Combat presentation and feedback.

---

## HUD Philosophy

The picture is the subject; the HUD is four painted boards at its foot and
a few slips that come and go. The owner's words set the frame: "4 hero
portraits with health bars on the bottom. Map most likely in the top right.
Some nice trims and buttons. No full opaque bands." Everything is made of
the world's own things (oak, brass, glass, vellum, ink), lit by one light, so
the HUD looks like it belongs in the room rather than over it. No piece has a
keyline or a flat fill (HUD Visual/Audio Requirements, "Made things").
Lettering is outline faces drawn smooth at the size shown; no letter shows a
pixel (IF rule 35; the owner's "font too pixelated").

Three commitments follow from the GDD, and this spec keeps them:

1. **The four hands lead.** Each hero's action shape is the largest thing on
   a plate after the face, and the plates are read in one glance (HUD rules 9,
   19; Player Fantasy).
2. **Seen, not read.** No figures of health, mana or harm and no seconds;
   levels are tubes, clocks are steps, bands are silhouettes (HUD rules 10,
   15, 21).
3. **Three places for words, sorted by who spoke**: the player's own press
   (the say line, above the party), the game (the messages, upper left), the
   thing looked at (the read, top centre) (HUD rules 28 to 30; Lenses).

What the HUD will never show is listed in HUD rule 35 and is a decision, not
a gap: no number of health, mana or harm; nothing on a creature; no compass,
quest mark or distance; no "fight begun" sign; no tint or red wash; no second
copy of the hands near the middle.

---

## Information Architecture

### Full Information Inventory

| Information | Source | Shown by | Category |
|---|---|---|---|
| Each hero's name | Heroes and party | Name strip (HUD rule 10) | Lasting |
| Each hero's face and state (rest, acting, hurt, ailing, addled, battered, down) | Heroes and party, Hero actions, Conditions | Portrait, by picture swap (HUD rule 11) | Lasting |
| Idle life on the faces | HUD's own timers | Idle variants (HUD rule 11a) | Lasting, carries no information |
| Health level | Heroes and party | Health tube (HUD rule 12, formula 2) | Lasting |
| Size of the last loss | HUD's own timer | Tide mark, `tide_time` (HUD rule 13) | Passing |
| Mana level | Heroes and party | Mana tube; none when the limit is 0 (HUD rule 14) | Lasting |
| Health band (Hurt, Grave) | Heroes and party | Bites and staple on the board's upper edge (HUD rule 15) | Lasting |
| A blow landed, how hard | Hits, via CPF | Knock 1, 2 or 4 units (HUD rule 16) | Passing, with still equals |
| A stagger | Hits | Reel, or the cleat with motion off (HUD rule 17) | Passing |
| A hero is Down | Heroes and party | Down picture, empty seat, no studs (HUD rule 18) | Lasting |
| Each hand's state (7 looks) | Hero actions | Action shape (HUD rules 19 to 22) | Lasting |
| Who is up, what the two quick slots are | Hero actions, Input and bindings | Yoke with two glyphs and the brass hand (HUD rules 23, 24) | Lasting |
| Who is covering | Hero actions | Shield sign (HUD rule 25) | Passing |
| How to pick a hero | Input and bindings | Pick key on the name strip (HUD rule 26) | Lasting |
| Conditions carried | Conditions | Marks row, 2 shown and a tally (HUD rule 27) | Lasting |
| Why a press was refused | Hero actions | Say line, reason (HUD rule 28) | Passing |
| What can be used ahead | 5 Interaction (later) | Say line, prompt (HUD rule 28) | Passing |
| What the game reports (conditions laid, cures, attributes raised) | Conditions, Heroes and party | Messages (HUD rule 29) | Passing |
| The creature looked at: name, standing, hurt word, marks, steadied | Creature roster and threat reading | Read tag (HUD rule 30) | Passing |
| Where a press would fly | Hero actions | Aim mark (HUD rule 32) | Passing; lasting with `aim_mark` "Always" |
| Which way a blow came from | CPF rule 29 | Edge mark | Passing |
| How much harm a blow did | CPF rule 28 | Harm chip, only with `harm_numbers` On | Passing, off by default |
| Where the party is | 33 Map (later) | Map corner, kept empty today (HUD rule 33) | Lasting, when built |
| The way to the system menu | Game flow, Input and bindings | Corner key, lower left (HUD rule 34) | Lasting |
| The way to hero menus and map | 32, 33 (later) | Corner keys, lower right, when built (HUD rule 34) | Lasting, when built |

### Categorization

| Category | Pieces | Rule |
|---|---|---|
| **Must show always** (while the HUD is whole) | Four plates and everything on them; the yoke while a hero is up; the lower-left corner key | HUD rules 8, 23, 34. Hero actions requires the hands "at all times" |
| **Show on change or answer** | Tide mark, knocks, reel, jolt, shield sign, say line, messages, read, aim mark, edge marks | Each by its own rule; none stays once its cause ends |
| **Player's choice** | Aim mark always (`aim_mark`); harm chips (`harm_numbers`) | HUD rule 39; CPF rule 28 |
| **Elsewhere, within one press** | Every figure: health and mana values, condition figures, act times; the full list of conditions | Hero sheet (32 Hero menus); HUD rule 10 |
| **Never** | HUD rule 35's list | Decided |

---

## Layout Zones

### The 16:9 layout, in units

The edge frame on a 16:9 screen is 640 by 360 (HUD rule 4). Every figure
below follows from rule 4, rule 9a, rule 34 and the knobs; none is new except
H2, marked *decided here*.

```
x:  0   8            208 220          420      560        632 640
y 0 +--------------------------------------------------------------+
    |                                                              |
  8 |  [messages        ]   [   the read tag    ]      [ map   ]   |
    |  [ msg_w_max 200  ]   [ read_w_max 200,   ]      [ corner,]  |
    |  [ up to 120 tall ]   [ centred           ]      [ 72x72, ]  |
 80 |  [                ]                              [ empty  ]  |
    |  [                ]                              [ today  ]  |
128 |  +----------------+                                          |
132 |                 +---------------------------+                |
140 |>edge run        |       clear middle        |      edge run<|
    |>(mark middles)  |     240 x 96, centred     | (mark middles)<|
180 |>                |            (+) aim 6      |               <|
    |>                |                           |               <|
228 |>                +---------------------------+               <|
    |>                                                            <|
238 |>          [     say line, up to 300, centred      ]         <|
262 |>          (lower edge = row top - yoke_h - say_gap)         <|
264 |>                                 [yoke]                     <|
276 |>          +------+ +------+ +------+ +------+               <|
316 |>(run ends) |plate1| |plate2| |plate3| |plate4|               <|
    |            | 74x76| |      | |      | |      |                |
334 | [K]        |      | |      | |      | |      |          (K)   |
352 | [K]        +------+ +------+ +------+ +------+          (K)   |
360 +--------------------------------------------------------------+
            163    237 243  317 323  397 403  477
```

`[K]` lower left is the system key on its tag, shown always; `(K)` lower
right holds the hero-menu and map keys once those screens exist. `>` and `<`
mark the run of the edge marks' middles. The yoke is drawn over the plate of
the hero who is up (plate 2 in the drawing). The map corner is empty today.

### Zone table (16:9, `canvas_h` 360)

| Zone | Piece | x | y | Size | Anchor | Source |
|---|---|---|---|---|---|---|
| Foot, centre | Plates 1 to 4 | 163–237, 243–317, 323–397, 403–477 | 276–352 | 74 by 76 each, gap 6 | Foot of the frame, `edge_margin` up, centred | HUD rule 4, formula 1 |
| Over a plate | Yoke | plate x + 38 to + 74 | 264–276 | 36 by 12 | Standing on the up hero's plate, flush right | HUD rules 4, 9a |
| Over a plate | Shield sign | plate x + 53 to + 65 | 264–276 | 12 by 12 | In the yoke's place, centred over the seat | HUD rules 4, 9a, 25 |
| Above the row | Say line | centred on 320, up to 170–470 | lower edge 262; top 238 at one line, Standard | up to `say_w_max` 300 | Row's upper edge, `yoke_h` + `say_gap` above | HUD rule 4, formulas 6, 7 |
| Head, centre | Read tag | centred on 320, up to 220–420 | from 8, downward | up to `read_w_max` 200 | Head of the frame | HUD rules 4, 30 |
| Upper left | Messages | 8–208 | 8 to at most 128 | `msg_w_max` 200 by `msg_stack_max` 120 | Upper left corner | HUD rules 4, 29, formula 8 |
| Upper right | Map corner (empty today) | 560–632 | 8–80 | `map_slot` 72 square | Upper right corner | HUD rule 33 |
| Lower left | System key on its tag | 8–36 | 334–352 | tag 28 by 18, tile 16 square | Lower left corner | HUD rule 34 (rulings R93, R95) |
| Lower right | Hero menus, map keys (later) | 604–632, the next 8 to its left at 568–596 | 334–352 | as above | Lower right corner | HUD rule 34 |
| Middle | Aim mark | 317–323 | 177–183 | `aim_size` 6 | Exact middle | HUD rule 32 |
| Middle | Clear middle (empty but for the aim mark) | 200–440 | 132–228 | `clear_w` 240 by `clear_h` 96 | Centred | HUD rule 6 |
| Sides | Edge marks | outer end at x 8 (left) or x 632 (right), point inward (*decided here*, H2) | run of mark middles 140 to 316 (`edge_run_top` to `canvas_h` − `edge_run_foot`); a wedge 8 wide spans 136–144 at the head and 312–320 at the foot | up to 24 by 8 | Side edges of the frame | CPF rule 29, formula 3; HUD rule 4 |

**Clearances** (the first three are checked at load time by the HUD's sums):
messages to read 12 units (8 + 200 + 12 = 220); read to map 140; say line top
to clear middle at one line, 10 units at Standard. The lowest edge mark's
wedge ends at 320, 14 above the corner key tags (334). The highest wedge
begins at 136, below the messages' lowest (128) and the map's (80), except in
one accepted case: at Largest a single message taller than `msg_stack_max` is
shown whole and may end as low as 156, under the head of the left run; an
edge mark that falls there is drawn over the slip for its 0.6 s (HUD rule 6;
CPF rule 29; ruling R95).

### Safe zone

The game is for PC (keyboard and mouse primary, controller in full). There
is no television overscan to allow for; the safe margin is `edge_margin`, 8
units, on every edge of the edge frame (IF rule 4). Pieces anchored to an
edge keep that distance on every supported shape.

---

## HUD Element Specifications

### Overview

| Piece (rule 40 name) | Kind | Pattern | Visible when | Interactive |
|---|---|---|---|---|
| `hud.plate.1` to `.4` | Lasting | Picture Swap, Glass Tube with Tide Mark, Band by Silhouette, Action Shape, Stepped Clock, Condition Mark with Tally, Struck Piece | Always while the HUD is whole or plates only | Click with pointer free: picks that slot (HUD rule 26) |
| `hud.yoke` | Lasting | Button Picture, Not Bound Mark, Brass Hand Focus (as "up") | A hero is up | No |
| Shield sign (on a plate) | Passing | Struck Piece | That hero covers | No |
| `hud.say` | Passing | Answer Slip | Rule 28 | No |
| `hud.read` | Passing | Look Tag | "Read began" to "read ended" | No |
| `hud.messages` | Passing | Message Slip | Rule 29 | No |
| `hud.map` | Lasting, later | (33's) | When 33 exists | Later |
| `hud.keys` | Lasting | Corner Key | Lower left always; lower right when built | Click with pointer free |
| `hud.aim` | Passing | Aim Mark | Rule 32 | No |
| Edge marks | Passing | Edge Mark | 0.6 s after a blow on a hero | No |
| Harm chips | Passing | Harm Chip | `harm_numbers` On, a blow on a creature | No |

### Hero plate (`hud.plate.n`)

Layout: exactly HUD rule 9a's table on the 74 by 76 board; this spec does not
repeat it and does not move a part. What the drawing must show:

| Part | Visual | States to draw | Source |
|---|---|---|---|
| Board | Oak, chamfered; bites 6 wide by 3 deep at x 4–10 and 16–22; the staple across 10–16 | Whole; Hurt (one bite or both, as Heroes and party's bands); Grave (staple); the cleat at 24–38 with motion off during a stagger | HUD rules 15, 17 |
| Name strip | Bright brass, the name cut in the reading face's small capitals, 6 units | Whole name; name ending in an ellipsis past about 12 letters | HUD rule 10; `hero_name_max` 14 |
| Pick key | The slot's `hero_pick` button picture, 8 high | Keyboard picture; nothing when unbound (no Not Bound tile, rule 26) | HUD rule 26 |
| Portrait | 38 by 47 painting in a jointed, chamfered frame 2 thick | All eleven pictures of rule 11 (with `battered` proposed), in rule 11's order | HUD rules 11, 11a |
| Seat and action shape | Brass lozenge 22 by 30 in a seat 26 by 34 | The seven looks: ready, winding up (fill by height, formula 3), held (collar, formula 4), spent (studs, formula 4), broken (notched), down (empty), barred (strap across 26–32) | HUD rules 19 to 22 |
| Marks row | Two 12-unit marks edge to edge and a 2 by 12 tally | 0, 1, 2 marks; 2 and the tally; each mark's pips and clock | HUD rule 27, formula 5 |
| Health tube | Glass 70 by 5, flat | Level by formula 2; the tide rider for `tide_time` | HUD rules 12, 13 |
| Mana tube | Glass 70 by 5, pointed caps and a star | Level by formula 2; plain oak in its place when the limit is 0 | HUD rule 14 |

**Behaviour**: a plate never moves, re-orders or resizes (HUD rule 8). Its
only movements are the knock (1, 2 or 4 units down within `knock_time`), the
reel (`plate_reel_dist` 6 over `plate_reel_time` 0.3 s) and the jolt
(`jolt_dist` 2 toward the row's centre), one per `knock_gap` (HUD rules 16,
17, 24; ruling R83). With interface motion off, none.

**Pointer**: while the pointer is free, a plate under it shows nothing until it
is clicked, and never the brass hand; on the HUD the hand means only the hero
who is up (IF rule 11 and HUD rule 26, which agree since ruling R95). A click
sends a pick of that slot and shows the Pressed look for `press_time` (HUD
rule 26). The whole board, 74 by 76, is the target, well above `min_target`.

**At 720 lines** the plate is 148 by 152 pixels; the lozenge 44 by 60, a stud
6, a mark 24, the name's capitals 12 (HUD's yardstick table). The combat
room must confirm by eye that the seven looks are told apart at that size
(UX-HUD-2, and the Open Questions row on the seven looks).

### Yoke (`hud.yoke`)

36 by 12, standing on the up hero's plate at x 38–74 of the board (HUD rule
9a): the glyph of the first quick slot, the brass hand pointing down at the
plate, the glyph of the second. Each glyph is the button picture of that
slot's action at `glyph_size` 12, or the Not Bound Mark; a glyph whose slot is
empty or refused is drawn Unavailable (HUD rules 23, 24). It moves to another
plate in one frame when who is up changes, with the up tick at that slot's
`ready_steps` note (HUD rule 38). Never clicked.

### Shield sign

12 by 12 at x 53–65 above a covering hero's plate, in the yoke's place (HUD
rules 9a, 25). It moves with its plate's knock. A covering hero is never up,
so the two never want the place at once (HUD rule 25). It is gone in the frame
the hold ends.

### Say line (`hud.say`)

A vellum slip with torn or cut edges, never a rounded rectangle (HUD
Visual/Audio Requirements, "Slips and the tag"), centred over the row, its
lower edge 14 above the row's upper edge whether or not a yoke shows (HUD rule
4). Width fits its words, up to `say_w_max` 300; height by HUD formula 6
(`slip_h_min` 24). It holds one thing:

- **A reason**: the `act.refused.` sentence in the reading face's italic, note
  ink, for the message time (IF formula 6), with the refusal cue (the softer
  one for `nobody_ready`).
- **A prompt** (from 5 Interaction, later): the button picture first, then the
  words in the hand face, one gap of 2 between (*decided here*, H4). The
  picture follows the device.

With nothing to say the slip is not drawn. At Large or Largest a two-line slip
enters the clear middle by 6 or 18 units (HUD formula 7), the accepted case.
Every line is at most `reason_chars` 35 characters of English, so one line
holds at Large in every allowed language.

### Read tag (`hud.read`)

A vellum tag with torn or cut edges at the head of the frame, centred, up to
`read_w_max` 200 wide (HUD rule 30). One line left to right: the creature's
name, standing word and hurt word in the reading face; then up to
`marks_shown` condition marks and the "steadied" pin, 6 by 12, at the right
end; the width sum is HUD rule 30's (ruling R84): words have 162 units at the
starting values. Words that need more wrap and the tag grows downward (HUD
rule 31). No bar, number, warning colour, sound or blink. Shown from "read
began" to "read ended"; dropped at once when the HUD stops being whole.

### Messages (`hud.messages`)

Vellum slips with torn or cut edges, stacked downward from the upper left
corner, each fitted to its words up to `msg_w_max` 200, `msg_gap` 2 apart,
newest lowest, at most `message_lines_max` 3 and fewer when `msg_stack_max`
120 would be passed (HUD formula 8). Each shows for 2.0 to 8.0 s by its length
(IF formula 6) with the soft message cue. A slip is never cut; at Largest a
single tall message shows whole and may reach into the clear middle's upper
left and under the head of the left edge run, where an edge mark is drawn over
it (HUD rule 6; ruling R95). The keys are HUD rule 29's `ui.hud.*` sentences.

### Map corner (`hud.map`)

`map_slot` 72 square at the upper right. Empty today: nothing is drawn and no
other piece may use it (HUD rule 33). When 33 Map exists it fills the corner
with one piece. The mock-up's present proposal, which the owner has not seen,
is an inked vellum sheet nailed to an oak board of the plates' make, with
north as a drawn rose (`prototypes/interface-mockup/shots/1c_map_close.jpg`).
It is not a dial, after the owner's "map and compass looks bad". See Open
Questions.

### Corner keys (`hud.keys`)

The kit's Key: a 16-unit square brass tile carrying the mark of what it opens,
on a small vellum tag that also carries the button picture of its action. The
tag is 28 by 18 units, in six parts across: 1 unit of vellum, the tile 16, 1
unit of vellum, a gap of 1, the 8-unit button picture, 1 unit of vellum:
1 + 16 + 1 + 1 + 8 + 1 = 28. Down, the tile has 1 unit of vellum above and
below it: 1 + 16 + 1 = 18. The picture is centred on the tile's height. (HUD
rule 34; rulings R93 and R95.) 28 × 18 = 504 square units, the figure HUD
formula 9 counts for each key.

HUD rule 4's table gives the same: each key tile `min_target`, 16, square, on
a tag of 28 by 18 (ruling R94).

In the combat room only the lower-left key shows, for `open_system_menu`
(rule 34: the lower-right keys show only when their screens are built). The
lower right holds at most `corner_keys_max` 2, the outer one in the corner and
the second 8 units to its left. A key whose action cannot be taken is drawn
Unavailable and stays. With the pointer free, a key under it has its metal
drawn brighter and no hand (IF rule 11 and HUD rule 26; ruling R95); a click
does what its action does. Each key's name for a reader is the text key
`ui.hud.key.system`, `ui.hud.key.heroes` or `ui.hud.key.map`.

### Aim mark (`hud.aim`)

`aim_size` 6, bright brass, at the exact middle, only while HUD rule 32
holds, or whenever the HUD is whole with `aim_mark` "Always". At 720 lines
it is 12 pixels.

### Edge marks (CPF rule 29, placed by HUD rule 4)

A dark-iron wedge, point inward, `edge_len` 10, 16 or 24 long by 8 wide;
plain, barbed or hollow. **Its outer end stands on the `edge_margin` line**,
8 units in from the frame's side (*decided here*, H2: CPF rule 29 says "standing
in from the edge" and HUD rule 4 "the left and right edges of the frame"
without a distance), so a wedge reaches at most 32 units in. Its middle's
height is CPF formula 3's `edge_y`, within the run of middles from
`edge_run_top` 140 to `canvas_h` − `edge_run_foot` (316 on 16:9; 356 on 16:10;
436 on 4:3). `edge_hold` 0.6 s; `edge_punch` 3 units only with motion on; at
most `edge_max` 4. Where it meets a tall message at Largest it is drawn over
the slip (ruling R95).

### Harm chips (CPF rule 28)

Off by default. With `harm_numbers` On, a figure on a small vellum chip at the
place of a blow on a creature, rising `num_rise` over `num_time` 0.7 s, then
gone; still with motion off. Never for a hero. The chip's lettering is the
reading face at the player's text size for a glancing or a solid blow, a
glancing one in round brackets, and the title face for a telling one
(Combat presentation, rule 28; ruling R93). Blows on one creature in one
frame make one chip with their sum; at most `num_max` 6 chips show, and the
oldest goes first (CPF rule 28, formula 4).

---

## HUD States by Gameplay Context

The HUD follows HUD rule 7's table, read in order; each change takes one frame
with no motion.

| Context | Game flow | HUD shows | Notes |
|---|---|---|---|
| Exploring, no fight near | Exploring, Running | Whole | Nothing changes because creatures are near (HUD rule 35) |
| Fighting | Exploring, Running | Whole; tide marks, knocks, edge marks, reasons as they come | The same HUD; there is no combat mode |
| Pointer freed (`free_pointer`) | Exploring, Running | Whole; plates and keys take clicks | The quill pointer shows (IF rule 45) |
| Pause panel | Pause panel over Exploring, Stopped | Plates only, as a still picture; no clicks, no timers, no idle faces | The panel stands clear of the plates (pattern library P5) |
| Notice (controller lost, load failed or stalled) | Notice | Plates only if over Exploring; nothing over Loading | Notice pattern |
| World stopped with no screen | Stopped | Plates only | HUD rule 7 row 5 |
| Party down, Watching | Stand-in Defeat, Staged, plates asked for | Four Down plates only, for `party_down_hold` 1.5 s | The visible equal of the fall cue (HUD rule 7; ruling R74) |
| Defeat panel ("Try again" / "Quit") | Defeat, Menu panel | Nothing (base mode is not Exploring) | HUD rule 7 row 1 |
| Loading | Loading | Nothing | Working Mark at the sheet frame's lower right |
| A sheet (hero menus, map; later) | Sheet on top | Nothing | IF rule 23 |
| A staged picture (later) | Staged | Nothing, unless its owner asks for the plates | HUD rule 7 row 2 |

**Panel clearance, in numbers.** A panel's lower edge stays at least
`edge_margin` above the plates' upper edge (pattern library, P5). The plates'
top is `canvas_h` − 84; the sheet frame is centred on the canvas. So, in the
sheet frame's own units, a panel ends at or above y 268 on 16:9, 288 on 16:10
and 328 on 4:3. The bare pause panel (resume, quit, draught rows) and the
Defeat panel must fit within 268 at every text size if laid out from the sheet
frame's head; the panel spec must show this at Largest.

---

## Information Hierarchy

| Rank | What | Tier | Why | How it wins attention |
|---|---|---|---|---|
| 1 | The four action shapes (on the plates) | MUST KEEP | They are the fight: whose hand is ready and when the next is | Largest part after the face; outline changes; the yoke and up tick |
| 2 | Health tubes and bands (on the plates) | MUST KEEP | Who is in danger | Level, tide rider, bites and staple in the silhouette |
| 3 | Faces (on the plates); the yoke | MUST KEEP | The party as people; hurt and down at a glance; who is up | Picture swaps; the only paintings on the HUD |
| 4 | Say line | SHOULD KEEP while its cause stands | The answer to the player's own press | Directly above the party, where the eye already is |
| 5 | Edge marks | SHOULD KEEP while their cause stands | Which way to turn | At the side the blow came from, iron, short-lived |
| 6 | Marks (on the plates) | MUST KEEP | Conditions | Small shapes under the seat |
| 7 | Read tag; aim mark; shield sign | SHOULD KEEP while their cause stands | What the thing ahead is; where a press flies; who covers | Top centre; the middle; over the plate |
| 8 | Messages | SHOULD KEEP while their cause stands | What the game reports unasked | Upper left, away from the fight's focus |
| 9 | Lower-left corner key; map corner (when built) | MUST KEEP | Ways out | Corners, still |
| | Nothing | CAN HIDE | The HUD has no option to hide, fade or scale a piece (HUD rule 39) | |
| | HUD rule 35's list | ALWAYS HIDE | Decided, not gaps | |

No piece uses colour, size change, glow or pulse to climb this order; place
and shape do it (HUD rules 35, 37).

---

## Visual Budget

Areas are in square units of the smallest edge frame, 640 × 360 = 230,400
(HUD formula 9).

| Measure | Figure | Limit | Basis and source |
|---|---|---|---|
| Lasting pieces, combat room today | 22,496 (plates) + 432 (yoke) + 504 (one key tag) = 23,432: **10.2%** | `lasting_cover_max` 15% | One key tag shows; no map (HUD rule 36, formula 9; ruling R93) |
| Lasting pieces, once Hero menus and the map are built | 22,496 + 432 + 1,512 (three tags) = 24,440: **10.6%**; with the map corner, 5,184 more, 29,624: **12.9%** | 15% | HUD formula 9 |
| Everything at once at Standard, combat room today | 23,432 lasting + say line 300 × 24 = 7,200 + read 200 × 16 = 3,200 + three one-line messages 200 × 52 = 10,400; total 44,232: **19.2%**, for a few seconds | None set; each passing piece has its own | This spec's count, from formulas 6 and 8 |
| Everything at once, with the map and three key tags built | 29,624 + 20,800 = 50,424: **21.9%** | None set | As above (HUD formula 9's "about 22%") |
| Row width | 314 of 640, 49% | `row_share_max` 0.5 | HUD formula 1 |
| HUD pieces showing at once | At most **22**: 4 plates; 4 places above the plates, each a yoke or a shield sign (a covering hero is never up, rule 25); say line; read; 3 messages; map; 3 key tags; aim mark; 4 edge marks. In the combat room today, at most 19 (no map, one key tag) | **Ceiling 22**. A new piece must raise it by asking under HUD rule 36 | Count from HUD rule 4 and rule 34 |
| Harm chips (over the world, not HUD pieces) | At most `num_max` 6, only with `harm_numbers` On | 6 | CPF rule 28 |
| Frame cost | Proposal 0.5 ms | `hud_frame_ms` | HUD rule 41; advisory until the reference machine is named (UX-HUD-17) |

A new piece must ask under HUD rule 36 and fit the 15%. 42 Accessibility
options' captions are the first expected to ask.

---

## Feedback & Notification Systems

| Event | Where | How long | Queue or merge | Sound | Source |
|---|---|---|---|---|---|
| Press refused | Say line | Message time, 2.0 to 8.0 s | Same reason restarts its time; a different one replaces it; none waits | Refusal cue (softer for `nobody_ready`) | HUD rule 28 |
| Prompt offered (later) | Say line | While 5 Interaction offers it | Waits under a reason | None | HUD rule 28 |
| Game reports something | Messages | Message time | Up to 3 shown; others wait in order; an identical message restarts its time; hidden under a screen and shown after; dropped when the base mode changes (ruling R88) | Message cue | IF rule 25; HUD rule 29, formula 8 |
| Looking at a creature | Read tag | "Read began" to "read ended" | One at a time | None | HUD rule 30 |
| Blow on a hero | Plate, edge mark | Knock `knock_time`; tide `tide_time`; hurt face `hurt_face_time`; edge mark `edge_hold` | Knocks one per `knock_gap`; edge marks merge within `edge_merge`, at most `edge_max` 4, oldest first | CPF's sounds | HUD rules 13, 16; CPF rule 29 |
| Blow on a creature, `harm_numbers` On | Harm chip at the blow | `num_time` 0.7 s | One chip per creature per frame, with the sum; at most `num_max` 6, oldest first | CPF's sounds | CPF rule 28, formula 4 |
| Who is up changed | Yoke | Instant | One tick a frame | Up tick at the slot's note | HUD rule 38 |
| Notice (load failed, stalled, controller lost) | Centred over the sheet frame | Until answered | `notice_queue_max` 4 | Notice cue | IF rule 24 |

**Nothing by sound alone and nothing by motion alone.** Each sound named above
has a shape beside it, and each movement has a still sign beside it (HUD rule
37; Sound playback and mix, rule 21).

---

## Platform Adaptation

| Screen | `canvas_h` | Edge frame | What changes |
|---|---|---|---|
| 16:9 (1280x720, 1920x1080) | 360 | 640 by 360 | The drawing above |
| 16:10 | 400 | 640 by 400 | Every piece keeps its distance from its own edge: the plates sit at 316–392, the clear middle moves to 152–248, the say line never enters it (HUD formula 7). The run of edge-mark middles is 140 to 356 |
| 4:3 (squarest supported) | 480 | 640 by 480 | As 16:10, further: plates at 396–472, run of middles 140 to 436. The default text size is Large (IF rule 36: squarer than 1.42) |
| 21:9, 32:9 | 360 | 640 by 360, centred | The frame stays 16:9; the world shows beyond it on both sides; the HUD sits near the middle |
| 720 lines | | `ui_scale` 2 | The smallest window; the yardstick table holds (lozenge 44 by 60 px, stud 6, mark 24) |
| 1080 lines | | `ui_scale` 3 | Lozenge 66 by 90 px, stud 9, mark 36 |
| Other heights (1050, 1200 and so on) | | `ui_scale` not whole, for example 2.625 at 1680 by 1050 | The same layout in units; see below |
| Controller | | | Nothing on the HUD is pointed at; pick keys draw nothing (no picks bound on a controller); the yoke's glyphs show controller pictures |
| Keyboard and mouse | | | Pick keys show 1 to 4; with `free_pointer` the plates and keys take clicks |

No piece is placed against screen pixels. All pieces scale by `ui_scale`,
which need not be whole (IF rule 2); a straight edge falls on the nearer
screen pixel.

---

## Accessibility

Per `design/accessibility-requirements.md` (Standard tier):

| Need | How the HUD meets it | Source |
|---|---|---|
| No colour-only meaning | Bands are bites and a staple; health and mana tubes differ by end shape and a star; harm and boon marks differ in outline (pattern library P8); the up hero is a brass hand | HUD rules 14, 15; accessibility doc, colour audit |
| No sound-only meaning | Up tick has the yoke; refusal has the say line; every 31 sound of a hero's state has a shape | HUD rule 38 |
| No motion-only meaning; motion can be turned off | Interface motion off: no knock, reel, jolt, punch or idle face; the cleat for a stagger | HUD rules 11a, 17, 37 |
| Flashing | Nothing on the HUD flashes; movements per piece within `knock_gap` ≥ 1 / `flash_max` | HUD rule 37; ruling R83 |
| Readable text | Three text sizes; plain lettering; smooth outline faces; slips grow, never cut | IF rules 35, 36; HUD rule 31 |
| Reading time | Message time 2.0 to 8.0 s. A history of past lines is a forward commitment to system 35 (accessibility decision A6); it does not exist yet | IF formula 6 |
| Motor | Nothing needs the pointer; every click equals a bound action; no hold required | HUD rule 26; IF rule 17 |
| Screen reader | Only the corner keys have spoken names, the text keys `ui.hud.key.*`. `hud.plate.1` and the other rule 40 names are internal piece ids, not text keys; the plates have no spoken name. Live speech is out of tier | HUD rules 34, 40; accessibility doc, A9 |
| Contrast | Ink on vellum 10.0:1; letters cut in brass not yet measured, must reach 4.5:1 | IF rule 7; accessibility decision A4 |

No HUD scale, fade or hide option, by HUD rule 39.

---

## Tuning Knobs

### Player options (stored by 28 Settings)

| Option | Values, default | Effect on the HUD | Owner |
|---|---|---|---|
| `aim_mark` | "When aiming" (default), "Always" | Aim mark | HUD rule 39 |
| Text size | Standard, Large, Largest; default by IF formula 5 | All slips; formula 7 intrusion | IF rule 36 |
| Plain lettering | Off, On | All lettering | IF rule 35 |
| Interface motion | On, Off | Knock, reel, jolt, idle faces, edge punch, arrival settle | IF rule 42 |
| `harm_numbers` | Off (default), On | Harm chips | CPF rules 28, 50 |
| `view_kick`, `slowed_moments`, `bright_effects` | CPF's | None on the HUD's pieces | CPF rule 50 |

### Design knobs

All are the HUD GDD's Tuning Knobs, with their safe ranges and load-time sums
there: `plate_w`, `plate_h`, `plate_gap`, `row_share_max`, `mark_size`,
`marks_shown`, `hand_steps`, `glyph_size`, `yoke_h`, `hurt_face_time`,
`tide_time`, `knock_time`, `knock_dist`, `knock_gap`, `plate_reel_dist`,
`plate_reel_time`, `jolt_dist`, `say_w_max`, `say_gap`, `read_w_max`,
`msg_w_max`, `msg_stack_max`, `msg_gap`, `slip_pad`, `reason_chars`, `map_slot`,
`corner_keys_max`, `aim_size`, `clear_w`, `clear_h`, `lasting_cover_max`,
`hud_frame_ms`, the idle timings, `up_cue_auto`. The corner key tag's parts are
rule 34's and belong in the HUD's data file with the parts of rule 9a. The
edge marks' knobs (`edge_len`, `edge_hold`, `edge_punch`, `edge_merge`,
`edge_max`, `edge_run_top`, `edge_run_foot`) and the harm chips' (`num_rise`,
`num_time`, `num_max`) are CPF's.

---

## Acceptance Criteria

Each is checked on a build, with a retained screenshot in
`production/qa/evidence/` where it is about the look. Positions in units are
pixels divided by `ui_scale` (2 at 1280x720).

- [ ] **UX-HUD-1.** At 1280x720 on 16:9, the four plates' outer edges are at
  x 163, 237, 243, 317, 323, 397, 403, 477 and y 276–352 units, with the world
  visible between them. Screenshot.
- [ ] **UX-HUD-2.** At 720 lines, a tester names each of the seven action-shape
  looks from a screenshot of each, without colour (greyscale screenshot), 7 of
  7 right.
- [ ] **UX-HUD-3.** Setup, on 16:9, 16:10 and 4:3 in turn: in the combat
  room, look at a creature (so the read shows), have a condition laid on a
  hero (so a message shows), take a blow from the side (so an edge mark shows)
  and have a press refused with a reason of one line, all at Largest. Check:
  each of these sits `edge_margin`, 8 units, from its own edge: the plates
  (foot), the messages (upper left), the read tag (head), the lower-left key
  tag (lower left corner) and the edge mark's outer end (its side); the map
  slot and the lower-right key tags too, once the map and hero menus are
  built. Nothing but the aim mark is inside the clear middle. Three
  screenshots.
- [ ] **UX-HUD-4.** On a 32:9 window the edge frame is 16:9 and centred; the
  plates are centred on the screen. Screenshot.
- [ ] **UX-HUD-5.** With the pause panel open on each of the three shapes at
  Largest text, the panel's lower edge is at least 8 units above the plates'
  upper edge and the plates show no movement. Screenshots.
- [ ] **UX-HUD-6.** With interface motion off, a blow, a stagger and a refusal
  each show a still sign (tide mark and hurt face; cleat; reason) and no plate
  moves in a frame-by-frame capture.
- [ ] **UX-HUD-7.** A refused press shows its reason on the say line within the
  frame of the press, for the message time of IF formula 6 (±1 frame).
- [ ] **UX-HUD-8.** With no bindings on a controller for picks, no pick key and
  no "not bound" tile appear on the plates; the yoke shows controller pictures
  within `device_swap_time` of picking up the controller.
- [ ] **UX-HUD-9.** In the combat room exactly one corner key shows, lower left,
  on a 28 by 18 tag; with the pointer free, a pointer on it brightens its metal
  and draws no hand, and a click opens the pause panel exactly as Esc does.
- [ ] **UX-HUD-10.** Four one-line messages raised at once: three show, and the
  fourth shows when the first goes. Three two-line messages raised at once at
  Largest: two show, and the third waits.
- [ ] **UX-HUD-11.** A blow from straight behind (bearing 180) on the slot 1
  hero puts a barbed mark on the left edge, its outer end at x 8 and its middle
  at y 316 on 16:9 (CPF formula 3); it is gone after 0.6 s.
- [ ] **UX-HUD-12.** In a five-minute recorded fight with `harm_numbers` Off,
  no figure of health, mana or harm and no count of seconds shows anywhere on
  the HUD (HUD rule 10). The pick keys' 1 to 4 and a message's attribute amount
  are not such figures.
- [ ] **UX-HUD-13.** At 720 and at 1080 lines, a screenshot of a name strip, a
  say line and a message, each enlarged four times with no smoothing, is
  judged by the art director against the kit sheet,
  `prototypes/interface-mockup/shots/4_kit_sheet.jpg` (Interface foundation,
  rule 6), as the named sample:
  every letter's curves are smooth, with soft edges and no stair steps of whole
  pixels along a curve or slant (IF rule 35). Pass when the art director finds
  none in all six images. A look judgement; retained screenshots.
- [ ] **UX-HUD-14.** On 16:9, 16:10, 4:3 and 32:9, no piece over the running
  world spans the edge frame's width less 2 × `edge_margin` (624 units) or
  `canvas_h` less 2 × `edge_margin` (IF rule 10). Checked on the widest case: the
  row is 314 and a say line at most 300. Screenshots.
- [ ] **UX-HUD-15.** In the combat room, the map slot (x 560–632, y 8–80 on
  16:9) holds nothing, in Whole and in every other HUD state (HUD rule 33).
  Screenshot.
- [ ] **UX-HUD-16.** No piece has a keyline or a flat single-colour fill; each
  is a painted made thing (HUD Visual/Audio Requirements, "Made things"). A look
  judgement, made by the art director on the retained screenshots of UX-HUD-1
  and UX-HUD-13; advisory until the HUD's final art exists.
- [ ] **UX-HUD-17.** Measured with Godot's profiler, as the time spent in the
  HUD's own scripts and drawing in each frame, over 3,600 frames (one minute at
  60 frames a second) of a fight in which all four plates change, on the
  reference machine at 1920x1080: no frame's HUD time is above `hud_frame_ms`,
  0.5 ms. Advisory until the reference machine is named in the performance
  budgets record (ADR-0013; HUD rule 41; HUD AC-70).

---

## Open Questions

| Question | Owner | Resolution |
|---|---|---|
| There is no `design/player-journey.md`; this spec rests on the GDDs' Player Fantasy sections alone | creative director | Open |
| Where captions for the 34 Tell and Critical sounds show. The accessibility document proposes slips in the message stack, led by the source's name | 42 Accessibility options, asking under HUD rule 36 | Open |
| Contrast of letters cut in brass (name strip) is not measured; must reach 4.5:1 against the worst brass tone | art director | Open |
| The map corner's piece: the inked sheet on an oak board is a proposal the owner has not seen, made after "map and compass looks bad" | owner, then 33 Map | Open |
| Do the seven action-shape looks and a 6-pixel stud read at 720 lines? The GDD asks the combat room to confirm by eye | combat room | Open (UX-HUD-2) |
| The harm chip's lettering size | 31 with 29 | Answered 2026-12-12 (ruling R93): the reading face at the player's text size, a glancing figure in round brackets, the title face for a telling blow |
| What the free pointer shows on a HUD piece | 29 with the HUD | Answered 2026-12-12 (ruling R95): IF rule 11 now says what HUD rule 26 says; brighter metal on a key, nothing on a plate, never the hand |
| HUD's own open questions (four boards rather than a rail; no numbers; `battered`; idle faces' look) stand as the GDD lists them | owner | Open in the GDD |

### Decisions made in this document, and what is the GDD's

- **H1 (the GDD's).** The corner key tag, 28 by 18 in six parts, is HUD rule 34
  (rulings R93, R95). It was first proposed here.
- **H2 (decided here).** An edge mark's outer end stands on the `edge_margin`
  line, 8 units in from the frame's side.
- **H3 (the GDD's).** The say line, messages and read have torn or cut edges,
  never a rounded rectangle (HUD Visual/Audio Requirements, "Slips and the tag").
- **H4 (decided here).** A prompt on the say line: button picture first, then
  words, gap 2.
