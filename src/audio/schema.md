# Data schema: sound

Written by `tools/data/write_schema_docs.gd` from `sound_schema.gd`. Do not edit by hand.

## sound_knobs

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| sound_knobs | knobs | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| slider_range_db | number | 20 to 60 | How far below full level step 1 would be, in dB (formula 1). | sound-playback-and-mix |  | hold to the range |
| volume_steps | whole | 10 to 10 | Steps above silence of each volume option; held to 10, not a knob (formula 1). | sound-playback-and-mix |  | hold to the range |
| max_voices | whole | 16 to 64 | Most counted sounds heard at once (rule 18). | sound-playback-and-mix |  | hold to the range |
| critical_reserve | whole | 2 to 64 | Counted voices only Critical sounds may use; held below max_voices (rule 18). | sound-playback-and-mix |  | hold to the range |
| interface_voices | whole | 2 to 8 | Voices of the Interface group's own share (rule 18). | sound-playback-and-mix |  | hold to the range |
| music_voices | whole | 1 to 4 | Voices of the Music group's own share; provisional (rule 3). | sound-playback-and-mix |  | hold to the range |
| fade_spare_voices | whole | 0 to 16 | Voices kept for displaced sounds fading out (ADR-0012 Decision 8). | sound-playback-and-mix |  | hold to the range |
| hold_fade | number | 0.01 to 0.1 | Seconds a held sound takes to fall silent or rise again (rule 6). | sound-playback-and-mix |  | hold to the range |
| steal_fade | number | 0.02 to 0.2 | Seconds a stopped or replaced sound fades over (rules 16 to 18). | sound-playback-and-mix |  | hold to the range |
| wake_fade | number | 0.1 to 1 | Seconds a waking loop rises over (States). | sound-playback-and-mix |  | hold to the range |
| unload_fade | number | 0.1 to 2 | Seconds a removed source's loop fades over (rule 26). | sound-playback-and-mix |  | hold to the range |
| focus_fade | number | 0.05 to 1 | Seconds the mix fades over when the window loses or regains focus (rule 23). | sound-playback-and-mix |  | hold to the range |
| held_music_cut | number | -18 to 0 | Lowering of the Music group while the level is Stopped, in dB (rule 9). | sound-playback-and-mix |  | hold to the range |
| duck_depth_tell | number | -9 to 0 | Lowering a Tell asks for, in dB (formula 5). | sound-playback-and-mix |  | hold to the range |
| duck_depth_signature | number | -15 to 0 | Lowering a Signature sound asks for, in dB (formula 5). | sound-playback-and-mix |  | hold to the range |
| duck_depth_critical | number | -18 to 0 | Lowering a Critical sound asks for, in dB (formula 5). | sound-playback-and-mix |  | hold to the range |
| duck_gain_floor | number | 0.02 to 0.2 | Faintest ear gain that still lowers the rest (formula 5). | sound-playback-and-mix |  | hold to the range |
| duck_attack | number | 0.01 to 0.2 | Seconds within which lowering arrives (rule 19). | sound-playback-and-mix |  | hold to the range |
| duck_release | number | 0.1 to 2 | Seconds over which lowering lifts (rule 19). | sound-playback-and-mix |  | hold to the range |
| party_pan_width | number | 0 to 1 | How far the outer heroes lean (formula 2). | sound-playback-and-mix |  | hold to the range |
| pan_width | number | 0.3 to 1 | The furthest a placed sound may lean (formula 4). | sound-playback-and-mix |  | hold to the range |
| falloff_power | number | 1 to 3 | The shape of the fade with distance (formula 3). | sound-playback-and-mix |  | hold to the range |
| blocked_cut | number | -18 to 0 | Lowering of a sound behind a wall, in dB (rule 12). | sound-playback-and-mix |  | hold to the range |
| blocked_fade | number | 0.05 to 0.5 | Seconds a change of blocked takes (rule 12). | sound-playback-and-mix |  | hold to the range |
| recheck_time | number | 0.1 to 1 | Seconds between wall and sleeping-loop checks, interface clock (rules 12, 18). | sound-playback-and-mix |  | hold to the range |
| wall_rays_max | whole | 1 to 32 | Most wall rechecks a frame (ADR-0012 Decision 10). | sound-playback-and-mix |  | hold to the range |
| room_change_time | number | 0.2 to 3 | Seconds a change of room sound takes (rule 14). | sound-playback-and-mix |  | hold to the range |
| output_ceiling | number | -3 to -0.1 | The limiter's ceiling on the whole mix, in dB (rule 24). | sound-playback-and-mix |  | hold to the range |
| limiter_release | number | 0.01 to 1 | The limiter's release, in seconds (ADR-0012 Decision 12). | sound-playback-and-mix |  | hold to the range |
| default_max_instances | whole | 1 to 8 | max_instances of a definition that states none (rule 16). | sound-playback-and-mix |  | hold to the range |
| default_min_gap | number | 0 to 0.5 | min_gap of a definition that states none, in seconds (rule 16). | sound-playback-and-mix |  | hold to the range |
| period_rate | whole | 11025 to 44100 | Most samples a second of an Ambience, Effects or Voices take (rule 25). | sound-playback-and-mix |  | hold to the range |
| decay_full_s | number | 1 to 10 | Decay in seconds that maps to the reverb's full room_size (ADR-0012 Decision 11). | sound-playback-and-mix |  | hold to the range |
| takes_seed | whole | 0 to no limit | Seed of the `sound.takes` presentation stream (ADR-0012 Decision 8). | sound-playback-and-mix |  | hold to the range |
| keep_level_across_lean | flag |  | Keep a leaning voice's level (ADR-0012 Decision 1). | ADR-0012 |  | default for the kind |
| no_world_modes | list_of | 0 to 16 items | Base modes with no world, where rule 9's music cut does not apply. | sound-playback-and-mix |  | default for the kind |

## sound_profiles

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| sound_profiles | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| id | ident |  |  |  |  | default for the kind |
| near | number | 0.5 to 20 m | Full level within this distance (formula 3). |  |  | default for the kind |
| far | number | 1.5 to 400 m | Gone at this distance (formula 3). |  |  | default for the kind |

## sound_rooms

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| sound_rooms | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| id | ident |  |  |  |  | default for the kind |
| wet_db | number, nullable | -30 to -6 dB | Echo level; unset is no echo (rule 14). |  |  | default for the kind |
| decay_s | number, nullable | 0.2 to 4 s | Echo decay by 60 dB (rule 14). |  |  | default for the kind |
| damping | number, nullable | 0 to 1 | Echo damping, 0 bright to 1 dull (rule 14). |  |  | default for the kind |
| reverb_wet | number, nullable | 0 to 1 | By-ear override of the reverb's wet. |  |  | default for the kind |
| reverb_room_size | number, nullable | 0 to 1 | By-ear override of the reverb's room size. |  |  | default for the kind |
| reverb_predelay_ms | number, nullable | 20 to 500 ms | By-ear override of the pre-delay. |  |  | default for the kind |

## sound_options

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| sound_options | extra rows | yes | 1 |

Rows join the table `settings_options`, under that table's checks.

## sound_defs

| File id | Shape | Required | Version |
| --- | --- | --- | --- |
| sound_defs | table | yes | 1 |

| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |
| --- | --- | --- | --- | --- | --- | --- |
| id | dotted_key |  |  |  |  | default for the kind |
| group | word | one of ambience, effects, voices, interface, music |  |  |  | default for the kind |
| importance | word | one of detail, action, tell, signature, critical |  |  |  | default for the kind |
| clock | word, nullable | one of world, stage, interface |  |  |  | default for the kind |
| follows_world_speed | flag, optional (default false) |  |  |  |  | default for the kind |
| placement | word | one of flat, party, slot, placed |  |  |  | default for the kind |
| loop | flag |  |  |  |  | default for the kind |
| takes | list_of | 1 to 8 items | Takes under res://assets/audio/, dots for folders, .wav added (rule 15). |  |  | default for the kind |
| level_db | number | -24 to 6 dB |  |  |  | default for the kind |
| pitch_spread | number, optional (default 0.0) | 0 to 2 semitones |  |  |  | default for the kind |
| level_spread | number, optional (default 0.0) | 0 to 3 dB |  |  |  | default for the kind |
| profile | ref, nullable | key of table sound_profiles |  |  |  | default for the kind |
| through_walls | flag |  |  |  |  | default for the kind |
| max_instances | whole, optional (default from sound_knobs.default_max_instances) | 1 to 8 |  |  |  | default for the kind |
| min_gap | number, optional (default from sound_knobs.default_min_gap) | 0 to 2 s |  |  |  | default for the kind |
| takes_pitch | flag, optional (default false) |  |  |  |  | default for the kind |
| takes_from | flag, optional (default false) |  |  |  |  | default for the kind |
| visible_equivalent | ident, nullable |  | What shows the same on screen (rule 21). |  |  | default for the kind |
| caption_key | text_key, nullable |  |  |  |  | default for the kind |
| note | word, nullable | one of stand_in | stand_in: a stand-in take, for the sound designer to replace by ear (sound story 002). |  |  | default for the kind |

