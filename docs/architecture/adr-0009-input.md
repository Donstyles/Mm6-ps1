# ADR-0009: Input

## Status

Accepted

> Accepted on 2026-12-13 by the owner's own word, set by the coordinating agent (the
> template's rule). Asked whether to mark thirteen records accepted (ADR-0004 to ADR-0013,
> ADR-0015, ADR-0017 and ADR-0018, holding back ADR-0014 while a new way of making creatures
> is tried), the owner answered "Yes". The reviews are in this record's Review record.

## Date

2026-12-12 (revised 2026-12-13 after review)

## Last Verified

2026-12-13, against Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf) in the agents' cloud container,
Linux, no controller, no sound card, no person. The probes are kept at
`prototypes/adr-probes/adr-0009/`. The 4.7.2 class reference from `godot --doctool` was
searched for every engine name used here.

| Probe | How | What it showed (MEASURED unless marked) |
|---|---|---|
| A `a_order.gd` | headless, `--fixed-fps 60` | `use_accumulated_input` true by default: events reach `_input` once, between frames, in the order sent; motions merge, keys, wheel and joypad events do not. `flush_buffered_events()` in `_process` flushes again there. A handled event presses no `Button`, reaches no `_unhandled_input`. Headless `keyboard_get_label_from_physical` prints an error. Vibration with no pad: no error |
| B `b_x11.gd` | X11 under Xvfb, XTest, no window manager | Left and Right Shift have `location` 1 and 2. **A key held across focus loss gets no release**; the engine clears its key state 16 frames later. A key held through the return arrives as a non-echo press about 22 frames later. `MOUSE_MODE_CAPTURED` pins the position. Press and release in one frame both arrive. A non-US layout could not be loaded (**not measured**) |
| C `c_misc.gd` | headless | A handled event is not forwarded into a `SubViewport`; root `gui_disable_input` stops `_input`; `get_connected_joypads()` 0.1 µs |
| D `d_parse.gd` | headless | The Key Interfaces (20 stub scripts, revised 2026-12-13) parse; no public name shadows an engine base's |
| E `e_unicode.gd` | headless | `OS.is_keycode_unicode`: true for W, 1, Space, Semicolon, Kp 1; false for Enter, Backspace, Delete, Escape, F5, Shift, Left |
| F `f_lineedit.gd` | headless, a focused `LineEdit`, a reader marking only Enter and Escape handled | W, Space, A typed "w a"; Left, Backspace left "wa", caret 1; Enter gave no `text_submitted`; Escape kept focus; the reader saw every key first |

The interface focus spike agrees: handled
events silence `ui_*`; erasing `ui_*` breaks a `LineEdit`. It recommends way (b) with one guarded
engine `LineEdit` for text.

Not measured: anything with a real controller; a non-US printed letter; IME composition; focus and
keys on Windows or macOS; the click that gives focus; mouse capture under a window manager; any
cost on the reference machine, which is not named.

## Decision Makers

The coordinating agent of the architecture work, and the agent who wrote this record (the
lead-programmer role). The owner has delegated design and technical decisions to the agents and
may overrule any of them. Reviews are listed in the Review record.

## Summary

Input is our own layer, `InputSystem`, over raw events: no `InputMap`, and the engine's `ui_*`
actions never act, because `InputReader` (the only `_input`) buffers every event and marks it
handled. The one exception: in Text entry, keys other than confirm and back pass on to the kit's
single engine `LineEdit`, which brings IME, caret and paste. Once a frame, first in `f2_input`,
`read_input` drains the buffer in arrival order under the live context and stamps each press,
release and cancel with `interface_time()` and an order. Every system asks `InputActions`; readers'
tests use `ScriptedInputActions`. Bindings and knobs are ADR-0007 data.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Input (events, keyboard layout, joypads, mouse mode, vibration), with the window's focus |
| **Knowledge Risk** | HIGH (`VERSION.md`; `modules/input.md`: 4.5 SDL3 joypads, 4.6 split focus, 4.7 device ids) |
| **References Consulted** | `docs/engine-reference/godot/` (`VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `modules/input.md`, `modules/ui.md`); the 4.7.2 class reference. Where it is silent (flushing, labels, focus release), probes |
| **Post-Cutoff APIs Used** | `DEVICE_ID_KEYBOARD`, `DEVICE_ID_MOUSE` (4.7, probe A); `@abstract` (4.5). Joypads through SDL3 (4.5), by the long-standing joypad and vibration calls in the 4.7.2 reference; behaviour with a real pad not measured. `KeyLocation` (4.3 or 4.4, from memory, not verified; present in 4.7.2, probe B) |
| **Avoided** | `InputMap`, `Input.is_action_*`; `event.device == 0`; `flush_buffered_events`; accumulation off; root `gui_disable_input`; erasing `ui_*`; `joy_connection_changed` (timing unknown); `APPLICATION_FOCUS_*` (16 frames late); touch and `VirtualJoystick` |
| **Verification Required** | Validation 22 to 33 on real machines and pads; probes A, C, E and F again on every engine upgrade |

> Knowledge Risk is HIGH. This record must be validated again if the project moves to another
> engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0004, ADR-0005, ADR-0006, ADR-0007 (all Accepted 2026-12-13) |
| **Enables** | ADR-0011 (the kit reads `InputActions`, owns the Text entry field, asks for Text entry and Capture, draws prompts and the pointer); Hero actions', Movement's and Combat presentation's first stories; ADR-0015 (Settings stores and migrates the saved-bindings rows, builds `InputOptions`); ADR-0017 (Movement applies `look` and tests `looked` on its shaped value) |
| **Blocks** | Every story that reads a press, `move` or `look`. First: `InputReader`, `InputSystem.read_input` over the Exploring actions, `ScriptedInputActions` |
| **Ordering Note** | From ADR-0004: `f2_input`, `ClockView`, `ClockWriter`, `MAX_FRAME_TIME`, `top_changed(top: TopState)`, the focus notes, the cancelled flag. From ADR-0007: `Schema`, `RowSpec`, `FieldSpec`, `FileSpec`, `check_text`, the four outcomes. From ADR-0005: `_init` and `setup` before `add_child`. No `ModeAsker`, no Deferrer |

## Context

### Problem Statement

Seven systems read input (Movement, Hero actions, the kit, the HUD, Game flow, Combat
presentation, Settings). The Input GDD asks for what the engine's action layer does not give: two
slots per device, contexts with cancel and Waiting, keys shown by printed letter, our own dead zones,
rebinding with clash rules, stamps on the interface clock, all under stepped tests.

### Current State

No game code exists. The architecture gives `InputReader` the only `_input` (§ 6.9) and reads
input in F2 (§ 6.5).

### Constraints

- One `_process` (ADR-0004 Decision 1); steps never await; time only from `ClockView`.
- `InputEvent` has no time member (4.7.2 reference): a stamp is no finer than a frame (§ 18).
- No autoloads; dependencies injected; engine calls at the edges (principles 8, 9).
- Tests: `--fixed-fps 60`, stepped with `run_frames` or driven with `await frames(n)`.

### Requirements

- Every rule of the Input GDD (rules 1 to 20, formulas 1 to 8, Edge Cases) is implementable from
  this record; every requirement in GDD Requirements Addressed has a decision.
- Every reader asks in one way: `InputActions`.
- Input stays under 0.2 ms a frame (§ 17).

## Decision

### Decision 1: our own action layer; the engine gives raw events only

`InputSystem` maps raw events to the GDD's actions itself. Game code never reads or writes
`InputMap`, never calls `Input.is_action_*`, `get_vector` or `action_press`. The 91 `ui_*` actions
stay as they ship (the Text entry field needs `ui_text_*`) and never act outside that field,
because no other event reaches the engine's GUI (Decision 2). From the engine we take
`InputEvent` objects, `use_accumulated_input` at its default, the window focus notifications, the
joypad and vibration calls, `Input.mouse_mode`, `Input.warp_mouse`,
`DisplayServer.keyboard_get_label_from_physical` and `OS.is_keycode_unicode`; all but the events
through one narrow edge, `InputHost`.

Why: the GDD's rules are ours whatever the engine does; on `InputMap` they would be ours plus a
second copy kept in step.

### Decision 2: InputReader buffers every event and is the only `_input`

`InputReader` (a `Node`, App's child, added before `WorldDisplay` and every interface node) does two
things in `_input`: appends the event to its buffer, and marks it handled with
`get_viewport().set_input_as_handled()`, except in the one case below. In `_notification` it appends
`NOTIFICATION_WM_WINDOW_FOCUS_OUT` and `_IN` as focus notes in the same buffer, in arrival order
(ADR-0004 Decision 8). Nothing else.

- A handled event reaches no Control's `_gui_input`, no `ui_*` action, no `_shortcut_input`, no
  `_unhandled_input` and no `SubViewport` (probes A and C). This keeps the engine's `ui_*` handling
  from acting behind our back, for the kit's focus way (b) and its accessibility mirror alike.
- **The exception, Text entry.** While Text entry is live, the reader **takes** (buffers and marks
  handled, never passes to the field) two sets of keys, and passes every other key event to the
  kit's focused `LineEdit` unhandled, after buffering it:
  1. the keys bound in Text entry to `confirm` or `back` that type no character
     (`InputHost.types_character` false), the reserved Esc included: by default Enter, Kp Enter
     and Esc. Input fires `confirm` or `back` on them;
  2. a fixed, named list of focus-walk keys: Tab (with or without Shift), Up, Down, Page Up and
     Page Down. Input fires nothing on them in Text entry, so neither the field nor the engine's
     focus walk ever sees them.

  The same list is ADR-0011's (an ask). Mouse, wheel and joypad events stay handled. **When it
  switches:** `begin_text_entry()` and `end_text_entry()` call `reader.set_key_passthrough(...)`
  themselves, in the kit's F2 step, before the next flush; the next `read_input` applies the
  context at step 1, before mapping that flush's keys. `read_input` rebuilds the taken set when a
  binding changes. Who wins:

  | Key in Text entry | Reaches the field | Input acts on it |
  |---|---|---|
  | Set 1 (Enter, Kp Enter, Esc by default) | no | `confirm` or `back` |
  | Set 2 (Tab, Shift+Tab, Up, Down, Page Up, Page Down) | no | nothing |
  | Any other key: letters, digits, Space, Backspace, Delete, Left, Right, Home, End, Ctrl+V, a `confirm` key bound to a typing key | yes | no action fires; the key counts for the active device and is tracked for Waiting |

  So a key event acts once at most: it goes to the field or to Input, never both, and the switch
  falls between two flushes. Enter is `confirm`, never `text_submitted`; a key right after the
  Enter that ends Text entry is handled and acts once, under Menu. The field does typing, caret,
  deletion and paste (probe F); IME and the entry role come with it (from memory, not verified:
  Validation 28). The kit reads the field's text on `confirm`; it is not signalled to Input.
- **Deleting in Text entry** is the field's own on the keyboard: Backspace and Delete pass to it.
  `delete`'s keyboard slots are fixed to those keys and not offered for rebinding (Decision 9); on a
  pad `delete` stays an action, and the kit applies it to the field. The GDD says so (rule 7, ruling R97
  point 21).
- `use_accumulated_input` stays true: events are flushed once, before `_process`, motions merged
  (probe A). `Input.flush_buffered_events` is banned in `src/` (CI grep): architecture § 19 row 3
  is answered, one flush between frames.
- Our own text field was rejected: no IME, no caret, no paste (Alternative 4).

### Decision 3: one step in F2; one stamp per frame, and an order inside it

`InputSystem.read_input(clocks)` is the first step of `f2_input` (ADR-0004 Decision 2). In order:

1. **Context.** If the base context recorded from `top_changed`, or an overlay request from the
   kit, changed since the last step, apply it now with rule 17 (Decision 6). A mode applied in F0
   of frame N governs Input from F2 of frame N.
2. **Pads.** Poll `InputHost.connected_pads` and compare with last frame (Decision 8).
3. **Buffer.** `reader.take(batch)`, then each note in arrival order: a focus note (Decision 7), or
   an event mapped through Decision 4 to inputs and through the live context's bindings to button
   actions. An `InputEventJoypadMotion` updates its pad's stored axis and runs formula 5's
   hysteresis at once for every pull on that axis (a trigger, or a stick direction measured with
   the stick's other stored axis), so a pull that crosses goes down or up at its place in the
   arrival order, exactly as a button does.
4. **Analog.** `move`, `look`, `scroll` and `navigate` from the state at the end of the batch
   (formulas 1 to 4, 6, 8).
5. **Timers.** Toggles, `navigate` repeats, `switch_window`, `capture_timeout`, vibration ends,
   all on `clocks.interface_time()`.
6. **Announce.** `InputActions`' signals, in this order: `context_changed`; `focus_lost`,
   `focus_regained`, `controller_lost`, `controller_returned` in the order their causes arrived;
   `system_menu_pressed`; `input_arrived_after_loss`; `device_changed`; `capture_ended`;
   `bindings_changed`. Signals are emitted nowhere else.

Every `ActionEvent` of the frame gets `stamp = clocks.interface_time()` (the end of this frame,
ADR-0004 Decision 5) and `order`, its arrival index in the frame. `events(out)` gives them in
delivery order: the cancels of step 1, then arrival order. A press and its release in one frame are
both delivered, press first (rule 16). Nothing is held back.

**Resolution.** A press is read in the first frame that starts after it, so a stamp is late by
less than one frame, and a hold (`release.stamp - press.stamp`) or "pressed within N"
(`interface_time() - pressed_at(action) <= N`) is right to one frame. A long frame is capped at
`MAX_FRAME_TIME` (ADR-0004 Decision 6): its presses share the stamp at its end (Consequences);
`navigate` fires once in it (formula 8).

Why an order besides the stamp: presses in one frame share a stamp, and the GDD delivers them "in
the order they happened".

### Decision 4: inputs as codes; the device from the event's class

An input is an `int` code (`InputCode`): its kind, a value and, for a key, its location. Data files
write the text form. Mapping an event, by its class, never by `device == 0`:

| Event | Device kind | Input |
|---|---|---|
| `InputEventKey` | keys and mouse | `key(physical_keycode, location)`; location kept only for Shift, Ctrl, Alt, Meta (probe B) |
| `InputEventMouseButton`, a button | keys and mouse | `mouse_button(button_index)` |
| `InputEventMouseButton`, wheel | keys and mouse | `wheel(dir)`: `max(1, round(factor))` notches, each one press and one release, all this frame; the engine's wheel release ignored |
| `InputEventMouseMotion` | keys and mouse | `relative` added to the look distance and switch travel; `position` kept for the pointer |
| `InputEventJoypadButton` | pad, `device` is its index | `pad_button(button_index)` |
| `InputEventJoypadMotion` | pad | the axis value stored; pulls by formula 5 (Decision 3 step 3) |
| anything else, or `device == DEVICE_ID_EMULATION` | none | dropped (rule 1: no touch) |

Key echo presses are not presses (probe B), with one exception for Waiting (Decision 7).

**The active device** (rule 9, formula 7) is set by meaningful input only: a key, mouse button,
wheel notch or pad button going down; a trigger crossing `trig_press`; a stick of raw length at least
`max(switch_stick_min, dz_inner + 0.10)`; mouse travel of `switch_mouse_min` within the last
`switch_window` seconds (a short list of stamped amounts, dropped as they age). The pad that
produced it becomes `active_pad()`. Neither changes during Capture. A change emits `device_changed`
once. Prompts, the pointer and vibration follow it; every device always works.

### Decision 5: buttons, axes and the GDD's formulas, in our code

- **Button actions.** Each has a state, Up, Down or Waiting, the inputs holding it, and
  `pressed_at`. Down while any bound, non-Waiting input in a live context is down; a second slot
  pressed while the first is held is no second press. In toggle mode (rule 13), each press flips
  Down and Up; a cancel sets Up.
- **Pulls** (formula 5): a trigger's value, or one stick direction's size after formula 1, against
  `trig_press`/`trig_release` or `stick_press`/`stick_release`, the last answer kept between them,
  evaluated per motion event (Decision 3 step 3). A trigger bound to `attack` is a button.
- **`move`** (formulas 1, 2, 6): keys give `key_dir`, opposite keys "last pressed wins"; each pad's
  stick gives `direction * stick_shaped`; the longest stick across pads wins; keys and stick are
  compared, never added; within 0.001 they tie and the active device wins.
- **`look`** (formulas 1 to 4): `LookValue.rate` from sticks (or four buttons as a full push) and
  `LookValue.distance` from the mouse, each with sensitivity and inversion, both delivered. Shaped
  once in `read_input` (step 4) and unchanged for the frame; Movement reads it in `w4_bodies`, where
  ADR-0017 Decision 4's `looked` tests it.
- **`navigate`** (rule 12, formula 8): one of four directions from the largest absolute axis of
  keys, D-pad and left stick (vertical on a tie); a new hold when the winning direction changes; at
  most one fire a frame, the first with `repeat` false. A fire is an `ActionEvent` with `dir`.
- **`scroll`**: wheel notches (up negative) and the stick's up and down at full push, one float a
  frame.
- **Dead zones are ours**, radial on the raw stick's length. Whether SDL3 adds its own is not
  measured (Validation 23).
- No constant but formula 6's 0.001 tie, which the GDD states. Every tuning value is `InputTuning`
  or `InputOptions` (Decision 10).

### Decision 6: contexts, overlays and rule 17

The contexts are the GDD's list, fixed in code as `StringName`s, because Input behaves differently
in each: `&"exploring"`, `&"menu"`, `&"conversation"`, `&"watching"`, `&"blocked"`, and the overlays
`&"text_entry"` and `&"capture"`. Game flow's mode rows name the base context (`ModeRow.context`,
`phase_contexts`); ADR-0007's cross-file check holds them to this list.

- **The base context** comes from `ModeRequests.top_changed(top: TopState)`. Input's listener,
  `_on_top_changed(top)`, is an R listener (ADR-0006): it records `top.context` and nothing else;
  `read_input` applies it at its start. Input records nothing through a Deferrer and holds none.
- **Input does not listen to `level_changed`.** The context comes with `TopState`, and whether the
  world runs is read by Hero actions from `clocks.world_running()`; Input needs neither.
- **Overlays and the letter board** are asked for by the kit: `begin_text_entry()` (from Menu or
  Conversation), `end_text_entry()`, `begin_capture(...)` (from Menu), `cancel_capture()`,
  `letter_board_opened()` and `_closed()` (the live context is Menu while a board is open). A
  request answers at once (false and a log line when the GDD forbids it) and takes effect at the
  next `read_input`. A base change while an overlay is live ends the overlay first, as cancelled.
- **Rule 17, on every change of live context**: every Down button action is released with kind
  `CANCELLED`; every input that was down is Waiting, so no button action and no `navigate` bound to
  it in the new context fires until it is let go and pressed again. Only `move`, `look` and
  `scroll` read held inputs at once: a held W still walks on return to Exploring, and a held W does
  not move a menu's focus or start repeats when the menu opens.
- **Blocked**: nothing fires; presses are discarded. **Watching**: only `open_system_menu` fires.
  **Text entry**: keys as Decision 2's table; pad buttons fire `confirm`, `back`, `delete` and
  `navigate` for the letter board. **Capture**: nothing fires (Decision 9).

### Decision 7: focus lost and regained; Waiting

From the focus notes in the buffer (ADR-0004 Decision 8):

- **Focus out**: every Down action is released `CANCELLED` (rule 18), its inputs forgotten; all key
  and mouse state is cleared; the pointer goes to Let go; a running vibration stops; `focus_lost`
  is emitted once. Needed: a key held across the loss gets no release event, and the engine clears
  its own key state 16 frames later (probe B).
- **While out**: key and mouse events are discarded. Pad events update the stored pad state
  (buttons down, axis values) and fire nothing, so a stick's position is right on return.
- **Focus in**: `focus_regained` is emitted; the pointer state is worked out afresh; pad buttons
  that are down are Waiting; sticks count at once. A key held through the return cannot be known:
  the engine reports none. Two rules give rule 18 as far as the platform allows: an echo press of a
  key not held marks it down and Waiting (exact where the platform marks the first event after the
  return as a repeat); and the first mouse button press read in the frame of the focus-in or the
  next is Waiting, so the click that brings the window back fires nothing. On X11 a key held
  through the return arrives as a non-echo press about 0.4 s later and acts as a fresh press
  (probe B): a platform limit, accepted in GDD rule 18 (ruling R97 point 18).
- **Readers treat `CANCELLED` as no release** (ADR-0004 Guideline 11; Validation 13).
- **Order inside the frame of a loss.** The world phases still run that frame (Pause is applied at
  N+1). A press that arrived before the note is delivered, then cancelled by it in the same frame;
  anything after the note is discarded.

### Decision 8: pads, loss and return, vibration

- **Pads are polled** in step 2 (0.1 µs, probe C), so a change lands in F2 by construction.
- **The active pad gone** (rule 18), while the active device is a pad: every Down action is released
  `CANCELLED`, held inputs go Waiting, vibration stops, `controller_lost` is emitted; the active
  device stays Controller. **Another pad gone**: its inputs are forgotten; an action held only by
  them is cancelled; no announcement.
- **A pad connects** while a loss is outstanding: `controller_returned`. Any new pad, including one
  connected before Boot at the first poll: its buttons that `pad_button_down` reports down are
  Waiting. A pad may return under a new index (not measured, Validation 24); "that controller" is
  any pad that returns.
- **After a loss**, the first meaningful input from any device emits `input_arrived_after_loss`,
  once: Game flow's rule 17 reason and the kit's any-input notice end on it.
- **Vibration** (rule 20; Combat presentation rule 33). Combat presentation holds a
  `VibrationRequests` (the adapter `InputSystem.vibration()` hands out, architecture § 6.2) and calls
  `vibrate(strength, length)` from F6. The names of vibration causes and their numbers live in
  Combat presentation's data; Input takes numbers. Input drops the call unless the active device is
  a pad, `pad_can_vibrate(active_pad)` is true and the player's option is on; otherwise it calls
  `InputHost.start_vibration(pad, s, s)` inside that same F6 call, with
  `s = strength * vibration_strength`, no engine duration, and records
  `end = interface_time + length`. `read_input` stops it in the first frame at or past `end`, on
  focus loss, pad loss or the option turning off. Which request wins is rule 33's (the stronger
  replaces); Input runs the last call. With no pad, the calls give no error (probe A).

### Decision 9: rebinding and capture

`Bindings` holds, per action, per device kind, two slots, plus the reserved inputs outside them
(rule 6). A slot holds one input, a whole stick, the mouse motion, or two or four buttons, as rule 7
allows for the action's shape. `set_slot(action, device, index, codes, out)` applies rule 7 whole or
not at all and fills a `RebindResult`:

1. Refused: a reserved input; an input in the action's other slot; an input the action may not hold
   (the mouse motion for `move` or `navigate`, the wheel for a pair or held action, a typing key for
   `delete`, ruling R55, decided by `InputHost.types_character`); any other keyboard change to
   `delete`, whose keyboard slots are fixed (`FIXED`, Decision 2); a repeated direction.
2. Clash: in every context the two actions share, another action holding the input. It swaps
   (`SWAPPED`) or, if this slot was empty, the other loses it (`TAKEN`).
3. Refused if the swap gives the moved action an input a third action holds in one of its contexts
   (`NEW_CLASH`, ruling R54), or leaves an essential action unbound on that device (`ESSENTIAL`).
   Reserved inputs count as bindings for the essential rule.
4. Applied; `bindings_changed` is emitted; the per-context lookup and the reader's taken set are
   rebuilt.

**`types_character(physical)`** has no engine call that answers it directly. `EngineInputHost`
answers `OS.is_keycode_unicode(DisplayServer.keyboard_get_label_from_physical(physical))` (an
inference: the label call is measured on X11 with the US layout only, Validation 22). Under the
headless display server it answers `OS.is_keycode_unicode(physical)` without the label call, which
prints an error there and would fail the test run (`tests/README.md`, exit 3): measured true for W,
1, Space, Semicolon, Kp 1 and false for Enter, Backspace, Delete, Escape, F5, Shift, Left (probe E).
So R55's refusal is tested with the real host headless, as on a US layout.

**Capture** (rule 8), live from the `read_input` after `begin_capture`: a reserved input cancels;
the other device kind sets `wrong_device` and is ignored; a key, button, notch, pull or push past
`capture_stick_min` is taken (for `look`, mouse travel as formula 7); a pair takes four buttons (two
for `scroll`), each restarting `capture_timeout`; a refused input sets `refusal` and capture goes
on. `set_slot` runs once on all parts; timeout or cancel leaves the old slot whole. Then
`capture_ended(state)`, back to Menu, the captured input Waiting. Resets: `reset_action_bindings(action)`, `reset_device_bindings(device)`,
`reset_all_bindings()`, each through rule 7 and each emitting `bindings_changed`.

### Decision 10: the data: defaults, knobs and options in ADR-0007's form

Three files under `res://assets/data/input/`, declared by `InputSchema extends Schema`
(`src/input/input_schema.gd`), each in ADR-0007's form with its outcomes:

- `input_actions.json`, a table, required: one row per action (rules 4 to 7, 19): `id`, `shape`
  (button, held, pair, one_axis, directions), `contexts`, `name_key`, `essential_keys`,
  `essential_pad`, `reserved_keys`, `reserved_pad`, `keys_1`, `keys_2`, `pad_1`, `pad_2` (lists of
  `InputCode` text forms). A bad field refuses the row; a row check holds each slot to its shape; a
  cross check (`check_across`) refuses the file when an essential action or one named in code is
  missing, or the defaults clash, leave an essential unbound or put a reserved input in a slot: a
  fault in shipped data, found at the first start. Adding an action is a row plus the code that
  reads it (rule 19).
- `input_knobs.json`, a knobs file, required: the Design knobs only, each a number clamped to the
  GDD's safe range; `trig_release` and `stick_release` also
  held to their press value - 0.05. A missing knob refuses the file (no fallback in code).
- `input_options.json`, a table, required: the player options (Tuning Knobs marked Player), the one
  home of each option's starting value, read by Settings (ADR-0015 Decision 10). Ids, each
  `input.<name>`: `dz_inner_left`, `dz_inner_right`, `look_sens_stick`, `look_sens_mouse`,
  `vibration_strength` (numbers); `invert_x_mouse`, `invert_y_mouse`, `invert_x_stick`,
  `invert_y_stick`, `vibration_enabled` (flags; an inverted flag is formula 3 and 4's `invert` of
  -1); `toggles` (the held actions set to toggle, rule 13). A bad row is refused.

Worked example, one row of `input_actions.json`:

```json
{"id": "attack", "shape": "button", "contexts": ["exploring"], "name_key": "input.attack.name",
 "essential_keys": true, "essential_pad": true,
 "keys_1": ["mouse:left"], "keys_2": [], "pad_1": ["pad:trigger_right"], "pad_2": []}
```

`InputTuning` holds one sealed `var` per Design knob. `InputOptions` holds one `var` per option
above, named as its id without `input.`, built by `InputOptions.from_options(view)`.

### Decision 11: the player's bindings: rows Settings keeps and hands over at Boot

Bindings are the player's options, stored by Settings, never in a saved game (rule 7). This record
fixes the row form, its spec and how rows are applied. The file's name, its version and its
migration are ADR-0015's, with one requirement from this record: **an older bindings table is
migrated, never discarded**, because the GDD's update Edge Case drops only what no longer exists.

- **Rows.** A table keyed by `action`, `device` and `slot`, holding only the slots that differ from
  the defaults (an empty `inputs` is a slot the player emptied):
  `{"action": "attack", "device": "keys", "slot": 1, "inputs": ["key:F"]}`.
- **Spec.** `InputSchema.saved_bindings_spec(actions, version)` returns a `FileSpec` built after
  stage 2 from the loaded `ActionDef`s: `keyed_by([&"action", &"device", &"slot"])`; `action` a
  `word` of the loaded ids; `device` a `word` of `keys` and `pad`; `slot` a `whole` 1 to 2;
  `inputs` a `list_of` tokens 0 to 4; a row check that the inputs fit the action's shape. Every
  field refuses the row, so a row naming an action the game no longer has, or an input whose text
  form no longer parses, is dropped and the rest kept (Edge Cases). `version` is ADR-0015's.
- **Reaching Input** (ADR-0015 Decisions 1, 3, 7, 8). Settings, built at Boot stage 4, reads
  `user://bindings.json` (its own file, apart from `user://settings.json`), migrates it and checks
  it with `DataCatalog.check_text` and this spec. Only when neither that file nor an older copy can
  be read are the defaults used and the player told once; a readable older copy gives its bindings
  and no notice (Input AC-36). At stage 6 `InputSystem._init` takes `settings.saved_binding_rows()`
  and `InputOptions.from_options(settings)`, and App calls `settings.bind_bindings(...)` with its
  `BindingsSource` adapter over `saved_bindings`. The options file is not read with `check_text`
  (Settings has its own reader). Later option changes arrive through App's `OptionsHandout`
  calling `set_options`, which only stores.
- **Applying.** `Bindings.apply_saved` applies rule 7 in
  row order: a row that would break it (a hand-edited clash, an unbound essential) is dropped and
  logged, so the slot keeps its default. A new action whose default input the player gave to
  another action in a shared context is left unbound and marked; an essential one takes its
  default, the other loses it and is marked; the player is told once.
- **Writing.** On `bindings_changed` Settings marks the file dirty; its `store_step` asks
  `saved_bindings(out)` through the adapter and stores the rows.

### Decision 12: the mouse and the pointer

Input alone sets `Input.mouse_mode`, through `InputHost.set_pointer_mode`, from `read_input` when
the pointer state or the window mode changes (States and Transitions 3; CI grep for `mouse_mode`
outside `src/input/`):

| State | Mode | Notes |
|---|---|---|
| Looking | `MOUSE_MODE_CAPTURED` | relative motion only (probe B, X11). The motion read in the frame that enters Looking is discarded, so a warp or capture jump never turns the view |
| Free | `MOUSE_MODE_CONFINED_HIDDEN` when `window_fills_screen()`, else `MOUSE_MODE_HIDDEN` | the kit draws the pointer at `pointer().position` (Interface rule 45); from Looking, warped to the centre. Confined so an edge click cannot leave a full-screen game |
| Hidden | as Free | no pointer drawn; motion counts only toward the active device |
| Let go | `MOUSE_MODE_VISIBLE` | focus out; no mouse input is read |

`free_pointer` (held or toggled) moves Exploring from Looking to Free; the mouse buttons then click
interface pieces and do not fire `attack` or `quick_spell`. Positions are window pixels; ADR-0011
turns them into units. Both mode choices are unmeasured under a window manager (Validation 26).

### Architecture Diagram

```
OS -> engine flush (once, before _process; accumulation on)
        -> InputReader._input: buffer.append(event); handled, except Text entry keys not taken
             (those go on to the kit's LineEdit)
           InputReader._notification: WINDOW_FOCUS_OUT / _IN -> buffer
FrameLoop._process
  f0_modes   GameFlow -> top_changed(top) -> InputSystem._on_top_changed (records top.context)
  F1         clocks: interface_time = end of this frame
  f2_input   InputSystem.read_input(clocks)
               1 context (rule 17)  2 pads  3 batch in order: buttons and pulls -> ActionEvents
               4 move, look, scroll, navigate  5 timers  6 signals
             Kit step (ADR-0011): events(), pointer(); reads its LineEdit's text on confirm;
               begin_text_entry / end_text_entry switch the reader's pass-through at once
  w1_heroes  Hero actions: events() in order; drops play presses while !world_running()
  w4_bodies  Movement: move(), look()
  f6_present HUD and prompts: active_device(), bound_inputs(), printed_key()
             Combat presentation -> vibrate -> InputHost.start_vibration (now; stopped in F2)
Boot stage 4  Settings: bindings.json -> migrate -> check_text(saved_bindings_spec) -> rows
Boot stage 6  InputSystem._init(..., InputOptions.from_options(settings), saved_binding_rows(), ...)
              settings.bind_bindings(App's BindingsSource adapter over saved_bindings)
Later         OptionsHandout -> InputSystem.set_options(InputOptions.from_options(view)) (stored)
```

### Key Interfaces

Parsed as stubs in 4.7.2 (probe D). `Log` is architecture § 13.3's; `ClockView`, `TopState` and
`ModeRequests` are ADR-0004's.

```gdscript
# src/input/input_code.gd: inputs as plain ints, and their text form in data files. Static only.
class_name InputCode extends RefCounted
enum DeviceKind { KEYS_MOUSE = 0, PAD = 1 }
enum Kind { NONE = 0, KEY = 1, MOUSE_BUTTON = 2, WHEEL = 3, MOUSE_MOTION = 4, PAD_BUTTON = 5, PAD_PULL = 6, PAD_STICK = 7 }
const NONE := 0
static func key(physical: Key, location: KeyLocation = KEY_LOCATION_UNSPECIFIED) -> int
static func mouse_button(button: MouseButton) -> int
static func wheel(dir: int) -> int                       ## -1 up, 1 down
static func mouse_motion() -> int
static func pad_button(button: JoyButton) -> int
static func pad_pull(axis: JoyAxis, sign: int) -> int    ## a trigger, or one stick direction
static func pad_stick(stick: int) -> int                 ## 0 left, 1 right
static func kind_of(code: int) -> InputCode.Kind
static func device_kind_of(code: int) -> InputCode.DeviceKind
## "key:W", "key:Shift@left", "mouse:left", "wheel:up", "pad:trigger_right", "pad:left_stick".
static func from_text(text: String) -> int
static func to_text(code: int) -> String
static func all_texts() -> Array[StringName]

# src/input/action_event.gd: one button event of this frame; reused next frame, so copy it.
class_name ActionEvent extends RefCounted
enum Kind { PRESSED = 0, RELEASED = 1, CANCELLED = 2 }
enum Dir { NONE = 0, UP = 1, DOWN = 2, LEFT = 3, RIGHT = 4 }
var action: StringName
var kind: ActionEvent.Kind
## InputSystem: the frame's interface_time(). ScriptedInputActions: the test's value, which need
## not lie on a frame boundary.
var stamp: float
var order: int                     ## arrival order in the frame, from 0
var device: InputCode.DeviceKind
var pad: int                       ## -1 when not a pad
var dir: ActionEvent.Dir           ## navigate only
var repeat: bool                   ## navigate only: false on a hold's first fire

# Out records (one file each): LookValue, PointerState, RebindResult, CaptureState
class_name LookValue extends RefCounted
var rate: Vector2                  ## sticks or four buttons
var distance: Vector2              ## mouse
class_name PointerState extends RefCounted
enum Mode { LOOKING = 0, FREE = 1, HIDDEN = 2, LET_GO = 3 }
var mode: PointerState.Mode
var position: Vector2              ## window pixels
class_name RebindResult extends RefCounted
enum Outcome { APPLIED = 0, SWAPPED = 1, TAKEN = 2, REFUSED = 3 }
enum Why { NONE = 0, RESERVED = 1, ESSENTIAL = 2, NEW_CLASH = 3, TYPING_KEY = 4, NOT_FOR_ACTION = 5, OTHER_SLOT = 6, REPEATED_DIRECTION = 7, FIXED = 8 }
var outcome: RebindResult.Outcome
var why: RebindResult.Why
var other_action: StringName       ## moved, lost its input, or blocked; &"" when none
class_name CaptureState extends RefCounted
enum Phase { NONE = 0, WAITING = 1, DONE = 2, CANCELLED = 3, TIMED_OUT = 4 }
var phase: CaptureState.Phase
var action: StringName
var device: InputCode.DeviceKind
var slot: int
var direction: int                 ## 0 single; 1 to 4 up, down, left, right
var seconds_left: float
var wrong_device: bool
var refusal: RebindResult
var result: RebindResult

# src/input/input_actions.gd: what every system asks of Input (rule 2), from F2 on.
## Signals are emitted only from the step (read_input), never from a request.
@abstract class_name InputActions extends RefCounted
signal system_menu_pressed()
signal focus_lost()
signal focus_regained()
signal controller_lost()
signal controller_returned()
signal input_arrived_after_loss()
signal device_changed(device: InputCode.DeviceKind)
signal context_changed(context: StringName)
signal capture_ended(state: CaptureState)
signal bindings_changed()
@abstract func events(out: Array[ActionEvent]) -> void     ## delivery order; out cleared first
## End-of-frame state: false after a tap inside one frame. Read presses from events.
@abstract func is_down(action: StringName) -> bool
@abstract func pressed_at(action: StringName) -> float     ## -1.0 when not Down
@abstract func move() -> Vector2
@abstract func look(out: LookValue) -> void
@abstract func scroll() -> float                           ## up negative
@abstract func active_device() -> InputCode.DeviceKind
@abstract func active_pad() -> int                         ## -1 when none
@abstract func live_context() -> StringName
@abstract func pointer(out: PointerState) -> void
## Slot 1, slot 2, reserved last. Empty: not bound.
@abstract func bound_inputs(action: StringName, device: InputCode.DeviceKind, out: Array[int]) -> void
@abstract func printed_key(code: int) -> Key               ## KEY_NONE when not a key
@abstract func capture_state(out: CaptureState) -> void
@abstract func any_meaningful_input() -> bool

# tests/support/fakes/scripted_input_actions.gd: the double for readers' tests (Guideline 9).
## Scripted events and signals appear only at the next read_input, which clears the last frame's
## events, publishes the queued ones in queue order (order 0, 1, ...), updates is_down and
## pressed_at from them, then emits the queued signals. set_ values hold until changed.
class_name ScriptedInputActions extends InputActions
func press(action: StringName, stamp: float, device: InputCode.DeviceKind = InputCode.DeviceKind.KEYS_MOUSE, pad: int = -1) -> void
func release(action: StringName, stamp: float) -> void
func cancel(action: StringName, stamp: float) -> void
func fire_navigate(dir: ActionEvent.Dir, repeat: bool, stamp: float) -> void
func set_move(value: Vector2) -> void
func set_look(rate: Vector2, distance: Vector2) -> void
func set_scroll(value: float) -> void
func set_device(device: InputCode.DeviceKind, pad: int = -1) -> void
func set_context(context: StringName) -> void
func set_pointer(mode: PointerState.Mode, position: Vector2) -> void
func set_bound(action: StringName, device: InputCode.DeviceKind, codes: Array[int]) -> void
## Typed, one per signal; emitted in queue order by the next read_input (no emit by string).
func queue_system_menu_pressed() -> void
func queue_focus_lost() -> void
func queue_focus_regained() -> void
func queue_controller_lost() -> void
func queue_controller_returned() -> void
func queue_input_arrived_after_loss() -> void
func queue_device_changed(device: InputCode.DeviceKind) -> void
func queue_context_changed(context: StringName) -> void
func queue_capture_ended(state: CaptureState) -> void
func queue_bindings_changed() -> void
func set_printed_key(code: int, printed: Key) -> void
func set_capture_state(state: CaptureState) -> void
func set_any_meaningful_input(value: bool) -> void
func read_input(clocks: ClockView) -> void

# src/input/input_requests.gd: the kit's requests of Input (Decisions 2, 6, 9). False and a log
## line when the GDD forbids. Faked by RecordingInputRequests (tests/support/fakes/).
@abstract class_name InputRequests extends RefCounted
@abstract func begin_text_entry() -> bool
@abstract func end_text_entry() -> void
@abstract func letter_board_opened() -> void
@abstract func letter_board_closed() -> void
@abstract func begin_capture(action: StringName, device: InputCode.DeviceKind, slot_index: int) -> bool
@abstract func cancel_capture() -> void

# src/input/vibration_requests.gd: rule 20, numbers only; cause names are the requester's data.
@abstract class_name VibrationRequests extends RefCounted
## strength 0 to 1; length in seconds, interface clock. Starts the motors inside this call.
@abstract func vibrate(strength: float, length: float) -> void

# src/input/input_host.gd: the engine edge (principle 9). EngineInputHost; FakeInputHost in tests.
@abstract class_name InputHost extends RefCounted
@abstract func connected_pads(out: Array[int]) -> void
@abstract func pad_button_down(pad: int, button: JoyButton) -> bool
@abstract func pad_can_vibrate(pad: int) -> bool
@abstract func pad_name(pad: int) -> String
@abstract func start_vibration(pad: int, weak: float, strong: float) -> void
@abstract func stop_vibration(pad: int) -> void
@abstract func set_pointer_mode(mode: Input.MouseMode) -> void
@abstract func warp_pointer(position: Vector2) -> void
@abstract func window_centre() -> Vector2
@abstract func window_fills_screen() -> bool               ## fullscreen or borderless
@abstract func printed_key(physical: Key) -> Key           ## the argument where unknown
@abstract func types_character(physical: Key) -> bool      ## Decision 9

# src/input/raw_batch.gd: what InputReader buffered, in arrival order.
class_name RawBatch extends RefCounted
enum Note { EVENT = 0, FOCUS_OUT = 1, FOCUS_IN = 2 }
var notes: PackedByteArray = PackedByteArray()
var events: Array[InputEvent] = []                         ## null for a focus note
func reset() -> void

# src/input/input_reader.gd: the only _input in game code (architecture § 6.9).
class_name InputReader extends Node
func setup(logger: Log) -> void
func push_event(event: InputEvent) -> void                 ## the engine's path and a test's
func push_focus(gained: bool) -> void
func take(out: RawBatch) -> void                           ## copies and empties the buffer
## Called by begin_text_entry and end_text_entry, and by read_input when bindings change. While
## text_entry_live, a key whose code is not in taken_keys is left unhandled (Decision 2).
func set_key_passthrough(text_entry_live: bool, taken_keys: Array[int]) -> void
func _input(event: InputEvent) -> void
func _notification(what: int) -> void                      ## WM_WINDOW_FOCUS_OUT / _IN

# src/input/action_def.gd: one row of input_actions.json, sealed; fields as Decision 10.
class_name ActionDef extends RefCounted
enum Shape { BUTTON = 0, HELD = 1, PAIR = 2, ONE_AXIS = 3, DIRECTIONS = 4 }
var id: StringName
var shape: ActionDef.Shape
var contexts: Array[StringName]
var name_key: StringName
var essential_keys: bool
var essential_pad: bool
var reserved_keys: Array[int]
var reserved_pad: Array[int]
var keys_1: Array[int]
var keys_2: Array[int]
var pad_1: Array[int]
var pad_2: Array[int]
static func from_row(row: Dictionary) -> ActionDef

# src/input/input_tuning.gd: one sealed var per Design knob, from_row.

# src/input/input_options.gd: one var per input option (Decision 10), named as its id less "input.".
class_name InputOptions extends RefCounted
var dz_inner_left: float
var dz_inner_right: float
var look_sens_stick: float
var look_sens_mouse: float
var vibration_strength: float
var invert_x_mouse: bool
var invert_y_mouse: bool
var invert_x_stick: bool
var invert_y_stick: bool
var vibration_enabled: bool
var toggles: Array[StringName] = []
## Reads every input.* option (set or default) from Settings' view; queries only.
static func from_options(view: OptionsView) -> InputOptions

# src/input/input_schema.gd
class_name InputSchema extends Schema
static func saved_bindings_spec(actions: Array[ActionDef], version: int) -> FileSpec

# src/input/bindings.gd: defaults from ActionDefs, then the player's rows (rules 5 to 8).
class_name Bindings extends RefCounted
func _init(defs: Array[ActionDef], host: InputHost, logger: Log) -> void
func apply_saved(rows: Array[Dictionary], marked: Array[StringName]) -> bool
func action_for(context: StringName, code: int) -> StringName
func slot(action: StringName, device: InputCode.DeviceKind, index: int, out: Array[int]) -> void
func set_slot(action: StringName, device: InputCode.DeviceKind, index: int, codes: Array[int], out: RebindResult) -> void
func reset_action(action: StringName) -> void
func reset_device(device: InputCode.DeviceKind) -> void
func reset_all() -> void
func saved_rows(out: Array[Dictionary]) -> void

# src/input/input_system.gd: Input and bindings (system 1).
class_name InputSystem extends InputActions
func _init(defs: Array[ActionDef], tuning: InputTuning, options: InputOptions,
    saved: Array[Dictionary], reader: InputReader, host: InputHost, logger: Log) -> void
func read_input(clocks: ClockView) -> void                 ## first step of f2_input
func _on_top_changed(top: TopState) -> void                 ## R listener: records top.context
## The adapter the kit holds (architecture § 6.2).
func requests() -> InputRequests
func reset_action_bindings(action: StringName) -> void
func reset_device_bindings(device: InputCode.DeviceKind) -> void
func reset_all_bindings() -> void
## Only stores the record for the next read_input: no signal, no engine call (OptionsHandout's R).
func set_options(options: InputOptions) -> void
func saved_bindings(out: Array[Dictionary]) -> void
func vibration() -> VibrationRequests                      ## the adapter (architecture § 6.2)
func teardown() -> void
```

`EngineInputHost` implements `InputHost` with `Input`, `DisplayServer` and `OS`. Under the headless
display server (`DisplayServer.get_name() == "headless"`) `printed_key` returns its argument and
`types_character` answers `OS.is_keycode_unicode(physical)`, without the label call (Decision 9).

### Implementation Guidelines

1. `InputReader` must be the only script in `src/` with `_input`, `_unhandled_input`,
   `_unhandled_key_input`, `_shortcut_input` or `_gui_input` (CI grep, architecture § 6.9). Its
   `_input` must mark every event handled except Decision 2's Text entry keys. App adds it before
   `WorldDisplay`.
2. No code in `src/` may call `InputMap`, `Input.is_action`, `Input.get_vector`, `Input.get_axis`,
   `Input.action_press`, `Input.flush_buffered_events`, `use_accumulated_input`,
   `Input.parse_input_event`, or write `mouse_mode` outside `src/input/` (CI grep). `Input` and
   `DisplayServer` input calls are made only from `EngineInputHost`. No code erases `ui_*` actions.
3. No code may compare `event.device` with 0 to mean keyboard or mouse; tell the device by class.
4. `read_input` is registered first in `f2_input`, never awaits, reads time only from its
   `ClockView`, and is the only place `InputActions`' signals are emitted.
5. Readers copy what they need from an `ActionEvent`; the objects are reused next frame.
6. A reader treats `ActionEvent.Kind.CANCELLED` as no release: nothing held completes on it.
7. A reader of presses reads `events`, never polls `is_down`; a reader that needs order within a
   frame uses `order`, not `stamp`.
8. Every number in Decisions 4 to 9 but formula 6's 0.001 comes from `InputTuning` or `InputOptions`.
9. Which double where: readers' unit tests (Hero actions, Movement, the kit, HUD, Game flow's
   handlers) use `ScriptedInputActions`; the kit's add `RecordingInputRequests`. Input's own unit tests use the real `InputSystem` with
   `FakeInputHost`, events fed through `InputReader.push_event` and `push_focus`, and a `ClockView`
   set by a `ClockWriter`. Integration tests use the real `InputSystem`: stepped tests
   (`run_frames`) feed `push_event`; engine-driven tests (`await frames(n)`) may use
   `Input.parse_input_event`, which arrives before the next `_process` (probe A).
10. The kit owns one engine `LineEdit` for Text entry, shown only while Text entry is live; it
    calls `begin_text_entry` and `end_text_entry` in its F2 step, reads the field's text on
    `confirm`, applies the pad's `delete` to the field, and hides the field once Text entry ends.

## Alternatives Considered

### Alternative 1: the engine's `InputMap` with run-time rebinding

- **Description**: the GDD's actions as `InputMap` actions; `Input.is_action_just_pressed`,
  `get_vector` and `InputMap.action_add_event` for rebinding.
- **Pros**: less code; well known.
- **Cons**: "just pressed" counts engine frames (a stepped test sees nothing); no stamp, order,
  contexts, Waiting or cancel; the rebinding rules still ours plus `InputMap` kept in step; dead
  zones not radial; a global singleton in every reader.
- **Rejection Reason**: none of the GDD's rules, and a second copy of state.

### Alternative 2: polling the engine's key and button state in F2

- **Description**: no buffer; `read_input` polls `Input.is_physical_key_pressed`.
- **Cons**: a press and release in one frame are lost (a click, a wheel notch: rule 16); no arrival
  order; the engine's key state stays stale for 16 frames after focus loss (probe B).
- **Rejection Reason**: it breaks rule 16.

### Alternative 3: each system reads `_unhandled_input` itself

- **Description**: each reader listens to engine events.
- **Cons**: events land outside the phase order; bindings and contexts copied into each.
- **Rejection Reason**: against the frame order and the GDD's rule 2.

### Alternative 4: our own text field drawn from `unicode`

- **Description**: every key handled; Input hands typed characters to a kit-drawn field.
- **Pros**: no exception to Decision 2.
- **Cons**: no IME, caret, selection, paste or entry role, each ours to build.
- **Rejection Reason**: the focus spike showed one guarded engine `LineEdit` works beside way (b);
  probe F showed keys can be passed to it one by one with Enter and Esc kept.

## Consequences

### Positive

- One object answers every input question, with a stamp and an order.
- The whole layer runs without engine frames: unit tests with a fake host, stepped integration
  tests through `push_event`, engine-driven tests through `parse_input_event`.
- The engine's GUI cannot act on input behind the game's back, except inside the one text field,
  which gets the platform's own typing.

### Negative

- About 1,500 lines of our own code (guessed) for what `InputMap` half does.
- A tap inside one frame leaves `is_down` false at the end of the frame: a reader that polls
  `is_down` misses it. Presses must be read from `events` (Guideline 7).
- A press made early in a long frame is stamped up to `MAX_FRAME_TIME` (1.0 s) late. Hero actions'
  `press_memory` counts from the frame of receipt, so a press made up to 1.0 s before still counts
  as fresh. Accepted: during a hitch the player saw nothing either.
- On X11 a key held through a focus return acts as a fresh press about 0.4 s later (Decision 7).
- A key the player binds to `confirm` that types a character does not confirm in Text entry.
- ADR-0005 lists this record's bases and fakes (Decision 3). Met.

### Neutral

- Printed letters come from the display server; where it cannot say, prompts show QWERTY letters
  (Edge Cases allow it).
- Input holds no Deferrer and no `ModeAsker`.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| A platform delivers events inside `_process` | Validation 14 | None needed: the event waits for the next F2 |
| SDL3 adds its own dead zone, a non-zero rest, or triggers outside 0 to 1 | Validation 23 | Formula 1 still runs; map ranges in `EngineInputHost` |
| A returning pad gets a new index, or `pad_button_down` is false right after connect | Validation 24 | "That controller" is any pad; a held button fires once on return (logged) |
| The click that gives focus does not reach `_input`, or comes later than the next frame | Validation 26 | Widen to "until the first mouse button release" |
| The printed letter or `types_character` is wrong on some layouts | Validation 22 | QWERTY letters; R55 refusal falls back to the US answer |
| IME composition does not reach the field, or Enter and Escape reach `_input` while composing, so `confirm` fires on a half-composed draft | Validation 28 | While the field reports a composition open, the kit asks Input to pass Enter and Escape to the field too, and takes `confirm` from the field's `text_submitted` |
| Steam Input remaps a pad | Validation 29 | Bindings work by what arrives |
| Cost over 0.2 ms | Validation 30 | Reuse records (done); trim the per-context lookup |

## GDD Requirements Addressed

| Requirement | GDD rule | How this record satisfies it |
|---|---|---|
| TR-input-001 | input-and-bindings.md 1 | Decision 4: devices told by class |
| TR-input-002 | 2, 4 | Decisions 1 and 10: systems ask `InputActions` by action name; actions are rows |
| TR-input-003 | 3, 17 | Decision 6: contexts from `top_changed`, applied at the next `read_input`, with cancel and Waiting |
| TR-input-004 | 5, 6 | Decision 10: default bindings as data, two slots per device kind, reserved outside them |
| TR-input-005 | 7, 8 | Decision 9: rule 7 in `set_slot`; Capture with `capture_timeout` on the interface clock |
| TR-input-006 | 9, F7 | Decision 4: the active device by formula 7, fixed during Capture |
| TR-input-007 | 10 | Decision 12: pointer state and position in window pixels |
| TR-input-008 | 11, F1 to F3 | Decision 5: radial dead zone and curve on raw axes |
| TR-input-009 | 12, F8 | Decision 5: `navigate` by formula 8 on `interface_time`, one fire a frame |
| TR-input-010 | 13 | Decision 5: hold or toggle per held action |
| TR-input-011 | 14 | Decisions 4 and 9: bound by `physical_keycode`; `printed_key` from the display server |
| TR-input-012 | 15, F6 | Decision 5: `move` of length at most 1; `LookValue` keeps rate and distance apart |
| TR-input-013 | 16 | Decision 3: every press and release delivered, stamped, ordered (the § 18 amendment) |
| TR-input-014 | 18 | Decisions 7 and 8, with the X11 limit (R97 point 18) |
| TR-input-015 | 19 | Decision 10: an action is a row plus the code that reads it |
| TR-input-016 | 20 | Decision 8: `vibrate(strength, length)`; cause names are Combat presentation's data (a wording ask) |
| TR-input-021 | AC-43 | Validation 31: the object count and static memory unchanged after frame 1, each device read once a frame, no signal when nothing changed; a temporary freed inside one frame is held by the code rule there, not by a test |
| TR-actions-004 | hero-actions.md 7, 8 | Decision 3: presses in arrival order with their stamp; Hero actions drops play presses while `world_running()` is false |
| TR-ui-010 | interface-foundation.md 26 to 30 | `bound_inputs`, `active_device`, `active_pad`, `printed_key`, `device_changed` give the kit what it draws |
| TR-feedback-012 | combat-presentation-and-feedback.md 33 | Decision 8: vibration. The view kick is TR-feedback-023, covered by ADR-0017 |

## Performance Implications

- **CPU**: a pad poll, one lookup per event, a few vector operations: guessed under 0.05 ms of
  0.2 ms; not measured on the reference machine.
- **Memory, load**: negligible; three small files at stage 2.

## Migration Plan

None: no code exists. The first story builds `InputReader`, `InputCode`, `InputSystem.read_input`
for the Exploring actions with keys and mouse, `InputSchema` with two files, `FakeInputHost` and
`ScriptedInputActions`, and Validation 1 to 4, 9, 10, 12, 13 and 14.

## Validation Criteria

Unit tests (`tests/unit/input/`, the real `InputSystem`, `FakeInputHost`, a `ClockWriter`):

1. Formulas 1 to 8 with the GDD's worked examples.
2. A press and release in one batch: PRESSED then RELEASED, one stamp, orders 0 and 1, `is_down`
   false after; three wheel notches give three of each; an echo press is no press.
3. Two slots: the second input held with the first gives no second press.
4. Rule 17: a context change with `attack` Down gives CANCELLED first; the held trigger fires nothing
   in Menu until pressed again; W held into Menu gives no `navigate`; W held back into Exploring moves.
5. Rule 7: the GDD's examples; R54's Backspace and Enter case; an essential left unbound; R55:
   Semicolon on `delete` refused with `EngineInputHost` headless (probe E) and with the fake.
6. Capture: timeout keeps the old binding; four buttons applied at once; given up after two, nothing
   changed; the other device sets `wrong_device` without restarting the count.
7. Saved rows: an unknown action, input or slot drops one row; a new action whose default is taken
   is left unbound and marked.
8. Vibration: dropped with keys active, no motor or the option off; started inside `vibrate` at
   `strength * vibration_strength`; stopped in the first frame past its length.
9. One batch with trigger values 0, 0.9, 0 gives `attack` PRESSED then RELEASED.
10. A trigger crossing then a face button in one batch gives `attack` order 0, the button order 1.
11. Text entry: W, Space, Backspace, Left pass; Enter, Esc, Tab, Shift+Tab, Up, Down, Page Up,
    Page Down handled, and only Enter and Esc fire (`confirm` once, `back`); a `confirm` bound to
    Space fires nothing; pad `confirm` and `delete` fire. Edges: a key pushed in the first frame
    after `begin_text_entry` passes to the field and fires nothing; Down pushed in the frame after
    the Enter that ends it is handled and fires `navigate` once, under Menu. A keyboard change to
    `delete` is refused `FIXED`.
12. `ScriptedInputActions`: `read_input` clears the last frame, keeps a stamp of 0.0125 as given,
    and emits a typed queued signal only inside `read_input`.

Integration tests (`tests/integration/input/`, the real `InputSystem`):

13. Cancelled is no release (ADR-0004 Validation 15): stepped, real Game flow and Hero actions;
    `attack` held; `push_focus(false)`: CANCELLED, `focus_lost`, no act completes, Pause next frame.
14. Stepped: events pushed in frame k are in frame k's `events` with its stamp; none without a push.
15. Engine-driven: `parse_input_event` arrives in the next F2; a focused `Button` ignores Enter.
16. Engine-driven, Text entry with the kit's `LineEdit`: keys type; Enter fires `confirm` and no
    `text_submitted` (probe F as a test).
17. A Blocked mode discards presses; none is replayed after.
18. The shipped input files pass their schema with no STOP, REFUSED or CLAMPED entry.
19. A hold across `run_frames(1, 1.0)` measures right to one frame; `navigate` fires once there.
20. The motion of the frame that enters Looking does not turn the view.
21. The CI greps of Guidelines 1 to 3, the name check (§ 11.3) and ADR-0006's wire check pass.

Added by the architecture review (unit, `tests/unit/input/`, Input AC-43, TR-input-021):

31. Every action bound, a `FakeInputHost` pad connected, input held steady after frame 1, 1,000
    frames: `Performance.OBJECT_COUNT` and `Performance.MEMORY_STATIC`, each read at the same
    point of every frame into arrays sized beforehand, unchanged after frame 1; `connected_pads`
    called once a frame; no signal of `InputActions` emitted. Measured in 4.7.2, headless (probe
    G): both monitors are steady over 300 idle frames, and the static figure moves when
    anything is kept (an array that grows, a string built from a changing number). **It does
    not move for a temporary made and freed inside one frame** (a four-item array, measured),
    and no monitor a script can read in 4.7.2 does. That part of AC-43 is held by a code rule,
    checked at code review: `read_input` and what it calls make no `.new(`, no array or
    dictionary literal, no `duplicate()` and no string; their buffers are made in `_init`.

On a real machine (by hand, recorded in `production/qa/`):

22. QWERTZ and AZERTY on Windows, Linux and macOS: the W, A, S, D positions move; prompts show the
    printed letters; `types_character` true for typing keys.
23. Xbox-style, PlayStation-style and Nintendo-layout pads (face buttons swapped) on Windows and
    Linux: names, rest values under `dz_inner`, trigger range, d-pad as buttons.
24. Unplug the active pad with `walk_slowly` held: CANCELLED, `controller_lost`, Pause; replug with a
    button held: no fire until pressed again; record the pad index after.
25. Two pads at once (longest stick, `active_pad` switching); a pad connected before Boot.
26. Focus with a window manager on Windows, macOS, Linux: hold W, Alt-Tab, click back: the click
    fires nothing; record whether W fires. Entering Looking does not turn the view; Free keeps the
    pointer in a full-screen game and lets it out of a window.
27. Vibration on each rule 33 cause; off and strength 0 give none.
28. An IME (Japanese, Windows) and a screen reader in Text entry: composition reaches the field;
    Enter commits and Escape cancels the composition without firing `confirm` or `back`; the field
    is announced as an entry.
29. Steam Input with a remapped pad: what arrives drives the bound actions.
30. Input's step with a fast mouse and two pads on the reference machine: under 0.2 ms.

## Related

- Architecture: § 5.2, § 6.5, § 6.9, § 7.1, § 17, § 18 row 1, § 19 rows 3 to 5 (answered here).
- ADR-0004 (Decisions 2, 5, 6, 8; `ClockView`, `ModeRequests`, `TopState`); ADR-0006 (listener
  table); ADR-0007 (Decisions 2, 5, 7, 11, 12); ADR-0011 and ADR-0015, which this record enables.
- GDDs: `input-and-bindings.md`, `hero-actions.md` (rules 7, 8, 10), `interface-foundation.md`
  (rules 16, 26 to 30, 39, 40, 45), `game-flow.md` (rules 15 to 17),
  `combat-presentation-and-feedback.md` (rules 32, 33), `design/accessibility-requirements.md`.
- Spikes: the interface focus spike and the interface scale spike (their findings are in ADR-0011).

### Asks of other documents

- **ADR-0004** and **architecture § 7.1**: `VibrationRequests.vibrate` allowed in F6, the motors
  started inside the call. Met.
- **ADR-0006**: in its listener table, `ModeRequests.top_changed`'s Input entry becomes "Input R";
  remove Input from `level_changed`'s listeners and drop the rows "Input | level_changed" and
  "Input | top_changed" from the deferred list; remove Input from the list of Deferrer holders
  (the row that begins "One `Deferrer`"). Add `InputActions`' signals, phase `f2_input`, emitted by `InputSystem.read_input` in
  the order of Decision 3 step 6: `context_changed(context: StringName)` kit R, HUD R;
  `focus_lost()` Game flow D; `focus_regained()` Game flow D; `controller_lost()` Game flow D;
  `controller_returned()` Game flow R; `system_menu_pressed()` Game flow D;
  `input_arrived_after_loss()` Game flow D, kit R; `device_changed(device: InputCode.DeviceKind)`
  kit R, HUD R; `capture_ended(state: CaptureState)` kit R; `bindings_changed()` Settings R.
- **ADR-0011**: the kit owns one guarded engine `LineEdit` for Text entry (Guideline 10), its text
  read on `confirm` and never signalled to Input, the pad's `delete` applied to it by the kit. One
  key list in both records: while Text entry is live Input takes the non-typing keys bound to
  `confirm` or `back` (by default Enter, Kp Enter, Esc) and Tab, Shift+Tab, Up, Down, Page Up, Page
  Down, and passes every other key to the field; `begin_text_entry` and `end_text_entry` switch it
  at once; `Kit.setup` takes `InputActions` and `InputRequests` (App passes `input` and
  `input.requests()`), never `InputSystem`; Kit Controls otherwise display-only; `pointer()` is in window
  pixels; the kit's F2 step comes after `read_input`.
- **ADR-0005**: `InputSystem` built at stage 6 with `_init(defs, tuning, options, saved, reader,
  host, logger)`; `InputReader.setup(logger)` before `add_child`;
  `InputActions`, `InputRequests`, `InputHost` and `VibrationRequests` among the faked bases, with
  `ScriptedInputActions`, `RecordingInputRequests`, `FakeInputHost` and `RecordingVibration`.
- **ADR-0015**: the bindings file's name, version and migration ("migrated, never discarded"), the
  check with `saved_bindings_spec` at stage 4, the recording handler and storing step. Met
  (its Decisions 1, 3, 5, 7).
- **TR registry**: TR-input-016 no longer says "by name"; TR-feedback-012 is the vibration half,
  the kick TR-feedback-023 (ADR-0017). Met.
- **Input GDD's owner**: (1) rule 16's "carries its time" read as the frame's interface time, with an
  arrival order (architecture § 18). (2) Edge Cases' "attack first on equal times": every input,
  pulls included, has an arrival order (Decision 3), so no tie remains; read it as arrival order.
  (3) A non-active pad's loss cancels an action held only by it. (4)
  While the window is out of focus, pad state is updated and nothing fires. (5) Rule 18's X11 limit:
  done (R97 point 18). (6) Rule 17: held inputs
  are Waiting for button actions and `navigate`; only `move`, `look` and `scroll` read them at once.
  (7) `delete` fixed on the keyboard, an action on a pad: done (R97 point 21).

## Review record

- 2026-12-12: written.
- 2026-12-13: `technical-director` review, CONCERNS, 4 blocking, 11 advisory. Fixed the same day:
  Text entry by the spike's way; `_on_top_changed(top)` an R listener; pulls per motion event;
  `ScriptedInputActions` specified; A1 to A11 applied. Checks the review left open were confirmed:
  the accessibility Motor section, `game-flow.md` rule 15, Hero actions' rule 8, ADR-0007's names.
- 2026-12-13: confirming look closed B2 to B4 and A1 to A11. N1 to N4 fixed the same day: one
  taken-key list shared with ADR-0011, switched inside `begin_text_entry` and `end_text_entry`;
  `delete` fixed on the keyboard (owner ask 7); IME Enter and Escape in Validation 28 and Risks;
  typed queue methods and three setters on `ScriptedInputActions`.
- 2026-12-13: amended after the architecture review: a test for Input AC-43 (Validation 31);
  `delete` and the X11 limit marked done in the GDD; `InputRequests` for the kit; the `vibrate`
  asks met; Depends On adds ADR-0005 and ADR-0006; `WorldDisplay`; probes kept in the repository;
  the view kick to ADR-0017.
- 2026-12-13, second pass: Player option defaults only in `input_options.json`, with ADR-0015's
  ids and `InputOptions.from_options`; Decision 11, the diagram and the asks follow ADR-0015's
  route for options and bindings; a row with an unparsable input is dropped; AC-36's older-copy
  reading; ADR-0017 and TR-feedback-023 cited, `look` read in `w4_bodies`; Enables adds ADR-0017.
- 2026-12-13, the review's re-grade: Validation 31 also reads `Performance.MEMORY_STATIC` (probe
  G, kept in `prototypes/adr-probes/adr-0009/`), and says plainly what no test can see;
  TR-input-021 has a row in GDD Requirements Addressed.
- 2026-12-13, lead note from input story 023's build: `InputSystem.set_slot(action, device, slot,
  inputs)` and `InputSystem.bound_slot(action, device, slot)` join the Key Interfaces as the
  bindings screen's direct change (AC-61's "asked for directly") and its read of one slot; Capture
  (story 024) applies through `set_slot`. Decision 9's order stands as written: a typing key on
  `delete` is refused as TYPING_KEY before the FIXED check, so AC-61's "X refused as fixed" reads
  as "refused" (GDD one-liner owed). Rule 7's structural limits (only `look` holds mouse travel;
  `delete` takes no typing key and has fixed keyboard slots) stay constants in `bindings.gd`, not
  data columns.
- 2026-12-13, lead note from input stories 024 and 026: `InputSystem.requests()` returns a fresh
  `InputRequests` adapter on each call (no reference cycle), and `InputReader.takes(event)` is
  public: the reader's one test of whether an event is taken, used by `_input` and by tests.
  Decision 2's Kp Enter default is made true in the data (input story 027), not by changing the
  ADR.
- 2026-12-13, lead note from input stories 027 to 030: `InputSystem.capturable(action, device,
  slot) -> bool` joins the Key Interfaces beside `set_slot` and `bound_slot`, and Capture asks it.
  Decision 2's Kp Enter is met by `confirm.reserved_keys` (Kp Enter always confirms and is shown
  locked), not by a slot. Only `engine_input_host.gd` may write the mouse mode
  (`tools/ci/input_check.sh`).
- 2026-12-13, lead note from input story 035: `InputActions.pointer_buttons(out:
  Array[PointerButton])` joins the Key Interfaces beside `pointer(out)`: this frame's mouse button
  presses and releases (never the wheel) while the pointer is Free, in arrival order, each a reused
  `PointerButton` record (`button`, `kind` PRESSED or RELEASED, `position` in window pixels,
  `stamp`, `order`). `order` is one count per frame across `ActionEvent`s and `PointerButton`s, so
  the kit tells a click from `confirm` within a frame (interface-kit story 018, ruling 2).
  `ScriptedInputActions` adds `pointer_press` and `pointer_release`.
