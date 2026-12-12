PROTOTYPE - NOT FOR PRODUCTION

# ADR-0001 probes

Small engine checks behind `docs/architecture/adr-0001-how-places-are-made.md` (fourth form).
Godot 4.7.2, Jolt set explicitly in `project.godot`, physics on the main thread. Run in the
agents' cloud container, headless, no graphics card, on 2026-12-12. Throwaway code: never move
any of it into `src/` (`.claude/rules/prototype-code.md`).

Run each from this folder (the `.godot/` folder Godot makes is not committed):

```
godot --headless --fixed-fps 60 --path . -s p1_part_shape_and_custom0.gd
godot --headless --fixed-fps 60 --path . -s p2_nav_border.gd
godot --headless --fixed-fps 60 --path . -s p3_backface.gd
godot --headless --fixed-fps 60 --path . -s p4_face_index.gd
godot --headless --fixed-fps 60 --path face_index -s ../p4_face_index.gd
godot --headless --fixed-fps 60 --path . -s p5_nav_min_border.gd
godot --headless --path . -s c_backface_saved.gd
```

| Script | What it shows | Result on 2026-12-12 |
|---|---|---|
| `p1_part_shape_and_custom0.gd` | A `ConcavePolygonShape3D` saved with `FLAG_COMPRESS` and loaded keeps faces and metadata; as a server static body a ray hits it in the same call and the result's `rid` is that body; a `body_set_state` move is seen in the same call; bytes a vertex for `CUSTOM0` | all true; R float 4, RGBA half 8, RGBA float 16 |
| `p2_nav_border.gd` | A cell's navigation mesh baked alone, and with the neighbour's ground inside a 2 m border (`cell_size` 0.1) | alone it stops `agent_radius` short of the edge; with the border it reaches it (radii 0.3, 0.4, 0.6, 1.5) |
| `p3_backface.gd` | A floor hit from below with `backface_collision` off and on | off: ray and cylinder cast pass; on: both stopped (0.3662 safe, 0.3667 unsafe), normal (0, -1, 0) |
| `p4_face_index.gd` | `face_index` of a ray hit on a 64-triangle `ConcavePolygonShape3D`, both faces; the loader setting the transform before the body enters the space | default project: `face_index` is -1 on all 128 rays. With `physics/jolt_physics_3d/queries/enable_ray_cast_face_index` on (`face_index/`): 128 of 128 right. Transform before space: hit at the new place |
| `p5_nav_min_border.gd` | The smallest border the record allows (radius plus one cell), `cell_size` 0.125 | reaches the edge for radii 0.25, 0.375, 0.625, 1.5; no rounding warning |
| `c_backface_saved.gd` | The technical director's check: `backface_collision` survives a compressed save and load; no Key Interfaces name shadows a member of `Object`, `RefCounted` or `Resource` | true; none |
