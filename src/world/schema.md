# Data schema: world

Written by `tools/data/write_schema_docs.gd` from `world_schema.gd`. Do not edit by hand.

## world_knobs

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| world_knobs | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| load_steps_per_slice | whole | 1 to 64 | Main-thread steps a place load runs a slice at most (ADR-0008 Decision 4). | ADR-0008 |  | default for the kind |

