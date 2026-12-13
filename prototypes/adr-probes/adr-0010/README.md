<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0010 probes

**Hypothesis.** The party's body can be moved as ADR-0010 decides (parts first, then the walk in
pieces of at most 0.1 m with an up cast, a lifted sweep and a middle-line ground ray, or the air
step with an exact fall), giving the same end place at step lengths 1/240 s to 0.2 s, riding and
being pushed by server static parts, crossing chunk and cell seams; navigation per size class on
maps of the gorge's size answers paths at a cost a frame can carry; shots and the face index cost
what the record says.

**Run** (Godot 4.7.2 on the PATH, from a copy outside the game project):
`timeout 300 godot --headless --fixed-fps 60 --path . -- --suite=<move|nav|shots|grid|creatures|faceidx>`.
For the face index on, write an `override.cfg` with
`[physics] jolt_physics_3d/queries/enable_ray_cast_face_index=true` and run `faceidx` again.

Probes: P1 movement (`move`: stairs, ramps, slide, wall, corner, tunnel), P2 parts (`move`: lift,
lift_roof, slider, turner, pusher), P3 seams (`move`: seams, seams_diag, seams_along), P4 falls and
gaps (`move`: ledge5, ledge_far, gap03, gap05, gap10), P5 navigation (`nav`), P6 creature bodies
(`creatures`), P7 shots and rays (`shots`, `grid`), P8 face index (`faceidx`).

**Status:** concluded 2026-12-13. **Findings:** in ADR-0010, "Last Verified".

Run from this repository (as the record's "Last Verified" says): `cd <repo root> && timeout 120 godot --headless --fixed-fps 60 --path prototypes/adr-probes/adr-0010 -- --suite=move` (then `nav`, `shots`, `grid`, `creatures`, `faceidx`; use `timeout 300` for `nav`). `move.log` and `move2.log` are the output of two earlier `move` runs.
