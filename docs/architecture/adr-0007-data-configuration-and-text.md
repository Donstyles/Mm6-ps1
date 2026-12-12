# ADR-0007: Data, configuration and text

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-12

## Last Verified

2026-12-12, against Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf) in the agents' cloud
container, Linux x86_64, headless. Probes are outside the repository, in
`/tmp/claude-0/s/486740622801/scratchpad/arch/probe-0007/proj/` (its own `project.godot`), run with
`timeout 120 godot --headless --path <folder> -s <probe>.gd`. Measured: how `JSON` reads
numbers, repeated keys, trailing commas and comments, and its error line (`json_probe.gd`);
JSON's reading of short decimals (`dec_probe.gd`, `dec6.gd`); three forms of read-only record,
read-only arrays, the cost of 1,000 rows as records and as dictionaries, and a duplicate-key scan
(`rec_probe.gd`, `rec3_probe.gd`, `perf_probe.gd`, `act_use.gd`); `TranslationServer` with
`Translation` objects made in code, and `String.format` (`tr_probe.gd`); every public name below
against `Object`, `RefCounted`, `Node` and `Resource` (`names_probe.gd`). **An export**: 4.7.2
export templates are installed in the container; the probe project was exported for Linux twice
(`--export-debug`, default "all resources" filter, no include filter; `--export-release`, include
filter `*.json, *.txt`) and both binaries were run headless. The `godot --doctool` class
reference (`/tmp/claude-0/s/486740622801/scratchpad/arch/doctool/`) was searched for `JSON`,
`TranslationServer`, `Translation` and any class that checks data against a schema (none).

Not measured: Windows or macOS; an export of this project (it has no `export_presets.cfg` yet);
CSV import of translations (only `Translation` objects made in code were tried); the editor's
warnings on a method that shares a name with a global function; Boot time with the real data,
which does not exist yet.

## Decision Makers

The coordinating agent (architecture), and the author of this record (an agent of the team), on
the owner's standing delegation of design and technical decisions. The owner may overrule any of
it. Reviews: see Review record.

## Summary

Every tuning knob and every definition is a JSON file under `res://assets/data/<slug>/`, read
once at Boot by one loader (`DataCatalog`) and checked against a `Schema` written in the owning
module's code. The schema names the module's required files, each field's kind, range, unit and
owner, and what happens to a bad value: the row is refused, the number is held to its range, the
fault is only reported, or the file is refused (a refused required file stops the game before
play with a message). Whole numbers are judged by value, because the engine reads every JSON
number as a `float` (measured); duplicate ids and duplicate keys are found and refused. Play code
never reads a dictionary: each row becomes a typed `RefCounted` record, sealed after Boot, and
tests build those records with factories or parse inline text through the same schema. Words the
player reads come from our own JSON text tables behind `Text`, which applies Interface rule 34's
fallback (the player's language, then English, then `[key]`, each miss logged once) and rule 33's
named values and plural forms; the engine's `TranslationServer` is not used.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (file reading, JSON, text) |
| **Layer** | Foundation |
| **Knowledge Risk** | LOW for the APIs used (`core/data` and `core/text` rows of the architecture document, § 4.1: nothing used here changed in 4.4 to 4.7 per `breaking-changes.md`); the engine as a whole is HIGH (`VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md` (4.4 `FileAccess.store_*` returns `bool`; 4.5 `@abstract`; 4.6 CSV plural forms), `current-best-practices.md`, `deprecated-apis.md`, `modules/ui.md` (it recommends `tr()`; this record departs from it, Decision 9). The reference has no page on `JSON`, `FileAccess`, `DirAccess`, export filters or `Translation`: those are NOT SOURCEABLE and were measured instead (Last Verified) |
| **Post-Cutoff APIs Used** | `@abstract` (4.5, in `breaking-changes.md`; works in 4.7.2 by the lead programmer's probe, architecture § 11.2) for `DataSource`. Everything else is older than 4.4 and measured here: `JSON.new().parse`, `get_error_line`, `get_error_message`, `FileAccess.get_file_as_string`, `DirAccess`, `Array.make_read_only` (age from memory, not verified; behaviour measured) |
| **Avoided** | `JSON.parse_string` (prints an engine error on bad text, measured, and gives no line); `JSON.to_native` and `JSON.from_native` (barred by ADR-0003 Decision 9: they can make objects); `TranslationServer`, `tr()` and CSV or PO translation import (Decision 9); `load()` of a `.json` as a `JSON` resource (works in an export, measured, but hides the text and the error line); packed arrays in records (a packed array returned by a getter is the record's own and can be written, measured) |
| **Verification Required** | (1) The export smoke test (Validation 14) on this project once it has an `export_presets.cfg`, and on Windows: `.json` under `res://` exported by the default filter and readable with `FileAccess`. (2) On every engine upgrade, probes 1 to 6 of Validation Criteria again: number types, duplicate keys, trailing commas, the error line's base, decimal reading, read-only arrays |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0005 |
| **Enables** | ADR-0008 and ADR-0009 (both name this record in the architecture document, § 15); ADR-0015 (settings and the options file: Decision 11 gives it the checker); ADR-0016 (localisation: Decision 10 leaves it room); the render data of ADR-0002 (Decision 7 writes it in this form); every module's first data story |
| **Blocks** | Every story that reads a data file or shows a word; Milestone-1 coding (the architecture document, § 15, names this record among those that must be Accepted first) |
| **Ordering Note** | ADR-0005 (state management and dependency injection) is not written. This record takes the architecture document's § 6.2, § 8.2 and § 8.3 as what it will say, and assumes exactly these five things of it: (A1) App builds one `DataCatalog` and one `Text` at Boot stages 2 and 3 and keeps them until quit; neither is ever replaced, and `Text` refills its tables in place on a change of language (§ 6.8). (A2) A module never receives the catalog, a path or a dictionary: App takes its records from the catalog and hands them to the module's `_init` or `setup` as typed, read-only arrays or single records. (A3) A module's `Schema` is a class in the module's own folder, constructed by App with no arguments and passed to `DataCatalog.load_all`. (A4) `Log` reaches both by injection; no static logging. (A5) `Text` is handed by `setup` to every Node that shows words (the kit, the HUD, screens). If ADR-0005 decides otherwise on any of these, this record's Key Interfaces change with it; the loader and the checks do not. ADR-0004 (frame order, Proposed, written at the same time) was read for its Decisions 3 and 5 and its Key Interfaces: this record's Boot stop happens before Game flow and `FrameLoop` exist, so its frame 1 is not reached; when Boot goes on, Boot's validation Notice is raised by Game flow's Boot task after frame 1, as its Decision 3 step 1e allows. ADR-0004 lists `ModeRow` and `FlowTuning` as records this record loads (Decision 7) |

## Context

### Problem Statement

The approved design documents put every tuning value in data, and several of them give rules for
a bad value when the data is read: refuse the row (Conditions rule 2, Creature behaviour rule 27,
Hero actions rule 11, roster rule 1), hold the number to its limit (Creature behaviour rule 41,
roster rule 1), report and change nothing (roster rule 15), or report and hold a value to another
system's (Creature behaviour rule 3 with Game flow's `max_world_step`). Interface foundation
rules 31 to 34 say every word comes from a keyed table, with a fixed fallback. The architecture
document (§ 8) chose JSON and drew the outline; this record decides it to the level a programmer
can build the one loader and any table's record from, and a designer can add a row or a knob and
know it is checked at the first start.

### Current State

No code, no data file and no text table exist (`assets/` does not exist yet). ADR-0002 has named
the first real table (`assets/data/render/render_knobs.json`) and left its schema to this record.
ADR-0003 has its own JSON reader for saves, with its own type table and allowlist.

### Constraints

- GDScript, Godot 4.7.2; no add-ons (none is needed).
- Gameplay values are data, never constants in code (coding standards). The data-files rule
  (`.claude/rules/data-files.md`): valid JSON, `[system]_[name].json`, snake_case keys, a
  documented schema, the meaning of every number documented, no orphaned entries, a version on
  a breaking change.
- No autoloads; dependencies come in through `_init` or `setup` (architecture § 6.1, § 6.2).
- Unit tests do no file input or output (coding standards): the loader must run on text a test
  hands it.
- Engine facts measured, not remembered (Last Verified).

### Requirements

- One loader for every table, the options file and the text tables (architecture § 8.1).
- Each GDD's bad-value rule applied exactly, per field.
- A load error that a designer can act on: the file, the place in it, what was expected, what
  was found, and what the game did about it.
- Records that play code cannot change.
- The fallback of Interface rule 34, never a blank and never a stop.
- Boot within a small share of the start-up time (no budget is set; Performance Implications).

## Decision

### 1. Where data lives, and its two shapes

Every data file is a JSON object at `res://assets/data/<slug>/<slug>_<name>.json` (`<slug>` is
the owning module's slug from the architecture document, § 2). It has a whole-number field
`schema`, the version of its shape, and one of two shapes:

- **A knobs file** (`<slug>_knobs.json` and any other file of single values):
  `{"schema": 1, "knobs": {"<key>": <value>, ...}}`. A value may be a number, a word, true or
  false, `null` where the schema allows it, or a nested object or list the schema describes.
- **A table** (definitions): `{"schema": 1, "rows": [{"id": "<id>", ...}, ...]}`, one row per
  definition, in the order the file gives (order is kept: measured, a dictionary keeps the order
  of its keys).

Why: these are the architecture's two shapes (§ 8.1); putting knobs under `"knobs"` keeps a knob
from ever being named `schema`.

Not in this loader: ADR-0003's save files (their own reader, type table, migration and allowlist,
ADR-0003 Decisions 2, 7 and 9); ADR-0001's place manifests (a `Resource`, `manifest.res`, read by
World structure); player options in `user://` (read by Settings with this record's checker,
Decision 11). The reason for each: they are not shipped design data, and each has its own trust
and versioning rule already decided.

### 2. A schema is code in the owning module; it names the required files

Each module has one `Schema` subclass in its folder (for example `src/gameplay/conditions/
conditions_schema.gd`). In its `_init` it declares its files (`knobs_file`, `table_file`), whether
each is required, the version it reads, and every field: kind, range, unit, a note saying what
the number means, the owner, the registry name, and the outcome of a bad value (Decision 5). It
may add row checks (a field against another field of the row) and cross-file checks (Decision 6).

- A file's id is its name without `.json`, and must begin with the module's slug and `_`.
- A **required** file that is missing, cannot be read, is not valid JSON, has the wrong
  `schema` version or is refused as a whole **stops Boot** (Decision 8).
- An optional file that is missing is a warning, and its table is empty.
- A file under `assets/data/` that no schema claims is a warning ("read by nothing", the
  data-files rule's orphan); a file claimed by two schemas stops Boot (a code fault, found at the
  first start).
- A key in a file that the schema does not name is a warning that names the nearest known key, so
  a mistyped optional field is not silently read as its default.
- A `schema` version the code does not read refuses the file. There is no migration for shipped
  data: a change of shape changes the file, the schema and its version in the same commit.

Why code, not a schema file beside the data: the limits in a GDD's tables are rules of that GDD
(its acceptance criteria test them), not tuning values; code gives the checks types and lets a
module add the row and cross-file rules no declarative form would express (Alternatives 1 and 2).
A designer who changes a value edits only JSON. A designer who wants a new knob asks for one line
in the schema with the code that reads it; until then the unknown-key warning tells them nothing
reads it.

### 3. Reading a file: the parser, its error, duplicate keys

- Text is read with `FileAccess.get_file_as_string` behind a `DataSource` (Decision 12), and
  parsed with `JSON.new().parse(text)`. A byte order mark at the start is removed by `FileAccess`
  (measured), so a file saved with one parses.
- **The error line.** On a syntax error the report gives `get_error_line() + 1` and
  `get_error_message()`: the line `get_error_line` gives counts from 0 (measured: an error on the
  fifth line of a file is reported as 4). Example:
  `assets/data/behaviour/behaviour_acts.json: line 5: not valid JSON: Expected '}' or ','`.
- **What the parser accepts that this loader must not trust** (measured): a repeated key in one
  object is accepted and the last one wins; a trailing comma in an array or object is accepted;
  `01` and `1.` are read as 1. Comments of any kind, `NaN`, `Infinity`, `+1`, `.5`, hexadecimal,
  single quotes and unquoted keys are refused by the parser with "Unexpected character" or a
  like message.
- **The scan.** After a successful parse, a small scan of the text (`JsonScan`, our own, about 60
  lines, walking strings and brackets only) finds **a key repeated in one object**, which
  refuses the file (the engine would have kept the last silently), and **a trailing comma**,
  which is a warning (the file loads; another tool may refuse it). The scan gives the line of
  each. A first form of it found both cases right on a test text, including a key word inside a
  string and a quoted quote (measured).
- Leading zeros and `1.` are not checked (not worth a rule).

Why: a repeated key is the one silent loss the parser allows, and it is the commonest slip when a
row is copied and edited.

### 4. Kinds of field and the whole-number rule

| Kind | Written in JSON | Becomes | Checked |
|---|---|---|---|
| `whole` | a number | `int` | the whole-number rule below, then the range |
| `number` | a number | `float` | finite, then the range |
| `flag` | `true` or `false` | `bool` | a number or a word is refused |
| `word` | a string | `StringName` | one of the schema's list, exact case |
| `one_of` | a number or a string | as written (`int` for a whole number) | one of the schema's values (for `msaa`: 1, 2 or 4) |
| `ident` | a string | `StringName` | lower-case letters, digits and `_`, starting with a letter, at most 32 characters; a schema may add words it may not be (roster rule 1: never `standing`, `hurt` or `act`) |
| `text_key` | a string | `StringName` | the key form of Interface rule 32 (Decision 9); whether it has words is a warning at stage 3, never a refusal (rule 34) |
| `ref` | a string | `StringName` | an id that exists, after refusals, in the named table (checked across files, Decision 6) |
| `list_of` | an array | a typed `Array`, sealed | each item by its own kind; a count from `min` to `max` (a fixed count, such as one value per rank, is `min` = `max`) |
| `rows_of` | an array of objects | an `Array` of nested records | each element is a row of its own: a refusal drops that element only (an act inside a profile) |
| `object` | an object | a nested record | its own fields |

**The whole-number rule.** The engine reads every JSON number as a `float`: `3`, `3.0`, `-0`,
`1e2` and every element of `[1, 2.0]` come back as `float` (measured in 4.7.2). So a `whole`
field is judged by value, never by the type the parser returns:

1. It must be a number (`float`) and finite.
2. It must have no fractional part: `x == floor(x)`. `3.5` is refused; `3.0` is accepted as 3,
   because the parser gives the same value for `3` and `3.0` and nothing can tell them apart
   (measured; `get_parsed_text` returns the whole text, not a number's).
3. It must lie in the field's range, compared **as a float, before any conversion**: `int()` of a
   float beyond the 64-bit range gives the most negative 64-bit number (measured for 2^64, 1e400
   and a 30-digit number).
4. A field with no upper or lower limit is held to plus or minus (2^53 - 1). The reader rounds
   2^53 + 1 to 2^53 before anything can see it (measured, as ADR-0003 found), so 2^53 itself is
   refused rather than accepted as a value that may not be what was written.
5. It is then converted with `int()`.

A schema writes "whole number" as `whole(&"key", lo, hi)`; `number(&"key", lo, hi)` is a
fractional value.

**Decimals compare exactly.** `JSON` read all 2,000,000 six-place decimals from 0.000001 to 2.0
and all 200,000 three-place decimals to 200.0 as the correctly rounded double, and 13 GDD limits
(`0.4`, `0.05`, `3.75`, ...) equal the GDScript literals (measured). So "`tell` 0.4 is accepted"
(Creature behaviour AC-43) holds with plain comparisons. ADR-0003's one-bit errors were for
17-digit doubles, which data files do not use.

### 5. What a bad value does: four outcomes, chosen per field from the GDD

| Outcome | What happens | Where the GDDs ask for it |
|---|---|---|
| `REFUSE_ROW` | The row (or the element of a `rows_of`) is dropped and reported; the definition does not exist in this run, and anything that names it gets nothing (an empty slot, a creature without that act) | Conditions rule 2 and its five checks; Creature behaviour rule 27 (act rows); Hero actions rule 11; roster rule 1 (no `id`, a used `id`, a `rank` not 1 to 5, an unknown `family`, no profile, no `stuff`) |
| `CLAMP` | A number outside its range is held to the nearest limit and reported. Only for `whole` and `number`; for any other kind of field the fallback outcome below applies | Creature behaviour rule 41 (profile fields; `keep_min` above `keep_max` held to `keep_max`; more than `acts_max` acts keeps the first six); roster rule 1 (a number outside its limits); every knob (architecture § 8.2) |
| `REPORT` | Reported with the figure and the limit; the value is kept as written. In a release build these checks do not run (roster rule 15: "A build made to ship has no report") | roster rules 10 to 15 |
| `REFUSE_FILE` | The whole file is refused; a required file then stops Boot | a knob that is missing, of the wrong kind, or not in its list (a knob has no row to drop and no literal fallback in code) |

- **The default outcome.** A field with no `on_bad` is `REFUSE_FILE` in a knobs file and
  `REFUSE_ROW` in a table (or in a `rows_of` element). A schema writes `on_bad` only to choose
  `CLAMP` or `REPORT`, so a knob or a field that the GDD says is held must say so where it is
  declared.
- **Defaults.** An optional field's default is either a value the GDD's own Limits column states
  as a rule ("0 unless stated", "No unless stated", "Default no") or **another knob**, named by
  file and key (Conditions rule 2: `tick_default` if not given). A default that is a tuning value
  and not stated as a rule must be a knob; it is never a literal in code.
- **Duplicate ids.** In a table, a second row with an `id` already used is refused (the second,
  never the first), with both row numbers in the message (Creature behaviour AC-43, roster rule
  1, Hero actions rule 11, architecture § 8.2). A table keyed by more than one field (the stat
  catalogue: name and kind of bearer, H&P rule 12) declares its key fields, and the same rule
  applies to the pair.
- **Row limits.** A table may name a maximum count, a literal or a knob (Hero actions rule 11,
  `max_act_definitions` 512); rows past it are refused and reported.
- **Limits that are other knobs.** A field's `lo` or `hi` may name a knob instead of a literal
  (`tell` from `tell_min`, `move_speed` from `creature_speed_min` to `creature_speed_max`,
  `feet` from `feet_scale_min`). Knobs files are checked first (Decision 6), so the value is
  known when the row is.

### 6. The order of checks at Boot

`DataCatalog.load_all` does, in order, for every schema it is given:

1. List `res://assets/data/` (recursively, `.json` only) and read every file; parse and scan
   (Decision 3). Report unclaimed files and missing files.
2. Check every **knobs file**, field by field (Decisions 4 and 5).
3. Check every **table**, row by row: fields, then the schema's row checks (a field against
   another field of the same row, for example `aim_lock` no longer than `tell`, `open` no longer
   than `recovery`, a lasting condition with no ticks), then duplicate ids, then row limits.
4. Check **references** (`ref` fields) against the tables as they are after step 3: a row that
   names a refused or unknown id is refused in its turn (or reported, as its field says). This
   repeats until nothing changes, so a chain of refusals settles.
5. Run the schemas' **cross-file checks**, which read any file's checked values and may refuse a
   row, hold a value, report, or refuse a file: Creature behaviour's `think_interval` against Game
   flow's `max_world_step` (Decision 14 row TR-flow-017), roster rules 10 to 14 against acts and
   bands, Game flow's mode table against Input's contexts.
6. Make the **records** (Decision 7) and drop every parsed dictionary.

Then the catalog is closed: no method changes it, and asking for a file id it does not hold is a
fault (logged, an empty result), never a lookup by path.

### 7. Typed records, sealed after Boot

Each table's rows become instances of one record class per table, written in the owning module
(`ActDef`, `ConditionKind`, `CreatureKind`, `BehaviourProfile`, `ModeRow`, `Calling`, ...), and
each knobs file becomes one record (`FlowTuning`, `RenderKnobs`, ...). Play code reads records
only. ADR-0004's Key Interfaces list `ModeRow` and `FlowTuning` as plain typed `var`s, "loaded by
ADR-0007"; they take the sealed form below with the same names and types, which changes nothing
for their readers (an ask of ADR-0004, below).

**The form of a record** (chosen by measurement, Alternatives 4 and 5):

- Public typed `var`s, one per field, each with a setter that refuses a write once the record is
  sealed: `push_error` naming the class and the field, and the value is not changed. Reads cost
  the same as a plain `var` (measured: 100,000 reads in 5.1 ms against 5.4 ms for a plain `var`,
  and 9.3 ms through a getter). A write after sealing is refused and logged (measured), which the
  test runner turns into a failed run (`run.sh` exit 3).
- A getter-only property was rejected: a write to it is **silently ignored**, with no error
  (measured), which hides the fault.
- Lists in a record are typed `Array[...]`, made read-only with `make_read_only()` before the
  record is sealed: a write is refused with an engine error (measured). `make_read_only` is
  shallow (measured: an array inside a read-only dictionary can still be appended to), so nested
  rows are records sealed in their turn, never dictionaries.
- **No packed arrays in records**: a `PackedFloat32Array` returned by a getter and written by the
  caller changed the record's own array (measured).
- A static `from_row(row: Dictionary) -> <Record>` builds the record from a row the schema has
  already checked and converted, then seals it. It does no checking of its own.
- No public field may shadow a member of `Object`, `RefCounted`, `Node` or `Resource` (the
  architecture's name check, § 11.3): no `name`, no `owner`. A row's name is its `name_key`.

Why: principle 7 of the architecture ("read-only after Boot"); one shared definition read by four
systems must not be changed by one of them.

### 8. When a required file is refused: what the player sees

A refused required file is a `STOP` in the `ValidationReport`. App checks
`report.stops_boot()` straight after stage 2. If it is true:

- App still runs stage 3 (`Text`, so the message can have words) and nothing after it: no
  Settings, no Game flow, no `FrameLoop`, no world. ADR-0004's frame 1 (Game flow given Boot at
  stage 13, applied in frame 1's F0) is never reached, so nothing in its frame order runs and
  nothing in it changes. The screen is the one interface outside the frame loop: a few engine
  `Control`s with engine focus and their own `pressed` signals, because the kit, Input and the
  mode table are what may have failed to load. It touches no game state.
- App shows **the start-up failure screen**, a plain panel built by App: a line saying the game
  could not start because its data is damaged, the first `STOP` entry's text (the file and what is
  wrong), the path of the log file that holds the whole report, and two choices: **Try again**
  (App calls `teardown()` on everything it built, in reverse order, and runs Boot again from
  stage 1, so a file a player has fixed is read afresh) and **Quit**. Quit is the safe choice:
  `back` chooses it and focus starts on it.
- Its words come from `Text` (`sys.boot.failed.title`, `.body`, `.try_again`, `.quit`). If even
  the English `sys` table cannot be read, App shows the same four lines in English written in
  App's code: the one place in the game where words are not from a table (an ask of Interface
  foundation's owner, below).

How this fits the design: Game flow gives Boot no failure path (Boot "never entered again", ends
in Title or Loading). Its rule 17, "When play cannot go on", sends a failed load to rule 18: a
message and an offer to try again or quit, so the player is never left with no way out. A refused
required file is that case one step earlier, before the mode table a Notice needs exists, so the
screen follows rule 18's offer without being a mode. The architecture's "stops play by Game flow
rule 17" (§ 8.2, § 5.1) is read this way; an ask of Game flow's owner adds one line naming it.

**When Boot does not stop**, refusals, clamps and reports are written to the log as they are
found, and in a non-release build Boot's task raises one Notice when the report holds any
(architecture § 5.1 stage 13, § 8.2): its counts by outcome, "the full list is in the log", one
choice, Continue. A release build writes the log only.

### 9. Text tables, keys and Interface rules 31 to 34

**Files.** `res://assets/text/<lang>/<group>.json`, one file per key group (Interface rule 32's
table: `ui`, `action`, `hero`, `stat`, `cond`, `act`, `creature`, `item`, `spell`, `skill`,
`place`, `person`, `line`, `journal`, `sound`, `sys`). `<lang>` is a language code (`en` for
English).

```json
{
  "schema": 1,
  "language": "en",
  "group": "cond",
  "entries": {
    "cond.poisoned.name": {"words": "Poisoned", "note": "A condition's name: HUD faces, hero sheet."},
    "cond.poisoned.what": {"words": "Loses {amount} health every {seconds} s.", "note": "{amount}: health lost each tick; {seconds}: seconds between ticks."},
    "ui.hud.arrows_left": {"forms": {"one": "{count} arrow", "other": "{count} arrows"}, "note": "Shown under the quiver. {count}: arrows left."}
  }
}
```

- An entry has `words` (one form) or `forms` (one entry per form the language needs, rule 33;
  English needs `one` and `other`; form names are the common plural-category names `zero`, `one`,
  `two`, `few`, `many`, `other`). In the English tables every entry must carry a `note` (rule 32:
  "each key carries a note for whoever translates it"); in other languages a note is optional.
- **Key form** (rule 32): two to five words of lower-case letters, digits and `_`, joined by dots,
  at most 64 characters; the first word is the group and must equal the file's `group`. A key in
  the wrong file, a bad key, a repeated key (Decision 3's scan) or an entry with neither `words`
  nor `forms` is reported and left out. **Text never stops Boot** (rule 34: "the game never stops
  for it"), so no text file is required; a missing or unreadable text file is a warning.
- **Loading.** `Text.load_language(lang, report)` loads English first, always, and then `lang` if
  it is not English. A key whose words in the player's language are missing falls through to
  English.
- **`Text.line(key, args)`** (rule 34): the words in the player's language; else in English; else
  `"[" + key + "]"`. The first time in a run that a key misses in the player's language, or in
  English, one line is written to the log (`warn`, tag `text`); never again for that key. The
  display is never blank.
- **Values inside words** (rule 33): `{name}` placeholders, filled from `args` by name; never by
  position, never glued from parts. A whole or fractional number in `args` is written with the
  language's marks (`Text.number`); a string is put in as it is. A placeholder with no value in
  `args` is left as written (`{amount}`, so the fault shows) and logged once per key. `String.format`
  does the same with a dictionary (measured: a missing name is left as `{amount}`), so `Text` uses it
  after formatting the numbers.
- **Counts** (rule 33): `Text.count_line(key, count, args)` picks the form for `count` by the
  language's rule and fills `{count}` and the rest. The rule per language lives in `Text`'s code;
  the MVP has English only (`one` when `count` is 1, else `other`). A language with no rule in
  code uses `other` and logs once. Picking a missing form falls to `other`, then to English.
- **Numbers** (rule 33): `Text.number(value, decimals)` groups thousands and writes the decimal
  mark using the language's `sys.number.thousands_mark` and `sys.number.decimal_mark` entries
  (English: `,` and `.`). `TranslationServer.format_number` was tried and does not group thousands
  (measured: `1234567.5` came back as `1234567.5` for both `en` and `fr`).
- **Button pictures** (`{action:use}`): `Text` leaves these placeholders untouched; the kit
  replaces them (ADR-0011 with ADR-0009). `Text` knows no action.
- **Keys named by data.** A `text_key` field, and keys built from an id by a schema's rule
  (`cond.<id>.name`, `.what`, `.ends` for every condition kind; `creature.<id>.name` for every
  kind; `creature.act.<act id>`), are collected by the catalog; at the end of stage 3 `Text`
  reports every such key with no English words as a warning. The game still runs and shows
  `[key]` (rule 34).
- **Changing language while running.** `Text.load_language` refills the tables in place
  (architecture § 6.8) and emits `language_changed`; screens that show words redraw on it. The
  MVP ships English only, so this path is built and unit-tested but no player can reach it yet.

**Why not the engine's `TranslationServer`**: a key missing everywhere comes back bare, with no
hook for rule 34's log (measured; Alternative 3). The architecture document made the same choice
(§ 8.4, § 20). Kit Controls set `auto_translate_mode` off (the member exists on `Node` in 4.7.2,
class reference).

**A correction to the architecture document** (§ 8.4): it says plural forms are "not needed by
any approved GDD". Interface foundation rule 33 asks for them ("Where a count changes the form of
a word ... the table holds one entry for each form the language needs. English needs two"). This
record provides them (`forms`, `count_line`).

### 10. Localisation: room left, not decided

Decided for the MVP: the file layout by language and group, the fallback, notes in English, the
plural form names, the number marks as entries. Left to ADR-0016 (system 43): which languages,
who translates, plural rules beyond English, how a translator's tool reads the notes, right-to-left
text, fonts, and whether the engine's translation machinery is adopted behind `Text`'s interface
(Alternative 3). Nothing in this record's interface would change if it were.

### 11. One checker for the options file

`Schema` and the checker are not tied to `assets/data/`: `DataCatalog.check_text(file_spec, path,
text, report)` parses and checks any text against a `FileSpec` and returns the checked values or
`null`. Settings (system 28, ADR-0015) uses it for `user://settings.json` ("one loader for both",
architecture § 8.1). What a bad option value does (proposal: the option's starting value, with a
warning, never a stop) is ADR-0015's. Each module's options (Combat presentation rule 50's four:
`harm_numbers`, `view_kick`, `slowed_moments`, `bright_effects`, with their choices and starting
values) are declared as rows of a table in the owning module's data (`feedback_options.json`),
checked like any table, and registered with Settings at Boot. Storing the player's choices is not
decided here.

### 12. How a test gives its own data

- A module never takes a path. Its unit tests build records with factories in
  `tests/support/factories/` (for example `ActDefs.reach_strike(0.6)`, architecture § 8.3); a
  factory calls the record's `from_row` with a dictionary it builds, so the record's own
  construction is tested too.
- The schema itself is tested on inline text: a test builds a `MemoryDataSource` (a fake of
  `DataSource` in `tests/support/fakes/`, a dictionary from path to text) and calls
  `DataCatalog.load_all` with the module's real `Schema`. No unit test reads a file.
- One integration test per data file loads the shipped file through the real `ResDataSource` and
  asserts the report holds no `STOP`, no `REFUSED` and no `CLAMPED` entry for it
  (`tests/integration/data/shipped_data_test.gd`).

### 13. Traceability to the registry, and documented schemas

- Each field of a schema carries a registry name (by default its key). A CI script
  (`tools/ci/data_registry_check.sh`, using `.claude/scripts/registry.sh`'s reader) lists, as
  observations, every knob with no entry in `design/registry/entities.yaml` and every registry
  constant of a GDD whose module has a knobs file but no matching knob. It reports; it does not
  fail the build (the registry is the design's, and lags code by design).
- `tools/data/write_schema_docs.gd` writes `src/<module>/schema.md` from each `Schema`: every file,
  every field with its kind, range, unit, note, owner and bad-value outcome. An integration test
  fails if the committed `schema.md` differs from what the tool writes, so the documented schema
  the data-files rule asks for cannot drift (architecture § 8.1, LP 10). This is where "what each
  number means" lives, since JSON has no comments (measured: the parser refuses `//`, `/* */` and
  `#`).

### Architecture Diagram

```
 Boot stage 2                                   Boot stage 3
 App ── schemas: Array[Schema] ──┐              App ── Text.load_language("en", report)
                                 v                         │
 ResDataSource ──> DataCatalog.load_all(root, schemas)     │ assets/text/en/<group>.json
 (FileAccess,        │ 1 list, read, parse, JsonScan        │ key form, notes, forms,
  DirAccess)         │ 2 knobs files  ─┐                    │ data-named keys present?
                     │ 3 tables        │ ValidationReport <─┘ (warnings only)
                     │ 4 references    │  STOP | REFUSED | CLAMPED | REPORT | WARNING
                     │ 5 cross-file    │
                     │ 6 records, sealed
                     v                 v
              records(file_id)    report.stops_boot()?
                     │                 ├── yes: start-up failure screen (Try again | Quit)
                     │                 └── no: stage 4 on; Boot's Notice in non-release builds
                     v
 App hands each module its typed records in _init/setup (ADR-0005, assumed A2)
 Play code reads sealed records; Kit, HUD, screens call Text.line / count_line
```

### Key Interfaces

```gdscript
# src/core/data/data_source.gd
## Where the loader gets text. Faked in tests (tests/support/fakes/memory_data_source.gd).
@abstract class_name DataSource extends RefCounted
## Every `.json` path under `root`, recursively, sorted. Empty when `root` does not exist.
@abstract func list_json(root: String) -> PackedStringArray
## True when `path` exists and can be opened for reading.
@abstract func has_file(path: String) -> bool
## The whole text of `path`, a byte order mark removed; empty when it cannot be read.
@abstract func read_text(path: String) -> String

# src/core/data/res_data_source.gd
## The real source: FileAccess and DirAccess over res:// (works in an exported build, measured).
class_name ResDataSource extends DataSource

# src/core/data/schema.gd
## A module's data contract. A subclass declares its files in _init (Decision 2).
class_name Schema extends RefCounted
## What a bad value does (Decision 5).
enum Bad { REFUSE_ROW, CLAMP, REPORT, REFUSE_FILE }
## The largest whole number a `whole` field with no limit accepts (Decision 4, rule 4).
const WHOLE_LIMIT: int = 9007199254740991
## `slug` is the module's slug; every file id must start with it and "_".
func _init(slug: StringName) -> void
## Declares a knobs file `assets/data/<slug>/<file_id>.json` of shape version `version`;
## `knobs` describes the object under "knobs"; `record_maker` builds its one record.
func knobs_file(file_id: StringName, version: int, required: bool, knobs: RowSpec, record_maker: Callable) -> FileSpec
## Declares a table file. `record_maker` is the record class's static `from_row`.
func table_file(file_id: StringName, version: int, required: bool, rows: RowSpec, record_maker: Callable) -> FileSpec
## A check run after every file is read (Decision 6 step 5). `check` is
## func(view: DataView, out: CheckSink) -> void.
func check_across(check: Callable) -> void

# src/core/data/row_spec.gd
## The fields of one row, of a knobs object, or of a nested object.
class_name RowSpec extends RefCounted
## Key fields (default [&"id"]). A second row with the same key values is refused.
func keyed_by(fields: Array[StringName]) -> RowSpec
## At most `count` rows; or, with a knob, at most that knob's value. Past it: refused.
func max_rows(count: int) -> RowSpec
func max_rows_from_knob(file_id: StringName, knob: StringName) -> RowSpec
## A check of one row against itself (Decision 6 step 3). `check` is
## func(row: Dictionary, out: CheckSink) -> void.
func check_row(check: Callable) -> RowSpec
func whole(key: StringName, lo: int, hi: int, unit: StringName = &"") -> FieldSpec
func number(key: StringName, lo: float, hi: float, unit: StringName = &"") -> FieldSpec
func flag(key: StringName) -> FieldSpec
func word(key: StringName, words: Array[StringName]) -> FieldSpec
func one_of(key: StringName, values: Array) -> FieldSpec
func ident(key: StringName) -> FieldSpec
func text_key(key: StringName) -> FieldSpec
func ref(key: StringName, table_id: StringName) -> FieldSpec
func list_of(key: StringName, item: FieldSpec, min_count: int, max_count: int) -> FieldSpec
func rows_of(key: StringName, rows: RowSpec, min_count: int, max_count: int, record_maker: Callable) -> FieldSpec
func object(key: StringName, fields: RowSpec, record_maker: Callable) -> FieldSpec
## Keys built from this row's id that must have words (Decision 9), e.g. "cond.%s.name".
func text_keys_from_id(patterns: PackedStringArray) -> RowSpec

# src/core/data/field_spec.gd
## One field. Builder calls return self so a schema line reads as one sentence.
class_name FieldSpec extends RefCounted
func on_bad(outcome: Schema.Bad) -> FieldSpec
## Optional, with a default the GDD states as a rule (Decision 5).
func optional(default_value: Variant) -> FieldSpec
## Optional, defaulting to another knob's value.
func optional_from_knob(file_id: StringName, knob: StringName) -> FieldSpec
## May be JSON null (a knob not set yet, e.g. room_light_reach_max).
func nullable() -> FieldSpec
## A limit taken from a knob instead of a literal.
func lo_from_knob(file_id: StringName, knob: StringName) -> FieldSpec
func hi_from_knob(file_id: StringName, knob: StringName) -> FieldSpec
## Words this field may not be (roster rule 1's reserved ids).
func not_in(words: Array[StringName]) -> FieldSpec
## What the value means, for schema.md (the data-files rule).
func means(text: String) -> FieldSpec
## The GDD that owns the value, e.g. &"game-flow"; by default the module's.
func owned_by(gdd: StringName) -> FieldSpec
## The value's name in design/registry/entities.yaml; by default the key.
func registry(entry: StringName) -> FieldSpec

# src/core/data/check_sink.gd
## What a row or cross-file check may do. Each call adds one report entry.
class_name CheckSink extends RefCounted
func refuse_row(key_path: String, expected: String, found: Variant) -> void
func hold(key_path: String, expected: String, found: Variant, held_to: Variant) -> void
func remark(key_path: String, expected: String, found: Variant) -> void
func refuse_file(key_path: String, expected: String, found: Variant) -> void

# src/core/data/data_view.gd
## Read-only access to checked values during cross-file checks only (before records exist).
class_name DataView extends RefCounted
func knob_value(file_id: StringName, knob: StringName) -> Variant
func rows_of_table(table_id: StringName) -> Array[Dictionary]

# src/core/data/data_catalog.gd
## The one loader (Decisions 2 to 7). Built once at Boot stage 2; closed after load_all.
class_name DataCatalog extends RefCounted
## `ship_build` true skips REPORT checks (roster rule 15). App passes not OS.is_debug_build().
func _init(source: DataSource, logger: Log, ship_build: bool) -> void
## Reads and checks every file under `root` for `schemas`. Call once.
func load_all(root: String, schemas: Array[Schema]) -> ValidationReport
## The sealed records of a table, in file order, refused rows absent. Read-only array.
func records(table_id: StringName) -> Array
## The sealed record of a knobs file; null (and a logged fault) if it does not exist.
func knobs(file_id: StringName) -> RefCounted
## Text keys named by data (Decision 9), for Text's stage-3 check.
func named_text_keys() -> Array[StringName]
## Checks any text against one FileSpec (Decision 11, Settings). Returns the checked
## Dictionary, or null when the file is refused.
func check_text(spec: FileSpec, path: String, text: String, report: ValidationReport) -> Variant

# src/core/data/validation_report.gd
class_name ValidationReport extends RefCounted
enum Outcome { STOP, REFUSED, CLAMPED, REPORTED, WARNING }
func add_entry(outcome: Outcome, file: String, key_path: String, expected: String, found: String, consequence: String) -> void
## True when any entry is STOP (Decision 8).
func stops_boot() -> bool
func count_of(outcome: Outcome) -> int
func entries() -> Array[ReportEntry]
## One line per entry, in the form of Decision 8's examples.
func as_lines() -> PackedStringArray

# src/core/data/json_scan.gd
## Finds what the engine's parser lets through (Decision 3). Run only on text that parsed.
class_name JsonScan extends RefCounted
## Each problem: {"line": int (from 1), "what": &"repeated_key" or &"trailing_comma", "key": String}.
static func problems(text: String) -> Array[Dictionary]

# src/core/text/text.gd
## The words the player reads (Decision 9). Built once at Boot stage 3; refilled in place.
class_name Text extends RefCounted
## Emitted after load_language has refilled the tables.
signal language_changed()
func _init(source: DataSource, logger: Log) -> void
## Loads English, then `lang` if it is not English, from res://assets/text/. Never stops Boot.
func load_language(lang: StringName, report: ValidationReport) -> void
## Rule 34: player's language, then English, then "[key]"; each miss logged once.
func line(key: StringName, args: Dictionary = {}) -> String
## Rule 33: the form for `count` in the player's language; fills {count} and `args`.
func count_line(key: StringName, count: int, args: Dictionary = {}) -> String
## Rule 33: a number with the language's thousands and decimal marks.
func number(value: float, decimals: int) -> String
## True when the key has words in the player's language or in English.
func has_words(key: StringName) -> bool
## Adds a WARNING for each key with no English words (data-named keys, Decision 9).
func check_keys(keys: Array[StringName], report: ValidationReport) -> void
```

`ReportEntry` is a sealed record: `outcome`, `file`, `key_path`, `expected`, `found`,
`consequence`. `FileSpec` is the declaration a `Schema` keeps per file: `file_id`, `version`,
`required`, its `RowSpec`, its `record_maker`.

Every name above was checked against the methods, properties and signals of `Object`,
`RefCounted`, `Node` and `Resource` in 4.7.2 (`names_probe.gd`): none clashes. Names that clash
and are therefore not used: `free`, `to_string`, `duplicate`, `owner`, `get_name`, `set_name`,
`emit_changed`. The global functions `load` and `clamp` may be used as method names without a
parse error (measured), but are avoided for clarity (`load_language`, `on_bad(CLAMP)`).

**A record, written in this form** (Creature behaviour rule 27, abridged):

```gdscript
# src/gameplay/creatures/act_def.gd
## One act row (Creature behaviour rule 27). Sealed after from_row; read-only to play code.
class_name ActDef extends RefCounted
var id: StringName:
	set(value): if _write_ok(&"id"): id = value
var tell: float:
	set(value): if _write_ok(&"tell"): tell = value
var aim_lock: float:
	set(value): if _write_ok(&"aim_lock"): aim_lock = value
var needs_line: bool:
	set(value): if _write_ok(&"needs_line"): needs_line = value
var _sealed: bool = false

## Builds and seals the record from a row the schema has checked and converted.
static func from_row(row: Dictionary) -> ActDef:
	var act := ActDef.new()
	act.id = row["id"]
	act.tell = row["tell"]
	act.aim_lock = row["aim_lock"]
	act.needs_line = row["needs_line"]
	act._sealed = true
	return act

func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("ActDef is read-only: %s" % field)
	return not _sealed
```

**The worked example: ADR-0002's render data in this form.** The file, in full, with ADR-0002's
starting values:

```json
{
  "schema": 1,
  "knobs": {
    "world_lines": 540,
    "msaa": 4,
    "shadow_look": "c",
    "shadow_looks": {
      "c": {"map_size": 2048, "filter": "soft_high"},
      "d": {"map_size": 1024, "filter": "soft_low"},
      "e": {"map_size": 1024, "filter": "soft_high"}
    },
    "shade_patch": true,
    "patch_reach_h": 0.5,
    "haze_blend": 4.0,
    "haze_blend_side": 4.0,
    "haze_fade_edge": 0.7,
    "instance_uniform_max": 200,
    "room_light_reach_max": null,
    "room_overlap_warn": 0.5
  }
}
```

Its schema, in full:

```gdscript
# src/render/render_schema.gd
## The render data (ADR-0002, Key Interfaces, Data). Ranges are ADR-0002's proposals.
class_name RenderSchema extends Schema

func _init() -> void:
	super(&"render")
	var look := RowSpec.new()
	look.one_of(&"map_size", [1024, 2048, 4096]).means("Shadow map size of this look")
	look.word(&"filter", [&"soft_low", &"soft_high"]).means("Soft-shadow filter of this look")
	var looks := RowSpec.new()
	looks.object(&"c", look, RenderLook.from_row)
	looks.object(&"d", look, RenderLook.from_row)
	looks.object(&"e", look, RenderLook.from_row)
	var k := RowSpec.new()
	k.whole(&"world_lines", 360, 1080, &"lines").on_bad(Bad.CLAMP).means("Height of the world picture (ADR-0002 Decision 8)")
	k.one_of(&"msaa", [1, 2, 4]).means("Multisampling of the world picture (Decision 8)")
	k.word(&"shadow_look", [&"c", &"d", &"e"]).means("The mover shadow's look (Decision 11)")
	k.object(&"shadow_looks", looks, RenderLooks.from_row).means("Map size and filter of each look; fixed by Decision 11, not tuned")
	k.flag(&"shade_patch").means("The shade patch on or off (Decision 7)")
	k.number(&"patch_reach_h", 0.1, 1.0, &"m").on_bad(Bad.CLAMP).means("How far above or below the feet the patch reaches")
	k.number(&"haze_blend", 1.0, 8.0, &"m").on_bad(Bad.CLAMP).means("Depth of the haze colour's fade behind an opening")
	k.number(&"haze_blend_side", 0.5, 8.0, &"m").hi_from_knob(&"render_knobs", &"haze_blend").on_bad(Bad.CLAMP).means("Sideways and upward reach of that fade")
	k.number(&"haze_fade_edge", 0.1, 0.7, &"m").on_bad(Bad.CLAMP).means("Longest edge the bake leaves beside or above an opening within its fade")
	k.whole(&"instance_uniform_max", 0, 255).on_bad(Bad.CLAMP).means("Instances carrying instance uniforms at once (Decision 7); 255 measured on the container's driver, the reference machine's cap set by ADR-0013")
	k.number(&"room_light_reach_max", 0.0, INF, &"m").nullable().on_bad(Bad.CLAMP).means("Distance the bake colours rooms with; null until 11 Spells and schools sets the party light's reach")
	k.number(&"room_overlap_warn", 0.0, INF, &"m3").on_bad(Bad.CLAMP).means("Overlap of two rooms' boxes above which the bake warns")
	knobs_file(&"render_knobs", 1, true, k, RenderKnobs.from_row)
	check_across(_check_haze_edge)

## haze_fade_edge must not exceed the triangle bound for the current haze_blend_side
## (ADR-0002 Decision 7's formula, called here, owned there).
func _check_haze_edge(view: DataView, out: CheckSink) -> void:
	var side: float = view.knob_value(&"render_knobs", &"haze_blend_side")
	var edge: float = view.knob_value(&"render_knobs", &"haze_fade_edge")
	var bound: float = HazeFormulas.fade_edge_bound(side)
	if edge > bound:
		out.hold("knobs.haze_fade_edge", "at most %.2f for haze_blend_side %.2f" % [bound, side], edge, bound)
```

How ADR-0002's rows map: a number out of range is held and reported (`CLAMP`); `msaa`,
`shadow_look`, `shadow_looks` and `shade_patch` have no range to hold to, so a missing or wrong one
takes the default `REFUSE_FILE`, and the file is required, so Boot stops naming the knob.
`haze_blend_side`'s upper limit is the knob `haze_blend`. `room_light_reach_max`'s rule (no less
than any light's `omni_range`) becomes a cross-file check when 11 Spells and schools adds a light
table; while it is `null` there is nothing to check. 255 for `instance_uniform_max` is the
container driver's measured cap, a proposal until ADR-0013.

### Implementation Guidelines

- Play code **must never** read a `Dictionary` from data, a path, or the catalog; it reads the
  sealed records it was given.
- Every data file **must** be declared by exactly one module's `Schema`, with its version; a file
  no schema declares is a warning, and **must** be removed or declared before a release.
- A field's limits **must** be the GDD's Limits column or Tuning Knobs safe range, written as the
  GDD writes them; a limit that is a knob **must** name the knob, never copy its value.
- A default **must** be a rule the GDD states or a knob; a tuning value **must never** be a
  literal default in code.
- The outcome of a bad value **must** be the one the owning GDD states; where the GDD is silent,
  `CLAMP` for a number in a knobs file or a profile-like row, `REFUSE_ROW` for a definition, and
  the choice **must** be named in the story so the GDD's owner can confirm it.
- Files **must** be parsed with `JSON.new().parse`, never `JSON.parse_string`, `JSON.to_native` or
  `load()`; the line in a message **must** be `get_error_line() + 1`.
- A `whole` field **must** be range-checked as a `float` before `int()` (Decision 4).
- Records **must** be sealed by `from_row`; lists in them **must** be typed `Array`s made
  read-only; records **must never** hold a packed array, a `Dictionary` or an unsealed nested
  object.
- Every word the player reads **must** come from `Text.line` or `Text.count_line`; the only
  exception is App's last-resort start-up failure lines (Decision 8). Kit Controls **must** set
  `auto_translate_mode` off.
- Every English text entry **must** carry a `note`.
- Unit tests **must** use `MemoryDataSource` or factories; only `tests/integration/data/` reads
  `res://assets/data/` or `res://assets/text/`.
- A CI grep **must** find no `JSON.parse_string`, `JSON.to_native`, `tr(` or `TranslationServer`
  under `src/` (outside ADR-0003's `src/persistence/`, which has its own allowlist).

## Alternatives Considered

### Alternative 1: Schemas as JSON files beside the data (a JSON Schema subset)

- **Description**: Each data file has a `<file>.schema.json` with types and ranges, read by a
  generic checker; the module's code only maps rows to records.
- **Pros**: A designer can change a range without a programmer. One more standard format.
- **Cons**: The engine has no schema validator (the class reference has no such class), so the
  checker is ours either way; the GDD rules that compare two fields, name another table or another
  module's knob (Creature behaviour rule 3, roster rules 10 to 14, Conditions' five checks) do not
  fit a declarative form and would be code anyway, split from the rest. A range is a GDD rule
  tested by its acceptance criteria, not a tuning value, so changing it is a design change that
  goes through code review in any case.
- **Estimated Effort**: Slightly more (a schema reader plus code checks).
- **Rejection Reason**: Two places for one contract, and no gain for the rules that matter.

### Alternative 2: Godot resources (`.tres`) for definitions

- **Description**: Each definition is a custom `Resource` with `@export` fields, edited in the
  inspector.
- **Pros**: Typed in the editor; ranges with `@export_range`.
- **Cons**: A `.tres` can name a script and run it when loaded (ADR-0003's finding: resource
  formats can make objects with scripts attached), so data could carry code; the architecture
  and the data-files rule chose JSON (§ 8.1); the GDDs' bad-value rules (refuse a row, report
  only) are not what an inspector range does; diffs are noisier; records loaded as shared
  resources can be changed by any holder unless copied.
- **Estimated Effort**: Less for simple tables; more for the checks.
- **Rejection Reason**: Safety, and the rules decided above.

### Alternative 3: The engine's `TranslationServer` with CSV (4.6 plurals) or PO files

- **Description**: Text in CSV or PO, imported by the editor into translations; `tr()` and
  `translate_plural` in code.
- **Pros**: Plural rules for many languages built in (measured for `en` and `fr`); switching
  language at run time (measured); editor preview (4.5, `modules/ui.md`); a format translators
  know (PO).
- **Cons**: With English as the fallback locale (the project setting
  `internationalization/locale/fallback` is `en` by default), a key missing in French gave the
  English words, but a key missing everywhere gave the bare key (`ui.nowhere`, not
  `[ui.nowhere]`), and there is no hook for rule 34's once-per-key log (measured); CSV and PO need
  the editor's import step, and hold rule 32's note only in a comment column whose import was not
  measured; `tr()` applies to every string a `Control` shows unless turned off, so a word that
  equals a key is swapped. Plural rules seen: `en` "nplurals=2; plural=(n != 1);", `fr`
  "(n > 1)".
- **Estimated Effort**: Less at first; more to meet rules 32 and 34.
- **Rejection Reason**: Rule 34 cannot be met through it without wrapping every lookup, which is
  `Text` again. Kept open for ADR-0016: `Text` could ask `TranslationServer` for the player's
  language behind the same interface.

### Alternative 4: Rows kept as read-only dictionaries

- **Description**: Checked rows stay `Dictionary`, made read-only with `make_read_only()`.
- **Pros**: No record class per table; cheaper to build (1,000 rows in 3.0 to 5.8 ms against 2.2
  to 7.3 ms for records, measured) and smaller (about 860 against 1,420 bytes a row for a four-field
  row with a list, measured).
- **Cons**: No types and no names checked by the parser: a mistyped key is a run-time `null`; the
  read-only state is shallow (measured), so a list inside a row can still be changed; the
  architecture forbids play code reading dictionaries (§ 8.2).
- **Rejection Reason**: Types and enforced read-only matter more than a few milliseconds at Boot.

### Alternative 5: Records with getter-only properties

- **Description**: Private fields, public properties with a getter and no setter.
- **Pros**: No write path at all.
- **Cons**: A write is ignored with no error (measured), so a fault is silent; reads cost about
  1.8 times a plain `var` (9.3 against 5.1 ms for 100,000, measured).
- **Rejection Reason**: Silent faults; slower reads. The sealed setter (Decision 7) is loud and as
  fast as a plain `var`.

## Consequences

### Positive

- One loader, one report form and one record form for every table, the options file and text.
- Each GDD's bad-value rule is written once, at the field, where a reviewer can compare it with
  the GDD's Limits column; `schema.md` shows it to designers.
- Load errors name the file, the place, the expectation, what was found and the consequence.
- The silent behaviours of the engine's parser (last key wins, trailing commas, numbers as floats,
  huge numbers wrapping on `int()`) are each caught or made harmless.
- Records cannot be changed after Boot without a logged error that fails the test run.
- Text never blanks and never stops the game.

### Negative

- Every table needs a record class with a guarded setter per field: about two lines a field.
  The schema line and the record line must agree; a unit test per table (Validation 9) catches a
  field declared in one and not the other.
- A designer cannot add a knob or change a range without a programmer (Decision 2).
- Our own text system means our own plural rules per language when more languages come.
- The duplicate-key scan costs about 90 µs per KB at Boot (measured on the container's CPU).

### Neutral

- Data is read once; a changed file needs a restart (no hot reload in the MVP).
- `assets/data/` holds only JSON; place data stays ADR-0001's, saves ADR-0003's.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| An engine upgrade changes the JSON reader (numbers as `int`, duplicate keys refused, the error line counted from 1) | Validation probes 1 to 6, run on each upgrade (Engine Compatibility) | The whole-number rule accepts an `int` too (one more branch); the scan stays harmless; the `+ 1` moves |
| An exported build does not carry `.json` on some platform | The export smoke test (Validation 14) on Windows, or the first exported Boot stopping with a missing required file | Add `*.json` to the preset's include filter (measured to work in the release export) |
| A GDD's limit is ambiguous and a schema picks the wrong outcome | A designer's value is refused where it should be held, seen in the Boot notice | The story names its choice (Implementation Guidelines); the GDD's owner confirms; one line changes |
| Boot time grows with data | Boot over a budget ADR-0013 sets | Skip the duplicate-key scan in release builds (shipped data passed it in CI), the largest cost measured |
| Many records with guarded setters cost memory | Memory on the reference machine | Records hold no lists where a count is fixed; per-row cost measured at about 1.4 KB, so 5,000 rows are about 7 MB (an estimate from the measured figure) |
| Rule 34's `[key]` reaches a release build | The integration test of shipped text (Validation 12) | Missing English words are a CI failure for keys named by data, though the game would still run |
| The start-up failure screen's "Try again" leaves something from the first Boot alive | The App wiring test after a forced stop and a retry | Quit only, if teardown cannot be made complete |

## GDD Requirements Addressed

| Requirement | GDD rule | How this record satisfies it |
|---|---|---|
| TR-flow-017 | Game flow, Tuning Knobs ("`think_interval` set below `max_world_step` is reported when the data is read and held"), and Creature behaviour rule 3 (the step bound, stated there) | Decision 6 step 5: Creature behaviour's schema adds a cross-file check reading Game flow's `max_world_step`; a lower `think_interval` is held to it and reported (`CheckSink.hold`), as ruling R35 settled |
| TR-party-002 | H&P rule 3 (callings: six numbers and a spread that sums to `start_attr_total`) and rule 22 (the first party) | Decisions 1, 4 and 6: `party_callings.json` and `party_first_party.json` are tables; the spread's sum is a row check against the knob `start_attr_total`; the first party's `calling` is a `ref`; its names are `text_key`s (rule 31 keeps typed names for player-made heroes only). The outcome of a bad calling is H&P's to state (proposal: refuse the row, and a first party naming a refused calling stops Boot) |
| TR-party-008 | H&P rule 12 (one catalogue: name, bearer kind, base, lo and hi, step, tier, owner; a repeat refused; closed after start-up) | Decision 5: a module's stat table is `keyed_by([&"name", &"bearer"])`, so a repeat in one file is refused; `step` is a `word` (`whole` or `hundredths`), `tier` a `whole` 0 to 3. Registering into H&P's catalogue, refusing a repeat across modules, the tier rule and closing are H&P's (architecture § 5.1 stage 9) |
| TR-actions-003 | Hero actions rule 6 (two act slots) and rule 11 (act definitions as rows; refused with its `id`; a slot naming a refused row is empty; at most `max_act_definitions`) | Decisions 4 to 7: `actions_acts.json` is a table of `ActDef` records; bad rows `REFUSE_ROW`; `max_rows_from_knob(&"actions_knobs", &"max_act_definitions")`; a slot's `ref` to a refused act is refused in its turn (Decision 6 step 4) and Hero actions leaves the slot empty |
| TR-conditions-001 | Conditions rule 2 (a kind is a row of these fields; a bad row is refused with a report; five more checks) | Decisions 4 to 6: `conditions_kinds.json` with `REFUSE_ROW` on every field; the five checks as row checks; "a kind of harm the game has" as a `ref` to Hits' harm kinds; `tick` defaults to the knob `tick_default` (`optional_from_knob`) |
| TR-conditions-017 | Interface rule 32 via Conditions rule 2 (`cond.<id>.name`, `.what`, `.ends`) | Decision 9: `text_keys_from_id(["cond.%s.name", "cond.%s.what", "cond.%s.ends"])` on the kinds table; each key's English words are checked at stage 3 (a warning; rule 34 shows `[key]` if missing) |
| TR-behaviour-018 | Creature behaviour rule 41 (profile: out of limits held; `keep_min` above `keep_max` held; more than `acts_max` acts keeps six) and rule 27 (act row refused) | Decision 5: profile fields `CLAMP`, a row check holds `keep_min`; acts are a `rows_of` with `max_rows_from_knob(... acts_max)` whose elements `REFUSE_ROW` alone, so a profile loses only the bad act; a profile with every act refused is reported (rule's Edge Cases) |
| TR-roster-001 | Roster rule 1 (a kind is a row; bad numbers held; no `id`, a used `id`, a bad `rank` or `family`, no profile or `stuff` refused), rule 2, rule 25 | Decisions 4 and 5: `roster_kinds.json` with those fields `REFUSE_ROW`, numbers `CLAMP`, `ident(...).not_in([&"standing", &"hurt", &"act"])`, `profile` a `ref`, `stuff` a `word` from Combat presentation's list; the first four kinds are rows of the shipped file |
| TR-roster-007 | Roster rules 9 to 14 (rank bands, tell against harm, blows on `all`, what a blow carries) checked when the data is read | Decision 6 step 5: the roster schema's cross-file checks, reading the band knobs and the act rows, with outcome `REPORT` |
| TR-roster-008 | Roster rule 15 (a failing kind is reported by name with the figure and the limit, still loads; a build made to ship has no report) | Decision 5: `REPORT` keeps the value; `DataCatalog(ship_build = true)` skips these checks (App passes `not OS.is_debug_build()`, which is false in a debug export and true in a release export, measured); the refuse-or-clamp part of rule 1 is TR-roster-001's row |
| TR-ui-011 | Interface rules 31 to 34 (every word from a keyed table; keys grouped by owner; English then `[key]`; each miss logged once) | Decision 9: `Text` with one file per group, key form checked, the fallback in `line`, a once-per-key log; rule 33's named values, forms and number marks; a CI grep bars `tr(` and literal player words |
| TR-feedback-019 | Combat presentation rule 50 (four options with choices and starting values; Settings stores them) | Decision 11, in part: the four options are rows of `feedback_options.json`, checked like any table and registered with Settings; the options file is read with this record's checker. **Not satisfied here**: storing and changing the player's choices, which is ADR-0015's (system 28 not yet designed) |

## Performance Implications

- **CPU, Boot** (measured on the container's CPU, not a reference machine; a 318 KB table of
  1,000 rows of 12 fields): parse 4.3 to 5.1 ms; field checks of the simple kind about 2.2 to 3.1
  ms; 1,000 records 2.2 to 7.3 ms; the duplicate-key scan 28 to 29 ms (a faster form using
  `RegEx` was slower, 38 to 46 ms, measured). Guessed for the MVP's data (a few tens of KB in all):
  under 15 ms for stage 2. Text tables: not measured; smaller still.
- **CPU, play**: reading a record field costs what a plain `var` does (measured); `Text.line`
  is a dictionary lookup plus a `format` when there are values (not measured; called only when a
  screen redraws).
- **Memory**: about 1.4 KB a record with a short list (measured, 10,000 rows); parsed dictionaries
  are dropped after Boot. Guessed under 2 MB for the MVP's data and text.
- **Load Time**: stage 2 and 3 only; nothing is loaded during play.
- **Network**: none.

## Migration Plan

None: no code or data exists. The first story builds `src/core/data/` (`DataSource`,
`ResDataSource`, `Schema`, `RowSpec`, `FieldSpec`, `CheckSink`, `DataView`, `DataCatalog`,
`ValidationReport`, `JsonScan`), `tests/support/fakes/memory_data_source.gd` and the unit tests of
Validation 1 to 9, with `core_knobs.json` (`deferred_calls_max`) as the first real file. The second
builds `src/core/text/text.gd` with `assets/text/en/sys.json` and Validation 10 to 12. The render
data (ADR-0002) and each module's tables follow with their modules.

**Rollback plan**: the record form (Decision 7) and the loader are independent; if sealed setters
prove a burden, records can fall back to plain `var`s with the CI grep of Implementation Guidelines
widened to writes on record types, without changing any data file.

## Validation Criteria

Engine probes (re-run on every engine upgrade; from this record's probe folder into
`tests/unit/data/engine_json_test.gd`, unit tests):

1. JSON numbers arrive as `float`, including `3` and array elements.
2. A repeated key keeps the last value; a trailing comma is accepted; a comment is refused.
3. `get_error_line` on an error in the fifth line of a text gives 4.
4. 2^53 + 1 reads as 2^53; `int()` of 1e400 gives the most negative 64-bit number.
5. `0.4`, `0.05` and `3.75` read by `JSON` equal the GDScript literals.
6. A write to a read-only `Array`, and a write to a sealed record, are refused with an error and
   change nothing. The error is the point, and `run.sh` turns any engine error into exit 3, so
   these two run as expected-failure cases beside the runner's own in `tests/support/selfcheck.sh`
   (it already checks a run for exit 3 and a message), not as ordinary suites.

The loader and records (unit tests on the project's runner, `tests/unit/data/`, with
`MemoryDataSource`):

7. Each kind of field accepts its good values and gives the right outcome for each bad one;
   `whole` accepts 3 and 3.0 and refuses 3.5, `"3"`, `true` and 2^53; a limit from a knob is used.
8. A missing required file, a bad `schema` version, a repeated key and an unparseable file each
   give one `STOP` naming the file (and the line, for the last two); a missing optional file, an
   unclaimed file, an unknown key and a trailing comma each give one `WARNING`; the message text
   matches `<file>: <key path>: expected <x>, found <y>; <consequence>`.
9. Creature behaviour AC-43 and AC-44 through the real behaviour schema; a repeated `id` refuses
   the second row; a refused act drops only itself from its profile; a refused condition kind
   refuses an act that `carries` it (Decision 6 step 4); the record of every table is sealed after
   `from_row` (its `_sealed` is true; the refusal itself is Validation 6) and declares the same
   fields as its schema (compared through `get_script_property_list()`).

Text (unit, `tests/unit/text/`):

10. `line` gives the player's language, then English, then `[key]`; two misses of one key write
    one log line (a `RecordingLogSink`); a missing placeholder stays as written and logs once.
11. `count_line` gives `one` for 1 and `other` for 0, 2 and 5 in English; `number(1234567.5, 1)`
    gives `1,234,567.5`; `load_language` refills in place and emits `language_changed` once.

Integration (`tests/integration/data/`, on the runner, reading the shipped files):

12. Every shipped data file loads with no `STOP`, `REFUSED` or `CLAMPED` entry; every key named by
    data has English words; every English entry has a note.
13. App with a `MemoryDataSource` holding a broken required file stops after stage 3, shows the
    start-up failure screen under `scene_root` with both choices, and "Try again" with the file
    mended reaches frame 1 with nothing left from the first Boot (the wiring test's checks).

Export (run here only on the probe; for the project, a CI step once `export_presets.cfg` exists,
since export templates are installed in the container):

14. **Export smoke test**: export the game for Linux with the default filter, run it headless with
    a flag that loads all data and text and quits; it must report no missing file. Measured on the
    probe: `.json` under `res://` is exported by the default "all resources" filter and read with
    `FileAccess` in both a debug and a release export; a `.txt` is not exported without an include
    filter. The same on Windows needs a real machine.

Real machine: 14 on Windows; Boot time of stage 2 and 3 against ADR-0013's budget.

## Related

- Architecture document, § 8 (data), § 5.1 (Boot stages 2, 3 and 13), § 6.8, § 11.2 and § 11.3,
  § 12, § 14.1 (ADR-0002's ask), § 19 row 10 (export of `.json`: answered here, measured on a
  probe), § 19 row 18 (kinds of condition are data rows read by our code; no script in data:
  kept), § 20 (JSON for data, options and text; no `TranslationServer`: confirmed).
- ADR-0002 (its render data, written in this form), ADR-0003 (saves: separate reader; its finding
  that JSON cannot make objects), ADR-0001 (manifests: a `Resource`, not this loader), ADR-0005
  (assumed, Ordering Note), ADR-0008, ADR-0009, ADR-0015, ADR-0016.
- GDDs: Game flow (rules 17 and 18, Tuning Knobs), Heroes and party (rules 3, 12, 22), Hero actions
  (rules 6, 11), Conditions (rule 2), Creature behaviour (rules 3, 27, 41), Creature roster (rules
  1, 9 to 15, 25), Interface foundation (rules 24, 31 to 34), Combat presentation (rule 50).
- `.claude/rules/data-files.md`; `design/registry/entities.yaml`.

### Asks of other documents

- **Game flow's owner**: add to rule 17 or 18 that a refused required data file at start shows a
  failure with "try again" and "quit" before any mode exists (Decision 8).
- **Interface foundation's owner**: allow App's last-resort start-up failure lines as the one
  exception to rule 31 (Decision 8).
- **The architecture document**: § 8.4's "plural forms not needed by any approved GDD" is
  contradicted by Interface rule 33 (Decision 9); § 8.2 and § 5.1's "stops play by Game flow rule
  17" reads better as "rule 18's offer, before Boot ends" (Decision 8); § 4.1's
  `DataCatalog.rows(file_id)` is `records(table_id)` and `knobs(file_id)` here; § 5.1's
  `Text.load(lang)` is `load_language(lang, report)`; § 19 row 10 can close (measured on a probe;
  the project's own export stays Validation 14).
- **ADR-0002**: its Data part's ranges are written into the schema above as proposals; the
  `instance_uniform_max` bound (255) and `HazeFormulas.fade_edge_bound` are its to confirm.
- **ADR-0004**: `ModeRow` and `FlowTuning` take Decision 7's sealed form (same names and types).
  Game flow's file is `assets/data/flow/flow_knobs.json` (record `FlowTuning`) and its mode table
  `flow_modes.json` (records `ModeRow`); their schema, including rule 12's refusal of a mode with
  a missing field or an unknown context, is Game flow's first data story, in this form.
- **ADR-0005**: assumptions A1 to A5 (Ordering Note).
- **ADR-0015**: what a bad option value in `user://settings.json` does (proposal in Decision 11).

## Review record

Written 2026-12-12; not yet reviewed.
