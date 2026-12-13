<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0017 probes (the party view)

Record: `docs/architecture/adr-0017-the-party-view.md`, "Last Verified". Godot 4.7.2, Linux, headless, no graphics card, the project set to
`gl_compatibility`. Run each as `timeout 120 godot --headless --path prototypes/adr-probes/adr-0017 -s <file>`.

| File | What it asks | Result the record cites |
|---|---|---|
| `main.gd` | A `Camera3D` set up before the tree and its `current`; a second camera; the camera when the first leaves; `keep_aspect` and a point 30 degrees up on a 960 by 540 `SubViewport`; yaw and pitch from `Basis.from_euler` and the centre ray; a 3 degree kick; limits for `fov` and `near`; cost of 10,000 camera writes | "a point 30 degrees above the view line projects to y = 0.0"; yaw 0 looks along -Z, yaw +90 along -X; "24.5 px"; `fov` below 1 or above 179 prints an engine `ERROR` and keeps the old value; `near` 0.01, 0.001, 0.0, -1.0 take no message; "0.16 us a write" |
| `near.gd` | The projection matrix with `near` 0 against 0.1 and the depth step at far 200 and 4000 | "With `near` 0 the projection's fourth column is all 0 ... At 0.1 the matrix is the ordinary one" |

The `Camera3D.xml` defaults row came from `godot --doctool`; that `doc/` folder is not kept.

**Re-run from a copy:** `main.gd` and `near.gd`. Matched: camera current on entering the tree, the 30 degree point at (480.0, 0.0), the four
yaw and pitch cases (centre ray equals forward), the kick at 504.5 (24.5 px off), the fov errors at 0 and 180, `near` accepting all four values.
`near.gd` printed the depth steps (0.0000596 m at 10 m, far 200 and 4000). I did not compare the matrix lines or the cost figure.

## Not kept

`doc/` (made with `godot --doctool`), `.godot/`, `*.uid`. No JSON files, so none exempt.

## Paths to fix before re-running

None.
