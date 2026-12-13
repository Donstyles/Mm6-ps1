<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0001 probes (how places are made)

Record: `docs/architecture/adr-0001-how-places-are-made.md`, "Last Verified". It cites these results
in prose, not by probe number; the rows below match them to the scripts. Jolt is set in
`project.godot`. Run all as `timeout 60 godot --headless --fixed-fps 60 --path prototypes/adr-probes/adr-0001 -s <file>`.

| File | What it asks | Command | Result the record cites |
|---|---|---|---|
| `p1.gd` | A part's `ConcavePolygonShape3D` saved with `FLAG_COMPRESS`, loaded, made a server static body: faces, metadata, ray hit, `CUSTOM0` bytes per vertex | `-s p1.gd` | "keeps its faces, its metadata"; "hit by a ray in the same call"; "`CUSTOM0` costs 4 bytes a vertex as R float, 8 as RGBA half, 16 as RGBA float" |
| `p2.gd` | Navigation bake per body radius at a cell border | `-s p2.gd` | "stops `agent_radius` short of the edge" (radii 0.25 to 1.5 m) |
| `p3.gd` | A floor quad seen from below: ray and cylinder cast against `backface_collision` | `-s p3.gd` | "a ray and a cylinder cast from behind a face are stopped, the normal toward the caster" |
| `p4.gd` | `face_index` of a ray on a `ConcavePolygonShape3D` under Jolt, and the loader's order of calls | `-s p4.gd` | "`face_index` is -1 under Jolt by default" |
| `fi/p4.gd` | The same with `queries/enable_ray_cast_face_index` on (own `project.godot`) | `--path .../adr-0001/fi -s p4.gd` | "right on 128 of 128 rays" with the setting on |
| `p5.gd` | Navigation at a border of radius plus one `cell_size` (0.125) | `-s p5.gd` | "with the neighbour's ground inside a border of radius plus one `cell_size` it reaches the edge" |

`fi/p4.gd` is the same script as `p4.gd`; only the project setting differs.

**Run from this copy:** `p1.gd` (printed `RAY_SAME_CALL|hit=true|rid_match=true`, `CUSTOM0` 4/8/16, as cited), `p3.gd` (backface false: no hit from below; true: hit, normal (0,-1,0)), `p4.gd` (right=0, wrong=128, -1) and `fi/p4.gd` (right=128, wrong=0). All matched. `p2.gd` and `p5.gd` not run.

## Not kept

`doc/` (a copy of the engine class reference, not ours), `.godot/`. The probes write `user://probe_part_collision.res` and `user://p4.res` when they run.

## Paths to fix before re-running

None.
