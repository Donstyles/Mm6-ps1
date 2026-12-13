# Data schema: hits

Written by `tools/data/write_schema_docs.gd` from `hits_schema.gd`. Do not edit by hand.

## hits_tuning

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| hits_tuning | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| glance_line | whole | 0 to 40 | Quality roll at or below this glances; below telling_line (formula 4). | hits-damage-and-defence |  | hold to the range |
| telling_line | whole | 80 to 100 | Quality roll above this is telling (formula 4). | hits-damage-and-defence |  | hold to the range |
| glance_mult | number | 0.25 to 0.75 | Harm multiplier of a glancing blow (formula 5). | hits-damage-and-defence |  | hold to the range |
| telling_mult | number | 1.25 to 2 | Harm multiplier of a telling blow (formula 5). | hits-damage-and-defence |  | hold to the range |
| lean_per_edge | whole | 2 to 6 | Keenness and slip per point of Aim or Quickness edge (formula 10). | hits-damage-and-defence |  | hold to the range |
| fortune_lean | whole | 0 to 4 | Lean per point of Fortune edge difference (formula 3). | hits-damage-and-defence |  | hold to the range |
| lean_limit | whole | 20 to 60 | The lean is held to plus or minus this (formula 3). | hits-damage-and-defence |  | hold to the range |
| might_per_edge | whole | 1 to 4 | Might per point of Brawn edge (formula 10). | hits-damage-and-defence |  | hold to the range |
| armour_leak | number | 0.1 to 0.5 | Share of armour's cut a light blow still takes (formula 5). | hits-damage-and-defence |  | hold to the range |
| ward_min | whole | -100 to -50 | Lowest ward, in per cent (rule 18). | hits-damage-and-defence |  | hold to the range |
| ward_max | whole | 75 to 95 | Highest ward, in per cent (rule 18). | hits-damage-and-defence |  | hold to the range |
| turned_share | number | 0.3 to 0.7 | Share of harm armour must take for a turned blow (rule 26). | hits-damage-and-defence |  | hold to the range |
| bearing_dead_zone | number | 0.05 to 0.4 m | Metres from a burst's centre with no push (rule 22). | hits-damage-and-defence |  | hold to the range |
| hero_footing | whole | 10 to 40 | A hero's base footing (rule 24). | hits-damage-and-defence |  | hold to the range |
| stagger_rest | number | 0.5 to 3 s | World seconds before a receiver can stagger again (formula 6). | hits-damage-and-defence |  | hold to the range |
| max_targets_limit | whole | 4 to 16 | Most receivers one strike may take (rule 5). | hits-damage-and-defence |  | hold to the range |
| safe_fall | number | 1 to 6 m | Metres a fall may be before it costs (formula 7). | hits-damage-and-defence |  | hold to the range |
| fall_pct_start | whole | 2 to 10 | Per cent of the health limit a fall past safe_fall costs (formula 7). | hits-damage-and-defence |  | hold to the range |
| fall_double_m | number | 1.5 to 5 m | Metres over which a fall's cost doubles (formula 7). | hits-damage-and-defence |  | hold to the range |
| fall_pct_max | whole | 50 to 100 | Most per cent of the health limit one fall costs (formula 7). | hits-damage-and-defence |  | hold to the range |
| return_pct | whole | 0 to 40 | Per cent of the health limit a return to safe ground costs (formula 8). | hits-damage-and-defence |  | hold to the range |
| fall_merge_time | number | 0.5 to 2 s | World seconds a landing and a return merge within (rule 23). | hits-damage-and-defence |  | hold to the range |
| max_shots | whole | 16 to 256 | Most shots in flight; more are refused (rule 8). | hits-damage-and-defence |  | hold to the range |
| account_keep | whole | 8 to 128 | Hit accounts kept to read back (rule 25). | hits-damage-and-defence |  | hold to the range |

## hits_kinds

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| hits_kinds | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| id | ident |  | The kind's id; one id space across owners (rule 18). | hits-damage-and-defence |  | default for the kind |
| armour_meets | flag |  | True when armour meets this kind (rule 18). | hits-damage-and-defence |  | default for the kind |

