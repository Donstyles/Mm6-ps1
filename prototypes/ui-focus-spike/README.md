<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# UI focus spike

A throwaway engine spike (Godot 4.7.2, GDScript). It is not for production, and nothing in it is to be moved into the game. Nothing outside this folder refers to it. The `.gdignore` file stops the game project from importing it.

## What it asked

It feeds ADR-0011 (the interface layer), architecture § 19 rows 11 and 19. The questions:

1. What did 4.6 split in focus? What does the engine do when the mouse clicks one control while the keyboard focus is on another?
2. Build a small kit (8 pieces in two plates, a 5-row list, a text field, a modal notice) three ways and compare them:
   (a) the engine's focus is the one focus;
   (b) pieces take no engine focus and a `FocusOwner` of ours holds it;
   (c) like (b), with engine focus only for a `LineEdit` while the player types.
3. Our own pointer: does Control hover follow synthetic motion and `warp_mouse`? What part does `mouse_filter` play? What do the mouse modes do?
4. The accessibility API in 4.7.2, and the focus modes.
5. For each way, how a screen reader learns OUR focus: its name, role, value and state.
6. A manual check for a real machine, and a scene to run it.

## How to run

You need `godot` 4.7.2 on the PATH. Everything runs from this folder, always under `timeout`. A copy run from the repository must first be copied out of it, because `.gdignore` hides it from the editor, and Godot writes `.godot/` beside it.

```
./run_all.sh /path/to/logdir      # every suite, about 6 minutes; one log per run
timeout 120 godot --headless --path . --quit-after 3000 -- --suite=q2 --way=b --silence=handled
timeout 150 ./xrun.sh --quit-after 3000 -- --suite=q2 --way=a        # under Xvfb (mouse needs a display)
timeout 150 ./xrun_acc.sh 18 --quit-after 100000 -- --suite=q5 --way=b --acc=mirror --hold=9
```

- Suites (`--suite=`): `q1` (the engine's focus split), `win` (a real X11 window focus loss), `q2` (the three ways), `q3` (pointer), `q4` (accessibility state), `q5` (what AT-SPI is told), `cost`, and `demo` (the manual-check scene).
- `--way=a|b|c`
- `--silence=handled|none|inputmap|gui_off`: how the engine's `ui_*` handling is kept quiet.
- `--acc=none|mirror|override|server`: how way (b) or (c) tells the reader.
- `xrun.sh` runs Godot under `xvfb-run` with a D-Bus session and the AT-SPI bus.
- `xrun_acc.sh` starts its own Xvfb, marks the accessibility bus as enabled with a screen reader running (what Orca does), starts `atspi_watch.py`, and gives the window X focus with `xdotool`. `atspi_watch.py` needs `/usr/bin/python3.12` with `pyatspi`.
- `demo_smoke.sh` drives the demo scene with real X key and mouse events.
- Extra tools installed in the cloud container: `at-spi2-core`, `python3-pyatspi`, `xdotool`.
- Output lines begin `PASS|`, `FAIL|`, `OBS|`, `STEP|` (our focus) and `ATSPI|` (what the reader was told). Each suite ends with a `TOTAL|` line.

### The manual-check scene

```
godot --path . -- --suite=demo --way=b --acc=mirror     # or --way=a, or --way=c
```

- Arrows, D-pad or stick move the focus. Enter or A acts. Esc or B backs out.
- M opens the notice. H hides the focused piece. U makes it unavailable, or available again.
- The hidden system cursor is replaced by the game's own pointer.
- The full steps for Narrator, NVDA and Orca are in the spike report (question 6).

## Files

- `piece.gd`: a kit piece. It draws its own brass hand and gives the reader its role, name, checked state and description.
- `kit_screen.gd`: builds the screen.
- `focus_way.gd`: shared by the three ways (formula 4 nearest piece, rule 15 successor).
- `way_a.gd`, `focus_owner.gd` (way b), `way_c.gd`: the three ways.
- `reader.gd`: a stand-in for the game's InputReader.
- `acc_root.gd`: the override and server attempts.
- `q1_split.gd` to `q5_reader.gd`: the test suites. `demo.gd` is the manual-check scene.
- `notif_watch.gd`: records window and application focus notifications.
- `probe.gd`, `mprobe.gd` and `mprobe.tscn`: first probes.
- `shots/`: three pictures.
  - `crop_q1_s1_1_keys_on_A.png`: keyboard focus on A, drawn.
  - `crop_q1_s1_4_clicked_B.png`: after a click on B. B has focus, no focus box is drawn anywhere, and only hover shows.
  - `demo_b_mirror.png`: way (b) with one brass hand and the game's pointer.

## What it measured (details in `REPORT.md`, in this folder)

- **There is still only one engine focus owner.** The split is that focus taken by a click is *hidden*: it is not drawn, and `has_focus(true)` is false. The setting `gui/common/show_focus_state_on_pointer_event` (Never, Text Input Controls, Always; default Text Input Controls) decides this.
- **Hover is a separate state with its own style.** After a click, nothing marks the focus at all.
- **Way (a)** passes the scenario only when the engine's `ui_*` handling is silenced. Without that, every key and D-pad press moves the focus twice, and Tab moves it behind our back. Its pointer part fails headless, because the GUI ignores synthetic mouse events without a display.
- **Way (b)** passes the scenario everywhere, including headless.
- **Way (c)** passes, but only with `ui_*` silenced by marking events handled. Its `LineEdit` starts editing whenever it gains engine focus.
- **The reader follows engine focus only.** Way (a) and "mirror" (pieces `FOCUS_ACCESSIBILITY`, our focus copied by `grab_focus(true)`) gave AT-SPI exactly our 9 or 10 focus moves, with role and checked state. Way (b) with no link, the root override of `_get_focused_accessibility_element()`, and `update_set_focus` in our own update gave the reader nothing.
- **`FOCUS_ACCESSIBILITY` takes focus only while a screen reader is active.**
- **`gui_disable_input` stops `_input` too.**
- **Erasing all `ui_*` actions breaks Backspace in a `LineEdit`.**

## What it could not measure here

- No real screen reader was used (Narrator, NVDA, Orca): AT-SPI events were read with `pyatspi` instead. Nothing was heard.
- Windows UI Automation was not measured.
- No controller was used, only synthetic joypad events.
- No window manager was running.
- No person's eyes judged the result.
- The "disabled" state did not show in AT-SPI states, even for the engine's own disabled Button. This is not conclusive: the client's cache was seen to be stale.
