# ADR-0009: Input

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation. Until then stories that rest on it are `Blocked`.

## Date

2026-12-12

## Last Verified

2026-12-12, against Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf) in the agents' cloud container,
Linux, no controller, no sound card, no person. Probes are outside the repository, in
`/tmp/claude-0/s/486740622801/scratchpad/arch/probe-0009/` (a scratch folder a reboot can clear;
the figures below are copied from their output). The 4.7.2 class reference from
`godot --doctool` was searched for every engine name used here.

| Probe | How | What it showed |
|---|---|---|
| A `a_order.gd` | headless, `--fixed-fps 60`, events made with `Input.parse_input_event` | `use_accumulated_input` is **true** by default. With it, every event sent during frame k reached `_input`, `_shortcut_input`, `_unhandled_key_input` and `_unhandled_input` after frame k's `_process` and before frame k+1's, in the order sent; three mouse motions of 1 arrived as one of 3; a wheel press and release arrived as two events; key, joypad button and joypad motion events were not merged. With accumulation **off**, each motion was delivered at once, inside the `_process` that sent it. `Input.flush_buffered_events()` called inside `_process` delivered the buffer at once, inside that `_process` (a second flush in one frame). An event sent from `_physics_process` arrived before the next `_process`. `input_devices/buffering/agile_event_flushing` is false. Device ids: `InputEventKey` 16 (`DEVICE_ID_KEYBOARD`), mouse events 32 (`DEVICE_ID_MOUSE`), joypad events 0 (the pad's index), `DEVICE_ID_EMULATION` -1. Echo key events are delivered (`echo` true). A focused `Button` was pressed by Enter through the engine's `ui_accept`; no `Button.pressed` when the node reading `_input` called `set_input_as_handled()`, and then no `_shortcut_input` or `_unhandled_input` ran either. `InputMap` holds 91 actions at start, all `ui_*`. Headless: `DisplayServer.keyboard_get_label_from_physical` prints "Not supported by this display server" and returns its argument; `mouse_mode` stays 0 when set to captured. No joypads: `has_joy_vibration(0)` false, `start_joy_vibration(0, ...)` gives no error and `is_joy_vibrating(0)` stays false (MEASURED) |
| B `b_x11.gd`, `xhelper/xkeys.c` | a real X11 window under Xvfb (`--display-driver x11 --rendering-driver opengl3`), real key, button and motion events sent with XTest, no window manager | A real key event carries `physical_keycode`, `keycode`, `key_label` (all W for W on the US layout), `unicode` 119, `location` 1 for Left Shift and 2 for Right Shift. Holding a key gives echo presses (`echo` true) at about 30 Hz after the repeat delay. **A key held while the window lost focus got no release event**: the engine's own `is_physical_key_pressed(W)` went false only at `NOTIFICATION_APPLICATION_FOCUS_OUT`, 16 frames after `NOTIFICATION_WM_WINDOW_FOCUS_OUT`, and nothing reached `_input`. A key pressed while away and still held when focus came back first reached `_input` as a press with `echo` **false**, about 22 frames after focus came back (the X server's first auto-repeat), then echoes, then its release. `keyboard_get_label_from_physical` answers on X11 (W gives W on the US layout). `MOUSE_MODE_CAPTURED` reads back 2; ten real relative moves of 7 arrived as two accumulated events (28, 42) with `position` held at the window's centre. A click's press and release in one frame both arrived (MEASURED, X11 only). A German or French layout could not be loaded into this Xvfb (`setxkbmap` returned 0 and left the US map), so a non-US printed letter is **not measured** |
| C `c_misc.gd` | headless | `_input` reached InputReader (added first under App) before a node inside a `SubViewport` under a later `SubViewportContainer`; when the reader called `set_input_as_handled()`, the event was not forwarded into the `SubViewport` and the focused `Button` was not pressed. `root.gui_disable_input = true` stopped `_input` itself (the reader got nothing), so it is unusable. `OS.find_keycode_from_string` and `OS.get_keycode_string` round-trip W, Shift, Alt, Escape, Enter, Space, Tab, Backspace, Delete, PageUp, PageDown, 1, Up, Left, "Kp 1". `Input.get_connected_joypads()` costs 0.1 µs with no pad (10,000 calls, 1.05 ms) (MEASURED) |
| D `d_parse.gd`, `ki/*.gd` | headless | The Key Interfaces below (18 scripts, as stubs) parse in 4.7.2, including `@abstract`, typed enums from other classes and the global `Key`, `JoyButton`, `JoyAxis`, `MouseButton`, `KeyLocation` and `Input.MouseMode` as types. No public method, property or signal shadows one of `Object`, `RefCounted`, `Node` or `Resource` (read from `ClassDB`) (MEASURED) |

The interface focus spike (`/tmp/claude-0/s/486740622801/scratchpad/arch/ui-focus-report.md`,
read 2026-12-12) measured the same thing as probe A from the interface's side: marking every key
and joypad event handled in `_input` silences the engine's `ui_*` handling for all three focus ways;
erasing `ui_*` from `InputMap` breaks an engine `LineEdit`; `gui_disable_input` stops `_input`.

Not measured: anything with a real controller (SDL3 names, axis ranges and rest values, trigger
axes, hot-plug, the pad index after a reconnect, vibration); a non-US printed letter; focus and
keys on Windows or macOS; whether the click that gives the window focus reaches `_input`; mouse
capture with a window manager; any cost on the reference machine, which is not named.

## Decision Makers

The coordinating agent of the architecture work, and the agent who wrote this record (the
lead-programmer role). The owner has delegated design and technical decisions to the agents and
may overrule any of them. Reviews are listed in the Review record.

## Summary

Input is our own layer, `InputSystem`, over raw events: no `InputMap` action, no
`Input.is_action_*` call, and the engine's `ui_*` actions never act, because `InputReader` (the only
`_input`) buffers every event and marks it handled. Once a frame, in `f2_input`, `read_input` drains
the buffer in arrival order under the live context, runs every button through Up, Down and Waiting,
and stamps each press, release and cancel with `clocks.interface_time()`, one stamp per frame and
an arrival order inside it. Every other system asks one object, `InputActions`, "what happened this
frame" (`events`), "is it down" and "since when" (`is_down`, `pressed_at`), and reads `move`,
`look` and `scroll`; tests fake it with `ScriptedInputActions`. Keys are bound by physical position
and shown by the letter the player's layout prints; the device is told from the event's class;
sticks, triggers, dead zones and repeats are our own arithmetic on raw axes. Bindings and knobs are
ADR-0007 data; the player's changed slots are a small table Settings keeps and hands over at Boot.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Input (events, keyboard layout, joypads, mouse mode, vibration), with the window's focus |
| **Knowledge Risk** | HIGH (`VERSION.md`; `modules/input.md`: 4.5 SDL3 joypads, 4.6 split focus, 4.7 device ids) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/input.md`, `modules/ui.md`; the 4.7.2 class reference (`godot --doctool`): `InputEvent*`, `Input`, `DisplayServer`, `Viewport`, `OS`, `ProjectSettings`. The reference is silent on event flushing, `use_accumulated_input`, printed labels and focus release (architecture § 19 rows 3 to 5): each was probed (Last Verified) |
| **Post-Cutoff APIs Used** | `InputEvent.DEVICE_ID_KEYBOARD` (16) and `DEVICE_ID_MOUSE` (32), 4.7 (reference and probe A). `@abstract` (4.5, probe D). Joypads through the SDL3 driver (4.5): only the long-standing calls `get_connected_joypads`, `get_joy_name`, `is_joy_button_pressed`, `has_joy_vibration`, `start_joy_vibration`, `stop_joy_vibration`, which exist in the 4.7.2 class reference; their behaviour with a real pad is not measured. `KeyLocation` and `InputEventKey.location` (4.3 or 4.4, from memory, not verified; present in 4.7.2, probe B) |
| **Avoided** | `InputMap` and `Input.is_action_*` / `get_vector` (Alternative 1); `event.device == 0` to mean keyboard or mouse (`deprecated-apis.md`); `Input.flush_buffered_events` (a second flush inside a frame, probe A); `use_accumulated_input = false` (events then land inside `_process`, probe A); `Viewport.gui_disable_input` on the root (stops `_input`, probe C); erasing `ui_*` actions; `Input.joy_connection_changed` (its thread and timing are not known here; pads are polled instead); `NOTIFICATION_APPLICATION_FOCUS_*` (16 frames late on X11, ADR-0004 P6 and probe B); `VirtualJoystick`, touch, gyro and accelerometer (no touch input, Input rule 1) |
| **Verification Required** | On each shipped platform with a real pad: names, axis rest values, trigger range, hot-plug mid-hold, vibration (Validation 19 to 21). On Windows and macOS: focus out and in with a key held; the click that gives focus (Validation 22). A non-US layout's printed letters (Validation 18). On every engine upgrade: probes A and C again |

> Knowledge Risk is HIGH. This record must be validated again if the project moves to another
> engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0004 (Proposed), ADR-0007 (Proposed) |
| **Enables** | ADR-0011 (the kit reads `InputActions`, asks for Text entry and Capture, draws prompts from `bound_inputs` and `printed_key`, and draws the pointer from `pointer`); Hero actions', Movement's and Combat presentation's first stories; ADR-0015 (Settings stores the saved-bindings table this record defines) |
| **Blocks** | Every story that reads a press, `move` or `look`. First: `InputReader`, `InputSystem.read_input` over the Exploring actions, `ScriptedInputActions` |
| **Ordering Note** | From ADR-0004 this record takes the phase (`f2_input`, Input's step first), the step signature, `ClockView` (`interface_time`, `interface_step`, `world_running`), `ModeRequests.top_changed` and `TopState.context`, the focus notes recorded by InputReader and read in F2, and the cancelled flag. From ADR-0007 it takes the file forms, `Schema`, `RowSpec`, `FieldSpec`, `DataCatalog.check_text` and the four bad-value outcomes. ADR-0005 (state and injection) was being written at the same time: this record assumes architecture § 6.2 and § 11.2 (`_init` for `InputSystem`, `setup` before `add_child` for `InputReader`, narrow `@abstract` bases for what tests fake, an adapter for a second role) and lists that under Risks. Input never asks Game flow for a mode, so it holds no `ModeAsker` |

## Context

### Problem Statement

Seven systems read input: Movement (`move`, `look`), Hero actions (presses in order), the kit and
the HUD (menu actions, the device, the pointer, prompts), Game flow (`open_system_menu`, focus and
controller loss), Combat presentation (vibration). The Input GDD asks for things the engine's own
action layer does not give: two slots per device, contexts with cancel and Waiting, physical keys
shown by printed letter, our own dead zones and trigger thresholds, run-time rebinding with clash
rules, and stamps on the game's interface clock. All of it must run under the project's stepped
tests, where no engine event arrives between frames.

### Current State

No game code exists. The architecture document puts Input in the Foundation tier (§ 15), gives
`InputReader` the only `_input` (§ 6.9), reads input in F2 (§ 6.5) and makes Kit Controls
display-only (§ 6.9). ADR-0004 fixes F2, the clocks and focus. ADR-0007 fixes data files.

### Constraints

- One `_process` (ADR-0004 Decision 1); steps never await; time only from `ClockView`.
- `InputEvent` carries no time: the 4.7.2 class reference lists no time member on any
  `InputEvent` class (`accumulate`, `device` and the input fields only). So a stamp can be no
  finer than the frame that read the event (architecture § 18, row 1).
- No autoloads; dependencies injected; engine calls at the edges (principles 8, 9).
- Tests: `--fixed-fps 60`, stepped with `run_frames` or driven with `await frames(n)`.

### Requirements

- Every rule of the Input GDD (rules 1 to 20, formulas 1 to 8, its Edge Cases) is implementable
  from this record, and every requirement in GDD Requirements Addressed has a decision.
- Every reader asks in one way: `InputActions`.
- Input's work stays under 0.2 ms a frame (architecture § 17, advisory).

## Decision

### Decision 1: our own action layer; the engine gives raw events only

`InputSystem` maps raw events to the GDD's actions itself. `InputMap` is never read or written by
game code, no `Input.is_action_*`, `get_vector` or `action_press` is called, and the 91 `ui_*`
actions are left as they ship and never act, because no event reaches the engine's GUI (Decision
2). From the engine we take: `InputEvent` objects and their fields, `use_accumulated_input` at its
default (true), the window focus notifications, `Input.get_connected_joypads`,
`is_joy_button_pressed` (only at a pad's connection, Decision 8), the vibration calls,
`Input.mouse_mode`, `Input.warp_mouse` and `DisplayServer.keyboard_get_label_from_physical`; all but
the events are reached through one narrow edge, `InputHost`.

Why: the GDD's rules (two slots per device, contexts, Waiting, cancel, trigger hysteresis, radial
dead zones, clash and swap rules, stamps, order) are ours whatever the engine does; on top of
`InputMap` they would be ours plus a second copy kept in step. Alternative 1 says what else lost.

### Decision 2: InputReader buffers every event, marks it handled, and is the only `_input`

`InputReader` (a `Node`, App's child, added before `WorldLayer` and every interface node) does two
things in `_input`: appends the event to its buffer, and calls `get_viewport().set_input_as_handled()`.
In `_notification` it appends `NOTIFICATION_WM_WINDOW_FOCUS_OUT` and `_IN` as focus notes in the same
buffer, in arrival order (ADR-0004 Decision 8). Nothing else.

- Handling every event (keys, buttons, motion, joypad) means no Control's `_gui_input`, no
  `ui_*` action, no `_shortcut_input`, no `_unhandled_input` and no `SubViewport` ever sees one
  (probes A and C; the focus spike, row 2c). This is how the engine's `ui_*` handling is kept from
  acting behind our back, for the kit's focus way (b) and its accessibility mirror alike.
- `use_accumulated_input` stays true (its default): then every event, real or sent with
  `Input.parse_input_event`, is buffered by the engine and flushed once, before `_process` (probe A).
  Mouse motions within a frame arrive merged; `look` needs only their sum (formula 4) and the
  pointer only the last position.
- `Input.flush_buffered_events` is banned in `src/` (CI grep): it flushes again inside `_process`
  (probe A). `agile_event_flushing` stays false. So the architecture's question "more than one
  flush per frame" (§ 19 row 3) is answered: one flush, between frames, as long as nothing calls
  that method. If one ever did, the events would still only be buffered, and read at the next F2.
- Why not erase the `ui_*` actions: the focus spike measured that it breaks an engine `LineEdit`;
  why not `gui_disable_input` on the root: it stops `_input` too (probe C).

### Decision 3: one step in F2; one stamp per frame, and an order inside it

`InputSystem.read_input(clocks)` is the first step of `f2_input` (ADR-0004 Decision 2). In order:

1. **Context.** If the base context recorded from `top_changed`, or an overlay request from the
   kit, changed since the last step, apply it now with rule 17 (Decision 6). So a mode applied in
   F0 of frame N governs Input from F2 of frame N.
2. **Pads.** Poll `InputHost.connected_pads` and compare with last frame (Decision 8).
3. **Buffer.** `reader.take(batch)`, then each note in arrival order: a focus note (Decision 7) or an
   event, mapped through Decision 4 to inputs and through the bindings of the live context to
   button actions.
4. **Analog.** Triggers and stick directions read as buttons by formula 5; `move`, `look`,
   `scroll` and `navigate` worked out (formulas 1 to 8).
5. **Timers.** Toggle states, `navigate` repeats, `switch_window`, `capture_timeout`, vibration
   ends, all on `clocks.interface_time()`.
6. **Announce.** The signals of `InputActions`, in the order their causes arrived.

Every `ActionEvent` of the frame gets `stamp = clocks.interface_time()` (the end of this frame,
ADR-0004 Decision 5) and `order`, its arrival index in the frame. `events(out)` gives them in
delivery order: arrival order, with the cancels of step 1 first. A press and its release in one
frame are both delivered, press first (rule 16). Nothing is held back.

**Resolution, worked.** The engine flushes at the start of each frame. A press made at real time
`t` is read in the first frame that starts after `t`, and that frame's interface time is `t` plus
less than that frame's length. So a stamp is late by less than one frame, and a hold measured as
`release.stamp - press.stamp` is right to within one frame's length either way. "Pressed within N
seconds" is `clocks.interface_time() - pressed_at(action) <= N`, right to one frame. At 60 frames a
second that is 16.7 ms.

**Across a long frame**, with ADR-0004 Decision 6 (the engine's cap pinned at 1.0 s, `MAX_FRAME_TIME`):

| Case | What happens |
|---|---|
| A press made during a hitch of up to 1.0 s | Read in the frame after the hitch, stamped at its end: late by up to the hitch. Every press of the hitch shares that stamp, in arrival order. Hero actions' remembered press counts `press_memory` from the world clock of the frame it is received (its rule 8), and that frame's world step is at most `max_world_step`, 0.10 s, so the memory loses at most 0.10 s to the hitch, not the hitch's length |
| A hold across a hitch of up to 1.0 s | The interface clock advances by the real hitch, so the measured hold is the real hold to within one frame |
| A hitch over 1.0 s | Each clock loses the time over 1.0 s (ADR-0004); a hold across it measures short by that much |
| The same under the old cap (8 ticks, 0.133 s) | Measured holds and `capture_timeout` would lose up to 0.87 s per hitch. Not chosen: ADR-0004 pins 60 ticks |
| `navigate` held across a hitch | Formula 8 makes several fires due; one is delivered and the rest dropped (its rule) |
| `capture_timeout` across a hitch | Counts the hitch, up to 1.0 s of its 5 s |
| `switch_window` across a hitch | The hitch's mouse travel arrives as one merged motion and counts in that frame |

Why per frame: an event has no time of its own, and the frame is when every reader sees it. Why
an order besides the stamp: two presses in one frame share a stamp, and the Input GDD says they are
delivered "in the order they happened" (Interactions, Hero actions row); the order keeps that.

### Decision 4: inputs as codes; the device from the event's class

An input is an `int` code (`InputCode`): its kind (key, mouse button, wheel, mouse motion, pad
button, pad pull, pad stick), a value and, for a key, its location. Data files write the text form
(Decision 10). Mapping an event, by its class, never by `device == 0`:

| Event | Device kind | Input |
|---|---|---|
| `InputEventKey` | keys and mouse | `key(physical_keycode, location)`; the location kept only for Shift, Ctrl, Alt and Meta, so Left Shift and Right Shift differ (probe B: locations 1 and 2) and other keys ignore it |
| `InputEventMouseButton`, left, right, middle, extra | keys and mouse | `mouse_button(button_index)` |
| `InputEventMouseButton`, wheel up or down | keys and mouse | `wheel(dir)`: a press is `max(1, round(factor))` notches, each one press and one release of the bound button action, all in this frame; the engine's wheel release is ignored |
| `InputEventMouseMotion` | keys and mouse | `relative` added to this frame's look distance and switch travel; `position` kept for the pointer |
| `InputEventJoypadButton` | pad, `event.device` is the pad index | `pad_button(button_index)` |
| `InputEventJoypadMotion` | pad | its axis value stored for that pad; triggers and stick directions become pulls (formula 5) |
| anything else (touch, gesture, MIDI, `InputEventAction`), or `device == DEVICE_ID_EMULATION` | none | dropped (Input rule 1: no touch) |

Key echo presses are not presses (probe B: the OS repeats a held key). One exception for Waiting: an
echo press of a key we do not hold marks that key down and Waiting (Decision 7). In Text entry an
echo press still types its character.

**The active device** (rule 9, formula 7) is set by meaningful input only: a key, mouse button,
wheel notch or pad button going down; a trigger crossing `trig_press`; a stick of raw length at least
`max(switch_stick_min, dz_inner + 0.10)`; mouse travel of `switch_mouse_min` within the last
`switch_window` seconds of interface time (a short list of stamped amounts, dropped as they age). The
pad that produced it becomes `active_pad()`. Neither changes during Capture. A change emits
`device_changed` once. Prompts, the pointer and vibration follow it; every device always works.

### Decision 5: buttons, axes and the GDD's formulas, in our code

- **Button actions.** Each has a state, Up, Down or Waiting (States and Transitions 2), the inputs
  holding it, and `pressed_at`. Down while any bound, non-Waiting input in a live context is down;
  the second slot pressed while the first is held is not a second press. In toggle mode (rule 13,
  `InputOptions.toggles`), each press flips Down and Up; a cancel sets Up.
- **Pulls** (formula 5): a trigger's axis value, or the size of one stick direction after
  formula 1, against `trig_press`/`trig_release` or `stick_press`/`stick_release`, with the last
  answer kept between them. A trigger bound to `attack` is therefore a button.
- **`move`** (formulas 1, 2, 6): keys give `key_dir`, opposite keys "last pressed wins"; each pad's
  stick gives `direction * stick_shaped`; the longest stick across pads is taken; keys and stick are
  compared, never added; within 0.001 they tie and the active device wins.
- **`look`** (formulas 1 to 4): `LookValue.rate` from sticks (or four buttons as a full push) and
  `LookValue.distance` from the mouse, each with sensitivity and inversion, both delivered.
- **`navigate`** (rule 12, formula 8): one of four directions from the largest absolute axis of keys,
  D-pad and left stick (vertical on a tie); a new hold when the winning direction changes; at most one
  fire a frame, the first with `repeat` false. A fire is an `ActionEvent` with `dir` and `repeat`.
- **`scroll`**: wheel notches (up negative) and the pad stick's up and down at full push as one
  float a frame; what a notch or a push moves is Interface foundation's.
- **Dead zones are ours.** Stick values reach us raw from `InputEventJoypadMotion`; formula 1 is
  radial on the stick's length. Whether SDL3 already applies a dead zone of its own is not measured
  (Validation 19).
- Constants: none but formula 6's 0.001 tie, which the GDD states as part of the formula. Every
  tuning value is `InputTuning` or `InputOptions` (Decision 10).

### Decision 6: contexts, overlays and rule 17

The contexts are the GDD's list, fixed in code as `StringName`s, because Input behaves differently
in each: `&"exploring"`, `&"menu"`, `&"conversation"`, `&"watching"`, `&"blocked"`, and the overlays
`&"text_entry"` and `&"capture"`. Game flow's mode rows name the base context (`ModeRow.context`,
`phase_contexts`); ADR-0007's cross-file check holds them to this list.

- **The base context** comes from `ModeRequests.top_changed(top)`: Input's listener records
  `top.context` (and nothing else), and `read_input` applies it at its start. Input needs no
  Deferrer: its handler records, its step acts.
- **Overlays and the letter board** are asked for by the kit: `begin_text_entry()` (from Menu or
  Conversation), `begin_capture(...)` (from Menu), `end_text_entry()`, `cancel_capture()`,
  `letter_board_opened()` and `_closed()` (the live context is Menu while a board is open, States and
  Transitions 1). A request answers at once (refused, logged and returning false when the GDD's
  transitions forbid it) and takes effect at the next `read_input`. A base change while an overlay is
  live ends the overlay first, as cancelled.
- **Rule 17, on every change of live context**: every Down button action is released with kind
  `CANCELLED`; every input that was down is Waiting, so nothing bound to it in the new context fires
  until it is let go and pressed again; axis pairs are read at once (a held W still walks).
- **Blocked**: nothing fires; presses are discarded. **Watching**: only `open_system_menu` fires.
  **Text entry**: a key whose press has a printable `unicode` types it (into `typed_text()`) and fires
  nothing; `confirm`, `back` and `delete` fire only from keys that type nothing, and from pads.
  **Capture**: nothing fires (Decision 9).
- `open_system_menu` going down emits `system_menu_pressed`; Game flow's listener records and defers
  its request (ADR-0004 Decision 2).
- **Play presses and the world.** Input delivers every press its context allows and does not read
  the world's state. Hero actions in W1 drops a play press delivered while `clocks.world_running()`
  is false (ADR-0004 Decision 5); a context of Exploring with the world stopped is Game flow's to
  avoid.

### Decision 7: focus lost and regained; Waiting

From the focus notes in the buffer (ADR-0004 Decision 8):

- **Focus out**: every Down action is released with kind `CANCELLED` (rule 18), its inputs forgotten;
  all key and mouse state is cleared; the pointer goes to Let go (`MOUSE_MODE_VISIBLE`); a running
  vibration stops; `focus_lost` is emitted once. This is needed: probe B measured that a key held
  across the loss gets **no** release event, and the engine clears its own key state only at the
  application notification, 16 frames later.
- **While out**: key and mouse events are discarded (motion included, Edge Cases). Pad events update
  the stored pad state (buttons down, axis values) but fire nothing, so a stick's position is right
  on return.
- **Focus in**: `focus_regained` is emitted; the pointer state is worked out afresh; pad buttons that
  are down are Waiting; sticks count at once. Keys cannot be known to be down: the engine reports
  none, and on X11 a key held through the return first arrives as a press with `echo` false after the
  repeat delay (probe B). Two rules give rule 18 as far as the platform allows: an echo press of a
  key not held marks it down and Waiting (where a platform marks the first event after the return as
  a repeat, this is exact); and the first mouse button press read in the frame of the focus-in or the
  frame after is Waiting, so the click that brings the window back fires nothing. A key held through
  the return on X11 therefore acts about 0.4 s later, as a fresh press (Risks).
- **Hero actions and other readers must treat `CANCELLED` as no release** (ADR-0004 Decision 8 and
  Implementation Guideline 11): "a cancelled hold never completes whatever it was holding for"
  (States and Transitions 2). Hero actions has no held command today (its rule 10); the flag reaches
  every reader through `events`, and the integration test (Validation 9) proves it.
- **Order inside the frame of a loss.** The world phases still run in that frame (Pause is applied
  at N+1). A press that arrived before the focus note is delivered, and then cancelled by it in the
  same frame's events; anything after the note is discarded.

### Decision 8: pads, loss and return, vibration

- **Pads are polled**, once a frame in step 2, by `InputHost.connected_pads`, against last frame's
  set (0.1 µs a call with none, probe C). Not `Input.joy_connection_changed`: when and on which
  thread the SDL3 driver emits it is not known here, and a poll lands in F2 by construction.
- **The active pad gone** (rule 18), while the active device is a pad: every Down action is released
  `CANCELLED`, inputs held go Waiting, vibration stops, `controller_lost` is emitted; the active device
  stays Controller. **Another pad gone**: its inputs are forgotten; an action held only by them is
  cancelled; no announcement. (A reading of "nothing is released" in Edge Cases: an action cannot stay
  Down with no input holding it; for the GDD's owner.)
- **A pad connects** while a loss is outstanding: `controller_returned`. Any new pad: its buttons that
  `InputHost.pad_button_down` reports down in that frame are Waiting. A pad may come back under a new
  index (not measured); "that controller" is any pad that returns.
- **After a loss**, the first meaningful input from any device emits `input_after_loss`, once: Game
  flow's rule 17 reason and the kit's any-input notice end on it.
- **Vibration** (rule 20; Combat presentation rule 33). Combat presentation holds a
  `VibrationRequests` (an adapter `InputSystem.vibration()` hands out, by architecture § 6.2's rule
  for a second role) and calls `vibrate(strength, length)` from F6. Input drops it unless the active
  device is a pad, `InputHost.pad_can_vibrate(active_pad)` is true and `InputOptions.vibration_on` is
  true; otherwise it calls `start_vibration(pad, s, s)` with `s = strength * vibration_strength` on
  both motors and no engine duration, records `end = interface_time + length`, and `read_input` stops
  it in the first frame at or past `end`, on focus loss, on pad loss or when the option turns off. So
  the length is on the interface clock, to within one frame. Which request wins when two overlap is
  Combat presentation's rule 33 (one at a time, the stronger replaces); Input runs the last call it
  was given. With no pad, the engine calls give no error (probe A).

### Decision 9: rebinding and capture

`Bindings` holds, per action, per device kind, two slots, plus the reserved inputs outside them
(rule 6). A slot holds one input, a whole stick, the mouse motion, or two or four buttons (one per
direction), as rule 7 allows for the action's shape. `set_slot(action, device, index, codes, out)`
applies rule 7 whole or not at all and fills a `RebindResult`:

1. Refused: a reserved input (Esc, the pad's menu button); an input in the action's other slot; an
   input the action may not hold (the mouse motion for `move` or `navigate`, the wheel for a pair
   or a held action, a typing key for `delete`, decided by `InputHost.types_character`); a repeated
   direction.
2. Clash: in every context the two actions share, another action holding the input. It swaps
   (`SWAPPED`, the other takes this slot's old input), or, if this slot was empty, the other loses
   it (`TAKEN`).
3. Refused if the swap gives the moved action an input a third action holds in any of the moved
   action's contexts (`NEW_CLASH`, ruling R54), or leaves an essential action with no binding on
   that device (`ESSENTIAL`). Reserved inputs count as bindings for the essential rule.
4. Applied; `bindings_changed` is emitted; the lookup per context is rebuilt (a dictionary from code
   to action for each context).

**Capture** (rule 8). `begin_capture(action, device, slot)` from Menu; Capture is live from the next
`read_input`, which records its start time. Each frame in Capture: a reserved input cancels; input
from the other device kind sets `CaptureState.wrong_device` and is ignored (its count does not
restart); a key, button, wheel notch, trigger pull or stick push past `capture_stick_min` is taken;
for `look`, mouse travel past `switch_mouse_min` within `switch_window`, counted from the first frame
after the start with no motion; for a pair, four buttons in the order up, down, left, right (two for
`scroll`), each restarting `capture_timeout`; a refused input sets `refusal` and capture goes on.
When the last part is taken, `set_slot` runs once on all of it. Timeout or cancel leaves the old slot
whole. Either way `capture_ended(state)` is emitted, the live context returns to Menu, and the
captured input is Waiting there (rule 17). Resets: `reset_bindings(action, device)` with `&""` for
every action and -1 for both devices.

### Decision 10: the data: defaults, knobs and options in ADR-0007's form

Three files under `res://assets/data/input/`, declared by `InputSchema` (`src/input/input_schema.gd`):

- `input_actions.json`, a table, required: one row per action (rules 4 to 7, 19). Adding an action is
  a row plus the code that reads it (rule 19, TR-input-015).
- `input_knobs.json`, a knobs file, required: the Design knobs and the starting values of the
  Player knobs (Tuning Knobs).
- `input_options.json`, a table, required: the player options Input defines (Tuning Knobs marked
  Player), each with its kind, range and starting value from the knobs, registered with Settings at
  Boot (ADR-0007 Decision 11).

The default bindings, worked (abridged to five rows; the shipped file has every action of rule 4):

```json
{
  "schema": 1,
  "rows": [
    {"id": "move", "shape": "pair", "contexts": ["exploring"], "name_key": "input.move.name",
     "essential_keys": true, "essential_pad": true,
     "keys_1": ["key:W", "key:S", "key:A", "key:D"], "keys_2": ["key:Up", "key:Down", "key:Left", "key:Right"],
     "pad_1": ["pad:left_stick"], "pad_2": []},
    {"id": "attack", "shape": "button", "contexts": ["exploring"], "name_key": "input.attack.name",
     "essential_keys": true, "essential_pad": true,
     "keys_1": ["mouse:left"], "keys_2": [], "pad_1": ["pad:trigger_right"], "pad_2": []},
    {"id": "walk_slowly", "shape": "held", "contexts": ["exploring"], "name_key": "input.walk_slowly.name",
     "keys_1": ["key:Shift@left"], "keys_2": [], "pad_1": ["pad:left_stick_click"], "pad_2": []},
    {"id": "open_system_menu", "shape": "button", "contexts": ["exploring", "watching"],
     "name_key": "input.open_system_menu.name",
     "reserved_keys": ["key:Escape"], "reserved_pad": ["pad:menu"],
     "keys_1": [], "keys_2": [], "pad_1": [], "pad_2": []},
    {"id": "delete", "shape": "button", "contexts": ["text_entry"], "name_key": "input.delete.name",
     "essential_keys": true, "keys_1": ["key:Backspace"], "keys_2": ["key:Delete"], "pad_1": [], "pad_2": []}
  ]
}
```

Its schema, as ADR-0007 writes one (not parsed: it rests on ADR-0007's classes):

```gdscript
# src/input/input_schema.gd
## Input's data contract (ADR-0007 Decision 2). Ranges are the Input GDD's Tuning Knobs.
class_name InputSchema extends Schema

const CONTEXTS: Array[StringName] = [&"exploring", &"menu", &"conversation", &"watching", &"text_entry"]
const SHAPES: Array[StringName] = [&"button", &"held", &"pair", &"one_axis", &"directions"]

func _init() -> void:
	super(&"input")
	var tokens: Array[StringName] = InputCode.all_texts()
	var a := RowSpec.new()
	a.ident(&"id")
	a.word(&"shape", SHAPES)
	a.list_of(&"contexts", RowSpec.new().word(&"context", CONTEXTS), 1, 5)
	a.text_key(&"name_key")
	a.flag(&"essential_keys").optional(false)
	a.flag(&"essential_pad").optional(false)
	for f in [&"reserved_keys", &"reserved_pad"]:
		a.list_of(f, RowSpec.new().word(&"input", tokens), 0, 1).optional([])
	for f in [&"keys_1", &"keys_2", &"pad_1", &"pad_2"]:
		a.list_of(f, RowSpec.new().word(&"input", tokens), 0, 4)
	a.check_row(_check_slot_shapes)
	table_file(&"input_actions", 1, true, a, ActionDef.from_row)
	var k := RowSpec.new()
	k.number(&"dz_inner", 0.05, 0.40).on_bad(Bad.CLAMP).means("Stick dead zone, starting value (formula 1)")
	k.number(&"dz_outer", 0.80, 1.00).on_bad(Bad.CLAMP).means("Stick full push (formula 1)")
	k.number(&"trig_press", 0.10, 0.90).on_bad(Bad.CLAMP).means("Trigger goes down (formula 5)")
	k.number(&"trig_release", 0.05, 0.85).on_bad(Bad.CLAMP).means("Trigger comes up; held below trig_press - 0.05")
	k.number(&"capture_timeout", 3.0, 15.0, &"s").on_bad(Bad.CLAMP).means("Capture gives up, interface clock (rule 8)")
	# ... every other row of Tuning Knobs, each number CLAMP with the GDD's safe range
	knobs_file(&"input_knobs", 1, true, k, InputTuning.from_row)
	check_across(_check_defaults)

## Each slot holds what its action's shape allows (rule 7): a button 0 or 1 input; a pair 0, 1
## stick, the mouse motion (look only) or 4 buttons; one_axis the wheel or 2 buttons.
func _check_slot_shapes(row: Dictionary, out: CheckSink) -> void:
	pass

## Formula 5's release rule (held to press - 0.05), and the defaults obey rule 7: no clash in a
## shared context, essentials bound on each device, reserved inputs in no slot. A clash in the
## shipped defaults refuses the file (a fault in shipped data, found at the first start).
func _check_defaults(view: DataView, out: CheckSink) -> void:
	pass
```

Bad values, by ADR-0007's four outcomes:

| File, field | Outcome | Why |
|---|---|---|
| `input_knobs.json`, every number | `CLAMP` | Every knob is held to its safe range (architecture § 8.2); `trig_release` and `stick_release` are also held to their press value - 0.05 by `_check_defaults` (formula 5's own bound) |
| `input_knobs.json`, a missing or non-number knob | `REFUSE_FILE` (required, so Boot stops) | A knob has no fallback in code (ADR-0007 Decision 5) |
| `input_actions.json`, `id`, `shape`, `contexts`, `name_key`, a slot list, a token not in `InputCode.all_texts()`, a slot of the wrong shape | `REFUSE_ROW` (the default for a table) | The action does not exist this run |
| `input_actions.json`, an essential action or an action named in code missing after refusals; a clash in the defaults | `REFUSE_FILE` through `_check_defaults`, so Boot stops | A game without `move` or `back` cannot be played; a clash in shipped defaults is a fault to fix, not to hide |
| `input_options.json` rows | `REFUSE_ROW` | as any table; ADR-0015 owns what a bad stored option value does |

### Decision 11: the player's bindings: a table Settings keeps and hands over at Boot

Bindings are the player's options, stored by Settings, never in a saved game (rule 7). This record
fixes their form and who reads them; where Settings writes and when is ADR-0015's.

- **Form.** `user://bindings.json`, an ADR-0007 table with no `id`, keyed by `action`, `device` and
  `slot`, holding only the slots that differ from the defaults (an empty `inputs` is a slot the
  player emptied):

```json
{
  "schema": 1,
  "rows": [
    {"action": "attack", "device": "keys", "slot": 1, "inputs": ["key:F"]},
    {"action": "secondary", "device": "keys", "slot": 1, "inputs": []},
    {"action": "look", "device": "keys", "slot": 2, "inputs": ["key:I", "key:K", "key:J", "key:L"]}
  ]
}
```

- **Its schema** is `InputSchema.saved_bindings_spec(actions)`, a `FileSpec` built after stage 2
  from the loaded `ActionDef`s: `action` a `word` of the loaded ids, `device` a `word` of `keys` and
  `pad`, `slot` a `whole` 1 to 2, `inputs` a `list_of` tokens 0 to 4, keyed by the three, with a row
  check that the inputs fit the action's shape. Every field is `REFUSE_ROW`: "an entry that names an
  action or input the game no longer has is dropped and the rest are kept" (Edge Cases). A file that
  cannot be read, is not JSON or has another `schema` version is refused whole: the defaults are used
  and the player is told once; it never stops Boot (it is not required).
- **Who reads it.** Settings, at Boot stage 4, with `DataCatalog.check_text(spec, path, text,
  report)`, and hands the checked rows to `InputSystem._init` at stage 6. `Bindings.apply_saved`
  then applies rule 7 to them in file order: a row that would break it (a hand-edited clash, an
  unbound essential) is dropped and logged, so the slot keeps its default. A new action whose
  default input the player already gave to another action in a shared context is left unbound and
  marked; an essential one takes its default, the other loses it and is marked; the player is told
  once (Edge Cases, an update adds an action).
- **Writing.** On `bindings_changed`, Settings asks `saved_bindings(out)` and stores the rows. When
  is ADR-0015's.

### Decision 12: the mouse and the pointer

Input alone sets `Input.mouse_mode`, through `InputHost.set_pointer_mode`, from `read_input` when
the pointer state changes (States and Transitions 3; CI grep for `mouse_mode` outside
`src/input/`):

| State | Mode | Notes |
|---|---|---|
| Looking | `MOUSE_MODE_CAPTURED` | relative motion only, the position pinned (probe B, X11) |
| Free | `MOUSE_MODE_HIDDEN` | the kit draws the game's own pointer at `pointer().position` (Interface rule 45; the ui-scale spike found a `Node2D` pointer exact); coming from Looking, warped to the window's centre first |
| Hidden | `MOUSE_MODE_HIDDEN` | no pointer drawn; motion counts only toward the active device; on return to Free the pointer is where it last was |
| Let go | `MOUSE_MODE_VISIBLE` | focus out; no mouse input is read |

`free_pointer` (held or toggled) moves Exploring from Looking to Free; the mouse buttons then click
interface pieces (the kit reads them as clicks) and do not fire `attack` or `quick_spell`. The
position is in window pixels; ADR-0011 turns it into interface units.

### Architecture Diagram

```
OS -> engine flush (once, before _process; accumulation on)
        -> InputReader._input: buffer.append(event); set_input_as_handled()   (nothing else sees it)
           InputReader._notification: WINDOW_FOCUS_OUT / _IN -> buffer
FrameLoop._process
  f0_modes   GameFlow.apply_pending -> top_changed -> InputSystem.on_top_changed (records context)
  F1         clocks: interface_time = end of this frame
  f2_input   InputSystem.read_input(clocks)
               1 context (rule 17: CANCELLED, Waiting)   2 pads (InputHost poll)
               3 reader.take -> codes -> bindings[context] -> Up/Down/Waiting -> ActionEvents
               4 pulls, move, look, scroll, navigate      5 timers on interface_time
               6 signals: system_menu_pressed, focus_*, controller_*, device_changed, capture_ended
             Kit step (ADR-0011): events(), pointer(), typed_text(); asks begin_capture / text entry
             [drain]
  w1_heroes  Hero actions: events() in order; drops play presses while !world_running()
  w4_bodies  Movement: move(), look()
  f6_present HUD and kit prompts: active_device(), bound_inputs(), printed_key()
             Combat presentation -> VibrationRequests.vibrate -> InputHost (stopped at the next F2 due)
Settings (Boot stage 4): user://bindings.json -> DataCatalog.check_text -> rows -> InputSystem (stage 6)
```

### Key Interfaces

Parsed as stubs in 4.7.2 (probe D), except `InputSchema` above. `Log` is architecture § 13.3's;
`ClockView` and `ModeRequests` are ADR-0004's.

```gdscript
# src/input/input_code.gd
## Inputs as plain ints, and their text form in data files. Static only.
class_name InputCode extends RefCounted
enum DeviceKind { KEYS_MOUSE = 0, PAD = 1 }
enum Kind { NONE = 0, KEY = 1, MOUSE_BUTTON = 2, WHEEL = 3, MOUSE_MOTION = 4, PAD_BUTTON = 5, PAD_PULL = 6, PAD_STICK = 7 }
const NONE := 0
## A physical key; location only for keys that have a left and a right (Shift, Ctrl, Alt, Meta).
static func key(physical: Key, location: KeyLocation = KEY_LOCATION_UNSPECIFIED) -> int
static func mouse_button(button: MouseButton) -> int
## dir: -1 up, 1 down.
static func wheel(dir: int) -> int
static func mouse_motion() -> int
static func pad_button(button: JoyButton) -> int
## A trigger (sign 1), or one direction of a stick axis (sign -1 or 1), read as a button.
static func pad_pull(axis: JoyAxis, sign: int) -> int
## A whole stick: 0 left, 1 right.
static func pad_stick(stick: int) -> int
static func kind_of(code: int) -> InputCode.Kind
static func device_kind_of(code: int) -> InputCode.DeviceKind
## "key:W", "key:Shift@left", "mouse:left", "wheel:up", "mouse:motion", "pad:face_bottom",
## "pad:trigger_right", "pad:left_stick_up", "pad:left_stick", "pad:menu". NONE when unknown.
## Key names are OS.get_keycode_string's (round trip measured, probe C).
static func from_text(text: String) -> int
static func to_text(code: int) -> String
## Every text form the game knows, for the schemas' word lists.
static func all_texts() -> Array[StringName]

# src/input/action_event.gd
## One button event of this frame. Owned by InputSystem and refilled each frame: copy, never keep.
class_name ActionEvent extends RefCounted
enum Kind { PRESSED = 0, RELEASED = 1, CANCELLED = 2 }
enum Dir { NONE = 0, UP = 1, DOWN = 2, LEFT = 3, RIGHT = 4 }
var action: StringName
var kind: ActionEvent.Kind
## interface_time() of the frame that delivered it (the end of that frame): one stamp per frame.
var stamp: float
## Arrival order inside the frame, from 0. Finer than the stamp.
var order: int
var device: InputCode.DeviceKind
## Pad index for a pad input, -1 otherwise.
var pad: int
## navigate only: the direction, and false on the first fire of a hold (rule 12).
var dir: ActionEvent.Dir
var repeat: bool

# src/input/look_value.gd, pointer_state.gd, rebind_result.gd, capture_state.gd: out records
## look this frame: a rate from sticks (or four buttons) and a distance from the mouse, kept apart.
class_name LookValue extends RefCounted
var rate: Vector2
var distance: Vector2

class_name PointerState extends RefCounted
enum Mode { LOOKING = 0, FREE = 1, HIDDEN = 2, LET_GO = 3 }
var mode: PointerState.Mode
## Window pixels, as the root viewport gives them. ADR-0011 turns them into units.
var position: Vector2

class_name RebindResult extends RefCounted
enum Outcome { APPLIED = 0, SWAPPED = 1, TAKEN = 2, REFUSED = 3 }
enum Why { NONE = 0, RESERVED = 1, ESSENTIAL = 2, NEW_CLASH = 3, TYPING_KEY = 4, NOT_FOR_ACTION = 5, OTHER_SLOT = 6, REPEATED_DIRECTION = 7 }
var outcome: RebindResult.Outcome
var why: RebindResult.Why
## The action that moved, lost its input, or blocked the change; &"" when none.
var other_action: StringName

class_name CaptureState extends RefCounted
enum Phase { NONE = 0, WAITING = 1, DONE = 2, CANCELLED = 3, TIMED_OUT = 4 }
var phase: CaptureState.Phase
var action: StringName
var device: InputCode.DeviceKind
var slot: int
## 0 for a single input; 1 to 4 (up, down, left, right) while capturing buttons for an axis.
var direction: int
var seconds_left: float
## True in a frame in which input came from the other kind of device.
var wrong_device: bool
## Set when a captured input was refused and capture goes on (rule 8).
var refusal: RebindResult
var result: RebindResult

# src/input/input_actions.gd
## What every other system asks of Input (rule 2). Read from F2 on; the view of this frame.
## Faked in tests by ScriptedInputActions. Signals are emitted in F2 only.
@abstract class_name InputActions extends RefCounted
## open_system_menu went down in Exploring or Watching (Game flow rule 16).
signal system_menu_pressed()
## Rule 18. Every held action was cancelled in this frame's events.
signal focus_lost()
signal focus_regained()
## Rule 18: the active controller left. Every held action was cancelled.
signal controller_lost()
## A pad connected while a loss was outstanding.
signal controller_returned()
## The first meaningful input from any device after controller_lost (Game flow rule 17).
signal input_after_loss()
signal device_changed(device: InputCode.DeviceKind)
signal context_changed(context: StringName)
signal capture_ended(state: CaptureState)
signal bindings_changed()
## This frame's button events in delivery order; out is cleared first.
@abstract func events(out: Array[ActionEvent]) -> void
@abstract func is_down(action: StringName) -> bool
## The stamp of the press that made the action Down; -1.0 when it is not Down.
@abstract func pressed_at(action: StringName) -> float
## Rule 15: a direction of length 0 to 1, shaped; keys and sticks compared, never added.
@abstract func move() -> Vector2
@abstract func look(out: LookValue) -> void
## scroll this frame: notches and pushes, up negative.
@abstract func scroll() -> float
## Characters typed this frame in Text entry, in order.
@abstract func typed_text() -> String
@abstract func active_device() -> InputCode.DeviceKind
## The pad that last produced meaningful input; -1 when none has.
@abstract func active_pad() -> int
@abstract func live_context() -> StringName
@abstract func pointer(out: PointerState) -> void
## Inputs bound to the action on that device: slot 1, slot 2, reserved last. Empty: not bound.
@abstract func bound_inputs(action: StringName, device: InputCode.DeviceKind, out: Array[int]) -> void
## For a key: the key the player's layout prints there (rule 14); KEY_NONE for other inputs.
@abstract func printed_key(code: int) -> Key
@abstract func capture_state(out: CaptureState) -> void
## Meaningful input (rule 9) arrived from any device in this frame.
@abstract func any_meaningful_input() -> bool

# src/input/vibration_requests.gd
## Rule 20. Combat presentation asks; Input applies the player's choice and drops what it cannot do.
@abstract class_name VibrationRequests extends RefCounted
## strength 0 to 1; length in seconds on the interface clock.
@abstract func vibrate(strength: float, length: float) -> void

# src/input/input_host.gd
## The engine edge for what is not an event (principle 9). EngineInputHost is the real one;
## FakeInputHost is in tests/support/fakes/.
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
## The key the layout prints on a physical key; the physical key itself where it cannot be known.
@abstract func printed_key(physical: Key) -> Key
## True when the physical key types a character on the player's layout (rule 7, ruling R55).
@abstract func types_character(physical: Key) -> bool

# src/input/raw_batch.gd
## What InputReader buffered since the last F2, in arrival order.
class_name RawBatch extends RefCounted
enum Note { EVENT = 0, FOCUS_OUT = 1, FOCUS_IN = 2 }
var notes: PackedByteArray = PackedByteArray()
## One per note; null for a focus note.
var events: Array[InputEvent] = []
func reset() -> void

# src/input/input_reader.gd
## The only _input in game code (architecture § 6.9). Buffers; decides nothing.
class_name InputReader extends Node
func setup(logger: Log) -> void
## The engine's path and a stepped test's: appends one event.
func push_event(event: InputEvent) -> void
## The window's focus notification, or a stepped test: appends a focus change.
func push_focus(gained: bool) -> void
## Copies everything buffered into out, in arrival order, and empties the buffer.
func take(out: RawBatch) -> void
func _input(event: InputEvent) -> void          # push_event(event); set_input_as_handled()
func _notification(what: int) -> void           # WM_WINDOW_FOCUS_OUT / _IN -> push_focus

# src/input/action_def.gd: one row of input_actions.json, sealed (ADR-0007 Decision 7 form)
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

# src/input/input_tuning.gd: input_knobs.json, sealed; one var per Tuning Knob
class_name InputTuning extends RefCounted
var dz_inner: float
var dz_outer: float
var curve_exp_move: float
var curve_exp_look: float
var look_sens_stick: float
var look_sens_mouse: float
var trig_press: float
var trig_release: float
var stick_press: float
var stick_release: float
var switch_stick_min: float
var switch_mouse_min: float
var switch_window: float
var nav_repeat_delay: float
var nav_repeat_interval: float
var capture_stick_min: float
var capture_timeout: float
var vibration_strength: float
static func from_row(row: Dictionary) -> InputTuning

# src/input/input_options.gd: the player's input options, handed over by Settings
class_name InputOptions extends RefCounted
var dz_inner_left: float
var dz_inner_right: float
var look_sens_stick: float
var look_sens_mouse: float
var invert_mouse_x: bool
var invert_mouse_y: bool
var invert_stick_x: bool
var invert_stick_y: bool
var vibration_on: bool
var vibration_strength: float
## Ids of held actions the player set to toggle (rule 13).
var toggles: Array[StringName] = []

# src/input/bindings.gd
## The live bindings: defaults from ActionDefs, then the player's rows (rules 5 to 8).
class_name Bindings extends RefCounted
func _init(defs: Array[ActionDef], host: InputHost, logger: Log) -> void
## Applies the player's checked rows over the defaults (Decision 11); fills the actions marked.
func apply_saved(rows: Array[Dictionary], marked: Array[StringName]) -> bool
## The action this input drives in this context, or &"".
func action_for(context: StringName, code: int) -> StringName
func slot(action: StringName, device: InputCode.DeviceKind, index: int, out: Array[int]) -> void
## Rule 7: sets one slot, whole or not at all. codes: one input, a stick, or 2 or 4 buttons.
func set_slot(action: StringName, device: InputCode.DeviceKind, index: int, codes: Array[int], out: RebindResult) -> void
func reset_action(action: StringName) -> void
func reset_device(device: InputCode.DeviceKind) -> void
func reset_all() -> void
## Rows that differ from the defaults, in the saved form (Decision 11).
func saved_rows(out: Array[Dictionary]) -> void

# src/input/input_system.gd
## Input and bindings (system 1). One step, read_input, first in f2_input.
class_name InputSystem extends InputActions
func _init(defs: Array[ActionDef], tuning: InputTuning, options: InputOptions,
    saved: Array[Dictionary], reader: InputReader, host: InputHost, logger: Log) -> void
## The step (f2_input, first): context, pads, buffer, analog, timers, signals (Decision 3).
func read_input(clocks: ClockView) -> void
## Listener of ModeRequests.top_changed, connected with top.context: records the base context.
func on_top_changed(context: StringName) -> void
## Interface foundation's requests; false and a log line when the GDD forbids it. Each takes
## effect at the next read_input.
func begin_text_entry() -> bool
func end_text_entry() -> void
func letter_board_opened() -> void
func letter_board_closed() -> void
func begin_capture(action: StringName, device: InputCode.DeviceKind, slot_index: int) -> bool
func cancel_capture() -> void
## &"" for every action; -1 for both devices.
func reset_bindings(action: StringName, device: int) -> void
## Settings hands every option change here; it applies at the next read_input.
func set_options(options: InputOptions) -> void
func saved_bindings(out: Array[Dictionary]) -> void
## The adapter Combat presentation holds (architecture § 6.2, a second role).
func vibration() -> VibrationRequests
## Disconnects, stops vibration, clears queues (architecture § 6.2).
func teardown() -> void
```

`InputSchema.saved_bindings_spec(actions: Array[ActionDef]) -> FileSpec` builds Decision 11's spec.
`EngineInputHost` implements `InputHost` with `Input` and `DisplayServer`; under the headless
display server (`DisplayServer.get_name() == "headless"`) `printed_key` returns its argument without
calling the engine, because the engine's call prints an error there (probe A) and the test runner
fails a run that prints one (`tests/README.md`, exit 3).

### Implementation Guidelines

1. `InputReader` must be the only script in `src/` with `_input`, `_unhandled_input`,
   `_unhandled_key_input`, `_shortcut_input` or `_gui_input` (CI grep, architecture § 6.9). Its
   `_input` must call `set_input_as_handled()` for every event. App must add it before `WorldLayer`.
2. No code in `src/` may call `InputMap`, `Input.is_action`, `Input.get_vector`, `Input.get_axis`,
   `Input.action_press`, `Input.flush_buffered_events`, `use_accumulated_input`, `Input.parse_input_event`
   or write `mouse_mode` outside `src/input/` (CI grep). `Input` and `DisplayServer` are called only
   from `EngineInputHost`.
3. No code may compare `event.device` with 0 to mean keyboard or mouse; tell the device by class.
4. `read_input` must be registered first in `f2_input`, must not await, and must read time only
   from its `ClockView`. Every stamp in a frame is that frame's `interface_time()`.
5. Readers must copy what they need from an `ActionEvent`; the objects are reused next frame.
6. A reader must treat `ActionEvent.Kind.CANCELLED` as no release: nothing held completes on it.
7. A reader that needs order within a frame must use `order`, not `stamp`.
8. Every number in Decisions 4 to 9 that is not formula 6's 0.001 must come from `InputTuning` or
   `InputOptions`.
9. Tests that step frames (`run_frames`) must feed events with `InputReader.push_event` and
   `push_focus`; tests driven by the engine (`await frames(n)`) may use `Input.parse_input_event`,
   which arrives before the next `_process` (probe A). Unit tests of `InputSystem` use a
   `FakeInputHost` and call `read_input` with a `ClockView` a `ClockWriter` set.
10. The kit must not put an engine `LineEdit` in front of Input for typing: typed characters come
    from `typed_text()` (an ask of ADR-0011, Decision 2's handled events never reach a `LineEdit`).

## Alternatives Considered

### Alternative 1: the engine's `InputMap` with run-time rebinding

- **Description**: the GDD's actions as `InputMap` actions; `Input.is_action_just_pressed`,
  `get_vector` and `InputMap.action_add_event` for rebinding.
- **Pros**: less code; engine dead zones per action; well known.
- **Cons**: "just pressed" is counted in engine frames, so a test stepping `run_frames` sees nothing,
  and a press and release in one frame are not both seen without the legacy flag; no stamp on our
  clock, no order; no contexts, no Waiting, no cancel; two slots per device, clash, swap and
  essential rules all still ours, plus keeping `InputMap` in step; per-action dead zones are not
  radial on the stick; the engine's `ui_*` handling would still need silencing; a global singleton
  in every reader, which principle 8 rules out.
- **Rejection Reason**: it gives none of the rules the GDD needs and costs a second copy of state.

### Alternative 2: polling the engine's key and button state in F2

- **Description**: no event buffer; `read_input` asks `Input.is_physical_key_pressed` and friends for
  every bound input each frame.
- **Pros**: simple; nothing between frames.
- **Cons**: a press and release in one frame are lost (a click, a wheel notch: rule 16 and Edge
  Cases); no arrival order; wheel notches cannot be counted; the engine's key state goes stale on
  focus loss for 16 frames (probe B); tests need the engine's singleton.
- **Rejection Reason**: it breaks rule 16 for the commonest inputs.

### Alternative 3: each system reads `_unhandled_input` itself

- **Description**: Movement, Hero actions and the kit each listen to engine events.
- **Pros**: no central layer.
- **Cons**: events land outside the phase order (architecture principle 1); bindings, contexts and
  the device would be copied into each; one reader per system cannot give "one way to ask".
- **Rejection Reason**: against the frame order and the GDD's rule 2.

## Consequences

### Positive

- One object answers every input question, from F2 on, with one stamp and an order per frame.
- The whole layer runs without engine frames: unit tests with a fake host, stepped integration
  tests through `push_event`, engine-driven tests through `parse_input_event`.
- The engine's GUI cannot act on input behind the game's back, which the kit's focus way needs.
- Rebinding, contexts and the device are data and our code; nothing depends on `InputMap`.

### Negative

- About 1,500 lines of our own code (guessed) for what `InputMap` half does.
- A key held through a focus return on X11 acts as a fresh press after the repeat delay (Decision 7).
- Combat presentation calls `VibrationRequests` from F6, which ADR-0004 does not yet list among F6's
  allowed calls (an ask, below).

### Neutral

- Printed letters come from the display server; where it cannot say, prompts show QWERTY letters
  (Edge Cases allow it).
- Input holds no Deferrer and no `ModeAsker`.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| A platform delivers events inside `_process` (a second flush) | Validation 2 on that platform: an event's `_input` runs while FrameLoop is inside a frame | None needed for correctness: the event waits in the buffer for the next F2; log it once |
| SDL3 applies its own dead zone or a non-zero rest value, or triggers are not 0 to 1 | Validation 19 on a real pad | Our formula 1 still runs; adjust `dz_inner`'s range note; map the trigger range in `EngineInputHost` |
| A returning pad gets a new index, or `pad_button_down` is false right after connect | Validation 20 | "That controller" is already any pad; a held button then fires once on return (logged) |
| On Windows or macOS the click that gives focus does not reach `_input`, or arrives later than the frame after focus-in | Validation 22 | Widen the window to "until the first mouse button release" |
| A key held through a focus return fires as a fresh press | Validation 22 on each platform | Accepted where the OS gives no repeat flag; a note for the Input GDD's owner |
| The printed letter is wrong or missing on some layouts | Validation 18 | QWERTY letters (Edge Cases) |
| ADR-0005 decides injection differently (it was being written) | its Accepted text | Only `_init` and `setup` signatures move; nothing here relies on more than § 6.2 and § 11.2 |
| ADR-0011 picks a focus way with an engine `LineEdit` for text | ADR-0011's decision | Input forwards nothing to engine controls; the field would take `typed_text()` |
| Cost over 0.2 ms with many events (a fast mouse is merged, so unlikely) | Validation 23 | Reuse records (done); trim the per-context lookup |

## GDD Requirements Addressed

| Requirement | GDD rule | How this record satisfies it |
|---|---|---|
| TR-input-001 | input-and-bindings.md 1 | Decision 4: keyboard and mouse and any number of pads, each told by the event's class and the 4.7 ids, never `device == 0` |
| TR-input-002 | input-and-bindings.md 2, 4 | Decisions 1 and 10: systems ask `InputActions` by action name; the actions are rows of `input_actions.json` |
| TR-input-003 | input-and-bindings.md 3, 17 | Decision 6: contexts from `top_changed`, applied at the next `read_input` (a frame boundary), with cancel and Waiting |
| TR-input-004 | input-and-bindings.md 5, 6 | Decision 10: default bindings as data, two slots per device kind and reserved inputs outside them |
| TR-input-005 | input-and-bindings.md 7, 8 | Decision 9: `set_slot`'s rule 7 checks; Capture with `capture_timeout` on the interface clock |
| TR-input-006 | input-and-bindings.md 9, F7 | Decision 4: the active device by formula 7's three knobs, fixed during Capture |
| TR-input-007 | input-and-bindings.md 10 | Decision 12: pointer state and position in window pixels, hidden or shown by device and context; units are ADR-0011's |
| TR-input-008 | input-and-bindings.md 11, F1 to F3 | Decision 5: radial dead zone and curve in our code on raw axes |
| TR-input-009 | input-and-bindings.md 12, F8 | Decision 5: `navigate` repeats by formula 8 on `interface_time`, one fire a frame |
| TR-input-010 | input-and-bindings.md 13 | Decision 5: hold or toggle per held action from `InputOptions.toggles` |
| TR-input-011 | input-and-bindings.md 14 | Decisions 4 and 12: bound by `physical_keycode`; `printed_key` from the display server, QWERTY where unknown |
| TR-input-012 | input-and-bindings.md 15, F6 | Decision 5: `move` of length at most 1, keys and sticks compared; `LookValue` keeps rate and distance apart |
| TR-input-013 | input-and-bindings.md 16 | Decision 3: read every frame, every press and release delivered, stamped with `interface_time()`, to one frame (an amendment the architecture's § 18 gives the GDD's owner) |
| TR-input-014 | input-and-bindings.md 18 | Decisions 7 and 8: `focus_lost`, `focus_regained`, `controller_lost`, `controller_returned`, `input_after_loss`, with every held action cancelled |
| TR-input-015 | input-and-bindings.md 19 | Decision 10: an action is a row (name, contexts, shape, defaults, name key) plus the code that reads it |
| TR-input-016 | input-and-bindings.md 20 | Decision 8: `VibrationRequests.vibrate(strength, length)`, dropped without a pad, a motor or the player's consent, scaled by the player's strength |
| TR-actions-004 | hero-actions.md 7, 8 | Decisions 3 and 6: presses delivered in arrival order with their stamp; Hero actions counts `press_memory` on the world clock in W1 and drops play presses while `world_running()` is false |
| TR-ui-010 | interface-foundation.md 26 to 30 | Decisions 4, 9 and 12: `bound_inputs` (empty means "not bound"), `active_device`, `active_pad` and `printed_key` give the kit what it draws; `device_changed` drives rule 29. Picture families and the prompt row are ADR-0011's |
| TR-feedback-012 | combat-presentation-and-feedback.md 32, 33, F6 | Decision 8 covers the vibration half (rule 33). The view kick (rule 32, formula 6) is not input: it is Combat presentation's and the camera's, outside this record |

## Performance Implications

- **CPU**: `read_input` per frame: a poll of pads (0.1 µs measured with none), one dictionary lookup
  per event, a few vector operations. Guessed well under 0.05 ms with ordinary input; budget 0.2 ms
  (architecture § 17). Not measured on the reference machine.
- **Memory**: the bindings and one reused pool of `ActionEvent`s (a few dozen): negligible.
- **Load Time**: three small JSON files at stage 2, one at stage 4.
- **Network**: none.

## Migration Plan

None: no code exists. The first story builds `InputReader`, `InputCode`, `InputSystem.read_input`
for the Exploring actions with keys and mouse, `InputSchema` with `input_actions.json` and
`input_knobs.json`, `FakeInputHost` and `ScriptedInputActions`, and Validation 1 to 10.

## Validation Criteria

Unit tests (`tests/unit/input/`, no tree, `FakeInputHost`, a `ClockView` set by a `ClockWriter`):

1. Formulas 1 to 8 with the GDD's worked examples (0.4375, 0.289, 0.231 and -0.173, 36 and 4.5, the
   trigger at 0.10, 0.27, 0.20, 0.14, W and D giving length 1, 90 units switching, 8 fires in 1.05 s).
2. A press and its release in one batch give PRESSED then RELEASED with the same stamp and orders
   0 and 1; three wheel notches give three presses and releases; an echo press is not a press.
3. Two slots: the second input pressed while the first is held gives no second press; the action is
   released only when both are up.
4. Rule 17: a context change with `attack` Down gives CANCELLED first in the next frame's events, and
   the trigger still held fires nothing in Menu until released and pressed again; W still held moves.
5. Rule 7: the GDD's examples: E is `use` and `tab_next` (allowed); a clash swaps and names the
   moved action; an empty slot takes it; ruling R54's Backspace and Enter case is refused naming
   `delete`; an essential left unbound is refused; a typing key on `delete` is refused.
6. Capture: timeout after `capture_timeout` with the old binding whole; four buttons up, down, left,
   right applied at once; given up after two, nothing changed; the other device's input sets
   `wrong_device` and does not restart the count.
7. Saved bindings: an unknown action, an unknown input and a slot 3 each drop one row
   (`REFUSE_ROW`) and keep the rest; a file that is not JSON gives the defaults and one "told once";
   an update's new action whose default is taken is left unbound and marked.
8. Vibration: dropped with keys active, with no motor, with the option off; started with
   `strength * vibration_strength`; stopped in the first frame at or after its length.

Integration tests (`tests/integration/input/`):

9. **Cancelled is no release** (ADR-0004 Validation 15): FrameLoop stepped with `run_frames`, real
   Game flow, `InputSystem`, Hero actions; a press of `attack` held; `InputReader.push_focus(false)`;
   that frame's events hold CANCELLED for it, `focus_lost` is heard, no act is released or begun by
   it, and Pause is on top in the next frame.
10. Stepped: events pushed with `push_event` in frame k are in frame k's `events`, stamped with
    frame k's `interface_time()`; nothing arrives without a push.
11. Driven by the engine (`await frames`): `Input.parse_input_event` in one frame gives the event in
    the next frame's F2; a focused engine `Button` under the root is not pressed by Enter (Decision 2).
12. `ModeRequests.top_changed` to a Blocked mode: presses that frame and later are discarded and
    none is replayed when Blocked ends.
13. `input_actions.json`, `input_knobs.json` and `input_options.json` as shipped pass their schema
    with no STOP, REFUSED or CLAMPED entry (ADR-0007 Decision 12).
14. A hold across a long frame: `run_frames(1, 1.0)` between a press and its release measures 1.0 s
    plus the other frames, within one frame.
15. `navigate` held across `run_frames(1, 1.0)` delivers one fire in that frame.
16. The CI greps of Implementation Guidelines 1 to 3 find nothing in `src/`.
17. The name check (architecture § 11.3) passes for every class above.

On a real machine (by hand, recorded in `production/qa/`):

18. A German (QWERTZ) and a French (AZERTY) layout on Windows and Linux: the keys in the W, A, S, D
    positions move the party; on AZERTY the `move` prompts show Z, Q, S, D; on QWERTZ a prompt for
    the Y position shows Z.
19. A real pad (at least one Xbox-style and one PlayStation-style) on Windows and Linux: `pad_name`,
    stick values at rest (expect under `dz_inner`), trigger range 0 to 1, d-pad as buttons.
20. Hot-plug: unplug the active pad while `walk_slowly` is held; `controller_lost`, CANCELLED,
    Pause with the notice; plug it back with a button held: that button does not fire until pressed
    again.
21. Vibration felt on each rule 33 cause; off and strength 0 give none.
22. Focus on Windows, macOS and Linux with a window manager: hold W, Alt-Tab away and back; click
    back into the window: the click fires nothing; record whether W fires again unpressed.
23. Input's step cost on the reference machine under a fast mouse and two pads: under 0.2 ms.

## Related

- Architecture: § 5.2, § 6.5, § 6.9, § 13.4, § 17, § 18 row 1, § 19 rows 3 to 5 (answered here:
  one flush per frame unless `flush_buffered_events` is called; the printed letter from
  `DisplayServer.keyboard_get_label_from_physical`, nothing headless; `use_accumulated_input`
  defaults to true and merges motion within a frame).
- ADR-0004 (Decisions 2, 5, 6, 8; `ClockView`, `ModeRequests`, `TopState`); ADR-0007 (Decisions 1, 4,
  5, 7, 11, 12); ADR-0011 and ADR-0015, which this record enables.
- GDDs: `input-and-bindings.md`, `hero-actions.md` (rules 7, 8, 10), `interface-foundation.md` (rules
  16, 26 to 30, 39, 40, 45), `game-flow.md` (rules 16, 17), `combat-presentation-and-feedback.md`
  (rule 33), `design/accessibility-requirements.md`.
- Spikes: `/tmp/claude-0/s/486740622801/scratchpad/arch/ui-focus-report.md`,
  `/tmp/claude-0/s/486740622801/scratchpad/arch/ui-scale-report.md`.

### Asks of other documents

- **ADR-0004**: list `VibrationRequests.vibrate` among the calls `f6_present` steps may make (it
  changes no play state; Input applies it at once and stops it in F2).
- **ADR-0011**: keep Kit Controls display-only and use no engine `LineEdit` for typing (Decision 2
  handles every event); the pointer from `pointer()` is in window pixels; the kit's F2 step comes
  after `read_input`.
- **Input GDD's owner**: (1) rule 16's "carries its time" read as the frame's interface time, with an
  arrival order (architecture § 18); (2) Edge Cases' "attack first on equal times" applies only where
  arrival order cannot tell them apart, which never happens; (3) a non-active pad's loss cancels an
  action held only by it; (4) pads are ignored while the window is out of focus; (5) a key held through
  a focus return may fire as a fresh press on some platforms.
- **ADR-0005**: `InputSystem` built at stage 6 with `_init(defs, tuning, options, saved, reader,
  host, logger)`; `InputReader.setup(logger)` before `add_child`; `InputActions`, `InputHost` and
  `VibrationRequests` in its table of faked bases (fakes `ScriptedInputActions`, `FakeInputHost`,
  `RecordingVibration`).
- **ADR-0015**: store `user://bindings.json` in Decision 11's form, read it at stage 4 with
  `check_text`, and call `saved_bindings` on `bindings_changed`.

## Review record

Written 2026-12-12; not yet reviewed.
