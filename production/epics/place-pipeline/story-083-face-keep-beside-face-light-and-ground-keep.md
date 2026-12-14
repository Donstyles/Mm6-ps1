# Story 083: `face_keep` written beside `face_light` on every collision chunk, and `ground_keep` in the figure shader, so a figure's dark side sits near the baked shade around it

> **Epic**: Place pipeline
> **Status**: Blocked (until ADR-0014 is Accepted and the figure shader is built)
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`, `src/world/`); the figure side in the Figures epic's code
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (written by the producer 2026-12-14 from the technical director's rulings)

## Context

ADR-0014 amendment 2026-12-14 (second), "a figure's form floor takes the ground's keep", written for ADR-0001's ask (Decision 6 revised 2026-12-14, Asks of other records, row ADR-0014) and place-pipeline story 079 lead ruling 4. Story 079 baked `sun_keep` per corner for cells and parts, and left the per-face keep for figures out ("this story does not write a per-face keep beside `face_light`").

The amendment, in force when ADR-0014 is Accepted:
- **Decision 4, the form term.** The sun side's floor is the `sun_keep` of the ground under the figure's feet, not the place's `shadow_keep`: `a = mix(mix(vec3(1.0), ground_keep, form_depth), vec3(1.0), w)`. In sun the shade side keeps at least `mix(1, ground_keep, form_depth)`, never below `ground_keep` while `form_depth` lies in 0 to 1. The cover term `b` is unchanged: `form_floor_cover` (0.55) is still clamped at load to at least `shadow_keep`.
- **Decision 2, where the keep comes from.** The bake writes `face_keep: PackedByteArray` beside `face_light` on every collision chunk, 12 bytes a face in the shape's face order, per corner RGBA8 with rgb the corner's `sun_keep` in 1/255 steps (a unused, 255). `GroundLight.sample` interpolates it with the same barycentric weights as the light, `FigureLight` eases it with the light (`figure_light_ease`), and "no light" keeps the last. A figure built or jumped with no hit kept, and a flier, takes `shadow_keep`. ADR-0008's `ChunkLight` gains `face_keep` (an ask of that record).
- **To the shader**: instance uniform `ground_keep: vec3` beside `baked_light` and `sun_share` (3 of the 16 a shader allows), set only when it moved by more than 1/255. It counts against `instance_uniform_max`: 24 animated figures add 24.
- **Cost**: 12 bytes a collision face, 2.4 MB for a 200,000-face place, beside `face_light`'s same figure; one more interpolation per lookup.
- **Decision 9 is unchanged**: the patch multiplies by `shadow_keep` (ADR-0002 amendment 2026-12-14 (fourth)).

**Why Blocked.** ADR-0014 is Proposed (its Status line; the Figures epic is Blocked on it, and the owner turned down the first creature on 2026-12-13). Its amendment is "in force when it is Accepted". `GroundLight`, `FigureLight` and the figure shader do not exist (`src/render/shaders/` holds no figure shader). The bake half alone (`face_keep` on chunks) would write data nothing reads; it is held with the figure half so both land together. Unblock when ADR-0014 is Accepted and the Figures epic's figure-shader story is built.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in. The visual target is the art bible's Section 2 ("one soft shadow language in the frame").
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0014: Figures, Decisions 2 and 4, amendment 2026-12-14 (second); ADR-0001 Decision 6 (revised 2026-12-14, `sun_keep` per corner); ADR-0008 Key Interfaces `ChunkLight` (the ask); ADR-0002 amendment 2026-12-14 (fourth)
**ADR Decision Summary**: `face_keep` (12 bytes a face, per corner rgb `sun_keep`) beside `face_light`; sampled and eased with the light; `ground_keep` an instance uniform set only on a change over 1/255; the form term's floor is `ground_keep`; the cover term and the patch keep `shadow_keep`.
**ADR Version**: ADR-0014 2026-12-13 (Proposed), amended 2026-12-14 (second); ADR-0001 accepted 2026-12-14, revised 2026-12-14
**ADR status check**: ADR-0014 **Proposed**: Blocked. ADR-0001 and ADR-0002 Accepted. ADR-0008's `ChunkLight` line is an ask of that record, not yet written into it.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: instance uniforms under Compatibility count against `instance_uniform_max` (`assets/data/render/render_knobs.json`, 200; `InstanceSlots`); check every engine name against `docs/engine-reference/godot/` when the figure shader's story fixes its form.

**Control Manifest Rules (Foundation, places; Rendering (ADR-0002))**:
- Required: baked output is build output in `assets/baked/` and never edited by hand; the bake is deterministic. (ADR-0001 D10, Guidelines)
- Forbidden: never darken a point past its keep. (ADR-0002 Guidelines)
- Required: `shadow_keep` is never typed into a scene or a knob. (ADR-0002 Guidelines)
- The figure shader's rules come with ADR-0014's acceptance and the manifest revision that carries it.

---

## Acceptance Criteria

- [ ] **GIVEN** a baked place, **THEN** every collision chunk that carries `face_light` carries `face_keep`, 12 bytes a face in the shape's face order, per corner rgb the corner's `sun_keep` in 1/255 steps (the same value story 079 packs into `CUSTOM1`) and a 255; a `body_only` chunk carries neither; the same sources baked twice give the same bytes.
- [ ] **GIVEN** `CellChunk` and `ChunkLight`, **THEN** each gains `face_keep` beside `face_light`, filled once at load (never per frame), read-only to readers.
- [ ] **GIVEN** `GroundLight.sample` at a hit, **THEN** it returns the keep interpolated with the same barycentric weights as the light; `FigureLight` eases it with the light over `figure_light_ease`; a lookup with no light keeps the last keep; a figure built or jumped with no hit kept, and a flier, takes `shadow_keep`.
- [ ] **GIVEN** a figure, **THEN** its shader's instance uniform `ground_keep` is set only when the keep moved by more than 1/255, and the form term reads `a = mix(mix(vec3(1.0), ground_keep, form_depth), vec3(1.0), w)`; the cover term `b` is unchanged and `form_floor_cover` is still clamped at load to at least `shadow_keep`; 24 animated figures stay within `instance_uniform_max`.
- [ ] **GIVEN** gate court and a figure standing half in the rampart's baked shadow and half in sun (story 018's seventh eye), **THEN** a picture check shows the figure's shade side at least `ground_keep` of its sun side and within the art-director's bound of the baked shade beside its feet; the still is retained and the art-director signs it.
- [ ] **GIVEN** a 200,000-face place, **THEN** the held memory added by `face_keep` is recorded (about 2.4 MB) and the place stays within ADR-0013's 512 MB held place.

---

## Implementation Notes

- `face_light_of(mesh, t)` in `tools/place/bake/collision_bake.gd` writes `face_light`; `face_keep` is written beside it from `BakeMesh.corner_keep` (story 079), in the same face order.
- The figure half (`GroundLight`, `FigureLight`, the shader) is the Figures epic's code; this story's builder writes its lines there only as that epic's story and lead allow, as EPIC lead ruling 22 did for `PieceCuller`. If the Figures epic's own figure-shader story takes the shader lines, this story keeps the bake, `CellChunk` and `ChunkLight` halves and the picture check, and the split is recorded.
- ADR-0008's `ChunkLight` row gains `face_keep` by that record's next revision (the ask); World structure's file `src/world/chunk_light.gd` is touched with its lead's sign-off.

---

## Out of Scope

- The patch under cover (Decision 9, unchanged; story 082 measures it).
- Figures epic stories other than the shader lines named here.

---

## Files

- `tools/place/bake/collision_bake.gd`, `src/world/place_data/cell_chunk.gd`, `src/world/chunk_light.gd`, `src/world/loaded_place.gd`
- the Figures epic's `GroundLight`, `FigureLight` and figure shader (not yet written)
- `tests/unit/places/place_collision_test.gd` (or the chunk test story 012 wrote), a figure light unit test, a figure picture check
- `production/qa/evidence/place-pipeline-story-083-face-keep-and-ground-keep/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: Blocked; written by the producer as a subagent with no Agent tool; run /qa-plan when unblocked.)

---

## Test Evidence

**Story Type**: Logic (with a picture check)
**Required evidence**: the chunk and figure-light unit tests passing under `bash tests/run.sh`; the figure picture check passing with its still retained and signed.
**Status**: [ ] Not yet created (Blocked)

---

## Dependencies

- **Blocked by**: ADR-0014 Accepted (owner, or the technical director on the owner's explicit confirmation); the Figures epic's figure shader, `GroundLight` and `FigureLight` built (no story written; that epic is Blocked on ADR-0014)
- Depends on: `production/epics/place-pipeline/story-079-shadow-tone-per-corner.md` (Complete; `corner_keep`), `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md` (`face_light`)
- Unlocks: none
