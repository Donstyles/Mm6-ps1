# Data schema: movement

Written by `tools/data/write_schema_docs.gd` from `movement_schema.gd`. Do not edit by hand.

## movement_view

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| movement_view | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| eye_height | number | 1.4 to 1.65 m | Eye height above the feet (GDD Tuning Knobs). | party-movement-and-camera |  | default for the kind |
| pitch_limit_deg | number | 60 to 89 deg | Most the view tilts up or down (GDD `pitch_limit`). | party-movement-and-camera |  | default for the kind |
| view_return_time | number | 0.1 to 0.8 s | Time the view takes to return to the eyes (GDD). | party-movement-and-camera |  | default for the kind |
| step_smooth_time | number | 0 to 0.2 s | Time over which a step up or down is smoothed (GDD). | party-movement-and-camera |  | default for the kind |
| bob_height | number | 0 to 0.08 m | Height of the walking bob (formula 7). | party-movement-and-camera |  | default for the kind |
| step_length | number | 0.8 to 2.5 m | Length of one step of the bob (formula 7). | party-movement-and-camera |  | default for the kind |
| land_dip_max | number | 0 to 0.3 m | Deepest landing dip (formula 8). | party-movement-and-camera |  | default for the kind |
| land_dip_time | number | 0.1 to 0.5 s | Time of the landing dip (formula 8). | party-movement-and-camera |  | default for the kind |
| dip_start_speed | number | 2 to 10 m/s | Falling speed at which a landing dips (formula 8). | party-movement-and-camera |  | default for the kind |
| view_near | number | 0.05 to 0.12 m | The camera's near plane (ADR-0017 D9). | ADR-0017 |  | default for the kind |
| view_far | number | 300 to 4000 m | The camera's far plane (ADR-0017 D9). | ADR-0017 |  | default for the kind |
| view_aspect_max | number | 3.56 to 5 | Widest picture the corner check is promised for (ADR-0017 D9). | ADR-0017 |  | default for the kind |

## movement_tuning

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| movement_tuning | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| turn_speed_yaw | number | 90 to 360 deg/s | The turn at a full stick push (formula 1). | party-movement-and-camera |  | default for the kind |
| turn_speed_pitch | number | 60 to 240 deg/s | The tilt at a full stick push (formula 1). | party-movement-and-camera |  | default for the kind |
| mouse_degrees | number | 0.02 to 0.15 deg | Degrees one unit of mouse travel turns (formula 2). | party-movement-and-camera |  | default for the kind |
| back_factor | number | 0.5 to 1 | Share of full speed straight back (formula 3). | party-movement-and-camera |  | default for the kind |
| speed_floor | number | 0.1 to 0.6 m/s | Slowest a stick fully over moves the party (formula 3, R87). | party-movement-and-camera |  | default for the kind |
| careful_factor | number | 0.2 to 0.8 | Speed share while walk_slowly is held (formula 3). | party-movement-and-camera |  | default for the kind |
| accel_time | number | 0.02 to 0.5 s | Time from standing to full speed (formula 4). | party-movement-and-camera |  | default for the kind |
| stop_time | number | 0.02 to 0.5 s | Time from full speed to standing (formula 4). | party-movement-and-camera |  | default for the kind |
| wade_depth | number | 0.3 to 0.8 m | Deepest water still waded (rule 13). | party-movement-and-camera |  | default for the kind |
| wade_factor | number | 0.3 to 1 | Speed share in shallow water (formula 3). | party-movement-and-camera |  | default for the kind |
| shove_delay | number | 0.1 to 0.6 s | Time a creature is solid before it is pressed through (rule 14). | party-movement-and-camera |  | default for the kind |
| shove_factor | number | 0.2 to 0.6 | Speed share while pressing through a creature (formula 3). | party-movement-and-camera |  | default for the kind |
| push_speed_max | number | 2 to 15 m/s | Fastest push (formula 6). | party-movement-and-camera |  | default for the kind |
| push_decay_time | number | 0.1 to 1 s | Time any push takes to fade (formula 6). | party-movement-and-camera |  | default for the kind |
| platform_speed_max | number | 3 to 10 m/s | Fastest a mover may carry the party (rule 16). | party-movement-and-camera |  | default for the kind |
| safe_ground_time | number | 0.3 to 3 s | Time on still ground before it is safe ground (rule 17). | party-movement-and-camera |  | default for the kind |
| stuck_return_time | number | 0.5 to 5 s | Time unable to move before a return (rule 17). | party-movement-and-camera |  | default for the kind |
| place_search | number | 1 to 5 m | Farthest free ground is searched for when placing (rule 18). | party-movement-and-camera |  | default for the kind |
| return_fade | number | 0 to 0.5 s | Time the picture stays dim after a return (AC-19). | party-movement-and-camera |  | default for the kind |
| body_radius | number | 0.3 to 0.5 m | Radius of the party's cylinder (rule 1). | party-movement-and-camera |  | default for the kind |
| body_height | number | 1.8 to 2 m | Height of the party's cylinder (rule 1). | party-movement-and-camera |  | default for the kind |
| step_height | number | 0.25 to 0.5 m | Highest riser stepped without a fall (rule 9). | party-movement-and-camera |  | default for the kind |
| max_slope | number | 30 to 50 deg | Steepest walkable slope (rule 9). | party-movement-and-camera |  | default for the kind |
| ground_probe_step | number | 0.05 to 0.2 m | Length of one piece of the ground test (rule 9). | party-movement-and-camera |  | default for the kind |
| slide_speed | number | 2 to 8 m/s | Speed down a steep slope and off a lip (rules 10, 21). | party-movement-and-camera |  | default for the kind |
| air_control | number | 0 to 1 | Share of the walking rate left in the air (formula 4). | party-movement-and-camera |  | default for the kind |
| fall_accel | number | 10 to 40 m/s2 | Fall acceleration (formula 5). | party-movement-and-camera |  | default for the kind |
| fall_speed_max | number | 15 to 60 m/s | Fastest fall (formula 5). | party-movement-and-camera |  | default for the kind |
| steer_in_air | flag |  | True: the party steers in the air at air_control (ADR-0010 Decision 4). | ADR-0010 |  | default for the kind |
| pieces_max | whole | 20 to 20 | Most pieces one party step is cut into (ADR-0010 Decision 3). | ADR-0010 |  | default for the kind |

## movement_stats

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| movement_stats | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| name | ident |  | The stat's name (H&P rule 12). | party-movement-and-camera |  | default for the kind |
| bearer | word | one of hero, party, creature | The kind of bearer (H&P rule 12). | party-movement-and-camera |  | default for the kind |
| base | word | one of natural, constant, per_edge, creature | How the base is found (ADR-0018 Decision 3). | party-movement-and-camera |  | default for the kind |
| base_value | number | 0 to 1000 | The base when base is constant, in lowest to highest. | party-movement-and-camera |  | default for the kind |
| per_edge | number, optional (default 0.0) | -1000 to 1000 | The amount per point of edge when base is per_edge (ADR-0018 Decision 3); absent, 0. | party-movement-and-camera |  | default for the kind |
| attribute | ident, optional (default &"") |  | The attribute whose edge a per_edge base reads; absent, none. | party-movement-and-camera |  | default for the kind |
| lowest | number | 0 to 1000 | The lowest final value. | party-movement-and-camera |  | default for the kind |
| highest | number | 0 to 1000 | The highest final value. | party-movement-and-camera |  | default for the kind |
| step | word | one of whole, hundredths | Whole numbers or hundredths (H&P rule 12, formula 1). | party-movement-and-camera |  | default for the kind |
| tier | whole | 0 to 3 | The stat's tier (H&P rule 12). | party-movement-and-camera |  | default for the kind |
| owner | ident |  | The owning module. | party-movement-and-camera |  | default for the kind |

## movement_options

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| movement_options | extra rows | yes | 1 |

Rows join the table `settings_options`, under that table's checks.

