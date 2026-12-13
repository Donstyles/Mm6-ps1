# ADR-0003: What a save can identify

## Status

Accepted (2026-12-14), on the owner's standing approval. Asked on 2026-12-14 "Do you approve
ADR-0020?", the owner answered: "i auto approve everything", and the owner's page records it as a
standing rule: "From now on the agents stop asking you to approve things. They decide, write the
decision on this page, and build. Strike anything you dislike." (`production/decisions-for-the-owner.md`,
"You decided (2026-12-14)"). Earlier the same day the owner said "I approve everything that leads to
these goals", the word ADR-0001 was accepted on. That answer was not given to this record by name:
the technical director takes the standing approval as the owner's explicit confirmation for this
record, after reviewing it on 2026-12-14 against every record accepted since its last revision
(ADR-0001, ADR-0008, ADR-0010, ADR-0018, ADR-0020) and the control manifest 2026-12-14.1, and
amending it (Review record, "2026-12-14"). The owner may strike the acceptance; the record then
goes back to Proposed and its stories to Blocked.

Earlier history: revised five times on 2026-12-12 after the technical director's reviews, the
last of which found it fit to stay Proposed; amended on 2026-12-13 for ADR-0005 and ADR-0008.

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

**Ask 11 is met** ("What this record asks of ADR-0001": a puzzle's id is listed and counted
present): ADR-0001 took it the same day as its amendment 2026-12-14 (c), so place-pipeline stories
052 and 055 carry no limit from this record beyond its acceptance.

## Date

2026-12-12

## Last Verified

2026-12-12 (first form), against Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf) in the agents'
cloud container, Linux, with no display.

2026-12-12 (second, third and fourth forms), the same engine and container: the spike revised to
answer each review, 60, 67 and 74 checks in `--run all` and 2 in `--run kill`, all passing; the
4.7.2 class reference printed by `godot --doctool` searched for every reader that can make an
object from data.

2026-12-12 (amended for the architecture document's asks), the same engine and container:
Decision 12 checked in the spike's `inplace` run, 79 checks in `--run all` and 2 in
`--run kill`, all passing; after the technical director's confirming look, 81 and 2, all passing,
with a mutation check that a read filling as it goes is caught.

2026-12-13, the same engine, a probe kept at `prototypes/adr-probes/adr-0003/`: `JSON.stringify` writes the int
9007199254740991 as `9007199254740991` with or without `full_precision`, the float as
`9007199254740991.0` (with it, `9.007199254740991e+15`); `JSON.parse_string` and `JSON.parse`
give a float, whose `int()` is exact, and read `1`, `1.0` and `1e0` alike as floats.

2026-12-14, the same engine and container: the spike, copied unchanged to a scratch folder and
run with `--run all`, gave 81 checks, all passing, the mutation check among them. The review of
2026-12-14 changed no decision that the spike measures; its amendments are rules of what is not
saved and of ids, checked against the accepted records' text.

Measured, and kept in the repository: `prototypes/save-identity-spike/README.md`, findings 1 to 14.
The figures quoted below are from there.

Not measured: anything on Windows or macOS (in particular renaming onto an existing file, which
was tested on Linux and by injection only); a power cut, as against a killed process; where
`user://` lies on the owner's machine; the editor's own save of a layout and its "Duplicate";
binary layouts; a manifest written by a real bake (the spike reconciled from manifests it wrote
itself); a rename that fails twice in chosen places; saving on a thread or while the world runs; a save read by a later engine version; nested
records as field types; time and size of a real game's save.

## Decision Makers

The agent team, answering the systems index's High-Risk Systems row for system 26: "Whether the
engine can give objects identities that survive scene edits is unproven. 15 systems rest on it.
Prove early with the save-survives-a-world-edit test and an ADR; the proof should not wait for
the document."

Reviewed four times on 2026-12-12 by `technical-director`; this form answers every finding, and
"Review record" at the end says where. Reviewed again by `technical-director` on 2026-12-14
against the records accepted since, and accepted on the owner's standing approval (Status). The
owner may overrule any of it.

## Summary

A save must find every lasting thing again after the world has been edited by hand, and must
never be able to run code. This record keys all saved state by the written ids of ADR-0001 (and
ids derived from a maker for things made while playing), puts every saved field in a declared
table with one of three classes (kept for good, reset on rest, lost on unload), and writes one
JSON file per save with a version, a length and a checksum, beside the old one and rotated by
rename.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (file input and output, scenes as read by the loader) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (4.7 is past the model's knowledge; see `VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `current-best-practices.md`, `deprecated-apis.md`. The pinned reference says one thing about files: since 4.4 `FileAccess.store_*` return `bool` (`breaking-changes.md`). It has no page on files, JSON, hashing or scene saving. The engine's own class reference, printed by `godot --doctool` from the 4.7.2 binary into a scratch folder, was searched for readers that make objects (spike, finding 11); it is not kept in the repository |
| **Post-Cutoff APIs Used** | None known. `FileAccess`, `DirAccess.rename_absolute`, `HashingContext`, `JSON.stringify`, `JSON.parse_string`, `Marshalls.raw_to_base64`, `Marshalls.base64_to_raw` and `PackedByteArray.encode_double` / `decode_double` are older than 4.4, but the pinned reference does not cover them: NOT SOURCEABLE from `docs/engine-reference/**`. Their behaviour here is taken from the spike. Seen in 4.7.2 and not in the reference: the `unique_id=` written on every node of a saved scene, and `JSON.from_native` / `JSON.to_native` (present; barred) |
| **Verification Required** | (1) on Windows, and on any other platform shipped, `DirAccess.rename_absolute` onto an existing file: the error it returns and what the target holds afterwards; (2) the same with the save open in another program (a virus scanner, a synced folder); (3) what survives a power cut on each platform, given that `FileAccess` offers `flush()` and no forced write; (4) the editor's own save of a layout: ids, kinds and settings come back the same, and "Duplicate" copies the id so that the bake's duplicate check catches it; (5) a save written by 4.7.2 read by the next engine version the project moves to, and the old
saves of every format read by it; (6) time and size of a save of a real region on the reference machine, once there is one; (7) on every engine upgrade: the barred-reader search of Decision 9, and whether `String.to_float`
and the JSON reader now round decimal text correctly (in 4.7.2, `"%.25f" % x` read back was off for
507 of 5,000 doubles); if they do, a later format step may move doubles to decimal text |

> **Note**: Knowledge Risk is HIGH. This record must be validated again if the project moves to
> another engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (how places are made), Accepted 2026-12-14. It gives the placement ids, the parts, the committed `ids.txt` and the bake check this record builds on (built: place-pipeline story 005, `tools/ci/part_id_check.sh` and `tests/unit/places/place_ids_test.gd`). ADR-0001 met this record's eleven asks (its "What this record answers"; ask 11, added 2026-12-14, by its amendment 2026-12-14 (c)). Also read with ADR-0008 (when a place unloads, the manifests), ADR-0018 (what play modules save) and ADR-0020 (creature tiers, which a save does not hold), all Accepted |
| **Enables** | The design documents of 26 World state and object identity, 27 Save and load, 15 Rest shrines, defeat and return, and 47 Creature population, which decide what this machinery holds and when it acts; the ADR on area loading and streaming, which owns the unload event this record clears state on |
| **Blocks** | Any story that saves or loads state; the Vertical Slice proof "a save that survives a world edit" in production code |
| **Ordering Note** | ADR-0001's Ordering Note hands this record "the three kinds of state a placed thing can have (kept for good, reset on rest, lost on unload) and saves from an older world". Both are decided here as machinery. Which fields go in which class, when the game may save, what a rest resets and what defeat costs stay with the design documents named under "Not decided here" |

## Context

### Problem Statement

Places are made from hand-edited layouts and baked again whenever they change (ADR-0001). The
player's save must still find the chest they opened and the creature they killed for good after
the owner has moved, renamed, added or removed marks, and after the engine has re-saved the
layout. Fifteen systems depend on this rule (systems index, Bottlenecks), and none can say what
it saves until the rule exists. The systems index asks for the proof early, before the design
document of system 26.

### Current State

There is no production code and no save. ADR-0001 decides that a placement's id is a string
written in the layout (`"gorge/shrine/head_of_the_fall"`), never an index or a position, kept in a
committed `ids.txt` with retired ids; that a part (geometry the place script makes under
`part(id)`) has a placement id; and that things made while playing take ids derived from what
made them. It leaves the rest to this record.

The spike (`prototypes/save-identity-spike/`) built a world of nine marks with a list, saved it,
edited the world in fifteen ways and loaded the save into each. Measured:

- **Keyed by written id, every object got its own state back, type and bits included, after
  every edit the bake accepts**: a mark moved 34 m, renamed, moved under a new group node,
  reordered, the layout re-saved once and twice by the engine, and marks that carry a script of
  exported fields. An added mark started fresh; a removed mark's state went where it was meant
  to; nothing was attached to the wrong object.
- **Keyed by node path**, renaming two marks lost 2 states and regrouping three lost 3. **Keyed by
  order in the tree**, regrouping gave 9 of 9 objects the wrong state and reversing the order 8
  of 9. Both gave an opened chest's state to the barrel that replaced it.
- **Four edits must be refused, and the bake check caught each**: a mark removed without
  retiring its id, a mark duplicated with its id, a retired id used again, a kind changed
  without the list saying so. With every check skipped, the reused id gave a new wolf 40 m away
  the old wolf's wounds, and nothing at load could tell.
- **What re-saving does in 4.7.2**: every node gains a `unique_id=<number>`, kept on later
  re-saves; a rebuilt scene gets new numbers. Game code cannot read it. Comment lines at the top
  of a layout are dropped.
- **The file**: a save rotated by rename survived 16 of 16 kills while writing and 48 of 48
  writes stopped after each step; every kind of damage tried was caught.
- **Code from a save**: ten of the engine's readers, given a file's contents, made an object,
  and eight of them ran its script (finding 11). `JSON.parse_string` cannot make one.

### Constraints

- A placement id is written in the layout or in the place script and listed in `ids.txt`
  (ADR-0001, Decisions 8 and 9). The owner edits layouts by hand.
- The systems index's contract "What is saved": 26 defines identity, the save rule and the three
  classes; 27 owns the versioned file; every system's document says what it saves and in which
  class; 26 does not hold other systems' data. Creature population (47) owns spawning,
  unloading, what rest resets and permanent defeat; Rest shrines (15) only announces the rest.
- A save may be shared, downloaded or edited by hand, so a save is untrusted input.
- The pinned engine reference has no page on files or saving. Every engine fact here comes from
  the spike, which ran on Linux only.
- A hobby project, kept for years by one developer: rules that a test enforces beat rules that
  a person must remember.

### Requirements

- An object gets back exactly its own state, type and bits included, after any edit of the world
  the bake accepts.
- A new object starts fresh; a removed object's state goes somewhere stated, never onto another
  object, and nothing is lost without a line in the load's report.
- A save made in an older or newer world loads without loss of what still applies, and keeps
  what does not apply for a later world.
- Things made while playing have ids that stay unique across saves, loads and rests.
- A save cut short, altered or half-written is detected, and the last good save is not lost.
- A save holds data only and can never cause code to run.
- A save carries its format version; every older format is migrated by a tested step, and a
  change to the field table cannot slip past without one.

## Decision

1. **An id is a string, and state is keyed by it.** There are three forms, told apart by the id
   alone:
   - **placed**: `<place>/<rest>`, the placement id of a mark in a layout or of a part made by a
     place script (ADR-0001, Decisions 8 and 9). The first path segment names the place.
   - **made while playing**: `<maker id>#<what>#<n>` (Decision 5). Only these contain `#`.
   - **game-wide**: `game/<rest>`, for lasting things no place holds: the party is `game/party`,
     a hero `game/party/hero/<slot>`, the master seed of the named chance streams the field
     `master_seed` of the record `game/chance` (Decision 12), where the party is the kept field
     `place: StringName` of World structure's record `game/world` (kind `world`; ADR-0008
     Decision 9; a field, not the record's own `place`). No place may be named `game`.

   At run time the loader gives each placed node its id; no system derives an id from a node's
   name, path, order in the tree, position or the engine's `unique_id`. What a save holds is
   kept in one **world-state store**, a table from id to record, not on nodes, so the state of a
   place that is not loaded is still held. The store is not always current: one-off facts (a door
   opened, a chest emptied, a creature killed for good) are written to it when they happen, but
   continuous values (where a creature stands, a hero's health) live in their owning systems and
   reach the store only at a collect step, run just before a save and before a place unloads (Decision 12). A record is `{kind, place, kept, rest, unload}`: the kind
   the thing has, the place it is in now (for a placed thing, its id's place; for others, set by
   the owning system, for example where a dropped item lies or a follower stands), and one table
   of fields per class.

2. **Every saved field is declared, with one of six types.** Each system that saves registers,
   for each kind it owns, every field with its class (Decision 3) and its type, and `register`
   hands it its writer, which sets only the kinds registered through it. A field not
   registered cannot be set, saved or read. The store checks every value **when it is set** and
   refuses, naming the field, anything that does not fit; so a bad value never enters the store.

   | Type | May hold | Written in the file as |
   |---|---|---|
   | `bool` | true, false | JSON true / false |
   | `int` | whole numbers from -2^53 to 2^53, or a narrower range registered with the field (Decision 12); **refused when below -2^53 or above 2^53**, because the JSON reader rounds them before anything can check (2^53 + 1 is read as 2^53). The test is the two comparisons, never an absolute value: `absi` of the most negative 64-bit int is negative in 4.7.2, and the first form let it through | a JSON number |
   | `float` (64-bit) | finite numbers; NaN and both infinities refused | a string: the base64 text of its 8 bytes. Bit for bit: 0 of 5,005 differ, -0.0 and the smallest subnormal included. **The cause is Godot's decimal reader, not its writer**: written as JSON decimal text 228 of 5,000 came back one last bit off, and written with 25 decimals (`"%.25f" % x`, far more than a double needs) and read with `String.to_float`, 507 of 5,000 (the reviewer's probe, reproduced in the spike's `formats` run). No decimal text of any length is exact here without a decimal parser of our own, which is more code to trust than one `decode_double` |
   | `String` | any text | a JSON string |
   | `StringName` | any text | a JSON string |
   | `Vector3` | three finite parts | `[x, y, z]` as JSON numbers; **exact except the sign of zero** (`-0.0` comes back `0.0`): the parts are 32-bit, and 5,002 vectors over 60 decades, subnormal and extreme parts included, came back with 0 differing in value |

   `set_field` refuses a value of another type (an int for a float field, a String for a
   StringName); it never converts. There are no lists and no nested tables: a list of structured entries is a set of
   records, one per entry, **each made with `make()`** (Decision 5) so that its id is never used
   again, with a kept `int` field `order` for its place in the list (a hero's conditions are
   `game/party/hero/<slot>#condition#<n>`). One unreadable entry is then set aside alone, and an
   entry set aside cannot come back into a list that has since been renumbered or shrunk, since
   no later entry can take its id (spike, finding 4). A field a person may want to mend by hand
   is better an `int` (fixed point) than a `float`. Another type is added to this table, with its
   writer, reader and test, by revising this record; a type written as a JSON number states how
   its reader takes an `int`, since the value rule below runs first.

   **Whole numbers survive a save, a load and a save.** The reader, `SaveFile`'s decoding of the
   header and body, turns every JSON number that is whole and within plus or minus 2^53 into an
   `int` before it reaches a record, a set-aside entry or a maker's count; the writer writes an
   `int` as an `int` (no fraction part) and never through a `float`. The rule is by value, since
   `JSON.parse_string` reads every number as a float (Last Verified); it is safe because the only
   float numbers in the file are `Vector3` parts, whose reader takes an `int` part as a float. A
   set-aside entry has no known type, so a `Vector3` part `3.0` in it is written back as `3`:
   equal in value, not byte-identical.

3. **Three classes of state, and who clears each.**
   - **Kept for good**: written to every save; cleared only by the system that owns the field.
   - **Reset on rest**: written to every save; cleared by `rest(kinds)`, which the owner of those
     kinds calls when it decides a rest resets them. Rest shrines (15) announces a rest;
     Creature population (47) decides what it resets for creatures, and may clear by kind,
     region or time as its document says. A record restored from the set-aside comes back with
     its reset-on-rest fields cleared, since rests have passed.
   - **Lost on unload**: never written; cleared for the records whose `place` is the place that
     unloads, at the event the area-loading record defines. A thing with only fields of this
     class (a summoned creature) is removed with them. **The unit is the place, not the cell.**
     ADR-0001 makes the cell the unit of loading, so the store is told when each cell of a place
     loads and unloads, and clears a place's lost-on-unload state only when the last of its cells
     unloads; cells coming and going within a place clear nothing. Why: the things that hold this
     class (creatures where they stood, summons) walk across cell lines, and cells are cut by the
     middle of each triangle for light and memory, not by anything a player sees; clearing by
     cell would make a creature forget its place on stepping over an invisible line, and would
     make every move of such a thing update a cell field as well as its place. The cost is that
     a large place keeps this state for its out-of-sight cells while any of its cells is loaded;
     it is plain data and small. Measured: three cells of a place unloaded one by one, the
     state kept after two and cleared after the third (spike, finding 6).
   The store's table of made counts (Decision 5) is kept for good, and is never reset or set aside.

4. **The committed id list carries each id's kind, and is checked twice.** `ids.txt` gives, for
   every id ever used in a place, marks and parts alike, `live` or `retired` and its kind. The
   bake fails, naming the id, when: a mark that must carry an id has none (every placement,
   and any anchor a part's id is built on; a note and a plain anchor carry none, as ADR-0001's
   Decision 9 says); two marks or parts share an id; an id is
   not in the list; an id is retired; a kind differs from the list's; a live id has neither a
   mark nor a part (removed without being retired); an id does not start with `<place>/`; an id
   contains `#`. **A puzzle a place script declares (ADR-0001 amendment 2026-12-14 (b)) is a
   lasting thing like a part**: its variables are kept state, so its declaration takes a placed id
   (`builder.puzzle("gorge/puzzle/well_gate")`, kind `puzzle`, in the same literal forms the part
   id check accepts), listed in `ids.txt` and counted present (ask 11). A part's pose and a
   puzzle's variables are fields of the part's and the puzzle's own records, set by their owner
   (system 14, the stand-in runner until then); a join (stairs, lift, gate, shortcut) holds no
   state of its own, since what opens it is a part. The bake writes into the place's manifest
   **the list (each id's status and kind) and the ids present (marks, parts and puzzles), each
   with its kind**. **The load repeats the check**
   against every manifest, reconciles from the manifests alone (it reads no layout), and refuses a
   build that fails it. Reconciling from manifests the spike wrote gave the same records, set-aside,
   drops, report and fields as reconciling from the layouts in 12 of 12 accepted edit cases
   (finding 4); a real bake's manifest is not yet measured. The build is refused since a reused id hands
   old state to a new object and nothing else can see it. That refusal can only happen when the
   shipped build differs from its bake; the player sees Loading's failure path (Game flow,
   rule 18).

5. **Things made while playing.** A made thing's id is `<maker id>#<what>#<n>`:
   `game/party#drop#3`, `gorge/creature/shaman#summon#2`, and a summon's own summon
   `gorge/creature/shaman#summon#2#summon#1`. `n` is one more than the maker's count of all it
   has made. The counts are held **in the store's own table** (maker id to count), written in
   every save, never reset by a rest and never set aside with the maker; `n` is also **raised past
   any id already in the store or set aside**. So a maker whose own record was set aside or lost
   never hands out an id in use, and an id freed by `remove()` (a picked-up drop) is never handed
   out again (spike: a removed `#drop#2` with its maker set aside, next `#drop#3`).
   A made thing is saved according to its own fields' classes. Whether a record was made while
   playing is told by the `#` in its id, never by its kind: a creature raised by a shaman and a
   creature placed by hand share a kind. Made and game-wide records load whatever the layouts
   hold. Ids of a timeline abandoned by loading an earlier save are used again; that timeline no
   longer exists.

6. **Reconciling a save with the world it is loaded into.** First, each live record in the save:
   - made or game-wide id: loaded;
   - placed id, live in its place's list with the same kind: loaded;
   - live with a different kind: **set aside** as (id, old kind), reason "kind changed"; the
     object of the new kind starts fresh and may be given state at once;
   - retired: **dropped**, with a line in the report; a retired id never comes back;
   - not in any list (a place or an id from a newer world, or a place removed): **set aside**.

   Then each set-aside entry the save carries, keyed by **(id, kind)**: an id may hold one live
   record and set-aside entries of other kinds at the same time. An entry is restored only when
   no live record holds its id and the world now has that id with that kind; otherwise it stays
   aside and the report names both ("a live barrel now holds this id"). "The world now has" is read
   from the manifests (Decision 4), so it holds for places not loaded. A retired id's entry is
   dropped with a line. A record is applied whole or set aside whole, never in part. Set-aside
   entries are written into every later save unchanged and tried again at every load, with one
   exception: **a newer set-aside of the same (id, kind) replaces the older, with a report line**
   ("superseded"). A thing
   with no record starts fresh. Every set-aside, restoration and drop is reported; what the
   player is told is 27's.

7. **The save file.** One file per save slot, `user://saves/<slot>.save`. The slot name is 1 to
   32 characters from `a-z`, `0-9`, `_` and `-`. The file is UTF-8 text:
   - **a header line**, itself JSON, with exact types: `magic` (`"folded-kingdom-save"`), `format`
     (a whole number), `codec` (`"json"`; any other value is refused), `length` (a whole number,
     the body's bytes) and `sha256` (64 hex characters, of the body). **`magic` and `format` are
     the only two header fields every future format keeps, with this meaning and type**; a later
     format may change the codec, the hash, the other fields and the body. So the reader checks
     `magic`, then `format`, before anything else: a file whose header line parses, whose `magic`
     matches and whose `format` is a whole number above the build's own is **newer**, whatever
     else it holds;
   - a newline, then **the body**: the store's records and set-aside, as JSON with sorted keys,
     every value written by Decision 2's table.
   A file larger than 64 MiB is refused before it is read. The body is built in one pass from
   the store as it is at the moment of saving; `write` assumes the store is whole when it is
   called (Decision 12) and collects nothing itself. Writes are made one at a time: a second
   request while one is in progress waits or is refused (27 says which).

8. **How it is written, and what a read does.** The present main is in one of five states:
   **good** (header, length, checksum, JSON and migration all pass), **newer** (by `magic` and
   `format` alone, Decision 7: from a newer build, never "damaged", even when this build cannot
   check its codec or checksum), **unreadable** (it exists but cannot be opened, for example
   while another program holds it), **damaged** (it opens and fails a check; a body that passes
   its checksum and fails after is damaged), or **missing**. A write:
   (0) write `<slot>.save.tmp`; (1) read it back and check it fully; (2) if main is unreadable,
   stop with that reason and change nothing; otherwise move the present main out of the way by
   rename, by its state: a good main onto `<slot>.save.bak` (replacing the older
   copy); a damaged one onto `<slot>.save.damaged` (one kept, the latest, so it can go with a bug
   report); a newer one onto `<slot>.save.from-format-<N>`; (3) rename the `.tmp` onto
   `<slot>.save`. The older copy is made by renaming data already on the disk, never by copying
   it, and a damaged main is never moved over a good `.bak`.

   **Every rename is checked, and a write never removes a file a read could use** (main, `.bak`)
   or a save from a newer build. If the rename at step 2 fails, the write stops with its reason and
   leaves everything as it was. If it fails while a `.bak` exists (for example on a platform that
   will not rename onto an existing file), the older `.bak` is first renamed to `.bak.old`, the
   main renamed onto `.bak`, and `.bak.old` removed only then; if the second rename fails,
   `.bak.old` is renamed back and the write stops. A `.bak.old` left by a write that stopped
   between those renames is read after `.bak` (below); the next write removes it only once main
   is good, when it is the oldest of three copies. Step 3 runs only when no main is there any more; if its rename fails,
   the write stops and leaves the `.tmp` and `.bak` as they are (the `.bak` is now the newest good
   save), and a newer save moved at step 2 is renamed back; if that rename fails too, the stop's
   reason names the `.from-format-<N>` file, and a read that finds no main and a
   `.from-format-<N>` still gives "newer" before it tries the `.bak`. A write that stops is
   reported to 27, which decides what the player is told.

   **A save from a newer build is kept as a named copy, and this build writes its own.** A read
   of a slot whose main is newer gives the result "newer" with its format, loads nothing, and
   does not fall back to the `.bak`, which is older progress. The next write renames the newer
   main to `<slot>.save.from-format-<N>` and writes its own save. If a copy from a newer build is
   already kept in that slot, the write refuses rather than replace it. Why this and not a
   refused write: the build that made the newer save can always use it again (rename it back),
   nothing is lost, and the older build is never left unable to save; why not a write beside it:
   the newer build would then find its own save replaced by an older one under the main name.
   What the player is shown, and whether a copy is offered back, is 27's.

   A read tries `<slot>.save`, then `<slot>.save.bak`, then `<slot>.save.bak.old`, and never
   loads a `.tmp`, `.damaged` or `.from-format-<N>`; a refused file is never written over by the
   read. A main that cannot be opened at read time is reported, and the read goes on to `.bak`.

   | Main | `.bak` | A read gives | The next write leaves |
   |---|---|---|---|
   | good | any | main | the old main as `.bak` |
   | unreadable | any | the `.bak`, with main's reason | nothing: the write stops, nothing moved |
   | damaged | good | `.bak`, with main's reason | the `.bak` as it was; main as `.damaged` |
   | damaged | damaged | refused, with both reasons | the damaged `.bak`; main as `.damaged` |
   | damaged | missing | refused | no `.bak`; main as `.damaged` |
   | newer | any | "newer", with its format; the `.bak` is not used | the `.bak` as it was; main, byte for byte, as `.from-format-<N>` (refused if one is already kept) |
   | missing | good | `.bak` | the `.bak` as it was |
   | missing | damaged | refused | the damaged `.bak` |
   | missing | missing | an empty slot (no save; not a refusal) | none |

   A `.tmp`, cut short or whole, changes no row: it is never read and the next write replaces it.
   Measured in the spike (finding 8): every row with each kind of `.tmp`, 45 mixes; a write stopped
   after each step from six starting states, with and without a refusing rename, 48 cases; and a
   rename that always fails, or fails only at the first, second, third or fourth rename call,
   from six starting states (a newer main among them), with and without a refusing rename, 60
   cases. In all of them the write finished or stopped with its reason, a good main or `.bak`
   remained, and the save that loaded before still loaded (or the new one, once finished).

   For 27 (not decided here): each write reads and parses the present main again at step 2, which
   doubles the 119 to 143 ms of a large save. The write may instead remember the SHA-256 of the
   last main it read or wrote whole, and compare the header's hash with it.

9. **A save holds data only and can never run code.** Save code lives in one folder,
   `src/persistence/`. To read and write a save it may name these engine members and no others:

   | Allowed | For |
   |---|---|
   | `FileAccess.open` (`READ`, `WRITE`), `file_exists`, and on the opened file `get_length`, `get_buffer`, `store_buffer`, `flush`, `close` | the bytes |
   | `DirAccess.rename_absolute`, `remove_absolute`, `make_dir_recursive_absolute`, `get_files_at` | the rotation, `user://saves/`, and finding a kept `.from-format-<N>` |
   | `JSON.stringify`, `JSON.parse_string` | the header and the body |
   | `HashingContext` (`new`, `start`, `update`, `finish`, `HASH_SHA256`) | the checksum |
   | `Marshalls.raw_to_base64`, `Marshalls.base64_to_raw`, `PackedByteArray.encode_double`, `decode_double` | doubles |

   CI runs a test that reads every script in `src/persistence/`, removes comments (a `#` starts a
   comment only outside a string, since save code writes `#` in made ids), and fails on any
   `Class.member` whose class is any capitalised identifier (so `OS`, `JSON`, `IP` too) other than
   the file's own constants and the save classes, when it is not in this table; and on any of
   these names whatever their arguments: `get_var`, `bytes_to_var`, `decode_var`,
   `base64_to_variant`, `str_to_var`, `to_native`, `dict_to_inst`, `ConfigFile`,
   `ResourceLoader`, `load(`, `PackedScene`, `ClassDB`, `Expression`, `set_script`,
   `source_code`, `GDScript`, `load_resource_pack`, `instantiate`, `call(`, `callv`,
   `call_deferred`, `Callable(`, `set_indexed`, `get_indexed`, `.script`, `set_meta`, `execute`,
   `get_node`, `parse_expressions_for_values`, `instance_from_id`. Other calls on instances are
   reviewed by hand. The spike's version caught 20 of 20 sample lines, among them
   `var id := "%s#%s" % [a, b]; var v := bytes_to_var(x)` and `OS.execute`, and flagged neither of
   two clean lines with a `#` in a string or a comment. The reason: in 4.7.2 each of these, given a
   file's contents, made an object: `bytes_to_var_with_objects`, `FileAccess.get_var(true)`,
   `PackedByteArray.decode_var(…, true)`, `Marshalls.base64_to_variant(…, true)`, `str_to_var`,
   `ConfigFile.parse`, `JSON.to_native(…, true)`, an `Expression` calling `str_to_var` and
   `ResourceLoader.load` of a `.tres` **ran the object's script**; `dict_to_inst` of a dictionary
   that came out of `JSON.parse_string` made an object with the script attached; `ClassDB.instantiate`
   made a node from a name. The forms with objects turned off refused. Found in the class reference
   and not run: `PacketPeer` and `StreamPeer` `get_var(true)`, threaded loading, resource packs,
   engine extensions. The search is repeated on every engine upgrade (Verification Required 7).

   Outside save code the same holds for what a save carries: **a saved string that refers to
   content is an id looked up in a fixed table, never a path, a class name, a method name, a
   node path or rich text with expressions**, and no system passes saved data to any name on the
   list above. A pose name is looked up in its part's `PlacePart.poses`, a puzzle value in its
   `PuzzleInfo`'s finite states. **When the table no longer holds a saved name** (a pose or a
   state value removed by a later bake, a condition kind removed from data), the field's owner
   applies its own document's rule (the part rests at `rest`; Conditions rule 25 drops the
   condition) and writes one line in the load's report; the store does not judge names, since it
   gives fields no meaning.

10. **Format versions, migration, and changes to the field table.** The header's `format` is the
    save's format. A build reads every format from 1 up to its own and refuses a newer one. Each
    change of format is one step, `N` to `N + 1`, a function from one JSON table to the next,
    applied after the checksum and before reconciliation. **A step carries frozen copies of the
    tables it needs and never reads the live field table.** For each change to the field table:

    | Change | Format step? | What the step does |
    |---|---|---|
    | A field or kind added | No | Nothing: old saves lack it and the owner's default applies. Not for a required field (next row) |
    | A required field added, or an existing field made required | Yes | Writes a value for it into every older save; the step states how the value is made (for a master seed: derived from the save's own content). A step is a function from the JSON table to the JSON table and does not see the header, so it cannot read the header's checksum: it hashes the table it is given, with keys in sorted order, and takes the first 53 bits, or the migration runner passes the checksum in as a named input and the step says so. Without the step every older save would be refused |
    | A field removed | Yes | Removes it from every record of the kind; one report line per field with a count |
    | A field renamed | Yes | Renames it |
    | A field's type or range changed | Yes | Converts each value by the step's own rule; a value it cannot convert is removed from that record with a line; the record is kept. **A step never removes a required field's value**: it maps it into the new type and range by a rule it states for that field. No rule is the default. Clamping to the nearest end suits a quantity (health, a count); it must not be used for an identifier or an order field, where it would make two different values equal, nor for a seed, which is hashed into the new range instead |
    | A field moved between kept and rest | Yes | Moves it |
    | A field moved to lost-on-unload | Yes | Removes it |
    | A field moved from lost-on-unload | No | Nothing: it was never saved, so the default applies |
    | A kind renamed | Yes | Rewrites the kind |
    | A place renamed or merged into another (its ids' prefix changes) | Yes | Rewrites the prefix of every id of that place, a made id's maker part included, in records, set-aside entries, makers' counts, each record's `place`, and the id-holding string fields the step lists (frozen with it) |
    | A place split (some of its ids move to a new place) | Yes | Rewrites each moved id, by an exact list frozen with the step, as above |
    | A placed id renamed by hand (a mistyped id) | Yes | Rewrites that id, as above; the old id is retired in `ids.txt`. Retiring it alone drops its state |
    | A kind removed | Yes | Sets its records aside with the reason |
    | One of the three classes removed or a new one added | This record is revised | |

    Measured (spike, finding 9): a place renamed with no step set aside 9 of 11 records (the two
    game-wide ones loaded); the prefix step brought 11 of 11 home field for field, a made drop's
    id and the maker's count with them. An id renamed by hand and the old one retired dropped its
    state; the step kept it.

    Every format has a committed snapshot of its field table. **The field table includes each
    `int` field's range and the list of required fields**, so the snapshot and its CI check see a
    range changed or a field made required as a change that needs a step. `master_seed` needs no
    step today: it is required from the first format the game ships, and no build has shipped, so
    no save exists from before it. The rule is for the next required field. **CI fails on any difference between
    the live table and the current format's snapshot. An addition is written into that snapshot in
    the same commit, with no new format; any other difference needs a new format, a step and a new
    snapshot.** So a field added and later removed is seen as a removal, and a rename as a removal
    plus an addition. (The spike's check fails on additions too; against a changed table it
    reported a retype, a rename, a reclass and a removed kind of two fields as 5 changes that need
    a step, and two additions as none.) Every step has a committed save in the old format, a
    committed fixture world that never changes, and a test that migrates, loads into that world,
    compares field by field, and saves and reads again. Under these rules a current-format record
    with an unreadable field is damage or tampering, and is set aside whole.

11. **What a save does not hold.** Final values and modifiers of heroes (rebuilt; Heroes and
    party, rule 20); anything of the class lost on unload; the layout, the bake, any scene, any
    resource or script; the engine's `unique_id`. **Nothing ADR-0020 works out at run time**: a
    creature's tier (Active, Still or Dormant), its piece, the piece-to-creatures index, the wake
    requests waiting past the ceiling, the `demote_delay` timers, `RouteGates`' change count, the
    visibility row, the route graph's answers and `PathQueue`'s entries. Each is worked out again
    from saved state by `CreatureActivity` after the place loads, as at any arrival: ADR-0018's
    amendment of 2026-12-14 says a creature's record is never changed by a change of tier, and
    ADR-0020 ranks a creature that is not quiet first, so a creature restored mid-hunt takes an
    Active slot without a saved tier. Whether a gated way is open is the part's pose, which is
    saved. **No run-time number**: a `BearerId`, a roster index, a placement number or an RID is
    never a saved value or a key; a saved field that names a lasting thing holds its id
    (Decision 1).

12. **The store's life: one instance, refilled in place, whole when written.** The store is
    made once at Boot and handed to every system that keeps a field; no holder ever receives a
    new one (the architecture document, § 6.8).
    - **A read fills the store it is given, in place.** `SaveFile.read(slot, manifests, store)`
      reads, checks, migrates and reconciles into a fresh scratch store of its own, which is given
      the same field registrations and required fields as the store it fills (in production the
      field table is registered per instance, so the scratch store is registered the same way;
      the spike's table is a constant and it copies the required fields), and only when
      all of that has passed does it move the scratch store's records, set-aside entries, makers'
      counts and report into the given store, in one step at the end, and empties its
      loaded-cell counts (a read is made while no place is loaded). The registered field table
      is not touched. On every other
      outcome the given store is **left exactly as it was before the call, never half filled**:
      a slot with no save (`empty`); a file that fails a check, a cut-short or truncated file, a
      body that is not JSON or fails migration (`refused`); a save from a newer build (`newer`);
      a main that cannot be opened and no usable older copy (`refused`); a slot name not allowed
      (`refused`); a save without a required game-wide field (below; `refused`). Measured (spike,
      finding 14): a reference taken before a good read sees the loaded content, which equals,
      byte for byte in a canonical dump, what a read into a new store gives; in 13 failure cases
      (no save, an empty file, one bit flipped, a newer build, the body cut inside its last record
      with a checksum made for the cut body (refused at the JSON parse), no master seed, a master seed out of range, the
      file cut at six offsets) the dump before and after the read is identical. Only the last two
      are refused after reconciliation; the others fail before anything is filled. A mutation
      check runs the same cases against a read that fills the given store as it goes: it fails on
      exactly those two, so the swap is what the check tests.
    - **This record promises the store, not the game.** A failed read leaves the store as it was;
      but continuous values reach the store only at the collect step, so a load that fails after
      Loading has torn down the places has lost them, though the store is unchanged. One of two
      things must hold, and which is 27's (with Game flow rule 18) to decide: either Loading
      collects into the store before it unloads anything, or a failed read goes to Loading's
      failure path and never back into play.
    - **A new game clears the store in place** (`clear()`: records, set-aside, makers' counts,
      loaded-cell counts and report emptied; the field table and the set of writers kept) and
      emits `loaded` with an empty report, so every holder reads its defaults on a new game as it
      reads its state after a load (asked by ADR-0005); the new-game task then writes the master
      seed. "Try again" is as new game (ADR-0005 Decision 5): the same task, the same writer. A
      good read emits `loaded` once, after the swap, with no empty one before it; a failed read
      emits none. Only the target store emits `loaded`; `read`'s scratch store never does. No
      holder reads `game/chance` on `loaded`, and no holder draws from a play stream on `loaded`;
      draws wait for `party_ready`. The new-game and load tasks handle the seed.
    - **The master seed** of the named chance streams is the kept `int` field `master_seed` of
      the game-wide record `game/chance` (kind `chance`), in [0, 2^53), **registered with its own narrower range**,
      [0, 2^53 - 1]: an `int` field may carry a range, checked by `set_field` and again when a
      save is decoded (a value outside sets the record aside), and written into the field-table
      snapshot, where a change of range counts as a change of type (Decision 10). It is written at new game and read at load (by the loading task after `read`,
      before `ChanceStreams.reseed`), each before any stream is drawn from. It is a **required field**:
      a save whose `game/chance` record is missing or set aside, or has no `master_seed`, is
      refused by `read` and the store is left as it was, so no stream is ever seeded from a
      default. A field is made required in the field table (`require(id, field)` at
      registration), so it is in the snapshot (Decision 10). `chance` is registered by the
      composition root (App) at Boot, before any other registration, with
      `require(&"game/chance", "master_seed")`; its writer is handed only to the new-game task.
    - **The collect step.** Before `SaveFile.write`, the continuous values are collected from
      their owning systems into the store at one step between frames, in a fixed order, while the
      world is stopped; one-off facts are already in the store. The same collect also runs
      before a place unloads, in play or at the start of a load, so that kept values of things
      in that place are in the store before the things are freed (the architecture document,
      § 5.3 and § 6.8). That is the first of the two
      things named above, and the architecture document has chosen it. **`write` assumes the store is
      whole when it is called**, and that nothing changes it during the write. The collect step,
      its order and which systems write through are the save system's (27), not this record's.
      This record's checks (`set_field` refusing a bad value, the save refusing a bad value that
      got in) apply to collected and written-through values alike. That the collect step makes the store whole is 27's
      to test. **A creature's kept values are collected whatever its tier** (ADR-0020 Decision
      5), from its owner's own state, never from the `MoverRegistry` or the figures: a Dormant
      creature has no body there, and its state is what it was when it went Dormant. (A module's
      own "record" in ADR-0018 and ADR-0020, such as Creature behaviour's place, facing, mind,
      meter, hand and health, is the module's state; only the fields it registered here reach a
      save, and which are kept is 47's and Creature behaviour's.)

### What this record asks of ADR-0001

Each row is one change to ADR-0001 as it is written, at the place named.

| # | Where in ADR-0001 | Change | Why |
|---|---|---|---|
| 1 | Decision 9 | `ids.txt` gives, on each line, the id's status (`live` or `retired`) and its kind: every id ever used in the place, marks and parts alike | Without the kind the bake cannot tell a kind changed on purpose from one changed by mistake (Decision 4) |
| 2 | Decision 9, the bake's failures | Add: a live id with neither a mark nor a part (removed without being retired); a kind that differs from the list's; an id that does not start with `<place_name>/`; an id that contains `#`. ADR-0001's "a missing id" stays, as a mark with no id | A removed thing would stay live for ever; two places must never share an id; `#` marks things made while playing (Decision 5) |
| 3 | Decision 9 | A place name is one path segment, without `/` or `#`, and no place is named `game`. A place is renamed, split or merged only together with a save format step that rewrites its ids (ADR-0003, Decision 10) | `game/` is the root of game-wide ids, and every placed id begins with its place's name (Decision 1); without the step, a renamed place's state is set aside |
| 4 | Decision 8 and Key Interfaces (`PlaceBuilder`) | `part(id)` and `part(id, shades := false)` become `part(id, kind, shades := false)`, where `kind` is the lasting-thing kind listed for the id in `ids.txt`; "a part is one of two kinds" (mover, baked) becomes "a part has one of two styles", and the Guideline and Validation row "a part is a mover or baked, never both" say "style" | The save registers fields by kind, and the bake checks every part's kind against the list; ADR-0001 already uses "kind" for mover against baked |
| 5 | Decision 8 | A part's id is a string literal in the place script, or a mark's id plus a literal suffix; never built from a counter, a format string or a list. A CI text check over `tools/places/` fails when the first argument of `part(` is anything else | An id taken from an order is what Alternative 2 rejects; the bake sees ids, not how they were built. The spike's check told 5 of 5 samples right |
| 6 | Decision 9 | The bake counts the id of each `part()` call as present, with its kind | A part's open or shut state is lasting state keyed by its id (spike, finding 4) |
| 7 | Decision 7, the manifest | The manifest also holds the place's id list (each id's status and kind) and the ids present in the place (marks and parts), each with its kind | The load repeats the bake check and reconciles from the manifests alone, including places not loaded (Decisions 4 and 6; measured in 12 of 12 cases with manifests the spike wrote) |
| 8 | Decision 4, "In the game" | `tools/apply_marks.gd`, and the marking mode's key that puts a thing of a chosen kind, write each new placement with an id `<place_name>/<kind>/<name>` and add it to `ids.txt` as `live` with its kind | Otherwise the bake fails on every placement they make |
| 9 | Implementation Guidelines | Notes that must survive belong in marks or in `editor_description`, never in comment lines of a layout | The engine drops a layout's `;` comment lines when it saves it (spike, finding 3) |
| 10 | Decision 9 | An id is changed (a mistyped one) only by retiring the old id and listing the new, together with a save format step that rewrites it (ADR-0003, Decision 10) | Retiring alone drops the old id's state (spike, finding 9) |
| 11 (2026-12-14; met by ADR-0001 amendment 2026-12-14 (c)) | Amendment 2026-12-14 (b), "Puzzles"; Decision 9; Key Interfaces | `builder.puzzle(name)` becomes `builder.puzzle(id)`, where `id` is a placed id (`<place_name>/puzzle/<name>`) in a form the part id check accepts (a literal, or a mark's id plus a literal suffix), listed in `ids.txt` with kind `puzzle`; the bake counts it present with its kind, and `tools/ci/part_id_check.sh` checks the first argument of `puzzle(` as it checks `part(`. `PuzzleInfo` carries the id | A puzzle's variables are kept state (place-pipeline story 055); keyed by an unlisted name they would be set aside at every load as "not in any list" (Decision 6) |

### Architecture Diagram

```
 assets/places/<place>/layout.tscn  --+
 tools/places/<place>/place.gd parts --+--> bake check (Decision 4) --> manifest: list, present ids, kinds
 assets/places/<place>/ids.txt     --+                                          |
                                                                                v
 systems register fields              world-state store  id -> {kind, place, kept, rest, unload}
 (kind, field, class, type) ------>   set_field (checked), make, rest(kinds), unload_place(place)
                                           |                                ^
           collect step (27), then save v                           |  load
                             one pass: field table -> JSON     reconcile into a scratch store, swap in
                                           |                                ^
                                           v                                |
                             header (format, length, sha256)   migrate N -> N+1 (frozen tables)
                                           |                                ^
                                           v                                |
  user://saves/<slot>.save.tmp --check--> rename main out of the way --> rename .tmp to main
                                          (good: .bak; damaged: .damaged; newer: .from-format-N)
                                                 read: main, else .bak; "newer" stops it; never .tmp
```

### Key Interfaces

- `WorldState` is an instance that callers are given, never a global:
  `register(kind: StringName, field: String, state_class: int, type: Variant.Type,
  int_range := []) -> FieldWriter` (an `int` field may carry a narrower range, Decision 12;
  `state_class` is typed `int`, a `StateClass` value, since `StateClass` is a script holding an
  unnamed enum and so not the enum's type; a value outside the three is refused with one fault):
  the first call makes the caller's writer; a kind already registered is refused (null and a
  fault), so an owner registers its further fields and kinds on its writer,
  `FieldWriter.register(` the same arguments `) -> bool`.
  Reads, for any holder; each changes nothing and each answer that is a container is a copy:
  `get_field(id, field, default) -> Variant`, `ids_by_kind(kind) -> Array[String]` (removal marks
  included), `ids_in_place(place) -> Array[String]` (removal marks never, so a removed thing is
  never built), `is_removed(id: String) -> bool` (true when the id carries a removal mark made by
  `FieldWriter.remove`; every owner that builds a placed thing skips such an id),
  `field_table() -> Dictionary` (kind to field to its declaration), `required_fields() -> Array`
  (every required `[id, field]`, sorted), `is_owned_by(kind: StringName, writer: FieldWriter) ->
  bool` (takes the writer from its holder, never hands one out), `record(id: String) ->
  Dictionary` (the record, or `{}`), `report() -> Array[String]` (one line per refused write, in
  order),
  `clear()` (new game, in place, any holder; emits `loaded` with an empty report), `require(id, field)` (a
  required game-wide field), `cell_loaded(place, cell)` (a cell already counted: nothing, no
  fault, no second count), `cell_unloaded(place, cell)` (the last cell of a place
  unloading unloads the place), `unload_place(place)`, and a signal `loaded(report: LoadResult)` after a
  load or a `clear()` (an empty `LoadResult` then), so that nodes read their state then (a row of
  ADR-0006's catalogue, with its holders as listeners).
- `FieldWriter`, the store's write capability (ADR-0005 Decision 4), made only by `register`:
  `set_field(id: String, kind: StringName, field: String, value: Variant) -> bool` (false and a
  report line when refused), `clear_field(id, field) -> bool`, `remove(id, kind) -> bool` (a
  picked-up item), `set_place(id, kind, place) -> bool`, `make(maker_id, maker_kind, what, kind)
  -> String` (counts in the store's own table), `rest(kinds: Array[StringName]) -> bool`; each
  `bool` says whether the call was done. `set_place` refuses a place that cannot be named (`&""`,
  `game`, a name holding `/` or `#`) and an id already placed. The writer reaches its store
  through `weakref(store)` and calls the store's own entry for each write (stored `Callable`s
  would need `.call(`, which Decision 9 bars in `src/persistence/`, and a plain reference back to
  the store would be a cycle with its set of writers); a writer whose store is gone logs one fault
  and refuses. Each refuses, with a report line, a kind
  not registered through it, so an owner writes only its own fields. The writer checks the
  record's **stored** kind: `set_field`, `remove` or `set_place` naming a kind other than an
  existing record's is refused with a report line. On an id with no record (a thing with no
  record starts fresh, Decision 6), `set_place` makes the record of that kind and `remove`
  makes its removal mark of that kind, so a placed item picked up before any write stays gone;
  `clear_field` does nothing, with no refusal and no line. `make` checks only `kind`, the made record's kind. **The makers' counts are keyed by
  maker id alone** (Decision 5's table, maker id to count: the only keying that cannot hand out a
  duplicate id); `maker_kind` does not key the count (a
  hero's condition `game/party/hero/<slot>#condition#<n>`: the maker's kind is Heroes and
  party's, the made kind Conditions'). The store keeps the identity set of the writers it made
  and refuses a call through any other (GDScript cannot stop `FieldWriter.new()`); `clear()`
  keeps that set. Who holds which: each module its own; `chance`'s, the new-game task only
  (Decision 12); `world`'s, World structure, which sets `game/world`'s field `place` with
  `set_field`. ADR-0005's `SaveWriter.write_to(store)` keeps its signature: `store` is for reads
  only, and writes go through the owner's own writer, which its adapter reaches through the
  owner's `Callable`.
- `SaveFile` takes its directory and a small file-operations object, so that a test can make a
  rename fail or stop a write after any step:
  `write(slot: String, store: WorldState) -> WriteResult` (done, or stopped with its reason and
  the step it stopped at) and
  `read(slot: String, manifests: Array[PlaceManifest], store: WorldState) -> LoadResult`, which
  fills `store` in place on `loaded` and leaves it untouched otherwise (Decision 12), where
  `LoadResult` holds the result (`loaded`, `empty`, `newer` with its format, `refused`), which copy it came from, the format it
  was migrated from, and the report: every refusal with its reason, every set-aside, restoration
  and drop.
- `StateClass`: a script whose only content is the unnamed `enum { KEPT, REST, UNLOAD }`, read as
  `StateClass.KEPT`; parameters that take one are typed `int` (world-state story 001).

The names are the shape of the work, not code to copy: the spike's `persistence/` files are
prototype code and are rewritten (`.claude/rules/prototype-code.md`).

### Implementation Guidelines

- An id **must** come from a layout's mark, a place script's literal `part()` id, `make()`, or a
  registered game-wide name. Code **must never** build an id from a node's name, path, order in
  the tree, position, or the engine's `unique_id`.
- Whether a record was made while playing **must** be told from its id (`#`), never its kind.
- A saved field **must** be registered with its class and one of Decision 2's types before it is
  set. A system **must never** write another system's fields.
- The world-state store **must** be the only thing a save is made from and the only thing a load
  fills, and **must** check every value when it is set. It **must** be one instance from Boot to
  quit: a load fills it in place and a new game clears it in place, and a failed read **must**
  leave it exactly as it was.
- `SaveFile.write` **must** be called only after the collect step has made the store whole; it
  **must never** call into the systems that own the values.
- The master seed **must** be written at new game and read at load before any chance stream is
  drawn from; a save without it **must** be refused.
- Makers' counts **must** be kept in the store's own table, never reset or set aside, and `make()`
  **must never** return an id in the store or the set-aside. A list of entries **must** be records
  made with `make()`, ordered by a field.
- The load **must** run the bake's id check on every place's manifest, **must** reconcile from the
  manifests alone, and **must** refuse a build that fails the check.
- A record **must** be applied whole or set aside whole. Set-aside entries **must** be keyed by
  (id, kind), written back unchanged, and restored only when no live record holds the id.
- Nothing **must** be dropped or set aside without a line in the load's report.
- Save code **must** live in `src/persistence/` and **must** name only the members of Decision 9's
  table; the CI test of Decision 9 **must** pass. A saved string that refers to content **must**
  be an id looked up in a fixed table.
- A write **must** follow Decision 8's steps; the older copy **must** be made by rename, and only
  from a good main. Every rename's result **must** be checked; a write **must** stop on a failed
  one and **must never** remove a main, a `.bak` or a save from a newer build. A save from a
  newer build **must never** be called damaged. A read **must never** use a `.tmp`.
- A change to the field table **must** update the current format's snapshot in the same commit
  (an addition) or come with a new format (anything else).
- A change to the field table that Decision 10 marks as needing a step **must** come with a new
  format, a step with frozen tables, a committed old save and its test.

### What this record assumes of systems 3, 26 and 27

None of the three has a design document yet. This record builds on the following, and says what
in it changes if that document decides otherwise.

| System | Assumed | Rests on it | If its document decides otherwise |
|---|---|---|---|
| 3 World structure and area loading | The world is a fixed set of named places. A place name is one path segment, without `/` or `#`, and is never `game`. A place is renamed, split or merged only with a format step that rewrites its ids (Decision 10) | Decisions 1, 4, 6 and 10; asks 2 and 3 | Nothing changes for a rename, split or merge made with that step. Without the step, the place's state is set aside, not lost. If places are made at run time (no fixed set), Decisions 1 and 4 are revised |
| 3 and the area-loading ADR | Cells load and unload within a place; lost-on-unload state is cleared when a place's last cell unloads (Decision 3), and the store is told of each cell | Decision 3; `cell_loaded`, `cell_unloaded`, `unload_place` | If a thing must forget its unload-class state when its own cell unloads while the place stays, a record carries its cell as well as its place and the store clears by cell; Decision 3 and Key Interfaces are revised |
| 3 | Every place's manifest ships with the build and can be read at load, whether the place is loaded or not | Decisions 4 and 6 | If places arrive later (downloads, add-ons), an id of a place that is absent is set aside, never dropped, and the load check covers only the places present. The same holds today for a manifest `PlaceCatalog` refuses at Boot (ADR-0008 Decision 11): it is not among the manifests handed to `read`, so its place's records are set aside, never dropped |
| 3, ADR-0008 and ADR-0020 | A whole place loads behind Loading (ADR-0008 Decision 2; ADR-0020 Decision 9). A creature's tier changes nothing in the store | Decision 3; Decision 11 | Streaming, if ADR-0008 later adds it, brings cells in and out within a place: Decision 3 already clears nothing then, and a creature in an unloaded cell is Dormant, its state kept by its owner |
| 26 World state and object identity | Three id forms (placed, made with `#`, `game/`), one store keyed by id and never replaced, exactly three classes, fields registered by their owning system, the set-aside kept and retried without limit | Decisions 1 to 6 and 12 | A fourth class or another id form revises this record (Decision 10's last row). A limit on the set-aside is 26's or 27's to add without a revision |
| 27 Save and load | One file per slot. A collect step, between frames and with the world stopped, makes the store whole just before the write; its order is 27's. The save is then built on the main thread in one pass. Writes happen one at a time. A read is made while no place is loaded (Loading), and fills the store in place; on a failed read this record promises only the store (Decision 12). The rotation, the read table and the newer-save rule are as Decision 8 states | Decisions 7, 8 and 12 | A threaded save copies the store first ("one pass" assumes no thread). Several files per save, or a cloud copy, revise Decision 8. 27 may change what the player is told and offered, but not which files are removed |

### Not decided here

| Question | Whose |
|---|---|
| Which lasting things exist, and which of their fields are in which class | Each system's design document; the rule and the list of kinds are 26's |
| When the player may save; how many slots and their names; what closing the window writes; whether a second save request waits or is refused; what the player is told about a set-aside, a refused or stopped save, or a save from a newer build, and whether a kept copy is offered back; remembering the last good hash instead of reading main again at each write | 27 Save and load (Game flow, rules 18 and 19, already name it) |
| What a rest resets, by kind, region or time, and permanent defeat of creatures | 47 Creature population; 15 Rest shrines only announces the rest |
| What defeat costs | 24 Attrition and supplies (systems index, "Cost of defeat") |
| When a place unloads; who moves a record's `place` when a thing moves between places | Closed by ADR-0008 Decision 9: a place unloads only inside a Loading or at teardown, World structure calling `cell_unloaded` per cell in `LeavePlaceTask` slice 2; a silent free (teardown, or a retry's `begin()` of an unplayed place) tells the store nothing. The owning system calls `set_place` on its writer, for a follower in its answer to `place_change_began` |
| Whether a save may be made while the body is not on still ground | 27, with Party movement's rule that its safe ground is what is saved |
| Compression, a cloud copy, a save shared between platforms | 27 and 44 Store platform integration |
| How large the set-aside may grow before it is trimmed | 27, once real saves exist |

## Alternatives Considered

### Alternative 1: State keyed by node path
- **Description**: Each saved thing is found by its path in the place's scene tree.
- **Pros**: Nothing to write or list; every node has one.
- **Cons**: Measured: renaming two marks lost 2 states, moving three under a group lost 3.
- **Estimated Effort**: Lower than the chosen approach.
- **Rejection Reason**: An ordinary tidy-up in the editor erases a player's progress.

### Alternative 2: State keyed by order in the tree, or by position
- **Description**: The n-th placement of a place, or the placement at a point.
- **Pros**: Nothing to write.
- **Cons**: Measured for order: regrouping gave 9 of 9 objects the wrong state, reversing the
  order 8 of 9, removing one mark 4 of 8. Position was not run: a mark moved 34 m would lose its
  state by construction. Both attach state to the wrong object rather than losing it.
- **Estimated Effort**: Lower.
- **Rejection Reason**: Gives one object's state to another.

### Alternative 3: The engine's own node id
- **Description**: Use the `unique_id` that 4.7.2 writes on every node of a saved scene.
- **Pros**: The engine keeps it across re-saves (measured), with no list to keep.
- **Cons**: Game code cannot read it: no method of `Node` or `SceneState` returns it in 4.7.2. A
  node built again from scratch gets a new one. It is not in the pinned reference.
- **Estimated Effort**: Not possible today.
- **Rejection Reason**: Not reachable, and it would tie saves to an engine detail.

### Alternative 4: Saving whole scenes with `PackedScene`
- **Description**: Pack the live place, or its changed nodes, into a scene file and save that.
- **Pros**: One call; the engine's own format.
- **Cons**: A saved scene carries scripts and resources, so a save could run code. A `.tres` file
  with a script inside ran it on load in the spike; a scene file was not tried, but holds
  embedded scripts in the same text form. A saved copy of a place overrides the edited layout, so
  world edits never reach a player who has a save, which is the opposite of the requirement.
- **Estimated Effort**: Lower to start, much higher to live with.
- **Rejection Reason**: Can run code, and defeats world edits.

### Alternative 5: Custom `Resource` files (`.tres` or `.res` through `ResourceSaver`)
- **Description**: A `SaveGame` resource class with typed fields, saved and loaded by the engine.
- **Pros**: Typed fields, no codec to write, editor support.
- **Cons**: Measured: a `.tres` file with a script inside runs it when loaded. Renaming or moving
  the resource's class script breaks every old save.
- **Estimated Effort**: Lower.
- **Rejection Reason**: A save must never run code.

### Alternative 6: The engine's binary encoding (`var_to_bytes`, objects not allowed)
- **Description**: The same records and header, with the body as `var_to_bytes`.
- **Pros**: Measured for 5,000 objects: 18 to 28 ms to write and 29 to 44 ms to read, against 119
  to 143 and 129 to 158 for JSON through the field table; every type exact with no codec;
  `bytes_to_var` refused an encoded object, even nested.
- **Cons**: A person cannot read or mend the file or paste it into a bug report. The encoding is
  described in the engine's class reference but not in the pinned reference, and whether a later
  engine reads it the same was not measured; a JSON body depends only on JSON. It is one flag away
  from running code (`bytes_to_var_with_objects` and `get_var(true)` ran a script), as JSON is
  (`JSON.to_native(…, true)`), so safety does not decide between them: the allowlist does.
- **Estimated Effort**: Slightly lower than the chosen approach.
- **Rejection Reason**: Close. JSON is chosen because a person can read the file and because it
  does not depend on the engine's version. If save time matters (about 0.12 to 0.16 s per 5,000
  objects here, which an autosave at an area crossing would show), this is the fallback: only the
  body's codec changes, behind the header's `codec`.

### Alternative 7: `JSON.from_native` / `JSON.to_native`
- **Description**: The engine's typed JSON, which keeps types without a field table.
- **Pros**: No codec to write.
- **Cons**: Measured: 1.65 MB and 111 to 166 ms for 5,000 objects, the largest and slowest way
  tried; doubles lost digits; with objects allowed it ran a script.
- **Estimated Effort**: Similar.
- **Rejection Reason**: Worse than the field table on every count.

### Alternative 8: A database (SQLite through an add-on)
- **Description**: Store records in a database file per save.
- **Pros**: Writes that cannot be half done; queries; partial updates.
- **Cons**: Not part of the engine: a native add-on per platform, new code to trust and keep. Not
  readable without a tool. A save is written whole, so the database's strengths go unused.
- **Estimated Effort**: Higher.
- **Rejection Reason**: More to keep for nothing this game needs.

## Consequences

### Positive
- The owner can move, rename, regroup, reorder and add marks, and the engine can re-save a
  layout, without touching anyone's save.
- A mistake that would misattach state (a duplicated mark, a reused or unretired id, a silent
  kind change, an id outside its place) fails the bake by name, and a build that slipped past
  fails the load.
- A kind may change and change back without losing either state.
- A save is plain text a person can open; a damaged one is recognised, the older copy used, and
  the damaged one kept beside it for a bug report. A save from a newer build is never lost.
- A save from the internet cannot run code, and a CI test keeps it so.
- Systems state their saved fields in one table, which is what the systems index's contract asks
  each design document to say; a change to that table cannot reach players without a migration.

### Negative
- Retiring an id is a step a person must take; a mark deleted without it fails the next bake.
- Each system registers every saved field with a class and one of six types, and must split
  lists into records.
- Doubles in the file are base64 text, not readable numbers.
- JSON through a field table is about five times slower to write than the engine's binary form.
- Whole numbers beyond ±2^53 cannot be saved; a counter that could pass it must be split.
- Set-aside entries ride along in every save until their id returns or is retired.
- Every removal, rename or retype of a saved field costs a format step with a test.

### Neutral
- One older copy of each save is kept beside it, doubling the disk used by saves; at most one
  `.damaged` and one copy from a newer build besides.
- The engine's `unique_id` in layouts is left alone: it neither helps nor hurts.

## Risks
- **Renaming onto an existing file may behave differently on Windows.** Mitigation: Verification
  Required 1 and 2 before the first build on the owner's machine. Every rename is checked and a
  failed one stops the write without removing anything a read could use (tested by injection: a
  rename that always fails, fails once at each call, or refuses an existing target).
- **A power cut.** `FileAccess` offers `flush()` and no way to force data to the disk, so a cut
  may lose the newest save, and what it does to the renamed files is not known. Mitigation: the
  older copy is made by rename, so its data was written by an earlier save, not just now;
  Verification Required 3.
- **An engine upgrade changes a reader or adds one that makes objects.** Mitigation: the format
  tests run against committed saves on every upgrade; the barred-reader search is repeated
  (Verification Required 7).
- **The text check of save code is a guard, not a proof.** It reads text and can be fooled by
  code written to fool it. Mitigation: it runs on every change, and review reads `src/persistence/`.
- **A saved string reaches code downstream** (a path handed to `load`, a name to `call`).
  Mitigation: Decision 9's downstream rule; review of every field registered as a string.
- **Two branches with different formats on one machine.** A save from the newer build is kept as
  `.from-format-<N>`, not written over; a second one in the same slot stops the older build's
  writes there until a person deals with it. Mitigation: the write's reason names the file.
- **The set-aside grows without bound.** Mitigation: reported at every load; trimming is 27's.
- **Save time grows with the world.** Mitigation: the codec is the one replaceable part
  (Alternative 6); measured on the reference machine when it is named.
- **A layout's comment lines vanish on an editor save.** Mitigation: the ask of ADR-0001 above.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| systems-index.md, system 26 (provisional until 26 is written and either ratifies Decisions 1 to 6 or lists which assumption in "What this record assumes" it breaks) | "A stable identity for every lasting thing, the rule each system follows to be saved, and three classes of state: permanent, reset on rest, lost on unload" | Decisions 1 to 6 |
| systems-index.md, system 27 (provisional until 27 is written and either ratifies Decisions 7 to 10 or lists which assumption in "What this record assumes" it breaks) | "The versioned save file built on that rule, including saves from older versions of the world" | Decisions 6 to 10 |
| systems-index.md, High-Risk Systems, row 26 | Prove early that identities survive scene edits | The spike's fifteen edits (finding 1) |
| systems-index.md, contract "What is saved" | Every system's document says what it saves and in which class; 26 does not hold other systems' data | Decision 2: each system registers its own fields; the store gives them no meaning |
| party-movement-and-camera.md, rule 23 and its edge case on saving off still ground | The body's place, facing, area and safe ground are saved and are permanent | Kept-for-good fields; `Vector3` and doubles come back exact. Whether a save may be made mid-fall is left to 27 |
| heroes-and-party.md, rule 20 and Edge Cases | The save holds each hero's record and nothing else; final values are rebuilt; only a missing calling or a wrong hero count refuses a build | Heroes are records `game/party/hero/<slot>`; Decision 11 keeps final values out; Decision 10 keeps a table change from making a hero's record unreadable |
| conditions.md, rule 25 | Each hero's conditions are saved with their order; a condition whose kind the data no longer has is dropped and reported, item by item | One record per condition, made with `make()` and ordered by an `order` field, so one unreadable entry is set aside alone and reported, and cannot come back into a list renumbered since (spike, finding 4) |
| creature-behaviour.md, rule 40 | "In this pass nothing is saved"; what a save holds for creatures is for 26 and 47 | The machinery is ready for 47; nothing here decides what a creature saves |
| game-flow.md, rule 18 | Loading is given tasks; a task that fails returns to Title with a message | A read that is refused returns every reason; an empty slot is told apart from a refusal; a build that fails the load's id check fails the same way |
| game-flow.md, rule 19 | Closing the game never waits on a mode | A write cut short leaves the previous save whole (Decision 8; 16 of 16 kills, 48 of 48 stopped writes, 60 of 60 writes with failing renames) |

## Performance Implications
- **CPU**: For 5,000 objects in the agents' container, writing (field table, JSON, checksum,
  file) took 119 to 143 ms and reading took 129 to 158 ms, for a 0.93 MB file. The SHA-256 of a
  1.3 MB body (the `var_to_bytes` one, first form) took 16 to 23 ms; it was not timed alone for
  the JSON body. Reading and checking a 1 KB save took under 0.05 ms. No figure for the owner's
  machine; 0.12 s is a visible hitch if an autosave runs at an area crossing (27's to place).
  Budget (ADR-0013 Decision 6): a save file of at most 2 MB, written in at most 500 ms on the
  reference class, never inside a play frame (behind Loading's notice or the save screen).
  ADR-0020 lets a place hold 256 creature placements (ten times the place the spike was sized
  for) and far more parts and puzzles; whether that fits 2 MB depends on which creature fields
  47 keeps for good. Criterion 15 is therefore measured on a save of the whole kingdom with every
  place at ADR-0020's counts, not on one place.
- **Memory**: The store holds every lasting thing of the whole game as plain data; not measured.
  A file over 64 MiB is refused before it is read. A read holds the old contents, the file, the
  parsed body and the scratch store at once (Decision 12); at the measured 0.93 MB body this is
  small. It is still to be measured on the reference machine with the save sizes.
- **Load Time**: as CPU above, plus reconciliation, which was not timed separately.
- **Network**: Not applicable.

## Migration Plan

No production code exists. The spike is not migrated: its `persistence/` files are rewritten to
production standards when the first story that saves is taken. Order of work:

1. The world-state store with the field table, value checks and the three classes, and its unit
   tests (`tests/unit/persistence/`).
2. The bake check's additions (Decision 4 and the asks of ADR-0001), in ADR-0001's bake tool, the
   manifest's list and present ids, and the check's copy in the loader, with a test that a
   tampered manifest is refused and one that reconciling from manifests matches the layouts.
3. The file: header, checksum, rotation with checked renames, `.damaged` and newer copies,
   reading with fallback, with the file-operations object, the stopped-write and failing-rename
   tests.
4. The CI tests of Decision 9 (save code's calls), Decision 10 (the field-table snapshot) and ask
   5 of ADR-0001 (literal part ids).
5. Format 1 of the real game, with its committed save and frozen fixture world.
6. Verification Required 1 to 3 on Windows, before the owner runs a build that saves.

**Rollback plan**: If JSON proves too slow or too large, change the body's codec to the engine's
binary form (Alternative 6) behind the header's `codec`; ids, classes, reconciliation, rotation
and the allowlist (with `bytes_to_var` added and nothing else) are unchanged. If written ids
prove too costly for the owner to keep, there is no measured alternative that survives edits; the
fallback is to stop editing a place's placements once a build has been given to players.

## Validation Criteria
1. A save loaded after each of these edits gives every surviving object exactly its own fields,
   type and bits included (doubles among them), and attaches nothing to another: a mark moved,
   renamed, moved under another node, reordered, the layout saved by the engine, the place baked
   again. Any field differing in type or in one bit fails it.
2. A save loaded after a mark is added gives that object no state; after a mark is removed and its
   id retired, the report names the dropped record.
3. The bake fails, naming the id, on each of: a duplicated mark, a removed mark or part whose id
   is still live, a retired id used again, a kind changed without the list, an id outside its
   place, an id with `#`. The load refuses a build in which any of these was let through, and a
   tampered manifest.
4. Over 200 things made while playing across 50 saves and loads with rests between, no id is
   repeated; a maker whose record is set aside while its made things are loaded gives a next id
   that is not in use; an id removed with `remove()` is not handed out again; a made thing whose
   kind is also placed loads. A list of entries with one unreadable entry, then shrunk and grown,
   keeps that entry aside and out of the list.
5. A kind changed, the new object given state, saved, loaded, the kind changed back and saved and
   loaded again: each state ends with its own kind and none is lost or reported missing.
6. A write stopped after each of its steps, from each starting state of Decision 8's table, with
   and without a refusing rename, and a write whose rename always fails or fails at each single
   call: a good main or `.bak` always remains and the newest good save loads. Each row of the
   table gives the stated read and leaves the stated files; a save from a newer build is kept byte
   for byte and never written over.
7. NaN, both infinities, 2^53 + 1, -(2^53 + 1), the most negative and the largest 64-bit int, and
   a value of the wrong type are refused by `set_field`, by name;
   a non-finite value forced into the store stops the save, by name.
8. Every committed old-format save migrates, loads into its frozen fixture world with every field
   as expected, and saves and reads back the same. The CI test fails on any difference between the
   live field table and the current snapshot.
9. A save crafted to hold an encoded object in each form of the spike's finding 11 loads no object
   and runs nothing; the record holding it is set aside. The CI test fails on any barred call in
   `src/persistence/`.
10. A save made in a world that has an id, loaded into one that lacks it, saved there, and loaded
    back into one that has it, returns that object's state.
11. Reconciling from the manifests alone gives the same result as from the layouts, for every
    edit of criterion 1 and 2, and for a place not loaded.
12. A save from a newer format whose codec and checksum this build cannot check is "newer" and
    kept, never damaged; a main that cannot be opened stops the write with nothing moved.
13. A place renamed, and an id renamed by hand, each with its step: every record comes home field
    for field. Lost-on-unload state stays while any cell of its place is loaded. `cell_loaded`
    of a cell already counted changes nothing and logs no fault: one `cell_unloaded` then still
    unloads a one-cell place.
14. Decision 12: a good read fills the same object, and its content equals a read into a fresh
    store; every failure path, a refusal after reconciliation included, leaves the store's
    canonical dump unchanged, and a read that fills as it goes fails this criterion; `clear()`
    empties the same object and emits `loaded` once with an empty report, a good read once, a
    failed read never; the master seed's ends (0 and 2^53 - 1) round-trip and -1 and 2^53
    are refused; 9007199254740991 written, read and written again is byte-identical; two writes
    of an unchanged store are byte-identical. A field made required, or a range narrowed, with
    no step fails the field-table check. A writer's `set_field`, `remove` or `set_place` naming
    a kind not registered through it, or another kind than an existing record's, and a call to
    the store through a writer made by a second store are refused. Allowed on an id with no
    record: `remove(id, kind)` (the item stays gone after a save and a load) and
    `set_place(id, kind, place)` (the record is made in that place). Byte identity is claimed for the seed and for unchanged stores, not for a set-aside
    entry's text (Decision 2).
15. ADR-0013 Decision 6: a real region's save is at most 2 MB and is written in at most 500 ms
    on the reference class, and no write runs inside a play frame. Not yet measured; the first
    story that saves measures it, with every place at ADR-0020's counts (Performance).
16. ADR-0020 (2026-12-14): a save made with creatures in each tier, loaded, holds no tier, piece
    or run-time number, and every creature's tier after the first recompute equals the tier a
    fresh arrival with the same saved state gives; a Dormant creature's kept fields are in the
    save. A puzzle's variables and a part's pose come back after a save, a re-bake that keeps
    their ids, and a load; a pose name the new bake lacks rests the part at `rest` with one
    report line.

Measurements, not tests: the kill run (16 kills while writing; every kill left a loadable slot in
the spike); and Validation Criterion 6 repeated on Windows, once a Windows machine is available.

## Related
- `docs/architecture/adr-0001-how-places-are-made.md`: this record depends on it, takes its ids
  and parts, and asks eleven changes of it, all met ("What this record asks of ADR-0001")
- `docs/architecture/adr-0002-rendering-path.md`: unrelated in substance; the model for how this
  record is written
- `prototypes/save-identity-spike/README.md`: findings 1 to 14, and what it did not answer
- `design/gdd/systems-index.md`: systems 26, 27, 15, 47; High-Risk Systems; contracts "What is
  saved" and "Creature population"
- `design/gdd/game-flow.md`, rules 18 and 19; `design/gdd/heroes-and-party.md`, rule 20;
  `design/gdd/party-movement-and-camera.md`, rule 23; `design/gdd/conditions.md`, rule 25;
  `design/gdd/creature-behaviour.md`, rule 40
- `prototypes/look-test-room/README.md`, findings 28 and 29; `layouts/gorge.tscn`
- ADR-0013 Decision 6: budgets set by it (the save's size and time); related, not a dependency
- ADR-0008 (Decisions 6, 9, 11), ADR-0018 (Decisions 9, 12 and its amendment of 2026-12-14) and
  ADR-0020 (Decisions 5 to 7, 9): read against this record on 2026-12-14 (Review record)

## Review record

The technical director's review of the first form (2026-12-12): CONCERNS, seven blocking and ten
advisory findings. Each is answered here. "Measured" means a check in the spike now runs it.

| Finding | Answer | Where | Measured |
|---|---|---|---|
| B1. One id can hold a live and a set-aside record; the set-aside one was dropped silently, and the new object could not take state | Set-aside keyed by (id, kind); a live record and set-aside entries may share an id; an entry is restored only when no live record holds the id; both are reported | Decision 6; Guidelines; Validation Criterion 5 | Yes: chest to barrel to chest to barrel, each state kept (spike, finding 4) |
| B2. A maker's count restarts while its made things are loaded; made-ness was told by kind | `make()` raises `n` past any id in use; made-ness by `#` in the id | Decisions 1 and 5; Validation Criterion 4 | Yes: maker set aside, next drop `#drop#3`, 0 collisions; a made creature and a made chest load (finding 4) |
| B3. Parts and the id's place | Parts listed and counted as present, literal ids; every id starts with its place; place is an id's first segment; unloading by the record's place, exact match | Asks of ADR-0001 (rows 3 to 5); Decisions 1, 3, 4 | Yes: part present, part state restored, bad prefix and `#` fail, `gorge` against `gorge_lower` (finding 4). The literal-id check of a script is not run |
| B4. NaN, infinities and large ints written anyway; doubles not exact | Six types; values checked at `set_field`; doubles written as base64 of their 8 bytes; the save refuses a bad value by name | Decision 2; Validation Criteria 1 and 7 | Yes: 10 of 10 refused; 0 of 5,005 doubles differ; the edit tests now include doubles (finding 7) |
| B5. Barred list incomplete, stated three ways, a denylist over no folder; `get_var(true)` claimed and not tested | One allowlist for `src/persistence/` with a CI text check; the reader search done on the class reference; every listed reader run | Decision 9 (the only list); Guidelines refer to it | Yes: 15 readers run, `get_var(true)` among them; `Marshalls.base64_to_variant(…, true)` and `ConfigFile.parse` ran a script as the reviewer found; `dict_to_inst` and `decode_var(…, true)` found besides; the check caught 11 of 11 samples (findings 11, 12) |
| B6. The older copy made by copying; a damaged main could replace a good `.bak`; outcomes not tabled | Rotation by rename, only from a good main; the read table; the remove-then-rename fallback can only remove a file that is not the newest good save | Decision 8 | Yes: 36 mixes of main, `.bak` and `.tmp`; 48 stopped writes; refusing rename injected (finding 8). The kill run is kept as a measurement |
| B7. No rule for field-table changes; the migration read the live table | One rule per change; steps carry frozen tables; a committed snapshot and a CI test | Decision 10 | Yes: the snapshot check, a 5-change example and an example step; the format-1 step now carries its own table (finding 9) |
| A1. "Two additions" against a four-row table; 1.3 MB next to JSON figures; two items missing from Not measured | Counts corrected (seven asks); performance says which body; both items added | ADR Dependencies, Related, Performance, Last Verified | Not applicable |
| A2. Unloading by place does not fit moved or party-made things | A record carries the place it is in; unload uses it | Decisions 1 and 3; Not decided here | Yes (finding 4) |
| A3. Rest made global; set-aside rest fields outlive rests | `rest(kinds)` called by the owner; a restored record loses its reset-on-rest fields | Decision 3 | Yes (finding 6) |
| A4. Missing operations, no list type, global singletons | Remove, clear, list by kind and place, a loaded signal; lists as records; store and file operations injected | Key Interfaces; Decision 2 | The injected file operations: yes. Lists as records: not run |
| A5. Validation Criteria not deterministic | Stopped-write test replaces the kill run as the criterion; frozen fixture world; Windows marked as a measurement; the untestable double rule removed | Validation Criteria | Yes, for the stopped writes |
| A6. The reason for JSON overstated; no size cap | Reason restated (readable, independent of engine version; safety decided by the allowlist); 64 MiB cap; the autosave hitch noted for 27 | Alternative 6; Decision 7; Performance | Cap: yes (finding 8) |
| A7. Concurrency and slot names | One write at a time; the body built in one pass from the store at the moment of saving; slot names restricted | Decision 7 | Slot names: yes. Concurrency: not run |
| A8. GDD rows missing; 26 and 27 rows quote the index | Conditions rule 25 and creature-behaviour rule 40 added; 26 and 27 rows marked provisional | GDD Requirements Addressed | Not applicable |
| A9. The load-time check: what the player sees, and a test | Loading's failure path (Game flow, rule 18); a CI test of a tampered manifest | Decision 4; Migration Plan step 2; Validation Criterion 3 | The spike's load refusals: yes. A manifest file: not run (the spike has no manifest) |
| A10. Header types; unknown codec | Exact types required; unknown codec refused | Decision 7 | Yes (finding 8) |

The technical director's second review (2026-12-12): CONCERNS, four new blocking and eight
advisory findings; B1, B2, B4 and B5 settled, B3, B6 and B7 partly (67 checks in `--run all`,
2 in `--run kill`, all passing).

| Finding | Answer | Where | Measured |
|---|---|---|---|
| N1. A rename failing twice at step 2 let step 3 delete the good main | Every rename is checked; a failed one stops the write and nothing a read could use is removed; the refusing-target fallback moves the older `.bak` to `.bak.old` and puts it back on failure; step 3 runs only when no main is there | Decision 8; Guidelines; Risks; Validation Criterion 6 | Yes: a rename that always fails, or fails at call 1, 2, 3 or 4, from six starting states, with and without a refusing target: 60 of 60, a good main or `.bak` always left and the same save loading (finding 8). Two failures at chosen calls are not injected |
| N2. A save from a newer build counted as damaged and was overwritten | A fourth state, "newer". A read gives "newer" and does not fall back to `.bak`; the next write keeps it as `<slot>.save.from-format-<N>`, byte for byte, and writes its own; a second such copy is not replaced (the write refuses). Chosen over a refused write so the older build can still save, and over a save beside it so the newer build never finds its main replaced by older progress. A damaged main is kept as `.damaged` | Decision 8 (table rows "damaged" and "newer"); Risks; Not decided here (what the player sees: 27) | Yes: three "newer" rows of the rotation table and the `.damaged` rows checked byte for byte; a second newer save refused; a newer main put back when the last rename fails (finding 8) |
| N3. The snapshot rule let additions skip the snapshot | CI fails on any difference; an addition is written into the snapshot in the same commit; anything else needs a format, a step and a snapshot | Decision 10; Guidelines; Validation Criterion 8 | Yes: the spike's check already failed on additions; its snapshot was regenerated in the same change that altered the table (finding 9) |
| N4. The asks missed a part's kind and the present ids in the manifest | Asks 4 (`part(id, kind, shades)`, mover and baked renamed "style") and 7 (the manifest holds the list and the present ids with kinds); the load reconciles from manifests alone. The asks table rewritten so each row is one change at a named place in ADR-0001 | Asks of ADR-0001; Decisions 4 and 6; Validation Criterion 11 | Yes: manifests written to JSON, read back and used alone gave the same result as the layouts in 12 of 12 cases, and restored a door of a place not loaded (finding 4). A real bake's manifest: not run |
| B3, finishing | Part kinds (ask 4), present ids in the manifest (ask 7), literal part ids checked by CI (ask 5), ids written by `apply_marks` and the marking key (ask 8) | Asks of ADR-0001 | The literal-id text check on samples: 5 of 5 (finding 12). Not run on place scripts, none exist |
| B6, finishing | N1 and N2 above | Decision 8 | As N1 and N2 |
| B7, finishing | N3 above | Decision 10 | As N3 |
| A1. The most negative int passed the 2^53 check | "Refused when below -2^53 or above 2^53", tested by two comparisons, never `absi` | Decision 2; Validation Criterion 7 | Yes: the most negative and the largest 64-bit int now refused, 12 of 12 (finding 7). It was a real bug in the spike, fixed |
| A2. Gaps in the CI text check | Comments stripped only outside strings; any capitalised class checked; `call_deferred`, `set_indexed`, `get_indexed`, `Callable(`, `.script`, `set_meta` denied; other instance calls reviewed by hand | Decision 9 | Yes: 20 of 20 samples caught, the reviewer's `"%s#%s"` line and `OS.execute` among them; 0 of 2 clean lines flagged (finding 12) |
| A3. A removed made id could be handed out again | Makers' counts move to the store's own table, never reset or set aside | Decisions 3 and 5; Guidelines | Yes: a drop removed, a rest, the maker set aside: next id `#drop#3`, not `#drop#2`; the shaman's next drop is now `#drop#4` (finding 4) |
| A4. The literal-part-id rule had no check; `apply_marks` writes ids | Asks 5 and 8 | Asks of ADR-0001 | As B3 |
| A5. Lists as records could bring a stale entry back | List entries made with `make()` and ordered by an `order` field | Decision 2; Guidelines; GDD row for conditions | Yes: one bad entry set aside alone; after the list shrank and grew it stayed aside and out of the list (finding 4) |
| A6. A newer set-aside of the same (id, kind) replaces the older | Said so, with its report line | Decision 6 | The spike's behaviour, unchanged; reported as "superseded" |
| A7. Vector3 not quite exact | "Exact except the sign of zero" | Decision 2 | Yes: 5,002 vectors, 0 differ in value, 1 in the sign of a zero (finding 7) |
| A8. Each write reads main again | Noted for 27: remember the hash of the last good read or write | Decision 8; Not decided here | Not applicable |
| Doubles | Kept as base64. The cause named: Godot's decimal reader. Verification Required 7 now asks on each upgrade whether it rounds correctly. A Guideline in Decision 2: a field meant to be mended by hand is better an int | Decision 2; Engine Compatibility | Yes, reproduced: `"%.25f" % x` then `String.to_float` for `x = i/3`, i = 1..5000, off in **507** of 5,000; `String.num_scientific` then `to_float`, 228. Command: `godot --headless --path prototypes/save-identity-spike -- --run formats` (finding 7) |

The technical director's third review (2026-12-12): CONCERNS, two blocking and five advisory
findings; N1, N3, N4, B3, B7 and the most-negative-int fix closed, N2 and B6 partly (74 checks in `--run all`, 2 in `--run kill`, all passing).

| Finding | Answer | Where | Measured |
|---|---|---|---|
| B-1. A newer save with a changed codec was called damaged | "Newer" is decided from `magic` and `format` alone, checked first; those two fields are kept by every future format | Decisions 7 and 8; Validation Criterion 12 | Yes: a format-3 save with codec `other`, a wrong checksum and an extra header field reads "newer", is kept byte for byte as `.from-format-3`, and no `.damaged` is made (finding 8) |
| B-2. Assumptions of systems 3, 26 and 27 unstated | New subsection "What this record assumes of systems 3, 26 and 27", from the review's table; GDD rows 26 and 27 reworded | Decision; GDD Requirements Addressed | Not applicable, except the two below |
| B-2 (1). Unload by place while ADR-0001 loads by cell | Decided: the unit is the place; the store is told of each cell and clears when a place's last cell unloads. Why: the things holding this class cross cell lines, and cells are cut for light and memory, not play | Decision 3; Key Interfaces; assumptions table | Yes: three cells unloaded one by one, state kept after two and cleared after the third (finding 6) |
| B-2 (2). No row for renaming or splitting a place | Rows for a place renamed or merged, a place split, and an id renamed by hand; ask 3 extended, ask 10 added | Decision 10; asks 3 and 10 | Yes: without the step 9 of 11 records set aside; with it 11 of 11 home, a made drop and the maker's count included (finding 9) |
| A1. A main that cannot be opened was called damaged | A fifth state, "unreadable": the write stops and moves nothing; a read reports it and goes on to `.bak` | Decision 8 and its table | Yes: injected; main and `.bak` unchanged, no `.damaged` (finding 8) |
| A2. Text and code differed on when `.bak.old` is used | Text now says "if it fails while a `.bak` exists", as the code does | Decision 8 | Not applicable |
| A3. Putting a newer save back can fail | The stop names the `.from-format-<N>` file; a read finding no main and such a file gives "newer" before `.bak` | Decision 8 | Yes: the last rename and the put-back both failed; the read gave "newer" (finding 8) |
| A4. A stale `.bak.old` removed unread | The read tries `.bak.old` after `.bak`; the write removes it only while main is good | Decision 8 | Yes: damaged main, no `.bak`, good `.bak.old`: loaded from it (finding 8) |
| A5. No row for an id changed by hand | Added, with ask 10 | Decision 10; asks | Yes, as B-2 (2) |

Amended 2026-12-12 for three asks of the architecture document (`docs/architecture/architecture.md`,
§ 14.1). Not a review; recorded here so the history is in one place.

| Ask | Answer | Where | Measured |
|---|---|---|---|
| 1. `SaveFile.read` fills the store it is given, in place | It reads into a scratch store and moves the contents in at the end; on every failure path the given store is left as it was. New game clears in place | Decision 12; Key Interfaces; Guidelines | Yes, after the amendment (finding 14): same object, content equal to the old read's new store; 13 failure cases leave the store's canonical dump identical; `clear()` empties the same object |
| 2. The master seed `game/chance/master_seed`, int in [0, 2^53) | The kept field `master_seed` of record `game/chance`, registered with the range [0, 2^53 - 1] (Decision 2's int rule alone would take -1 and 2^53); written at new game, read at load before any stream is drawn; a save without it, or with it out of range, is refused | Decisions 1, 2 and 12; Guidelines | Yes: 0, 1 and 2^53 - 1 round-trip exactly; 2^53 and -1 refused; a save without a seed or with one out of range refused, store untouched (finding 14) |
| 3. The collect step and write-through | `write` assumes a whole store; the collect order is 27's. Decision 1 assumed the store was always current and is corrected | Decisions 1, 7 and 12; assumptions table (27, 26) | Partly: `write` reads only the store (two writes of an unchanged store are byte-identical, store unchanged). The collect step itself is 27's and not run |

The checks above were added after the amendment: 79 in `--run all`, 2 in `--run kill`, all
passing.

The technical director's confirming look after Decision 12 (2026-12-12): CONCERNS, one blocking
and four advisory findings (81 checks in `--run all`, 2 in `--run kill`,
all passing).

| Finding | Answer | Where | Measured |
|---|---|---|---|
| C-1. A required field against "a field added needs no step" | A row for a required field added or made required (a step writes its value, and says how); the type row now covers ranges and never removes a required field's value; ranges and required fields are in the field table and its snapshot; `master_seed` needs no step since no build has shipped | Decision 10; Decision 12 | Yes: a field made required, and a range narrowed, each with no step, fail the table check. Found on the way: the spike's table check compared only class and type, so a range change passed unseen; fixed |
| C-2. The store left as it was is not the game left as it was | This record promises only the store; Loading collects before it unloads, or a failed read goes to Loading's failure path and never back into play, and the choice is 27's with Game flow rule 18 | Decision 12; assumptions table, row 27 | Not applicable |
| C-3. No Validation Criterion for Decision 12 | Criterion 14 with the five parts and the table check; a mutation check; the misnamed case renamed to what it tests | Validation Criteria; Decision 12 | Yes: the mutant read fails on exactly the two cases refused after reconciliation. A body whose last record has an unknown kind or an out-of-range value is not a failure (the record is set aside), so it cannot serve as a part-way case |
| C-4. Peak memory of a read | The reviewer's sentence, with "still to be measured on the reference machine" | Performance | No |
| C-5. The scratch store's registrations | The scratch store gets the same registrations and required fields; in production the table is per instance | Decision 12 | The spike copies the required fields; its field table is a constant |

The technical director's last look after C-1 to C-5 (2026-12-12): READY, fit to stay Proposed.
All five findings closed, checked in this record's text and the spike's code. Its two advisory
notes (a step's conversion rule per field, never clamping by default; a seed made without the
header) are in Decision 10.

Ask 4 of the architecture document (2026-12-12, after its second review): Decision 1 and
Decision 12 now say the collect step also runs before a place unloads. No decision changed;
the spike was not run again for a change of words.

Amended 2026-12-13 for the asks of ADR-0005 and ADR-0008. Not a review.

| Ask | Answer | Where | Measured |
|---|---|---|---|
| ADR-0005: whole numbers survive a save, a load and a save | A whole JSON number within plus or minus 2^53 is read as an `int` and written as one; by value, since the parser cannot see the text | Decision 2; Validation Criterion 14 | The engine's side by a probe (Last Verified); the rule not run |
| ADR-0005: `clear()` emits `loaded` | Sound: an empty store gives every holder its defaults, as a load gives its state. One `loaded` per `clear()` or good read; none for a failed read | Decision 12; Key Interfaces; Validation Criterion 14 | Not run |
| ADR-0005: a per-owner field writer from `register` | `register` returns a `FieldWriter`; every write moves onto it and refuses kinds not registered through it | Decision 2; Key Interfaces; Validation Criterion 14 | Not run |
| ADR-0008: places | The open item closed by its Decision 9; a repeated `cell_loaded` does nothing; `game/world` named | Decision 1; Key Interfaces; Not decided here; Validation Criterion 13 | Not run |

The technical director's diff check of that amendment (2026-12-13): CONCERNS, three blocking and
five advisory findings, all taken as written.

| Finding | Answer | Where |
|---|---|---|
| 3a. Nobody could write the master seed | App registers `chance` first at Boot, with `require`; its writer goes only to the new-game task, which "Try again" also uses | Decision 12; Key Interfaces |
| 3b. `make` had two kinds to check | Only the made record's kind; the maker's kind keys the count (corrected 2026-12-14: the count is keyed by maker id alone, Decision 5) | Key Interfaces |
| 3c. Id-only calls and a named kind could not be checked | The stored kind is checked; a mismatch or a missing record is refused; `game/world.place` set with `set_field`; `clear()` stays on the store | Key Interfaces; Validation Criterion 14 |
| 3d, 3e. Forged writers; `write_to` | The store refuses writers it did not make; `write_to(store)` reads only | Key Interfaces; Validation Criterion 14 |
| 1a to 1c, 2, 4. Wording | A JSON-number type says how it takes an `int`; `set_field` never converts; set-aside text not byte-identical; no draws on `loaded`; the scratch store emits nothing; cell counts emptied; silent frees tell the store nothing | Decisions 2 and 12; Not decided here |
| CL-1 (closing look). Refusing an id with no record forbade removing or moving a thing never written to | `remove(id, kind)` and `set_place(id, kind, place)`; on no record they make the removal mark or the record of that kind; `clear_field` then does nothing; a wrong kind is refused | Key Interfaces; Validation Criterion 14 |

2026-12-13: budget taken from ADR-0013: 2 MB, written in 500 ms on the reference class, never in a play frame (Performance Implications; Validation Criterion 15; Related).

2026-12-13: amended after the architecture review (stage B1 finding 3: `loaded` is a row of ADR-0006's catalogue; stage B3 finding 4: the JSON probe is kept in the repository).

The technical director's review of 2026-12-14, against the records accepted since the last
revision (ADR-0001 and ADR-0020 on 2026-12-14; ADR-0008, ADR-0010 and ADR-0018 with their
amendments of 2026-12-14) and the control manifest 2026-12-14.1: sound, with six amendments, made
here the same day. The spike was run again unchanged: 81 checks in `--run all`, all passing.

| # | Finding | Amendment | Where |
|---|---|---|---|
| R1 | ADR-0001 is Accepted and met the ten asks; this record still called it Proposed and a gate on acceptance | Depends On rewritten; the built id check named (story 005, `tools/ci/part_id_check.sh`) | ADR Dependencies |
| R2 | ADR-0001's amendment (b) adds puzzles whose variables are kept state (story 055), declared by a name that is not a listed id, so every load would set their records aside | A puzzle is a lasting thing with a placed id, kind `puzzle`, listed and counted present; ask 11 of ADR-0001, met the same day by its amendment 2026-12-14 (c) | Decision 4; asks, row 11; Status |
| R3 | Poses and puzzle values are saved names; a later bake may remove one | Looked up in the part's poses or the puzzle's states; a missing name is the owner's rule with a report line | Decision 9; Validation 16 |
| R4 | ADR-0020: does a save hold a creature's tier? It must not, and nothing said so | Decision 11 lists the tier, piece, index, wake requests, timers, gate count, rows, routes and path entries as never saved, worked out again after load; no run-time number (`BearerId`, RIDs) is saved or a key | Decision 11; Validation 16 |
| R5 | ADR-0020's Dormant creatures have no body in the `MoverRegistry`; a collect that read bodies would miss them. "Record" means two things | The collect covers every creature whatever its tier, from its owner's state; a module's own record is not a store record | Decision 12 |
| R6 | ADR-0008 Decision 11 refuses a bad manifest at Boot; ADR-0020 raises a place to 256 creatures | A refused manifest's place is set aside, never dropped; whole-place loading and streaming stated; the save budget measured with every place at ADR-0020's counts | Assumptions table; Performance; Validation 15 |

Not changed, checked: `PlacementInfo` (this record never named `Placement`); the manifest's
`id_list` and `ids_present` (built in `src/world/place_data/place_manifest.gd` as ADR-0001 says);
ADR-0010's Movement fields through the `FieldWriter`; ADR-0018 Decision 9's building step reading
the store; ADR-0008's `LeavePlaceTask` order (collect, `area_left`, free, `cell_unloaded`).

2026-12-14: accepted on the owner's standing approval (quoted under Status).

## Revision (2026-12-14)

Owed listings written into Key Interfaces by the technical director from the lead's rulings; the
decisions are unchanged.

- `WorldState.is_removed(id: String) -> bool`, a read for any holder. World-state story 005 (ruled
  at its default; world-state EPIC lead rulings), story 005 lead ruling 3.
- `FieldWriter` reaches its store through `weakref(store)` and calls the store's own entry; a
  writer whose store is gone logs one fault and refuses. World-state story 001 lead ruling 1.
- `register`'s `state_class` typed `int` (a `StateClass` value), a value outside the three refused
  with one fault; `StateClass` described as the script with the unnamed enum. Story 001 lead
  ruling 2.
- The reads `field_table`, `required_fields`, `is_owned_by`, `record`, `report`, each answering a
  copy. Story 001 lead ruling 3.
- `clear_field`, `remove`, `set_place` and `rest` return `bool` (done or refused); `set_place`
  refuses a place that cannot be named (`&""`, `game`, `/` or `#` in it) and an id already placed;
  removal marks show in `ids_by_kind`, never in `ids_in_place`. Story 005 lead rulings 1 to 3 and
  its default for `set_place` on a placed id; story 004's reads listed with them.
- The makers' counts are keyed by maker id alone, as Decision 5 says; Key Interfaces' "`maker_kind`
  only keys the count" is withdrawn, and the review record's finding 3b notes it. Story 005 lead
  ruling 5.

