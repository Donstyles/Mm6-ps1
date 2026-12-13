# Smoke check: the interface kit's shipped data (interface-kit story 004)

Date: 2026-12-13. Result: PASS for the kit's data, with two observations below.

- `assets/data/ui/` (six files: `ui_knobs`, `ui_look`, `ui_faces`, `ui_inks`, `ui_grounds`,
  `ui_options`) loads through `KitLookSchema` at Boot stage 2 with every other stage 2 schema: no
  report entry for any kit file (`tests/integration/ui/ui_shipped_look_test.gd`, 5 tests).
- Every voice's face (the engine's fallback face, a stand-in) passes rule 38's letter check,
  U+0020 to U+017F less control characters: `KitLook.check_faces()` returns 0, no fault.
- Every look row is marked `stand_in`. No material is shipped, so the mipmap check has nothing
  to check yet; it runs over every material a row names.
- `godot --headless --path . --quit-after 5` (`commands.smoke`): exit 0, no data report. It logs
  one fault, `App left the tree without close_if_asked tearing down`, from `src/app/app.gd:93`:
  `--quit-after` ends the tree without App's own close. That is App's, not the kit's.
- `tests/unit/flow/flow_shipped_modes_test.gd::test_the_files_load_with_no_entry` now finds 6
  entries: it loads all of `assets/data` with a fixed schema list (its line 13) that lacks
  `KitLookSchema`, so the six kit files are unclaimed. The fix is one schema added on that line;
  the file is the flow builder's and was not edited here.
