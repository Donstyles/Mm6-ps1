# Data schema: render

Written by `tools/data/write_schema_docs.gd` from `render_schema.gd`. Do not edit by hand.

## render_knobs

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| render_knobs | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| world_lines | whole | 360 to 1080 lines | Height of the world picture (Decision 8); the range is for a look test, never a performance step. | ADR-0002 |  | hold to the range |
| msaa | one_of | one of 1, 2, 4 | Multisampling of the world picture (Decision 8). | ADR-0002 |  | default for the kind |
| shadow_look | word | one of c, d, e | The movers' shadow look (Decision 11); names an entry of shadow_looks. | ADR-0002 |  | default for the kind |
| shadow_looks | object |  | Each shadow look's map size and filter, beside shadow_look. | ADR-0002 |  | default for the kind |
| shade_patch | flag |  | The shade patch on or off; off sets patch_on 0 (Decision 7). | ADR-0002 |  | default for the kind |
| shadow_skirt | flag |  | The skirt on or off for every kind; off sets skirt_on 0 (Decision 7). | ADR-0002 |  | default for the kind |
| patch_reach_h | number | 0.1 to 1 m | How far above or below the feet the patch reaches (Decision 7). | ADR-0002 |  | hold to the range |
| haze_blend | number | 1 to 8 m | Depth of the haze colour's fade behind an opening (Decision 7). | ADR-0002 |  | hold to the range |
| haze_blend_side | number | 0.5 to from render_knobs.haze_blend m | Sideways and upward reach of that fade, at most haze_blend (Decision 7). | ADR-0002 |  | hold to the range |
| light_stand_off | number | 0.25 to 0.6 m | How far a look's light stands toward the eye from its carrier's middle (Decision 4). | ADR-0002 |  | hold to the range |
| haze_fade_edge | number | 0.1 to 0.7 m | Longest edge the bake leaves beside an opening within its fade (Decision 7); at most HazeFormulas.fade_edge_bound. | ADR-0002 |  | hold to the range |
| instance_uniform_max | whole | 0 to 255 | Instances carrying instance uniforms at once; past it, a duplicated material (Decision 7). | ADR-0002 |  | hold to the range |
| room_light_reach_max | number, nullable | 0 to no limit m | The distance the bake colours rooms with (Decision 12); null until 11 Spells and schools sets it. | ADR-0002 |  | hold to the range |
| instance_slot_shares | object |  | Each taker's share of InstanceSlots (ADR-0013 Decision 5). | ADR-0013 |  | default for the kind |
| room_overlap_warn | number | 0 to no limit m3 | Overlap of two rooms' boxes above which the bake warns (Decision 12). | ADR-0002 |  | hold to the range |
| warm_up_batch | whole | 1 to 64 | Materials the warm-up draws a slice behind Loading (story 025). | ADR-0002 |  | hold to the range |

Rows of `shadow_looks`:

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| shadow_looks.c | object |  | Shadow look c. | ADR-0002 |  | default for the kind |
| shadow_looks.d | object |  | Shadow look d. | ADR-0002 |  | default for the kind |
| shadow_looks.e | object |  | Shadow look e. | ADR-0002 |  | default for the kind |

Rows of `shadow_looks.c`:

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| shadow_looks.c.map_size | one_of | one of 1024, 2048, 4096 | The directional shadow map's size in texels (Decision 11). | ADR-0002 |  | default for the kind |
| shadow_looks.c.filter | word | one of hard, soft_very_low, soft_low, soft_medium, soft_high, soft_ultra | The soft filter's quality (Decision 11). | ADR-0002 |  | default for the kind |

Rows of `shadow_looks.d`:

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| shadow_looks.d.map_size | one_of | one of 1024, 2048, 4096 | The directional shadow map's size in texels (Decision 11). | ADR-0002 |  | default for the kind |
| shadow_looks.d.filter | word | one of hard, soft_very_low, soft_low, soft_medium, soft_high, soft_ultra | The soft filter's quality (Decision 11). | ADR-0002 |  | default for the kind |

Rows of `shadow_looks.e`:

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| shadow_looks.e.map_size | one_of | one of 1024, 2048, 4096 | The directional shadow map's size in texels (Decision 11). | ADR-0002 |  | default for the kind |
| shadow_looks.e.filter | word | one of hard, soft_very_low, soft_low, soft_medium, soft_high, soft_ultra | The soft filter's quality (Decision 11). | ADR-0002 |  | default for the kind |

Rows of `instance_slot_shares`:

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| instance_slot_shares.figures | whole | 0 to no limit | figures' share of InstanceSlots. | ADR-0013 |  | hold to the range |
| instance_slot_shares.parts | whole | 0 to no limit | parts' share of InstanceSlots. | ADR-0013 |  | hold to the range |
| instance_slot_shares.cards | whole | 0 to no limit | cards' share of InstanceSlots. | ADR-0013 |  | hold to the range |

