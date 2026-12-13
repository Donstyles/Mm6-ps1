# Story 003: The kit's data files are checked at load, and a piece lettered in a pair rule 7 does not hold is refused

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The kit's look (textures, nine-slice margins, shadows, faces, rule 7's inks), its knobs and its three player options are data. `KitLook` is built at stage 10 from sealed rows the catalog reads with the kit's schema; there is no loader of the kit's own. A row that letters a usable line in faded ink, or cuts lettering in old brass, breaks rule 7's state signs and is refused at start-up.

**GDD**: `design/gdd/interface-foundation.md` (rule 7's ink table; rule 38's letters; Tuning Knobs; AC-09)
**Requirement**: `TR-ui-005`, `TR-ui-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0007: Data, configuration and text; ADR-0015: Settings and the options file
**ADR Decision Summary**: ADR-0011 Decision 3: `KitLook` is built at stage 10 from `assets/data/ui/ui_look.json` through `DataCatalog` with `kit_look_schema.gd`; per kind and state the texture, margins in units and source pixels, tile or stretch, shadow, faces, inks, `pointer_size`. Decision 2 rule 4: `ui_options.json` declared `extra_rows_file(&"ui_options", 1, true, &"settings_options")` with `ui.text_size`, `ui.plain_lettering`, `ui.motion`, each default only in its row. Decision 9: faces must cover rule 38's letters, checked at Boot with `Font.has_char`.
**ADR Version**: ADR-0011 2026-12-13; ADR-0007 2026-12-12; ADR-0015 2026-12-13
**ADR status check**: all Accepted. ADR-0015's ADR-0003 dependency covers only its write method. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic); LOW for the data part
**Engine Notes**: `Font.has_char` on a dynamic outline face (not MSDF).

**Control Manifest Rules (Presentation, ADR-0011; Foundation, ADR-0007)**:
- Required: the look comes from `ui_look.json` through the catalog as `KitLook`. (ADR-0011 D3)
- Required: data lives in `assets/data/ui/`; typed sealed records. (ADR-0007 D1, D7)
- Forbidden: a Theme resource in a kit piece. (ADR-0011 D2, D3)

---

## Acceptance Criteria

*From Interface foundation AC-09 and ADR-0011 Decisions 2, 3 and 9:*

- [ ] **GIVEN** the kit's schemas and test data on a `MemoryDataSource`, **WHEN** `load_all` runs, **THEN** good rows become sealed `KitLookEntry`s and a sealed kit knobs record; a row lettering a usable line in faded ink, or lettering cut in old brass, is refused and reported; a face that lacks one of rule 38's letters is reported by the Boot check; and the three `ui.*` option rows reach `settings_options` with their defaults.

---

## Implementation Notes

- `src/ui/kit/kit_look_schema.gd`, `kit_look.gd`, `kit_look_entry.gd`, `kit_knobs.gd` (every Design knob of the GDD's Tuning Knobs with its safe range: `canvas_h` limits, `edge_margin`, `nav_side_weight`, `pointer_wake`, `drag_start`, `notice_queue_max`, `message_lines_max`, `settle_dist`, `arrive_time`, `scroll_lead`, `wheel_rows`, `scroll_rate`, `held_world_dim`, `device_swap_time`).
- Rule 7's allowed (state, ink) pairs are a const table in the schema, so the check and the code agree.

---

## Out of Scope

- Story 004: the shipped files and stand-in art. Story 006: building `KitLook` at stage 10.

---

## Files

- `src/ui/kit/kit_look_schema.gd`, `src/ui/kit/kit_look.gd`, `src/ui/kit/kit_look_entry.gd`, `src/ui/kit/kit_knobs.gd`
- `tests/support/factories/kit_look_rows.gd`
- `tests/unit/ui/ui_look_data_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_look_data_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-011-every-schema-builds-clean.md`; `production/epics/settings-and-options/story-001-option-rows-are-checked.md`
- Unlocks: `production/epics/interface-kit/story-004-shipped-look-with-stand-in-faces-and-materials.md`

**Lead rulings, 2026-12-13 (from the builder's reading of 001-002):**
- The data layer has no free-text field kind. A look row's `note` is a word ident (`final` or
  `stand_in`); texture and face files are idents resolved by one fixed path rule in code, not
  stored paths.
- Faces and inks may live in their own `assets/data/ui/ui_faces.json` and `ui_inks.json` beside
  `ui_look.json` if that keeps each schema small.
- Rule 38's letter list, until the GDD names one: printable ASCII, Latin-1 Supplement and Latin
  Extended-A (U+0020 to U+017F, less control characters). A one-line addition to
  interface-foundation.md is owed.
- `ui.text_size` "often unset": the settings word option gets the default word `auto`, meaning
  the player has not chosen; formula 5 picks the size while it reads `auto`.
