# Accessibility Requirements

> **Status**: Committed (tier); feature rows In Design. Revised after independent review, 2026-12-12. Nothing is built; every row is design intent until its Test Plan row passes
> **Author**: ux-designer (agent), on the owner's standing instruction to decide ("You decide on the approach. I want a full solid game.")
> **Last Updated**: 2026-12-13 (ruling R100: a burst's light, in the flash row and in the Flashes test)
> **Accessibility Tier Target**: Standard, except (a) the fight's timing, which cannot be extended (Known Intentional Limitations, row 1); (b) colourblind mode, met by design and not yet checked (decision A2; Test Plan, colour independence); (c) subtitles with speaker identification, forward to system 38 (decision A5). Four Comprehensive features designed, and one (captions) keyed with its display forward to system 42 (see This Project's Commitment)
> **Platform(s)**: PC (Steam, Epic). Keyboard and mouse, and controller, as equals. No touch.
> **External Standards Targeted**:
> - WCAG 2.1 Level AA for text contrast (1.4.3), contrast of interface graphics (1.4.11) and flashes (2.3.1); used as a yardstick, not claimed as conformance
> - AbleGamers / CVAA Guidelines: CVAA does not apply (no voice chat or messaging); Game Accessibility Guidelines used as a checklist
> - Xbox Accessibility Guidelines (XAG): Partial, as a reference only; no Xbox release is planned
> - PlayStation Accessibility (Sony Guidelines): No; no PlayStation release is planned
> - Apple / Google Accessibility Guidelines: N/A
> **Accessibility Consultant**: None engaged
> **Linked Documents**: `design/gdd/systems-index.md`, `design/ux/interaction-patterns.md`, `design/ux/hud.md`, `design/gdd/interface-foundation.md`, `design/art/art-bible.md` (Section 7, UX view, and the amendment of 2026-12-12)
> **Template**: Accessibility Requirements

> **What this document is.** The project-wide standard that every UX spec
> consults. The approved GDDs already make most of the promises below; this
> document collects them, names the tier they add up to, and sets the few
> things no GDD decides. Where a GDD and this document seem to differ, the
> GDD's rule is quoted by number here and the difference is listed in Open
> Questions; this document does not change a GDD. Scope today is the combat
> room: the 13 approved systems (1, 2, 6, 7, 8, 9, 10, 12, 13, 29, 30, 31,
> 36). Rows for later systems are forward commitments and are marked so.

---

## Accessibility Tier Definition

### Tier Definitions

| Tier | Core Commitment | Typical Effort |
|------|----------------|----------------|
| **Basic** | Critical player-facing text is readable at standard resolution. No feature requires color discrimination alone. Volume controls exist for music, SFX, and voice independently. The game is completable without photosensitivity risk. | Low — primarily design constraints |
| **Standard** | All of Basic, plus: full input remapping on all platforms, subtitle support with speaker identification, adjustable text size, at least one colorblind mode, and no timed input that cannot be extended or toggled. | Medium — requires dedicated implementation work |
| **Comprehensive** | All of Standard, plus: screen reader support for menus, mono audio option, difficulty assist modes, HUD element repositioning, reduced motion mode, and visual indicators for all gameplay-critical audio. | High — requires platform API integration and significant UI architecture |
| **Exemplary** | All of Comprehensive, plus: full subtitle customization (font, size, color, background, position), high contrast mode, cognitive load assist tools, tactile/haptic alternatives for all audio-only cues, and external third-party accessibility audit. | Very High — requires dedicated accessibility budget and specialist consultation |

### This Project's Commitment

**Target Tier**: **Standard**

**Rationale**: This is a real-time, first-person party game whose central act
is timing four heroes' committed acts against creatures' tells (Pillar 4,
"each hero's attack or spell is a separate, committed, timeable act with a
price if mistimed"). That puts its heaviest barriers on motor timing and on
reading many small states at once, and its lighter ones on long reading and
on hearing. The approved GDDs already give almost all of Standard: full
remapping per device with no chords and reserved escape inputs (Input and
bindings, rules 6 to 8), hold or toggle for every held action (its rule 13),
three text sizes with a computed floor (Interface foundation, rule 36 and
formula 5), and a design in which no state is carried by colour (Interface
foundation rule 7; HUD rules 12 to 15 and 19; Combat presentation rule 4).
They also design four Comprehensive features, and key a fifth, captions, whose display is forward to system 42 (below). Comprehensive
as a whole is not reached, because three of its items are refused by pillars
or rules the owner's decisions rest on: HUD repositioning (HUD rule 39, "no
option to scale, fade or hide the HUD"), difficulty assists (Pillar 2 and the
anti-pillar "NOT enemy scaling"), and a menu screen reader, which needs an
architecture decision this project has not made. Dropping to Basic would
throw away remapping and text size that the GDDs have already designed and
that a controller-first, timing-heavy game needs most. The team is one owner
and a set of agents, which argues for not promising more than the GDDs give.

**How Standard's five items are met here**:

| Standard item | Met by | Note |
|---|---|---|
| Full input remapping | Input and bindings, rules 6, 7, 8 and 14 | Two slots per device per action; Esc and the Menu button reserved |
| Subtitles with speaker identification | Forward commitment for 38 People and conversation | The combat room has no spoken words: hero voice lines are cries (Combat presentation, rule 31). See Auditory |
| Adjustable text size | Interface foundation, rule 36 | Three sizes for the reading face; the default chosen by formula 5 |
| At least one colourblind mode | Met by design instead of by a mode; not yet checked | No meaning anywhere is carried by colour (decision A2 below). A palette mode would change nothing a player needs. The simulated check of screenshots is owed (Test Plan, colour independence) |
| No timed input that cannot be extended or toggled | Met for every interface input; the fight itself is a stated limitation | No notice, menu or prompt times out except bindings Capture, which cancels harmlessly (Input and bindings, rule 8). The fight's real-time timing is the game (Known Intentional Limitations, row 1) |

**Features explicitly in scope (beyond tier baseline)**:
- **A named visible equivalent for every Tell and Critical sound**
  (Comprehensive, in part). Sound playback and mix rule 21 refuses any
  definition of importance Tell or above that does not name one; Combat
  presentation rule 46 names one for all 34 such sounds. For 17 of them, the
  creature sounds (`<kind>.hunt` 4, `<kind>.<act>.windup` 7, `tell.crest`,
  `tell.lock`, `<kind>.open` 4), the equal is the creature's pose, so it is
  visible only while the creature is in view (Known Intentional Limitations,
  row 1b). Raised because the go/no-go asks testers to read "the creature and
  the sound", so a deaf player must have the picture.
- **Mono audio** (Comprehensive). Sound playback and mix rule 23,
  `output_mode` Stereo or Mono.
- **Reduced motion** (Comprehensive). Interface foundation's interface motion
  option (rule 42), Combat presentation's `view_kick` and `slowed_moments`
  options (its rule 50), and Party movement and camera's `view_bob` (its UI
  Requirements). Every movement on the HUD has a still equal (HUD rule 37).
- **A setting that dims bright effects** (Comprehensive / photosensitivity).
  Combat presentation rule 49, `bright_effects` Full or Dimmed; no flash of the
  whole picture ever; at most `flash_max`, 3, bright beginnings a second.
- **Plain lettering** (towards Exemplary's font choice). Interface foundation
  rule 35: replaces the pen hand and the italic with the upright reading face.
- **Captions for gameplay-critical sounds** (Comprehensive), keyed only: a
  forward commitment for 42 Accessibility options. Every Tell and Critical
  sound already carries a caption key, `sound.<name>` (Combat presentation
  rule 46; ruling R93). Where they show is open (Open Questions). This is the
  fifth feature counted in the header, and the one not yet designed.

**Features explicitly out of scope**:
- Menu screen reader (Comprehensive). Known Intentional Limitations, row 4.
- HUD repositioning, scaling or hiding (Comprehensive). Row 3.
- Difficulty options and assist modes (Comprehensive). Row 2.
- A lasting slower world speed for players who need more time (no tier names
  it, but Standard's timing line points at it). Row 1.
- High contrast mode, full subtitle customisation, haptic stand-ins for every
  sound, third-party audit (Exemplary). Rows 5 to 7.

---

## Visual Accessibility

The interface is a set of painted made things (art bible, amendment of
2026-12-12): ink on vellum, letters cut in bright brass, oak boards, glass
tubes. Two consequences shape this section. Contrast is measured on textured
grounds, so it is measured against the worst tone under the letters, not the
average (decision A4). And colour never carries meaning, so the colourblind
answer is the shape grammar, not a palette mode (decision A2).

| Feature | Target Tier | Scope | Status | Implementation Notes |
|---------|-------------|-------|--------|---------------------|
| Minimum text size, reading text | Standard | Every screen and the HUD | Designed (Interface foundation, rule 36, formula 5) | Body of the reading face at least `max(screen_h / body_floor_div, body_px_min)` screen pixels: 45 and 18 (formula 5). At 1080 lines Standard is 30 px of body; at 720 lines, 20 px. Squarer screens than 1.42 to 1 default to Large. This replaces the template's "24 px at 1080p" with the project's computed floor, which is equal to it at 1080 lines (1080 / 45 = 24) and stricter above them |
| Minimum text size, small capitals | Standard | Names on plates, words on key tiles, tab names | Designed (Interface foundation, rule 35, `small_caps_min`) | Capitals at least 6 units: 12 px at 720 lines, 18 px at 1080, the art bible's 1/60 floor. Never more than three words |
| Minimum text size, HUD | Standard | The HUD's slips and tags | Designed (HUD rules 28 to 31) | Every HUD word is the reading face at the player's size, or small capitals on the name strip. Nothing on the HUD is smaller |
| Text size option | Standard | Reading face and its italic | Designed (Interface foundation, rule 36) | Standard, Large (x1.5), Largest (x2). The hand face, title face and small capitals do not change. Applied at once, with a sample block beside the option (Interface foundation, UI Requirements) |
| Plain lettering | Raised | All lettering | Designed (Interface foundation, rule 35) | Off by default. Replaces the hand face and italic with the upright reading face |
| Text contrast, read lettering | Standard | All text on vellum | Designed; to be measured on final art | Ink 10.0:1, note ink 6.7:1, madder 5.4:1 on the mock-up's vellum (Interface foundation, rule 7; *starting figures*). Floor: 4.5:1 against the darkest vellum tone under the letters, including a sheet's browned edge (decision A4). The kit offers no other pair |
| Text contrast, unavailable lettering | Standard | Unavailable lines only | Designed | Faded ink 4.2:1. WCAG 1.4.3 exempts inactive controls; the stroke through the words carries the state, so contrast is not the only cue |
| Text contrast, letters cut in brass | Standard | Name strip, key tiles | Not measured | Interface foundation rule 7 marks this pair "Not measured". Floor: 4.5:1 between the letter and the brightest tone of brass touching it (dark lettering against the ground's lightest tone is the easy case; the art bible's rule for dark lettering is the darkest ground tone, so measure both and keep the worse) (decision A4). Lettering is only cut in brass kept bright |
| Contrast of interface graphics | Standard | Tube levels, the action shape, marks, the aim mark | Not measured | WCAG 1.4.11, 3:1: a tube's level against the empty glass beside it; the lozenge's brass against its empty seat; a mark against its frame. Shape already differs in each case; this is the value floor the art bible's UX view asks for ("ready and spent differ in brightness and not only in shape") |
| Colourblind mode, protanopia / deuteranopia / tritanopia | Standard | All colour-coded gameplay | Met by design; no mode | There is no colour-coded gameplay. Every pair the art bible's Section 4 lists as able to fail has a shape backup (Colour-as-Only-Indicator Audit below). A palette mode would recolour nothing that means anything (decision A2). A simulated check of screenshots is still owed (Test Plan) |
| Colour-as-only-indicator audit | Basic | All UI and gameplay | Done for the 13 systems (table below) | Every row has a non-colour backup that is part of the GDD's own rule |
| UI scaling | Standard | All interface | Designed as fixed scale | The interface fills the screen at the same share on every display (Interface foundation, rules 2 and 3). There is no separate interface-scale option: reading text scales by the text size option, and the HUD has no scale option (HUD rule 39). This answers the art bible's proposed floor "an interface scale setting with at least three steps" with the three text sizes (decision A3) |
| High contrast mode | Comprehensive | Menus | Out of scope | Plates are already opaque (Interface foundation, rule 6) and the world behind a panel is not seen through it. Known Intentional Limitations, row 5 |
| Brightness / gamma | Basic | Global | Not yet owned | Belongs to 4 Period rendering and 28 Settings, not yet written. Forward commitment: a brightness setting with a reference image, range set by 4 |
| Screen flash / strobe | Basic | All VFX and interface | Designed | No flash of the whole picture, ever (Combat presentation, rule 49). At most `flash_max`, 3, flashes a second on any interface piece (Interface foundation, rule 42), and no flash larger than its piece. A plate begins at most `flash_max` knocks, jolts and reels a second (HUD rule 16, ruling R83). At most 3 bright effects begin a second; the fourth is drawn dim; any covering over 25% of the picture is dim; one over a creature's tell is dim (Combat presentation, rule 49). A burst's light comes on in one frame only with a burst drawn at full, and is one beginning with it; beside a dim burst, and for every light under Dimmed, it rises over `light_rise`, 0.1 s (rule 10a; ruling R100). The `bright_effects` option dims them all. A photosensitivity line is shown on the title screen when 35 exists (decision A10) |
| Motion reduction | Raised (Comprehensive) | Interface, HUD, view | Designed | Interface motion Off: screens arrive in place, no piece moves, no plate knocks, reels or jolts, no idle face is shown, the edge mark does not punch (Interface foundation rule 42; HUD rules 11a, 17, 37; Combat presentation rule 29). `view_kick` Off and `slowed_moments` Off (Combat presentation, rule 50). `view_bob` Off, which also stops the dip on landing (Party movement and camera). Field of view 50° to 75° (`view_fov`, same document) |
| Subtitles on/off | Basic | Spoken lines | Forward commitment | No spoken lines in the combat room. When 38 People and conversation brings voiced lines, every spoken line shows its words, on by default (decision A5) |
| Subtitles, speaker identification | Standard | Spoken lines | Forward commitment | Speaker's name in words before the line, never by colour (decision A5) |
| Subtitles, style customisation | Comprehensive | Subtitles | Partly: text size and plain lettering apply | Subtitles are reading-face text, so the text size and plain lettering options apply. Colour and background options are out of scope (row 6) |
| Captions for gameplay-critical sounds | Comprehensive: keys only; display forward to system 42 | The 34 Tell and Critical sounds | Keys designed; display forward to 42 | Caption keys exist for all 34 (Combat presentation, rule 46; UI Requirements). Display belongs to 42 Accessibility options, which must ask the HUD for a place (HUD rule 36). Every such sound has a named visible equal; for 17 creature sounds it is seen only while the creature is in view (Known Intentional Limitations, row 1b), which is the gap captions would close |

### Color-as-Only-Indicator Audit

Every place where a colour appears with meaning, and the non-colour carrier
that the GDD itself makes the primary one.

| Location | Color Signal | What It Communicates | Non-Color Backup | Status |
|----------|-------------|---------------------|-----------------|--------|
| Health and mana tubes (HUD rules 12, 14) | Madder level, woad level | Which tube is health, which is mana | Round caps and a drop for health; pointed caps and a star for mana; fixed position (health above). Madder against woad is 1.1:1 (art bible, Section 4), so the shape is the only reliable cue, by design | Designed |
| Focus on a line of words (Interface foundation, rule 7) | Madder ink | This line has focus | The brass hand beside it and one pen stroke under the words | Designed |
| Focus on a tile or cell | Brighter metal | This piece has focus | The brass hand above it, pointing down | Designed |
| Unavailable piece (Interface foundation, rule 7) | Faded ink, dulled tile | Cannot be used now | One stroke through the words or across the tile; the reason line says why | Designed |
| Chosen row (Interface foundation, rule 7) | Red wax | This row is chosen | The drop of wax is present or absent (a shape) | Designed |
| Toggle (Interface foundation, rule 7) | Red showing on the bolt | On | The bolt is shot across or drawn back | Designed |
| Who is up (HUD rule 23) | Brighter brass on that plate | Whose press is next | The yoke with the brass hand stands on that plate only; a tick at that slot's pitch (HUD rule 38) | Designed |
| A hero's band (HUD rule 15) | None | Whole, Hurt, Grave | Bites broken out of the board's upper edge, and an iron staple for Grave | Designed |
| A hero's hand (HUD rule 19) | None | Ready, winding up, held, spent, broken, down, barred | Seven outlines of one piece | Designed |
| A condition's mark (HUD rule 27) | Possibly a tint | Which condition, harm or boon, rank, time left | The condition's own shape; the frame differs for harm and boon; one to three pips; a stepped clock | Designed; the frame's shape for harm and boon must differ in outline, not only tone (HUD spec) |
| Creature standing (Creature roster, rule 18) | None allowed | How dangerous | The standing word in the read; "not today" is lettered exactly as "Slight" (HUD rule 30) | Designed |
| Edge mark (Combat presentation, rule 29) | Dark iron, never red | A blow came from this side | Its place on the left or right edge and height along it; barbed for behind; hollow for turned; length for quality | Designed |
| Creature tells (Combat presentation, rule 4) | None allowed | Wind-up, lock, open | Poses and placed sounds | Designed |
| Fire and magic effects | Warm or cold light | An effect landed | Shape, place and sound of the effect; rule 4 bars meaning by colour | Designed |
| Map (33, not yet written) | Madder north point (art bible, amendment item 9) | North | The rose's shape | Forward; 33 must keep this rule |

---

## Motor Accessibility

The game asks for movement with one hand while the other aims and acts, in
real time. The GDDs remove every chord and every hold that cannot be a
toggle, keep all four acts on one button each, and remember a press made a
moment early. What they do not remove is the fight's tempo (Known Intentional
Limitations, row 1).

| Feature | Target Tier | Scope | Status | Implementation Notes |
|---------|-------------|-------|--------|---------------------|
| Full input remapping | Standard | Every action, both devices | Designed (Input and bindings, rules 6 to 8) | Two slots per action per device; per device kind; clash swaps with a message; a swap that would make a new clash is refused (ruling R54); essential actions can never be left unbound; reset per action, per device or all; stored with options, not in a save. Esc and the Menu button are reserved so the player cannot lock themselves out. The bindings screen shows both devices whichever is active |
| No chords | Standard | All bindings | Designed (Input and bindings, rule 7) | Shift, Ctrl and Alt are plain keys; no binding is two keys |
| Input method switching | Standard | PC | Designed (Input and bindings, rule 9; Interface foundation, rule 29) | Both devices work at all times; button pictures follow the last device used within `device_swap_time`, 0.10 s; a prompt keeps the width of its widest picture so nothing moves |
| Keys by position | Standard | Keyboard defaults | Designed (Input and bindings, rule 14) | Movement keys sit under the same fingers on any layout; prompts show the player's own letter |
| Keyboard-only play | Standard | All gameplay | Designed by remapping | Keyboard alone is possible: `look` takes four buttons (Input and bindings, rule 7, ruling R56), so a player can move, look, act and step heroes without the mouse. Mouse alone is not possible (`move` cannot take the mouse). Test Plan, keyboard-only play |
| One-hand play | Not tiered | All gameplay | Not supported, not tested | Moving (four keys) and looking (four keys) at once, plus acts, is not one hand. No one-hand mode or preset; an open question for 42 |
| Hold-to-press alternatives | Standard | Every held action | Designed (Input and bindings, rule 13) | Today `walk_slowly` and `free_pointer`. Any system that adds a held action gets the toggle without asking. Hero commands are single presses (Hero actions, UI Requirements: "Nothing is held and nothing is a chord") |
| Rapid input alternatives | Standard | All inputs | Not needed | Nothing asks for repeated presses. Mashing is punished by the fight, not by a rule (Hero actions, Player Fantasy) |
| Timing tolerance for acts | Standard (partial) | Hero acts | Designed (Hero actions, `press_memory`) | A press made up to 0.15 s before a hero is up is kept and taken (Hero actions, rule 7 and States 4). No timing multiplier: Known Intentional Limitations, row 1 |
| Timed inputs in the interface | Standard | Menus, notices, prompts | Designed | No notice or menu times out. The one interface timer is bindings Capture (`capture_timeout`, 5 s), which cancels and leaves the old binding whole (Input and bindings, rule 8). A notice that must be answered by a player with no working controller accepts any input (Interface foundation, rule 24) |
| Pause during play | Basic | All gameplay states | Designed with two exceptions | The pause menu opens over Exploring and over a staged Entrance (Game flow, rule 11 table). Every menu stops the world (owner's decision; Game flow rule 4). Exceptions: Defeat's Watching phase, `party_down_hold`, 1.5 s, where no press acts; and Loading and Crossing, where the world is already stopped. Losing the controller or window focus pauses (Game flow, rule 17; `pause_on_focus_loss` On) |
| Aim assist | Standard | Shots and aimed bursts | Not applicable as such | Aim is the view line, read at release (Hero actions, rule 14). The aim mark shows only when a press would aim, or always with `aim_mark` "Always" (HUD rules 32 and 39). Look sensitivity, invert and dead zones are player options (Input and bindings, Tuning Knobs). No magnetism: open question for 42 |
| Movement assists | Standard | Movement | Designed in part | `walk_slowly` toggle; a stick at full push never moves the party below `speed_floor` (ruling R87). No auto-run; movement is a held direction. Open question for 42 |
| Platforming assists | N/A | | N/A | The party cannot jump (Party movement and camera; Input and bindings rule 4, "Not yet actions") |
| HUD element repositioning | Comprehensive | | Out of scope | HUD rule 39. Known Intentional Limitations, row 3 |
| Target size | Standard | Everything clickable or focusable | Designed (Interface foundation, rule 9) | At least `min_target`, 16 units, in each direction: 32 px at 720 lines, 48 px at 1080 |
| Nothing by pointer alone | Standard | Every screen | Designed (Interface foundation, rule 17) | Every act works on a controller alone and on keys alone; nothing on hover that is not on focus; every drag has a pick-up and put-down by `confirm`. On the HUD the free pointer brightens a corner key's metal and draws no hand; a plate shows nothing until clicked (Interface foundation rule 11 and HUD rule 26, which agree since ruling R95); every click there equals a bound action |
| Vibration | Standard | Controller | Designed (Input and bindings, rule 20) | On or off, and strength. It carries nothing that is not also seen and heard (Combat presentation, UI Requirements) |

---

## Cognitive Accessibility

The fight asks the player to watch one creature and track four heroes'
hands. The GDDs put the four hands at the edge of sight as seven outlines of
one shape, give words three fixed places on the HUD, and answer every press.
What they leave thin is any record of the passing lines (decision A6).

| Feature | Target Tier | Scope | Status | Implementation Notes |
|---------|-------------|-------|--------|---------------------|
| Difficulty options | Standard | | Out of scope | Pillar 2 and the anti-pillar "NOT enemy scaling". Known Intentional Limitations, row 2 |
| Pause anywhere | Basic | All gameplay | Designed, with the exceptions in Motor | Every screen stops the world; nothing queued while stopped (Game flow, rule 14) |
| Every press answers | Standard | Every screen and the HUD | Designed (Interface foundation, rule 44; HUD rule 28) | A press acts or says why, in the same frame, with the refusal cue. The two silent cases are listed (Interface foundation, rule 44) |
| Unavailable things stay in place and say why | Standard | Every screen | Designed (Interface foundation, rule 8) | A piece that cannot be used keeps its place, takes focus and shows its reason |
| Fixed places for words | Standard | HUD | Designed (HUD rules 28 to 30) | What the player's press met: above the party. What the game says: upper left. The creature looked at: top centre. Never moved |
| Reading time for passing lines | Standard (partial) | Messages, reasons | Designed below the template's 5 s; mitigation forward, system 35 | Message time is 2.0 to 8.0 s by length (Interface foundation, formula 6). A message's facts are also on a lasting piece in every case but two (condition not laid, cure too weak). Mitigation: a history of past lines (decision A6), a forward commitment to 35 that no GDD yet asks for. Notices never time out |
| Tutorial persistence | Standard | | Forward commitment | 41 Onboarding teaches without a tutorial screen (systems index). Anything it shows in words must be findable again (forward requirement for 41) |
| Objective clarity, navigation assists | Standard | | Not applicable by design | No quest markers or fast travel (anti-pillar). The map's corner is kept for 33 Map, which must carry nothing needed in a fight (art bible, Section 7, UX view) |
| Visual indicators for audio-only information | Standard | All sounds that carry information | Designed, except 17 creature sounds while the creature is out of view (Known Intentional Limitations, row 1b) | Sound playback and mix rule 21; Combat presentation rules 4 and 46. See the SFX audit |
| Nothing hidden | Standard | Numbers | Designed | Every number the HUD leaves out is on the hero sheet within one press (HUD rule 10; 32 Hero menus, forward). `harm_numbers` On shows harm on creatures (Combat presentation, rule 28). The account of a blow is kept for the last 32 hits (Hits, UI Requirements; Combat presentation rule 52) |
| Cognitive load documentation | Comprehensive | Per system | Done (Per-Feature Matrix) | The fight: one creature's tell, four hands, who is up. Above the review trigger of 4; compensated by outline-only reading, the slot-pitched sounds and pause |

---

## Auditory Accessibility

The combat room has no spoken words. Its sounds carry a great deal: a hero
ready, an act broken, a creature's wind-up, a blow from behind. Every one of
importance Tell or above has a named visible equal by rule.

| Feature | Target Tier | Scope | Status | Implementation Notes |
|---------|-------------|-------|--------|---------------------|
| Subtitles for all spoken dialogue | Basic | Spoken lines | Forward commitment | None in the combat room. 38 People and conversation: every spoken line shown in words, on by default (decision A5) |
| Captions for gameplay-critical SFX | Comprehensive: keys only; display forward to system 42 | The 34 Tell and Critical sounds | Keys designed; display forward to 42 | `sound.<name>` keys, in the `sound.` group of Interface foundation's rule 32 (Combat presentation, rule 46 and UI Requirements; ruling R93). Display: 42 Accessibility options, with a place asked of the HUD under its rule 36 |
| Mono audio | Comprehensive, raised | Global | Designed (Sound playback and mix, rule 23) | In Mono every pan is 0. Which hero acted is still seen on the plates, and the slot pitch of the up tick and the ready cue still tells whose turn it is (HUD rule 38; Combat presentation rule 12) |
| Independent volume controls | Basic | Five groups | Designed (Sound playback and mix, rule 4) | Master, Music, Effects (with Ambience), Voices, Interface; steps 0 to 10; a sample at the new level plays as a slider moves. A creature's cries are in Effects, so turning Voices down never hides a warning (rule 3) |
| Mute in background | Basic | Global | Designed (Sound playback and mix, rule 23) | `mute_in_background` |
| Visual representations for directional audio | Comprehensive | Blows on the party | Designed for blows only | The edge mark says which side a blow on the party came from (Combat presentation, rule 29). A creature's wind-up from behind is heard and not seen; the open question below asks whether 42 adds a mark |
| Game runs the same with no sound | Basic | All | Designed (Sound playback and mix, rule 22) | Nothing waits on a sound |

### Gameplay-Critical SFX Audit

The 34 sounds of importance Tell or Critical in the combat room (Combat
presentation, rule 46). Each has a visible equal named in that rule. For 17,
the creature sounds, that equal is seen only while the creature is in view
(Known Intentional Limitations, row 1b). A caption key, `sound.<name>`, exists
for each.

| Sound Effect | What It Communicates | Visual Backup | Caption Required | Status |
|-------------|---------------------|--------------|-----------------|--------|
| `hero.fall` (Critical) | A hero is down | The plate's Down look: down picture, empty seat with no studs, empty tube (HUD rule 18) | No; key exists | Designed |
| `voice.<set>.fall` (4) | Which hero fell | The same plate | No; key exists | Designed |
| `hero.ready.1` to `.4` | That hero's hand is ready | The solid lozenge (HUD rule 19) | No; key exists | Designed |
| `act.break` | An act was broken | The notched lozenge and a message (HUD rules 19, 29) | No; key exists | Designed |
| `hero.stagger` | A hero is staggered | The reel; with motion off the iron cleat (HUD rule 17). A stagger inside `knock_gap` shows neither and is told by the hurt picture and the broken shape if an act was lost (ruling R83). A stagger that broke nothing and falls inside the gap with motion off is told only by the hurt picture | No; key exists | Designed; see Open Questions |
| `hero.band_grave` | A hero entered Grave | Two bites and the staple (HUD rule 15) | No; key exists | Designed |
| `hero.rise` | A hero is raised | The plate standing again, seat Spent (HUD rule 18) | No; key exists | Designed |
| `party.blow.behind` | A blow from behind | The barbed edge mark (Combat presentation, rule 29) | No; key exists | Designed |
| `hit.immune` | A blow took nothing | The pale puff on the creature (Combat presentation, rule 23) | No; key exists | Designed |
| `<kind>.hunt` (4) | A creature has begun to hunt the party | Its fighting pose | Yes, if the creature is out of view; key exists | Designed in view only; a gap while out of view (Limitation 1b) |
| `<kind>.<act>.windup` (7), `tell.crest`, `tell.lock` | A creature's act is coming; its aim is locked | Its wind-up and locked poses (Combat presentation, rule 12) | Yes, if the creature is out of view; key exists | Designed in view only; a gap while out of view (Limitation 1b) |
| `<kind>.open` (4) | A creature is open | Its open pose | Yes, if out of view; key exists | Designed in view only; a gap while out of view (Limitation 1b) |
| `cond.lay.body.hero`, `cond.lay.mind.hero` | A condition was laid on a hero | The mark on the plate and a message (HUD rules 27, 29) | No; key exists | Designed |

The three rows marked "if out of view", 17 sounds in all, are why captions
are in scope: a player who cannot hear does not learn of a creature behind
them until it is in view. A hearing player looking away hears it, so this is
a real gap, carried as Known Intentional Limitations row 1b; the caption is
the remedy when 42 is written.

---

## Platform Accessibility API Integration

| Platform | API / Standard | Features Planned | Status | Notes |
|----------|---------------|-----------------|--------|-------|
| Xbox (GDK) | XAG | None | N/A | No Xbox release planned |
| PlayStation 5 | Sony guidelines | None | N/A | No PlayStation release planned |
| Steam (PC) | Steam Input | Controller pictures and remapping through Steam Input alongside the game's own | Forward (44 Store platform integration) | In-game remapping stays for both devices (Input and bindings, rule 7). Store pictures may be supplied by 44 (Interface foundation, rule 27) |
| Steam / Epic on-screen keyboard | Store keyboard | Replace the letter board where offered | Forward (44) | Interface foundation, rule 40 |
| iOS | VoiceOver | None | N/A | No mobile release |
| Android | TalkBack | None | N/A | No mobile release |
| PC (Screen Reader) | AccessKit through Godot Control nodes (`docs/engine-reference/godot/modules/ui.md`) | None now. Kept possible: every piece that takes focus has a name from a text key | Out of scope at this tier | Whether the kit's painted pieces are built on Control nodes that AccessKit can read is an architecture question. The HUD already names its corner keys "for a reader that speaks them" (`ui.hud.key.*`, HUD UI Requirements) |

---

## Per-Feature Accessibility Matrix

One row per approved system. "Addressed" means every concern listed is met
by a rule in that system's GDD or this document; "Partial" means a concern is
carried as an Open Question or a limitation.

| System | Visual Concerns | Motor Concerns | Cognitive Concerns | Auditory Concerns | Addressed | Notes |
|--------|----------------|---------------|-------------------|------------------|-----------|-------|
| 1 Input and bindings | Button pictures must follow the device | Remapping, holds, chords, dead zones | Clash messages must say what moved | Capture and refusal cues need words | Yes | Rules 6 to 13; UI Requirements |
| 2 Party movement and camera | Motion sickness from bob, dip and field of view | Held movement; no auto-run | Cannot jump; no "cannot go there" message | None | Partial | `view_bob`, `view_fov`; auto-run is an open question |
| 6 Game flow | The held world must read as held | Pause allowed almost everywhere | Why the game paused is shown in words | The paused cue is heard while paused | Partial | Held world is shown undimmed (Interface foundation, rule 10); Defeat's 1.5 s Watching is unpausable |
| 7 Heroes and party | Health and mana told apart | None | Numbers off the HUD, on the sheet | Band cues have visible equals | Yes | HUD rules 12 to 15 |
| 8 Hero actions | Seven hand states at thumbnail size | Real-time timing; one press per act; `press_memory` | Four hands at once | Ready and up by slot pitch | Partial | Timing: limitation row 1 |
| 9 Hits, damage and defence | Which hero, how hard, which side | None | Account of a blow for the last 32 hits | Blow from behind has the barbed mark | Yes | Edge mark; account (32, 31) |
| 10 Conditions | Marks by shape, rank by pips, time by steps | None | Up to 12 per bearer, 2 shown and a tally | Laying cues have marks | Yes | Full list on the hero sheet (32) |
| 12 Creature behaviour | Tells by pose | Tells set the tempo | Reading patterns | Tells by sound, out of view | Partial | Slowing tells: open question for 42 (its UI Requirements) |
| 13 Creature roster and threat reading | The read is words; standing by word, never colour | None | Four standing words, two hurt words | None | Yes | HUD rule 30 |
| 29 Interface foundation | Text floors, sizes, contrast pairs | Targets, focus, no hover or drag only | Every press answers; unavailable stays | No cue is the only sign | Yes | The base of every row here |
| 30 HUD | Smallest parts at 720 lines (HUD yardstick) | Click is never the only way | Three word places | Every sound has a shape | Partial | No repositioning: limitation row 3 |
| 31 Combat presentation and feedback | Flashes, bright effects, kick | Vibration optional | Effects never hide a tell (ruling R79) | Every Tell has a visible equal | Yes | Four options (rule 50) |
| 36 Sound playback and mix | None | None | None | Five volumes, mono, nothing waits on sound | Yes | Rules 4, 21 to 23 |

---

## Accessibility Test Plan

| Feature | Test Method | Test Cases | Pass Criteria | Responsible | Status |
|---------|------------|------------|--------------|-------------|--------|
| Text contrast | Automated contrast check on screenshots of final art | Every lettering pair of Interface foundation rule 7, sampled at the darkest ground tone under the letters, including browned sheet edges; letters cut in brass sampled against the brightest brass touching them | Read lettering at least 4.5:1; small capitals on brass at least 4.5:1; faded ink exempt | ux-designer | Not Started |
| Graphic contrast | Automated, same screenshots | Tube level against empty glass; lozenge against seat; mark against frame; aim mark against sky and shade | At least 3:1 | ux-designer | Not Started |
| Text floor | Automated (Interface foundation, formula 5) | 1280x720, 1920x1080, 1680x1050, 1280x1024, 3840x2160, a 32:9 screen | Body of the reading face at least max(screen height / 45, 18) px: 18 at 720 lines, 24 at 1080, 48 at 2160; default text size Standard on 16:9, 16:10 and 32:9, Large on 1280x1024 | qa-tester | Not Started |
| Text sizes | Manual, screenshots | HUD with a two-line reason, three messages and the read at Standard, Large, Largest | Nothing clipped or overlapping. The only entries into the 240 by 96 clear middle: the say line by 6 units at Large and 18 at Largest with two lines, and at Largest a single message taller than 120 units | qa-tester | Not Started |
| Colour independence | Manual: each screenshot turned to greyscale and passed through a deuteranopia, a protanopia and a tritanopia simulator (four images per screenshot) | The case list: the seven hand looks (ready, winding up, held, spent, broken, down, barred); health tube and mana tube; the three bands (whole, Hurt, Grave); a harm mark and a boon mark; who is up; a menu row at Rest, Focused, Unavailable, Unavailable with focus, chosen, and a toggle off and on | Each of three testers, none of whom has seen the design, names every case correctly on every one of the four images: 100% | ux-designer | Not Started |
| Remapping | Manual | Every action rebound on both devices; the combat room played through; a clash; a refused swap; Capture timeout | All actions work; clash and refusal messages correct; bindings persist across restart | qa-tester | Not Started |
| Keyboard-only play | Manual | `look` on four keys; the combat room played through | Room can be won with keys alone | qa-tester | Not Started |
| Controller-only play | Manual | Every screen in the build, by controller alone | No step needs a pointer (Interface foundation, rule 17) | qa-tester | Not Started |
| Hold or toggle | Manual | `walk_slowly` and `free_pointer` in toggle mode | No state needs a sustained hold | qa-tester | Not Started |
| Reduced motion | Manual with screenshots | Interface motion Off, `view_kick` Off, `slowed_moments` Off, `view_bob` Off; a fight with blows, staggers, refusals | No plate or piece moves; no idle face; every movement's still equal shows (HUD rule 37) | ux-designer | Not Started |
| Flashes | Manual frame capture | A fight with repeated bursts and blows on one hero | No piece flashes more than 3 times a second; no plate begins more than 3 movements a second; no whole-picture flash; the place a burst lights comes to its full brightness within one frame no more than 3 times a second; a dim burst's own light, and every light under `bright_effects` Dimmed, takes at least 0.1 s to come on (six frames at 60 a second) (Combat presentation, rule 10a; ruling R100) | qa-tester | Not Started |
| Sound off | Manual: the combat room played with the sound off | A full fight; then a creature winding up behind the party | Tester names which hero was hit and how badly, who is ready and who is up, from the screen alone, for 10 of 10 prompted moments. For the wind-up behind, the tester records yes or no to "did anything on screen show it before it struck?". This part passes when the answer is recorded. Today's expected answer is no, which is the known Limitation 1b and not a failure of this test; a yes means 1b can be closed | ux-designer | Not Started |
| Mono | Manual | Fight in Mono | Who is up is still told by the plates and slot pitch | qa-tester | Not Started |
| User test, motor | User testing | One player using the keyboard alone, with `look` on keys | Completes the combat room; reports no lockout | producer | Not Started |
| Target size | Automated, on screenshots at 1280x720 and 1920x1080 | Every piece that takes focus or a click: rows, keys, prompts, plates, corner keys | Each at least 16 units in each direction: at least 32 px at 720 lines and 48 px at 1080 | qa-tester | Not Started |
| Options applied at once | Manual | Change text size (Standard to Largest) and plain lettering (Off to On) on the options screen | The sample block and every visible line change in the frame the value changes, without leaving the screen; 0 screens need reopening | qa-tester | Not Started |
| Any-input notice with no working controller | Manual | Unplug the only controller during a fight | The pause panel and the "controller lost" notice show; one key press or one mouse click answers it; the pause panel stays open; 1 input needed | qa-tester | Not Started |
| Vibration | Manual | Vibration Off, then strength at its lowest and highest, in a fight with blows | Off: 0 vibrations; each strength felt as set; every vibration coincides with an event also seen on screen (Combat presentation, UI Requirements) | qa-tester | Not Started |
| Text growth | Automated, on a pseudo-language build with every string 40% longer | Every screen in the build and the HUD | 0 words clipped; any line that does not fit ends in an ellipsis and shows in full on the reason line (Interface foundation, rule 37) | qa-tester | Not Started |

---

## Known Intentional Limitations

| Feature | Tier Required | Why Not Included | Risk / Impact | Mitigation |
|---------|--------------|-----------------|--------------|------------|
| 1. Extending the fight's timing (a slower world, a timing multiplier) | Standard (its timing line read strictly) | Timing four acts against tells is the game (Pillar 4). Game flow's world speed exists (its rule 7) but every request is cut to `slow_max_duration`, 1.0 s, so a lasting slow world would need that rule changed | Players with slow reaction or limited dexterity may not be able to win fights | Pause anywhere; `press_memory`; outline-only states readable at a glance; every tell has pose and sound. Creature behaviour names world speed as the hook for 42 (its UI Requirements). Open Questions, row 1 |
| 1b. A creature sound heard with no picture: 17 sounds (`<kind>.hunt` 4, `<kind>.<act>.windup` 7, `tell.crest`, `tell.lock`, `<kind>.open` 4) whose visible equal is the creature's pose | Comprehensive (visual indicators for all gameplay-critical audio) | The equal is the creature itself; a creature out of view shows no pose, and no GDD yet gives an on-screen mark for a sound from out of view | A deaf player does not learn of a creature behind the party until it is in view or a blow lands | The edge mark tells the side of a blow that lands (Combat presentation, rule 29); captions from 42 once designed. Open Questions, row 3 |
| 2. Difficulty options and assist modes | Comprehensive | Pillar 2 ("Danger is the only gate") and the anti-pillar "NOT enemy scaling": a weaker creature changes the meaning of the world's roads | Players who cannot win a fight are shut out of the ground beyond it | Every road is open from the first minute, so another road can be tried (Pillar 3, "there must always be another road"); threat is read before a fight (the read). Revisit with 42 |
| 3. HUD repositioning, scaling, hiding | Comprehensive | HUD rule 39: the four hands are the game's instrument panel; Hero actions requires them at all times; the owner's layout fixes their place | Players with limited field of view cannot move the plates nearer the middle | The plates stand together at bottom centre within half the width (HUD rule 5); the edge frame keeps them central on wide screens (Interface foundation, rule 4); slot pitch tells who is up by ear |
| 4. Screen reader for menus | Comprehensive | The kit is painted pieces; whether they are Control nodes AccessKit can read is undecided | Blind players cannot use menus | Every piece that takes focus has a name from a text key, so it can be added later without new words. Open Questions |
| 5. High contrast mode | Exemplary | Plates are opaque made things already; a second look for every painted piece doubles the art | Low-vision players who need stark grounds | Contrast floors above; text size; plain lettering |
| 6. Subtitle colour, background and position | Exemplary | Scope | Some deaf players' legibility needs | Text size and plain lettering apply to subtitles |
| 7. Haptic stand-ins for every sound; external audit | Exemplary | Scope | Deaf players relying on haptics | Every Tell has a visible equal; vibration follows blows (Combat presentation, rule 33) |
| 8. Mouse-only play | Not tiered | `move` and `navigate` cannot take the mouse (Input and bindings, rule 7) | Players with one hand on a mouse only | Keyboard-only play is possible |

---

## Audit History

| Date | Auditor | Type | Scope | Findings Summary | Status |
|------|---------|------|-------|-----------------|--------|
| 2026-12-12 | Internal: ux-designer (agent), the author | Document review, not an audit | The 13 approved GDDs against the Standard tier | Standard met by design except the fight's timing (limitation 1); captions keyed, display open; message reading time under 5 s, mitigation forward to 35 (A6); contrast of letters cut in brass not measured | Open items in Open Questions |
| 2026-12-12 | Independent review (ux-review, agent) | Document review | This document | NEEDS REVISION, 4 blocking (visible equivalents for 17 sounds; the count of raised features; the tier header; two Test Plan rows); revised the same night | Revised |
| 2026-12-12 | Not assessed | Measurement | Contrast of letters cut in brass; contrast of interface graphics; colour simulation of screenshots; text floor on real screens; flash counts | Not Assessed: each needs final art or a build | Not Assessed |

---

## External Resources

| Resource | URL | Relevance |
|----------|-----|-----------|
| WCAG 2.1 | https://www.w3.org/TR/WCAG21/ | Contrast (1.4.3, 1.4.11) and flashes (2.3.1) |
| Game Accessibility Guidelines | https://gameaccessibilityguidelines.com | Checklist by category and cost |
| AbleGamers Player Panel | https://ablegamers.org/player-panel/ | User testing with disabled players |
| Xbox Accessibility Guidelines (XAG) | https://docs.microsoft.com/gaming/accessibility/guidelines | Reference checklist |
| Colour Blindness Simulator (Coblis) | https://www.color-blindness.com/coblis-color-blindness-simulator/ | Screenshot simulation for the colour test |
| Accessible Games Database | https://accessible.games | Examples |

---

## Open Questions

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| Should 42 offer a lasting slower world for players who need more time? It needs Game flow's rule 7 to allow a request longer than `slow_max_duration`, and the owner's view on Pillar 4 | 42 Accessibility options, with the owner | When 42 is designed | Open. Limitation 1 stands until then |
| Where do captions for the 34 Tell and Critical sounds show? Proposal: as slips in the HUD's message stack, in note ink, led by the source's name, under the same queue; a creature's sound from behind could carry the edge mark's side | 42, asking the HUD under its rule 36 | When 42 is designed | Open |
| Is a creature's wind-up from behind, heard but not seen, a fair loss for a deaf player (Known Intentional Limitations, row 1b)? A mark at the edge for a Tell from out of view would answer it | 42, with 31 | The combat room played once with the sound off | Open (Combat presentation's Open Questions has the same question for heroes' wind-ups) |
| A stagger that broke nothing, inside `knock_gap`, with motion off, shows only the hurt picture. Enough? | ux-designer, with 31 | The combat room's first playtest | Open |
| Can the kit's pieces be read by AccessKit? Which Godot node the kit is built on decides it | technical director | The architecture record for the interface layer (HUD Open Questions) | Open |
| One-hand presets (keyboard only) and an auto-run toggle | 42 | When 42 is designed | Open |
| Contrast of dark letters cut in bright brass | art director | Before the name strip and key tiles are painted | Open; floor set here (A4) |
| Hearing-aid compatibility: does any Tell rely only on content above 4 kHz? Every Tell has a named visible equal, but row 1b's 17 are seen only in view | audio director | Before the Tell sounds are final | Open; no Test Plan row until the audio director sets a method |
| A history of past lines (decision A6): where on the pause screen, how many lines | 35 Title and system menus | When 35 is designed | Forward, system 35. Decided here that it will exist; no GDD asks for it yet; its shape is 35's |

### Decisions made in this document

Each is the ux-designer's, on the owner's standing instruction; each may be
overruled.

- **A1.** The tier is Standard, except the fight's timing, a colourblind mode met by design and not yet checked, and speaker-identified subtitles forward to 38. Four Comprehensive features are designed and one, captions, is keyed with its display forward to 42.
- **A2.** No colourblind palette mode: no meaning is carried by colour, which
  meets the intent of Standard's "at least one colorblind mode".
- **A3.** No separate interface-scale option; the three text sizes answer the
  art bible's proposed floor of "an interface scale setting with at least
  three steps".
- **A4.** Contrast is measured against the worst tone under the letters; dark
  letters cut in brass must reach 4.5:1.
- **A5.** When spoken lines arrive (38), every one shows its words, on by
  default, with the speaker named in words.
- **A6.** A history of past message lines and reasons is reachable from the
  pause screen, once 35 replaces the bare one. Forward, system 35; no GDD asks
  for it yet.
- **A7, A8.** No decision stands under these two numbers. The first draft's
  numbering skipped them and nothing records why. The numbers are not reused,
  so that A9 and A10, which other documents may cite, keep theirs.
- **A9.** Every piece that takes focus carries a name from a text key, so a
  screen reader can be added later.
- **A10.** A photosensitivity line on the title screen (35). The combat room,
  which has no title, shows none.
