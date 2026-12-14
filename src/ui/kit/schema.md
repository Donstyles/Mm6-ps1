# Data schema: ui

Written by `tools/data/write_schema_docs.gd` from `kit_look_schema.gd`. Do not edit by hand.

## ui_knobs

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| ui_knobs | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| min_window_w | whole | 1280 to 1920 | Narrowest window the player may drag to, in screen pixels (rule 5). | interface-foundation |  | hold to the range |
| min_window_h | whole | 720 to 1080 | Shortest window the player may drag to, in screen pixels (rule 5). | interface-foundation |  | hold to the range |
| edge_margin | number | 4 to 16 | Units between the edge frame and the HUD pieces (formula 3). | interface-foundation |  | hold to the range |
| min_target | number | 16 to 24 | Smallest piece the pointer may be asked to hit, in units (rule 9). | interface-foundation |  | hold to the range |
| nav_side_weight | number | 1 to 4 | Weight of the sideways distance in formula 4. | interface-foundation |  | hold to the range |
| pointer_wake | number | 1 to 8 | Units the pointer must move before it takes focus (rule 13). | interface-foundation |  | hold to the range |
| scroll_lead | whole | 0 to 3 | Rows kept in view beyond the focus (formula 7). | interface-foundation |  | hold to the range |
| wheel_rows | whole | 1 to 5 | Rows a wheel notch scrolls. | interface-foundation |  | hold to the range |
| scroll_rate | number | 6 to 24 | Rows a second a held stick scrolls at a full push. | interface-foundation |  | hold to the range |
| settle_dist | number | 0 to 12 | Units a screen comes into place over (formula 9). | interface-foundation |  | hold to the range |
| arrive_time | number | 0 to 0.15 | Seconds a screen takes to settle (formula 9); 0.15 is the art bible's limit. | interface-foundation |  | hold to the range |
| press_time | number | 0.03 to 0.12 | Seconds the Pressed look shows (rule 7). | interface-foundation |  | hold to the range |
| held_world_dim | number | 0 to 0.5 | Share the held world behind a panel is darkened by (rule 10). | interface-foundation |  | hold to the range |
| notice_queue_max | whole | 2 to 8 | Most notices that may wait (rule 24). | interface-foundation |  | hold to the range |
| message_lines_max | whole | 1 to 5 | Most message lines shown at once (rule 25). | interface-foundation |  | hold to the range |
| message_base | number | 1 to 3 | Seconds every message shows before its length counts (formula 6). | interface-foundation |  | hold to the range |
| message_per_char | number | 0.03 to 0.1 | Seconds a message shows for each character (formula 6). | interface-foundation |  | hold to the range |
| message_min | number | 1 to 4 | Shortest a message shows, in seconds (formula 6). | interface-foundation |  | hold to the range |
| message_max | number | 4 to 15 | Longest a message shows, in seconds (formula 6). | interface-foundation |  | hold to the range |
| focus_cue_gap | number | 0.03 to 0.15 | Least seconds between two focus ticks (rule 41). | interface-foundation |  | hold to the range |
| device_swap_time | number | 0.05 to 0.25 | Seconds before pictures follow a change of device (rule 27). | interface-foundation |  | hold to the range |
| flash_max | number | 1 to 3 | Most flashes a second any mark may make. | interface-foundation |  | hold to the range |
| text_growth | number | 0.3 to 0.6 | Room a one-line piece leaves for longer languages (rule 37). | interface-foundation |  | hold to the range |
| block_w_min | number | 100 to 400 | Narrowest text block in units, set by formula 8; held at or under block_w_max. | interface-foundation |  | hold to the range |
| block_w_max | number | 100 to 400 | Widest text block in units, set by formula 8. | interface-foundation |  | hold to the range |
| body_floor_div | number | 30 to 60 | Divisor of the window height in the text floor (formula 5). | interface-foundation |  | hold to the range |
| body_px_min | number | 14 to 24 | Least screen pixels of a reading body (formula 5). | interface-foundation |  | hold to the range |
| small_caps_min | number | 5 to 8 | Least height of small capitals, in units (rule 36). | interface-foundation |  | hold to the range |
| pointer_size | number | 8 to 16 | Height of the game's pointer, in units (rule 45). | interface-foundation |  | hold to the range |
| drag_start | number | 2 to 8 | Units the pointer moves with a button down before a drag starts. | interface-foundation |  | hold to the range |
| working_step | number | 0.08 to 0.25 | Seconds between the working mark's ticks. | interface-foundation |  | hold to the range |
| picture_sizes | list_of | 1 to 8 items | The fixed picture box heights, in units (rule 6). | interface-foundation |  | default for the kind |

## ui_look

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| ui_look | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| kind | word | one of plate, title, label, text_block, choice, key, toggle, stepper, slider, list, grid, tabs, bar, action_shape, picture, mark, prompt, text_field, working_mark, notice, message_line, pointer, table_top, reason_line, brass_hand, empty_row, status_line |  |  |  | default for the kind |
| state | word | one of rest, focused, pressed, unavailable, unavailable_focused |  |  |  | default for the kind |
| ground | word | one of vellum, oak, bright_brass, old_brass, iron, glass, leather | What the piece is made of (rule 7's "On"). |  |  | default for the kind |
| texture | ident, nullable |  | Material under res://assets/ui/materials/<id>/; unset draws the ground's tone. |  |  | default for the kind |
| margins_u | list_of, optional (default [0.0, 0.0, 0.0, 0.0]) | 4 to 4 items | Nine-slice margins in units: left, top, right, bottom. |  |  | default for the kind |
| margins_px | list_of, optional (default [0, 0, 0, 0]) | 4 to 4 items | Nine-slice margins in source pixels: left, top, right, bottom. |  |  | default for the kind |
| tile_middle | flag, optional (default false) |  |  |  |  | default for the kind |
| tile_edges | flag, optional (default false) |  |  |  |  | default for the kind |
| shadow | ident, nullable |  | Shadow material, drawn as a second nine-slice. |  |  | default for the kind |
| shadow_offset_u | list_of, optional (default [0.0, 0.0]) | 2 to 2 items |  |  |  | default for the kind |
| voice | word, nullable | one of title, hand, reading, small_caps | The face the piece letters in (rule 35). |  |  | default for the kind |
| ink | word, nullable | one of ink, note_ink, madder, faded_ink, dark_cut | The ink the piece letters in (rule 7). |  |  | default for the kind |
| stroke | word, optional (default &"none") | one of none, under, through | Rule 7's stroke: under the words (focus), through them (unavailable), or none. |  |  | default for the kind |
| stroke_u | number, optional (default 0.0) | 0 to 8 | The stroke's width in units; on the brass hand, the width of its cut edge. |  |  | default for the kind |
| hand | word, optional (default &"none") | one of none, left, above | Where rule 7's brass hand lies in this state, or none. |  |  | default for the kind |
| hand_gap_u | number, optional (default 0.0) | 0 to 16 | Units between the hand's point and the words; small when Pressed drives it against them. |  |  | default for the kind |
| size_u | list_of, optional (default [0.0, 0.0]) | 2 to 2 items | A mark's own size in units, width then height (the brass hand). |  |  | default for the kind |
| note | word | one of final, stand_in |  |  |  | default for the kind |

## ui_faces

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| ui_faces | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| voice | word | one of title, hand, reading, small_caps |  |  |  | default for the kind |
| face | ident |  | `fallback` for the engine's fallback face, else res://assets/ui/faces/<id>/<id>.ttf. |  |  | default for the kind |
| note | word | one of final, stand_in |  |  |  | default for the kind |

## ui_inks

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| ui_inks | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| ink | word | one of ink, note_ink, madder, faded_ink, dark_cut |  |  |  | default for the kind |
| r | whole | 0 to 255 |  |  |  | default for the kind |
| g | whole | 0 to 255 |  |  |  | default for the kind |
| b | whole | 0 to 255 |  |  |  | default for the kind |

## ui_grounds

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| ui_grounds | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| ground | word | one of vellum, oak, bright_brass, old_brass, iron, glass, leather |  |  |  | default for the kind |
| r | whole | 0 to 255 |  |  |  | default for the kind |
| g | whole | 0 to 255 |  |  |  | default for the kind |
| b | whole | 0 to 255 |  |  |  | default for the kind |
| note | word | one of final, stand_in |  |  |  | default for the kind |

## ui_options

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| ui_options | extra rows | yes | 1 |

Rows join the table `settings_options`, under that table's checks.

## ui_sounds

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| ui_sounds | extra rows | no | 1 |

Rows join the table `sound_defs`, under that table's checks.

