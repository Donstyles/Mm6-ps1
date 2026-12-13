# Data schema: core

Written by `tools/data/write_schema_docs.gd` from `core_schema.gd`. Do not edit by hand.

## core_knobs

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| core_knobs | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| deferred_calls_max | whole | 1 to 100000 calls | Most calls the Deferrer holds before it reports an overflow (ADR-0006 Decision 8). | ADR-0006 |  | default for the kind |

