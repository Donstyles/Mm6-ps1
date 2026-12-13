<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Creature cost spike: what it asked, how to run it, what it measured. -->

# Creature cost spike

**Status: concluded (2026-12-13).** Throwaway code. Nothing in this folder is to be moved into
the game; ADR-0010 and ADR-0013 take its findings, and production code is written fresh.

Full report: `REPORT.md` in this folder. The findings are summed up below.

## What it asked

Godot 4.7.2, Jolt, physics on the main thread, headless, queries from `_process`. On a level
shaped like a baked place (a 3 x 3 block of 64 m cells, 21,912 triangles, cells cut into chunks
of at most 2,500 triangles, rolling ground, seams across slopes, T-junctions along two seams, a
40 and a 45 degree ramp, 0.4 m and 0.5 m stairs, a 1 m ledge, a wall with a 1.0 m gap, a door
and a lift as separate server static bodies):

1. Does a party-sized cylinder, moved by lift-and-sweep with slide, walk 524 m over all of it at
   step lengths 0.02, 0.08 and 0.5 m without snags, tunnels, falls through seams or climbs of
   what should stop it? The capsule beside it. Normals at seams and T-junctions. Cost per move.
2. Does `backface_collision` change any of that?
3. Ground probes for 12, 24 and 48 creatures at `ground_probe_step` (0.1 m): rays and time a frame;
   a per-creature cap under 0.5 ms.
4. One creature's think (sight ray, registry scan, path) and N creatures thinking a frame.
5. Navigation maps per size class: how 4.7.2 makes them, bake time, memory, joins at seams.
6. Path query cost (10, 60, 150 m; post-processing choices; 24 a frame); readiness.
7. 20 swept shots a frame.

## How to run

Copy this folder somewhere outside the game project (Godot writes `.godot/` and `*.uid` beside
what it runs), then:

```
./run.sh out          # about 40 s here; writes out/*.log and prints one summary table
```

Or one suite: `timeout 600 godot --headless --fixed-fps 60 --path . -- --suite=walk --backface=1`
(suites: `all`, `walk`, `seam`, `probe`, `nav`, `think`, `shots`). `run.sh` writes a temporary
`override.cfg` for the edge-removal-off run and deletes it afterwards.

Files: `level.gd` builds the place, `mover.gd` is the party's slide-and-step mover, `main.gd`
runs the suites, `project.godot` sets Jolt, main thread, query edge removal on and navigation
async iterations off.

## What it measured (cloud container, 4 shared cores, no GPU: for comparing, not budgets)

- Cylinder, one sweep per 0.1 m piece: 0 snags, tunnels, falls and climbs at every step length;
  3 queries and about 4 to 5 µs a move at walking speed, 11 to 21 queries and about 16 µs at
  0.5 m. One sweep a move snagged once on stairs at 0.5 m. The capsule rode 0.14 m into a 0.5 m
  riser.
- Rays at seams and T-junctions: no misses; normals are the face's own. Back faces on or off and
  query edge removal on or off changed nothing on this path.
- A lifted cast that touches nothing costs 0.7 µs; one hitting a wall 6 µs; one skimming the
  ground 11 µs.
- Ground probes: 24 creatures 0.04 ms at 60 fps; 288 rays, 0.48 ms at 12 m/s in a 0.1 s frame. Cap
  12 pieces (1.2 m) per creature per frame at 24 awake.
- A think is about 96 µs, 80 % of it the path. 24 thinks in one frame 1.9 ms; spread over 12
  frames 0.16 ms. About 12 thinks fit in 1 ms here.
- A path's fixed cost grows with the map's polygons: 8 µs for 10 m on one cell, 66 µs on nine.
  150 m: 179 µs. 24 paths a frame: 1.75 ms. Post-processing choices cost the same.
- A map has no agent radius. Radii must be whole 0.125 cells: r 0.4 is ceiled with a warning and
  its cells do not join; r 0.375 and 1.0 join with or without edge connections.
- A region added in a call answers one frame later (async off); before that, an empty path or
  the old path stopping at the border.
- 20 shots as rays: 0.03 ms or less a frame.

## What it could not measure here

The reference machine; a place exported by ADR-0001's tool; falls, slides and roofs; moving
parts (riding, pushing); the think's own mind logic; path scaling beyond nine cells and threaded
path queries; the navigation server's own memory. Expected run result: `TOTAL|pass=21|fail=7`
for each `all` run (the 7 FAILs are the capsule walks and the one-sweep-a-move walk at 0.5 m).
