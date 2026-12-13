# Story 038: The warm-up compiles the cards' own-values shaders, so no card compiles a shader in play

> **Epic**: Period rendering
> **Status**: Complete
> **Layer**: Core (`src/render/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-13 (built)

## Context

Story 025 built `WarmUpTask` and its list of shaders. Story 024 added the cards' own-values shaders (`spatial_fx_card_add_own`, `spatial_fx_card_mix_own`) used past `instance_uniform_max`. They are not on the warm-up list, so the first card past the cap could compile its shader during play, breaking ADR-0002 Validation 7. Found by the technical director on 2026-12-14 (ADR-0002 amendment, one air).

## Acceptance Criteria

- [x] **GIVEN** the warm-up list, **THEN** it names every `.gdshader` under `src/render/shaders/` that a material can use in play, the own-values card shaders and `spatial_env_far` among them. A test lists the folder and fails, naming the file, on any shader missing from the list that is not on a named skip list.
- [x] **GIVEN** the warm-up run, then one more card than `instance_uniform_max` spawned in the next frame, **THEN** no shader compiles in that frame, as the engine's compile count reads.

## Files

- `src/render/warm_up_source.gd` (or wherever story 025 keeps the list), `tests/integration/render/`

## Test Evidence

**Status**: [x] Created. `tests/integration/render/render_warm_up_shader_list_test.gd` (5 tests) passes under `bash tests/run.sh render_warm_up`, with story 025's `render_warm_up_task_test.gd` (6 tests, counts updated). `tests/picture/render_warm_up_own_shaders_picture.gd` passes under `bash tests/picture/run_picture.sh render_warm_up_own_shaders` (4 checks, Compatibility) and the advisory `--renderer mobile` run (Mobile and Forward+, 3 checks each). `render_check.sh` and `spine_check.sh` clean; all 271 `render` tests pass.

## Dependencies

- Stories 024 and 025 (Complete).

## Completion Notes

Built 2026-12-13. Status **Complete**.

### What was built

- `src/render/warm_up_source.gd`: `WarmUpSource.SHADERS`, the warm-up's shader list (all 14 `.gdshader` files under `src/render/shaders/`, the two own-values card forms and `spatial_env_far` among them), and `WarmUpSource.NOT_WARMED`, the named skip list (path to reason; empty, since every shader there is used in play).
- `src/render/warm_up_task.gd`: `begin()` appends, after the source's materials, one stand-in `ShaderMaterial` (the shader's defaults) for each listed shader no listed material uses. A stand-in is drawn like any material: a batch slot, 0 and then 1 to 8 lights. A source that lists every shader gets no stand-in.
- `tests/integration/render/render_warm_up_task_test.gd` (story 025): counts now add the 4 stand-ins its 10-shader list leaves out (`_drawn_total()`); "an empty list is done in the first slice" became "an empty list still draws every listed shader and ends DONE" (2 batches of stand-ins at batch 6, 19 slices).

### The engine's compile count under Compatibility

`RENDERING_INFO_PIPELINE_COMPILATIONS_*` read 0 under Compatibility whatever compiles (probed on 4.7.2, llvmpipe: 0 before and after a first draw). The compile record that does move is the engine's GLES3 shader cache: each scene shader compiled is written, in the frame it is first drawn, to a file under `user://shader_cache/SceneShaderGLES3/<hash>/`, and a new variant of a shader already there rewrites that file. Probed: a new shader added a file; a second material on the same shader changed nothing; a first `OmniLight3D` reaching it grew the file, a second did not; the same shader in a second viewport changed nothing. The picture suite reads each file's name and MD5 before and after the spawn frame (plus 2 frames). Under Mobile and Forward+ it reads the pipeline counters, printed only. The suite proves the meter first: a never-drawn shader built from code must move the reading, else the run is NOT RUN (a cache already filled, as outside the runner's fresh user folder).

### Figures (Compatibility, llvmpipe)

Meter control: 1 new cache file. The warm-up (source: the two card kinds' instance forms) ran 19 slices, a frame each, and changed 14 entries of the reading. In the next frame 201 cards (`instance_uniform_max` 200 + 1; cards' share 96): 53 see-through and 52 added cards on the own-values shader, 201 draw calls, the reading unchanged (17 entries).

### Test, seen failing first

1. `bash tests/run.sh render_warm_up_shader_list` before any code: exit 3, `Parse Error: Cannot find member "SHADERS" in base "WarmUpSource"`.
2. With the list and the task unchanged: `line 148: spatial_env_baked.gdshader was never drawn by the warm-up` (and each other listed shader the source left out); 4 passed, 1 failed. Then the task change: 5 passed; story 025's suite then failed its counts (`expected 20, got 24`) until its expectations were updated.
3. The picture suite was written after the task change; it was seen failing by break 1 below.

### Deliberate breaks, each caught and restored (byte for byte, md5 checked)

1. `warm_up_task.gd` skips listed paths ending `_own.gdshader`: the picture suite fails, `a shader compiled in the frame the cards spawned, after the warm-up: [.../4f73e6....cache (new), .../b5707f....cache (new)]` (the warm-up changed 12 entries, not 14), and the headless suite fails, `spatial_fx_card_add_own.gdshader was never drawn by the warm-up`, `..._mix_own...`, `expected 14, got 12`.
2. `spatial_env_far.gdshader` removed from `WarmUpSource.SHADERS`: `line 110: spatial_env_far.gdshader is not on the warm-up list (WarmUpSource.SHADERS) nor on its skip list (WarmUpSource.NOT_WARMED)`.

### Notes for the lead

Lead ruling needed: the story's "as the engine's compile count reads" has no engine counter under Compatibility (it reads 0). The suite reads the engine's GLES3 shader cache files instead (measured to move on each compile, including a light variant). If the shipped build turns `rendering/shader_compiler/shader_cache/enabled` off, this meter goes blind (the suite then reports NOT RUN, not a pass). Rule whether the cache-file reading stands as Validation 7's headless-free measure or a driver-level count is wanted.
Lead ruling needed: stand-ins are drawn in `WorldViewport` on a `QuadMesh` with the shader's default values; the far picture's shaders (`spatial_env_far`, `spatial_env_sky`, `spatial_env_sky_far`) draw in play in `FarViewport`. Under Compatibility a compiled program is shared across viewports (probed: the same shader in a second viewport compiled nothing), so this holds here; story 025's ruling 3 (mesh format, Validation 7) covers the rest.
Lead ruling needed: every place's warm-up now draws all 14 listed shaders even if the place uses fewer (at batch 8, at most 2 extra batches, 18 slices, about 0.3 s of Loading when the place lists none of them). Say if the list should be cut per place instead.

## Lead rulings (2026-12-14, after build)

1. The compile meter is the engine's GLES3 shader cache files. Accepted as Validation 7's measure under Compatibility. The suite must keep reporting NOT RUN when the meter does not move. The shipped build keeps `rendering/shader_compiler/shader_cache/enabled` on; turning it off needs a new measure first.
2. Stand-ins are drawn in `WorldViewport`. Accepted: compiled programs are shared across viewports under Compatibility (probed). If a renderer other than Compatibility ships, re-probe.
3. Every place warms all listed shaders (about 0.3 s more Loading at worst). Accepted. A per-place cut is not worth its risk of a first-draw hitch.
