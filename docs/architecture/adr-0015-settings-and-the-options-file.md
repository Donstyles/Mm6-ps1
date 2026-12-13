# ADR-0015: Settings and the options file

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-13

## Last Verified

2026-12-13, Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf), agents' cloud container, Linux,
headless. Probes in the scratchpad (`probe-0015/`), not in the repository; names checked against
`godot --doctool` from the same binary. All MEASURED:

| Probe | What it showed |
|---|---|
| F1 write | `store_string` returns `true`; `get_error()` 0 after `flush` |
| F2 rename | `DirAccess.rename_absolute` onto an existing file: `OK`, the target holds the new text, the source is gone. Missing source: `FAILED` (1), target unchanged |
| F3 open | Missing folder: `null`, `get_open_error()` 7 (`ERR_FILE_NOT_FOUND`); a path under a file: 12 (`ERR_FILE_CANT_OPEN`); `get_file_as_string` of a missing file: `""` |
| F4 full disk | On a 64 KiB `tmpfs`, `store_string` of 200,000 bytes returned **`false`**, `get_error()` 13 (`ERR_FILE_CANT_WRITE`); the file was left **cut at 65,536 bytes** |
| F5 damaged | A cut object, an empty file, control bytes: `JSON.parse` error 43. A top-level array parses. A byte order mark is stripped. **Trailing NUL bytes**: `get_file_as_string` stops at the first, so `{}` then zeros reads as `{}`. Invalid UTF-8 prints "Unicode parsing error" (not a script error) |
| F6 text | `JSON.stringify(v, "\t", true)` sorts keys; `0.15` round-trips equal; whole numbers come back as `float` |
| F7 cost | Write `.tmp`, `flush`, read back, parse, two renames, for 8,835 bytes: **391 µs** mean of 50 |
| F8 kills | A loop of that cycle killed by `SIGKILL` at 20 times (0.5 to 4.3 s): **20 of 20** left a good main or `.bak` holding the last or one-before-last write; **11 of 20 had no main** (killed between the renames); one cut `.tmp` |
| F9 window | Headless, `window_set_mode(WINDOW_MODE_FULLSCREEN)` and `window_set_vsync_mode(VSYNC_DISABLED)` print nothing and change nothing |
| F10 folder | `OS.get_user_data_dir()`: `~/.local/share/godot/app_userdata/<config/name>`; with `use_custom_user_dir` and `custom_user_dir_name="folded_kingdom"`: `~/.local/share/folded_kingdom` |

Not measured: Windows; a power cut (`FileAccess` has no forced write); a real window's mode and
vsync; two game processes writing at once.

## Decision Makers

The architecture coordinator and this record's author (lead programmer). The owner has delegated
these decisions and may overrule any. Reviews are in the Review record.

## Summary

Settings (system 28, `src/settings/`) keeps option values in `user://settings.json` and key
bindings in `user://bindings.json`, each in ADR-0007's shape with `schema` as its version, migrated
by a chain of steps and then checked by `DataCatalog.check_text`. Every option is a row of its
owner's `<slug>_options.json`, which gives its kind, range and default; Settings stores only what
the player set, clamps a number out of range, unsets a value of the wrong kind and drops an unknown
name. A file is written by ADR-0003's method (`.tmp`, read back, renames, one older copy) from a
step in `f7_between`, `write_delay` after the last change or at once on closing; a missing, damaged
or newer file never stops the game. Owners never hold Settings: App's `OptionsHandout` hears
`options_changed(owner)` and hands each owner its typed options through the `set_options` calls
their records already name; window mode and vsync reach the engine through a `DisplayHost`.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (files), Platform (window) |
| **Knowledge Risk** | LOW for files (architecture § 4.2 row 28); `breaking-changes.md`: `FileAccess.store_*` return `bool` since 4.4 (used, F1, F4). MEDIUM for the window calls: no reference page; probed headless only |
| **References Consulted** | `VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/ui.md`; the doctool class list (names and enums; its descriptions are empty) |
| **Post-Cutoff APIs Used** | `store_string -> bool` (F1, F4); `@abstract` (ADR-0005). `FileAccess`, `DirAccess.rename_absolute`, `JSON`, `DisplayServer.window_set_mode`, `window_set_vsync_mode` are older and probed here |
| **Avoided** | `ConfigFile` (makes objects, ADR-0003 Decision 9; writes in place); `ProjectSettings.set_setting` or `save_custom` at run time (ADR-0005); writing a main file in place; `DirAccess.copy` for the older copy |
| **Verification Required** | Validation 15 to 18 on a real machine |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0003 (write method), ADR-0004, ADR-0005, ADR-0006, ADR-0007, ADR-0009, ADR-0011, ADR-0012; all Proposed |
| **Enables** | The option stories of Input, the kit, HUD, Sound, Game flow, Combat presentation; system 35's options and bindings screens; system 42 (its options are rows) |
| **Blocks** | Any story that stores an option or a binding |
| **Ordering Note** | No record calls an interface of this one that it must wait for: no cycle. What this record needs of others is an ask (Related). The language option is ADR-0016's (Text loads at stage 3, before Settings) |

## Context

### Problem Statement

Four records hand work here: ADR-0007 (options are checked rows; `check_text` migrates nothing),
ADR-0009 (the bindings file's name, version, migration; an older table migrated, never discarded),
ADR-0011 (three options), ADR-0012 (seven). The HUD keeps `aim_mark`, Game flow
`pause_on_focus_loss`, Combat presentation four options. Nothing can store them until this exists.

### Current State

No code. Architecture § 4.2 row 28: `src/settings/`, `user://settings.json`, `option`,
`set_option`, `options_changed`; § 5.1: Boot stage 4. ADR-0006 gives Settings no frame step.
System 28 has no GDD; this record does not design the screen.

### Constraints

- Options are per machine, never in a save: Input rule 7, HUD rule 42.
- No autoloads or lookup (ADR-0005); handlers record or defer, only App connects (ADR-0006).
- Defaults are data, never literals in code (ADR-0007 Decision 5).
- Settings is Foundation and names no Presentation class (architecture § 3.3).
- A kill or a full disk never leaves the player with half a file and no older copy.

### Requirements

Read at stage 4, bindings to `InputSystem` at stage 6 (review rulings, Name 9); an outcome for a
missing, damaged, older and newer file; per-option outcomes for bad values; every owner's options
delivered at Boot and on change, engine options to the engine; unit tests with no file I/O.

## Decision

### 1. Two files in the user folder

```json
{"schema": 1, "knobs": {"feedback.harm_numbers": true, "sound.master_volume": 7}}
{"schema": 1, "rows": [{"action": "attack", "device": "keys", "slot": 1, "inputs": ["key:F"]}]}
```

`user://settings.json` (a knobs-shaped file of option values) and `user://bindings.json` (ADR-0009
Decision 11's rows), UTF-8 JSON in ADR-0007's shapes so `check_text` reads them unchanged. Two
because a damaged or newer bindings file then costs the player only the bindings (Input's Edge
Case), each file migrates on its own, and each is written only when its part changed; one file
would need its parts re-encoded for `check_text`, with error lines pointing at text not on the
disk. This **departs** from architecture § 4.2 row 28, which names one file (ask).

The first story sets `application/config/use_custom_user_dir` with `custom_user_dir_name`
`folded_kingdom` (F10), so the files do not move when `config/name` changes. Nothing of this record
is written into a save, and Save and load never reads these files (Guideline 5).

### 2. An option is a row of its owner's options table

`SettingsSchema` (slug `settings`) declares the table `settings_options`
(`table_file(&"settings_options", 1, true, rows, OptionDef.from_row)`); its own rows are Decision
9's. Every other owner adds its rows with ADR-0007 Decision 2's second-owner line in its own schema,
`extra_rows_file(&"feedback_options", 1, true, &"settings_options")`. **That line is the
registration**: no run-time call. Rows are checked at stage 2 by Settings' `RowSpec`:

| Field | Kind | Meaning |
|---|---|---|
| `id` | `dotted_key`, the key | `<owner slug>.<name>`; a row check refuses a slug other than the file's |
| `kind` | `word`: `whole`, `number`, `flag`, `word`, `idents` | `idents`: a list of identifiers (Input's toggled actions) |
| `lo`, `hi` | `number`, `nullable()` | Required for `whole` and `number` |
| `words` | `list_of` `ident` | Two or more, for `word` |
| `default_number`, `default_flag`, `default_word`, `default_idents` | that kind, `nullable()` | Exactly the one for `kind`, in range or listed (row check) |
| `max_items` | `whole`, optional 0 | For `idents` |

**A default comes from the owner's row, one source**: never code, never a second file. ADR-0009
Decision 10 also puts Input's Player knobs' starting values in `input_knobs.json`; this record asks
that they live only in `input_options.json` (ask). A limit that must equal a knob (Sound's volumes,
0 to `volume_steps`) is written in the row and the owner's schema adds a `check_across`.

### 3. What a stored value does when it is read

At stage 4 Settings builds one `FileSpec` from the loaded `OptionDef`s: per row an optional field
of its kind with the row's default, numbers `on_bad(CLAMP)`. `check_text` then applies ADR-0007
Decision 5:

| Case | Outcome |
|---|---|
| A name no row has | **Dropped**, one `WARNING`; gone at the next write |
| A number out of range | **Clamped** to the nearer end, `CLAMPED` (Sound formula 1: "brought to its nearest end") |
| Wrong kind, a word not listed, a fraction in a `whole` | **That option unset**, its default holds, `REFUSED`; never rounded |
| An `idents` item not an identifier | That item dropped; the owner drops items it does not know |
| Absent | Unset |

Settings remembers which options are **set**. `option_is_set` tells "the player chose Standard"
from "never chosen": the kit's text size, unset, follows formula 5 on every resize (ADR-0011
Decision 2). A reset unsets. `set_option` checks by the same row: out of range is held and stored;
an unknown name or wrong kind is refused (`false`, a log line).

`bindings.json` is checked with `InputSchema.saved_bindings_spec(actions, version)`, which App
builds at stage 4 from the stage 2 `ActionDef`s and hands to Settings (Settings names no Input
class). A row naming an action that no longer exists is dropped and the rest kept (ADR-0009).

### 4. The states of a file, and what a read does

Per file, as ADR-0003 Decision 8: **good** (an object with a whole `schema` from 1 to this build's
version that migrates and passes `check_text`), **newer** (`schema` a whole number above this
build's), **damaged** (opens and fails any other check, a top-level array included, F5),
**unreadable** (exists, cannot be opened) or **missing**. Trailing NUL bytes after whole JSON read
as good (F5). A read tries main, then `.bak`, then `.bak.old`; never `.tmp`, `.damaged` or
`.from-schema-<N>`; and never writes, renames or removes.

| Main | A read gives | Told once |
|---|---|---|
| good | main | no |
| missing | `.bak` if good, else defaults | only if a `.bak` existed and was not good |
| damaged or unreadable | `.bak` if good, else defaults | if defaults are used |
| newer | `.bak` if good (the newer build moved this build's file there), else defaults | if defaults are used |

"Told once" is Input AC-36's one notice: App's `settings_notice.gd`, built like ADR-0007's data
report notice but in every build, posts one Notice over the first base mode (text keys
`ui.settings.unreadable_options`, `ui.settings.unreadable_bindings`). A damaged main with a good
`.bak` is only logged: at most the last change is lost. **Nothing here stops Boot.**

### 5. Versions and migration

A file's version is its `schema`. Each file has a chain of steps in `src/settings/migrations/`
(`options_steps.gd`, `bindings_steps.gd`): step `n` is a `static func` from the parsed `Dictionary`
of version `n` to `n + 1`, carrying frozen copies of the names it needs, never reading live rows
(ADR-0003 Decision 10's rule). **This build's version is the number of steps plus 1**, so the two
cannot drift. Settings runs the steps from the file's version, re-encodes, then `check_text`.

| Change | Step? |
|---|---|
| Option or action added; a range narrowed; an option removed | No: default, clamp, or dropped as unknown |
| Option renamed, kind or meaning changed | Yes |
| Action renamed, split or merged; an input's text form changed | Yes. **An older bindings table is migrated, never discarded** (ADR-0009): a step may drop only a row for something removed |

A step that returns null makes the file damaged, logged as a fault (fixtures catch it first,
Validation 5). Unlike ADR-0003 there is no header and no checksum: cut JSON is never valid (an
object needs its closing brace, F5, F8), and a checksum would only make a hand-edited file
unreadable.

**A newer file is not read and never lost**: the next write renames it to
`<file>.from-schema-<N>`, replacing an older such copy. ADR-0003 refuses the write when a copy is
already kept; for options that would leave a player who moves between two builds unable to store
anything, while losing an older copy of another build's options costs a minute.

### 6. How a file is written

Per file, from `store_step` (Decision 7), through `SettingsDisk`:

0. Encode with `JSON.stringify(body, "\t", true)`: only set options, or the rows.
1. Write `<file>.tmp`. Open fails: stop. `store_string` `false` (full disk, F4): close, remove the
   `.tmp`, stop. Then `flush`, `close`.
2. Read it back; not byte for byte the text: stop.
3. Move main by its state: good onto `.bak`; damaged onto `.damaged` (one kept); newer onto
   `.from-schema-<N>`; unreadable: stop, change nothing; missing: nothing. If the rename onto
   `.bak` fails while a `.bak` exists, ADR-0003's way: `.bak` to `.bak.old`, main to `.bak`, then
   remove `.bak.old`; if the second rename fails, `.bak.old` back and stop.
4. Rename `.tmp` onto main. Fails: stop; the `.bak` is the newest good file (F8).

Every rename's `Error` is checked; a write never removes a main, `.bak` or newer copy; the older
copy is a rename of data on the disk, never a copy. A stopped write is logged (`warn`), stays dirty
and is retried at the next change or at close, at most once per `retry_delay`; the player is not
told, since the last good file is still there.

### 7. When it is written

`set_option` marks the settings file dirty; `bindings_changed` (Settings R) marks bindings dirty.
`store_step(clocks)`, in `f7_between` after Save and load and before the benchmark's step and
`App.close_if_asked` (rulings, Name 16), writes a dirty file once `clocks.interface_time()` is
`write_delay` (0.5 s, `settings_knobs.json`) past its last change, so a dragged slider writes once.
For bindings it first asks `BindingsSource.saved_bindings(out)` (ADR-0009: the handler records, the
step asks). On `closing_began` (Settings R) the next `store_step` writes everything dirty at once,
in the closing frame, before teardown. Nothing is written at Boot or on a read. A crash loses at
most `write_delay` of changes.

### 8. How a change reaches its owner

Owners never hold Settings, and Settings names no owner class. `set_option` emits nothing.
`Settings.step_settings(clocks)`, in `f2_input` after `Kit.step_interface` (where the options screen
calls `set_option`), applies Settings' engine options (Decision 9) and emits
`options_changed(owner: StringName)` once per changed owner, in slug order; nothing in a frame
without a change. The signal is declared on `OptionsView`. **Its one listener is App's
`OptionsHandout`** (R), whose `_on_options_changed(owner)` reads the view (queries only), builds the
owner's typed record with the owner's static `from_options(view)` and hands it with the call the
owner's record already names; each call only stores for the owner's next step:

| Slug | Hand-over | Heard |
|---|---|---|
| `input` | `InputSystem.set_options(InputOptions.from_options(view))` (ADR-0009) | next frame's `read_input` |
| `ui` | `Kit.set_options(text_size, plain_lettering, motion_on)` (ADR-0011), plus whether the size is set (ask) | next `step_interface` |
| `hud` | `Hud.set_options(aim_mark)` (ADR-0011) | its next `present` |
| `sound` | `Sound.set_options(SoundOptions.from_options(view))` (ADR-0012) | same frame, F6 |
| `feedback`, and `ui` (motion) | `CombatPresentation.set_options(FeedbackOptions.from_options(view))` | same frame, F6 |
| `flow` | `GameFlow.set_pause_on_focus_loss(on)` (ADR-0004) | next focus loss |

Since these calls change nothing another module can read until the owner's step, the handler
records in ADR-0006's sense (an ask names this adapter). At Boot, `InputSystem._init` takes
`InputOptions.from_options(settings)` and the rows at stage 6, and App calls `handout.hand_all()`
at the end of stage 10, so every owner holds its values before frame 1. A change on the options
screen is heard in the same frame or the next (Interface: "applied at once"; Sound rule 4).

### 9. Options that are the engine's

Settings' own rows, provisional until system 28 is designed: `settings.window_mode` (`word`:
`windowed`, `fullscreen`) and `settings.vsync` (`flag`, default on, as ADR-0013 keeps vsync on in
play). Settings applies them through `DisplayHost` after the stage 4 read and in `step_settings` on
a change, never each frame. `EngineDisplayHost` (in `src/settings/`, allowed to reach the window)
maps them to `WINDOW_MODE_WINDOWED`, `WINDOW_MODE_FULLSCREEN` (the borderless kind: from memory, not
verified) and `VSYNC_ENABLED` or `VSYNC_DISABLED`. Headless these are silent no-ops (F9), so
whole-game tests use the real host. After a change the kit lays out again from `WindowSize`
(ADR-0011) and Input follows `window_fills_screen()` (ADR-0009 Decision 12). The benchmark sets
vsync itself (ADR-0013); Settings never re-applies without a change. A render option added later
(ADR-0002 Decision 8: "Settings may later offer others") is one row and one `DisplayHost` call.

### 10. The options known today

Names and choices only; defaults and ranges are the GDDs', written in the rows.

| File | Options | GDD |
|---|---|---|
| `feedback_options.json` | `harm_numbers`, `view_kick`, `slowed_moments` (flags); `bright_effects` (`full`, `dimmed`) | Combat presentation rule 50 |
| `ui_options.json` | `text_size` (`standard`, `large`, `largest`; often unset); `plain_lettering`, `motion` (flags) | Interface rules 35, 36; ADR-0011 Decision 2 |
| `hud_options.json` | `aim_mark` (`when_aiming`, `always`) | HUD rule 39, Dependencies row 28 |
| `sound_options.json` | five volumes (whole, 0 to `volume_steps`); `output_mode` (`stereo`, `mono`); `mute_in_background` (flag) | Sound rules 4, 23 |
| `input_options.json` | `dz_inner_left`, `dz_inner_right`, `look_sens_stick`, `look_sens_mouse`, `vibration_strength` (numbers); four `invert_<axis>_<device>` and `vibration_enabled` (flags); `toggles` (idents) | Input Tuning Knobs (Player), rule 13 |
| `flow_options.json` | `pause_on_focus_loss` (flag) | Game flow Tuning Knobs |
| `settings_options.json` | `window_mode`, `vsync` | provisional (Decision 9) |

### Architecture Diagram

```
Stage 2  DataCatalog: settings_options + each <slug>_options.json -> Array[OptionDef]
Stage 4  Settings(...).load_files(): main | .bak | .bak.old -> migrate -> check_text; DisplayHost
Stage 6  InputSystem(..., InputOptions.from_options(settings), settings.saved_binding_rows(), ...)
         settings.bind_bindings(App's BindingsSource adapter)
Stage 10 OptionsHandout(view, owners' set_options Callables).hand_all()
Frame    f2_input:   Kit.step_interface (screen: set_option) -> Settings.step_settings
                       -> options_changed(owner) -> handout -> owner.set_options (stored)
         f7_between: Save and load -> Settings.store_step (.tmp, check, main->.bak, .tmp->main)
```

### Key Interfaces

```gdscript
# src/settings/option_def.gd: one row of settings_options, sealed (ADR-0007 Decision 7).
class_name OptionDef extends RefCounted
enum Kind { WHOLE = 0, NUMBER = 1, FLAG = 2, WORD = 3, IDENTS = 4 }
var id: StringName              ## "<owner>.<name>"
var owner_slug: StringName
var kind: OptionDef.Kind
var lo: float
var hi: float
var words: Array[StringName]
var max_items: int
var default_value: Variant      ## int, float, bool, StringName or Array[StringName] by kind
static func from_row(row: Dictionary) -> OptionDef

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

# src/settings/options_editor.gd: held by the options screens. Faked by RecordingOptionsEditor.
@abstract class_name OptionsEditor extends OptionsView
## Decision 3's check; out of range is held. False and a log line if unknown or the wrong kind.
## Emits nothing; heard at this frame's step_settings.
@abstract func set_option(option_name: StringName, value: Variant) -> bool
@abstract func reset_option(option_name: StringName) -> void   ## unsets
@abstract func reset_owner(owner_slug: StringName) -> void
@abstract func reset_all() -> void                            ## options only; bindings are Input's
@abstract func option_def(option_name: StringName) -> OptionDef
@abstract func option_names(owner_slug: StringName, out: Array[StringName]) -> void

# src/settings/settings_disk.gd. UserSettingsDisk(root: String); MemorySettingsDisk in tests,
# which can fail the n-th rename, refuse a rename onto an existing name, cut a write as a full
# disk (F4), or make a file unreadable.
@abstract class_name SettingsDisk extends RefCounted
@abstract func exists(file_name: String) -> bool
## OK, ERR_FILE_NOT_FOUND or ERR_FILE_CANT_OPEN; the text in out[0].
@abstract func read_text(file_name: String, out: PackedStringArray) -> Error
## Open, store_string, flush, close. On a false store, removes the file: ERR_FILE_CANT_WRITE.
@abstract func write_text(file_name: String, text: String) -> Error
@abstract func rename(from_name: String, to_name: String) -> Error
@abstract func remove(file_name: String) -> Error

# src/settings/display_host.gd. EngineDisplayHost; RecordingDisplayHost in tests.
@abstract class_name DisplayHost extends RefCounted
@abstract func set_window_mode(mode: StringName) -> void   ## &"windowed" or &"fullscreen"
@abstract func set_vsync(on: bool) -> void

# src/settings/bindings_source.gd. App's adapter over InputSystem.saved_bindings.
@abstract class_name BindingsSource extends RefCounted
@abstract func saved_bindings(out: Array[Dictionary]) -> void

# src/settings/settings_migrations.gd. Tests pass their own chains.
class_name SettingsMigrations extends RefCounted
func _init(options_steps: Array[Callable], bindings_steps: Array[Callable]) -> void
func options_version() -> int      ## options_steps.size() + 1
func bindings_version() -> int
## A migrated copy, or null when a step fails.
func migrate_options(body: Dictionary, from_version: int) -> Variant
func migrate_bindings(body: Dictionary, from_version: int) -> Variant
static func shipped() -> SettingsMigrations

# src/settings/settings_read.gd: what load_files found (source of each file, the two "told"
# flags of Decision 4, the ValidationReport); read by the notice and the log.
class_name SettingsRead extends RefCounted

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
func step_settings(clocks: ClockView) -> void   # step, f2_input, after Kit.step_interface
func store_step(clocks: ClockView) -> void      # step, f7_between, after Save and load
func _on_bindings_changed() -> void             # R: marks bindings dirty
func _on_closing_began() -> void                # R: write at the next store_step
func teardown() -> void                         # writes nothing, emits nothing

# src/app/options_handout.gd: App's one listener of options_changed.
class_name OptionsHandout extends RefCounted
## Callables of the owners' set_options methods only (ADR-0005 Decision 3 rule 4).
func _init(view: OptionsView, input_set: Callable, kit_set: Callable, hud_set: Callable,
    sound_set: Callable, feedback_set: Callable, flow_set: Callable, logger: Log) -> void
func hand_all() -> void                              ## end of stage 10
func _on_options_changed(owner: StringName) -> void  ## R
func teardown() -> void

# For Combat presentation's first story (no record owns its interface yet).
class_name FeedbackOptions extends RefCounted
enum BrightEffects { FULL = 0, DIMMED = 1 }
var harm_numbers: bool
var view_kick: bool
var slowed_moments: bool
var bright_effects: FeedbackOptions.BrightEffects
var interface_motion: bool       ## the kit's option (rule 50's last line)
static func from_options(view: OptionsView) -> FeedbackOptions
```

### Implementation Guidelines

1. Only `src/settings/` touches the two files, only through `SettingsDisk`. `UserSettingsDisk` may
   name `FileAccess.open`, `get_open_error`, `get_file_as_string`, `file_exists`, `store_string`,
   `flush`, `close`, `DirAccess.rename_absolute`, `remove_absolute`; ADR-0003 Decision 9's barred
   list and its CI text check apply to `src/settings/` too.
2. Parse with `JSON.new().parse`; a top level that is not an object is damaged. Whole numbers by
   ADR-0007 Decision 4; never `has`, `in` or a key on an unconverted JSON number.
3. Every rename's `Error` is checked; a write follows Decision 6 exactly.
4. Handlers only mark; `step_settings` is the only emitter; `teardown` writes nothing.
5. `src/persistence/` never names `Settings`, `OptionsView` or these files; `src/settings/` never
   names `WorldState` or `SaveFile` (CI grep).
6. An owner's `from_options` lives in its folder and is the only code that spells its ids. Adding an
   option: a row, a field, a line in `from_options`; nothing in `src/settings/`.
7. A migration step comes in the commit that needs it, with a fixture of the old version in
   `tests/fixtures/settings/`.

## Alternatives Considered

### Alternative 1: one file for options and bindings

As § 4.2 says. One name, one write; but each part must be re-encoded for `check_text`, error lines
point at text not on the disk, one damaged byte costs both, and two owners share one version.
**Rejected**: two files are simpler to check, migrate and recover.

### Alternative 2: `ConfigFile`, the engine's settings format

Built in, sections, plain text; but `ConfigFile.parse` ran an object's script in 4.7.2 (ADR-0003
Decision 9) and `save` writes in place, so a kill leaves half a file. **Rejected**: unsafe both ways.

### Alternative 3: owners hold `OptionsView` and read their own options

No App adapter, plain recording handlers; but it changes the `setup` or `_init` of five records,
needs five wires for one signal and types Foundation into Presentation. **Rejected**: the owners'
existing `set_options` and one listener do the job. Kept as R3's fallback.

### Alternative 4: write on every change, at once

Nothing pending; but a dragged slider writes a file every frame (0.4 ms each, F7, more on a slow
disk) from inside `f2_input`, against ADR-0004's "F7 writes to disk". **Rejected**.

## Consequences

### Positive

- A file cut by a kill or a full disk is never the only copy (F4, F8); a newer build's file is
  kept; an older bindings table is migrated.
- One checker for data and options; options defined, ranged and defaulted in data.
- Owners keep their interfaces; Settings names no owner; everything unit-tested on a memory disk.

### Negative

- Two steps where ADR-0006 said none; one more App adapter and a notice script.
- A crash loses up to `write_delay` of changes; an older build does not read a newer file.
- Input's Player defaults move from `input_knobs.json` to `input_options.json`.

### Neutral

- Up to five files per kind (main, `.tmp`, `.bak`, `.damaged`, `.from-schema-<N>`).
- Settings' own two options are provisional until system 28 is designed.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| R1. Windows refuses a rename onto an existing file, or a program holds the file | Validation 15: a stopped write | The `.bak.old` path covers a refused rename; a held file retries at the next change or close |
| R2. A power cut leaves zeros or old blocks | A main read as damaged after power loss | The `.bak`; trailing zeros already read as good (F5) |
| R3. The handout's `set_options` calls are judged commands (ADR-0006 Decision 5) | Review or the purity test | Alternative 3 |
| R4. A step fails on real players' files | Faults logged, players reset | Fixtures for every version (Validation 5) |
| R5. A later engine prints an error for the headless window calls | Test runs exit 3 | `EngineDisplayHost` skips them when `DisplayServer.get_name() == "headless"`, as ADR-0009's host |
| R6. A write takes a frame on a slow disk | A hitch after a change or at close | Once per burst, in `f7_between`; a thread only if a real machine shows it |
| R7. Two processes write at once | The last rename wins; each file whole | Accepted |
| R8. Language becomes an option before ADR-0016 | Text at stage 3 cannot read it | ADR-0016 reads `settings.json` early |

## GDD Requirements Addressed

| Requirement | Source | How this record satisfies it |
|---|---|---|
| TR-feedback-019 | Combat presentation rule 50 | Four rows of `feedback_options.json` (Decisions 2, 10), stored (Decision 1), handed as `FeedbackOptions` with the kit's motion (Decision 8) |
| TR-input-019 | Input rule 7 last bullet, AC-36 | `bindings.json`, never a save (Decision 1, Guideline 5); unreadable gives defaults and one notice (Decision 4); a row naming a missing action dropped, the rest kept (Decision 3); an older table migrated (Decision 5) |
| TR-hud-021 | HUD rule 42 | The HUD's only stored value, `aim_mark`, is in the options file, never a save (Decisions 1, 10) |
| HUD `aim_mark` | HUD rule 39, Dependencies row 28 | A row, handed by `Hud.set_options` (Decisions 8, 10) |
| ADR-0011 Decision 2 | Interface options | `ui.text_size` with its set flag, `plain_lettering`, `motion`, by `Kit.set_options` (Decisions 3, 8) |
| ADR-0012 `set_options` | Sound rules 4, 23 | Seven rows, handed at Boot and on each change (Decisions 8, 10) |
| ADR-0009 Decision 11, asks | Input | Name, version, migration (Decisions 1, 5); `saved_bindings_spec` at stage 4 (Decision 3); rows at stage 6; the handler records and the step asks (Decision 7) |
| ADR-0007 Decision 11, asks | Data | Checked rows registered by `extra_rows_file` (Decision 2); steps migrate, `check_text` checks (Decision 5); bad values (Decision 3) |
| ADR-0002 | Rendering | Names no player option today; a later one is a row and a `DisplayHost` call (Decision 9) |
| `pause_on_focus_loss` | Game flow Tuning Knobs | A row, handed by `GameFlow.set_pause_on_focus_loss` (Decision 8) |
| Architecture § 4.2 row 28, § 5.1, § 15 | Architecture | `src/settings/`, `option`, `set_option`, `options_changed`; stage 4; one file became two (asked) |

## Performance Implications

A write: 391 µs per 8.8 KB file (measured, container disk), once per change burst. The Boot read
of two files under 10 KB: inside that figure's parse (not measured alone). `step_settings` without
a change: one flag test; `option()`: a dictionary lookup, read only on a change (guessed, under
1 µs each). Memory under 50 KB (guessed).

## Migration Plan

None: no code exists. The first story builds `OptionDef`, `SettingsSchema`,
`settings_options.json`, `Settings` with `MemorySettingsDisk` and Validation 1 to 11,
`UserSettingsDisk`, version 1 of both files with empty chains, and the custom user folder in
`project.godot`. Each owner's story adds its options file and its `from_options`.

## Validation Criteria

Unit tests on the project's runner, with `MemorySettingsDisk`, `RecordingDisplayHost`, a recording
`BindingsSource`, a manual clock and the test logger:

1. No files: every option unset with its default; no notice; no write in 600 frames.
2. Bad values: an unknown name dropped (absent after the next write); numbers out of range clamped;
   a fraction in a `whole`, an unlisted word, a string for a flag each unset only that option.
3. Damaged main (cut, empty, an array, control bytes): a good `.bak` is used silently; with none,
   defaults and the "told" flag.
4. Newer main: `.bak` if good, else defaults and told; the next write keeps the newer text byte for
   byte as `.from-schema-<N>`, replacing an older copy.
5. Every fixture version in `tests/fixtures/settings/` migrates and checks clean; a bindings fixture
   keeps every row whose action exists; a step returning null gives defaults and one fault.
6. Bindings: a row naming a missing action dropped, the rest handed on (AC-36).
7. Writes, from six starting states (none; good; damaged; newer; good with `.bak`; a `.bak.old`
   left over), stopped after each step, with a rename failing at each call, a rename refused onto
   an existing name, and a full disk: a read then gives the new or the last good values, never
   defaults where a good file existed, and no main, `.bak` or newer copy is removed.
8. Five `set_option` calls over 0.4 s give one write 0.5 s after the last; after `closing_began`
   the next `store_step` writes at once; `teardown` writes nothing.
9. `options_changed` only from `step_settings`, once per changed owner, never in a quiet frame;
   `set_option` emits nothing and returns false, with a log line, when refused.
10. Engine options: one `DisplayHost` call each at Boot and per change, none otherwise.
11. `OptionsHandout`: `hand_all` calls each owner once; `options_changed(&"ui")` hands the kit and
    Combat presentation only.

Integration tests:

12. `UserSettingsDisk` with root `user://test_settings/`: write, read back, rename onto an existing
    file, a missing folder, on the real engine.
13. Every shipped `<slug>_options.json` passes the row spec; each `from_options` reads only ids
    that exist; a whole-game Boot with no files reaches frame 1 with every owner on its defaults;
    the wiring test finds one connection on `options_changed` and Settings on `bindings_changed`
    and `closing_began`.
14. F8's kill run as a script on CI's Linux: 20 kills, a good main or `.bak` in each.

On a real machine:

15. Windows: rename onto an existing file; the file held open by another program; the kill run.
16. Windows: the user folder with the custom name.
17. A real display: window mode both ways (the kit lays out again, the pointer follows); vsync seen
    in frame times.
18. A damaged `bindings.json` at start: one Notice over Title, default bindings.

## Related

ADR-0003, ADR-0004, ADR-0005, ADR-0006, ADR-0007, ADR-0009, ADR-0011, ADR-0012, ADR-0013, ADR-0016;
GDDs: Combat presentation (rule 50), Input and bindings (rules 7, 13, AC-36), HUD (rules 39, 42),
Interface foundation, Sound (rules 4, 23), Game flow.

### Asks of other documents

- **Architecture**: § 4.2 row 28: two files, `OptionsView` and `OptionsEditor`; § 13.5 the new
  types; § 15 row (Proposed).
- **ADR-0004**: `Settings.step_settings` in `f2_input` after `Kit.step_interface`;
  `Settings.store_step` in `f7_between` after Save and load, before the benchmark's step.
- **ADR-0005**: stage 4 builds `Settings` and calls `load_files()`; stage 6 hands
  `saved_binding_rows()` and `InputOptions.from_options(settings)` to `InputSystem` and calls
  `bind_bindings`; stage 10 ends with `OptionsHandout.hand_all()`; `OptionsView`, `OptionsEditor`,
  `SettingsDisk`, `DisplayHost`, `BindingsSource` among the faked bases.
- **ADR-0006**: Settings has two steps; rows `OptionsView | options_changed(owner: StringName) |
  f2_input | options handout R | all`, Settings R on `closing_began`, settings notice D on
  `top_changed`; the handout's `set_options` calls named as recording.
- **ADR-0007**: confirm a `FileSpec` used only by `check_text` needs no record maker (as ADR-0009's
  spec assumes) and an unknown key is absent from the checked `Dictionary`.
- **ADR-0009**: Player knobs' defaults only in `input_options.json`; `InputOptions.from_options`.
- **ADR-0011**: `Kit.set_options` carries whether the text size is set; the notice's two text keys.
- **ADR-0012**: `SoundOptions.from_options`; volumes checked against `volume_steps`.
- **ADR-0016**: whether the language is an option, and how stage 3 reads it.
- **Combat presentation's first story**: `FeedbackOptions`, `CombatPresentation.set_options`.
- **System 28's GDD**: ratify the engine options, "reset everything", the notice's words.

## Review record

Written 2026-12-13; not yet reviewed.
