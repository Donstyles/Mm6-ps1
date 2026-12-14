# Data schema: world

Written by `tools/data/write_schema_docs.gd` from `world_schema.gd`. Do not edit by hand.

## world_knobs

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| world_knobs | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| load_steps_per_slice | whole | 1 to 64 | Main-thread steps a place load runs a slice at most (ADR-0008 Decision 4). | ADR-0008 |  | default for the kind |
| launch_place | ident |  | The place the launch Loading builds; refused or unknown in the catalog stops Boot (ADR-0008 Decisions 4, 11). | ADR-0008 |  | default for the kind |
| launch_arrival | text | 1 to 128 characters | The arrival placement of the launch place the party is placed at; one the place's manifest does not hold stops Boot (ADR-0008 Decision 4; world story 013c). | ADR-0008 |  | default for the kind |
| cell_size | number | 8 to 256 m | Side of every cell's square, as the bake cuts places (ADR-0001; ADR-0008 Decision 5). | ADR-0008 |  | default for the kind |
| nav_cell_size | number | 0.01 to 1 m | Navigation cell size of every class map, the bake's (ADR-0008 Decision 5). | ADR-0008 |  | default for the kind |
| nav_cell_height | number | 0.01 to 1 m | Navigation cell height of every class map, the bake's (ADR-0008 Decision 5). | ADR-0008 |  | default for the kind |

