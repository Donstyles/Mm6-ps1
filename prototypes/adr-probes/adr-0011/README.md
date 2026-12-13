<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0011 probes (the interface layer)

Record: `docs/architecture/adr-0011-the-interface-layer.md`, "Last Verified" (P1 to P8). Run
`godot --headless --path prototypes/adr-probes/adr-0011 --import` once (`screen_root.gd` and `drag_piece.gd` use
`class_name`), then `timeout 120 godot --headless --path prototypes/adr-probes/adr-0011 -s <file>`.
Fixtures: `kit_piece.gd`, `screen_root.gd`, `screen.tscn`, `drag_piece.gd`, `drag_driver.gd`, `drag.tscn`.

| File | What it asks | Command (after `--path`) | Result the record cites |
|---|---|---|---|
| P1 `a_setup.gd` | Root `setup` reaching `@tool` pieces before `add_child`; minimum size; redraw counts | `-s a_setup.gd` | "A zero `_get_minimum_size()` keeps any size; a `Label` refuses a size below its text. Two `queue_redraw()` give one `_draw`" |
| P2 `b_text.gd` | `TextLine` ellipsis, `add_object` inline, `TextParagraph` breaking | `-s b_text.gd` | "`TextParagraph` breaks an over-long word only with `BREAK_ADAPTIVE`" |
| P3 `c_draw.gd` | Tiled grain with mipmaps; `offset_transform_position` | needs Xvfb and OpenGL 3: `xvfb-run -a godot --display-driver x11 --rendering-driver opengl3 --path . -s c_draw.gd` (a guess; not kept) | "`offset_transform_position` moves the drawing, not `position`" |
| P4 `--editor` | The headless editor runs the `@tool` pieces' editor path at the preview scale | `--editor` run, no script of its own (not kept) | "runs `@tool` pieces' editor path at the preview scale (pixels not seen)" |
| P5 `e_field.gd` | A guarded `LineEdit` after `edit()`: typing, accents, handled keys | `-s e_field.gd` | "holds focus and types ...; with Enter, Escape, Tab, Down handled earlier it never submits" |
| P6 `f_sig.gd` | A subclass override with other parameters | `-s f_sig.gd` | "a parse error, hence `setup_piece`" |
| P7 `g_field2.gd` | Decision 9's key list; `delete_text`; `cancel_ime`, `unedit`, `release_focus`; `offset_transform_enabled` default | `-s g_field2.gd` | "never submitted ... an untaken Tab took focus off it"; "`offset_transform_enabled` defaults to false" |
| P8 `h_drag.gd` | Editor drag: pixels to `place_u` and back at scales 2, 2.5, 3, 4 | `-s h_drag.gd` | "no piece moved at 9,900 positions at scale 3 (none at 2, 2.5, 4)" |
| P8 editor half `drag_driver.gd`, `drag.tscn` | Under the headless editor a moved piece's `place_u` changes, `NOTIFICATION_EDITOR_PRE_SAVE` fires once, the saved scene holds it | `--editor` (not run; the exact line was not kept) | "the saved `.tscn` held it" |
| `review/p.gd` | The reviewer's probe: does `Control` have `offset_transform_enabled`, its default, `FOCUS_ACCESSIBILITY`, `grab_focus` args | `--path .../adr-0011/review -s p.gd` | not named in the record |

`drag.tscn` is the scene as the editor run saved it (it holds `place_u` and ids); `drag.tscn.orig` is the
scene before that run. To repeat the editor half, copy `drag.tscn.orig` over `drag.tscn` first.

**Run from this copy (headless):** P1 (size 131x53, Label refuses a smaller size, 3 draws after two
redraws in one frame), P2 (ellipsis 194 wide; adaptive 3 lines, word-only 1 line), P5 (types `Aéd`, never
submits, focus held), P6 (parse error "signature doesn't match the parent"), P7 (Tab takes focus off;
`delete_text` gives `Abc` then `c`; default false), P8 `h_drag.gd` (9,900 positions 0 moved at 3.0; 0 moved
at 2.0, 2.5, 4.0), and `review/p.gd` (default false). All matched. P3 and P4 and the editor half of P8 were not run (Xvfb and `--editor`).

## Not kept

`.godot/`, `*.uid`, `*.import`. The editor run rewrites `drag.tscn`.

## Paths to fix before re-running

None.
