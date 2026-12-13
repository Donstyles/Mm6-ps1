# Data schema: settings

Written by `tools/data/write_schema_docs.gd` from `settings_schema.gd`. Do not edit by hand.

## settings_options

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| settings_options | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| id | dotted_key |  |  |  |  | default for the kind |
| kind | word | one of whole, number, flag, word, idents |  |  |  | default for the kind |
| lo | number, nullable | no limit to no limit | Lowest value of a whole or number option. |  |  | default for the kind |
| hi | number, nullable | no limit to no limit | Highest value of a whole or number option. |  |  | default for the kind |
| words | list_of, optional (default []) | 0 to 32 items | The allowed words of a word option, two or more. |  |  | default for the kind |
| default_number | number, nullable | no limit to no limit | The default of a whole or number option. |  |  | default for the kind |
| default_flag | flag, nullable |  | The default of a flag option. |  |  | default for the kind |
| default_word | ident, nullable |  | The default of a word option. |  |  | default for the kind |
| default_idents | list_of, optional (default []) | 0 to 64 items | The default of an idents option; empty for every other kind. |  |  | default for the kind |
| max_items | whole, optional (default 0) | 0 to 64 items | Most items an idents option keeps; 0 for no limit. |  |  | default for the kind |

## settings_knobs

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| settings_knobs | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| write_delay | number | 0 to 60 s | Seconds after the last change before the options file is written (ADR-0015 Decision 7). | ADR-0015 |  | default for the kind |
| retry_delay | number | 0 to 3600 s | Seconds before a stopped write is tried again (ADR-0015 Decision 6). | ADR-0015 |  | default for the kind |

