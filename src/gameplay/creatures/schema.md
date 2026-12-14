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
| activity_settle_max | whole | 1 to 4096 pieces | Most pieces the activity recompute job settles in one frame, across its classes' searches (ADR-0020 amendment 2026-12-14 (b)). 48 is story 107's measurement: on the two-floor place, 256 placements, the container, the largest value whose job frames that do not cut stayed inside 0.4 ms at x 1.5 over four sweeps (99th percentile 0.219 to 0.255 ms; worst 0.240 to 0.260 ms in three, one 2.8 ms scheduler spike in the fourth; 6 frames a job); the cut frame itself measured 1.4 to 1.5 ms mean at every value, over 0.4 ms, and awaits a lead ruling. Measured again on the real creature store. | creature-behaviour |  | default for the kind |

