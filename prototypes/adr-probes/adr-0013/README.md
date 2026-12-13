<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0013 probes (performance budgets and the reference machine)

Record: `docs/architecture/adr-0013-performance-budgets-and-the-reference-machine.md`, "Last Verified"
(P1 and P2; the class-reference row is from `godot --doctool`, no script). Headless only:
`timeout 60 godot --headless --path prototypes/adr-probes/adr-0013 -s <file>`.

| File | What it asks | Command | Result the record cites |
|---|---|---|---|
| `p1.gd` | What the machine and engine report headless (processor, memory, adapter, rendering method, screen, executable path); the cost of `Time.get_ticks_usec()` and of timing 30 steps a frame | `-s p1.gd` | "Processor 'Intel(R) Xeon(R) Processor @ 2.30GHz', 4 cores"; adapter empty, screen (0, 0), refresh -1, method `forward_plus`; "`Time.get_ticks_usec()` about 48 ns a call (47.5 to 48.8); timing 30 steps a frame about 3.1 us (3.06 to 3.18)" |
| `p2.gd` | `Time.get_ticks_usec()` in the first script's `_init`: does it count from engine start | `-s p2.gd` | "77,769 and 84,218 us" |
| `p3/` (P3) | A debug and a release export of a small project: static memory, the custom `benchmark` feature, and the exported build restarting itself with `--fixed-fps 60` | needs export templates: `godot --headless --path p3 --export-debug dbg ../out/dbg/g.x86_64` (and `--export-release rel`), run each binary | "23.7 MB debug, 0 release"; `has_feature("benchmark")` true on the preset that carries it; the child at `--fixed-fps 60` got 600 frames of 1/60 and one physics tick each (`p3/results/rel_p3_child.txt`); `p3/results/dbg_p3_child.txt` is from a later `--fixed-fps 10` run (6 ticks a frame, deltas 0.1), as the record also cites |
| `p5.gd` (P4, calibration loop) | The fixed GDScript loop of Decision 1: time and check value | `-s p5.gd -- 54000` | "2,030 ms median on the container", check value 205,495 |

`p1.gd` prints the executable path (a full path; the record says it is never written into anything we ship).

**Run from this copy:** `p1.gd` three times: processor, 4 cores, `forward_plus|vulkan`, screen (0, 0) and -1 as cited;
timer cost 48.4, 47.9 and 70.5 ns (the third run was noisy; the record's 47.5 to 48.8 held for two of three);
30 steps 3.08, 3.12 and 3.14 us a frame (inside the cited 3.06 to 3.18). `p2.gd` twice:
85,358 and 82,468 us. Matched, with that one noisy run.

**P3 and P4 from this copy:** `p5.gd -- 54000` three times: 2,043, 2,034 and 2,061 ms, check 205,495 each time (record 2,030 ms, 1,993 to 2,069). P3 was not re-run (exports and binaries not kept); its saved outputs are in `p3/results/`.

## Not kept

`doc/` (the class reference dump), `.godot/`, and P3's exported binaries and packs (`p3/out/*/g.x86_64`, `g.pck`, `g.sh`, 73 MB each; regenerate with the export lines above). Nothing is generated.

## Paths to fix before re-running

None.
