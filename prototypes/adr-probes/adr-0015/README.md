<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0015 probes (settings and the options file)

Record: `docs/architecture/adr-0015-settings-and-the-options-file.md`, "Last Verified" (F1 to F11). Godot 4.7.2,
Linux, headless. Run each as `timeout 120 godot --headless --path prototypes/adr-probes/adr-0015 -s <file>`
(for `udir/`, `--path .../adr-0015/udir -s u.gd`). Use a copy outside the repository if you do not want `.godot/` here.
The probes write under `user://` (`p15/`, `killrun/`), that is in your home folder, not in this repository.

| File | What it asks | Result the record cites |
|---|---|---|
| `files.gd` | F1 write (`store_string`, `get_error` after `flush`); F2 rename over an existing file, a missing source, onto a folder; F3 open errors (missing folder, path under a file, missing read); F5 damaged text (cut, empty, garbage, array, byte order mark, trailing NUL bytes, bad UTF-8); F6 `JSON.stringify` with sorted keys and the `0.15` round trip; F7 cost of the write cycle; F9 window mode and vsync headless; also the user folder path | F1 `true`, 0; F2 `OK` and target replaced, missing source 1; F3 7 and 12, `""`; F5 error 43, a top-level array parses, a byte order mark is stripped, `{}` then NULs reads as `{}`; F7 "391 us mean of 50"; F9 "print nothing and change nothing" |
| `full.gd` | F4 full disk, using `/dev/full` | the record's F4 used a 64 KiB `tmpfs` (200,000 bytes: `false`, error 13, file cut at 65,536). `/dev/full` could not be opened in this container (error 12), so only the tmpfs run showed it; the tmpfs mount point was an empty scratch folder `tiny/`, not kept |
| `kill.gd`, `check.gd` | F8: `kill.gd` writes `settings.json` forever (tmp, read back, rename main to `.bak`, rename tmp to main); the shell killed it with SIGKILL at random times (20 runs, not scripted here); `check.gd` then reports which of main, `.bak`, `.tmp` is good | "20 of 20 left a good main or `.bak`; 11 of 20 had no main; one cut `.tmp`" |
| `udir/` (`project.godot`, `u.gd`) | F10: `OS.get_user_data_dir()` with `use_custom_user_dir` and `custom_user_dir_name="folded_kingdom"` | `~/.local/share/folded_kingdom` (default: `~/.local/share/godot/app_userdata/<config/name>`, printed by `files.gd`) |
| `reader.gd` | F11: what `JSON.new().parse` gives the options reader: a repeated key, whole numbers and fractions, `1e400`, `-0`, a `schema` written as a number, a fraction or a string | a repeated key is no error and the last value wins; every number is a `float`; `1e400` is `inf` and passes `x == floor(x)`, so finiteness is tested first; `"schema": "1"` arrives as a String. Re-run from a copy on 2026-12-13: matched |

**Re-run from a copy:** `files.gd`, `full.gd` and `udir/u.gd`. Matched: F1 to F3, F5, F6, F9 as cited; F7 380 us a cycle
(record 391); F10 both paths as cited; `full.gd` printed `rw open null true err 12` (above). `kill.gd` and `check.gd`
were not run (they need an external kill loop).

## Not kept

`h.txt` (a printout of the record's own headings, not a probe), `tiny/` (empty, the mount point for F4), `doc/` (the class
reference made with `godot --doctool`; not kept), `.godot/`, `*.uid`. No JSON files, so none exempt.

## Paths to fix before re-running

None.
