# Data schema: creatures

Written by `tools/data/write_schema_docs.gd` from `creatures_schema.gd`. Do not edit by hand.

## creatures_activity_knobs

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| creatures_activity_knobs | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| activity_interval | number | from flow_tuning.max_world_step to 1 s | World seconds between two recomputes of the candidates (ADR-0020 Decision 6); at least max_world_step. | creature-behaviour |  | hold to the range |
| activity_margin | number | 0 to 32 m | Added to a kind's sense_reach for the sense distance (ADR-0020 Decision 6). | creature-behaviour |  | hold to the range |
| route_reach_max | number | 50 to 400 m | Most metres of path a route candidate may be from the party's piece (ADR-0020 Decision 6). | creature-behaviour |  | hold to the range |
| demote_delay | number | 0.5 to 10 s | Seconds a quiet creature is ranked below its tier before it moves down (ADR-0020 Decision 6). | creature-behaviour |  | hold to the range |
| floor_gap | number | 1.7 to 3 m | Height between two pairs of feet past which, with the line cut, they are across a floor (rule 6). | creature-behaviour |  | hold to the range |

