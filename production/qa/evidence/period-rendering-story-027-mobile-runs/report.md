# Report: Story 027, the other renderer runs (ADVISORY)

> **Story**: `production/epics/period-rendering/story-027-the-other-renderer-runs.md`
> **Type**: Integration (advisory gate: ADR-0002 Validation 2 is ADVISORY until a build machine runs it)
> **Command**: `bash tests/picture/run_picture.sh --renderer mobile`, 2026-12-13, Godot 4.7.2 in the agents' container under xvfb. Mobile and Forward+ on Vulkan 1.4.318, llvmpipe (LLVM 20.1.2, 256 bits), the container's software Vulkan driver (lavapipe).
> **Result**: exit 0, `PICTURE ADVISORY RUN PASSED: 26 runs under Mobile and Forward+`. No engine ERROR or WARNING line in any run (in this mode a WARNING fails a run).

## The picture test's views under Mobile, against the Compatibility kept pictures

| View | Mark | Result |
|---|---|---|
| `stand_in_corridor` | none | PASS: mean 0.360 in 255 (under 3 to pass); 0.070% of pixels off by more than 12 (reported only); worst 29 |
| `torch_corridor` | `HAS_DYNAMIC_LIGHT` | drawn, NOT COMPARED (has a dynamic light; ADR-0002 Decision 3) |

The sun of every view was drawn with `shadow_blur` 0.7 under Mobile and Forward+ (Decision 3). No
Mobile picture is kept.

## The same views under Forward+, drawn once, not compared

| View | Result |
|---|---|
| `stand_in_corridor` | drawn |
| `torch_corridor` | drawn |

## Every shader story's suite under Mobile and under Forward+ (each checks only that its views draw)

Every production shader is compiled and drawn under both; the 12 suites passed under Forward+ as well, with no error or warning.

| Suite | Result under Mobile |
|---|---|
| `render_card_fade_and_cap` | PASS, 25 checks, renderer mobile |
| `render_dynamic_light` | PASS, 1 checks, renderer mobile |
| `render_fight_cards_order_and_haze` | PASS, 46 checks, renderer mobile |
| `render_grounded_surface` | PASS, 1 checks, renderer mobile |
| `render_grounded_variants` | PASS, 29 checks, renderer mobile |
| `render_plain_surfaces` | PASS, 81 checks, renderer mobile |
| `render_screen_and_haze` | PASS, 1 checks, renderer mobile |
| `render_see_through_card_lit` | PASS, 11 checks, renderer mobile |
| `render_shade_patch_and_skirt` | PASS, 3 checks, renderer mobile |
| `render_shadow_look` | PASS, 0 checks, renderer mobile |
| `render_shadow_tone_bound` | PASS, 6 checks, renderer mobile |
| `render_texture_import` | PASS, 35 checks, renderer mobile |

`render_shadow_look` runs no check outside Compatibility; it is listed because it drew under
Mobile without an error.

## Deliberate break

With the torch view's `HAS_DYNAMIC_LIGHT` mark set false, the run compared it and failed it:
`PICTURE FAIL view torch_corridor: (ADVISORY, mobile against gl_compatibility) mean 37.759 in 255
(under 3.000 to pass), 89.328% of pixels off by more than 12`, `PICTURE ADVISORY RUN FAILED: exit 1`.
The mark was restored and the run passed. ADR-0002 Decision 3 measured 14.436 for the light spike's
torch corridor; this view is a different scene (the stand-in corridor, its own bake and sun), and it
is not compared, so its figure is recorded only. Why it is larger was not looked into.

## The Compatibility run is untouched

`bash tests/picture/run_picture.sh` (no switch) runs only under the project's renderer and never
calls the Mobile or Forward+ run, so an advisory failure can never turn it red.
