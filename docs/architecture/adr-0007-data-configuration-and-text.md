# ADR-0007: Data, configuration and text

## Status

Accepted

> Accepted on 2026-12-13 by the owner's own word, set by the coordinating agent (the
> template's rule). Asked whether to mark thirteen records accepted (ADR-0004 to ADR-0013,
> ADR-0015, ADR-0017 and ADR-0018, holding back ADR-0014 while a new way of making creatures
> is tried), the owner answered "Yes". The reviews are in this record's Review record.

## Date

2026-12-12

## Last Verified

2026-12-12, Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf), agents' cloud container, Linux x86_64,
headless. Probes are kept in the repository at `prototypes/adr-probes/adr-0007/` (its README lists
what was left out: the exported builds); each script is named where its
result is used. First form: how `JSON` reads numbers, repeated keys, trailing commas, comments and
its error line; decimals; read-only records and arrays; cost per row; a duplicate-key scan;
`TranslationServer`; `String.format`; public names. The `--doctool` class reference has no class
that checks data against a schema. Second form (after the review): `oneof_probe.gd`,
`key_probe.gd`, `typed_probe.gd`, `seal_probe.gd`, `names_final.gd` (every public name below), and
the probe exported for Linux three ways (debug, default "all resources" filter; release, same;
release with include filter `*.json, *.txt`), each binary run headless.

Third form (after the confirming look, text only, no new probe): Decision 8 checked against
ADR-0004 as of `5d39a7e` and ADR-0006 Decision 5.

Not measured: Windows or macOS; an export of this project (no `export_presets.cfg` yet); CSV or PO
import; Boot time with the real data.

## Decision Makers

The coordinating agent (architecture) and the author (an agent of the team), on the owner's
standing delegation. The owner may overrule any of it. Reviews: see Review record.

## Summary

Every tuning knob and definition is a JSON file under `res://assets/data/<slug>/`, read once at
Boot by one loader (`DataCatalog`) and checked against a `Schema` written in the owning module's
code: kind, range, unit, owner, and what a bad value does (refuse the row, hold the number to its
range, only report, or refuse the file; a refused required file stops the game before play with an
offer to try again or quit). Whole numbers are judged by value, since the engine reads every JSON
number as a `float`, and a JSON value is compared with listed or keyed values only after that
conversion. Play code never reads a dictionary: rows become typed `RefCounted` records, sealed
after Boot, in typed read-only arrays. Words come from our own JSON text tables behind `Text`, with
Interface rule 34's fallback and rule 33's values, plural forms and number marks; the engine's
`TranslationServer` is not used.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (file reading, JSON, text) |
| **Layer** | Foundation |
| **Knowledge Risk** | LOW for the APIs used (nothing used changed in 4.4 to 4.7 per `breaking-changes.md`); the engine as a whole is HIGH |
| **References Consulted** | `VERSION.md`, `breaking-changes.md`, `current-best-practices.md`, `deprecated-apis.md`, `modules/ui.md` (it recommends `tr()`; Decision 9 departs). Nothing there on `JSON`, `FileAccess`, `DirAccess`, export filters or `Translation`: NOT SOURCEABLE, so measured |
| **Post-Cutoff APIs Used** | `@abstract` (4.5; works in 4.7.2, architecture § 11.2). Older and measured here: `JSON.new().parse`, `get_error_line`, `FileAccess.get_file_as_string`, `DirAccess`, `Array.make_read_only`, the typed `Array` constructor (their age from memory, not verified) |
| **Avoided** | `JSON.parse_string` (prints an engine error, gives no line); `JSON.to_native` (ADR-0003 Decision 9); `TranslationServer`, `tr()`, CSV and PO (Decision 9); `load()` of a `.json`; `Array.has`, `in`, `find` and dictionary keys on an unconverted JSON number (Decision 4); packed arrays in records (a getter hands out the record's own, writable) |
| **Verification Required** | (1) Validation 16 on this project's first export, and on Windows. (2) On every engine upgrade, Validation 1 to 6 |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0004, ADR-0005 |
| **Enables** | ADR-0008, ADR-0009, ADR-0015 (options file), ADR-0018 (tables, `extra_rows_file`), ADR-0016 (localisation), the render-data story of ADR-0002 (not the record), every module's first data story |
| **Blocks** | Every story that reads a data file or shows a word; Milestone-1 coding |
| **Ordering Note** | **ADR-0004** (Proposed): its `ModeRow` and `FlowTuning` take Decision 7's sealed form; Decision 8 uses its `ModeRequests.request` and `top_changed`; a stop at Boot means its frame 1 is never reached. **ADR-0005** is not written. Assumed exactly: (A1) App builds one `DataCatalog` and one `Text` at Boot stages 2 and 3 and keeps them until quit; `Text` refills in place on a change of language. (A2) A module never receives the catalog, a path or a dictionary: App hands it the typed read-only arrays the catalog builds. (A3) A module's `Schema` is a class in its folder, built by App with no arguments. (A4) `Log` reaches both by injection. (A5) `Text` is handed by `setup` to every Node that shows words. If ADR-0005 decides otherwise, Key Interfaces change; the loader and the checks do not |

## Context

### Problem Statement

The GDDs put every tuning value in data and give rules for a bad value: refuse the row (Conditions
rule 2, Creature behaviour rule 27, Hero actions rule 11, roster rule 1), hold it to a limit
(Creature behaviour rule 41, roster rule 1), report and change nothing (roster rule 15), or hold it
to another system's value (Creature behaviour rule 3). Interface rules 31 to 34 say every word comes
from a keyed table with a fixed fallback. The architecture (§ 8) chose JSON; this record decides the
loader, the checks, the records and the text.

### Current State

No code, data or text exists. ADR-0002 named `assets/data/render/render_knobs.json` and left its
schema here. ADR-0003 has its own JSON reader for saves.

### Constraints

GDScript, no add-ons; values are data; the data-files rule (valid JSON, `[system]_[name].json`,
snake_case keys, documented schema and meanings, no orphans, versions); no autoloads; unit tests do
no file input or output.

### Requirements

One loader (§ 8.1); each GDD's bad-value rule exact per field; an actionable message (file, place,
expected, found, consequence); records play code cannot change; rule 34's fallback.

## Decision

### 1. Where data lives, and its two shapes

`res://assets/data/<slug>/<slug>_<name>.json`, a JSON object with a whole-number `schema` (the
shape's version) and one of:

- **A knobs file**: `{"schema": 1, "knobs": {"<key>": <value>, ...}}`.
- **A table**: `{"schema": 1, "rows": [{"id": "<id>", ...}, ...]}`, in file order.

Not this loader's: saves (ADR-0003), place manifests (ADR-0001, a `Resource`), the player's
`user://settings.json` (Settings' own reader on `JsonScan`, ADR-0015 Decision 3).

### 2. A schema is code in the owning module; it names the required files

Each module has one `Schema` subclass in its folder (`conditions_schema.gd`). Its `_init` declares
the files, whether each is required, the version read, and every field: kind, range, unit, meaning,
owner, registry name, bad-value outcome. It may add row and cross-file checks.

- A file id is the file name without `.json` and begins with the module's slug and `_`.
- A **required** file missing, unreadable, not JSON, of an unread `schema` version, or refused as a
  whole **stops Boot** (Decision 8). Decision 5 case a covers an optional one.
- A file no schema claims is a warning; one claimed twice stops Boot. An unknown key is a warning
  naming the nearest known key.
- A table may ask `whole_file()`: any row fault then refuses the file. Used where a file's order is
  an index (`world_nav_classes`). (Note, 2026-12-14, world queries story 029b.)
- No migration for shipped data: shape, schema and version change in one commit.
- **Rows from a second owner.** The owner declares a table with `table_file`; another module declares
  its own file with `extra_rows_file(file_id, version, required, into_table)` (for example
  `items_acts.json` into `actions_acts` when 22 Items gives weapons acts, Hero actions rule 11). Its
  rows are checked by the owner's `RowSpec`, come after the owner's in schema order, share one id
  space and count toward the row limit. The means is general: any table may take extra files, not
  only the settings table; their rows are checked by the table's own `RowSpec` and reported under
  the file they came from. Files today: `assets/data/hits/hits_kinds.json` (Hits) takes
  `assets/data/conditions/conditions_harm_kinds.json` (Conditions, `venom`), ADR-0018 Decision 7;
  `settings_options` takes each owner's `<slug>_options.json`, ADR-0015 Decision 2.
- **A file's slug** is the slug of the `Schema` that declares the file (its id's part before the
  slug's `_`); for an extra rows file, the second owner's. **`key_slug_is_file_slug()`**: a table
  with a `dotted_key` key may require each row's first key part to equal that slug
  (`movement.view_fov` only in a `movement` file). A row that fails is refused (`REFUSED`), one
  entry per row naming the file, the key and the expected slug.

Why code: a GDD's limits are rules its acceptance criteria test; code types the checks and carries
the rules no declarative form expresses (Alternative 1). A designer edits only JSON; a new knob is
one schema line with the code that reads it.

### 3. Reading a file: the parser, its error, duplicate keys

- `FileAccess.get_file_as_string` behind a `DataSource` (it strips a byte order mark), then
  `JSON.new().parse(text)`.
- **The error line** is `get_error_line() + 1` (an error on line 5 gives 4, measured), with
  `get_error_message()`: `assets/data/behaviour/behaviour_acts.json: line 5: not valid JSON: Expected '}' or ','`.
- The parser lets through a repeated key (the last wins), a trailing comma, `01` and `1.`; it refuses
  comments, `NaN`, `Infinity`, `+1`, `.5`, hex, single quotes, unquoted keys (`json_probe.gd`).
- **`JsonScan`** (ours, about 60 lines) then finds **a repeated key**, which refuses the file, and **a
  trailing comma**, a warning, each with its line (`perf_probe.gd`).

### 4. Kinds of field, the whole-number rule, and comparing JSON values

| Kind | JSON | Becomes | Checked |
|---|---|---|---|
| `whole` | number | `int` | the whole-number rule, then the range |
| `number` | number | `float` | finite, then the range |
| `flag` | `true`/`false` | `bool` | anything else refused |
| `word` | string | `StringName` | in the schema's list, exact case |
| `one_of` | number or string | `int` if the list is whole numbers, else as written | the rule below |
| `ident` | string | `StringName` | the identifier rule |
| `dotted_key` | string | `StringName` | the dotted-name rule |
| `text_key` | string | `StringName` | rule 32's key form; no words is a warning (rule 34) |
| `ref` | string | `StringName` | an `ident` or `dotted_key` key existing, after refusals, in the named table |
| `list_of` | array | typed read-only `Array` | each item; count `min` to `max` |
| `rows_of` | array of objects | typed read-only `Array` of records | each element a row, refused alone |
| `object` | object | nested sealed record | its own fields |

**The whole-number rule.** Every JSON number arrives as a `float` (`3`, `-0`, `1e2`, array elements;
`json_probe.gd`). So: (1) a finite `float`; (2) `x == floor(x)`, so `3.0` is 3 and `3.5` refused;
(3) the range compared **as a float, before `int()`**, since `int()` of 2^64 or 1e400 gives the most
negative 64-bit number; (4) with no limit, plus or minus `Schema.WHOLE_LIMIT` (2^53 - 1), as 2^53 + 1
reads as 2^53; (5) then `int()`.

**Comparing with listed or keyed values.** `[1, 2, 4].has(4.0)`, `4.0 in [1, 2, 4]`,
`find` and `{4: ...}.has(4.0)` all fail; only `==` element by element holds (`oneof_probe.gd`). So:

- A `one_of` whose values are all whole numbers puts the value through the whole-number rule and
  compares it as an `int`. Measured on `msaa` against `[1, 2, 4]`: `4` and `4.0` accepted as 4; `3`
  refused (not listed); `4.5`, `"4"`, `true` refused (not whole).
- Any other `one_of` compares element by element, same type, `==`. A mixed list is a schema fault
  (Validation 9).
- **Never** `has`, `in`, `find` or a dictionary key on an unconverted JSON value. Key fields,
  duplicate checks and `ref` targets compare converted values; a `ref` names only an `ident` or `dotted_key` key.
- Words are safe: `String` and `StringName` match by `==`, by `has` on `Array[StringName]`, and as
  dictionary keys either way (`oneof_probe.gd`, `key_probe.gd`).

**The identifier rule.** Lower-case letters, digits and `_`, a leading letter, at most 32 characters,
so an id can be a word of a text key and a file id. A schema may add reserved words (roster rule 1).
Stricter than Hero actions rule 11 (an ask aligns it).

**The dotted-name rule** (`dotted_key`, for Sound rule 32's names such as `creature.rat.windup`):
one or more segments, each a lower-case letter followed by lower-case letters, digits and `_`,
joined by single dots; no leading, trailing or doubled dot. The data name is the code name, so no
stand-in spelling. It may key a table and be a `ref` target, and is checked at load with the same
outcomes as `ident` (in a table the row is refused; never an unknown name at run time). It differs
from `ident` in allowing dots and having no 32-character limit, so it is never a word of a text key:
`text_keys_from_id` is only for `ident`-keyed tables. Every key pattern matches the whole string,
`\A...\z`, never `^...$`: in the engine's RegEx `$` also accepts a final newline (`a.b` plus a
newline passed with `$` and failed with `\z`; a ten-line probe run on 2026-12-13, not kept, restated as
Validation 7's cases).

**Decimals compare exactly.** All 2,000,000 six-place decimals to 2.0 and 200,000 three-place
decimals to 200.0 read as the correctly rounded double; 13 GDD limits equal the literals
(`dec_probe.gd`, `dec6.gd`). Creature behaviour AC-43's "`tell` 0.4 is accepted" holds.

### 5. What a bad value does

| Outcome | What happens | GDDs |
|---|---|---|
| `REFUSE_ROW` | The row (or `rows_of` element) is dropped and reported; whatever names it gets nothing | Conditions 2; Creature behaviour 27; Hero actions 11; roster 1; Sound 32 (a bad dotted name) |
| `CLAMP` | A value **of the right kind** out of range is held to the nearest limit and reported | Creature behaviour 41; roster 1 (numbers); knobs (§ 8.2) |
| `REPORT` | Reported with figure and limit, kept. Not run in a release build (roster 15) | roster 10 to 15 |
| `REFUSE_FILE` | The file is refused | a knob missing, wrong, or not listed, with no default |

A field with no `on_bad` takes `REFUSE_FILE` in a knobs file and `REFUSE_ROW` in a table.

**Cases the loader must not guess** (Validation 10a to 10f):

| Case | Outcome |
|---|---|
| a. An **optional** file present but malformed (not JSON, unread version, repeated key, refused whole) | Treated as absent: a table is empty, a knobs file takes its declared defaults (an optional knobs file must declare one per field). One `REFUSED` entry, shown by the development Notice. Never a stop |
| b. The **wrong kind** (a fraction in `whole`, a word in a number) | Never clamped or rounded, even under `CLAMP`. In a table the row is refused; in a knobs file the declared default stands with a `REFUSED` entry if there is one, else the file is refused |
| c. **No limit** | One spelling: `Schema.WHOLE_LIMIT` as `hi`, its negative as `lo`, for `whole` and `number`. No `INF` |
| d. A **literal and a knob limit** | The tighter holds |
| e. **Knob order** | A knob another field's limit reads is checked and clamped first, across all knobs files, then file order. Every knobs file before any table. A cycle is a schema fault, caught by the schemas test, never at Boot |
| f. **`nullable()`** | The record keeps the field typed and adds a flag: `room_light_reach_max: float`, `room_light_reach_max_set: bool`; the flag is sealed like any field, set by `from_row`. Unset, the float is `NAN` and its getter writes an error when read, which fails a test run (`run.sh` exit 3). Only `nullable()` fields have that getter (reads about 1.8 times a plain `var`); a generic dump of a record's properties raises the error on an unset one, which is accepted |

**Defaults** are a rule the GDD states ("0 unless stated") or another knob (Conditions rule 2's
`tick_default`), never a literal tuning value in code.

**Duplicate ids.** The second row with a used key is refused, both row numbers in the message. A
table keyed by several fields (H&P rule 12: name and bearer) applies it to the converted tuple.

**Row limits.** Literal or a knob; rows past it refused. `max_act_definitions` (512) counts every
row of `actions_acts`, the owner's then each extra file's, refused rows not counted.

### 6. The order of checks at Boot

`DataCatalog.load_all`: (1) list `res://assets/data/` recursively, read, parse, scan; report
unclaimed and missing files; (2) knobs files in dependency order; (3) tables row by row: fields, row
checks (`aim_lock` no longer than `tell`), duplicate keys, row limit; (4) references, repeated until
nothing changes; (5) cross-file checks (roster rules 10 to 14; Game flow's modes against Input's
contexts); (6) records and typed arrays, parsed dictionaries dropped. Then the catalog is closed.

### 7. Typed records, sealed after Boot

Each table's rows become one record class of the owning module (`ActDef`, `ModeRow`, ...); each
knobs file one record (`FlowTuning`, `RenderKnobs`). ADR-0004's `ModeRow` and `FlowTuning` take
this form, names and types unchanged.

- Public typed `var`s, each with a setter that refuses a write once sealed (`push_error`, value
  unchanged). Reads cost what a plain `var` does (100,000: 5.1 against 5.4 ms; a getter 9.3 ms). A
  getter-only property ignores a write silently (Alternative 5).
- **The seal cannot be reopened**: `_sealed`'s setter refuses `false` once true (`seal_probe.gd`),
  and a CI grep finds no `_sealed` outside record files.
- Lists are typed, read-only `Array`s; shallow, so nested rows are sealed records. No packed arrays.
- A static `from_row(row)` builds from a checked, converted row and seals; it checks nothing.
- **The catalog builds the typed array**: `records()` returns
  `Array([], TYPE_OBJECT, &"RefCounted", script)` with the record's own script, filled and made
  read-only. Assigned to an `Array[ActDef]` it stays the same read-only array; `assign` or the typed
  constructor would make a writable copy (`typed_probe.gd`), so App never converts. `knobs()`
  returns `RefCounted`; App casts with `as`, a null cast a fault at Boot.
- No public field shadows a member of `Object`, `RefCounted`, `Node` or `Resource` (no `name`).

### 8. What the player sees: a stop at start, and the development Notice

**A stop.** App checks `report.stops_boot()` after stage 2. If true, it runs stage 3 (`Text`) and
nothing after it (no Settings, Game flow or world; ADR-0004's frame 1 never comes), and shows **the
start-up failure screen**: engine `Control`s in the engine's default font and theme (accepted as
off-style: the kit or fonts may be what failed), their own focus and `pressed` signals; a line that
the data is damaged, the first `STOP` entry, the log's path; **Try again** and **Quit**. Focus starts
on Quit; `back` is the engine's `ui_cancel` with its built-in defaults (Input's bindings may be the
failed file).

**Both choices in every build, one code path.** Try again tears down what App built, in reverse
order, and runs Boot from stage 1. In an exported build it helps only a passing read failure, since
the data is inside the pack; in an editor run it is how a developer mends a file. Game flow rule
18's offer is kept whole. Words from `Text` (`sys.boot.failed.title`, `.body`, `.try_again`,
`.quit`); if the English `sys` table fails too, App's four English lines in code, the only words not
from a table. Game flow gives Boot no failure path; this is rule 18's offer one step earlier, before
the mode table exists (an ask of its owner).

**The development Notice.** Every entry is logged as found. In a build where `OS.is_debug_build()`
is true, and only if the report holds any non-`STOP` entry, one Notice shows the counts by outcome,
"the full list is in the log", and Continue. **Never over Boot** (rule 11's table). It goes over the
**first base mode entered after Boot**: Title, or Loading in the combat room. Not over Exploring:
Interface rule 24 bars a self-raised Notice over a running world; Loading is stopped and may carry
one (ADR-0004's stall Notice sits there).

The call: at Boot stage 11 App connects `src/app/data_report_notice.gd` (not in a release build) to
`ModeRequests.top_changed(top: TopState)`. The first time the top is a base mode other than Boot
(ADR-0004 Decision 5 "Frame 1": Boot on frame 1, Loading entered on frame 2), the handler does
only what ADR-0006 Decision 5 allows: it sets its private `_posted` flag (doing nothing when it is
already set) and defers one named method, `_post_report`; no `CONNECT_ONE_SHOT` (ADR-0006
Avoided). The helper holds its `_deferrer` as ADR-0006 Decision 8's holders do (an ask adds it to
that list). `_post_report`, run from the drain, disconnects and calls the kit's `Notices.post`,
which asks `ModeRequests.request(&"notice", asker)` with the kit's `ModeAsker` (ADR-0004 Key
Interfaces and Decision 9; `post`'s signature is ADR-0011's). A refused request, or Loading ending
into Exploring before the Notice opens, only writes to the log; the Notice is never asked for again
over Exploring (rule 24). The Notice is Interface foundation's own mode, so Continue is the kit's to
handle: it leaves the Notice itself, and Game flow's `ModeChoices` is not told (that base is for
modes Game flow owns). The failure screen is outside the modes and uses neither. This is a new
Notice the design does not list (ruling R60 lists the player's); an ask of Game flow's owner adds
it.

### 9. Text tables, keys and Interface rules 31 to 34

`res://assets/text/<lang>/<group>.json`, one file per rule-32 group (`ui`, `action`, `hero`,
`stat`, `cond`, `act`, `creature`, `item`, `spell`, `skill`, `place`, `person`, `line`, `journal`,
`sound`, `sys`):

```json
{"schema": 1, "language": "en", "group": "ui", "entries": {
  "ui.hud.arrows_left": {"forms": {"one": "{count} arrow", "other": "{count} arrows"}, "note": "Under the quiver. {count}: arrows left."},
  "ui.hud.paused": {"words": "Paused", "note": "Over the world while paused."}}}
```

- An entry has `words` or `forms` (rule 33; `zero`, `one`, `two`, `few`, `many`, `other`). Every
  English entry has a `note` (rule 32).
- **Key form**: two to five words of `[a-z0-9_]` joined by dots, at most 64 characters, the first
  word the file's `group`. A bad key, a repeat, or no `words`/`forms` is reported and left out.
  **Text never stops Boot**; a missing text file is a warning.
- **`load_language(lang, report)`** loads English, then `lang`.
- **`line(key, args)`**: the player's language, else English, else `"[" + key + "]"`; the first miss
  of a key logs once (`warn`, tag `text`).
- **Values**: `{name}` from `args`, numbers via `number`; a missing value stays as written
  (`String.format` does the same, `tr_probe.gd`) and logs once.
- **Counts**: `count_line(key, count, args)` picks the form by the language's rule in `Text`'s code
  (MVP: English, `one` for 1, else `other`); no rule or no form falls to `other`, then English.
- **Numbers**: `number(value, decimals)` uses `sys.number.thousands_mark` and `.decimal_mark`
  (`TranslationServer.format_number` does not group thousands, measured).
- Button pictures (`{action:use}`) are the kit's (ADR-0011, ADR-0009).
- **Keys named by data** (`text_key` fields; `cond.<id>.name` and the like) are collected by the
  catalog; `Text.check_keys` warns on each with no English words.
- A change of language refills in place and emits `language_changed`. The MVP ships English only.
- Kit Controls set `auto_translate_mode` off.

Why not `TranslationServer`: a key missing everywhere comes back bare, with no hook for rule 34's
log (`tr_probe.gd`; Alternative 3).

### 10. Localisation: room left, not decided

ADR-0016 decides languages, translators' tools, plural rules beyond English, right-to-left text,
fonts, and whether `TranslationServer` sits behind `Text`. Known extension points: `count_line` has
no room for gender or a context string (a later added argument); pseudo-localisation is cheap to add
in `Text`.

### 11. The player's files: `check_text` and `JsonScan`

`DataCatalog.check_text(spec, path, text, report)` checks any text against a `FileSpec` by Decisions
3 to 5; Settings uses it for `user://bindings.json`, so a repeated key refuses that file and a
trailing comma is a `WARNING`. `user://settings.json` is read leniently by Settings' own
`OptionsReader` on `JsonScan` (ADR-0015 Decision 3, ruling 28). `check_text` **migrates nothing**.
Met by ADR-0015: options are rows of each owner's `<slug>_options.json` added by `extra_rows_file`
with `key_slug_is_file_slug()`, each default only in its row, never in a knobs file (Decision 2,
ruling 25); versions and migration, ADR-0003's as model, and bad option values (Decisions 3, 4).

### 12. How a test gives its own data

- Modules take records, never paths. Unit tests use factories in `tests/support/factories/`
  (`ActDefs.reach_strike(0.6)`), which call `from_row`.
- A schema test runs `load_all` on a `MemoryDataSource` (fake `DataSource`, `tests/support/fakes/`),
  passing **every schema the module's references and cross-file checks read**, each with a minimal
  file from `DataFixtures.minimal_files(slug)` (`tests/support/factories/data_fixtures.gd`).
- One integration test loads every shipped file (`tests/integration/data/shipped_data_test.gd`).

### 13. Documented schemas

`tools/data/write_schema_docs.gd` writes `src/<module>/schema.md` from each `Schema`; an integration
test fails if it differs (§ 8.1). It is where each number's meaning lives. A check against
`design/registry/entities.yaml` is a tooling story.

### Architecture Diagram

```
 Stage 2: App -- schemas --> DataCatalog.load_all(root, schemas) <-- ResDataSource
            1 read, parse, JsonScan  2 knobs  3 tables  4 refs  5 cross-file  6 records
                                        |
 Stage 3: Text.load_language --> ValidationReport (STOP|REFUSED|CLAMPED|REPORTED|WARNING)
                                        |
                   stops_boot()? yes: failure screen (Try again | Quit)
                                 no:  App hands modules records(); dev Notice after Boot
```

### Key Interfaces

```gdscript
# src/core/data/data_source.gd  (faked by tests/support/fakes/memory_data_source.gd)
@abstract class_name DataSource extends RefCounted
@abstract func list_json(root: String) -> PackedStringArray   ## sorted; empty if none
@abstract func has_file(path: String) -> bool
@abstract func read_text(path: String) -> String              ## empty when unreadable

# src/core/data/res_data_source.gd: FileAccess and DirAccess over res://
class_name ResDataSource extends DataSource

# src/core/data/schema.gd
class_name Schema extends RefCounted
enum Bad { REFUSE_ROW, CLAMP, REPORT, REFUSE_FILE }
const WHOLE_LIMIT: int = 9007199254740991   ## "no limit" (Decision 5, case c)
func _init(slug: StringName) -> void
func knobs_file(file_id: StringName, version: int, required: bool, knobs: RowSpec, record_maker: Callable) -> FileSpec
func table_file(file_id: StringName, version: int, required: bool, rows: RowSpec, record_maker: Callable) -> FileSpec
## Rows for another module's table, checked by its RowSpec (Decision 2).
func extra_rows_file(file_id: StringName, version: int, required: bool, into_table: StringName) -> FileSpec
## func(view: DataView, out: CheckSink) -> void, run at Decision 6 step 5.
func check_across(check: Callable) -> void

# src/core/data/row_spec.gd
class_name RowSpec extends RefCounted
func keyed_by(fields: Array[StringName]) -> RowSpec   ## default [&"id"]; compared converted
func max_rows(count: int) -> RowSpec                  ## counts extra files too
func max_rows_from_knob(file_id: StringName, knob: StringName) -> RowSpec
func check_row(check: Callable) -> RowSpec            ## func(row: Dictionary, out: CheckSink)
func text_keys_from_id(patterns: PackedStringArray) -> RowSpec   ## e.g. "cond.%s.name"
## For a dotted_key key: each row's first key part must equal the slug of the file the row came
## from (the second owner's for extra rows); otherwise the row is refused (Decision 2).
func key_slug_is_file_slug() -> RowSpec
func whole(key: StringName, lo: int, hi: int, unit: StringName = &"") -> FieldSpec
func number(key: StringName, lo: float, hi: float, unit: StringName = &"") -> FieldSpec
func flag(key: StringName) -> FieldSpec
func word(key: StringName, words: Array[StringName]) -> FieldSpec
func one_of(key: StringName, values: Array) -> FieldSpec   ## all whole numbers, or one other kind
func ident(key: StringName) -> FieldSpec
func dotted_key(key: StringName) -> FieldSpec   ## e.g. creature.rat.windup; may key a table
func text_key(key: StringName) -> FieldSpec
func ref(key: StringName, table_id: StringName) -> FieldSpec
func list_of(key: StringName, item: FieldSpec, min_count: int, max_count: int) -> FieldSpec
func rows_of(key: StringName, rows: RowSpec, min_count: int, max_count: int, record_maker: Callable) -> FieldSpec
func object(key: StringName, fields: RowSpec, record_maker: Callable) -> FieldSpec

# src/core/data/field_spec.gd: builder calls return self
class_name FieldSpec extends RefCounted
func on_bad(outcome: Schema.Bad) -> FieldSpec        ## CLAMP or REPORT
func optional(default_value: Variant) -> FieldSpec   ## a default the GDD states
func optional_from_knob(file_id: StringName, knob: StringName) -> FieldSpec
func nullable() -> FieldSpec                         ## record adds <key>_set: bool
func lo_from_knob(file_id: StringName, knob: StringName) -> FieldSpec   ## tighter limit holds
func hi_from_knob(file_id: StringName, knob: StringName) -> FieldSpec
func not_in(words: Array[StringName]) -> FieldSpec
func means(text: String) -> FieldSpec                ## for schema.md
func owned_by(gdd: StringName) -> FieldSpec
func registry(entry: StringName) -> FieldSpec        ## name in entities.yaml

# src/core/data/check_sink.gd: each call adds one report entry
class_name CheckSink extends RefCounted
func refuse_row(key_path: String, expected: String, found: Variant) -> void
func hold(key_path: String, expected: String, found: Variant, held_to: Variant) -> void
func remark(key_path: String, expected: String, found: Variant) -> void
func refuse_file(key_path: String, expected: String, found: Variant) -> void

# src/core/data/data_view.gd: checked values during cross-file checks
class_name DataView extends RefCounted
func knob_value(file_id: StringName, knob: StringName) -> Variant
func rows_of_table(table_id: StringName) -> Array[Dictionary]

# src/core/data/data_catalog.gd
class_name DataCatalog extends RefCounted
## ship_build true skips REPORT checks; App passes not OS.is_debug_build().
func _init(source: DataSource, logger: Log, ship_build: bool) -> void
func load_all(root: String, schemas: Array[Schema]) -> ValidationReport   ## once
## Typed with the record's script, read-only, built here. Assign to Array[T]; never convert.
func records(table_id: StringName) -> Array
## Cast by App with `as`; null and a logged fault if absent.
func knobs(file_id: StringName) -> RefCounted
func named_text_keys() -> Array[StringName]
## Migrates nothing. The checked Dictionary, or null when refused.
func check_text(spec: FileSpec, path: String, text: String, report: ValidationReport) -> Variant

# src/core/data/validation_report.gd
class_name ValidationReport extends RefCounted
enum Outcome { STOP, REFUSED, CLAMPED, REPORTED, WARNING }
func add_entry(outcome: Outcome, file: String, key_path: String, expected: String, found: String, consequence: String) -> void
func stops_boot() -> bool
func count_of(outcome: Outcome) -> int
func entries() -> Array[ReportEntry]
func as_lines() -> PackedStringArray   ## "<file>: <key path>: expected <x>, found <y>; <consequence>"

# src/core/data/json_scan.gd
class_name JsonScan extends RefCounted
## Used by src/core/data/ and src/settings/ (ADR-0015 Decision 3).
## {"line": int from 1, "what": &"repeated_key" or &"trailing_comma", "key": String}
static func problems(text: String) -> Array[Dictionary]

# src/core/text/text.gd
class_name Text extends RefCounted
signal language_changed()
func _init(source: DataSource, logger: Log) -> void
func load_language(lang: StringName, report: ValidationReport) -> void   ## never stops Boot
func line(key: StringName, args: Dictionary = {}) -> String              ## rule 34
func count_line(key: StringName, count: int, args: Dictionary = {}) -> String   ## rule 33
func number(value: float, decimals: int) -> String                       ## rule 33
func has_words(key: StringName) -> bool
func check_keys(keys: Array[StringName], report: ValidationReport) -> void
```

`ReportEntry` is a sealed record (`outcome`, `file`, `key_path`, `expected`, `found`,
`consequence`). `FileSpec` holds `file_id`, `version`, `required`, its `RowSpec`, `record_maker`,
and `into_table` for an extra file. Every public name here and in the records below was checked
against `Object`, `RefCounted`, `Node` and `Resource` in 4.7.2 (`names_final.gd`): no clash. Avoided
because they clash: `free`, `to_string`, `duplicate`, `owner`, `get_name`, `set_name`,
`emit_changed`.

**A record** (abridged; both setter forms parse and run in 4.7.2, `act_use.gd`, `seal_probe.gd`):

```gdscript
class_name ActDef extends RefCounted
var tell: float:
	set(value): if _write_ok(&"tell"): tell = value
var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("ActDef: a sealed record cannot be reopened")
			return
		_sealed = value

static func from_row(row: Dictionary) -> ActDef:
	var act := ActDef.new()
	act.tell = row["tell"]
	act._sealed = true
	return act

func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("ActDef is read-only: %s" % field)
	return not _sealed
```

**ADR-0002's render data** (`render_knobs.json`, a required knobs file with the keys ADR-0002's Key
Interfaces lists (its knob table and `shadow_looks`) and their starting values). The lines of `RenderSchema` that use this record's harder rules:

```gdscript
k.whole(&"world_lines", 360, 1080, &"lines").on_bad(Bad.CLAMP)
k.one_of(&"msaa", [1, 2, 4])                       # whole-number one_of: 4 and 4.0 pass
look.one_of(&"map_size", [1024, 2048, 4096])       # each shadow look's map size
k.number(&"haze_blend", 1.0, 8.0, &"m").on_bad(Bad.CLAMP)
k.number(&"haze_blend_side", 0.5, 8.0, &"m").hi_from_knob(&"render_knobs", &"haze_blend").on_bad(Bad.CLAMP)
k.whole(&"instance_uniform_max", 0, 255).on_bad(Bad.CLAMP)   # 255: container driver's cap
k.number(&"room_light_reach_max", 0.0, Schema.WHOLE_LIMIT, &"m").nullable().on_bad(Bad.CLAMP)
check_across(_check_haze_edge)   # haze_fade_edge held to HazeFormulas.fade_edge_bound(blend, side), after haze_blend and haze_blend_side are held
```

A missing or wrong `msaa`, `shadow_look`, `shadow_looks`, `shade_patch` or `shadow_skirt` refuses
the file, so Boot stops naming it. `haze_blend` is held before `haze_blend_side` reads it (cases d, e).
`RenderKnobs` has `room_light_reach_max` and `room_light_reach_max_set` (case f). `HazeFormulas` is
ADR-0002's.

**Data named by later records** (ADR-0010, ADR-0011, ADR-0014):

- **File names.** `assets/data/world/world_ground_kinds.json`, `world_nav_classes.json` (ADR-0010,
  renamed: met), `assets/data/figures/figures_kinds.json`, `figures_knobs.json`.
- **`assets/data/ui/ui_look.json`** (ADR-0011's `KitLook`): read by `DataCatalog` at stage 2 with the
  kit's schema like any file; the kit takes the sealed record, never a path or its own loader.
- **`GroundKind`** (`id`, `footfall`, `wade`, `cannot_stand`): `ident`, a `ref` to the sound
  table's `dotted_key`, two `flag`s. **`NavClass`**: radius and height a multiple of 0.125 is a
  row check that refuses the file (ADR-0010 Decision 12), tested as `x / 0.125 == floor(x / 0.125)`,
  exact because 0.125 is a power of two. **`CollisionKnobs`**: a sealed knobs record.
- **`FigureKind`**: `number(&"skirt_strength", 0.0, 0.7)` and `number(&"patch_strength", 0.0,
  1.0)`; `feet` is a `list_of` 2 to 4 `word`s with a row check refusing 3; `clips` is an `object`
  with one optional field per look family (no kind with free keys is granted: its keys would go
  unchecked). ADR-0014's `setup(kinds: Dictionary[StringName, FigureKind], ...)` is allowed as an
  index App builds from `records()`, typed and made read-only (shallow is enough, since values are
  sealed records); A2 is kept, as the module still receives no catalog, path or raw dictionary.

### Implementation Guidelines

- Play code **must never** read a data `Dictionary`, a path, or the catalog.
- Every data file **must** be declared by exactly one schema (or one owner plus extra files).
- Limits **must** be the GDD's; a knob limit **must** name the knob. A default **must** be a stated
  rule or a knob. An outcome the GDD leaves silent takes Decision 5's default, named in the story.
- Parse with `JSON.new().parse` only; a line is `get_error_line() + 1`.
- Range-check a `whole` as a `float` before `int()`; **never** match an unconverted JSON value by
  `has`, `in`, `find` or a dictionary key.
- Records sealed by `from_row`; lists typed and read-only; no packed arrays, dictionaries or unsealed
  nested objects. App takes `records()` as it is.
- Every shown word **must** come from `Text.line` or `count_line`, except App's last-resort lines;
  kit Controls set `auto_translate_mode` off; every English entry has a `note`.
- Unit tests use `MemoryDataSource`, `DataFixtures` or factories; only `tests/integration/data/`
  reads `res://assets/`.
- **Every export preset must** use `export_filter="all_resources"` and include `*.json` in its
  include filter.
- CI greps: no `JSON.parse_string`, `JSON.to_native`, `tr(` or `TranslationServer` under `src/`
  (outside `src/persistence/`); no `_sealed` outside record files.

## Alternatives Considered

### Alternative 1: Schemas as JSON files beside the data

- **Pros**: A designer changes a range without a programmer.
- **Cons**: The engine has no validator, so the checker is ours anyway; cross-field and cross-file
  rules would be code, split from the rest.
- **Rejection Reason**: Two places for one contract.

### Alternative 2: Godot resources (`.tres`)

- **Pros**: Typed in the inspector, `@export_range`.
- **Cons**: A resource can carry a script that runs on load (ADR-0003); refuse-a-row and report-only
  are not inspector rules; shared resources are writable by any holder.
- **Rejection Reason**: Safety and the GDDs' rules.

### Alternative 3: `TranslationServer` with CSV (4.6 plurals) or PO

- **Pros**: Plural rules built in (`en` "(n != 1)", `fr` "(n > 1)", seen); run-time switching;
  editor preview; PO is what translators know.
- **Cons**: A key missing everywhere comes back bare, no `[key]`, no log hook (measured); an import
  step; rule 32's note has no measured place; `tr()` swaps any shown word that equals a key.
- **Rejection Reason**: Rule 34 would need every lookup wrapped, which is `Text`. Open to ADR-0016.

### Alternative 4: Rows kept as read-only dictionaries

- **Pros**: Cheaper (about 860 against 1,420 bytes a row, `perf_probe.gd`).
- **Cons**: No types; read-only is shallow; § 8.2 forbids play code reading dictionaries.
- **Rejection Reason**: Types and enforced read-only matter more.

### Alternative 5: Records with getter-only properties

- **Cons**: A write is silently ignored; reads about 1.8 times slower (measured).
- **Rejection Reason**: Silent faults.

## Consequences

### Positive

- One loader, report form and record form for tables, the bindings file and text.
- Each GDD's bad-value rule is written once, at the field, and shown in `schema.md`.
- The parser's silent behaviours (last key wins, trailing commas, numbers as floats that miss listed
  whole numbers, `int()` wrapping) are each caught or made harmless.
- Records cannot be changed or reopened after Boot without a logged error. Text never blanks or stops.

### Negative

- A record class per table, about two lines a field.
- A designer cannot add a knob or change a range without a programmer.
- Our own text system: plural rules per language written by hand (the CLDR categories) when
  languages come; no editor preview of other languages; no free pseudo-localisation; PO tooling for
  translators would need an export step; `count_line` has no room for gender or context.
- The duplicate-key scan costs about 90 µs per KB at Boot.
- The start-up failure screen does not look like the game.

### Neutral

- Data is read once; a changed file needs a restart.

## Risks

| Risk | Shown by | Fallback |
|---|---|---|
| An upgrade changes the JSON reader | Validation 1 to 6 | The rules take an `int` too; the `+ 1` moves |
| An export drops `.json` | Validation 16 | The guideline's filters |
| A schema picks the wrong outcome | The development Notice | The story names it; the GDD's owner confirms |
| Boot time grows | ADR-0013's budget | Skip the scan in release builds |
| Try again leaves something alive | Validation 15 | Quit only until teardown is complete |

## GDD Requirements Addressed

| Requirement | GDD rule | How |
|---|---|---|
| TR-flow-017 | Creature behaviour rule 3 ("below `max_world_step` is reported ... and held to `max_world_step`") and its Variables row (0.1 to 0.5 s); Game flow Tuning Knobs; ruling R35 | Decision 5 d, e: `number(&"think_interval", 0.1, 0.5, &"s").lo_from_knob(&"flow_knobs", &"max_world_step").on_bad(Bad.CLAMP)`, `max_world_step` checked first |
| TR-party-002 | H&P rules 3 and 22; Tuning Knobs ("`start_attr_total` and every spread in rule 3 must agree, or the data is refused when it is loaded"; `attr_natural_max` not above `attr_final_max`) | `party_callings.json` and `party_first_party.json` are tables; a spread not summing to `start_attr_total` refuses the calling (row check, the GDD's "refused"); the attribute pair is a knob check (`REFUSE_FILE`); a hero's `calling` is a `ref`. A first party left under four heroes refuses its file, so Boot stops (a proposal for H&P's owner) |
| TR-party-008 | H&P rule 12 (catalogue by name and bearer; a repeat refused; tier rule; closed after start-up) | Each `<slug>_stats.json` is `keyed_by([&"name", &"bearer"])`; `bearer`, `step` are `word`s, `tier` a `whole` 0 to 3. Registering, cross-module repeats, the tier rule and closing are H&P's (§ 5.1 stage 9) |
| TR-actions-003 | Hero actions rules 6 and 11 | `ActDef` rows, `REFUSE_ROW`; other owners by `extra_rows_file`; `max_rows_from_knob(&"actions_knobs", &"max_act_definitions")` over all files; a slot's `ref` to a refused act leaves the slot empty |
| TR-conditions-001 | Conditions rule 2 | `conditions_kinds.json`, `REFUSE_ROW`; the five checks as row checks; harm kind a `ref`; `tick` defaults to the knob `tick_default` |
| TR-conditions-017 | Conditions rule 2, Interface rule 32 | `text_keys_from_id(["cond.%s.name", "cond.%s.what", "cond.%s.ends"])`, warned at stage 3 |
| TR-behaviour-018 | Creature behaviour rules 41 and 27 | Profile fields `CLAMP`; a row check holds `keep_min`; acts a `rows_of` with a knob limit, elements refused alone |
| TR-roster-001 | Roster rules 1, 2, 25 (the name key "must have words") | `REFUSE_ROW` fields, numbers `CLAMP`, `ident(...).not_in([&"standing", &"hurt", &"act"])`, `profile` a `ref`. "Must have words" read under rule 34: a warning at stage 3, never a refusal; the shipped-data test fails on it (Validation 14) |
| TR-roster-007 | Roster rules 9 to 14 at load | Cross-file checks, `REPORT` |
| TR-roster-008 | Roster rule 15 (reported, still loads; none in a build made to ship) | `REPORT`; `ship_build` skips it; `OS.is_debug_build()` true in a debug export, false in release (measured) |
| TR-ui-011 | Interface rules 31 to 34 | Decision 9; CI grep bars `tr(` |
| TR-feedback-019 | Combat presentation rule 50 | Options are checked rows of `feedback_options.json`; storing the player's choices is ADR-0015's (Decisions 2 to 4) |

## Performance Implications

Boot, container CPU, a 318 KB table of 1,000 rows (`perf_probe.gd`): parse 4.3 to 5.1 ms, checks
2.2 to 3.1 ms, records 2.2 to 7.3 ms, scan 28 to 29 ms; the MVP's data guessed under 15 ms. Play: a
record read costs a plain `var`'s. Memory about 1.4 KB a record; guessed under 2 MB in all.

## Migration Plan

None: nothing exists. First story: `src/core/data/`, `MemoryDataSource`, `DataFixtures`, Validation 1
to 11, with `core_knobs.json` as the first file. Second: `Text`, `assets/text/en/sys.json`,
Validation 12 and 13. **Rollback**: plain `var` records with a CI grep for writes.

## Validation Criteria

Engine (unit, `tests/unit/data/engine_json_test.gd`, re-run on each upgrade):

1. JSON numbers arrive as `float`, array elements too.
2. A repeated key keeps the last value; a trailing comma is accepted; a comment is refused.
3. An error on the fifth line gives `get_error_line()` 4.
4. 2^53 + 1 reads as 2^53; `int()` of 1e400 gives the most negative 64-bit number.
5. `0.4`, `0.05`, `3.75` from JSON equal the literals; `[1, 2, 4].has(4.0)` is false.
6. A write to a read-only `Array`, to a sealed record, and reopening a seal are refused with an error
   (expected-failure cases in `tests/support/selfcheck.sh`, since `run.sh` makes an error exit 3).

Loader (unit, `tests/unit/data/`, `MemoryDataSource`):

7. Each kind takes its good values and gives its outcome for each bad one: `whole` takes 3 and 3.0,
   refuses 3.5, `"3"`, `true`, 2^53; **`msaa` takes 4 and 4.0 as `int` 4 and refuses 3, 4.5, `"4"`,
   `true`**; `map_size` 2048 passes; a two-field key finds `3` repeated as `3.0`. `dotted_key`
   takes `a.b_c.d1` and refuses `A.b`, `a..b`, `.a`, `a.`, `a.1b` and `a.b` with a final newline;
   a `ref` to a refused dotted key is refused in its turn.
8. A missing required file, an unread version, a repeated key and unparseable text each give one
   `STOP` (with the line for the last two); a missing optional file, an unclaimed file, an unknown
   key and a trailing comma each one `WARNING`; messages match `as_lines`'s form.
9. Schemas test: every `Schema` builds; no mixed `one_of`; every optional knobs field has a default;
   no cycle of knob limits.
9a. With `key_slug_is_file_slug()`: `hud.aim_mark` in `hud_options.json`, an extra rows file into
   `settings_options`, passes; `sound.master_volume` there is refused with one entry naming
   `hud_options.json`, the key and `hud`; an extra file's rows are reported under that file.
10. Decision 5: (a) an optional table that is not JSON is empty with one `REFUSED`, Boot goes on;
    (b) `world_lines: 540.5` refuses the render file, a word in a `CLAMP` number of a table refuses
    the row; (c) `WHOLE_LIMIT` as `hi` refuses 2^53; (d) `haze_blend_side` 6.0 under `haze_blend`
    4.0 is held to 4.0; (e) `haze_blend` 9.0 is held to 8.0 before `haze_blend_side` reads it, and a
    limit read from another knobs file applies after that knob is held; (f) `null` gives `_set` false
    and reading the float writes an error (expected-failure).
11. AC-43 and AC-44 through the real schemas; a refused act drops only itself; a refused condition
    refuses an act that `carries` it; an extra file counts toward `max_act_definitions`; `records()`
    is typed and read-only; each record's fields match its schema, plus a `<key>_set` for each
    `nullable()` field (`get_script_property_list()`, skipping `_` names and the script entry).

Text (unit, `tests/unit/text/`):

12. `line`: player's language, English, `[key]`; two misses log once; a missing placeholder stays
    and logs once.
13. `count_line` gives `one` for 1, `other` for 0, 2, 5; `number(1234567.5, 1)` gives `1,234,567.5`;
    `load_language` refills in place and emits `language_changed` once.

Integration (`tests/integration/data/`):

14. Every shipped file loads with no `STOP`, `REFUSED` or `CLAMPED`; every data-named key has English
    words; every English entry a note; `schema.md` matches.
15. A broken required file stops after stage 3 with the failure screen and both choices; Try again
    with it mended reaches frame 1 with nothing left over. A refused optional value requests the
    development Notice once, after Boot, over the first base mode; never in a release-flagged run.

Export:

16. Once the project has `export_presets.cfg`: export for Linux with the guideline's filters, run
    headless with a flag that loads all data and text and quits. On the probe, `.json` was exported
    by the default filter, read and listed, in debug and release without an include filter; `.txt`
    was not. Windows needs a real machine. Architecture § 19 row 10 stays open until this runs on
    the project's first export.

## Related

Architecture § 5.1, § 6.8, § 8, § 19 rows 10 and 18; ADR-0001, ADR-0002, ADR-0003, ADR-0004,
ADR-0005, ADR-0008, ADR-0009, ADR-0011, ADR-0015, ADR-0016; GDDs: Game flow, Heroes and party, Hero
actions, Conditions, Creature behaviour, Creature roster, Interface foundation, Combat presentation.

### Asks of other documents

- **Game flow** (two lines). (1) For rule 18: "**Data that cannot be read at start.** If a data file
  the game needs is missing or refused at start, no mode is entered: the game says what is wrong and
  offers to try again or quit, as for a failed load." (2) For the Notices: "**Data report
  (development builds only).** When values in the game's data were refused, held or reported at
  start, a build that is not a release build shows one Notice over the first base mode entered after
  Boot (Title; Loading in the combat room) with the counts and where the list is, and one choice,
  Continue. A release build never shows it."
- **Interface foundation**: allow the four last-resort English lines, and the engine font and theme,
  on the start-up failure screen as the one exception to rule 31 and the kit.
- **Hero actions** rule 11: "`id`: lower-case letters, digits and underscores, starting with a
  letter, at most 32 characters; no two alike".
- **Heroes and party**: confirm a first party left under four heroes stops the start.
- **Architecture document**, departures with reasons: § 8.4 says plural forms are not needed, rule 33
  asks for them; § 8.4's `{"key": "text"}` becomes `schema`/`language`/`group`/`entries` with
  `words` or `forms` and `note`, for rule 32's note; § 4.1's `core/text` uses `DataCatalog`, here
  `Text` takes a `DataSource` (text is not under `assets/data/` and never required); § 8.2 puts
  roster rule 15 under refuse, the rule says report and load (`REPORT`); § 8.2 and § 5.1's stop "by
  rule 17" is rule 18's offer before Boot ends; § 8.2's report Notice is a development aid over the
  first base mode, never over Boot; § 4.1's `rows(file_id)` is `records(table_id)` and
  `knobs(file_id)`; § 5.1's `Text.load(lang)` is `load_language(lang, report)`; § 19 row 10 stays
  open until the project's first export.
- **ADR-0002**: its render ranges as proposals here, the 255 bound, `HazeFormulas.fade_edge_bound`,
  and `map_size` as a whole-number `one_of`.
- **ADR-0004**: `ModeRow` and `FlowTuning` sealed (Decision 7), names and types unchanged.
- **ADR-0005**: A1 to A5.
- **ADR-0006**: add `src/app/data_report_notice.gd` to Decision 8's holders of `_deferrer`.
- **ADR-0011**: `Notices.post` callable from a deferred call with a message, counts and one choice.
- **ADR-0015**: met (Decisions 2 to 4; see Decision 11).
- **A tooling story**: the check of schemas against `entities.yaml`.

## Review record

Written 2026-12-12; reviewed the same day by `technical-director`: CONCERNS, 3 blocking and 12
advisory, "the core choices stand". This second form answers each:

| # | Change |
|---|---|
| 1 | `one_of` on whole numbers via the whole-number rule then `int`, else `==`; `has`/`in`/`find`/keys barred; keys and refs compared converted. `oneof_probe.gd`: `has(4.0)` false, `==` true; `msaa` 4 and 4.0 pass, 3, 4.5, `"4"`, `true` refused. Validation 5, 7 |
| 2 | Development Notice only, over the first base mode after Boot (Title; Loading, not Exploring, by rule 24), via `top_changed` and `request`; ADR-0004 cited by its real calls; new Notice named; Game flow line in the asks |
| 3 | Decision 5 cases a to f; Validation 9, 10 |
| 4 | Release export with default filter measured; export-preset guideline; § 19 row 10 open |
| 5 | Catalog builds the typed read-only array (`typed_probe.gd`); `knobs()` cast with `as` |
| 6 | Seal refuses reopening (`seal_probe.gd`); CI grep |
| 7 | "Decision 14" removed; TR-flow-017 is a knob limit |
| 8 | Departures listed in the asks; Depends On ADR-0004, ADR-0005 |
| 9 | Engine font and theme, `ui_cancel`, both choices in every build, honest sentence |
| 10 | `check_text` migrates nothing; versions ADR-0015's |
| 11 | Identifier rule and Hero actions ask; TR-roster-001 "must have words" |
| 12 | `extra_rows_file`; the limit counts all files |
| 13 | Schema tests pass referenced schemas with `DataFixtures` |
| 14 | Text losses in Negative; extension points in Decision 10 |
| 15 | Options registration to ADR-0015; registry check to a tooling story; narratives cut |
| Confirming look | All fifteen closed. N1 (blocking): the listener records `_posted` and defers `_post_report`, which disconnects and posts (ADR-0006 Decision 5); a refusal or Exploring only logs; ADR-0006 holder ask. N2: `_set` flags sealed; Validation 11 expects them. N3: the faulting getter only on `nullable()` fields. Checked against ADR-0004 `5d39a7e`: `GameFlow.start` never called on a stop; Continue is the kit's, not `ModeChoices` |
| ADR-0012 review, ruling (d) | Added `dotted_key` (Decision 4's rule, kinds table, `ref`, Key Interfaces, `REFUSE_ROW` row, Validation 7); key patterns match with `\A...\z` (two short probes run on 2026-12-13 and not kept in the repository: the name is free of clashes, the examples behave as stated; Validation 7 restates them as a test). Probe path now `prototypes/adr-probes/adr-0007/` |
| ADR-0002 diff check, rulings (c), (d); ADR-0010, ADR-0014 | `fade_edge_bound(blend, side)`; no knob count, `shadow_skirt` refuses the file; data of ADR-0010 and ADR-0014 named (file names to `world_` ask, 0.125 check, strength ranges, `FigureKind` index) |
| 2026-12-13 | Amended after the architecture review (items B1-13, B2-16c, B1-12, B2-15, S3 TR-hits-023; the ADR-0015 item needs no change) |
| 2026-12-13, second pass | Rulings 25, 27, 28 (`docs/architecture/review-rulings-2026-12-13.md`): `key_slug_is_file_slug()` and the file slug defined (Decision 2, Key Interfaces, Validation 9a); `extra_rows_file` general, ADR-0018's two files listed; `JsonScan` used from `src/settings/`; Decision 11 rewritten to ADR-0015 (bindings by `check_text`, options by Settings' reader), its asks met; Enables gains ADR-0018 |
| Own checks | H&P rules 3, 12, 22 and Tuning Knobs re-read: TR-party-002 corrected to a refusal; TR-party-008 confirmed. Creature behaviour rule 3 re-read: TR-flow-017 confirmed. `names_final.gd`: no clash |
