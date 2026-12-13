# Story 004: The shipped kit data loads clean, with stand-in faces and materials marked as stand-ins

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; data under `assets/`)
> **Type**: Config/Data
> **Estimate**: M
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The kit cannot draw the title without faces and painted art, and none is in the repository: the art bible records that "no typeface has been chosen or drawn", and the interface mock-up's faces and materials were read from folders outside the project. Under the owner's standing leave the producer takes the recommended option: ship the mock-up's own stand-ins (five Google Fonts families under the SIL Open Font License; CC0 photographs from Poly Haven and ambientCG), each with its licence file read and kept, so the owner's choice of faces later replaces rows, not code. The art director fills `ui_look.json` (ADR-0011 Decision 3).

**GDD**: `design/gdd/interface-foundation.md` (rules 6, 7, 35, 38; Visual/Audio Requirements; Tuning Knobs); `design/art/art-bible.md` (Section 7; Section 8, Asset Standards)
**Requirement**: `TR-ui-005`, `TR-ui-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0011 Decision 2 rule 5: art painted at 12 px a unit, only drawn smaller, mipmaps, `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`; rule 3: dynamic outline faces, not MSDF, importer defaults. Decision 3: `ui_look.json` per kind and state. ADR-0007: every knob is JSON under `assets/data/<slug>/`.
**ADR Version**: ADR-0011 2026-12-13; ADR-0007 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: Texture import with mipmaps on; font import as dynamic outline (MSDF off).

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: textures use mipmaps with `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`. (ADR-0011 Guidelines)
- Forbidden: MSDF fonts. (ADR-0011 Alternatives)

---

## Acceptance Criteria

*From ADR-0011 Decisions 2 and 3, the art bible Section 7 and the epic's Milestone 1 scope:*

- [ ] **GIVEN** the shipped `assets/data/ui/ui_look.json`, `ui_knobs.json` and `ui_options.json`, three stand-in faces (title, hand, reading) with their OFL licence files, and CC0 stand-in materials for the sheet's table top, a plate, a choice in its five states, the reason line and the brass hand, **WHEN** the real game boots headless with `commands.smoke`, **THEN** every kit file loads with no report, every face passes rule 38's letter check, every texture is imported with mipmaps, every look row that uses a stand-in says so in its `note`, and the smoke check passes.

---

## Implementation Notes

- Faces (stand-ins from `prototypes/interface-mockup/README.md`): title Eagle Lake, hand Quintessential, reading IM Fell English (and IM Fell English SC for lettering cut in brass). Materials: oak `wood_table_worn`, brass `Metal007`, vellum `Paper002`. Read each licence before adding it; keep it beside the file.
- Paths: `assets/ui/faces/<family>/`, `assets/ui/materials/<name>/`; the look rows name them by `res://` path.
- Every knob starts at the GDD's starting value; no number in code.

---

## Out of Scope

- Pictures for button prompts (story 027) and the pointer (story 019): later rows.
- The owner's chosen faces and painted art: the art director's, replacing rows.

---

## Files

- `assets/data/ui/ui_look.json`, `assets/data/ui/ui_knobs.json`, `assets/data/ui/ui_options.json`
- `assets/ui/faces/` (three families with `OFL.txt`), `assets/ui/materials/` (with licence notes)
- `production/qa/smoke-[date].md`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**: smoke check pass (`production/qa/smoke-*.md`).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-003-kit-look-rows-are-checked.md`
- Unlocks: `production/epics/interface-kit/story-007-plates-labels-and-choices-in-five-states.md`, `production/epics/title-screen/story-004-title-look-follows-the-art-bible.md`

**Lead rulings, 2026-12-13:**
- No font files are in the repo and nothing is downloaded. The stand-in face for every voice is
  the engine's built-in fallback font (`ThemeDB.fallback_font`), which covers U+0020 to U+017F.
  The real faces are the art director's and owner's call later; rows are marked `stand_in`.
- "Boots with no report" needs the kit's schemas registered at Boot stage 2: the builder of this
  story is cleared to add them to `src/app/boot_stages.gd` stage 2 when no other builder holds
  that file.
