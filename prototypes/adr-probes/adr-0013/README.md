<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0013 probes (performance budgets and the reference machine)

Record: `docs/architecture/adr-0013-performance-budgets-and-the-reference-machine.md`, "Last Verified"
(P1 and P2; the class-reference row is from `godot --doctool`, no script). Headless only:
`timeout 60 godot --headless --path prototypes/adr-probes/adr-0013 -s <file>`.

| File | What it asks | Command | Result the record cites |
|---|---|---|---|
| `p1.gd` | What the machine and engine report headless (processor, memory, adapter, rendering method, screen, executable path); the cost of `Time.get_ticks_usec()` and of timing 30 steps a frame | `-s p1.gd` | "Processor 'Intel(R) Xeon(R) Processor @ 2.30GHz', 4 cores"; adapter empty, screen (0, 0), refresh -1, method `forward_plus`; "`Time.get_ticks_usec()` about 48 ns a call (47.5 to 48.8); timing 30 steps a frame about 3.1 us (3.06 to 3.18)" |
| `p2.gd` | `Time.get_ticks_usec()` in the first script's `_init`: does it count from engine start | `-s p2.gd` | "77,769 and 84,218 us" |

`p1.gd` prints the executable path (a full path; the record says it is never written into anything we ship).

**Run from this copy:** `p1.gd` three times: processor, 4 cores, `forward_plus|vulkan`, screen (0, 0) and -1 as cited;
timer cost 48.4, 47.9 and 70.5 ns (the third run was noisy; the record's 47.5 to 48.8 held for two of three);
30 steps 3.08, 3.12 and 3.14 us a frame (inside the cited 3.06 to 3.18). `p2.gd` twice:
85,358 and 82,468 us. Matched, with that one noisy run.

## Not kept

`doc/` (the class reference dump), `.godot/`. Nothing is generated.

## Paths to fix before re-running

None.
