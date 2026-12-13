# Data schema: flow

Written by `tools/data/write_schema_docs.gd` from `flow_schema.gd`. Do not edit by hand.

## flow_tuning

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| flow_tuning | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| max_world_step | number | 0.05 to 0.2 s | Most world seconds one frame may advance, after a hitch (formula 2). | game-flow |  | hold to the range |
| slow_max_duration | number | 0.1 to 3 s | Longest a slow request may hold the world slow (rule 7). | game-flow |  | hold to the range |
| resume_delay | number | 0 to 1 s | Seconds the world waits after the level returns to Running (rule 15). | game-flow |  | hold to the range |
| max_stack_depth | whole | 4 to 10 modes | Most modes the stack may hold (rule 3). | game-flow |  | hold to the range |
| loading_stall_time | number | 10 to 120 s | Seconds a load may run before the player is offered a way out (rule 18). | game-flow |  | hold to the range |
| party_down_hold | number | 0.5 to 4 s | Seconds the stand-in Defeat watches the fallen party (rule 11b). | game-flow |  | hold to the range |

## flow_modes

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| flow_modes | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| mode_id | ident |  | The mode's name (rule 2). |  |  | default for the kind |
| kind | word | one of base, overlay | Base or overlay (rule 3). |  |  | default for the kind |
| level | word | one of running, staged, stopped | The pause level the mode holds (rule 4). |  |  | default for the kind |
| context | ident, optional (default &"") |  | The input context; needed when the mode has no phases (rule 2). |  |  | default for the kind |
| phases | list_of, optional (default []) | 0 to 8 items | The named phases, in order (rule 2a). |  |  | default for the kind |
| phase_contexts | list_of, optional (default []) | 0 to 8 items | The input context of each phase, one for each phase. |  |  | default for the kind |
| phase_plates | list_of, optional (default []) | 0 to 8 items | Whether the HUD shows its plates in each phase; none given means false for all. |  |  | default for the kind |
| entered_from | list_of | 1 to 32 items | Modes this one may be entered from, or launch, any_with_pause_menu, any_but_boot. |  |  | default for the kind |
| pause_menu | flag |  | Whether the pause menu may open over the mode. |  |  | default for the kind |
| priority | whole | 0 to 1000 rank | Used only when two modes are asked for in one frame (rule 9). |  |  | default for the kind |
| choices | list_of, optional (default []) | 0 to 8 items | The choices ModeChoices accepts, for modes Game flow owns. |  |  | default for the kind |

## flow_options

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| flow_options | extra rows | yes | 1 |

Rows join the table `settings_options`, under that table's checks.

