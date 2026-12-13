# Story 037: The cut-out shader reads its mip levels, and a far crown keeps at least 95 percent of its outline at 30, 60 and 100 m

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/`) and the picture test
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.1
> **Last Updated**: Not started (set by /dev-story)

## Context

Story 028 imported cut-outs with mip levels, but `spatial_env_cutout.gdshader` samples with `filter_linear`, so the levels sit in memory unused, and a far crown speckles. In story 028's sign-off (`production/qa/evidence/period-rendering-story-028-texture-import/evidence.md`, 2026-12-14), the art director ruled that the shader moves to `filter_linear_mipmap`. The art bible requires mipmaps on every world texture.

## Acceptance Criteria

- [ ] `spatial_env_cutout.gdshader` samples its albedo with `filter_linear_mipmap`. `tools/ci/render_check.sh` still passes.
- [ ] A picture suite draws the stand-in leaf-card crown at 30, 60 and 100 m, and measures the pixels it covers against the full-resolution crown. Each distance keeps at least 95 percent of the coverage.
- [ ] The near cut-out (story 028's view) still differs from its kept picture by a mean under 1 in 255, or is re-kept with `--keep` and a reason.
- [ ] Stills at the three distances are kept in `production/qa/evidence/period-rendering-story-037-cutout-mips/`, with `stamp.txt` holding the coverage figures, for the art director's sign-off.

## Implementation Notes

The alpha scissor threshold may need to change once mip levels average alpha. If coverage falls under 95 percent, try a small threshold change first and record the figure in `stamp.txt`. If that is not enough, raise it as "Lead ruling needed:".

## Files

- `src/render/shaders/spatial_env_cutout.gdshader`
- `tests/picture/render_cutout_mips_picture.gd`

## Test Evidence

**Status**: [ ] Not yet created

## Dependencies

- Story 028 (Complete): the imported stand-in leaf card and its `.import`.
