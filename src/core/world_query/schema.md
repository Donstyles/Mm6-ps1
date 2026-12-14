# Data schema: world

Written by `tools/data/write_schema_docs.gd` from `collision_schema.gd`. Do not edit by hand.

## world_collision_knobs

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| world_collision_knobs | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| skin | number | 0.0001 to 0.01 m | Gap a body keeps from what stopped it (Decision 3). | ADR-0010 |  | default for the kind |
| rest_margin | number | 0.001 to 0.05 m | Margin of the rest info a sweep asks on a hit (Decision 2). | ADR-0010 |  | default for the kind |
| ray_start_skin | number | 0.0001 to 0.01 m | A first hit this near a ray's start falls under the start rule (Decision 2). | ADR-0010 |  | default for the kind |
| ray_recast_offset | number | 0.0005 to 0.02 m | How far off the surface the start rule re-casts (Decision 2). | ADR-0010 |  | default for the kind |
| progress_min | number | 0.00001 to 0.001 m | Less flat progress than this in a piece is no progress (Decision 3). | ADR-0010 |  | default for the kind |
| registry_grid | number | 1 to 16 m | Side of the mover registry's grid cells (Decision 8). | ADR-0010 |  | default for the kind |
| nav_window | whole | 1 to 1 | Cells round the creature's cell a path may search: 1 is 3 x 3 (Decision 12). | ADR-0010 |  | default for the kind |
| path_goal_tolerance | number | 0.1 to 1 m | A path ending this near its goal, flat, has reached it (Decision 12). | ADR-0010 |  | default for the kind |
| creatures_awake_max | whole | 1 to 24 | Most living creatures in the held place (ADR-0013 Decision 8). | ADR-0013 |  | default for the kind |
| paths_per_frame_max | whole | 1 to 3 | Paths the path queue serves a frame (ADR-0013 Decision 8). | ADR-0013 |  | default for the kind |
| probe_rays_max | whole | 5 to 12 | Most ground rays a creature a frame, gap rays counted (ADR-0013 Decision 8). | ADR-0013 |  | default for the kind |
| creatures_still_max | whole | 0 to 24 | Most Still creatures in the held place: a body, nothing of their own (ADR-0020 Decision 5). | ADR-0013 |  | default for the kind |
| creatures_active_ceiling | whole | 1 to 32 | Most Active creatures when harm or a cry wakes past creatures_awake_max (ADR-0020 Decision 7). | ADR-0013 |  | default for the kind |

## world_ground_kinds

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| world_ground_kinds | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| id | ident |  | The ground kind's id, named by the bake's face runs (Decision 7). | ADR-0010 |  | default for the kind |
| footfall | ref, nullable | key of table sound_defs | The sound definition a footfall on this kind plays (Decision 7). | ADR-0010 |  | default for the kind |
| wade | flag |  | Waded: walked at wade_factor of the speed (Movement rule 13). | ADR-0010 |  | default for the kind |
| cannot_stand | flag |  | Never stood on, walked onto or landed on (Decision 7). | ADR-0010 |  | default for the kind |

## world_nav_classes

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| world_nav_classes | table | yes | 1 |

Any row fault refuses the whole file (`whole_file()`: the file's order is an index).

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| name | ident |  | The class's name; its row's place is the class index (Decision 12). | ADR-0010 |  | file refused |
| agent_radius | number | no limit to no limit m | Agent radius: above 0, a whole number of 0.125, rising (Decision 12). Any fault refuses the file. | ADR-0010 |  | file refused |
| agent_height | number | no limit to no limit m | Agent height: above 0, a whole number of 0.125, rising (Decision 12). Any fault refuses the file. | ADR-0010 |  | file refused |
| agent_max_climb | number | no limit to no limit m | Highest step climbed: at least 0, a whole number of 0.125 (Decision 12). Any fault refuses the file. | ADR-0010 |  | file refused |
| agent_max_slope | number | no limit to no limit deg | Steepest slope walked: above 0 and below 90 (Decision 12). Any fault refuses the file. | ADR-0010 |  | file refused |

