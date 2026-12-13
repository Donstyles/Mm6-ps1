# Story 004: The title looks like a thing lying on a table, as the art bible describes, at every supported shape

> **Epic**: Title screen
> **Status**: Ready
> **Layer**: Presentation (`src/ui/screens/title/`)
> **Type**: UI
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The art bible's Section 7 makes every piece a made thing of the world (oak, old brass, vellum, leather) under one light from the upper left, with a soft shadow, and gives three voices: the title face (a flared roman with an uncial flavour, never blackletter), the hand face for choices, the reading face for notes. The interaction pattern library's **Sheet** is "a thing lying on a table": the table top runs to the canvas edges, the content sits in the sheet frame, the HUD is hidden. Focus is a brass hand laid beside the words with madder ink and a pen stroke under them; unavailable is faded ink struck through (`prototypes/interface-mockup/README.md`; IF rule 7). Shape language: jointed rectangles with chamfered corners, worked edges, never foliage (Section 3, interface shape grammar). This is the first screen the owner sees in the game; no typeface is chosen yet, so the faces and materials are kit story 004's stand-ins.

**GDD**: `design/gdd/interface-foundation.md` (rules 1 to 3, 7, 10, 35); `design/art/art-bible.md` (Section 7, Art view; Section 3, Interface shape grammar); `design/ux/interaction-patterns.md` (Sheet; Brass Hand Focus; Unavailable Piece with Reason; Reason Line)
**Requirement**: `TR-title-004`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 2: the kit multiplies its own units by `ui_scale`, lettering in whole pixels, art painted at 12 px a unit and drawn smaller with mipmaps. Decision 3: every piece draws from `KitLook` (`ui_look.json`). Decision 10: pictures are taken at 1280x720, 1366x768, 1680x1050, 1920x1080, 2560x1080 and 3840x2160 and kept in `production/qa/evidence/`; a person looks at them.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. The world picture (ADR-0002, Accepted 2026-12-13) is not drawn under a sheet. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0011 HIGH; screenshots need a display (Xvfb or a real machine): `.claude/docs/run-and-observe.md`.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: the look comes from `ui_look.json` through the catalog as `KitLook`; textures use mipmaps with `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`. (ADR-0011 D3, Guidelines)
- Required: screenshots are taken at the listed resolutions and kept in `production/qa/evidence/`. (ADR-0011 D10; ADR-0013 D11)
- Forbidden: root stretch, `content_scale_factor`, MSDF fonts. (ADR-0011 Alternatives)

---

## Acceptance Criteria

*From the art bible Section 7, the Sheet pattern and Interface foundation rules 2, 7 and 35:*

- [ ] **GIVEN** the real game launched windowed with `commands.run` at 1280x720, then at 1920x1080 and 2560x1080, **WHEN** the title has been on screen for at least 60 frames and a screenshot is taken at each size, **THEN** each retained screenshot in `production/qa/evidence/title-screen-story-004-title-look/` shows the table top reaching all four edges of the window with no bars, the content inside the sheet frame (centred, letterboxed only by table top at 2560x1080), the game's name in the title face, the three entries in the hand face, the brass hand and madder stroke on "new game" only, "new game" and "load" in faded ink struck through, the reason line in the reading face, no HUD piece and no world pixel; and the art director's sign-off note in the same folder records that the screen reads as a made thing of the world and uses no blackletter or gold title lettering.

---

## Implementation Notes

- Run and capture per `.claude/docs/run-and-observe.md` (launch, wait 60 frames or more, capture, `Read` the PNG, keep it).
- The table top is the sheet's ground drawn to the canvas edges; the content is laid in the sheet frame (formula 3), so the same layout holds on 16:9, 16:10, 21:9 and 4:3.
- Kit story 004's stand-in faces and materials are named in the sign-off note as stand-ins; the owner's choice of faces replaces them without a code change (rows in `ui_look.json`).
- The same screenshot at 1280x720 is the one Boot story 014 keeps.

---

## Out of Scope

- Title music and an opening picture: system 37 Music and system 35's GDD.
- Motion on arrival: kit story 017.

---

## Files

- `src/ui/screens/title/title_screen.tscn`
- `production/qa/evidence/title-screen-story-004-title-look/01-title-1280x720.png`, `02-title-1920x1080.png`, `03-title-2560x1080.png`, `sign-off.md`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: the three retained screenshots and the sign-off note in `production/qa/evidence/title-screen-story-004-title-look/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/title-screen/story-003-title-entries-unavailable-with-reasons.md`; `production/epics/interface-kit/story-004-shipped-look-with-stand-in-faces-and-materials.md`, `production/epics/interface-kit/story-012-sheet-frame-on-screen.md`; `production/epics/boot-and-composition-root/story-014-stage-10-sound-and-kit-show-the-title.md` (the real Boot draws it)
- Unlocks: None

### Carried in from interface-kit story 013 (2026-12-13)

The title's first letter in madder (GDD rule 35) is built here, with the art-bible look.
