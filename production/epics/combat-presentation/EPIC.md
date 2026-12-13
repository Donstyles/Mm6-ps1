# Epic: Combat presentation and feedback

> **Layer**: Presentation
> **GDD**: design/gdd/combat-presentation-and-feedback.md
> **Architecture Module**: `src/presentation/combat/` (Node; effect pieces, fx lights' strengths, slowed-moment requests; its marks are kit pieces under `Marks`)
> **Milestone**: 3 (The fight): "everything seen and heard in a fight"
> **Status**: Ready (parts Blocked: ADR-0014)
> **Unblocked 2026-12-13**: ADR-0002 Accepted (its parts lifted; ADR-0014 is still Proposed)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories combat-presentation`

## Overview

Combat presentation and feedback is everything a fight shows and sounds like apart from the hero plates: the sound of each act and blow, the trace of a swing, arrows and stones in flight, the ring where a spell will fall, what flies off a struck creature, the side mark, the view kick, the rare slowed moment, and the cues for a hero hurt, falling and rising. It keeps the `look` words and the fight's sound definitions (GDD Overview).

It is a pure listener (ADR-0006): it acts only on announcements, decides nothing, and draws in `f6_present`. It asks Sound by name (ADR-0012), slows the world only through Game flow's `slow` (ADR-0004), vibrates through Input (ADR-0009), and writes `ViewKick` for the render bridge (ADR-0017). Its harm chips and marks are kit pieces (ADR-0011).

What is buildable now: the listener and its records, sounds and their definitions, chips and marks, vibration, slowed moments, options and budgets. Since ADR-0002's acceptance on 2026-12-13, effect cards, fx lights, the view kick's camera write and `PictureView` are buildable too. What is drawn on or from figures (looks, flinches, footfalls) waits on ADR-0014.

Risks: Knowledge risk HIGH. One of its requirements has no Accepted record at all, and four more rest in part on ADR-0014 (see Untraced Requirements); this is the epic most exposed to the Proposed records. (Six had none before ADR-0002 was accepted on 2026-12-13.)

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0006: Event architecture | Typed past-tense signals on the narrowest base, no bus; only App connects, in one wiring order; a handler records or defers to the one `Deferrer`, drained after each phase | HIGH |
| ADR-0011: The interface layer | One `CanvasLayer` at native resolution; the kit scales its own units; every piece a `KitPiece` taking no engine input; one focus; screens bound to one mode; `describe()` for tests and the screen reader | HIGH |
| ADR-0012: Sound | One Node behind `SoundRequests`; every rule kept on our clocks; a fixed pool of voice buses with panners; the limiter on Sound's own out bus; tests use a recording `VoiceOutput` | MEDIUM |
| ADR-0009: Input | Our own action layer over raw events: one `_input` buffers, `read_input` first in `f2_input` stamps on the interface clock; contexts from Game flow; bindings are data | HIGH |
| ADR-0017: The party view | Movement owns the view's values (eye, shown and drawn poses, `ViewLease`); the render bridge alone writes the one `Camera3D`, once a frame in `f6_present` | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |
| ADR-0007: Data, configuration and text | Every knob is JSON under `assets/data/<slug>/`, read once at Boot by `DataCatalog` against schemas in code; typed sealed records; words from our own text tables behind `Text` | LOW |
| ADR-0008: Scene management and area loading | A whole place loads behind Loading; `PlaceRoot` swaps one `Place` node; `LeavePlaceTask` and `LoadPlaceTask`; every RID kept in one ledger and freed by hand | HIGH |
| ADR-0015: Settings and the options file | Options and bindings in two `user://` files, each versioned with migrations; owners' option rows as data; a lenient reader; App's `OptionsHandout` hands typed options to each owner | MEDIUM |
| ADR-0002: The rendering path | Compatibility; shaders in display values through `to_screen()`; one shadowed sun a place and at most eight shadowless omni lights held to rooms by light layers; only movers cast; the shaders' own haze; a 540-line world picture smoothed up; `RenderBridge` the one writer of camera, sun, lights and shader globals | HIGH |
| ADR-0010: Collision, bodies and navigation | The engine holds only static bodies; party and creature cylinders live in the `MoverRegistry`; every world question goes through `WorldQuery`; one `CylinderWalker`; one nav map per size class, 3 x 3 cells, first-in first-out `PathQueue` | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-feedback-001 | A pure listener: acts only on announcements, decides nothing, changes no state but Game flow slows; with `slowed_moments` Off a fight is the same blow for blow with or without it | ADR-0006 ✅ |
| TR-feedback-002 | Every picture begins whole, and every sound is asked for, in the frame of the announcement | ADR-0004, ADR-0006 ✅ |
| TR-feedback-003 | Two ways for everything that matters: every Tell-or-above sound has a named visible equal; nothing by colour, sound or movement alone | ADR-0012 ✅ |
| TR-feedback-004 | Nothing of the party drawn; nothing on or over a creature; effects are pieces with thickness and soft cards; a soft card lives `soft_card_life` 0.3 s, covers at most `soft_card_cover` 0.5 of what lies behind it, and counts as one piece of its blow, cut last (ruling R100) | ADR-0002 ✅ |
| TR-feedback-005 | Order of weight; heroes' and creatures' looks by `look` word; a pose never dropped; the flinch is Creature behaviour's, laid over the act | ❌ No ADR (ADR-0014 Proposed) |
| TR-feedback-006 | Moving lights: at most `fx_lights_max` (0 to 7, +1 never above 8) shadowless OmniLight3D; rise and fall per formula 9a, whole in the first frame (`light_start_share`) only beside a carrier drawn at full; one light a carrier, standing `light_stand_off` toward the eye and inside no body, wall or floor (ruling R100) | ADR-0002 ✅ |
| TR-feedback-007 | A wind-up sound built to its length from parts, entered late with `from`, cut by stop, crest on the release | ADR-0012 ✅ |
| TR-feedback-008 | Act began, arc, arrow, ring and burst, whiff, fizzle, broken act, shield, ready | ADR-0002 ✅ |
| TR-feedback-009 | Hit effect by quality, stuff not blood, direction, one hit sound a frame for many blows, reeling and dying | ADR-0002 ✅; part rests on ADR-0014 (Proposed): Blocked |
| TR-feedback-010 | Harm chips (reading face, bracketed for glancing and ticks, title face for telling, summed per creature per frame) and edge marks (in the edge frame, over a tall message) | ADR-0011 ✅ |
| TR-feedback-011 | Sound of the blow, cries, creature sounds, rank by pitch | ADR-0012 ✅ |
| TR-feedback-012 | Vibration: one at a time, stronger replaces weaker, length on the interface clock, through Input | ADR-0009 ✅ |
| TR-feedback-013 | Hero staggered, bands (once per entry, `band_cue_gap`), falls (one `hero.fall` for two), rising, hard landings | ADR-0006, ADR-0012 ✅ |
| TR-feedback-014 | What a creature's release leaves (fan, shot, stamp ring); conditions on a creature's body, on the read tag and by ear | ADR-0002 ✅; part rests on ADR-0014 (Proposed): Blocked |
| TR-feedback-015 | The list of sounds as data: 142 definitions, caption keys `sound.<name>`, per-hero and cross-name limits kept by the asker, `min_gap` 0 on per-hero cues | ADR-0012 ✅ |
| TR-feedback-016 | Budgets: 96 pieces, 12 hit effects, drawing at most 1.0 ms; press to wind-up sound leaving the game within 50 ms | ADR-0013 ✅ |
| TR-feedback-017 | Slowed moments only through Game flow's `slow`, three cases, `slow_gap`, under the option | ADR-0004, ADR-0006 ✅ |
| TR-feedback-018 | Bright effects: no whole-picture flash; `flash_max` a second; dim over `bright_cover_max` of the picture; dim while over a creature's tell as seen from the eye, judged each frame; light follows | ADR-0017, ADR-0002 ✅; part rests on ADR-0014 (Proposed): Blocked |
| TR-feedback-019 | Four options, stored by Settings | ADR-0007, ADR-0015, ADR-0017 ✅ |
| TR-feedback-020 | Clocks: world-clock pieces and lights, interface-clock marks, chips, kick, vibration; still under a panel, marks and chips removed; nothing under a sheet or staged; cleared on area change | ADR-0004, ADR-0008, ADR-0011, ADR-0012 ✅ |
| TR-feedback-021 | The account of a blow (words; read on a plain panel off the system menu); developer overlays in non-release builds only | ADR-0007, ADR-0011, ADR-0013 ✅ |
| TR-feedback-022 | Nothing saved | ADR-0005 ✅ |
| TR-feedback-023 | View kick: moves the picture only; acts and Interaction aim from the unkicked view; largest of a frame, capped `kick_max`, on the interface clock, under `view_kick` | ADR-0017 ✅ |
| TR-feedback-024 | Creature footsteps: from Figures' footfalls of the frame, 31 asks Sound for the step of the ground kind under the creature, placed at it; no new name | ADR-0010, ADR-0012 ✅; part rests on ADR-0014 (Proposed): Blocked |

**Requirements covered by Accepted ADRs**: 23 / 24 (4 of them with a part resting on a Proposed record, listed under Blocked parts; 18 / 24 before ADR-0002 was accepted on 2026-12-13)

### Untraced Requirements

- TR-feedback-005: its only decision is ADR-0014, still Proposed. Its story is Blocked on that record.

Traced since 2026-12-13 (ADR-0002 Accepted): TR-feedback-004, -006 and -008 are wholly covered by ADR-0002; TR-feedback-009 and -014 are covered by ADR-0002 for their effects, and their figure parts (flinch, reeling, limp, dazed pose) still rest on ADR-0014 (Proposed): Blocked.

⚠️ 1 requirement in Combat presentation and feedback has no Accepted ADR (6 before ADR-0002 was accepted on 2026-12-13). Its story will be written Blocked on ADR-0014. Run `/architecture-decision` first if they need a decision, or go on and accept the gap. (Decision for this run: the gap is accepted; each is Blocked on its named record, which the roadmap's Milestone 1 exit requires accepted.)

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- Looks and flinches on figures, and creature footsteps from Figures' footfalls: **Blocked until ADR-0014 is accepted**.
- Effect cards, fx lights, the view kick's camera write and `PictureView`: **Unblocked 2026-12-13: ADR-0002 Accepted** (ADR-0017 D5, D6; ADR-0005 D9 stage 10 (d); manifest 2026-12-13.2, Blocked Until Accepted). Stories for them can now be written.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/combat-presentation-and-feedback.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
