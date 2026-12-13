<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0003 probes (what a save can identify)

Record: `docs/architecture/adr-0003-what-a-save-can-identify.md`, "Last Verified", the 2026-12-13
entry: a probe outside the repository for JSON number round trips. (The save spike itself is kept in
`prototypes/save-identity-spike/`, not here.) The record names no probe numbers.

| File | What it asks | Command | Result the record cites |
|---|---|---|---|
| `probe.gd` | How `JSON.stringify` writes the int 9007199254740991 and the float, with and without `full_precision`; how `parse_string` and `parse` read it back and `1`, `1.0`, `1e0` | `timeout 60 godot --headless --path prototypes/adr-probes/adr-0003 -s probe.gd` | "writes the int ... as `9007199254740991`", "the float as `9007199254740991.0` (with it, `9.007199254740991e+15`)"; "give a float, whose `int()` is exact" |
| `probe2.gd` | The same value compared as int, float and parsed float; `int()` of the parsed float | `... -s probe2.gd` | the same entry |

**Run from this copy:** both. `probe.gd` printed the stringify forms, `parse_string` float
`9007199254740991.0` with `int()` equal, and `1.0`/`1e3` as floats; `probe2.gd` printed `f==i true`,
`p==f true`. Matched.

## Not kept

`.godot/`. Nothing is generated.

## Paths to fix before re-running

None.
