<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Interface focus spike: the full report, copied from the session's scratch folder so it is kept.
     Paths under /tmp/ in it name that scratch folder, which a reboot clears; the probe
     scripts they point at are kept in this folder or under prototypes/adr-probes/. -->

# UI focus spike: report

This spike feeds ADR-0011 (the interface layer), on architecture § 19 rows 11 and 19.

**Engine and machine.** Godot 4.7.2 stable (official Linux build) ran in a cloud container: 4 shared cores, no GPU, no sound card, no controller, no person.

**How it was run.** The tests ran two ways:
- **Headless.**
- **Under Xvfb.** This used the X11 display server, OpenGL 3 on llvmpipe, and a private D-Bus session with the AT-SPI bus (at-spi2-core, installed for this spike).

**How the reader side was measured.**
- AccessKit publishes to AT-SPI on Linux, and AT-SPI is what Orca reads.
- `atspi_watch.py` (pyatspi, Python 3.12) recorded each focus event and each element's name, role and states.
- The accessibility bus was marked enabled with a screen reader running, as Orca does when it starts. The Godot window got X input focus from `xdotool`, because no window manager was running.
- No real screen reader was used, and nothing was heard.

**Prototype.** The prototype is in `prototypes/ui-focus-spike/`. Run `./run_all.sh <logdir>` there. The logs behind this report are in `/tmp/claude-0/s/486740622801/scratchpad/spikes/ui-focus-spike/final/`.

**How events were made.** Unless a row says otherwise, events were synthetic, made with `Viewport.push_input`. Where `Input.parse_input_event`, `Input.warp_mouse` or real X events (from `xdotool`) were used, the row says so.

## Answers

### Q1. What did 4.6 split?

**There is still one engine focus owner.** `Viewport.gui_get_focus_owner()` names one control, as before. Two things are kept apart from that owner:

1. **Shown focus is apart from held focus.** Focus taken by a pointer event is *hidden*:
   - The control has focus (`has_focus()` is true), but its focus box is not drawn, and `has_focus(true)` is false.
   - `grab_focus(true)` hides focus the same way when called from code.
   - The project setting `gui/common/show_focus_state_on_pointer_event` (Never / Text Input Controls / Always; default 1, Text Input Controls) decides when pointer focus is shown.
   - The next key or button press that moves focus shows it again.
2. **Hover is a state of its own.** Hover is not focus. It has its own style (`hover`) and its own query (`BaseButton.is_hovered()`).

**What one click did** (MEASURED under X11). The keys had focus on button A, then the mouse clicked button B:
- **On press**, the one owner moved to B. Signals: `A.focus_exited`, then `B.focus_entered`.
- **On release**, `B.pressed` fired.
- **After the click**, B had focus, but it was hidden. A had no focus. The pixels drawn:
  - A's focus box: 0 pixels.
  - B's focus box: 0 pixels.
  - B's hover fill: drawn.
- **After the pointer left**, no mark of focus was on screen at all. The Interface GDD's rule 11 asks for the opposite.
- **With the setting at Always (2)**, B's focus box was drawn after the click (1,936 pixels). With Always, `grab_focus(true)` was also shown.
- **One Down press** after the click moved focus to C and showed it.

**Other engine behaviour measured (MEASURED, headless and X11):**
- With no focus owner, Down, Up, Tab and the D-pad did nothing.
- Tab and the arrows skip `FOCUS_CLICK`, `FOCUS_NONE` and `FOCUS_ACCESSIBILITY` controls while no screen reader is active.
- A click gives focus to a `FOCUS_CLICK` control, but not to `FOCUS_ACCESSIBILITY` or `FOCUS_NONE` controls.
- `grab_focus()` on a `FOCUS_ACCESSIBILITY` control with no screen reader active fails, with the warning "This control can grab focus only when screen reader is active".
- A disabled `Button` keeps focus, can be given focus, and is reached by the arrows.
- Hiding or freeing the focused control leaves **no** focus owner (null). The engine does not move focus to a neighbour.
- Window focus:
  - Sending the window and application focus-out notifications to the tree by hand did nothing to focus.
  - In a real X11 focus change to a second window of the same application (`xdotool`), `root.has_focus()` became false. The focus owner and its shown focus survived both the loss and the return. `WM_WINDOW_FOCUS_OUT` and `_IN` arrived. `APPLICATION_FOCUS_OUT` did not, because the other window belonged to the same application.
  - A switch to another application was not measured.
- `gui_focus_changed` fires on every change of owner.

### Q2. The three ways

- **Way (b) is my pick.**
- Way (a) works only with the engine's `ui_*` handling silenced. Its pointer half cannot be tested headless.
- Way (c) is (b) plus a `LineEdit` whose own focus rules fight ours.

Details are in the tables below.

### Q3. Our own pointer

**Hover follows synthetic events** (MEASURED under X11). All of these updated `gui_get_hovered_control()` and fired `mouse_entered` / `mouse_exited`, with the system cursor hidden (`MOUSE_MODE_HIDDEN` and `CONFINED_HIDDEN`):
- synthetic `InputEventMouseMotion` (`Input.parse_input_event` or `Viewport.push_input`);
- `Input.warp_mouse`;
- `Viewport.warp_mouse`.

So we do not have to hit-test for hover, but this works only with a display.

**Headless** (`FEATURE_MOUSE` false), the GUI ignored every synthetic mouse path: no hover, no click focus, no `pressed`. Setting `Input.mouse_mode` had no effect there (it read back 0).

**Under `MOUSE_MODE_CAPTURED`:**
- `warp_mouse` was ignored: the pointer stayed at the window centre.
- Synthetic motion still moved hover. So in the Looking state, hover cannot be relied on to be off, and kit pieces must ignore the mouse.

**A stick moving our pointer** made the engine hover follow, both by synthetic motion and by `warp_mouse`. Our own hit-test found the same piece.

**`mouse_filter`** (MEASURED):
- An `IGNORE` control gets no hover and no `mouse_entered`.
- A `STOP` pointer picture on top takes the hover itself.
- An `IGNORE` pointer picture does not take the hover.
- `mouse_entered` now has "self" variants (`NOTIFICATION_MOUSE_ENTER_SELF`, 60). The plain signal fires per control: outside to child gave `Child.enter`; child to the parent's empty area gave `Child.exit, Parent.enter`.

**The "4.7 changes to mouse capture"** are NOT SOURCEABLE. The reference names none, and the doctool lists no new member. Only the behaviour above was measured.

### Q4. Accessibility API in 4.7.2

The full list is in the API section below.

**Focus modes:**
- `FOCUS_NONE` (0)
- `FOCUS_CLICK` (1)
- `FOCUS_ALL` (2)
- `FOCUS_ACCESSIBILITY` (3). It takes focus only while a screen reader is active, and then Tab reaches it and Enter presses it.

**When accessibility runs:**
- Under `--headless` there is no accessibility at all (`is_supported` false).
- Under X11 it is supported, but in Auto mode it is enabled only when a screen reader is running.
- `NOTIFICATION_ACCESSIBILITY_UPDATE` reaches a script's `_notification` only once the AT-SPI bus says a reader is enabled.
- Setting the accessibility focus by hand outside that notification raises "Accessibility updates are only allowed inside the NOTIFICATION_ACCESSIBILITY_UPDATE notification".

### Q5. How a reader learns OUR focus

**The reader follows the engine focus owner, hidden or shown, and nothing else that was tried.**

| Way | AT-SPI focus events on pieces, for our 9 (10 for c) focus moves | Same order as ours |
|---|---|---|
| a (engine focus) | 9 | yes |
| b, no link | 0 (focus stayed on the `Main` section) | no |
| b, "mirror" (pieces `FOCUS_ACCESSIBILITY`; our `set_focus` calls `grab_focus(true)`) | 9 | yes |
| b, "override" (screen root overrides `_get_focused_accessibility_element()`) | 0; the override was never called | no |
| b, "server" (root calls `AccessibilityServer.update_set_focus(piece)` inside its own update; 9 calls) | 0 | no |
| c, mirror (pieces mirrored, `LineEdit` real) | 10 (the field as role "entry") | yes |

Source: MEASURED, `final/q5_*.log`. Name, role (push button, check box, list item, entry), the checked state and the description all reached AT-SPI from our `NOTIFICATION_ACCESSIBILITY_UPDATE`.

### Q6. The manual check

Below, with a runnable scene: `godot --path . -- --suite=demo --way=a|b|c --acc=mirror`.

## Table

| # | Question | Answer | Status | How |
|---|---|---|---|---|
| 1a | What 4.6 split | One owner. Pointer focus is held but hidden. Hover is separate. Setting `show_focus_state_on_pointer_event` | MEASURED | `q1` under X11: owner, `has_focus(true)`, signals, and focus-box pixels for settings 0, 1 and 2 |
| 1b | Click while the keys focus another | The owner moves on press, hidden. No second owner. The old box is gone. Only hover is drawn | MEASURED | `q1`, `shots/crop_q1_*` |
| 1c | Hide or free the focused control | The owner becomes null. The engine picks no successor | MEASURED | `q1` extras; `q2.a` steps 17 and 18 |
| 1d | Real window focus loss and return | The owner and its shown focus survive. `root.has_focus()` false while out | MEASURED (same-application window, no WM) | `win` with `xdotool` |
| 2a | Exactly one focus mark in all 27 steps | a: yes when silenced. b: yes always. c: yes when silenced by "handled" | MEASURED | `q2`, X11 and headless |
| 2b | Engine `ui_*` behind our back | a: each key or D-pad press moved focus twice; Tab moved it. b without mirror: none. b or c with mirror: the reader's focus drifted from ours in 10 to 11 steps and left the modal | MEASURED | `q2 --silence=none` |
| 2c | Ways to silence `ui_*` | "handled" in `_input`: works for all three. Erasing all `ui_*` in InputMap: works for a and b, but breaks Backspace in the `LineEdit`, so `ui_text_*` must stay. `gui_disable_input`: stops `_input` as well, so it is unusable | MEASURED | `q2 --silence=` |
| 2d | Modal traps focus | a: only with `focus_behavior_recursive` and `mouse_behavior_recursive` set to DISABLED on the screen beneath (we must set them). b and c: by construction (the layer list) | MEASURED | `q2` steps 12 to 16 |
| 2e | Hidden, freed, unavailable | a: the engine drops focus, and our repair code is needed. b and c: our repair. Unavailable keeps focus in all ways | MEASURED | `q2` steps 17 to 19 |
| 2f | Headless testability | a: 16 of 54 checks fail headless (every pointer step). b: 54 of 54. c: 57 of 57 | MEASURED | `q2_*_handled_headless` |
| 2g | Code cost (non-comment lines) | Shared 80. a 78. b 107 (+6 for mirror). c b + 58 | MEASURED (line count) | `grep -v` count |
| 2h | Time per focus move | a 1.73 µs median (worst 1.80). b 5.11 µs (worst 5.91). b's hit-test 2.71 µs (worst 2.77). 5 runs of 2,000 each, 17 pieces. Cloud core, for comparison only | MEASURED | `cost` |
| 3a | Hover from synthetic motion or `warp_mouse` with the cursor hidden | Yes under X11. No headless | MEASURED | `q3`, `mprobe` |
| 3b | Captured mode | Warp ignored. Synthetic motion still hovers | MEASURED | `q3` |
| 3c | `mouse_filter` | `IGNORE`: no hover. A `STOP` overlay eats hover | MEASURED | `q3` |
| 3d | 4.7 mouse-capture changes | None found in the reference or the doctool | NOT SOURCEABLE | |
| 4a | Accessibility API list | See the API section | MEASURED (doctool XML of 4.7.2) | |
| 4b | `FOCUS_ACCESSIBILITY` | Focus only with a reader active. Then Tab reaches it, Enter presses it, `grab_focus(true)` hides it | MEASURED | `q4` |
| 4c | Accessibility tree built | Not headless. X11: only when a reader is signalled, or with `--accessibility always` plus the bus enabled | MEASURED | `q4` |
| 5a | Reader learns our focus, way a | Yes, 9 of 9 | MEASURED (AT-SPI) | `q5_a_none` |
| 5b | Way b | Only by mirror, 9 of 9. Override and server: 0 | MEASURED (AT-SPI) | `q5_b_*` |
| 5c | Way c | Mirror for pieces, engine focus for the field, 10 of 10 | MEASURED (AT-SPI) | `q5_c_mirror` |
| 5d | Unavailable state reaches the reader | Description text: yes. The disabled state: not seen, even for the engine's own disabled `Button` | MEASURED, not conclusive (the client cache was stale for late-added nodes) | `q4` tree dump |
| 5e | What a reader actually says | Not measured | NOT MEASURED | needs Narrator, NVDA or Orca and ears |
| 5f | Windows (UI Automation) path | Not measured | NOT MEASURED | needs Windows |
| 6 | Manual check | Below | INFERRED (smoke-run here with real X events and AT-SPI) | `demo_smoke.sh`, `shots/demo_b_mirror.png` |

## Findings tables

### Q1. One click while the keys focus another (default setting 1)

| Step | Owner | A shown | B shown | B hovered | Signals |
|---|---|---|---|---|---|
| keys on A | A | yes (1,936 px box) | no | no | A.focus_entered |
| pointer over B | A | yes | no | yes | B.mouse_entered |
| press on B | B | no | **no (hidden)** | yes | A.focus_exited, B.focus_entered |
| release on B | B | no (0 px) | no (0 px) | yes (hover fill) | B.pressed |
| pointer away, then Down | C | | C yes (1,936 px) | | B.mouse_exited, B.focus_exited, C.focus_entered |

- Setting 0 behaved the same for buttons.
- With setting 2, B was shown after the click (1,936 px).

### Q2. The scripted session (27 steps, all ways)

The steps:
1. Start.
2. Key down.
3. D-pad down.
4. Stick down onto an unavailable piece.
5. Confirm on it (refused).
6. Key right.
7. The pointer moves onto Key 3.
8. Click Key 1.
9. The pointer moves to nothing.
10. Tab.
11. Key down.
12. The modal opens.
13. Five keys inside the modal.
14. The pointer moves over a base piece under the modal.
15. A click on a base piece outside the modal.
16. Esc. Then a click on Key 1 again.
17. The focused piece is hidden.
18. The focused piece is freed.
19. The focused piece is made unavailable.
20. Window focus out (notification).
21. Window focus in (notification).
22. The pointer moves onto the text field.
23. Confirm.
24. Type "abcd", Backspace, Down.
25. Confirm.
26. Click elsewhere.

Each step checks:
- exactly one focus mark (our hand, plus any engine focus box drawn);
- the expected focus;
- in mirror mode, that the engine focus (the reader's) equals ours.

| Run | Pass / checks | Notes |
|---|---|---|
| a, handled, X11 | 54/54 | |
| a, none, X11 | 46/54 | Engine `ui_down` plus ours: two steps per press. Tab moved focus. Enter acted on the wrong piece after the drift |
| a, inputmap, X11 | 54/54 | |
| a, gui_off, X11 | 30/54 | No input reached `_input` at all |
| a, handled, headless | 38/54 | Every pointer step fails: the GUI ignores the mouse headless |
| b, handled / none / inputmap, X11 | 54/54 each | Nothing in the engine has focus, so there is nothing to silence |
| b, gui_off, X11 | 30/54 | |
| b, handled, headless | 54/54 | |
| c, handled, X11 and headless | 57/57 | |
| c, none, X11 | 56/57 | The `LineEdit` took the confirm Enter as submit and stopped editing |
| c, inputmap, X11 | 56/57 | Backspace did nothing: `ui_text_backspace` was erased |
| b, mirror, reader active: none / handled / inputmap | 71/81, 81/81, 81/81 | Unsilenced, the reader's focus left ours in 10 steps and escaped the modal to a base row |
| c, mirror, reader active: none / handled / inputmap | 73/84, 84/84, 83/84 | |

Two more facts, both MEASURED:
- A `LineEdit` started editing (`editing_toggled(true)`) as soon as the mirror gave it hidden engine focus. Way (c) must call `unedit()` straight after.
- After `edit()`, the `LineEdit`'s focus is "shown" (setting 1, text input), so its theme `focus` box must be `StyleBoxEmpty`, or a second mark appears.

### Q2. What each way costs

| | (a) engine focus | (b) FocusOwner | (c) mix |
|---|---|---|---|
| Lines (beyond 80 shared) | 78 | 107, +6 for mirror | b + 58 |
| One mark always drawn | We draw it on `focus_entered`/`focus_exited`. The engine's own box would hide pointer focus unless setting 2 | Ours by construction | Ours, plus `StyleBoxEmpty` on the field |
| `ui_*` must be silenced | Yes | Only with mirror | Yes, by "handled" (not by erasing `ui_text_*`) |
| Modal trap | Must set recursive focus and mouse behaviour to DISABLED beneath | By construction | By construction |
| Successor on hide or free | Our code (the engine leaves null) | Our code | Our code |
| `pointer_wake` (rule 13) | Not done by the engine: hover grabs at once; more code needed | Done (8 lines) | Done |
| Pointer moved by stick | Engine hover follows synthetic motion or warp | Our hit-test | Our hit-test |
| Headless tests of pointer rules | No | Yes | Yes |
| Reader | Native | Mirror: needs `FOCUS_ACCESSIBILITY` and silencing | Mirror plus `unedit` guard |
| Fits § 6.9 (display-only Controls, all acts through Input in F2) | No: `mouse_filter` STOP and `focus_mode` ALL needed | Yes | Yes except the field |

### Q5. The reader's view of the kit (AT-SPI tree, way a)

- **Pieces in the tree.** Every visible piece appeared under the window frame, flat: plates were not shown. Each had its name, its role from our update (push button, check box, list item, entry), and "focusable" when the mode allowed focus. In mirror mode the pieces are `FOCUS_ACCESSIBILITY` and still read as focusable.
- **The toggle** read "checkable, checked" after it was clicked.
- **The unavailable piece** read "enabled, sensitive" and carried our description "Unavailable: Quit cannot be used now".
- **Not in the tree:** the hidden modal's pieces, until they were shown.

## The accessibility API in 4.7.2 (from the doctool XML)

### Control

- Members:
  - `accessibility_name`
  - `accessibility_description`
  - `accessibility_live` (`AccessibilityServer.AccessibilityLiveMode`: OFF, POLITE, ASSERTIVE)
  - `accessibility_controls_nodes`
  - `accessibility_described_by_nodes`
  - `accessibility_flow_to_nodes`
  - `accessibility_labeled_by_nodes`
- Virtual methods:
  - `_accessibility_get_contextual_info()`
  - `_get_accessibility_container_name(node)`
- Methods:
  - `accessibility_drag()`
  - `accessibility_drop()`
- Focus:
  - `focus_mode` (NONE, CLICK, ALL, ACCESSIBILITY)
  - `focus_behavior_recursive` (INHERITED, DISABLED, ENABLED)
  - `mouse_behavior_recursive`
  - `focus_neighbor_*`, `focus_next`, `focus_previous`
  - `grab_focus(hide_focus=false)`
  - `has_focus(ignore_hidden_focus=false)`
  - `release_focus()`
  - `grab_click_focus()`
  - `find_next_valid_focus()`, `find_prev_valid_focus()`
  - `find_valid_focus_neighbor(side)`
  - `get_focus_mode_with_override()`
  - `get_mouse_filter_with_override()`
- Signals:
  - `focus_entered`, `focus_exited`
  - `mouse_entered`, `mouse_exited`
- Notifications:
  - `FOCUS_ENTER` (43), `FOCUS_EXIT` (44)
  - `MOUSE_ENTER` (41), `MOUSE_EXIT` (42)
  - `MOUSE_ENTER_SELF` (60), `MOUSE_EXIT_SELF` (61)

### Node

- `get_accessibility_element()`
- `queue_accessibility_update()`
- `_get_focused_accessibility_element()` (virtual)
- `_get_accessibility_configuration_warnings()` (virtual)
- `NOTIFICATION_ACCESSIBILITY_UPDATE` (3000), `NOTIFICATION_ACCESSIBILITY_INVALIDATE` (3001)

### Viewport

- `gui_get_focus_owner()`
- `gui_release_focus()`
- `gui_get_hovered_control()`
- `gui_focus_changed` signal
- `gui_disable_input`
- `push_input`, `warp_mouse`, `notify_mouse_entered`

### Window and SceneTree

- Window: `accessibility_name`, `accessibility_description`
- SceneTree: `is_accessibility_supported()`, `is_accessibility_enabled()`

### DisplayServer

- `FEATURE_ACCESSIBILITY_SCREEN_READER` (34)
- `accessibility_screen_reader_active()` (int: -1 unknown, 0, 1)
- `accessibility_should_increase_contrast()`
- `accessibility_should_reduce_animation()`
- `accessibility_should_reduce_transparency()`
- About 75 `accessibility_*` element calls, mirrored on the new `AccessibilityServer` singleton:
  - `create_element`, `update_set_role`, `update_set_name`, `update_set_value`, `update_set_checked`
  - `update_set_flag` (FLAG_DISABLED, FLAG_HIDDEN, FLAG_MODAL, and others)
  - `update_set_focus`, `update_add_action`
  - `update_set_list_item_index`, `update_set_list_item_count`
  - `update_set_live`, `update_set_description`
- `AccessibilityRole` has 48 values.

### Project settings and command line

- `accessibility/general/accessibility_support` (Auto (when a screen reader is running), Always Active, Disabled)
- `accessibility/general/accessibility_driver` (accesskit, dummy)
- `accessibility/general/updates_per_second` (60)
- `gui/common/show_focus_state_on_pointer_event`
- `input/ui_focus_mode` (Ctrl+M; no effect seen on the Tab walk, its purpose was not found)
- Command line: `--accessibility auto|always|disabled`, `--accessibility-driver`

### Theme items

`focus` (Button, LineEdit, Label, ItemList, Tree and others), `font_focus_color`, `icon_focus_color`, `hover*`.

## Q5. The code each way needs

**Way (a).** No extra code. Give each piece a role, name, value and state in `NOTIFICATION_ACCESSIBILITY_UPDATE`. That is the same code for every way, as in `piece.gd`:

```gdscript
func _notification(what: int) -> void:
	if what == NOTIFICATION_ACCESSIBILITY_UPDATE:
		var e := get_accessibility_element()
		AccessibilityServer.update_set_role(e, AccessibilityServer.ROLE_CHECK_BOX)
		AccessibilityServer.update_set_checked(e, checked)
		AccessibilityServer.update_set_name(e, words)       # from a text key
		if unavailable:
			AccessibilityServer.update_set_description(e, reason)
```

Call `queue_accessibility_update()` whenever any of these change.

**Way (b), mirror.**
- At build time: kit pieces get `focus_mode = FOCUS_ACCESSIBILITY` and keep `mouse_filter = IGNORE`.
- In `FocusOwner.set_focus`, after drawing the hand:

```gdscript
if get_tree().is_accessibility_enabled():
	piece.grab_focus(true)   # hidden engine focus: the reader follows it, nothing is drawn
```

- The InputReader must mark every key and joypad event it reads as handled in `_input`. Without that, `ui_*` moves the engine focus away from ours: Tab and the arrows reach `FOCUS_ACCESSIBILITY` controls while a reader is active, and Enter presses a focused `Button`.
- With no reader active, nothing changes: the pieces then take no engine focus at all.

**Way (c).** Mirror as in (b). The field is `FOCUS_CLICK` with a `StyleBoxEmpty` focus box. When our focus lands on the field without typing, call `field.unedit()`. When typing ends, call `unedit()`, and keep engine focus while a reader is active.

**Tried and failed** (MEASURED):
- Overriding `_get_focused_accessibility_element()` on the screen root Control: never called.
- `AccessibilityServer.update_set_focus(piece_element)` inside the root's own update: the reader saw no change.
- The same call outside an update notification: refused with an error.

## Q6. Manual check on a real machine

Scene: copy `prototypes/ui-focus-spike/` out of the repository, then run:

```
godot --path . -- --suite=demo --way=b --acc=mirror
```

Repeat with `--way=a` and `--way=c`. The status line at the bottom shows the way, whether a screen reader is active, and our focus.

**Keys:**
- Arrows, D-pad or left stick move the focus.
- Enter or A acts. Esc or B backs out.
- M opens the notice "Leave without saving?" (Keep / Discard).
- H hides the focused piece.
- U makes the focused piece unavailable, or available again.

**Start the reader first:**
- Windows 10/11: Narrator (Ctrl+Win+Enter), or NVDA 2024.x or later.
- Linux: Orca (`orca`, or Super+Alt+S on GNOME).

Then start the scene and click into its window once.

| Step | Do | The reader should say (wording varies by reader) | A failure sounds like |
|---|---|---|---|
| 1 | Start the scene, give the window focus | The window title "ui-focus-spike", then "New journey, button" | Only the title, or "Main", or nothing: focus is not reported (this is way b without mirror) |
| 2 | Down | "Load, button" | Silence, or a different piece than the one with the yellow hand |
| 3 | Down | "Sound, check box, not checked" | No "check box": the role is not given |
| 4 | Enter | "checked" (or "Sound, check box, checked") | Nothing: the state change is not announced |
| 5 | Down | "Quit, button, Unavailable: Quit cannot be used now". It may also say "unavailable" or "dimmed" | Only "Quit, button": the description is lost. If the reader never says "unavailable", note it: the disabled flag is unproven (5d) |
| 6 | Tab, then Shift+Tab | Nothing new: the hand does not move and the reader stays on Quit | The reader names another piece: the engine's `ui_focus_next` moved focus behind our back |
| 7 | Move the mouse onto "Key 3" (more than a few pixels) | "Key 3, button" | Silence, or the hand moves but the reader does not |
| 8 | M | "Keep, button". Some readers first say the panel's name, "Leave without saving?" | The reader stays on Key 3 |
| 9 | Right, then Down, Tab, Up | "Discard, button", then nothing more | A base piece is named (Row 3, Key 2, and so on): focus escaped the notice |
| 10 | Esc | "Key 3, button" again | Nothing, or "Main" |
| 11 | H | The reader names the next piece, "Key 4, button" | Silence, or the hidden piece is still named |
| 12 | Way c only: move to "Name", press Enter, type "ab", press Enter | "Name, edit" (or "entry", or "text"); then the letters typed; then nothing new | Typing starts on arrival without Enter, or Enter does not end typing |
| 13 | Alt+Tab away and back | The reader names the window, then the same piece as before | A different piece, or none |

**Pass:**
- The reader names the piece under the yellow hand after every step, and never another piece.
- There is only ever one yellow hand on screen.

**Record:** for each step, what was said, the reader and its version, and the operating system.

## Not measured

- **What a real screen reader says.** AT-SPI events are the input to Orca, and they were measured. Speech, and Orca's own filtering, were not.
- **Windows UI Automation.** AccessKit's Windows adapter, Narrator and NVDA were not measured.
- **A real controller.** Only synthetic joypad events were used; the SDL3 path was not exercised.
- **A window manager**, and focus moving to another application.
- **The disabled state as AT-SPI reports it.** pyatspi's cache was stale for nodes added after its first read, so this is not settled.
- **Speed on a reference machine.** Timings are relative only.

## What ADR-0011 should decide

### 1. Take way (b), with the reader linked by mirror

Why:
- **It keeps § 6.9 as written.** Kit Controls stay display-only, and every act comes through Input in F2.
- **It is the only way whose pointer rules pass headless**, so the kit's focus rules can be unit-tested in CI.
- **It draws exactly one mark by construction.**
- **It traps a modal by construction.**
- **The screen reader learns our focus.** Mirror gave the reader every focus move in order, with name, role and state.

What it costs:
- About 110 lines for `FocusOwner`, plus the shared search (formula 4) and the successor rule (rule 15). Way (a) needs those too.

What it risks:
- The mirror depends on the engine focus owner. If any engine `ui_*` handling reaches the GUI, the reader drifts from what is drawn (measured: 10 of 27 steps). So the silencing is a rule, not an option.
- The reader-side wording is unproven until the manual check is run.

Reject way (a):
- The engine hides pointer focus by default.
- It does not trap a modal by itself.
- It leaves focus null on hide or free.
- It needs STOP and ALL on every piece, against § 6.9.
- Its pointer behaviour cannot be tested headless.

Way (c) is (b) plus one exception, the text field. Take it only for the text field, with the guards below.

### 2. The rules for a kit control

- **Focus mode:** `focus_mode = FOCUS_ACCESSIBILITY` on every piece that takes focus. It takes engine focus only while a screen reader is active, otherwise none.
- **Every other Control in the kit** (plates, labels, pictures, the pointer picture): `FOCUS_NONE`.
- **Mouse filter:** `mouse_filter = MOUSE_FILTER_IGNORE` on every kit Control, the pointer picture included. A STOP overlay eats hover (MEASURED).
- **Signals:** none of `pressed`, `gui_input`, `mouse_entered`, `focus_entered` or `toggled` is connected.
- **Our focus:** `FocusOwner` is the only writer of focus. It draws the brass hand, and when `is_accessibility_enabled()` it calls `grab_focus(true)` on the piece. Nothing else calls `grab_focus`.
- **Pointer:** hover and click are found by our own hit-test over the open layer's pieces, from the pointer position Input gives. A stick-moved pointer uses the same path.
- **Silencing:** InputReader marks every key and joypad event it reads as handled in `_input` (`set_input_as_handled`). The exception is typing keys while Text entry is live. Do not erase `ui_text_*` from InputMap; doing so breaks `LineEdit` editing. Do not use `gui_disable_input`; it also stops `_input`.
- **Accessibility update:** each piece answers `NOTIFICATION_ACCESSIBILITY_UPDATE` with role, name (from a text key), value or checked state, and a description carrying the reason when unavailable. It calls `queue_accessibility_update()` on every change.
- **The text field** (way c's exception): `FOCUS_CLICK`, `mouse_filter` STOP, theme `focus` set to `StyleBoxEmpty`, `edit()`/`unedit()` driven only by our typing state, and `unedit()` called if the mirror's `grab_focus` starts editing.
- **Project setting:** `gui/common/show_focus_state_on_pointer_event` set explicitly, to Never (0) under way (b). The setting does not matter while our pieces draw their own mark, but it keeps the field's box rule simple.
- **Window focus:** loss and return need no focus handling. The owner survives (MEASURED, same-application window). Input's release-on-focus-loss rule stays as § 6.9 has it.

### 3. Fix § 1 and § 13 of the architecture

- Correct "AccessKit follows engine focus" in § 1's UI row: it follows the engine focus owner, hidden or shown.
- Name `FOCUS_ACCESSIBILITY` and the mirror in § 13's `Focus` contract.

## Still open

- **Row 19 is answered for AT-SPI (Linux) only.** The Windows path and real speech need the manual check above, run by the owner of system 42 or a tester.
- **Whether "unavailable" reaches a reader as a state** or only as the description (5d). Settle it in the manual check, step 5.
- **The Input GDD hides the pointer whenever a controller is active** (its rule 10). The brief asked about a pointer moved by the stick: that works, but the design does not use it today.
- **`input/ui_focus_mode` (Ctrl+M) has no known purpose.** The way (b) InputReader marks it handled like every other key.
- **Row 12 (fractional `ui_scale`) was not part of this spike.**
