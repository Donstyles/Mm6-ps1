<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0009 probes (input)

Record: `docs/architecture/adr-0009-input.md`, "Last Verified" (probes A to F). Run
`godot --headless --path prototypes/adr-probes/adr-0009 --import` once, then
`timeout 60 godot --headless --fixed-fps 60 --path prototypes/adr-probes/adr-0009 -s <file>`.
`ki/` holds the 20 stub scripts of the record's Key Interfaces, parsed by probe D.

| File | What it asks | Command | Result the record cites |
|---|---|---|---|
| A `a_order.gd` | Where synthetic events land against `_process`; accumulation; flush; engine GUI on `ui_*`; vibration with no pad | `-s a_order.gd` | "`use_accumulated_input` true by default: events reach `_input` once, between frames" |
| B `b_x11.gd` | A real X11 window under Xvfb with XTest input: a key held across focus loss | `bash run_b.sh us` (or `de`); needs Xvfb, `xhelper/xkeys` built | "A key held across focus loss gets no release; the engine clears its key state 16 frames later" |
| C `c_misc.gd` | `_input` order with a SubViewportContainer; handled events; `gui_disable_input`; key names; poll cost | `-s c_misc.gd` | "A handled event is not forwarded into a `SubViewport`; root `gui_disable_input` stops `_input`; `get_connected_joypads()` 0.1 us" |
| D `d_parse.gd` | The Key Interfaces in `ki/` parse; no public name shadows an engine base | `-s d_parse.gd` | "(20 stub scripts) parse; no public name shadows an engine base's" |
| E `e_unicode.gd` | `OS.is_keycode_unicode` for a list of keys | `-s e_unicode.gd` | "true for W, 1, Space, Semicolon, Kp 1; false for Enter, Backspace, Delete, Escape, F5, Shift, Left" |
| F `f_lineedit.gd` | A focused `LineEdit` with a reader that handles only Enter and Escape | `-s f_lineedit.gd` | "W, Space, A typed 'w a'; Left, Backspace left 'wa', caret 1; Enter gave no `text_submitted`" |
| G `g_steady_memory.gd` | Whether `Performance.MEMORY_STATIC` and `OBJECT_COUNT` hold still over idle frames, and what each catches (added for Validation 31, 2026-12-13) | `-s g_steady_memory.gd` | "both monitors are steady over 300 idle frames, and the static figure moves when anything is kept ... It does not move for a temporary made and freed inside one frame" |

`run_b.sh` and `xhelper/xkeys.c` serve B; `de.xkb` and `de2.xkb` are German keymap files for a non-US layout
(the record says that layout "could not be loaded"; no script here reads them).

**Run from this copy:** D (`classes loaded: 20; clashes: 0`), E (as cited), C (reader handles: only
`InputReader` sees it; `gui_disable_input`: none; Button pressed 1 without handling), F (text `wa`, caret 1,
reader saw every key), A (ran to frame 32). All matched. B not run (needs Xvfb and the compiled helper).

## Not kept

`*.out` files (earlier output), `.godot/`, `*.uid`, the compiled `xhelper/xkeys` (rebuild with
`gcc xhelper/xkeys.c -o xhelper/xkeys -lX11 /usr/lib/x86_64-linux-gnu/libXtst.so.6`, per the source's own note; not tried here).

## Paths to fix before re-running

None.
