<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0005 probes (state and dependency injection)

Record: `docs/architecture/adr-0005-state-and-dependency-injection.md`, "Last Verified" (P1 to P8 and
the review's probe). Run `godot --headless --path prototypes/adr-probes/adr-0005 --import` once, then
`timeout 60 godot --headless --path prototypes/adr-probes/adr-0005 -s <file>`. P7 and P8 use a main
scene and `--fixed-fps 60`: `... --fixed-fps 60 p7_app.tscn`.
The small `.gd` files without a `p` prefix (`base_sink`, `real_sink`, `fake_sink`, `scene_root`, ...) are fixtures the probes load.

| File | What it asks | Command | Result the record cites |
|---|---|---|---|
| `p1_abstract.gd` | `@abstract` bases: faked sinks, missing override, `load().new()` of an abstract script | `-s p1_abstract.gd` | "`load("base.gd").new()` makes an abstract instance with no error" |
| `p1_call_abstract.gd`, `p1_static_new.gd` | Calling an abstract method; `Base.new()` in code | `--check-only -s <file>` | "`Base.new()` in code: parse error" |
| `p2_nodes.gd` | A `Node` with `_init(p)` in code and in a packed scene; `setup` before and after `add_child` | `-s p2_nodes.gd` | "in a packed scene `instantiate()` errors and returns a plain `Node` without the script" |
| `p2b_nested.gd` | Reaching nested pieces of an instantiated scene before `add_child`; order of `setup` and `_ready` | `-s p2b_nested.gd` | "`%Inner` is not reachable from the outer root; the sub-scene's root reaches it" |
| `p3_refill.gd` | Refill in place against replacing a store held by a holder | `-s p3_refill.gd` | "In place: same instance, new values seen, connection kept" |
| `p4_teardown.gd` | Which reference shapes leak until `teardown`; orphan counts | `-s p4_teardown.gd` | "A leak until `teardown`: `method.bind(self)`, a lambda using members, a `var` back" |
| `p5_static.gd` + `spine_grep.sh` | `static var` and `const` containers; the ban check on `grep_samples/` and `grep_ok/` | `-s p5_static.gd`; `bash spine_grep.sh grep_samples` and `grep_ok` | "found all 26 planted lines and nothing in a clean tree" |
| `p6_rng.gd` | `int` wrap, FNV-1a 64, `RandomNumberGenerator` seed and state | `-s p6_rng.gd` | "`seed` reads back exactly ...; a restored `state` repeats the sequence" |
| `p7_app.gd`, `p7_app.tscn` | `quit()` in `_process`: what runs after | main scene `p7_app.tscn`, `--fixed-fps 60` | "After `quit()` in `_process` the frame finishes" |
| `p8_app.gd`, `p8_app.tscn`, `p8_child.gd` | `_exit_tree` order at quit; `teardown` before `quit()` | main scene `p8_app.tscn`, `--fixed-fps 60`, argument picks the way | "children get `_exit_tree` last first, still in the tree; then `App._exit_tree`" |
| `review/p.gd` | The review's probe: `float(2^32 - 1) / 4294967296.0`, `randi() / 4294967296`, JSON of 2^53 - 1 | `--path .../adr-0005/review -s p.gd` | "0.99999999976716936, below 1"; "`9007199254740991.0`, which does not come back equal" |

**Run from this copy:** `p1_abstract` (incomplete subclass fails to load, "P1 done"), `p2_nodes`,
`p3_refill` (a=1 heard=[2] connections=1; replaced: new store 0 connections), `p4_teardown`,
`p6_rng`, `p5_static` (read-only dictionary error as cited), `spine_grep.sh` (26 lines on
`grep_samples`, nothing and exit 0 on `grep_ok`), `review/p.gd` (division gives 0; float stringify
`...991.0` and `int==s false`). All matched. `p7_app.tscn` (quit at frame 3, `_exit_tree` still in tree, then PREDELETE) and `p8_app.tscn` with `-- exit_tree` (children out of the tree in `App._exit_tree`, `get_tree()` null) and `-- before_quit` (teardown with children in the tree) also ran and matched.

## Not kept

`.godot/`, `*.uid`, all `*.log` (output of earlier runs), `grep.log`, and `gen_sub.tscn`, which `p2b_nested.gd` writes at run time (`res://gen_sub.tscn`).

## Paths to fix before re-running

None. `grep_samples/` and `grep_ok/` hold deliberate rule violations for the ban check; they are test data, not code to use.
