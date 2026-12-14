# Evidence: party movement story 017, first-person walk through the baked gate court

**Story**: `production/epics/party-movement-and-view/story-017-first-person-walk-through-a-baked-place.md`
**Taken**: 2026-12-14, by the builder (gameplay programmer), in the agents' cloud container.
**Script**: `tests/integration/app/gate_court_walk_shot.gd` (`.tscn` beside it); content hash in `stamp.txt`.
**Log**: `run-log.txt` (every FRAME, WALK, SHOT, STAGED and DIP line of the run that made these frames).

## How it was run

```
XDG_DATA_HOME=<empty scratch dir> xvfb-run -a -s "-screen 0 1920x1200x24" godot --path . --windowed \
    --resolution 1280x720 --fixed-fps 60 --audio-driver Dummy \
    res://tests/integration/app/gate_court_walk_shot.tscn -- --shot-dir=<this folder>
```

- The real App and Boot on the shipped data, the Title row taken out in memory so Boot goes straight to the launch Loading (as `world_structure_shot.gd`). Exploring on top at frame 72, the party at the road arrival, feet (15.0, -1.27, 47.5), facing 305.66 deg, tilt 0.
- Input through the real path: `Input.parse_input_event` into `InputReader._input`; W as a physical key for `move`, mouse motion for `look` (0.06 deg a pixel: `mouse_degrees` times the starting `look_sens_mouse`, both read from the data files). At most 3 deg of turn a frame; W held only within 20 deg of the waypoint.
- The empty `XDG_DATA_HOME` keeps a user settings file out of the run, so the starting options apply.
- **Card**: `gl_compatibility` on Mesa llvmpipe (LLVM 20.1.2, 256 bits), OpenGL 4.5. These frames count for layout and level, not for depth fighting at `view_near` 0.1 (story Engine Notes; the real-card pass is still owed).
- Exit 0; 1 fault, the expected one (the Title screen refused); no `ERROR:` line; `live_rid_count=0` after teardown. The only engine warning is llvmpipe's V-Sync notice.
- Staging (lead ruling 1): the gate stays shut, so after the press against it the party is stood inside the court with the public `Movement.place_at`: `STAGED place_at ground_found=true point=(50.0, -0.000001, 31.0) yaw_deg=-90.0 answered=true`. The jump is not counted in any rise (the readings restart after it).

## Frames

All 1280 by 720; none black (9 by 9 sample grid); roll (the camera's right axis's y) 0.000000 in every frame of the run.

| File | Criterion | Frame | What it shows |
|---|---|---|---|
| `ac1-01-arrival-mark-30deg.png` | AC-1 | 74 | From the road arrival, the gatehouse ahead with its shut gate. The red mark, 10 m out and 30 deg above the view line, is cut in half by the picture's top edge; the green mark on the view line sits at the picture's middle, at the gate's foot. Log: red unprojected to (480.0, -0.00006) and green to (480.0, 270.0) in the camera's own 960 by 540 world picture (the window shows it at 1280 by 720), fov 60.0. Horizon level. |
| `ac2-02-walking-road.png` | AC-2, walking | 180 | Walking up the road (W held), the gatehouse and shut gate ahead right, the ground rising to it. Horizon level, walls upright. |
| `ac2-03-at-shut-gate.png` | AC-2, shut gate | 498 | Pressed against the shut gate (feet x 38.6, 0.4 m off the leaf): the frame is filled by the gate's wooden planks, their seams vertical. Nothing of the leaf is cut through by the near plane; there is no horizon in this frame, so level is read from the plank seams only. The gate does not move: the "riding the gate's part" frame is not applicable (lead ruling 1). |
| `ac2-04-walking-court.png` | AC-2, walking | 719 | Walking east across the court, feet x 64.07 (over the cell border at x 64): the east wall ahead, the stair's corner at right, the paving flat. Horizon and wall tops level. |
| `ac2-05-wall-hug-45deg.png` | AC-2, 45 deg wall | 990 | Walking at 45 deg into the east wall, sliding along it (eye 0.4 m off the wall): the wall fills the right of the frame, the inside corner and the far wall at left. No wall or floor is cut by the near plane: no hole, no see-through edge. |
| `ac2-06-mid-stair.png` | AC-2, mid-stair | 1514 | Climbing, feet x 73.57, y 2.40: the treads ahead and the top of the stair against the rampart, the north wall at right. Treads level, horizon level. The eye is 0.30 m under its unsmoothed height here (step smoothing trails the feet by about one riser). |
| `ac2-07-turned-on-stair.png` | AC-2, turned on stair | 1604 | Stopped on the stair (feet y 2.70) and turned 180 deg to face west, down the stair: the court below, the gatehouse at right, the rampart and walkway at left. At pitch 0 the treads below are out of the frame, so it shows the view from the stair, not the treads. Horizon level after the turn. |
| `ac2-08-walkway.png` | AC-2, walkway | 2213 | Walking west along the walkway (y 4.2, x 61.94): the walkway ahead, the parapet at left (its top rises and falls by design, `PARAPET_WOBBLE`), the court and gatehouse below right. Horizon level. |
| `ac2-09-landing-dip.png` | AC-2/AC-3, landing dip | 2355 | Off the walkway's inner edge (4.2 m drop), the frame of the lowest eye lift after landing: the court floor, the south wall and gatehouse. Horizon level. A still cannot show the dip as motion; its depth is in the log. |

## Log lines (AC-3)

WALK lines (start omitted; `lg` is left_ground; every leg `timeout=false`, every `max_roll=0.000000`):

| Leg | Kind | Frames | Blocked | Left ground / landed | Largest eye rise a frame | Largest feet rise a frame |
|---|---|---|---|---|---|---|
| arrival_marks | still | 2 | 0 | 0 / 0 | 0 | 0 |
| road | walkable | 224 | 0 | 0 / 0 | 0.0147 | 0.0048 |
| to_shut_gate | walkable | 154 | 0 | 0 / 0 | 0.0142 | 0.0040 |
| face_shut_gate | turn | 10 | 0 | 0 / 0 | 0 | 0 |
| press_shut_gate | **contact** | 65 | 17 | 0 / 0 | 0.0138 | 0.0042 |
| staged_inside_court | staged | 20 | 0 | 0 / 0 | 0 | 0 |
| court | walkable | 380 | 0 | 0 / 0 | 0.0104 | 0 |
| face_east_wall_45 | turn | 17 | 0 | 0 / 0 | 0 | 0 |
| wall_hug_45 | **contact** | 80 | 0 | 0 / 0 | 0.0104 | 0 |
| to_stair_side | walkable | 309 | 0 | 0 / 0 | 0.0104 | 0 |
| to_stair_foot | walkable | 90 | 0 | 0 / 0 | 0.0104 | 0 |
| face_up_stair | turn | 33 | 0 | 0 / 0 | 0 | 0 |
| stair_lower | walkable | 86 | 0 | 0 / 0 | 0.0727 | 0.3000 |
| turn_down_stair | turn | 62 | 0 | 0 / 0 | 0 | 0 |
| turn_up_stair | turn | 62 | 0 | 0 / 0 | 0 | 0 |
| stair_upper | walkable | 48 | 0 | 0 / 0 | 0.0729 | 0.3000 |
| onto_walkway | walkable | 70 | 0 | 0 / 0 | 0.0104 | 0 |
| walkway_east | walkable | 120 | 0 | 0 / 0 | 0.0104 | 0 |
| walkway_west | walkable | 349 | 0 | 0 / 0 | 0.0104 | 0 |
| face_inner_edge | turn | 33 | 0 | 0 / 0 | 0 | 0 |
| drop_off_walkway | walkable | 85 | 0 | 1 / 1 | 0.0104 | 0 |

`WALK total walkable_blocked=0 contact_blocked=17 landings=1 most_roll=0.000000 timeouts=[] black_shots=[] frames=2371`

- **Stair, no jolt**: the feet rise a whole 0.30 m riser in one frame; the eye's largest rise in a frame is 0.073 m (`step_smooth_time` 0.08), about a quarter of a riser. Off the stair the eye's largest rise is the step bob (0.0104 to 0.0147 m, under `bob_height` 0.03).
- **One dip**: one left_ground and one landing in the whole run, both on the drop. DIP lines: lift 0.0000 at landing (frame 2351), +0.0081 (bob easing out), then -0.0140, -0.0351, **-0.0354 at frame 2355 (lowest)**, back up in a straight line to 0.0000 at frame 2363 (12 frames, `land_dip_time` 0.2 s). Formula 8 for this landing (about 13.4 m/s from the FRAME lines' last fall step, 0.223 m in 1/60 s): 0.12 x (13.4 - 4) / (30 - 4) = about 0.043 m; the frame samples show 0.035 m, the bottom of the dip falling between frames and the bob's tail mixed in.
- **Validation 20 (advisory, lead ruling 2)**: 0 blocked pieces summed over every walkable leg (from `Movement.blocked_pieces_last_step()`, lead ruling 3). The 17 blocked pieces are all on the press against the shut gate, a contact that is not a walkable path. The 45 deg wall press slid along the wall and blocked none. The reference-machine pass stays owed (world-queries story 033).

## Sign-off (AC-4)

- **Game designer (feel)**: awaiting.
- **Art director (picture)**: awaiting.
