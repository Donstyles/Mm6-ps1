# Story 001: Movement's knobs, view knobs, stat rows and option rows are data, checked at Boot, and a value outside its range or a failed cross check is refused

> **Epic**: Party movement and the party view
> **Status**: Complete (2026-12-13)
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Every number the walk and the view use comes from data (coding standards; ADR-0018 D1; ADR-0017 D9). `ViewKnobs` already exists as a sealed record (made by period-rendering story 005 under that epic's lead ruling 14, "Movement's story adds its schema, its file and its cross checks"). This story adds the rest: the schema and file for `ViewKnobs`, Movement's own tuning record, the party's `BodyKnobs` for `CylinderWalker`, the `party_walk_speed` stat rows handed to Heroes and party, and the two option rows with `ViewOptions`.

**GDD**: `design/gdd/party-movement-and-camera.md`, Tuning Knobs; rules 1, 5, 19; Formulas 1 to 8.
**Requirement**: `TR-movement-001` (the cylinder's size), `TR-movement-014` (`view_fov` 50 to 75, drawn from 0.1 m), `TR-movement-004` (the stat's base, lowest and highest)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0017: The party view (Decision 9); ADR-0010: Collision, bodies and navigation (Decision 14, `BodyKnobs`); ADR-0007 (data forms, `check_across`); ADR-0015: Settings and the options file (Decision 8, option rows)
**ADR Decision Summary**: ADR-0017 D9: `ViewKnobs` in `assets/data/movement/movement_view.json` with safe ranges and five cross checks at Boot; options `movement.view_fov` (50 to 75, default 60) and `movement.view_bob` (default on) as rows of `movement_options.json`, reaching Movement only through `OptionsHandout` as `ViewOptions`. ADR-0010: `BodyKnobs` (radius, height, step_height, max_slope_deg, ground_probe_step, slide_speed, air_control, fall_accel, fall_speed_max, steer_in_air, pieces_max 20 for the party).
**ADR Version**: ADR-0017 2026-12-13; ADR-0010 2026-12-13 (amendments to 2026-12-14); ADR-0007 2026-12-13; ADR-0015 2026-12-13
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5) and explicit returns on typed overrides (4.7, ADR-0018 G11). No engine API beyond the data reader.

**Control Manifest Rules (Core, The party view; Foundation, Data and text)**:
- Required: view knobs live in `assets/data/movement/movement_view.json` with `check_across`; options come through the handout. (ADR-0017 D9)
- Required: every file under `assets/data/` is claimed by a Schema registered at Boot. (ADR-0001 amendment 2026-12-14 (b))
- Forbidden: a default coded anywhere but the option rows (ruling 25).

---

## Acceptance Criteria

- [x] **GIVEN** the shipped `movement_view.json`, **WHEN** it is read through its Schema, **THEN** `ViewKnobs` is sealed with the record's starting values (`eye_height` 1.6, `pitch_limit_deg` 75, `view_return_time` 0.3, `step_smooth_time` 0.08, `bob_height` 0.03, `step_length` 1.5, `land_dip_max` 0.12, `land_dip_time` 0.2, `dip_start_speed` 4, `view_near` 0.1, `view_far` 1000, `view_aspect_max` 4.0); **GIVEN** `view_near` 0.0, or `view_return_time` 0, or `view_far` 50 (not above `view_near x 1000`), **THEN** the file is refused, naming the failed check.
- [x] **GIVEN** the shipped `movement_tuning.json`, **THEN** a sealed `MovementKnobs` holds every Tuning Knobs value of the GDD that is Movement's own (`turn_speed_yaw`, `turn_speed_pitch`, `mouse_degrees`, `back_factor`, `speed_floor`, `careful_factor`, `accel_time`, `stop_time`, `wade_depth`, `wade_factor`, `shove_delay`, `shove_factor`, `push_speed_max`, `push_decay_time`, `platform_speed_max`, `safe_ground_time`, `stuck_return_time`, `place_search`, `return_fade`) and the party's `BodyKnobs` (`radius` 0.4, `height` 1.8, `step_height` 0.4, `max_slope_deg` 40, `ground_probe_step` 0.1, `slide_speed` 4, `air_control` 0.3, `fall_accel` 22, `fall_speed_max` 30, `steer_in_air` true, `pieces_max` 20); **GIVEN** any value outside its GDD safe range, **THEN** the file is refused naming that knob.
- [x] **GIVEN** `ground_probe_step` 0.2 and `max_slope` 40 (0.168 m) the file passes; **GIVEN** values whose `ground_probe_step x tan(max_slope)` is not under `step_height`, **THEN** it is refused (rule 9, ruling R50); **GIVEN** `body_height - eye_height - bob_height < view_near / cos(37.5 deg)` or `body_radius <= view_near x sqrt(1 + (1 + view_aspect_max^2) x tan^2(37.5 deg))` across the two files, **THEN** Boot refuses (ADR-0017 D9's two body checks).
- [x] **GIVEN** `movement_stats.json`, **THEN** it gives Heroes and party one row for `party_walk_speed` (bearer the party, tier 3, base 5.0, lowest 1.5, highest 9.0, step 0.01); **GIVEN** `movement_options.json`, **THEN** `ViewOptions.from_options` on a `FixedOptions` with the rows' defaults gives `view_fov` 60 and `view_bob` true, and the ids `movement.view_fov` and `movement.view_bob` are spelled only in `view_options.gd`.

---

## Implementation Notes

- Follow the shape of `CollisionKnobs` and `collision_schema.gd` (`src/core/world_query/`) and `ViewKnobs.from_row` (already built). Keep `ViewKnobs` as it is; add `movement_schema.gd` beside it.
- `BodyKnobs` is ADR-0010's class: if world-queries story 016 has not made it when this story starts, make it in `src/core/world_query/body_knobs.gd` exactly as Key Interfaces gives it (first story needing it makes it, as period-rendering lead ruling 14 did for `ViewPose`).
- No jump figure: rule 8 says the party cannot jump. ADR-0020's `pvs_jump_rise` is compared against Movement's figure by the bake; Movement's figure is 0 and lives nowhere (see EPIC.md producer decision 6).

---

## Out of Scope

- Registering the Schemas at Boot (story 015). Option storage (Settings epic).

---

## Files

- `src/gameplay/movement/movement_schema.gd`, `movement_knobs.gd`, `view_options.gd`; `src/core/world_query/body_knobs.gd` (if absent)
- `assets/data/movement/movement_view.json`, `movement_tuning.json`, `movement_stats.json`, `movement_options.json`
- `tests/unit/movement/movement_knobs_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Each criterion is one or more unit tests over `MemoryDataSource` rows. Edge cases the tests must include: each cross check failed alone; a knob exactly at each end of its safe range passes; a missing knob is refused, not defaulted.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/movement/movement_knobs_test.gd`, must exist and pass under `bash tests/run.sh`.
**Status**: [x] Created and passing: `bash tests/run.sh tests/unit/movement/movement_knobs_test.gd`: 22 passed, 0 failed (2026-12-13).

- Seen failing: suite did not load (`MovementSchema`, `MovementKnobs`, `BodyKnobs`, `MovementStatRow`, `ViewOptions` not declared), 2026-12-13.
- Deliberate break: corner check weakened to `if float(radius) < corner - 0.01` in `movement_schema.gd`: `test_a_body_narrower_than_the_near_planes_corners_stops_boot` and `test_each_body_check_fails_alone_and_reads_the_fov_top_from_the_option_row` failed (20 passed, 2 failed); restored, 22 pass.

### Build notes

Files: `src/gameplay/movement/movement_schema.gd`, `movement_knobs.gd`, `body_knobs.gd`, `movement_stat_row.gd`, `view_options.gd`, `schema.md` (written by `tools/data/write_schema_docs.gd`); `assets/data/movement/movement_view.json`, `movement_tuning.json`, `movement_stats.json`, `movement_options.json`; `tests/unit/movement/movement_knobs_test.gd`, `movement_fixtures.gd`.

Choices made (2026-12-13, builder):
- The cross checks the ranges already keep (`view_near > 0`, `view_return_time > 0`, `view_far > view_near x 1000`, rule 9's probe check) are row checks, also run alone in the test with every other value good. Out-of-range values (AC's `view_near` 0.0, `view_return_time` 0, `view_far` 50) are refused by the range, naming the knob.
- The two body checks read `h` from the `hi` of the `ViewOptions.FOV_ID` option row, so the fov range has one home; no row refuses.
- `movement_tuning.json` holds the body under the GDD's names (`body_radius`, `max_slope`, ...); `MovementKnobs.body` is the `BodyKnobs` built from them. `pieces_max` is held to 20..20 (TR-movement-018's bound is worked from 20). `steer_in_air` is a flag.
- The stat row's `step` is a word (`hundredths` = 0.01, `step_size()`), as ADR-0007's TR-party-008 row says; `party_walk_speed` is also held to the GDD's `walk_speed_base`/`min`/`max` ranges by a row check.

Lead ruling needed: `BodyKnobs` is ADR-0010's class for `src/core/world_query/body_knobs.gd`; it was made in `src/gameplay/movement/body_knobs.gd` because this builder may edit only Movement's folder. Move the file (and its .uid) there; the class name does not change.
Lead ruling needed: Heroes and party's `StatDef` does not exist; `movement_stats.json` rows are sealed `MovementStatRow` records (name, bearer, base, base_value, lowest, highest, step, tier, owner). When `StatDef` is built, `MovementSchema` makes `StatDef` rows and `MovementStatRow` goes.
Lead ruling needed: register the schema at Boot. In `src/app/boot_stages.gd`, `shipped_schemas()` becomes:
`	return [CoreSchema.new(), FlowSchema.new(), SettingsSchema.new(), InputSchema.new(),
			KitLookSchema.new(), SoundSchema.new(), HitsSchema.new(), CollisionSchema.new(),
			RenderSchema.new(), CreaturesSchema.new(), MovementSchema.new()]`
Until then `tests/integration/settings/settings_shipped_options_test.gd::test_each_from_options_reads_only_ids_that_exist_and_every_row_of_its_owner` fails ("ViewOptions reads ids with no row", and a script error from `int(null)` in `FixedOptions`), and Boot reports `assets/data/movement/*` as unclaimed.

---

## Dependencies

- Depends on: none in this epic. Uses `ViewKnobs` (built), ADR-0007's Schema (data-and-text epic, built), `FixedOptions` (tests/support/fakes/).
- Unlocks: every other story in this epic.
