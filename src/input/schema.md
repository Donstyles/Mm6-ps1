# Data schema: input

Written by `tools/data/write_schema_docs.gd` from `input_schema.gd`. Do not edit by hand.

## input_actions

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| input_actions | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| id | ident |  |  |  |  | default for the kind |
| shape | word | one of button, held, pair, one_axis, directions |  |  |  | default for the kind |
| contexts | list_of | 1 to 5 items |  |  |  | default for the kind |
| name_key | text_key |  |  |  |  | default for the kind |
| essential_keys | flag, optional (default false) |  |  |  |  | default for the kind |
| essential_pad | flag, optional (default false) |  |  |  |  | default for the kind |
| reserved_keys | list_of, optional (default []) | 0 to 4 items |  |  |  | default for the kind |
| reserved_pad | list_of, optional (default []) | 0 to 4 items |  |  |  | default for the kind |
| keys_1 | list_of, optional (default []) | 0 to 4 items |  |  |  | default for the kind |
| keys_2 | list_of, optional (default []) | 0 to 4 items |  |  |  | default for the kind |
| pad_1 | list_of, optional (default []) | 0 to 4 items |  |  |  | default for the kind |
| pad_2 | list_of, optional (default []) | 0 to 4 items |  |  |  | default for the kind |

## input_knobs

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| input_knobs | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| dz_outer | number | 0.8 to 1 | Outer dead zone (GDD formula 1). | ADR-0009 |  | hold to the range |
| curve_exp_move | number | 1 to 3 | Response curve exponent for move. | ADR-0009 |  | hold to the range |
| curve_exp_look | number | 1 to 3 | Response curve exponent for look. | ADR-0009 |  | hold to the range |
| trig_press | number | 0.1 to 0.9 | Trigger pull that presses. | ADR-0009 |  | hold to the range |
| trig_release | number | 0.05 to 0.85 | Trigger pull that releases. | ADR-0009 |  | hold to the range |
| stick_press | number | 0.3 to 0.9 | Stick push that presses a direction. | ADR-0009 |  | hold to the range |
| stick_release | number | 0.05 to 0.85 | Stick push that releases a direction. | ADR-0009 |  | hold to the range |
| switch_stick_min | number | 0.3 to 0.9 | Stick length that switches the active device. | ADR-0009 |  | hold to the range |
| switch_mouse_min | number | 10 to 400 | Mouse travel that switches the active device. | ADR-0009 |  | hold to the range |
| switch_window | number | 0.05 to 1 | Seconds in which mouse travel adds up. | ADR-0009 |  | hold to the range |
| nav_repeat_delay | number | 0.2 to 1 | Seconds before navigation repeats. | ADR-0009 |  | hold to the range |
| nav_repeat_interval | number | 0.03 to 0.5 | Seconds between navigation repeats. | ADR-0009 |  | hold to the range |
| capture_stick_min | number | 0.5 to 0.95 | Stick push that Capture takes. | ADR-0009 |  | hold to the range |
| capture_timeout | number | 3 to 15 | Seconds Capture waits, on the interface clock. | ADR-0009 |  | hold to the range |

## input_options

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| input_options | extra rows | yes | 1 |

Rows join the table `settings_options`, under that table's checks.

