<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0010 probes

**Hypothesis.** The party's body can be moved as ADR-0010 decides (parts first, then the walk in
pieces of at most 0.1 m with an up cast, a lifted sweep and a middle-line ground ray, or the air
step with an exact fall), giving the same end place at step lengths 1/240 s to 0.2 s, riding and
being pushed by server static parts, crossing chunk and cell seams, and stopped at deep water;
navigation per size class on maps of the gorge's size answers paths at a cost a frame can carry;
shots and the face index cost what the record says.

**Run** (Godot 4.7.2 on the PATH, from a copy outside the game project):
`timeout 300 godot --headless --fixed-fps 60 --path . -- --suite=<move|water|nav|nav9|shots|grid|creatures|faceidx>`;
`timeout 300 godot --headless --fixed-fps 60 --path . -s res://inc9.gd`;
`timeout 300 godot --headless --fixed-fps 60 --path . -s res://winmove.gd`.
For the face index on, write an `override.cfg` with
`[physics] jolt_physics_3d/queries/enable_ray_cast_face_index=true` and run `faceidx` again.

Probes: P1 movement (`move`: stairs, ramps, slide, wall, corner, tunnel), P2 parts (`move`: lift,
lift_roof, slider, turner, pusher), P3 seams (`move`: seams, seams_diag, seams_along), P4 falls and
gaps (`move`: ledge5, ledge_far, gap03, gap05, gap10), P5 navigation (`nav`), P6 creature bodies
(`creatures`), P7 shots and rays (`shots`, `grid`), P8 face index (`faceidx`), P9 deep water
(`water`: wade in along a shelving bed at wade depths 0.5 and 0.3, pressed along the edge, fall
onto the surface; log `water.log`), P10 the navigation window (`nav9`, `inc9.gd`, `winmove.gd`;
logs `nav9.log`, `inc9.log`, `winmove.log`), P11 legs (`leg.gd`: a goal outside the 3 x 3
included regions; log `leg.log`; run `timeout 300 godot --headless --fixed-fps 60 --path . -s res://leg.gd`),
P9 bridges and the skirt (`--suite=water --names=water_skirt,bridge_low,bridge_high,bridge_high_wade,ferry`;
log `bridge.log`), P12 wall seams (`wallseams.gd`; log `wallseams.log`; `--suite=water --names=water_edge
--seam=<z>` moves the wall's seam). `mover.gd` now has the 2 mm back-off retry, `MASK_WORLD` on a part,
and ground rays on layers 1 and 2 only; `move4.log` and `water2.log` are the suites rerun with them
(every end within 1.1 mm of `move3.log` and `water.log`). `seamdbg/` is a debugging trace, not a probe (not kept in the archive). P13 lunge (`lunge.gd`; log `lunge.log`): a 2.5 m
lunge in 0.2 s under the 1.2 m a frame cap, the rest carried; same end at every step. Run: `timeout 120 godot --headless --fixed-fps 60 --path . -s res://lunge.gd` (needs `geom.gd` and `mover.gd` beside it).

Logs: `move.log` and `move2.log` (first runs; byte-identical), `move3.log` (after P9's changes to
`mover.gd`: every line but `lift_roof`, whose code changed before, is the same apart from times).

**Status:** concluded 2026-12-13. **Findings:** in ADR-0010, "Last Verified".
