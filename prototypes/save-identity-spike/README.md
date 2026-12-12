<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Save identity spike

Throwaway engine spike for The Folded Kingdom (working title). Written by the project's agent
on 2026-12-12 as evidence for ADR-0003 (what a save can identify). It is the "save that survives
a world edit" test that `design/gdd/systems-index.md` asks for early (High-Risk Systems, row 26).
Revised the same day to answer the technical director's review of ADR-0003 (seven blocking
findings, B1 to B7; ten advisory, A1 to A10).

## Hypothesis

A save can find every object again after the world has been edited by hand, if state is keyed
by the written placement id of ADR-0001 (Decisions 9 to 11) and checked against the committed
id list, and not by node path, tree order or position. Around that: things made while playing
can take ids that stay unique across saves and loads; a save file can be written so that a cut
write never costs the last good save; damage is detected; an old format can be migrated; and a
save can never run code when loaded.

## How to run

Godot 4.7.2, no display needed. From the repository root:

```
timeout 120 godot --headless --path prototypes/save-identity-spike -- --run all
timeout 400 godot --headless --path prototypes/save-identity-spike -- --run kill
```

`--run` takes `edits`, `identity`, `made`, `classes`, `types`, `file`, `table`, `formats`,
`safety`, `lint`, `older`, `all` (all of these) or `kill` (slow: starts 32 child processes and
kills each while it saves; a measurement, not a deterministic test). Each check prints `PASS` or
`FAIL` with its figures; the process ends with exit code 0 only if every check passed and at
least one ran. A GDScript error leaves Godot running, so always use `timeout`. A line about ALSA
or audio is not a failure, nor are the engine's own `ERROR:` lines printed while a check feeds
it a broken file on purpose.

Everything the runs write goes to `out/` inside this folder, which is made on each run and can
be deleted. The spike writes nothing to `user://`.

## Files

| File | What it is |
|---|---|
| `main.gd`, `main.tscn` | The runs and their checks |
| `world.gd` | Reads a layout scene and its `ids.txt`; the bake check (place prefix, `#`, parts) |
| `persistence/store.gd` | The world-state store: ids, three classes, the field table, value checks, the JSON codec, reconciliation |
| `persistence/save_file.gd` | The file: header, checksum, rotation by rename, reading with fallback, size limit, slot names, migration with frozen tables, the field-table snapshot comparison |
| `persistence/file_ops.gd` | The file operations, as an object a test can replace (refuse a rename onto an existing file; write slowly) |
| `layouts/layout_*.tscn`, `layouts/ids_*.txt` | The base world (nine marks) and one edited copy per case, with their id lists (`live` or `retired`, kind, id) |
| `marks/placement_mark.gd` | The mark script for the exported-fields form |
| `fixtures/save_v1.save` | A save in the made-up format 1, with its real length and SHA-256. Data that must stay valid, so no comment header |
| `fixtures/field_table_v2.txt` | The committed snapshot of the format-2 field table |

`persistence/` is the "save code folder" of the `lint` run: the folder the allowlist applies to.

## Status

Concluded 2026-12-12, revised five times the same day. All checks pass: **81 in `--run all`, 2
in `--run kill`** (first form: 52 and 2; after the first review: 60; after the second: 67; after
the third: 74; with Decision 12: 79). The production rules drawn from it are in
`docs/architecture/adr-0003-what-a-save-can-identify.md`.

## Findings

Measured in the agents' cloud container (Linux, Godot 4.7.2.stable.official.ed1daf0bf,
headless). Times are the median of five, and vary by up to half between runs.

### 1. A save keyed by written id survives every edit tried; node paths and tree order do not

A save of the base world (1,456 bytes; doubles included) was loaded into each edited world.
"Own" means the object got back exactly the fields it had, type and bits included, and a
witness field holding its own id matched.

| Edit | Bake check | By id: own / fresh / set aside / dropped / wrong | By node path: right / wrong / lost | By index: right / wrong / lost |
|---|---|---|---|---|
| A mark moved 34 m | passes | 9 / 0 / 0 / 0 / 0 | 9 / 0 / 0 | 9 / 0 / 0 |
| Two marks renamed in the tree | passes | 9 / 0 / 0 / 0 / 0 | 7 / 0 / 2 | 9 / 0 / 0 |
| Three marks moved under a new group node | passes | 9 / 0 / 0 / 0 / 0 | 6 / 0 / 3 | 0 / 9 / 0 |
| Marks in reverse order | passes | 9 / 0 / 0 / 0 / 0 | 9 / 0 / 0 | 1 / 8 / 0 |
| A mark added | passes | 9 / 1 / 0 / 0 / 0 | 9 / 0 / 0 | 9 / 0 / 0 |
| A mark removed, its id retired | passes | 8 / 0 / 0 / 1 / 0 | 8 / 0 / 1 | 4 / 4 / 1 |
| A mark removed, id NOT retired | **fails**: "live in ids.txt but no mark has it" | load refused | | |
| A mark duplicated, its id copied with it | **fails**: "used by two marks" | load refused | | |
| A retired id used again on a new mark | **fails**: "retired and used again" | load refused | | |
| A kind changed (chest to barrel), list updated | passes | 8 / 1 / 1 / 0 / 0 | 9 / 0 / 0 * | 9 / 0 / 0 * |
| A kind changed, list NOT updated | **fails**: "a barrel in the layout and a chest in ids.txt" | load refused | | |
| Layout re-saved by the engine | passes | 9 / 0 / 0 / 0 / 0 | 9 / 0 / 0 | 9 / 0 / 0 |
| Layout re-saved twice | passes | 9 / 0 / 0 / 0 / 0 | 9 / 0 / 0 | 9 / 0 / 0 |
| Marks with a script of exported fields | passes | 9 / 0 / 0 / 0 / 0 | 9 / 0 / 0 | 9 / 0 / 0 |
| Those marks re-saved by the engine | passes | 9 / 0 / 0 / 0 / 0 | 9 / 0 / 0 | 9 / 0 / 0 |

\* Node path and index "succeed" at the kind change only by giving the opened chest's state to
the barrel: they have no kind to check.

### 2. The two checks are the only defence against a reused id

With both the bake check and the load check skipped, the retired id `spike/creature/wolf_2` used
again on a new wolf 40 m away gives that creature the old wolf's health of 3, and nothing at load
can see it. The load therefore repeats the bake's check and refuses a world that fails it.

### 3. What the engine does when it re-saves a layout

Measured with `PackedScene.pack` and `ResourceSaver.save`, headless (not the editor's own save):
60 lines became 73; every node gains `unique_id=<number>` (10 in a root and nine marks), kept
identical by a second re-save; a scene rebuilt from scratch gets new numbers (scratch probe).
No method of `Node` or `SceneState` returns that number (listed from `ClassDB`). **The `;`
comment lines at the top of a layout are dropped.** Metadata and exported script fields survive.

### 4. Identity edge cases (review B1, B2, B3; run `identity`)

| Check | Result |
|---|---|
| A kind changes (chest to barrel) and the new barrel is given state | Accepted. After a save and load: the barrel is live (`broken = true`) and the chest's state is set aside under the same id; the report names both ("a live barrel now holds this id") |
| The kind changes back to chest, then to barrel again | Chest: `opened = true` restored, barrel set aside. Barrel again: `broken = true` restored, chest set aside. Nothing lost at any step |
| A maker (the shaman) is set aside after its kind changed, while its two drops are loaded | Its count is kept in the store's own table of counts (never reset, never set aside), so its next drop is `spike/creature/shaman#drop#4`; `make()` also skips ids in the store or set aside. Collisions 0 |
| A made drop removed (picked up), a rest, then a save and a load with the maker set aside | The removed id `#drop#2` is not handed out again: the next is `#drop#3` (review 2, A3) |
| A list as records: three conditions of a hero made with `make()`, each with an `order` field; one entry made unreadable; then the list shrinks and grows | The bad entry alone is set aside; the new entry is `game/party/hero/1#condition#4`; after another save and load the two live entries are the right ones and the bad one stays aside, never restored into the list (review 2, A5) |
| A thing made while playing whose kind is also placed by hand (a raised creature, a chest dropped by the party) | Loaded in the base world, told by its id (it contains `#`); 0 set aside. In the first form it would have been set aside at every load |
| A part made by the place script (`spike/part/cellar_gate`), listed in `ids.txt` | With the script's part ids passed to the check: 0 errors. Without them: fails "live in ids.txt but no mark". Its state (`open = true`) comes back keyed by its id |
| An id outside its place (`gorge/...` in place `spike`), an id containing `#` | Both fail the bake by name |
| Unloading `gorge` | Clears what is in `gorge`, leaves `gorge_lower`; a summon made by the party but standing in `gorge` (its record's place) is removed |
| Reconciling from manifests alone (run `edits`; review 2, N4): per place a JSON manifest of the list (status, kind, id) and the ids present (marks and parts) with their kinds, written, read back, and the only input of the load | The same records, set-aside, dropped count, report and fields as the load from the layouts, in each of the 12 accepted edit cases (11 edits and one with a part). A door of a place not loaded comes back from set-aside once that place's manifest lists it present |

### 5. Things made while playing (run `made`)

An id is `<maker id>#<what>#<n>`, where `n` is one more than the maker's count of everything it
has made, raised past any id in use: `game/party#drop#2`, `spike/creature/shaman#summon#1`, a
summon's own summon `spike/creature/shaman#summon#1#summon#1`. `#` appears in no written id.

- Saved after two drops and three summons; the game went on and was then loaded: drops back 2 of
  2, exact; summons (lost on unload) 0; the next ids were again `#drop#3` and `#summon#3`, which
  is right, since the abandoned timeline no longer exists. Collisions 0.
- After a rest, the next summon is `#summon#4`.
- The counts live in the store's own table `made_counts` (maker id to count), written in every
  save, never reset by a rest and never set aside with the maker (review 2: moved out of the
  makers' records, so the earlier reset-on-rest test no longer applies).
- 200 drops over 50 save-and-load rounds, with a rest every fifth round: 200 unique, 0 duplicates.

### 6. The three classes (run `classes`)

Lost on unload is never written. `rest(kinds)` clears reset-on-rest fields of the kinds its owner
names, and nothing else. An unload clears lost-on-unload fields of the records in that place, and
removes a thing that has nothing else. A field found in the wrong class is set aside. A record
restored from the set-aside comes back without its reset-on-rest fields (rests have passed).

The unit of unloading is the place (review 3): the store is told as each cell of a place loads and
unloads, and clears the place's lost-on-unload state only when its last cell unloads. Three cells
unloaded one by one: the wanderer's position kept after two, cleared after the third.

### 7. Saved types (review B4; run `types`)

| Check | Result |
|---|---|
| `set_field` given NaN, +INF, -INF, 2^53 + 1, -(2^53 + 1), the most negative and the largest 64-bit int, an int for a double field, a double for an int field, a `Vector3` with NaN or INF, a `StringName` for a string field | All 12 refused, each with the field's name; 2^53 and -0.0 accepted. The most negative int passed in the first form (`absi` of it is negative); the check is now `value < -2^53 or value > 2^53` |
| A NaN forced into the store past `set_field` | The save is refused, naming the field; nothing written |
| The engine itself (for the record) | `JSON.stringify` writes NaN as `null` and INF as `1e99999`, with only a warning. `{"a":1,"a":2}` parses to `{a: 2.0}`: the last duplicate key wins, silently |
| Doubles written as base64 of their 8 bytes | 0 of 5,005 differ, bit for bit: 5,000 of `i/3`, 1e308, the smallest subnormal, -0.0, 0.1 + 0.2, -1/7 |
| The same doubles as JSON decimal text (run `formats`) | 228 of 5,000 one last bit off, none again on a second round |
| `"%.25f" % x` then `String.to_float`, `x = i/3` for i = 1..5000 (run `formats`; the reviewer's probe, reproduced) | **507 of 5,000 off**; `String.num_scientific` then `to_float`: 228. Far more digits than a double needs still come back wrong, so the reader is the cause |
| `Vector3` through the file (parts are 32-bit, written as decimal text): 5,000 seeded random vectors over 60 decades plus subnormal, largest and smallest-normal parts | 0 differ in value; 1 differs only in the sign of a zero (`-0.0` comes back `0.0`) |
| A file whose double's bytes are NaN | The record is set aside |

### 8. The file (review B6, A6, A7, A10; run `file`)

The rotation: write `<slot>.save.tmp`; read it back and validate it; if the present
`<slot>.save` is good, **rename** it onto `<slot>.save.bak`, else leave the `.bak`; rename the
`.tmp` onto `<slot>.save`. "Good" means header, length, checksum, JSON and migration all pass; a
body that passes its checksum but is not JSON counts as damaged.

What a read gives, and what the next write leaves, for every mix (each of the 15 rows was run
three times, with no `.tmp`, a cut `.tmp` and a complete newer `.tmp`; the `.tmp` never changed
the result and was gone after the next write):

| Main | `.bak` | Read gives | Next write leaves as `.bak` |
|---|---|---|---|
| good | good, damaged or missing | main | the old main |
| cut short, or a good checksum over a body that is not JSON | good | `.bak` | the `.bak` as it was |
| cut short, or not JSON | damaged | refused, both reasons | the damaged `.bak` as it was |
| cut short, or not JSON | missing | refused | none |
| from a newer build (format 3), any `.bak` | **"newer"**: not loaded, and the older `.bak` not used in its place | the `.bak` as it was; the newer main kept, byte for byte, as `<slot>.save.from-format-3` |
| missing | good | `.bak` | the `.bak` as it was |
| missing | damaged | refused | the damaged `.bak` as it was |
| missing | missing | empty slot (not a refusal) | none |

| Check | Result |
|---|---|
| A write stopped after each of its steps (cut `.tmp`, checked `.tmp`, main renamed to `.bak`, finished), from six starting states, with the normal rename and with a rename that refuses an existing target (injected) | 48 of 48: the newest good save loads every time, or the new one once finished |
| Rename onto an existing file refused (injected) | The fallback moves the older `.bak` aside to `.bak.old`, renames, then removes `.bak.old`; the write completes |
| A rename that always fails, or fails only at call 1, 2, 3 or 4 (review 2, N1), from six starting states, with both rename behaviours | 60 of 60: the write either finishes or stops with a reason and removes nothing; a good main or `.bak` always remains and the same save loads as before. The stops seen: main could not be moved to `.bak`; the `.tmp` could not be renamed to main; a damaged main could not be moved to `.damaged`; a newer save could not be kept as a copy |
| A cut or non-JSON main at the next write | Kept as `<slot>.save.damaged` (one, the latest) rather than written over |
| A format-3 save with codec `other`, a wrong checksum and an extra header field (review 3, B-1) | Read: "newer" (told from `magic` and `format`, checked first). Written over: kept byte for byte as `.from-format-3`; no `.damaged` |
| A main that exists but cannot be opened (injected; review 3, A1) | The write stops, "cannot be opened"; main and `.bak` unchanged, no `.damaged` |
| A newer main moved aside, then the last rename and the put-back both fail (review 3, A3) | The stop names `slot.save.from-format-3`; a read, finding no main and that file, gives "newer", not the older `.bak` |
| A damaged main, no `.bak`, a good `.bak.old` (review 3, A4) | Loaded from the `.bak.old` |
| A save from a newer build, written over twice (review 2, N2) | The first write keeps it as `.from-format-3` and writes its own; with a newer main again and that copy already kept, the write refuses. If the last rename fails after the newer main was moved, it is put back |
| `DirAccess.rename_absolute` onto an existing file | Error 0, target replaced, source gone. **Linux only** |
| A file over the size limit (limit set to 1,000 bytes) | Refused before it is read |
| `"format": "2"`, `"format": 2.5`, `"codec": "yaml"` in the header | Each refused |
| Slot names `../evil`, `Slot 1` | Refused on write and on read |
| A format-3 save in a format-2 build | Refused, as newer (not damaged) |
| The committed format-1 file | Migrated by a step that carries its own frozen table, loaded; saved again as format 2 and read back the same |

**Killed while saving** (`--run kill`, a measurement): a child process writes a 934 KB save
(5,000 objects) over and over, 16 KB at a time with a 2 ms pause (a stand-in for a slow disk), and
is killed with `OS.kill` 150 to 550 ms after it starts, 16 times per way:

| Way of writing | Main good | `.bak` used | Nothing loadable |
|---|---|---|---|
| The rotation above | 16 | 0 | 0 |
| Straight over the file | 0 | 0 | 16, each caught by the length check |

No kill landed in the moment between the two renames (no main, `.bak` good); the stopped-write
test above covers that moment deterministically. A killed process is not a power cut.
`FileAccess` has `flush()` and no other way to force data to the disk (the reviewer's listing).

### 9. The field table and old saves (review B7; run `table`)

The live table matches the committed snapshot `fixtures/field_table_v2.txt` (29 lines with `chance` and its required line; first regenerated in review 2 after the counts left the
makers' records and `hero` and `condition` were added). The check fails on any difference,
additions included: an addition is written into the snapshot in the same commit. Against
the snapshot, a changed table with a field retyped (health int to double), a field renamed
(`opened` to `is_open`), a field moved from rest to kept (`fear`) and a kind removed (`shrine`,
two fields) is reported as 5 changes that need a format step; two added fields are reported as
additions that need none. An example step 2 to 3 under the record's rules renames, retypes and
reclasses, and sets the removed kind's records aside with a reason.

Ids renamed (review 3, B-2 and A5), as a step that rewrites every record and set-aside key, made
ids' maker part, makers' counts, each record's place and the id-holding fields the step lists:

| Change | Without a step | With the step |
|---|---|---|
| Place `spike` renamed `vale` | 9 of 11 records set aside (the 2 game-wide ones load) | 11 of 11 own, field for field; the drop is `vale/creature/shaman#drop#1`, the shaman's next `#drop#2` |
| `spike/creature/wolf_1` renamed `wolf_one` by hand, the old id retired | The old record dropped; `wolf_one` starts fresh | 0 dropped; `wolf_one` defeated as before; 11 of 11 own |

### 10. Ways of writing, 5,000 objects (run `formats`)

| Way | Bytes | Write ms | Read ms | Comes back exact |
|---|---|---|---|---|
| JSON as `JSON.stringify` gives it | 895,734 | 35 to 43 | 35 to 37 | no: ints become floats, `Vector3` and `StringName` become strings |
| The same with full precision | 900,826 | 36 to 41 | 35 to 54 | no, as above |
| JSON through the field table (doubles as 8 bytes) | 934,173 | 119 to 143 | 129 to 158 | yes |
| The same, gzip | 99,345 | 107 to 171 | 105 to 176 | yes |
| `var_to_bytes` (objects not allowed) | 1,333,515 | 18 to 28 | 29 to 44 | yes |
| `var_to_bytes`, gzip | 100,511 | 23 to 37 | 26 to 41 | yes |
| `JSON.from_native` (objects not allowed) | 1,646,454 | 111 to 166 | 115 to 164 | no: doubles lose digits |

The first form's figures (doubles as decimal text) were 931,506 bytes and 100 to 143 / 107 to 158
ms. Plain JSON: `3` comes back `3.0`, 2^53 + 1 comes back 2^53, the largest 64-bit int comes back
as a float. The JSON reader rounds 9007199254740993 before any table can see it, which is why
whole numbers are refused beyond 2^53 when set.

### 11. A save can be made to run code, unless every reader refuses objects (review B5; run `safety`)

A script that exists as a file (`out/evil.gd`, whose `_init` sets a flag) was put inside an
object, and the object encoded every way the engine allows. Then each reader was given it:

| Reader | Result |
|---|---|
| `bytes_to_var_with_objects` | object made, **script ran** |
| `bytes_to_var` | null (refused) |
| `FileAccess.get_var(true)` | object made, **script ran** |
| `FileAccess.get_var(false)` | null |
| `PackedByteArray.decode_var(0, true)` | object made, **script ran** |
| `PackedByteArray.decode_var(0, false)` | null |
| `Marshalls.base64_to_variant(s, true)` | object made, **script ran** |
| `Marshalls.base64_to_variant(s, false)` | null |
| `str_to_var('Object(RefCounted,"script":Resource("res://out/evil.gd"))')` | object made, **script ran** |
| `ConfigFile.parse` with that text as a value | object made, **script ran** |
| `dict_to_inst` of a dictionary that came out of `JSON.parse_string` | **object made with that script attached**; `_init` was not seen to run |
| `JSON.to_native(..., true)` | object made, **script ran** |
| `JSON.to_native(..., false)` | null |
| `Expression` running `str_to_var(t)` with the text as input | object made, **script ran** |
| `ClassDB.instantiate("Node")` | a live node from a string |
| `ResourceLoader.load` of a `.tres` holding a script | **script ran** |
| `JSON.parse_string` of a save holding all the above as text, then the field table | plain dictionaries and strings; nothing ran; the record set aside |

The search behind this list: the class reference printed by `godot --doctool` for 4.7.2, searched
for parameters named `allow_objects`, `full_objects` or `allow_object_decoding` (found in
`FileAccess`, `JSON`, `Marshalls`, `PackedByteArray`, `PacketPeer`, `StreamPeer` and
`SceneMultiplayer`) and for methods that parse, load, decode, instantiate or execute (among them
`ConfigFile.load*` and `parse`, `Expression`, `ResourceLoader.load*`, `ClassDB.instantiate`,
`Object.set_script`, `@GDScript.load` and `dict_to_inst`, `ProjectSettings.load_resource_pack`,
`GDExtensionManager.load_extension`, `OS.execute`, `RichTextLabel.parse_expressions_for_values`).
`PacketPeer`, `StreamPeer`, `ResourceLoader.load_threaded_*`, `load_resource_pack` and
`load_extension` were found but not run.

### 12. The allowlist check (review B5; run `lint`)

The files of `persistence/` name only these engine members: `FileAccess.open`, `file_exists`,
`READ`, `WRITE`; `DirAccess.rename_absolute`, `remove_absolute`; `JSON.stringify`,
`parse_string`; `HashingContext.new`, `HASH_SHA256`; `Marshalls.raw_to_base64`,
`base64_to_raw`; `OS.delay_msec` (the slow-disk stand-in); `DirAccess.get_files_at` (finding a
kept `.from-format-<N>`). Any other `Class.member`, and any of a
denylist of names matched without their arguments (`get_var`, `decode_var`, `base64_to_variant`,
`str_to_var`, `to_native`, `dict_to_inst`, `ConfigFile`, `ResourceLoader`, `load(`, `ClassDB`,
`Expression`, `call(`, `call_deferred`, `set_indexed`, `get_indexed`, `Callable(`, `.script`,
`set_meta` and others), fails. Review 2: a `#` starts a comment only outside a string, and the
class pattern takes any capitalised identifier (so `OS.x`, `JSON.x`, `IP.x` are checked), the
file's own constants excepted. 20 of 20 sample lines with a barred call were caught, among them
`var id := "%s#%s" % [a, b]; var v := bytes_to_var(x)`, `OS.execute`, `OS.get_environment`,
`IP.resolve_hostname`; 0 of 2 clean lines with a `#` in a string or comment were flagged. The
check reads text; it is a guard, not a proof.

A second text check tells a literal part id from a built one: `part("gorge/gate/upper", ...)` and
`part(mark_id + "/lid", ...)` pass; `part("gorge/gate/%d" % i, ...)`, `part(base + str(i), ...)`
and `part(ids[i], ...)` fail (5 of 5). Run on samples, not on place scripts, which do not exist.

### 13. A save from an older or newer world (run `older`)

A save from a world with the cellar chest and a door in another place, loaded into a world
without the chest and with `wolf_2` retired: 8 own, 2 set aside, 1 dropped. Saved there and loaded
into a world with the chest: the chest's state came back from the set-aside. A save that lacks an
id the world has: that object starts fresh.

### 14. The store refilled in place (ADR-0003 Decision 12; run `inplace`)

| Check | Result |
|---|---|
| `SaveFile.read(dir, slot, ops, world, ids, store)` on a good save | `loaded`; a reference to the store taken before the read sees the loaded content (the same object); its canonical dump (sorted keys, every leaf through `var_to_str`) equals, byte for byte, that of the old read that made a new store from the same file (2,069 bytes; 12 records, 1 set aside) |
| A failed read, the store first filled with known content and a loaded cell | The dump before and after is identical in all 13 cases: no save (`empty`), an empty file, one bit flipped, a newer build's save (`newer`), a body valid up to its last record and cut inside it with a header and checksum made for that cut body, a save with no master seed, a master seed out of range (its record set aside), and the file cut at 6 byte offsets (1, 10, the header's end, the body's start, half the body, the last byte) |
| A new game (`clear()`, then the master seed) | The same object, seen through a reference taken before, holds only `game/chance` |
| The master seed `game/chance` `master_seed`, registered as an int in [0, 2^53 - 1] | 0, 1 and 2^53 - 1 come back exactly after a write and a read; 2^53 and -1 refused by `set_field`. A file holding one outside the range is set aside at load (range checked on decode too) |
| Mutation: the same failure cases against a `read` that fills the given store as it goes (`SaveFile.mutant_fill_as_you_go`) | Fails on exactly the two cases refused after reconciliation (no master seed, a seed out of range); every other case fails before anything is filled. A well-formed body whose last record has an unknown kind or an out-of-range value is not a failure: that record is set aside and the load succeeds |
| `SaveFile.write(dir, slot, store, ops)` twice on an unchanged store | Byte-identical files (1,551 bytes); the store's dump unchanged: the write reads only the store |

How `read` does it: read, check, migrate and reconcile into a scratch store, check the required
fields, and only then move the scratch store's records, set-aside, counts and report into the
given store in one step (`take_contents`). The field table, required fields and loaded cells are
not touched. Found on the way: inside `save_file.gd` a bare `wrap(...)` call resolves to the
engine's numeric `wrap()`, not the script's own static `wrap`; the script calls `_wrapped`.

Required fields and int ranges are part of the field table and of the snapshot
(`required game/chance master_seed`, and `chance master_seed 0 2 0 9007199254740991`). A field
made required, or a range narrowed, with no step fails the table check. Found on the way: the
table check had compared only class and type, so a range change passed unseen; it now compares
the whole line.

## Not answered

- **Windows and macOS.** What `DirAccess.rename_absolute` does onto an existing file there, and
  with the file held open by another program. The fallback was tested only by injection.
- **A power cut.** Only a killed process was tried; `FileAccess` offers no forced write.
- **Where `user://` is** on the owner's machine, and how big a real save is.
- **The editor's own save** and its "Duplicate" (the spike wrote what it expects "Duplicate" to do).
- **Binary layouts** (`.scn`).
- **A manifest written by a real bake.** The manifest-only load was run on manifests the spike
  wrote from its layouts; ADR-0001's bake does not exist yet.
- **Saving on a thread** or while the world runs; time on the owner's machine.
- **An engine upgrade.**
- **How large the set-aside grows** over a long game.
- **Lists and nested records** as field types: not tried; lists as records were (finding 4).
- **A rename failing twice in a row** (the step-3 rename and then the put-back of a newer save):
  the injection fails one call or every call, not two chosen ones.
- `PacketPeer` / `StreamPeer` with objects allowed, threaded loading, resource packs and engine
  extensions: found in the class reference, not run.
- When the player may save, what dying costs or what a rest resets: the design documents'.
