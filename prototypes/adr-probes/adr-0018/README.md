<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0018 probe (the play modules' contracts)

Record: `docs/architecture/adr-0018-the-play-modules-contracts.md`, "Last Verified". Godot 4.7.2,
Linux, headless. The scripts name each other by `class_name`, so the project needs its class
cache first. Copy the folder somewhere outside the repository (so no `.godot/` lands in it), then:
`timeout 120 godot --headless --path <copy> --import` once, and
`timeout 60 godot --headless --path <copy> -s p1.gd`. Re-run from the archived copy on 2026-12-13:
the output matched `p1.log` (the error's line number is one higher because of the header line).

| File | What it is |
|---|---|
| `p1.gd` | The probe: calls a real class and a fake through a variable typed on an abstract base |
| `party_stats.gd` | The abstract base with typed-array, typed-dictionary and default-argument methods |
| `real_party.gd`, `fake_party.gd` | The two overrides |
| `modifier_change.gd`, `change_answer.gd` | The record handed in and the caller-owned answer record |
| `p1.log` | The kept output |

What it showed (P1 in the record): both overrides fill the caller's answer record; a
`Dictionary[StringName, float]` parameter passes through an abstract method; a default argument on
an abstract method reaches both overrides; an untyped `Array` passed where
`Array[ModifierChange]` is declared is a run-time script error, so callers build typed arrays.
The log ends with that script error on purpose.

The class-reference check the record mentions came from `godot --doctool`; that folder is not
kept.

## `p2/`: does a warning catch an untyped array before play? (P2 in the record)

A second small project with its own `project.godot`, where `untyped_declaration` is set to
Error; `p2/all_warnings/` is the same with every `unsafe_*` warning at Error too. Its own
`README.md` has the table of results. Run it the same way (copy out, `--import` once, then
`-s <t>.gd`). Re-run from the archived copy on 2026-12-13: `t1` is refused at parse, `t2` prints
the run-time script error and then does not quit by itself (the `timeout` ends it), `t3` and
`t4` print `ok true`. Line numbers in the kept logs are one lower than in the archived scripts
because of the header line.
