# Story 036b: Compression views are judged over the surface's own pixels, far masses at 30 percent haze, and a leaf card at 1 m

> **Epic**: Period rendering
> **Status**: Ready
> **Layer**: Core (`src/render/`)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (set by /dev-story)

## Context

The art director signed story 036, then found that each view's mean and pixel share are averaged over the whole 960 by 540 frame, black background included. On the surface alone, step 4's far face moves about 2.5 in 255 with no haze (over the 2.0 limit), and step 3's card has about 0.74 percent of pixels off by more than 12 (over 0.1). The leaf-card view shows about 1 texel a pixel, but a shrub card can come within 1 m. Story 036's Lead rulings of 2026-12-14 (after the sign-off) settle the fix.

## Acceptance Criteria

- [ ] **GIVEN** any compression view, **THEN** the mean difference and the share of pixels off by more than 12 are taken only over pixels the surface covers (a coverage mask drawn in the same frame). The figures print the covered pixel count.
- [ ] **GIVEN** a far-mass step (1 or 4), **THEN** it is judged at 30 percent haze at its nearest view (ADR-0020), and the figures print both the no-haze and the 30 percent results.
- [ ] **GIVEN** step 3, **THEN** a leaf card at about 1 m filling the frame is judged too. Transparent texels are left out of the block-edge contrast.
- [ ] **GIVEN** the planted block-edge control, **THEN** it still fails the near wall under the masked measure.
- [ ] The stills are re-taken, and the art director signs or names the change. A step that now fails is reported, never loosened.

## Files

- `src/render/compression_steps.gd`, `tests/picture/render_compression_steps_picture.gd`, `production/qa/evidence/period-rendering-story-036-compression-steps/`

## Test Evidence

**Status**: [ ] Not yet created

## Dependencies

- Story 036 (Complete).
