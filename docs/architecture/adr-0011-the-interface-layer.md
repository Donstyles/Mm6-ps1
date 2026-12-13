# ADR-0011: The interface layer

## Status

Proposed

## Date

2026-12-13

## Last Verified

2026-12-13, against Godot 4.7.2 stable (official Linux build). Ground measured for this record by
two spikes (`/tmp/claude-0/s/486740622801/scratchpad/arch/ui-scale-report.md`,
`prototypes/ui-scale-spike/`; `/tmp/claude-0/s/486740622801/scratchpad/arch/ui-focus-report.md`,
`prototypes/ui-focus-spike/`), plus six probes of this record in
`/tmp/claude-0/s/486740622801/scratchpad/arch/probe-0011/` (P1 to P6 below), each run under
`timeout 120`, headless unless marked Xvfb (OpenGL 3 on llvmpipe):

| Probe | What it showed |
|---|---|
| P1 `a_setup.gd` | A root's `setup` reaches `@tool` `Control` pieces by `%Unique` and by path before `add_child`; each `_ready` sees it. A piece whose `_get_minimum_size()` is zero keeps any size set; an engine `Label` refuses a size below its text unless it trims or wraps. Two `queue_redraw()` in a frame give one `_draw` |
| P2 `b_text.gd` | `TextLine` ellipsis at a set width; an inline object (`add_object`) placed in a line; `TextParagraph` wraps at word breaks, and breaks a word longer than the box only with `BREAK_ADAPTIVE`; line height steps with pixel size |
| P3 `c_draw.gd` (Xvfb) | A plate's grain tiled at half size with a source region wider than the texture, `texture_repeat` and mipmaps; `offset_transform_position` moves the drawing 16 px while `position` stays |
| P4 `--editor` | The headless editor, opened on a scene of `@tool` pieces, runs their editor path with no `setup`, at the preview scale. Its pixels were not seen |
| P5 `e_field.gd` | A `LineEdit` after `edit()` holds engine focus and types (`Aéd`, Backspace, caret keys, Shift+Home selection); with Enter, Escape, Tab and Down handled by an earlier `_input` it keeps editing and never submits |
| P6 `f_sig.gd` | A subclass method with a different parameter list from its parent's is a parse error, so the base piece's setter is named apart from a screen root's `setup` |

Every engine name used was checked in the 4.7.2 doctool XML. Not verified: a graphics card, a real window manager, operating
system display scaling, a real screen reader's speech, Windows UI Automation, the editor's pixels,
the game's own faces (not chosen yet).

## Decision Makers

The coordinating agent and the author of this record (an agent). The owner has delegated design and
technical decisions to the agents and may overrule any of them. Reviews: see Review record.

## Summary

The interface is one `CanvasLayer` at the window's own resolution over ADR-0002's world picture.
Nothing in the engine scales it: the kit multiplies its own unit sizes by `ui_scale` and rounds each
edge to a pixel, so lettering is drawn native and borders stay even at every scale. Every piece is a
`KitPiece`, a `@tool` `Control` subclass that takes no engine input; the kit owns one focus, hit-tests
the pointer itself, and lends the engine its focus only so a screen reader can follow it. Screens are
scenes the owner can open in the editor; each is bound to one mode of ADR-0004 and shown from the
kit's step in `f2_input`. The HUD is a tree of kit pieces that records announcements and draws in
`f6_present`, and every piece answers `describe()`, which the tests and the screen reader both read.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | UI (with text and input at its edges) |
| **Knowledge Risk** | HIGH: 4.5 AccessKit, 4.6 split focus, 4.7 `offset_transform_*` and new stretch defaults for new projects (`VERSION.md`, `modules/ui.md`, `breaking-changes.md`) |
| **References Consulted** | `VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/ui.md`, `modules/input.md`; the 4.7.2 doctool XML |
| **Post-Cutoff APIs Used** | `FOCUS_ACCESSIBILITY`, `grab_focus(hide_focus)`, `NOTIFICATION_ACCESSIBILITY_UPDATE`, `AccessibilityServer.update_set_*`, `SceneTree.is_accessibility_enabled()` (focus spike Q4, Q5); `Control.offset_transform_position` (P3); `Window.min_size` (scale spike) |
| **Verification Required** | A real screen reader on Windows and Linux (focus spike manual check); a graphics card and OS display scaling (scale spike manual check); the editor preview as the owner sees it; dead keys and paste in the text field |

Avoided: root stretch and `content_scale_factor` (soft text at fractional scales, scale spike);
`Viewport.oversampling_override`; MSDF fonts (heavier letters); engine `Container`s and `Theme` for
kit pieces; `Tween` (no motion needs one); `gui_disable_input` (stops `_input` too); erasing `ui_*`
actions (breaks the `LineEdit`). Project settings pinned in `project.godot`, each with a comment
citing this record: `display/window/stretch/mode="disabled"` (4.7 changed the default for new
projects), `gui/common/show_focus_state_on_pointer_event=0`, accessibility support left at Auto.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (Proposed), ADR-0004 (Proposed), ADR-0006 (Proposed), ADR-0009 (Proposed) |
| **Enables** | The kit's, the HUD's and Combat presentation's first stories; every screen of systems 19 and 32 to 35; ADR-0015 (stores the three options of Decision 2) and ADR-0016 (faces and languages, Decision 9) |
| **Blocks** | Every story that draws on the interface. First: `UiFormulas` and `UiUnits`, `KitPiece`, `Focus`, the combat room's pause panel |
| **Ordering Note** | Also follows ADR-0005 (`setup` before `add_child`, a root setting up its own descendants, capabilities handed out, `teardown`) and ADR-0007 (`Text`, schemas, the start-up failure screen), both read as they stand on 2026-12-13; they are not in the cell above by the coordinator's rule. ADR-0002 Decision 8 gives the world picture; it is cited, not decided here |

## Context

### Problem Statement

Every screen and the HUD are built from one kit (Interface foundation rule 6). The kit must draw
smooth lettering and painted made things over a world picture of 540 lines, at a scale that is
not a whole number on most screens; keep one focus for keys, controller and pointer over an engine
that splits them; let a screen reader follow that focus; and be built and tested headless. The owner
said: "The fixed view port is not modern. We will do the 4 hero portraits with health bars on the
bottom. Map most likely in the top right. Some nice trims and buttons. No full opaque bands", and
of the first mock-up: "i dont like the UI. its not beaitiful and diagetic. doesnt fit the game world.
font too pixelated. not the style i was going for." The look is the art bible's (Section 7). This
record makes sure the kit can carry it, and that the owner can open a screen in the editor and see it.

### Current State

No interface code exists. Two spikes answered architecture § 19 rows 11, 12 and 19.

### Constraints

- `ui_scale = min(w / 640, h / 360)`, not rounded (formula 1): 2.0 at 1280x720, 2.133 at 1366x768,
  2.625 at 1680x1050, 6.0 at 3840x2160. The scale spike found that the earlier "1 to 2" factor was a
  misreading; this formula is the one used.
- Only Input reads events and only Input's step acts on them (ADR-0009 Decision 2); only App connects
  signals; handlers record or defer; presentation only reads (ADR-0006 Decisions 3, 5).
- One `_process` (ADR-0004); no engine timer drives a rule.
- No autoloads; a `Node` is set up before `add_child` (ADR-0005 Decision 2).

### Requirements

The rows of § 15 for this record (GDD Requirements Addressed), the HUD's 0.5 ms (rule 41), and every
press answered in the frame it is read (Interface rule 44).

## Decision

### Decision 1: the tree, the layers and which mode shows which

```
App
 +- InputReader                          (ADR-0009: first, handles events)
 +- WorldDisplay (CanvasLayer 0)         ADR-0002 Decision 8: the world SubViewport, sized by code,
 |                                       drawn to the window by a TextureRect, linear filter
 +- InterfaceLayer (CanvasLayer 10, scale 1, at window pixels)
 |   +- Kit (Control, the whole window; extends KitPiece)
 |   |   +- OverWorld (Control)          interface rule 18 layer 1
 |   |   |   +- Marks                    Combat presentation's harm chips and edge marks (kit pieces)
 |   |   |   +- Hud                      HUD's root (Decision 7)
 |   |   +- Screens (Control)            layer 2: the open screens, bottom first
 |   |   +- Notices (Control)            layer 3: the one notice showing
 |   +- Pointer (Node2D)                 layer 4: drawn last (Decision 5)
 +- FailureLayer (CanvasLayer 100)       ADR-0007 Decision 8: App's start-up failure screen, engine
                                         Controls and theme; made only when Boot stops, never with the kit
```

Draw order is tree order. Which mode shows what:

| Top of Game flow's stack | OverWorld | Screens | Notices | Pointer |
|---|---|---|---|---|
| A base mode with no screen (Exploring, Watching) | HUD by its rule 7 | none | none | if Input's pointer is Free |
| A base mode whose screen is a sheet (Title, Loading) | hidden | that sheet | none | if Free |
| A panel over a base mode | HUD rule 7 rows 4, 5 | the panel | none | if Free |
| A sheet over anything | hidden | all open screens; only the top drawn (a sheet hides those beneath, rule 23) | none | if Free |
| Notice | as beneath | as beneath, drawn at Rest | the notice | if Free |

Why one layer with ordered children: the four layers of rule 18 are one canvas at one scale, and
tree order is the engine's own draw order. Why the world is not under a stretching container: the
scale spike measured that a `SubViewportContainer` with `stretch` resizes the world picture with the
interface scale; ADR-0002 Decision 8 sizes it by code. **Architecture § 6.3** still draws
`WorldLayer (SubViewportContainer, stretch on)`: an ask (Related).

### Decision 2: units, `ui_scale`, rounding and text sizes

The scale spike's way (d) is confirmed: **the kit multiplies its own sizes; the engine scales
nothing** (stretch mode disabled, `content_scale_factor` 1, no oversampling override, the layer
unscaled). Every engine way drew text native only at whole scales and 1-unit borders 1 or 2 px wide
at fractional ones; way (d) was native and even everywhere, placed every HUD marker exactly at 12
windows, and kept the drawn pointer exact (spike rows 2 to 4), for a relayout of about 1.2 ms per 75
nodes (row 5). Fallback: stretch `canvas_items`, `expand`, base 640x360 (spike a2).

**The rules, all in `UiFormulas` (pure static functions) and held by one `UiUnits`:**

1. `ui_scale` by formula 1, canvas by formula 2, the two frames by formula 3, from the window size in
   pixels. A unit is `ui_scale` pixels. The kit's coordinates are window pixels.
2. **An edge** at `u` units from the canvas origin is drawn at pixel `round(u * ui_scale)`. A piece's
   pixel rect is computed from its two absolute edges, so two pieces that share an edge in units share
   it in pixels. **A line meant to be t units thick** (a border, a stroke, a rule) is
   `max(1, round(t * ui_scale))` pixels thick at a rounded position, so every line of one kind is the
   same width (spike: edge rounding alone gave 1-or-2-px borders).
3. **Lettering** is set in whole pixels: a face's pixel size is
   `round(body_units * ui_scale / body_per_em)`, where `body_per_em` is the face's ascent plus descent
   at 100 px, divided by 100, measured once when the face is loaded. Grey antialiasing, hinting and
   subpixel positioning at the importer's defaults (4.7 changed the hinting default; the spike found
   no difference under way d). Dynamic outline faces, not MSDF.
4. **Text size** (rule 36): Standard, Large, Largest multiply the reading face's body by 1, 1.5, 2.
   Plain lettering swaps the hand face for the reading face at Large. The default, while the player
   has never set one, is formula 5's, worked again on every resize (Edge Cases).
5. **Art** is painted at 12 px a unit and only ever drawn smaller: imported with mipmaps, drawn with
   `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` (spike: without them a 1-px pattern aliases).
6. **The window**: App sets `Window.min_size` to `min_window` (1280x720) at stage 1. On a display
   smaller than that, formula 1 goes on below 2.0 (measured down to 0.75), the default text size is
   formula 5's, and the kit exposes `UiUnits.below_comfort()` for the options screen's line (rule 5).

**How a piece learns the scale and lays itself out again.** `UiUnits` is one object made by App and
refilled in place, never replaced (ADR-0005). It carries a `revision` that rises on every change.

| When | Who | What |
|---|---|---|
| Every frame, first in the kit's `f2_input` step | `Kit.step_interface` | Reads `WindowSize.pixels()` (App's adapter over the root window; a fake in tests) and the options Settings last handed it. If either changed: refills `UiUnits`, then calls `lay_out()` on OverWorld, Screens and Notices, top down |
| On `lay_out()` | each `KitPiece` | Places itself from its unit rect against its anchor frame (Decision 3), sets `position` and `size` in pixels, resets its own `TextLine`s at the new pixel sizes, calls `queue_redraw()`, then lays out its children |
| In `f6_present` | `Hud.present`, Combat presentation | Compare `units.revision()` with the one they last laid out at; lay out again if it moved |
| A change of language | App wires `Text.language_changed` to the kit and the HUD (handlers record a flag) | The words are set again at the next `step_interface` or `present` |

The new layout is drawn in the frame it is found (spike row 5: next frame whole). Focus, page and
scroll row are kept (Edge Cases); no arrival is replayed.

**Engine `Container`s and `Theme`:** not used by kit pieces. A `Container` sorts by minimum sizes and
theme separations in pixels; P1 measured that an engine `Label` refuses a size below its text,
which fights the kit's rounding. The kit's own layout pieces (`KitColumn`, `KitRow`, `KitGrid`) place
children in units. Faces, inks and art come from the kit's look data, not a `Theme`. The engine's
default theme remains for App's start-up failure screen and for editor-only tools.

### Decision 3: the kit's base piece

**Every piece is a `KitPiece`, a `@tool` script on a `Control` subclass**, and each kind of rule
6's table is a subclass (`KitPlate`, `KitLabel`, `KitChoice`, `KitList`, `KitBar`, `KitField` and the
rest, plus the layout pieces `KitColumn`, `KitRow`, `KitGrid`). Why a `Control`: it is what AccessKit
publishes (focus spike Q5), what the editor lays out and selects, and what clips. A script on engine
`Button`s would bring their input, focus and theme, which § 6.9 forbids.

Every piece, without exception:

- `focus_mode`: `FOCUS_ACCESSIBILITY` if it takes focus (rule 6's last column), else `FOCUS_NONE`.
  `mouse_filter = MOUSE_FILTER_IGNORE`. `auto_translate_mode` disabled. No engine signal of it is
  connected (`pressed`, `gui_input`, `focus_entered`, `mouse_entered`, `toggled`). It has no
  `_gui_input`.
- `_get_minimum_size()` returns `Vector2.ZERO`, so the size the kit sets is the size it gets (P1).
- Its place is authored **in units**: `@export var place_u: Rect2` against `@export var anchor_to:
  KitPiece.Anchor` (the sheet frame, a corner or edge of the edge frame, or its parent's content
  box). `position` and `size` in the scene file are outputs, overwritten by `lay_out()`.
- It draws itself in `_draw()` from its look entry: plates and keys as nine-slices with margins in
  units, edges and middle tiled or stretched as the art asks (P3: tiled at any scale, so grain is
  never stretched), a shadow drawn as a second nine-slice under the plate; lettering as `TextLine`
  or `TextParagraph` objects the piece owns (P2). A state change calls `queue_redraw()` only when a
  drawn value changed (P1: coalesced to one draw a frame), which is HUD rule 41's "a plate that has
  not changed is not drawn again".
- No band rule in code: nothing in the kit draws a full-width ground. A plate's art is opaque, and the
  spanning test of rule 10 is a check on `describe()` output (Validation 9).

**What a piece is handed.** A scene's root takes `setup(parts: KitParts, ...its owner's ports)` before
`add_child` and calls `setup_piece(parts)` on itself and on each piece of its own scene (found by `%UniqueName` or one
walk by type of its own children, never past a sub-scene's root), as ADR-0005 Decision 2 allows (P1
measured it for `@tool` `Control`s). `KitParts` is one record App builds at stage 10 and the kit
hands on: `units: UiUnits`, `text: Text`, `look: KitLook`, `input: InputActions` (queries only, for
button pictures), `logger: Log`. The focus owner is not handed to pieces: `Focus` reads pieces, and
pieces never call it. A nested piece that only displays (a picture inside a plate) still takes
`parts`, because it sizes itself in units.

**`KitLook`** is the kit's look data: `assets/data/ui_look.json` (an ADR-0007 schema owned by the
kit) naming, per piece kind and state, the texture, its nine-slice margins in units and in source
pixels, tile or stretch per region, the shadow's art and offset, the face files, the ink colours of
rule 7's pairs, and `pointer_size`. Textures and faces are loaded once at stage 10 by path. The art
director fills it; no code changes when the look does.

**The owner in the editor.** A screen is a `.tscn` under `src/ui/screens/` (the HUD
`src/ui/hud/hud.tscn`) made of kit pieces. Opened in the editor, each piece runs its editor path (P4):
with no `setup_piece`, it builds a preview `KitParts` once from the same `ui_look.json` and the
English text tables (read directly, editor only) at the root's `@export var preview_scale := 3.0` (a
1920x1080 window), and draws with the real faces and art. The owner sees the screen as at 1080 lines,
in English. They may edit each piece's `place_u`, `anchor_to`, look state and text key, and the order
of children; not `position`, `size`, theme overrides, focus or mouse settings (overwritten, or failed
by Validation 10). Not measured: dragging a piece writing its place back to `place_u` (a `@tool`
convenience the first kit story may add).

### Decision 4: one focus

The focus spike's way (b) is confirmed, with the reader linked by mirror.

- **`Focus` owns it.** One object per kit. It keeps a stack of focus layers, one per open screen and
  one for the notice; only the top layer takes input. It is the only writer of focus and the only
  caller of `grab_focus` in game code (CI grep, except App's failure screen).
- **Keys and controller**: `navigate` fires from Input reach `Focus` in the kit's `f2_input` step.
  A named neighbour wins; then formula 4 (`UiFormulas.nav_score`, `nav_side_weight` from data) over
  the top layer's pieces that take focus and are in view or in a list that can scroll to them; then
  a list or grid wraps on a fire with `repeat` false; a repeat never wraps (rule 12). Steppers and
  sliders take left and right. At most one step a frame (Input formula 8).
- **Pointer**: Decision 5.
- **Trap**: a layer is the trap. Pieces of lower layers are not candidates, and the pointer hit-test
  looks only at the top layer, so nothing beneath a panel or notice takes focus or a click (spike
  2d: by construction).
- **When the focused piece goes**: a piece that is hidden, freed or emptied tells nothing; `Focus`
  checks its piece at the start of each kit step and, if it is not in the tree or not visible, moves
  to the next piece of the same list, grid or plate, else the one before, else the layer's first
  (rule 15). An empty list shows its one Unavailable row. Unavailable keeps focus (rule 8).
- **Drawn**: the piece with focus draws the Focused look; `Focus` draws the one brass hand beside or
  above it. A covered layer keeps its focus in memory and draws it at Rest (rule 23). While
  exploring there is no focus layer, so no hand (rule 11, HUD rule 26).
- **Where focus starts and returns**: a layer opens on its screen's first piece (rule 14), or the
  remembered piece by `piece_id` when the screen asks for memory; when the layer above closes,
  focus returns to the piece it had.
- **Silencing the engine.** InputReader marks every event handled (ADR-0009 Decision 2), so no `ui_*`
  action, `_gui_input` or Tab walk acts. The one exception is the text field's keys (Decision 9).
- **The mirror** (Decision 8): when `get_tree().is_accessibility_enabled()`, `Focus` calls
  `piece.grab_focus(true)` (hidden engine focus) after each move; otherwise pieces take no engine
  focus at all (`FOCUS_ACCESSIBILITY` takes none without a reader, spike Q4).

Why not the engine's focus (way a): it hides pointer focus by default, does not trap a modal, leaves
focus null on hide or free, needs STOP and ALL on every piece against § 6.9, and its pointer rules
cannot be tested headless (16 of 54 checks failed headless). Way (b) passed 54 of 54 headless and
under X11, and costs about 5 µs a move (spike 2h).

### Decision 5: the pointer, hover and clicks

- **Position**: `InputActions.pointer(out)` gives window pixels (ADR-0009 Decision 12); the kit
  needs no conversion for drawing or hit-testing, because its coordinates are window pixels.
  `UiUnits.to_units(px)` gives units for `pointer_wake` and `drag_start`.
- **Drawn**: `Pointer` is a `Node2D` (spike: a `Node2D` pointer is exact, a snapped `Control` up to
  1 px off) whose position is the pointer's pixel, set in the kit's `f2_input` step, with the quill's
  nib at its origin, drawn `pointer_size` units high from `KitLook`. Shown only while
  `PointerState.mode` is Free (ADR-0009: `MOUSE_MODE_HIDDEN` in a window and
  `MOUSE_MODE_CONFINED_HIDDEN` in fullscreen and borderless, so the desktop's pointer never shows).
  Over a field being typed in, it draws the text bar (rule 45).
- **Controller**: the Input GDD hides the pointer while a controller is active (its rule 10), so no
  stick moves it. The spike showed a stick-moved pointer works through the same hit-test, if the
  design ever asks.
- **Hover and focus**: the kit hit-tests the top layer's pieces that take focus or a click, by their
  pixel rects, front to back. Pointer movement summed since the layer opened or focus last moved by
  other means, past `pointer_wake` units, moves focus to the piece under it (rule 13); a resting
  pointer never does; movement onto nothing leaves focus. If `navigate` and movement arrive in one
  frame, `navigate` wins. There is no separate hover look on screens: the brass hand is the sign.
- **Clicks**: the press gives focus at once and the Pressed look; the act is on the release over the
  same piece (rule 16), past `drag_start` a drag. At most one act a frame by stamp and order (rule 16,
  ruling R62).
- **Over the world**: while exploring with the pointer Free, the hit-test runs over the HUD's
  clickable pieces (plates, corner keys). The HUD acts on nothing (Decision 7): each clickable HUD
  piece carries an `act_id`, and the kit's step carries it out: `pick_1` to `pick_4` call Hero
  actions' pick port (an ask), `open:<screen>` calls that screen's `ScreenHandle`. A corner key under
  the pointer draws its metal brighter and no hand (HUD rule 26).
- **Captured or hidden**: in Looking (`MOUSE_MODE_CAPTURED`) the kit runs no hit-test; synthetic
  motion still moves the engine's hover there (spike 3b), which is harmless because every piece
  ignores the mouse.

### Decision 6: screens, modes and the kit's steps

**A screen is a scene built once by its owner and lent to the kit.**

1. **Built** at Boot stage 10 by its owner (App for Game flow's pause panel, stand-in Defeat and
   loading sheet): `instantiate()`, the root's `setup(parts, ...ports)`, then
   `Screens.define(def, root, asker) -> ScreenHandle`. `def` is rule 19's definition; `asker` is the
   owner's `ModeAsker` (ADR-0005 Decision 4); the handle is the owner's capability. A screen with no
   piece that takes focus is refused at `define` with one fault.
2. **Open**: `handle.open()` from a step or an answer asks `ModeRequests.request(mode_id, asker)` at
   once and returns the answer, Game flow's reason with a NO (rule 20). A displaced yes arrives by
   `asker_told`, which the kit records; the handle then reads "displaced".
3. **Shown**: the kit records `mode_changed` and `top_changed` in F0; in that frame's `f2_input`,
   after Input's step, `Kit.step_interface` adds the root under `Screens`, lays it out, opens its
   focus layer and delivers the frame's actions to it. Drawn whole, focus set, input live on the
   frame the mode takes effect (rule 20).
4. **Arrival**: formula 9's `settle`, set in `Kit.present` as `offset_transform_position` on the
   content node (P3: drawing moves, layout does not); the sheet's ground stays; hit-tests use the
   settled place; none with motion off.
5. **Closed** (owner's `close()`, `back` at the last level, or from outside): in that frame's
   `f2_input` the root is removed (`remove_child`, at once), its focus layer, text entry and notices
   dropped, and `_closed(from_outside)` called so it drops its draft. Kept for the next opening; freed
   at `teardown`.
6. **Swap** (rule 22): `handle.swap_to(other)` calls `ModeRequests.swap`.
7. **Game flow's modes**: the pause panel and Defeat send `ModeChoices.choose(mode_id, choice)`
   (ADR-0004 Decision 9), handed only to the kit and its screens; their pieces are `ModeRow.choices`.
8. **Loading** replaces the base, so screens above are closed from outside (`closed_from_outside`);
   the loading sheet's working mark turns on the interface clock.
9. **A Notice above**: the screen is Covered: drawn, focus at Rest, no input, still settling.

**Notices** (rule 24). `Notices.post(request) -> NoticeTicket` is a command, from a step or a
deferred answer (ADR-0007's data report notice calls it from a drain); from a handler, F6 or F7 it is
one fault. Over a running world a request must name the press it answers, pressed this frame or the
last (rule 24). The kit keeps one queue (`notice_queue_max`), asks `request(&"notice", kit_asker)` for
the first, and shows the next in the same mode when one is answered. The owner reads its ticket in a
later step. The data report's Continue leaves the Notice itself.

**Game flow's own notices** (stall, failure, leave failure, controller lost) are entered by Game flow
with its own token and answered through `ModeChoices`. The kit draws whichever Notice is on top, but
needs their kind and choices: **an ask of ADR-0004**. Two owners of one mode is a coordinator point
(Asks).

**The message line** (rule 25) is a model, `MessageLine`, owned by the kit: `post(key, args)` from a
step or an answer, timed by formula 6 on the interface clock in `Kit.present`, dropped on a base
change, held while a sheet is open. The HUD places and draws the showing slips (its rule 29).

**The kit's two steps**, both registered by App at stage 12:

| Phase | Step | Does |
|---|---|---|
| `f2_input`, after `InputSystem.read_input` | `Kit.step_interface(clocks)` | 1 units and options; 2 recorded mode changes: add, remove, cover screens and notices; 3 focus repair; 4 pointer: position, hit-test, wake; 5 deliver this frame's interface actions in delivery order to the top layer (one act per frame); 6 cues through `SoundRequests` (one per press, rule 41); 7 Input's overlay requests (text entry, letter board, capture) |
| `f6_present`, first | `Kit.present(clocks)` | arrival offsets, Pressed looks ending at `press_time`, message times, the working mark, the reason line and prompt row of the top layer, button pictures after a device change |

The kit's `f2_input` step is a step, so it may call commands (`request`, `choose`, its screens'
owners' ports, `SoundRequests.play`). Its handlers only record. It holds no `Deferrer`. `Kit.present`
reads and draws only.

### Decision 7: the HUD

`Hud` (`class_name Hud extends KitPiece`, root of `src/ui/hud/hud.tscn`) is a tree of kit pieces
under OverWorld, built by App: `instantiate()`, `setup(...)`, `add_child`.

- **Reads each frame**, in `present(clocks)` in `f6_present` after `Kit.present`: levels, hands,
  conditions and faces, the read, who is up, the top form (`KitLayers.top_form()`) and the level
  (`clocks.level_in_force()`), from the owners' read-only views (architecture § 13.4). Every level
  and shape is read when drawn and copied nowhere (HUD rule 2); a tube's level is turned into whole
  pixels with `UiUnits` (HUD formula 2).
- **Records from announcements** (ADR-0006 catalogue, "HUD R"): only what a query cannot give later:
  the moment of a blow for the tide mark and the knock, `press_refused`'s reason for the say line,
  `up_changed` for the tick, `read_*` for the read tag. Handlers set fields of the HUD's own state and
  nothing else. Its own short timers run on `clocks.interface_time()` (HUD rule 37).
- **Writes nothing**, calls no command, holds no `Deferrer`, asks no mode. Its cues go through
  `SoundRequests` in F6 (allowed by ADR-0006 Decision 5). Its clickable pieces carry `act_id`s the
  kit carries out (Decision 5).
- **Which pieces show** follows HUD rule 7's table from the level, the top form and the base mode,
  never a mode's name; pieces are hidden and shown in one frame.
- **Tested without a window**: `Hud` runs headless under `scene_root` with the owners' fakes
  (`FakeParty`, a recording hands view, `RecordingConditionLayer`, the roster's fake) and a
  `ManualClockSource`; the test emits the fakes' signals, calls `present`, and compares
  `describe(out)` against expected `PieceState`s (HUD rule 40). Nothing is rendered.

Combat presentation's harm chips and edge marks are kit pieces under `Marks`, made by Combat
presentation with `KitParts` and drawn in its own `present`. A chip's place comes from the world:
the camera's `unproject_position` gives world-picture pixels, and
`UiUnits.world_to_window(p, world_size_px)` scales them to window pixels (the picture fills the
window, ADR-0002 Decision 8).

### Decision 8: `describe()` and the screen reader

Every `KitPiece` answers `describe(out: Array[PieceState]) -> void`: it appends one `PieceState` for
itself (its `piece_id`, kind, state of rule 7, the words shown, value or checked, rect in units,
whether it is shown, whether it takes focus, the reason when Unavailable) and then asks its shown
children. The HUD's ids are rule 40's (`hud.plate.1` ...). The same record is the single source for
the reader: in `_notification(NOTIFICATION_ACCESSIBILITY_UPDATE)` a piece calls its own
`access_fill(state)` and sends role, name, value or checked, `FLAG_DISABLED` and the reason as
description through `AccessibilityServer` (spike Q5: name, role, checked and description reached
AT-SPI). A change to any of these calls `queue_accessibility_update()`. Roles: Choice and Key
`ROLE_BUTTON`; Toggle `ROLE_CHECK_BOX`; Stepper and Slider `ROLE_SLIDER` with its value; a list row
`ROLE_LIST_ITEM` with index and count; Tabs `ROLE_TAB`; Label and Text block `ROLE_STATIC_TEXT`;
Picture `ROLE_IMAGE` with its `access_key` words; Notice `ROLE_DIALOG` with `FLAG_MODAL`; the text
field is the engine's own entry (Decision 9). Plates are not published.

How a reader learns the focus: the mirror of Decision 4 (spike: 9 of 9 moves in order, also into a
modal; the override and `AccessibilityServer.update_set_focus` ways gave 0). Under `--headless`
accessibility does not exist, so tests check `describe()` and `access_fill()`, and the reader itself
is a real-machine check. The accessibility requirements put a menu reader out of scope at the
Standard tier (Known Intentional Limitations row 4); this record keeps it possible at the cost of
the mirror (6 lines) and the update notification, so that row's cause ("whether they are Control
nodes AccessKit can read") is answered: they are.

### Decision 9: text

- **Words** come from `Text.line`, `count_line` and `number` by key (ADR-0007 Decision 9), set by
  the piece's owner or, for fixed words, by the key authored on the piece (`@export var text_key`).
  Values are named. `{action:<id>}` in words becomes an inline button picture: the piece splits the
  string at the marker and puts a `TextLine` object of the picture's width there (P2:
  `add_object`), drawing the picture at the rect the line returns. The picture is from the active
  device's family by `InputActions.bound_inputs` and `printed_key`, or the "not bound" mark.
- **Faces**: the three voices and their settings by piece kind (rule 35) are fixed in `KitLook`; no
  screen picks a face. Font files are the art director's (not chosen); faces must cover rule 38's
  letters, checked at Boot (`Font.has_char` over the table's letters; P2 shows the call).
- **Fitting**: a one-line piece is a `TextLine` with its width and `OVERRUN_TRIM_ELLIPSIS`; the full
  words go to the reason line while it has focus (rule 37). A text block is a `TextParagraph` broken
  at word bounds, with `BREAK_ADAPTIVE` so only a word longer than the box is broken (P2); it scrolls
  by lines with formula 7. Nothing is clipped by an edge: a piece never draws outside its rect, and
  its rect holds `text_growth` more by its owner's layout.
- **The one text field: a guarded engine `LineEdit`** (the coordinator's decision of 2026-12-13,
  taking the focus spike's way c over ADR-0009's "no engine `LineEdit`"). The only text the design
  asks the player to type is a hero's name, 1 to `hero_name_max` (14) characters (Heroes and party;
  Party creation); rule 38 limits letters to Latin with western and central European accents, which
  arrive as typed characters or by dead keys. The engine field gives the caret, selection, paste,
  dead keys and later an input method for other scripts, and a reader's "entry" role, none of which
  the kit would have to rebuild. `KitField` draws its plate and holds the `LineEdit` as a child:
  - `focus_mode = FOCUS_CLICK`, `mouse_filter = IGNORE` (the kit places clicks), theme overrides for
    the hand face at the unit size, ink colour, and `StyleBoxEmpty` for `normal`, `focus` and
    `read_only`, so it draws only words and the caret; `caret_blink` on at an interval of at least
    1/6 s (rule 42's `flash_max`; the engine's caret timer is allowed, ADR-0004 Decision 7);
    `max_length` the field's longest length.
  - **Typing starts** on `confirm` or a click on the field (rule 39): the kit calls
    `begin_text_entry()` on Input, then `edit()` (P5: takes engine focus and edits). Focus alone
    never starts it; if the mirror's `grab_focus` starts editing, the kit calls `unedit()` at once
    (spike).
  - **While Text entry is live**, InputReader leaves typing and editing keys unhandled so they reach
    the field, and marks Enter, keypad Enter, Escape, Tab, Up, Down, Page Up and Page Down handled
    (P5: then the field never submits or stops editing by itself, and the engine's focus walk never
    runs). That list is the ask of ADR-0009.
  - **The field never acts on `confirm` or `back` itself.** When Input delivers `confirm` (keep) or
    `back` (drop), the kit ends typing: reads `text`, keeps or restores, calls `unedit()`,
    `release_focus()` (or the mirror's `grab_focus(true)` back to the field's piece), and
    `end_text_entry()`. A click elsewhere keeps a valid draft, then acts (rule 39).
  - **The kit reads the draft each step**: strips characters the faces cannot draw (refusal cue),
    trims ends on keep, checks empty and length; pasted text passes the same check (Edge Cases). Input
    is told nothing of the text.
  - With a controller active, the letter board opens instead (rule 40), and the field shows the
    draft; the board is an ordinary `KitGrid`.

### Decision 10: tests

- **Unit, headless, on the project's runner** (`tests/unit/ui/`): `UiFormulas` (formulas 1 to 9, the
  rounding rules, the text floor) over the spike's 12 windows; `KitPiece.lay_out` rects; focus walks
  (formula 4, wraps, repeats, the trap, the successor) with pieces under `scene_root` and
  `ScriptedInputActions` (the spike's way b passed 54 of 54 headless); pointer wake, click on release,
  one act a frame, from a scripted `PointerState`; `describe()` and `access_fill()`; `Screens` and
  `Notices` against `RecordingModeRequests`; `MessageLine` times; the HUD (Decision 7); the field with
  `push_input` key events (P5 ran headless).
- **Integration**: the combat room with App and the real Game flow: pause panel opened by
  `open_system_menu`, a choice made, the stall notice over Loading, a resize mid-screen.
- **Pictures, under Xvfb or on a real machine** (`production/qa/evidence/`): the kit sheet, each
  screen and the HUD at 1280x720, 1366x768, 1680x1050, 1920x1080, 2560x1080 and 3840x2160, each text
  size. A person looks at them; nothing automates "looks right" (coding standards).

### Key Interfaces

```gdscript
# src/ui/kit/ui_formulas.gd: pure (Interface formulas 1 to 9, Decision 2's rounding)
class_name UiFormulas extends RefCounted
static func ui_scale(window_px: Vector2i) -> float                  ## formula 1, not rounded
static func edge_px(u: float, ui_scale: float) -> int               ## round(u * ui_scale)
static func line_px(t_units: float, ui_scale: float) -> int         ## max(1, round(t * ui_scale))
static func nav_score(focused: Rect2, candidate: Rect2, dir: ActionEvent.Dir, side_weight: float) -> float
# and floor_met (formula 5), message_time (6), first_row (7), line_chars (8), settle (9)

# src/ui/kit/window_size.gd: App's adapter over the root window; FixedWindowSize in tests
@abstract class_name WindowSize extends RefCounted
@abstract func pixels() -> Vector2i

# src/ui/kit/ui_units.gd: one object, refilled in place by the kit only
class_name UiUnits extends RefCounted
enum TextSize { STANDARD = 0, LARGE = 1, LARGEST = 2 }
func revision() -> int                         ## rises on every refill
func ui_scale() -> float
func edge_frame() -> Rect2                     ## units, formula 3; canvas() and sheet_frame() alike
## A unit rect, absolute from the canvas origin, to window pixels by Decision 2's edge rule.
func rect_px(r_units: Rect2) -> Rect2i
func line_px(t_units: float) -> int
func to_units(px: Vector2) -> Vector2
## The pixel size of a face whose body is body_units, by Decision 2 rule 3.
func font_px(body_units: float, body_per_em: float) -> int
func reading_body() -> float                   ## 10, 15 or 20; text_size(), plain_lettering(), motion_on()
func below_comfort() -> bool                   ## the window is under min_window
func world_to_window(world_px: Vector2, world_size_px: Vector2) -> Vector2

# src/ui/kit/kit_parts.gd
class_name KitParts extends RefCounted
var units: UiUnits
var text: Text
var look: KitLook
var input: InputActions                        ## queries only
var logger: Log

# src/ui/kit/kit_piece.gd
@tool
class_name KitPiece extends Control
enum Anchor { PARENT = 0, SHEET = 1, EDGE_TOP_LEFT = 2, EDGE_TOP = 3, EDGE_TOP_RIGHT = 4,
    EDGE_LEFT = 5, EDGE_RIGHT = 6, EDGE_BOTTOM_LEFT = 7, EDGE_BOTTOM = 8, EDGE_BOTTOM_RIGHT = 9 }
enum Look { REST = 0, FOCUSED = 1, PRESSED = 2, UNAVAILABLE = 3, UNAVAILABLE_FOCUSED = 4 }
@export var piece_id: StringName
@export var place_u: Rect2
@export var anchor_to: KitPiece.Anchor
@export var text_key: StringName
@export var act_id: StringName                 ## HUD pieces the kit carries out (Decision 5)
## Before add_child; stores parts only. Not `setup`: a root's own setup(...) could not override it (P6).
func setup_piece(parts: KitParts) -> void
## Places itself in pixels from place_u against anchor_to, resets its lettering, then its children.
func lay_out(parent_origin_u: Vector2) -> void
func takes_focus() -> bool
func set_look(look: KitPiece.Look) -> void
## Unavailable keeps place and focus (rule 8); reason_key shown on the reason line.
func set_unavailable(on: bool, reason_key: StringName = &"") -> void
## Appends itself, then its shown children.
func describe(out: Array[PieceState]) -> void
## What the accessibility update sends; tests call it headless.
func access_fill(state: PieceState) -> void

# src/ui/kit/piece_state.gd (travels in no signal, but global for tests)
class_name PieceState extends RefCounted
var piece_id: StringName; var kind: StringName; var look: KitPiece.Look; var words: String
var value: String; var checked: bool; var rect_u: Rect2; var shown: bool; var focusable: bool
var reason: String

# src/ui/kit/focus.gd: the one focus
class_name Focus extends RefCounted
func push_layer(root: KitPiece, first: KitPiece) -> void
func pop_layer(root: KitPiece) -> void
func focused() -> KitPiece                      ## null while exploring
## The only writer. by_pointer only changes the pointer_wake bookkeeping.
func move_to(piece: KitPiece, by_pointer: bool) -> void
func navigate(dir: ActionEvent.Dir, repeat: bool) -> void
## Rule 15, at the start of each kit step.
func repair() -> void

# src/ui/kit/screen_def.gd: rule 19's definition, sealed (ADR-0007 record form)
class_name ScreenDef extends RefCounted
enum Form { SHEET = 0, PANEL = 1 }
var screen_id: StringName; var mode_id: StringName; var form: ScreenDef.Form
var first_piece: StringName; var back_at_last: StringName; var secondary: StringName
var prompt_actions: Array[StringName] = []; var remember_focus: bool

# src/ui/kit/kit_screen.gd: every screen's root
@tool
class_name KitScreen extends KitPiece
## The kit calls these from its f2_input step; the screen's own acts are here.
func _opened() -> void
func _closed(from_outside: bool) -> void
## Returns true when the screen used the act; false lets the kit apply rule 16's default.
func _act(action: StringName, piece: KitPiece, event: ActionEvent) -> bool

# src/ui/kit/screen_handle.gd: the owner's capability for one screen
class_name ScreenHandle extends RefCounted
enum Shown { CLOSED = 0, ASKED = 1, ARRIVING = 2, OPEN = 3, COVERED = 4 }
func open() -> RequestAnswer                   ## a step or an answer; never a handler
func close() -> RequestAnswer
func swap_to(other: ScreenHandle) -> RequestAnswer
func shown() -> ScreenHandle.Shown
func last_event() -> StringName                ## &"displaced", &"closed_from_outside", &""

# src/ui/kit/screens.gd
class_name Screens extends RefCounted
## Boot stage 10. Refused, with one fault and a null handle, if no piece takes focus.
func define(def: ScreenDef, root: KitScreen, asker: ModeAsker) -> ScreenHandle

# src/ui/kit/notices.gd
class_name NoticeRequest extends RefCounted
var message_key: StringName; var args: Dictionary; var choices: Array[StringName] = []  ## 1 to 3
var safe_choice: StringName; var any_input: bool
var answers_press: StringName                 ## required over a running world (rule 24)

class_name NoticeTicket extends RefCounted
func answered() -> bool
func choice() -> StringName
func dropped() -> bool
func why() -> StringName                      ## &"queue_full", &"refused", &"closed_from_outside", ...

class_name Notices extends RefCounted
## A command: from a step or a deferred answer; a handler, F6 or F7 is one fault.
func post(request: NoticeRequest) -> NoticeTicket

# src/ui/kit/message_line.gd
class_name MessageLine extends RefCounted
func post(key: StringName, args: Dictionary = {}) -> void
func showing(out: Array[StringName]) -> void  ## the HUD draws them (its rule 29)

# src/ui/kit/kit_layers.gd: read-only view for the HUD
@abstract class_name KitLayers extends RefCounted
@abstract func top_form() -> int              ## -1 none, else ScreenDef.Form; a notice is PANEL

# src/ui/kit/kit.gd
class_name Kit extends KitPiece
func setup(parts: KitParts, window: WindowSize, modes: ModeRequests, choices: ModeChoices,
    kit_asker: ModeAsker, input: InputSystem, sounds: SoundRequests, picks: HeroPicks) -> void
func screens() -> Screens
func notices() -> Notices
func messages() -> MessageLine
func layers() -> KitLayers
## Settings hands every change; applied at the next step_interface.
func set_options(text_size: UiUnits.TextSize, plain_lettering: bool, motion_on: bool) -> void
func step_interface(clocks: ClockView) -> void     # step, f2_input, after read_input
func present(clocks: ClockView) -> void            # step, f6_present, first
func _on_mode_changed(change: ModeChange) -> void  # records
func _on_top_changed(top: TopState) -> void        # records
func _on_asker_told(asker: ModeAsker, mode_id: StringName, event: StringName) -> void  # records
func _on_language_changed() -> void                # records
func teardown() -> void

# src/ui/hud/hud.gd (architecture § 13.4, with KitParts for kit and text)
class_name Hud extends KitPiece
func setup(parts: KitParts, layers: KitLayers, messages: MessageLine, modes: ModeRequests,
    stats: PartyStats, hands: HeroHandsView, conditions: ConditionsView, roster: RosterView,
    sounds: SoundRequests, logger: Log) -> void
func present(clocks: ClockView) -> void            # step, f6_present, after Kit.present
func teardown() -> void
```

`Kit.setup` takes `InputSystem` because it calls Input's overlay requests (ADR-0009 Key Interfaces);
a test passes a recording subclass. `HeroPicks` is Hero actions' pick port (an ask; `pick(slot: int)
-> void`). `describe` comes from `KitPiece`. Every public name was checked against `Object`,
`Node`, `CanvasItem`, `Control` and `RefCounted` members in the 4.7.2 doctool: none shadows one
(`shown`, not `visible`; `piece_id`, not `name`; `place_u`, not `position`).

### Implementation Guidelines

1. Kit code lives in `src/ui/kit/`, screens in `src/ui/screens/`, the HUD in `src/ui/hud/`.
2. A piece sets `position` and `size` only in `lay_out`, from `UiUnits.rect_px` of its absolute unit
   rect minus its parent's pixel origin. Never `scale`, `rotation` or anchors and offsets.
3. Never `grab_focus` outside `Focus` (and `KitField`'s `edit()`), never `.connect(` in `src/ui/`
   (App wires; ADR-0006's exemption for the kit's folder is not needed), never `_gui_input`, never a
   `Container`, `Theme` resource or `Label` in a kit piece. CI greps for each.
4. A handler of the kit or the HUD writes only its own fields. The kit's commands run from
   `step_interface`; `present` reads and draws.
5. One `queue_redraw()` per drawn change, from a setter that compares old and new.
6. Textures: mipmaps on import, `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` on every kit piece,
   `texture_repeat` on where `KitLook` says tile.
7. Words only through `Text`; a key on a piece is checked by `Text.check_keys` at Boot.
8. A screen's root sets up its own pieces in `setup` and reaches no further than its scene.
9. The first story builds `UiFormulas`, `UiUnits`, `KitPiece` with `KitPlate`, `KitLabel` and
   `KitChoice`, `Focus`, and the combat room's pause panel, with its unit tests and one screenshot.

## Alternatives Considered

### Alternative 1: engine scaling (stretch `canvas_items`, base 640x360)

The engine does formulas 1 and 2; `Container`s and `Theme` work and the editor shows units as pixels.
Rejected: text measurably softer and 1-unit borders uneven at every fractional scale (most laptops,
1680x1050), 1 to 2 px of drift on 21:9, a snapped `Control` pointer. The owner's "font too
pixelated" was about lettering quality. Kept as the fallback.

### Alternative 2: the engine's own focus (spike way a)

Native reader link, fewer lines. Rejected: pointer focus hidden by default, no trap without recursive
settings, focus null on hide or free, pieces need STOP and ALL against § 6.9, and its pointer half
fails headless (16 of 54 checks).

### Alternative 3: pieces as `Node2D`s, or one `_draw` per screen

No `Control` machinery. Rejected: AccessKit publishes `Control`s and the editor lays them out; it
closes the screen reader and the owner's editor view.

### Alternative 4: the kit's own text field (no `LineEdit`)

No exception to "every event handled". Rejected by the coordinator (2026-12-13): caret, selection,
paste, dead keys, a later input method and a reader's entry role would all be rebuilt; P5 showed the
guard holds.

## Consequences

**Positive**: native lettering and even borders at every scale; an exact pointer; focus, pointer
rules and the HUD tested headless; a reader can follow focus, and a menu reader can come later; the
owner sees each screen in the editor with real art and words; the look is data and art.

**Negative**: the kit writes its own layout (three layout pieces) and nine-slice drawing; every piece
lays out again on a resize (about 1.2 ms per 75 nodes, software renderer); editor dragging does not
set units yet; two owners can hold the Notice mode until ADR-0004 answers the ask.

**Neutral**: the engine's `Theme` and `Container`s stay for App's failure screen and editor tools.

## Risks

| Risk | Shown by | Fallback |
|---|---|---|
| Native text still soft on a real card or under OS display scaling | The scale spike's manual check (Validation 13) | Read `DisplayServer.screen_get_scale` into formula 1; at worst Alternative 1 |
| The mirror drifts from our focus (a `ui_*` reaches the GUI) | Validation 7 under X11; the reader check | The silencing is a rule (InputReader); a CI test pushes Tab and arrows with a reader flag set |
| A real reader does not say "unavailable" | Focus spike manual step 5 | The reason is in the description already |
| A piece with a non-zero minimum size or a STOP filter slips in | Validation 10 | The check fails the screen at load |
| Editor preview differs from the game | The owner's look (Validation 14) | Preview scale and the same data; screenshot harness is the truth |
| The guarded field lets a key through that moves engine focus | P5 list; Validation 12 | Add the key to ADR-0009's handled list |
| Relayout cost on a real machine with many screens open | Validation 11 | Lay out only the top layer and OverWorld; others on reveal |

## GDD Requirements Addressed

| Requirement | GDD rule | How (decision) |
|---|---|---|
| TR-ui-001 | interface-foundation 1 | D1: world display layer (ADR-0002 D8) under one native interface layer, neither drawn into the other |
| TR-ui-002 | 2, 3, F1, F2 | D2: `UiFormulas.ui_scale` unrounded, canvas by formula 2, edges rounded each on its own |
| TR-ui-003 | 4, F3 | D2, D3: `UiUnits.sheet_frame` and `edge_frame`; pieces anchor to them by `KitPiece.Anchor` |
| TR-ui-004 | 5 | D2 rule 6: `Window.min_size` 1280x720; below it formula 1 continues and `below_comfort()` |
| TR-ui-005 | 6-10 | D3: every piece a `KitPiece` subclass with rule 7's looks; Unavailable keeps place and focus (D4); target size checked on `describe()` (Validation 9); plates as nine-slices, no band |
| TR-ui-006 | 11-15, F4 | D4: one `Focus` over silenced engine focus; formula 4; pointer by D5; repair by rule 15 |
| TR-ui-007 | 16, 17 | D5, D6: `confirm` on press, click on release, one act a frame; every act reachable by `navigate` and `confirm` |
| TR-ui-008 | 18-23, F9 | D1 layers; D6 screen definitions, open/close/swap through `ScreenHandle` and `ModeRequests`, shown in the frame the mode applies, covered and stacked |
| TR-ui-009 | 24, 25, F6 | D6: `Notices.post`, one queue, safe choice, any-input; `MessageLine` timed by formula 6 |
| TR-ui-010 | 26-30 | D9: prompts from `bound_inputs` and `printed_key`, families by device, "not bound" mark, widest width kept; D6 prompt row in `present` |
| TR-ui-012 | 35-38, F5, F8 | D2 rules 3, 4 (faces in whole pixels, text sizes, floor); D9 fitting by `TextLine`/`TextParagraph`, letters checked at Boot. Non-Latin scripts wait for ADR-0016 |
| TR-ui-013 | 39, 40, F3 | D9: the guarded `LineEdit`, draft kept or dropped by the kit on Input's actions; letter board a `KitGrid` |
| TR-ui-016 | 44 | D6: acts and cues in `f2_input`, drawn in that frame's F6 |
| TR-ui-017 | 45 | D5: a `Node2D` quill at the pointer's pixel, shown only while Free |
| TR-ui-018 | F7 | D9: lists scroll by `UiFormulas.first_row` |
| TR-hud-001 | hud 1 | D7: `Hud` is a tree of kit pieces on OverWorld |
| TR-hud-004 | 4-7, F1, F9 | D7: pieces anchored to the edge frame; rule 7's table from level and `top_form()` |
| TR-hud-005 | 8-10, F7 | D3, D7: four plate pieces at fixed unit places, never moved |
| TR-hud-006 | 11 | D3, D7: `KitPicture` swaps whole pictures; mipmapped art (D2 rule 5) |
| TR-hud-008 | 12-15, F2 | D7: tube levels in whole pixels via `UiUnits`; tide mark recorded at the blow; band by the plate's art |
| TR-hud-011 | 23-26 | D7, D9: the yoke's glyphs are prompts following the device; pick keys from `bound_inputs`; clicks via D5 |
| TR-hud-013 | 28, 29, F6-F8 | D6, D7: say line recorded from `press_refused`; messages from `MessageLine`, placed by the HUD |
| TR-hud-015 | 33, 34 | D7, D5: the map slot reserved by place; corner keys clickable through the kit's `act_id` |
| TR-hud-019 | 40 | D8: `describe(out)` with rule 40's ids |
| TR-feedback-010 | combat-presentation 28, 29, F3, F4 | D7: chips and edge marks as kit pieces under `Marks`, placed by `world_to_window` and the edge frame |
| TR-input-007 | input 10 | D5: pointer in window pixels from `InputActions.pointer`, units by `to_units`; shown or hidden by `PointerState.mode` |

## Performance Implications

| Item | Figure | Status |
|---|---|---|
| Relayout of 75 nodes on a resize or text-size change | 1.1 to 1.3 ms median, 2.6 ms worst | Measured (spike, llvmpipe, shared cores) |
| A focus move, way b | 5.1 µs median; hit-test 2.7 µs | Measured (spike, 17 pieces) |
| HUD per frame | at most 0.5 ms (HUD rule 41) | Not measured; no reference machine |
| Draw calls | one `_draw` per changed piece a frame | Measured coalescing (P1) |
| Memory | every screen kept built while the game runs (about a dozen) | Guessed small |

## Migration Plan

None: no code exists. The first story is Implementation Guideline 9.

## Validation Criteria

Unit tests on the project's runner, headless:

1. `UiFormulas` on the GDD's worked examples; at 1366x768 and 2560x1080 adjacent unit rects share
   pixel edges and every 1-unit line has one width.
2. `lay_out` at the scale spike's 12 windows: every HUD marker where formulas 1 to 3 put it.
3. Focus: the spike's 27-step session on kit pieces with `ScriptedInputActions`; formula 4's example
   (A at weight 2, B at weight 1); a wrap only with `repeat` false; the successor of rule 15.
4. Pointer: wake past `pointer_wake`; act on release over the pressed piece; drag-off does nothing;
   `navigate` beats movement; one act a frame by stamp.
5. Screens and notices with `RecordingModeRequests`: shown in the F2 of the frame the mode applies;
   closed from outside drops draft and notice; a notice over a running world without a press is
   refused; the queue cap; `post` from a handler is a fault.
6. HUD: fakes' signals, `present`, `describe` equal to the expected list; ADR-0006's purity check.
7. Mirror: with the reader flag faked on, after each `move_to` the engine focus owner is that piece;
   Tab, arrows and Enter through InputReader leave it unchanged.
8. `access_fill`: role, name, checked and reason right for every piece kind.
9. On `describe()` of every screen and the HUD at 1280x720: nothing that takes focus or a click under
   16 units; over a running world nothing spans the edge frame; HUD lasting cover under 15%.
10. Every `.tscn` under `src/ui/`: each `KitPiece` has zero minimum size, `MOUSE_FILTER_IGNORE`, an
    allowed focus mode and no connections.

Integration: 11. the combat room under App, resized 1920x1080 to 1680x1050 mid-pause, focus and page
kept, relayout time logged. 12. The field: keys pushed while typing (letters, accents, Backspace,
Shift selection), then `confirm` and `back`; the field never submits, the kit keeps or drops.

A person on a real machine: 13. the scale spike's manual check, way d against a2. 14. The owner opens
`pause_panel.tscn` and `hud.tscn` in the editor and compares with a 1920x1080 screenshot. 15. The
focus spike's manual check with Narrator or NVDA and with Orca. 16. Dead keys and paste into the
hero-name field on Windows and Linux.

## Related

- Architecture § 4.5, § 6.3, § 6.5, § 6.9, § 13.4, § 13.5, § 19 rows 11, 12 and 19 (answered here).
- ADR-0002 Decision 8; ADR-0004 Decisions 2, 7, 9; ADR-0005 Decisions 2, 4, 9, 10; ADR-0006 Decisions
  3, 5 and the catalogue; ADR-0007 Decisions 8, 9; ADR-0009 Decisions 2, 6, 12.
- GDDs: `interface-foundation.md`, `hud.md`, `combat-presentation-and-feedback.md` (28, 29),
  `heroes-and-party.md` (`hero_name_max`); `design/ux/interaction-patterns.md`, `design/ux/hud.md`,
  `design/accessibility-requirements.md`; art bible Section 7.

### Asks of other documents

- **ADR-0004**: add `Kit.present` first in `f6_present` (before the HUD) to Decision 2's table, and
  name `Kit.step_interface` as "the kit's" step after `read_input`; a query on `ModeRequests` that gives,
  for a Notice Game flow owns, its kind and its choices, so the kit can draw it; say what Game flow does
  when its notice meets the kit's notice already on the stack (wait and ask again is proposed).
- **ADR-0005**: a kit piece's setter is `setup_piece(parts)`, not `setup` (P6: a scene root's own `setup` with more parameters cannot override it); Decision 2's nested-node row should allow the name. `WindowSize` and `KitLayers` in the table of faked bases (`FixedWindowSize`, a recording
  layers view); `ModeAsker`s for screen owners handed to the kit with each `define`; `Kit` built at stage
  10 before `Hud`.
- **ADR-0006**: the kit records `asker_told` (R, not D: it holds no `Deferrer`); the kit and HUD record
  `Text.language_changed`; the `.connect(` exemption for the kit's folder can go.
- **ADR-0007**: `ui_look.json` as the kit's schema; `Notices.post` as here (from a drain, never a
  handler).
- **ADR-0009**: in Text entry, InputReader lets typing and editing keys through and handles Enter,
  keypad Enter, Escape, Tab, Up, Down, Page Up and Page Down (P5), and mouse events stay handled; Backspace and Delete belong to the field while it edits, so the `delete` action is not needed in Text entry.
- **Architecture document**: § 6.3's world layer as ADR-0002 Decision 8 has it (no stretching
  container); § 6.9's Controls row: `FOCUS_ACCESSIBILITY` on pieces that take focus, and the guarded
  `LineEdit`; § 1's UI row: AccessKit follows the engine focus owner, hidden or shown, so the kit mirrors;
  § 13.4's `Hud.setup` as here.
- **Hero actions**: a pick port `HeroPicks.pick(slot)` for HUD rule 26's click on a plate.
- **Interface foundation GDD**: rule 45's pointer is never moved by a stick (Input rule 10 governs);
  `ui_look.json` named as where the look's numbers live.
- **Accessibility requirements**: Platform API row and Limitation 4: the kit is built on `Control`
  nodes AccessKit reads, and focus is mirrored; a menu reader is a later addition, not a rebuild.

## Review record

Written 2026-12-13; not yet reviewed.
