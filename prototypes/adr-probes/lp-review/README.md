<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Lead programmer's review probes ("LP probe")

`docs/architecture/architecture.md` marks the claims the lead programmer probed in 4.7.2 as "(LP probe)". These are
those scripts, from a scratch folder. One project; run
`godot --headless --path prototypes/adr-probes/lp-review --import` once (the fixtures use `class_name`), then
`timeout 60 godot --headless --path prototypes/adr-probes/lp-review -s <script>.gd`. Godot 4.7.2, agents' container.

## The two facts the architecture document rests on

| Fact | Script | Line it prints |
|---|---|---|
| (1) `ProjectSettings.get_setting("physics/3d/physics_engine")` with the key unset reads `DEFAULT` | `main6.gd` (first line of `_init`) | `engine physics:DEFAULT` (no output file was kept; re-run here printed it) |
| (2) `find_world_3d()` returns the world once a `SubViewport` is in the tree while `world_3d` is null | `p10.gd`; output `out10.txt` | `sub.world_3d null? true find_world_3d null? false same as root's? true`. The earlier `p9.gd` printed `... find_world_3d null? true` (`out9.txt`) where the viewport was added straight in `_initialize`; `p10.gd` waits one frame first (my reading of the difference, not tested) |

## Scripts

| File | What it asks | What it printed |
|---|---|---|
| `main6.gd` | Physics engine setting when unset; a static body in a `SubViewport` hit by a ray in the same frame | `engine physics:DEFAULT`, then an engine error: the body is not yet in a world at `_init`, so the same-frame ray fails; the script stops there |
| `p10.gd` (`out10.txt`) | `find_world_3d` for a viewport in the tree; a paused tween's `custom_step`; audio capture under `--fixed-fps` | world line above; `x=5.0 returned true`; capture frames 0 after 30 frames, 512 after 32 ms wall (kept); this run 7680 at once, audio timing varies |
| `p9.gd` (`out9.txt`) | Abstract-base signal reaching a listener; phases constant; the first world probe; paused tween; duplicate bus name; generator playback | `abstract-base signal reaches listener: 1`; `duplicate bus name became: Cap 2`; the generator errors because the player was added too early (kept output) |
| `p11.gd` | `Callable` of a lambda, a bound method, `bind()` | not kept; not re-run |
| `main.gd`, `main5.gd`, `main7.gd` | `_ready` of a node added in `_init` and `_initialize`; do frames run in `_init`; `AnimationMixer` manual mode and `advance`, `Tween.custom_step` exist | not kept |
| `main2.gd`, `main3.gd`, `main8.gd`, `main8b.gd` | `can_instantiate` of `@abstract`; calling through an abstract base; an `await` in a function not awaited | not kept |
| `main4.gd` | Whether any of our planned class names collides with an engine class | not kept |
| `a.gd`, `fake.gd`, `ps.gd`, `fps.gd`, `hud.gd`, `fl.gd`, `d.gd`, `e.gd`, `h.gd`, `r.gd`, `s.gd`, `t.gd` | Fixtures: an `@abstract` chance source and its fake, an abstract party stats base with a signal, a HUD listener, a phase list, stand-ins for `Deferrer`, `Hud`, `Hits`, `RayHit`, `Sound`, `Text` | |

**Re-run from this copy:** `main6.gd` (matched: `engine physics:DEFAULT`), `p10.gd` (the world, tween and
"still x=5.0" lines matched; the audio line differs, 7680 frames at once against 0 then 512, which is timing, not the fact),
`p9.gd` did not finish within 60 s here (it waits on a timer without `--fixed-fps`); not repeated.

## Not kept

`.godot/`, `*.uid`.

## Paths to fix before re-running

None.
