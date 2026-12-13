<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0007 probes (data, configuration and text)

Record: `docs/architecture/adr-0007-data-configuration-and-text.md`, "Last Verified". It names no
probe numbers: the first form lists topics, the second names `oneof_probe.gd`, `key_probe.gd`,
`typed_probe.gd`, `seal_probe.gd`, `names_final.gd` and three exports. Run
`godot --headless --path prototypes/adr-probes/adr-0007 --import` once (fixtures use `class_name`), then
`timeout 60 godot --headless --path prototypes/adr-probes/adr-0007 -s <file>`. The topic column is my reading of each script's prints.

| File | What it asks | Result the record cites |
|---|---|---|
| `json_probe.gd` | How `JSON` reads numbers, repeated keys, trailing commas, comments; error line; `keep_text`; key order | "how `JSON` reads numbers, repeated keys, trailing commas, comments and its error line" |
| `dec_probe.gd`, `dec6.gd` | Decimals with 3 places read by JSON against correctly rounded values; GDScript literals | "decimals" |
| `rec_probe.gd` | A BOM through `FileAccess` and `JSON` (writes `user://bom.json`); plain records | "first form" |
| `rec3_probe.gd` (+ `rec.gd`, `rec2.gd`, `rec3.gd`, `plain_rec.gd`) | Sealed records and read-only arrays; 1000 records built, 100k reads | "read-only records and arrays; cost per row" |
| `assign_probe.gd`, `seal_probe.gd` (+ `seal.gd`) | Assigning to a sealed record; reopening a seal | second form: `seal_probe.gd` |
| `typed_probe.gd` | Read-only and typed arrays: copy, constructor, assignment | second form: `typed_probe.gd` |
| `perf_probe.gd` | Parse, records, read-only dictionaries, field checks, duplicate-key scan; memory per row | "cost per row; a duplicate-key scan" |
| `dup2_probe.gd` (+ `dupkeys.gd`, `dupkeys2.gd`) | Duplicate-key scan: character loop against regex | "a duplicate-key scan" |
| `tr_probe.gd` | `TranslationServer` behaviour | "`TranslationServer`" |
| `key_probe.gd` | `StringName` against `String` dictionary keys | second form: `key_probe.gd` |
| `oneof_probe.gd` | Listed values and whole numbers read as floats | second form: `oneof_probe.gd` |
| `names_probe.gd`, `names_final.gd` | Whether any public name clashes with `Object`, `RefCounted`, `Node`, `Resource` members | second form: `names_final.gd` (every public name) |
| `shadow_probe.gd` (+ `shadow_use.gd`, `act_def.gd`, `act_use.gd`) | A name shadowing an engine member | "public names" |
| `main.gd`, `main.tscn`, `export_presets.cfg` | The main scene lists `res://data` in a Linux export; three presets (A all resources, B include `*.json, *.txt`, C release) | "the probe exported for Linux three ways ... each binary run headless" |

`data/` holds the two fixtures the export probe reads (`sample_table.json`, `notes.txt`).

**Run from this copy:** `json_probe` (non-JSON text gives null with an error; `[3, 3.0]`; key order `z a m`),
`perf_probe` (3 runs; dup-key scan found 0), `names_final` (no clashes), `oneof_probe` (4.5, `"4"` and `true` refused; `seen.has(3.0)` true),
`seal_probe` (a read-only error, still sealed). All ran and printed the topics the record lists; the record
gives no numbers for these to compare. The export was not run.

## Not kept

`export_a/`, `export_b/`, `export_c/` (73 MB exported binaries and `.pck`), `doc/`, `.godot/`, `*.uid`. To regenerate:
`godot --headless --path . --export-debug LinuxA ../export_a/game.x86_64` (preset names in `export_presets.cfg`; needs the export templates; not tried from this copy).

## Paths to fix before re-running

None. `export_presets.cfg` writes to `../export_a/` and its siblings, which are outside this folder.
