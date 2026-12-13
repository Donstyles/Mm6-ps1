# ADR-0015: Settings and the options file

## Status

Accepted

> Accepted on 2026-12-13 by the owner's own word, set by the coordinating agent (the
> template's rule). Asked whether to mark thirteen records accepted (ADR-0004 to ADR-0013,
> ADR-0015, ADR-0017 and ADR-0018, holding back ADR-0014 while a new way of making creatures
> is tried), the owner answered "Yes". The reviews are in this record's Review record.

## Date

2026-12-13

## Last Verified

2026-12-13, Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf), agents' cloud container, Linux,
headless. Probes kept in `prototypes/adr-probes/adr-0015/`; names checked against
`godot --doctool` from the same binary. All MEASURED:

| Probe | What it showed |
|---|---|
| F1 write | `store_string` returns `true`; `get_error()` 0 after `flush` |
| F2 rename | `DirAccess.rename_absolute` onto an existing file: `OK`, the target holds the new text, the source is gone. Missing source: `FAILED` (1), target unchanged |
| F3 open | Missing folder: `null`, `get_open_error()` 7 (`ERR_FILE_NOT_FOUND`); a path under a file: 12 (`ERR_FILE_CANT_OPEN`); `get_file_as_string` of a missing file: `""` |
| F4 full disk | On a 64 KiB `tmpfs`, `store_string` of 200,000 bytes returned **`false`**, `get_error()` 13 (`ERR_FILE_CANT_WRITE`); the file was left **cut at 65,536 bytes** |
| F5 damaged | A cut object, an empty file, control bytes: `JSON.parse` error 43. A top-level array parses. A byte order mark is stripped. **Trailing NUL bytes**: `get_file_as_string` stops at the first, so `{}` then zeros reads as `{}`. Invalid UTF-8 prints "Unicode parsing error" (not a script error) |
| F6 text | `JSON.stringify(v, "\t", true)` sorts keys; `0.15` round-trips equal |
| F7 cost | Write `.tmp`, `flush`, read back, parse, two renames, for 8,835 bytes: **391 µs** mean of 50 |
| F8 kills | A loop of that cycle killed by `SIGKILL` at 20 times (0.5 to 4.3 s): **20 of 20** left a good main or `.bak` holding the last or one-before-last write; **11 of 20 had no main** (killed between the renames); one cut `.tmp` |
| F9 window | Headless, `window_set_mode(WINDOW_MODE_FULLSCREEN)` and `window_set_vsync_mode(VSYNC_DISABLED)` print nothing and change nothing |
| F10 folder | `OS.get_user_data_dir()`: `~/.local/share/godot/app_userdata/<config/name>`; with `use_custom_user_dir` and `custom_user_dir_name="folded_kingdom"`: `~/.local/share/folded_kingdom` |
| F11 reader | `JSON.new().parse`: a repeated key gives no error and **the last value wins**; every number is a `float` (`60` and `6e1` give 60.0, `60.5` stays 60.5); **`1e400` gives `inf`**, for which `x == floor(x)` is true, so finiteness is tested first; `-0` gives 0.0; `"schema": "1"` is a `String` |

How to repeat: `files.gd` holds F1 to F3, F5 to F7, F9 and prints F5's lines; `full.gd` and a 64 KiB
`tmpfs` mount give F4; `udir/` gives F10; `reader.gd` gives F11. F8 was run by hand and its output
not kept: run `kill.gd` under `timeout -s KILL <t> godot --headless --path <folder> -s kill.gd` for
20 values of `t` from 0.5 to 4.3 s, and `check.gd` after each, which prints whether main, `.bak` and
`.tmp` are good.

Not measured: Windows; macOS; a power cut (`FileAccess` has no forced write); a real window's mode
and vsync; two game processes writing at once.

## Decision Makers

The architecture coordinator and this record's author (lead programmer). The owner has delegated
these decisions and may overrule any. Reviews are in the Review record.

## Summary

Settings (system 28, `src/settings/`) keeps option values in `user://settings.json` and key
bindings in `user://bindings.json`, each with a whole `schema` as its version and a chain of
migration steps. Every option is a row of its owner's `<slug>_options.json`, which gives its kind,
range and default. Settings reads its options file with its own lenient `OptionsReader` (unknown
name dropped, number clamped, wrong kind left unset) and the bindings file with ADR-0007's
`check_text` and Input's spec. A file is written by ADR-0003's method (`.tmp`, read back, renames,
one older copy) from a step in `f7_between`, `write_delay` after the last change or at once on
closing; a missing, damaged or newer file never stops the game. Owners never hold Settings: App's
`OptionsHandout` hears `options_changed(owner)` and hands each owner its typed options through its
`set_options`; window mode and vsync reach the engine through a `DisplayHost`.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (files), Platform (window) |
| **Knowledge Risk** | LOW for files (architecture § 4.2 row 28); `breaking-changes.md`: `FileAccess.store_*` return `bool` since 4.4 (used, F1, F4). MEDIUM for the window calls: no reference page; probed headless only |
| **References Consulted** | `VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/ui.md`; the doctool class list (names and enums; its descriptions are empty) |
| **Post-Cutoff APIs Used** | `store_string -> bool` (F1, F4); `@abstract` (ADR-0005). `FileAccess`, `DirAccess.rename_absolute`, `JSON`, `DisplayServer.window_set_mode`, `window_set_vsync_mode` are older and probed here |
| **Avoided** | `ConfigFile` (makes objects, ADR-0003 Decision 9; writes in place); `ProjectSettings.set_setting` or `save_custom` at run time (ADR-0005); writing a main file in place; `DirAccess.copy` for the older copy |
| **UNVERIFIED** | `WINDOW_MODE_FULLSCREEN` is the borderless kind (from memory). Windows: a rename onto an existing file replaces it. The custom user folder is `%APPDATA%\folded_kingdom` on Windows and `~/Library/Application Support/folded_kingdom` on macOS (from memory of the engine's documentation of `OS.get_user_data_dir`) |
| **Verification Required** | Validation 17 to 20 on a real machine |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0003 (write method), ADR-0004, ADR-0005, ADR-0006, ADR-0007, ADR-0009, ADR-0011, ADR-0012, ADR-0013 (vsync in play, the benchmark's step). ADR-0003 is Proposed; The others named are Accepted (2026-12-13). The parts resting on a record still Proposed stay blocked until that record is accepted. |
| **Enables** | ADR-0017 (Movement's view options: it depends on this record, and this record only asks it for `Movement.set_options`, which App's handout calls); the option stories of Input, the kit, HUD, Sound, Game flow and Combat presentation; system 35's options and bindings screens; system 42 (its options are rows) |
| **Blocks** | Any story that stores an option or a binding |
| **Ordering Note** | No cycle: ADR-0017 depends on this record, never the other way (the handout that calls an owner's `set_options` is App's). What this record needs of others is an ask (Related). The language option is ADR-0016's (Text loads at stage 3, before Settings) |

## Context

### Problem Statement

Four records hand work here: ADR-0007 (options are checked rows), ADR-0009 (the bindings file's
name, version, migration; an older table migrated, never discarded), ADR-0011 (three options),
ADR-0012 (seven). The HUD keeps `aim_mark`, Game flow `pause_on_focus_loss`, Combat presentation
four options, Movement two (ruling 24). Nothing can store them until this exists.

### Current State

No code. Architecture § 4.2 row 28: `src/settings/`, `option`, `set_option`, `options_changed`;
§ 5.1: Boot stage 4. System 28 has no GDD; this record does not design the screen.

### Constraints

- Options are per machine, never in a save: Input rule 7, HUD rule 42.
- No autoloads or lookup (ADR-0005); handlers record or defer, only App connects (ADR-0006).
- A Player option's default has one home, its row (ruling 25); never a literal in code.
- Settings is Foundation and names no Presentation class (architecture § 3.3).
- A kill or a full disk never leaves the player with half a file and no older copy.

### Requirements

Read at stage 4, bindings to `InputSystem` at stage 6 (ruling 9 of the review's rulings,
`docs/architecture/review-rulings-2026-12-13.md`, where every ruling this record cites by number
is kept); an outcome for a
missing, damaged, older and newer file; per-option outcomes for bad values; every owner's options
delivered before frame 1 and on change, engine options to the engine; unit tests with no file I/O.

## Decision

### 1. Two files in the user folder

```json
{"schema": 1, "knobs": {"feedback.harm_numbers": true, "sound.master_volume": 7}}
{"schema": 1, "rows": [{"action": "attack", "device": "keys", "slot": 1, "inputs": ["key:F"]}]}
```

`user://settings.json` holds option values; `user://bindings.json` holds ADR-0009 Decision 11's
rows. Both are UTF-8 JSON, the second in ADR-0007's table shape. Two files (ruling 22), because they
differ in owner and in strictness: options are many owners' values read leniently, value by value,
by Settings' own reader (Decision 3); bindings are Input's rows checked strictly by Input's spec. A
damaged or newer bindings file then costs the player only the bindings, each file migrates on its
own, and each is written only when its part changed.

The first story sets `application/config/use_custom_user_dir` with `custom_user_dir_name`
`folded_kingdom` (F10, the working title's), so the files do not move when `config/name` changes.
ADR-0003's saves (`user://saves/`) live in the same folder. **The name is fixed before the first
public build: changing it later leaves the player's options and saves in the old folder.** Nothing
of this record is written into a save, and Save and load never reads these files (Guideline 5).

### 2. An option is a row of its owner's options table

`SettingsSchema` (slug `settings`) declares the table `settings_options`
(`table_file(&"settings_options", 1, true, rows, OptionDef.from_row)`); its own rows are Decision
9's. Every other owner adds its rows with ADR-0007 Decision 2's second-owner line in its own schema,
`extra_rows_file(&"feedback_options", 1, true, &"settings_options")`. **That line is the
registration**: no run-time call. Rows are checked at stage 2 by Settings' `RowSpec`:

| Field | Kind | Meaning |
|---|---|---|
| `id` | `dotted_key`, the key | `<owner slug>.<name>`. `key_slug_is_file_slug()` (ADR-0007, granted by ruling 27) refuses a row whose first part is not its file's slug, so `hud_options.json` cannot declare `sound.master_volume` |
| `kind` | `word`: `whole`, `number`, `flag`, `word`, `idents` | `idents`: a list of identifiers (Input's toggled actions) |
| `lo`, `hi` | `number`, `nullable()` | Required for `whole` and `number` |
| `words` | `list_of` `ident` | Two or more, for `word` |
| `default_number`, `default_flag`, `default_word`, `default_idents` | that kind, `nullable()` | Exactly the one for `kind`, in range or listed (row check) |
| `max_items` | `whole`, optional 0 | For `idents` |

**A default comes from the owner's row, one source** (ruling 25): never code, never a second file;
Input's Player knobs' starting values leave `input_knobs.json`. A limit that must equal a knob
(Sound's volumes, 0 to `volume_steps`) is written in the row and the owner's schema adds a
`check_across`.

### 3. Reading the options file: Settings' own reader

`OptionsReader` (`src/settings/options_reader.gd`, pure, ruling 28) walks the parsed object with
the `OptionDef`s and returns the set values and a `ValidationReport`. No `FileSpec` is built at run
time; `check_text` is not used for this file. Text is parsed with `JSON.new().parse`, then ADR-0007's
`JsonScan` reports a **repeated key** as a `WARNING` with its line; the parser has kept the last
value (F11), and the reader reads that. The top level must be an object with a `knobs` object, and
its version is first decided by `OptionsReader.schema_of`, before migration (Decision 4).

Every JSON number arrives as a `float` (F11; ADR-0007 Decision 4). A whole number is told by
ADR-0007 Decision 4's rule: finite first (`1e400` reads as `inf`, F11), then `x == floor(x)`, then
the range compared as a float, then `int()`.

| Case | Outcome |
|---|---|
| A name no row has | **Dropped**, `WARNING`; gone at the next write |
| A number or whole number out of range | **Clamped** to the nearer end, `CLAMPED` (Sound's `step` knob: "A value outside the range is brought to its nearest end") |
| Wrong kind, `NaN` or infinite, a fraction in a `whole`, a word not listed (exact case) | **That option unset**, its default holds, `REFUSED`; never rounded |
| An `idents` item that is not an identifier (ADR-0007's identifier rule) | **That item dropped alone**, `REFUSED`; a repeated item kept once, at its first place, before `max_items` counts; items past `max_items` dropped; the owner drops items it does not know |
| Absent | Unset |

Settings keeps only set values: `option_is_set` tells "the player chose Standard" from "never
chosen", so the kit's text size, unset, follows its formula 5 on every resize (ADR-0011 Decision 2).
A reset unsets. `set_option` checks one value by the same rules (`OptionsReader.check_value`): out
of range is held and stored; an unknown name or the wrong kind is refused (`false`, a log line).

`bindings.json` is read with `DataCatalog.check_text` and `InputSchema.saved_bindings_spec(actions,
version)`, which App builds at stage 4 from the stage 2 `ActionDef`s and hands to Settings (Settings
names no Input class). A row naming an action, or an input whose text form no longer parses, is
dropped and the rest kept (Input Edge Cases; ADR-0009's spec). For `bindings.json` ADR-0007's rules
hold whole: a repeated key refuses the file (Decision 4: damaged); a trailing comma is a warning in
both files (the parser accepts one and `JsonScan` reports it, measured in ADR-0007 Decision 3).

### 4. The states of a file, and what a read does

Per file, as ADR-0003 Decision 8. The version is decided first, for both files, by
`OptionsReader.schema_of` on the parsed text, before migration and before `check_text`: **good**
(`schema_of` from 1 to this build's version, and the file migrates and reads), **newer**
(`schema_of` above this build's), **damaged** (`schema_of` -1, or it fails any later check, a
top-level array or `"schema": "1"` included, F5, F11), **unreadable** (exists, cannot be opened) or **missing**. Trailing NUL bytes after whole JSON
read as good (F5). A read tries main, then `.bak`, then `.bak.old`; never `.tmp`, `.damaged` or
`.from-schema-<N>`; and never writes, renames or removes.

| Main | A read gives | Told once |
|---|---|---|
| good | main | no |
| missing | `.bak` if good, else defaults | only if a `.bak` existed and was not good |
| damaged or unreadable | `.bak` if good, else defaults | if defaults are used |
| newer | `.bak` if good, else defaults | if defaults are used |

"Told once" is Input AC-36's one notice, read as "neither the stored bindings file nor an older copy
of it can be read" (ruling 32, written into the Input GDD as ruling R99 point 13). App's
`settings_notice.gd`, built like ADR-0007's data report notice but in every build, posts one Notice
over the first base mode (text keys `ui.settings.unreadable_options`,
`ui.settings.unreadable_bindings`). A damaged main with a good `.bak` is only logged: at most the
last change is lost. **Nothing here stops Boot.**

**Departures from ADR-0003 Decision 8**, each because an option costs a minute to set again, while
a save is progress: a newer main falls back to a good `.bak` (usually the last file this build wrote,
which the newer build moved there; after the newer build's second write the `.bak` is newer too and
defaults are used); an older `.from-schema-<N>` is replaced (Decision 5); a newer main moved before
a failed step 4 is not moved back (a read then finds no main and takes the `.bak`).

### 5. Versions and migration

A file's version is its `schema`. Each file has a chain of steps in `src/settings/migrations/`
(`options_steps.gd`, `bindings_steps.gd`): step `n` is a `static func` from the parsed `Dictionary`
of version `n` to `n + 1`, carrying frozen copies of the names it needs, never reading live rows
(ADR-0003 Decision 10's rule). **This build's version is the number of steps plus 1**, so the two
cannot drift. Settings runs the steps from the file's version, then reads the result.

| Change | Step? |
|---|---|
| Option or action added; a range narrowed; an option removed | No: default, clamp, or dropped as unknown |
| Option renamed, kind or meaning changed | Yes |
| Action renamed, split or merged; an input's text form changed | Yes. **An older bindings table is migrated, never discarded** (ADR-0009): a step may drop only a row for something removed |

A step that returns null makes the file damaged, logged as a fault (fixtures catch it first,
Validation 7). Unlike ADR-0003 there is no header and no checksum. **Cut JSON is never valid**: the
top level must be an object and the writer adds nothing after its closing brace, so any shorter text
lacks it (F5); trailing NULs read as the whole object. A checksum would only make a hand-edited file
unreadable. The read-back of Decision 6 step 2 reads the system's cache, not the disk, so it proves
nothing about a power cut (Risk R2).

**A newer file is not read and is kept**: the next write renames it to `<file>.from-schema-<N>`,
replacing an older such copy. ADR-0003 refuses the write when a copy is already kept; for options
that would leave a player who moves between two builds unable to store anything.

### 6. How a file is written

Per file, from `store_step` (Decision 7), through `SettingsDisk`:

0. Encode with `JSON.stringify(body, "\t", true)`: only set options, or the rows.
1. Write `<file>.tmp`; an existing `.tmp` is overwritten. Open fails: stop. `store_string` `false`
   (full disk, F4) or `get_error()` not `OK` after `flush`: close, remove the `.tmp`, stop.
2. Read it back; not byte for byte the text: stop.
3. Move main by its state: good onto `.bak`; damaged onto `.damaged`; newer onto
   `.from-schema-<N>`; unreadable: stop, change nothing; missing: nothing. **Before moving a main
   onto `.damaged` or onto an existing `.from-schema-<N>`, the write removes that older copy; these
   are the only removals, never of a main, `.bak` or `.bak.old` a read could use.** If the rename
   onto `.bak` fails while a `.bak` exists, ADR-0003's way: `.bak` to `.bak.old`, main to `.bak`,
   then remove `.bak.old`; if the second rename fails, `.bak.old` back and stop.
4. Rename `.tmp` onto main. Fails: stop; the `.bak` is the newest good file (F8).
5. A `.bak.old` left by a stopped write is removed once the new main is in place (ADR-0003 Decision 8).

Every rename's `Error` is checked; the older copy is a rename of data on the disk, never a copy. A
stopped write is logged (`warn`), stays dirty and is retried at the next change or at close, at
most once per `retry_delay` (5 s, `settings_knobs.json`); the player is not told, since the last
good file is still there.

### 7. When it is written

`set_option` marks the settings file dirty; `bindings_changed` (Settings R) marks bindings dirty.
`store_step(clocks)`, in `f7_between` after Save and load and before the benchmark's step and
`App.close_if_asked` (rulings, Name 16 and 23), writes a dirty file once `clocks.interface_time()`
is `write_delay` (0.5 s, `settings_knobs.json`) past its last change, so a dragged slider writes
once. For bindings it first asks `BindingsSource.saved_bindings(out)` (ADR-0009: the handler
records, the step asks). On `closing_began` (Settings R) the next `store_step` writes everything
dirty at once, in the closing frame, before teardown. Nothing is written at Boot or on a read. A
crash loses at most `write_delay` of changes.

### 8. How a change reaches its owner

Options reach an owner one way (ruling 24): owners never hold Settings, and Settings names no owner
class. `set_option` emits nothing. `Settings.step_settings(clocks)`, in `f2_input` after
`Kit.step_interface` (where the options screen calls `set_option`; ruling 23), applies Settings'
engine options (Decision 9) and emits `options_changed(owner: StringName)` once per changed owner,
in slug order; nothing in a frame without a change. The signal is declared on `OptionsView`. **Its
one listener is App's `OptionsHandout`** (R), whose `_on_options_changed(owner)` reads the view
(queries only), builds the owner's typed record with the owner's static `from_options(view)` and
hands it with the owner's `set_options`. Each call only stores for the owner's next step (no
signal, no engine call), so the handler records in ADR-0006's sense (ruling 24):

| Slug | Hand-over | Heard |
|---|---|---|
| `input` | `InputSystem.set_options(InputOptions.from_options(view))` (ADR-0009) | next frame's `read_input` |
| `ui` | `Kit.set_options(text_size, text_size_set, plain_lettering, motion_on)` (ADR-0011) | next `step_interface` |
| `hud` | `Hud.set_options(aim_mark)` (ADR-0011) | its next `present` |
| `sound` | `Sound.set_options(SoundOptions.from_options(view))` (ADR-0012) | same frame, F6 |
| `feedback`, and `ui` (motion) | `CombatPresentation.set_options(FeedbackOptions.from_options(view))` | same frame, F6 |
| `flow` | `GameFlow.set_pause_on_focus_loss(on)` (ADR-0004) | next focus loss |
| `movement` | `Movement.set_options(ViewOptions.from_options(view))` (ADR-0017, ruling 24) | its next `step_view` (last in `f4_stage`), same frame |

**Before frame 1.** `InputSystem._init` takes `InputOptions.from_options(settings)` and the rows at
stage 6, the one owner that needs its options to be built (ruling 31). No other owner takes options
at construction (`Movement._init` and its keeper take none). **`OptionsHandout.hand_all()` at the
end of Boot stage 10 is what makes "every owner holds its values before frame 1" true**: it hands
every owner once, set or default. Tests call an owner's `set_options` with a hand-built record. A
change on the options screen is heard in the same frame or the next (Sound rule 4: "A change is
heard at once"; Interface UI Requirements: "each applied at once so it can be judged without
leaving the screen").

### 9. Options that are the engine's

Settings' own rows, provisional until system 28 is designed: `settings.window_mode` (`word`:
`windowed`, `fullscreen`) and `settings.vsync` (`flag`, default on, as ADR-0013 keeps vsync on in
play). Settings applies them through `DisplayHost` after the stage 4 read and in `step_settings` on
a change, never each frame. `EngineDisplayHost` (in `src/settings/`, allowed to reach the window)
maps them to `WINDOW_MODE_WINDOWED`, `WINDOW_MODE_FULLSCREEN` (UNVERIFIED as borderless) and
`VSYNC_ENABLED` or `VSYNC_DISABLED`. Headless these are silent no-ops (F9), so whole-game tests use
the real host. After a change the kit lays out again from `WindowSize` (ADR-0011) and Input follows
`window_fills_screen()` (ADR-0009 Decision 12). The benchmark sets vsync itself (ADR-0013); Settings
never re-applies without a change. A render option added later (ADR-0002 Decision 8: "Settings may
later offer others") is one row and one `DisplayHost` call.

### 10. The options known today

Full ids, as the owners' records spell them; defaults and ranges are the GDDs', written in the
rows. Paths are under `res://`. Those marked * follow ADR-0007 Decision 1's rule
(`assets/data/<slug>/<slug>_<name>.json`) because the owner's record does not yet name the file; the
owner's record fixes the folder.

| File | Options | GDD |
|---|---|---|
| `assets/data/feedback/feedback_options.json` * | `feedback.harm_numbers`, `feedback.view_kick`, `feedback.slowed_moments` (flags); `feedback.bright_effects` (`full`, `dimmed`) | Combat presentation rule 50 |
| `assets/data/ui/ui_options.json` (ADR-0011 Decision 2) | `ui.text_size` (`standard`, `large`, `largest`; often unset); `ui.plain_lettering`, `ui.motion` (flags) | Interface rules 35, 36; ADR-0011 Decision 2 |
| `assets/data/hud/hud_options.json` (ADR-0011 Decision 7) | `hud.aim_mark` (`when_aiming`, `always`) | HUD rule 39, Dependencies row 28 |
| `assets/data/sound/sound_options.json` (ADR-0012 Decision 13) | `sound.master_volume`, `sound.music_volume`, `sound.effects_volume` (Effects and Ambience), `sound.voices_volume`, `sound.interface_volume` (whole, 0 to `volume_steps`); `sound.output_mode` (`stereo`, `mono`); `sound.mute_in_background` (flag) | Sound rules 4, 23 |
| `assets/data/input/input_options.json` (ADR-0009 Decision 10) | `input.dz_inner_left`, `input.dz_inner_right`, `input.look_sens_stick`, `input.look_sens_mouse`, `input.vibration_strength` (numbers); `input.invert_x_mouse`, `input.invert_y_mouse`, `input.invert_x_stick`, `input.invert_y_stick`, `input.vibration_enabled` (flags); `input.toggles` (idents) | Input Tuning Knobs (Player), rule 13 |
| `assets/data/flow/flow_options.json` * | `flow.pause_on_focus_loss` (flag) | Game flow Tuning Knobs |
| `assets/data/movement/movement_options.json` * | `movement.view_fov` (whole, 50 to 75), `movement.view_bob` (flag) | Party movement and camera rule 19; ruling 24 |
| `assets/data/settings/settings_options.json` (this record) | `settings.window_mode`, `settings.vsync` | provisional (Decision 9) |

### Architecture Diagram

```
Stage 2  DataCatalog: settings_options + each <slug>_options.json -> Array[OptionDef]
Stage 4  Settings(...).load_files(): main | .bak | .bak.old -> migrate ->
           settings.json: OptionsReader;  bindings.json: check_text(Input's spec);  DisplayHost
Stage 6  InputSystem(..., InputOptions.from_options(settings), settings.saved_binding_rows(), ...)
         settings.bind_bindings(App's BindingsSource adapter)
Stage 10 (end) OptionsHandout(view, owners' set_options Callables).hand_all()
Frame    f2_input:   Kit.step_interface (screen: set_option) -> Settings.step_settings
                       -> options_changed(owner) -> handout -> owner.set_options (stored)
         f7_between: Save and load -> Settings.store_step (.tmp, check, main->.bak, .tmp->main)
```

### Key Interfaces

```gdscript
# src/settings/option_def.gd: one row of settings_options, sealed (ADR-0007 Decision 7).
class_name OptionDef extends RefCounted
enum Kind { WHOLE = 0, NUMBER = 1, FLAG = 2, WORD = 3, IDENTS = 4 }
## "<owner>.<name>", the row's key.
var id: StringName
## The first part of id; the handout's owner slug.
var owner_slug: StringName
## The value's kind.
var kind: OptionDef.Kind
## Lowest value, for WHOLE and NUMBER (a WHOLE's is whole).
var lo: float
## Highest value, for WHOLE and NUMBER.
var hi: float
## The allowed words, for WORD.
var words: Array[StringName]
## Most items kept, for IDENTS.
var max_items: int
## int, float, bool, StringName or Array[StringName], by kind.
var default_value: Variant
static func from_row(row: Dictionary) -> OptionDef

# src/settings/options_reader.gd: pure (no engine call, no file); Decision 3's rules.
class_name OptionsReader extends RefCounted
func _init(defs: Array[OptionDef]) -> void
## The file's version before migration: a finite whole `schema` of 1 or more, else -1 (damaged);
## used for both files, before migration and before `check_text`.
static func schema_of(parsed: Variant) -> int
## Reads a parsed settings.json (after migration). Fills out_set with each accepted value,
## converted (int, float, bool, StringName, Array[StringName]), keyed by option id; reports
## every drop, clamp and refusal. False when the shape is wrong (not an object, knobs not an
## object): the file is damaged.
func read_file(parsed: Variant, out_set: Dictionary, report: ValidationReport) -> bool
## One value, by the same rules: the converted (maybe clamped) value, or null when refused.
## Takes `int` or `float` for WHOLE and NUMBER (an `int` for a NUMBER becomes `float`); `NAN`
## and `INF` refused; `bool` is never a number.
func check_value(option_name: StringName, value: Variant, report: ValidationReport) -> Variant

# src/settings/options_view.gd. Faked by FixedOptions (values set by hand; announce(owner) emits).
@abstract class_name OptionsView extends RefCounted
## Emitted only by Settings.step_settings, once per changed owner a frame.
signal options_changed(owner: StringName)
## The stored value if set, else the row's default. Unknown name: a fault and null.
@abstract func option(option_name: StringName) -> Variant
## True when the player set it and it was accepted.
@abstract func option_is_set(option_name: StringName) -> bool
## Typed reads; a name of another kind is a fault and the kind's zero.
@abstract func option_whole(option_name: StringName) -> int
@abstract func option_number(option_name: StringName) -> float
@abstract func option_flag(option_name: StringName) -> bool
@abstract func option_word(option_name: StringName) -> StringName
@abstract func option_idents(option_name: StringName, out: Array[StringName]) -> void

# src/settings/options_editor.gd: held by the options screens only. Faked by
# RecordingOptionsEditor.
@abstract class_name OptionsEditor extends OptionsView
## Decision 3's check; out of range is held. False and a log line if unknown or the wrong kind.
## Emits nothing; heard at this frame's step_settings.
@abstract func set_option(option_name: StringName, value: Variant) -> bool
## Unsets one option.
@abstract func reset_option(option_name: StringName) -> void
## Unsets every option of one owner.
@abstract func reset_owner(owner_slug: StringName) -> void
## Unsets every option; bindings are Input's (reset_all_bindings).
@abstract func reset_all() -> void
## The row of one option, for the screens.
@abstract func option_def(option_name: StringName) -> OptionDef
## The ids of one owner's options, in row order.
@abstract func option_names(owner_slug: StringName, out: Array[StringName]) -> void

# src/settings/settings_disk.gd. UserSettingsDisk(root: String); MemorySettingsDisk in tests,
# which can fail the n-th rename, refuse a rename onto an existing name, cut a write as a full
# disk (F4), or make a file unreadable.
@abstract class_name SettingsDisk extends RefCounted
## True when the file exists.
@abstract func exists(file_name: String) -> bool
## OK, ERR_FILE_NOT_FOUND or ERR_FILE_CANT_OPEN; the text in out[0].
@abstract func read_text(file_name: String, out: PackedStringArray) -> Error
## Open (an existing file is overwritten), store_string, flush. A false store or get_error()
## not OK: close, remove the file, ERR_FILE_CANT_WRITE. Open fails: its open error.
@abstract func write_text(file_name: String, text: String) -> Error
## DirAccess.rename_absolute's result, unchanged.
@abstract func rename(from_name: String, to_name: String) -> Error
## DirAccess.remove_absolute's result, unchanged.
@abstract func remove(file_name: String) -> Error

# src/settings/display_host.gd. EngineDisplayHost; RecordingDisplayHost in tests.
@abstract class_name DisplayHost extends RefCounted
## &"windowed" or &"fullscreen".
@abstract func set_window_mode(mode: StringName) -> void
@abstract func set_vsync(on: bool) -> void

# src/settings/bindings_source.gd. App's adapter over InputSystem.saved_bindings;
# RecordingBindingsSource in tests.
@abstract class_name BindingsSource extends RefCounted
## Fills out with the rows that differ from the defaults (ADR-0009 Decision 11).
@abstract func saved_bindings(out: Array[Dictionary]) -> void

# src/settings/settings_migrations.gd. Tests pass their own chains.
class_name SettingsMigrations extends RefCounted
func _init(options_steps: Array[Callable], bindings_steps: Array[Callable]) -> void
## options_steps.size() + 1.
func options_version() -> int
func bindings_version() -> int
## A migrated copy, or null when a step fails.
func migrate_options(body: Dictionary, from_version: int) -> Variant
func migrate_bindings(body: Dictionary, from_version: int) -> Variant
## The chains in src/settings/migrations/.
static func shipped() -> SettingsMigrations

# src/settings/settings_read.gd: what load_files found.
class_name SettingsRead extends RefCounted
enum Source { MAIN = 0, BAK = 1, BAK_OLD = 2, DEFAULTS = 3 }
## Where each file's values came from.
var options_from: SettingsRead.Source
var bindings_from: SettingsRead.Source
## Defaults used for a file that existed or had a .bak (Decision 4): the notice's inputs.
var told_options: bool
var told_bindings: bool
## Every drop, clamp, refusal and repeated key, for the log.
var report: ValidationReport

# src/settings/settings.gd: system 28, built at Boot stage 4.
class_name Settings extends OptionsEditor
func _init(defs: Array[OptionDef], knobs: SettingsKnobs, catalog: DataCatalog,
    disk: SettingsDisk, display: DisplayHost, migrations: SettingsMigrations,
    bindings_spec: FileSpec, logger: Log) -> void
## Once, at stage 4: reads both files (Decisions 3 to 5), applies the engine options.
func load_files() -> SettingsRead
## The checked rows, for InputSystem._init at stage 6.
func saved_binding_rows() -> Array[Dictionary]
## Once, at stage 6; a second call is a fault (ADR-0005's bind_* rule).
func bind_bindings(source: BindingsSource) -> void
## Step, f2_input, after Kit.step_interface: engine options, then options_changed.
func step_settings(clocks: ClockView) -> void
## Step, f7_between, after Save and load: writes dirty files (Decisions 6, 7).
func store_step(clocks: ClockView) -> void
## R: marks bindings dirty.
func _on_bindings_changed() -> void
## R: the next store_step writes at once.
func _on_closing_began() -> void
## Disconnects; writes nothing, emits nothing.
func teardown() -> void

# src/settings/settings_knobs.gd: write_delay (0.5 s), retry_delay (5 s), from settings_knobs.json.

# src/app/options_handout.gd: App's one listener of options_changed.
class_name OptionsHandout extends RefCounted
## Callables of the owners' set_options methods only (ADR-0005 Decision 3 rule 4).
func _init(view: OptionsView, input_set: Callable, kit_set: Callable, hud_set: Callable,
    sound_set: Callable, feedback_set: Callable, flow_set: Callable, movement_set: Callable,
    logger: Log) -> void
## End of stage 10: every owner once, so each holds its values before frame 1.
func hand_all() -> void
## R: builds the owner's record from the view and stores it with that owner's set_options.
func _on_options_changed(owner: StringName) -> void
func teardown() -> void

# For Combat presentation's first story (no record owns its interface yet).
class_name FeedbackOptions extends RefCounted
enum BrightEffects { FULL = 0, DIMMED = 1 }
var harm_numbers: bool
var view_kick: bool
var slowed_moments: bool
var bright_effects: FeedbackOptions.BrightEffects
## The kit's option (rule 50's last line).
var interface_motion: bool
static func from_options(view: OptionsView) -> FeedbackOptions

# ADR-0017's: ViewOptions (view_fov: int, view_bob: bool), static from_options(view: OptionsView),
# and Movement.set_options(options: ViewOptions), which only stores, read at step_view.
```

### Implementation Guidelines

1. Only `src/settings/` touches the two files, only through `SettingsDisk`. `UserSettingsDisk` may
   name `FileAccess.open`, `get_open_error`, `get_file_as_string`, `file_exists`, `store_string`,
   `flush`, `get_error`, `close`, `DirAccess.rename_absolute`, `remove_absolute`; ADR-0003 Decision
   9's barred list and its CI text check apply to `src/settings/` too. Log lines and the notice name
   files only as `user://<name>`; never `OS.get_user_data_dir()`, `ProjectSettings.globalize_path`
   or an absolute path (the engine's own error on a failed open is outside this).
2. Parse with `JSON.new().parse`; whole numbers and identifiers by ADR-0007 Decision 4's rules;
   never `has`, `in` or a key on an unconverted JSON number.
3. Every rename's `Error` is checked; a write follows Decision 6 exactly.
4. Handlers only mark; `step_settings` is the only emitter; `teardown` writes nothing.
5. `src/persistence/` never names `Settings`, `OptionsView` or these files; `src/settings/` never
   names `WorldState` or `SaveFile` (CI grep).
6. `OptionsEditor` goes only to the options and bindings screens' owner; `OptionsEditor`, `Settings`
   and `DisplayServer.window_set_` appear nowhere outside `src/settings/`, `src/app/` and that
   owner's factory file (ban check, ADR-0005 ask).
7. An owner's `from_options` lives in its folder and is the only code that spells its ids. Adding an
   option: a row, a field, a line in `from_options`; nothing in `src/settings/`.
8. A migration step comes in the commit that needs it, with a fixture of the old version in
   `tests/fixtures/settings/`.

## Alternatives Considered

### Alternative 1: one file for options and bindings

As § 4.2 said. One name, one write; but two owners with different strictness share one version and
one file, and one damaged byte costs both. **Rejected** (ruling 22).

### Alternative 2: `ConfigFile`, the engine's settings format

Built in, sections, plain text; but `ConfigFile.parse` ran an object's script in 4.7.2 (ADR-0003
Decision 9) and `save` writes in place, so a kill leaves half a file. **Rejected**: unsafe both ways.

### Alternative 3: owners hold `OptionsView` and read their own options

No App adapter, plain recording handlers; but it changes the `setup` or `_init` of six records,
needs a wire per owner for one signal and types Foundation into Presentation. **Rejected** (ruling
24). Kept as R3's fallback.

### Alternative 4: write on every change, at once

Nothing pending; but a dragged slider writes a file every frame (0.4 ms each, F7, more on a slow
disk) from inside `f2_input`, against ADR-0004's "F7 writes to disk". **Rejected**.

### Alternative 5: read the options with ADR-0007's `check_text`

One checker for data and options; but it needs five behaviours shipped data must not have: a
`FileSpec` built at run time from rows, absent fields left absent (set-ness), a wrong kind left
unset rather than defaulted, a list item dropped alone, dotted knob keys. Bending the strict
shipped-data checker for one lenient caller would weaken it for all. **Rejected** (ruling 28);
`check_text` stays for `bindings.json`, which is strict by Input's rule.

## Consequences

### Positive

- A file cut by a kill or a full disk is never the only copy (F4, F8); a newer build's file is
  kept on disk; an older bindings table is migrated.
- Options defined, ranged and defaulted in data; ADR-0007's checker stays strict.
- Owners keep their interfaces; Settings names no owner; everything unit-tested on a memory disk.

### Negative

- Two steps for Settings; one more App adapter and a notice script; a second, small reader.
- A crash loses up to `write_delay` of changes; an older build does not read a newer file.
- Moving to an older build and changing an option there, then back, leaves the newer build with the
  older build's options; its own are kept only as `<file>.from-schema-<N>`, which no build reads.

### Neutral

- Up to five files per kind (main, `.tmp`, `.bak`, `.damaged`, `.from-schema-<N>`).
- Settings' own two options are provisional until system 28 is designed.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| R1. Windows refuses a rename onto an existing file, or a program holds the file | Validation 17: a stopped write | The `.bak.old` path and Decision 6's removals cover a refused rename; a held file retries at the next change or close |
| R2. A power cut leaves zeros or old blocks; the read-back proves nothing about the disk | A main read as damaged after power loss | The `.bak`; trailing zeros already read as good (F5) |
| R3. The handout's calls are later judged commands | Review or the purity test | Alternative 3 |
| R4. A step fails on real players' files | Faults logged, players reset | Fixtures for every version (Validation 7) |
| R5. A later engine prints an error for the headless window calls | Test runs exit 3 | `EngineDisplayHost` skips them when `DisplayServer.get_name() == "headless"`, as ADR-0009's host |
| R6. A write takes a frame on a slow disk | A hitch after a change or at close | Once per burst, in `f7_between`; a thread only if a real machine shows it |
| R7. Two processes write at once | The last rename wins; each file whole | Accepted |
| R8. Language becomes an option before ADR-0016 | Text at stage 3 cannot read it | ADR-0016 reads `settings.json` early |

## GDD Requirements Addressed

Ids from `docs/architecture/requirements-baseline.md`, or marked new in the 2026-12-13 review
(ruling 29). This record does not claim them in `tr-registry.yaml`.

| Requirement | Source | How this record satisfies it |
|---|---|---|
| TR-feedback-019 | Combat presentation rule 50 | Four rows of `feedback_options.json` (Decisions 2, 10), stored (Decision 1), handed as `FeedbackOptions` with the kit's motion (Decision 8) |
| TR-input-019 (new in the 2026-12-13 review) | Input rule 7 last bullet, AC-36, Edge Cases | `bindings.json`, never a save (Decision 1, Guideline 5); neither file nor older copy readable gives defaults and one notice (Decision 4, ruling 32); a row naming a missing action or input dropped, the rest kept (Decision 3); an older table migrated (Decision 5) |
| TR-hud-021 | HUD rule 42 | The HUD's only stored value, `aim_mark`, is in the options file, never a save (Decisions 1, 10) |
| TR-flow-016, the option's part | Game flow, `pause_on_focus_loss` | A row, handed by `GameFlow.set_pause_on_focus_loss` (Decision 8) |
| TR-ui-012, the text size's part | Interface rule 36 | `ui.text_size` with its set flag (Decisions 3, 8) |
| TR-movement-014, the options' part | Party movement rule 19 | `movement.view_fov`, `movement.view_bob`, handed by `Movement.set_options` (Decisions 8, 10; ruling 24) |
| HUD `aim_mark` | HUD rule 39, Dependencies row 28 | A row, handed by `Hud.set_options` (Decisions 8, 10) |
| ADR-0011 Decision 2 | Interface options | `ui.text_size`, `plain_lettering`, `motion`, by `Kit.set_options` (Decision 8) |
| ADR-0012 `set_options` | Sound rules 4, 23 | Seven rows, handed before frame 1 and on each change (Decisions 8, 10) |
| ADR-0009 Decision 11, asks | Input | Name, version, migration (Decisions 1, 5); `saved_bindings_spec` at stage 4 (Decision 3); rows at stage 6; the handler records and the step asks (Decision 7) |
| ADR-0007 Decision 11, asks | Data | Rows registered by `extra_rows_file` with the slug rule (Decision 2); steps migrate; options read leniently by Settings' reader, bindings by `check_text` (Decision 3) |
| ADR-0002 | Rendering | Names no player option today; a later one is a row and a `DisplayHost` call (Decision 9) |
| Architecture § 4.2 row 28, § 5.1, § 15 | Architecture | `src/settings/`, `option`, `set_option`, `options_changed`; stage 4; two files (ruling 22) |

## Performance Implications

A write: 391 µs per 8.8 KB file (measured, container disk), once per change burst. The Boot read
of two files under 10 KB: inside that figure's parse (not measured alone). `step_settings` without
a change: one flag test; `option()`: a dictionary lookup, read only on a change (guessed, under
1 µs each). Memory under 50 KB (guessed).

## Migration Plan

None: no code exists. The first story builds `OptionDef`, `SettingsSchema`,
`settings_options.json`, `OptionsReader`, `Settings` with `MemorySettingsDisk` and Validation 1 to
13, `UserSettingsDisk`, version 1 of both files with empty chains, and the custom user folder in
`project.godot`. Each owner's story adds its options file and its `from_options`.

## Validation Criteria

Unit tests on the project's runner, with `MemorySettingsDisk`, `RecordingDisplayHost`,
`RecordingBindingsSource`, a manual clock and the test logger:

1. `OptionsReader`: an unknown name dropped; a number and a whole number out of range clamped; a
   fraction in a `whole`, `1e400`, a string for a flag, an unlisted or wrongly cased word each unset
   only that option; an `idents` list with one bad item keeps the others; a repeated `idents` item
   kept once, at its first place, before `max_items` counts; past `max_items` cut. `check_value`:
   `7` and `7.0` accepted for a whole; `NAN`, `INF` and `true` refused for a number.
2. `OptionsReader`: a repeated key reads the last value and reports one `WARNING` with its line; a
   top-level array and a missing `knobs` make the file damaged. `schema_of`: `"1"`, `1.5`, `0`,
   `-1`, `1e400` and a missing `schema` give -1; `2` with one step gives newer, for both files. A
   repeated key in `bindings.json` makes it damaged; a trailing comma in either file is a warning.
3. No files: every option unset with its default; no notice; no write in 600 frames.
4. Set values read back; `option_is_set` true for them only; a reset unsets.
5. Damaged main (cut, empty, an array, control bytes): a good `.bak` is used silently; with none,
   defaults and the "told" flag.
6. Newer main: `.bak` if good, else defaults and told; the next write keeps the newer text byte for
   byte as `.from-schema-<N>`, replacing an older copy.
7. Every fixture version in `tests/fixtures/settings/` migrates and reads clean; a bindings fixture
   keeps every row whose action exists; a step returning null gives defaults and one fault.
8. Bindings: a row naming a missing action or an unparsable input dropped, the rest handed on.
9. Writes, from six starting states (none; good; damaged; newer; good with `.bak`; a `.bak.old`
   left over), stopped after each step, with a rename failing at each call, a rename refused onto
   an existing name, and a full disk: a read then gives the new or the last good values, never
   defaults where a good file existed; no main, `.bak` or `.bak.old` a read could use is removed;
   with refused renames, writes still succeed when `.damaged` or `.from-schema-<N>` exist.
10. Five `set_option` calls over 0.4 s give one write 0.5 s after the last; after `closing_began`
    the next `store_step` writes at once; a stopped write retries no sooner than 5 s; `teardown`
    writes nothing.
11. `options_changed` only from `step_settings`, once per changed owner, never in a quiet frame;
    `set_option` emits nothing and returns false, with a log line, when refused.
12. Engine options: one `DisplayHost` call each at Boot and per change, none otherwise.
13. `OptionsHandout`: `hand_all` calls each of the seven owners once; `options_changed(&"ui")` hands
    the kit and Combat presentation only; `options_changed(&"movement")` hands Movement only.

Integration tests (CI, Linux):

14. `UserSettingsDisk` with root `user://test_settings/`: write, read back, rename onto an existing
    file, a missing folder, on the real engine.
15. Every shipped `<slug>_options.json` passes the row spec and the slug rule; each `from_options`
    reads only ids that exist; a whole-game Boot with no files reaches frame 1 with **every owner
    having received `set_options` (or, for Input, `_init`) with its defaults before frame 1**; the
    wiring test finds one connection on `options_changed` and Settings on `bindings_changed` and
    `closing_began`.
16. F8's kill run as a script: 20 kills, a good main or `.bak` in each.

On a real machine (manual, with a retained screenshot or log in `production/qa/evidence/`; stories
resting on them stay open until run):

17. Windows: rename onto an existing file; the file held open by another program; the kill run.
18. Windows and macOS: the user folder with the custom name.
19. A real display: window mode both ways (the kit lays out again, the pointer follows); vsync seen
    in frame times.
20. A damaged `bindings.json` and no `.bak` at start: one Notice over Title, default bindings.

## Related

ADR-0003, ADR-0004, ADR-0005, ADR-0006, ADR-0007, ADR-0009, ADR-0011, ADR-0012, ADR-0013, ADR-0016,
ADR-0017; GDDs: Combat presentation (rule 50), Input and bindings (rules 7, 13, AC-36), HUD (rules
39, 42), Interface foundation, Sound (rules 4, 23), Game flow, Party movement and camera (rule 19).

### Asks of other documents

Each ask is exact; "if refused" says what this record stands on.

- **Architecture**: § 4.2 row 28: `user://settings.json` and `user://bindings.json` (ruling 22),
  exposes `OptionsView` and `OptionsEditor`, consumes `settings_options` rows, `check_text` (bindings
  only) and `JsonScan`; § 5.1 stage 4 and the end of stage 10 (`hand_all`); § 6.5 the two steps;
  § 13.5 the new types; § 15 row (Proposed). If refused: the record governs (principle 11).
- **ADR-0004**: Decision 2's table lists `Settings.step_settings` in `f2_input` after
  `Kit.step_interface`, and `Settings.store_step` in `f7_between` after Save and load, before the
  benchmark's step and `App.close_if_asked` (ruling 23). If refused: none; ruling 23 grants it.
- **ADR-0005**: stage 4 builds `Settings(defs, knobs, data, disk, display, SettingsMigrations.shipped(),
  bindings_spec, logger)` and calls `load_files()`; stage 6 passes `settings.saved_binding_rows()`
  and `InputOptions.from_options(settings)` to `InputSystem` and calls
  `settings.bind_bindings(<App's BindingsSource adapter>)`; the end of stage 10 builds
  `OptionsHandout` and calls `hand_all()`, and passes `settings` as `OptionsEditor` only to the
  options and bindings screens' owner (system 35, when built); `OptionsView`, `OptionsEditor`,
  `SettingsDisk`, `DisplayHost`, `BindingsSource` join Decision 3's faked bases; the ban check
  refuses `OptionsEditor`, `Settings` and `DisplayServer.window_set_` outside `src/settings/`,
  `src/app/` and that owner's factory file; `Services.settings` keeps the type `Settings`. If
  refused (the ban check): Guideline 6 is held by review only.
- **ADR-0006**: catalogue rows `OptionsView | options_changed(owner: StringName) | f2_input |
  options handout R | all`; `closing_began` gains Settings R; `top_changed` gains settings notice
  D; Decision 4's "12 Settings (no frame step ...)" becomes "12 Settings (steps in `f2_input` and
  `f7_between`)" and the handout joins the wiring order after Settings; Decision 5 names
  `OptionsHandout._on_options_changed`, whose `set_options` calls only store, as recording (ruling
  24). If refused: none; ruling 24 grants it.
- **ADR-0007**: `RowSpec.key_slug_is_file_slug()` as ruling 27 grants (a dotted key's first part
  equals the slug of the file the row came from, the second owner's file for `extra_rows_file`
  rows); `JsonScan` may be used from `src/settings/`. If refused: the slug clause goes and
  Validation 15 alone guards it.
- **ADR-0009**: Decision 10: the Player knobs' starting values only in `input_options.json` rows,
  not in `input_knobs.json` (ruling 25); `InputOptions.from_options(view: OptionsView) ->
  InputOptions` in `src/input/`; option ids as Decision 10 of this record. If refused: none; ruling
  25 grants it.
- **ADR-0011**: `Kit.set_options(text_size: UiUnits.TextSize, text_size_set: bool,
  plain_lettering: bool, motion_on: bool)`, unset meaning formula 5; text keys
  `ui.settings.unreadable_options` and `ui.settings.unreadable_bindings`; `Notices.post` callable
  from `settings_notice.gd`'s deferred call. If refused: an unset size is handed as Standard, and the
  kit's formula 5 default is lost until the player picks.
- **ADR-0012**: `SoundOptions.from_options(view: OptionsView) -> SoundOptions` in `src/audio/`; a
  `check_across` that the volume rows' `hi` equals `volume_steps`. If refused: App's handout builds
  `SoundOptions` itself.
- **ADR-0016**: say whether the language is an option and how stage 3 reads it. If refused: the
  language is not an option.
- **ADR-0017**: `Movement.set_options(options: ViewOptions)` that only stores, read at `step_view`
  (last in `f4_stage`); `ViewOptions.from_options(view: OptionsView) -> ViewOptions` in
  `src/gameplay/movement/`; `Movement._init` and its keeper take no options (ruling 31). If refused:
  none; rulings 24 and 31 grant it.
- **Input GDD**: none: AC-36's reading is ruling R99 point 13 (ruling 32).
- **Combat presentation's first story**: `FeedbackOptions` as Key Interfaces and
  `CombatPresentation.set_options(options: FeedbackOptions)`, which only stores.
- **System 28's GDD** (when written): ratify the engine options, what "reset everything" covers,
  and the notice's words.

## Review record

Written 2026-12-13. Reviewed 2026-12-13 by the technical director (gate TD-ADR): CONCERNS, 4
blocking and 15 advisory. All taken, with the coordinator's rulings 17 to 32:

| # | Finding | How taken |
|---|---|---|
| 1 | Movement's options missing (ruling 24) | Decisions 8, 10; `movement_set`; Validation 13, 15; ADR-0017 ask; Boot by ruling 31 (no options in `_init`; `hand_all` before frame 1) |
| 2 | Slug check not expressible | Decision 2 cites `key_slug_is_file_slug()` (ruling 27); ADR-0007 ask |
| 3 | `check_text` cannot give Decision 3 | Ruling 28: Settings' own `OptionsReader`; Decision 3 rewritten; Alternative 5; Validation 1, 2; new probe F11 |
| 4 | Ids and quotes | Ids by ruling 29, TR-input-019 marked new; Sound and Interface quotes corrected |
| 5 | AC-36 and a good `.bak` | Ruling 32 (R99 point 13) cited in Decision 4; the newer-file Edge Case claim removed |
| 6 | "An action or input" | Decision 3 |
| 7 | Removals contradict "never removes" | Decision 6 step 3 |
| 8 | Stale `.tmp` and `.bak.old` | Decision 6 steps 1 and 5 |
| 9 | ADR-0003 departures | Decision 4, stated with reasons |
| 10 | The round trip | Consequences, Negative |
| 11 | Why cut JSON is never valid | Decision 5 |
| 12 | `get_error` after `flush` | `SettingsDisk.write_text`, Guideline 1 |
| 13 | `retry_delay` | 5 s in `settings_knobs.json` |
| 14 | Folders per platform | Decision 1, Engine Compatibility UNVERIFIED row; Validation 18 |
| 15 | Paths in log lines | Guideline 1 |
| 16 | Containment of `OptionsEditor` and window calls | Guideline 6; ADR-0005 ask |
| 17 | Dependencies and ruling citations | Depends On adds ADR-0013; ADR-0017 is under Enables (it depends on this record); rulings cited |
| 18 | Key Interfaces gaps | `SettingsRead` fields, `RecordingBindingsSource`, field doc comments, `ViewOptions` pointer |
| 19 | Manual criteria; probe output | Validation 17 to 20 marked manual with evidence; Last Verified says how to repeat F5 and F8 |

Confirming look, 2026-12-13, by the technical director: APPROVE (all four blocking findings closed); its new advisories N1 to N4 taken (N1 `schema_of` in Key Interfaces, Decision 4, Validation 2; N2 Decision 3, Validation 2; N3 `check_value`, Validation 1; N4 Decision 3, Validation 1). Decision 10 then given the full option ids and file paths of ADR-0009 and ADR-0012.

2026-12-13, integration look by the technical director over the seventeen records (APPROVE, eight
advisory faults, all taken by the coordinator in the reviewer's words): F6 the kit's `set_options` is no longer called an ask; F7 Decision 10's interface and HUD rows cite ADR-0011, which now names those files and ids.

2026-12-13, after acceptance: until the HUD, Combat presentation and Movement are built, App passes `Callable()` for `hud_set`, `feedback_set` and `movement_set`; `OptionsHandout` hands nothing for a slot whose Callable `is_null()`, and a slug's branch (its `from_options`) is added with its owner's class. The whole-game Boot test checks the null slots are exactly the owners on `BootStages.NOT_YET_BUILT` (ADR-0005's review record, ruling 2); ruled by the technical director.
