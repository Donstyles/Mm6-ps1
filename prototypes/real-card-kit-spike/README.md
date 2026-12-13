<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Real-card kit spike

**Status: version 3 (2026-12-13.3), built to ADR-0002 as amended on versions 1 and 2's findings,
and checked on llvmpipe. Not yet run on a real graphics card.**
Throwaway. Nothing here ships.

## The question

ADR-0002 (`docs/architecture/adr-0002-rendering-path.md`) cannot be accepted until the seven items
under Validation Criteria, "B. Must be measured on a real graphics card before acceptance", are run
on one real card under Compatibility. Everything so far ran on llvmpipe in the agents' container.
Can those measures, taken from the earlier spikes (`joined-look-spike` M1 to M5,
`dynamic-light-spike` l1, `soft-shadow-spike` s6, `mover-shadow-spike`), run as ONE program the
owner starts once, which measures by itself and writes ONE plain text file to send back?

## How to run

Godot 4.7.2, Compatibility (set in `project.godot`). From the repository root:

```
timeout 900 xvfb-run -a -s "-screen 0 1280x720x24" godot --path prototypes/real-card-kit-spike -- --out <folder>
```

With no arguments an export writes beside its executable (macOS: beside the `.app`), else on the
Desktop, else in `user://`. `--out <folder>` is for testing only. `--step-limit <s>` changes the
per-step limit (600 s). The window is 1280 by 720, vsync off; each measure draws into its own
960 by 540 SubViewport (the game's world picture), shown small in the window. Escape stops early.

## How to export

Export templates 4.7.2 must be installed. The repository ignores every `export_presets.cfg`, so the
presets are kept as `export_presets.example.cfg`: copy it to `export_presets.cfg` in this folder
first. Never export into the repository:

```
timeout 600 godot --headless --path prototypes/real-card-kit-spike --export-release "Windows" <scratch>/folded-kingdom-measure.exe
timeout 600 godot --headless --path prototypes/real-card-kit-spike --export-release "Linux" <scratch>/folded-kingdom-measure.x86_64
timeout 600 godot --headless --path prototypes/real-card-kit-spike --export-release "macOS" <scratch>/folded-kingdom-measure.zip
```

Windows and Linux embed the pack (one file to start). macOS is a universal `.app`, signed ad hoc by
Godot's built-in signer, not notarised. The presets hold no key or password. Zip each
with a five-line `READ ME.txt` (what it is, how to start it, wait, send back the file, no network).
The first export imports the two textures, which makes `.godot/` and `*.import` here: delete them
after (`rm -r prototypes/real-card-kit-spike/.godot`, then the `*.import` files).

The same exports are made by the repository's `measure-kit` workflow
(`.github/workflows/measure-kit.yml`) whenever this folder changes: it fetches the engine and the
templates against the release's checksum list, exports the three, adds the note for each from
`notes/` (the first line of each note is this folder's prototype header and is dropped; the
Windows note gets Windows line endings), keeps each as an artifact on the run's page, and runs the
Linux export once under software drawing to see that it reaches `END OF FILE`. The macOS program
stays inside the zip Godot made, because an artifact does not keep the mark that lets a file be
started.

## Files

| File | What it is |
|---|---|
| `main.gd`, `main.tscn` | The runner: window, steps in turn, a watchdog per step, the text file |
| `measures.gd` | Every measure; scene building copied from the joined spike's `main.gd` |
| `shaders/env_ground_light.gdshaderinc` | The production include as ADR-0002 Decision 7 writes it now: the joined spike's include plus the patch on dynamic lights, the skirt (ADR-0014 Decision 8), `mover_feet` 16 by 4, `skirt_on`, `shadow_keep` a global shader value. Criterion 25's fixtures behind `#define` |
| `shaders/env_haze.gdshaderinc` | The haze, the look test's `env_haze` formula and names (`haze_reach`, `haze_curve`, `haze_most`, `haze_tone_span`, `haze_near_rgb`, `haze_far_rgb`) as global shader values; `haze_most` 0 is no haze |
| `shaders/fx_card_add.gdshaderinc`, `fx_card_add.gdshader`, `fx_card_add_instance.gdshader` | The added fight card, its fade a material uniform or (with `FADE_FROM_INSTANCE`) an instance uniform; both carry the haze term |
| `shaders/env_baked*.gdshader`, `char_mover`, `fx_card_mix*`, `yardstick`, `screen.gdshaderinc` | The joined spike's shaders, on the production include and `env_haze`; `env_baked_fixture_*` are Criterion 25's fixtures |
| `shaders/fx_probe_cap.gdshader` | ADR-0013's S5: one instance uniform a quad |
| `textures/` | Paving and dressed stone (the joined spike's), imported with the pack |
| `notes/` | The five-line note that goes out with each export, one a platform |
| `export_presets.example.cfg` | The three export presets, kept under this name because the repository ignores `export_presets.cfg` |

## How to read the text file

`folded-kingdom-measure.txt`, plain text, one `key: value` fact a line. A header (kit version,
Godot version, build, renderer, driver), `[machine]` (OS, processor, cores, memory, adapter name,
vendor, type, API version, driver, whether ANGLE is in use, screen and refresh), `[run]` (stopped
early or not, seconds, counts), then one section a measure: `item:` (which of the record's seven,
B1 to B7), `measured:` lines, `pass_condition:`, `verdict:` PASS, FAIL, INFORMATION (the record gives no pass line; the
condition says who judges the figures) or NOT RUN with the reason.
A step that throws or stalls is NOT RUN with its reason, never left out. `[summary]` lists every
verdict; the last line is `END OF FILE`. Nothing in it names the person: no user name, no path, no
machine name, no environment variable (paths are scrubbed if any slipped in).

| Record item (B) | Measures in the file | Pass condition |
|---|---|---|
| 1 | `l1_yardstick`, `s6_a`, `s6_b`, `s6_c`, `s6_c_body`, `criterion_16b` | yardstick mean < 0.1, max <= 2; 0 pixels; broad shadow within 0.02 of `shadow_keep`; patch 0.41 +- 0.03 at 0.15 m, 1.000 at 0.60 m, same share under the torch. `s6_c_body` is INFORMATION (the record expects a miss under a thin body) |
| 2 | `criterion_15` | no floor step over 2 in 255 between frames; leak and far-door cut-off written for art-director |
| 3 | `criterion_19a` to `criterion_19d` | within 2 in 255 (order; haze at 5 m and where h is 0.5; fade with production cards at h 0 and 0.5); way B gains >= 8 under the torch and does not glow |
| 4 | `criterion_13_nine`, `criterion_13_eight` | nine lights: one left out; eight: none, each spot >= 8 brighter |
| 5 | `verification_required_1`, `criterion_16a`, `verification_required_12` | costs: GPU, render CPU and whole-frame ms with the thing on and off, medians over up to 600 frames (12 s cap) after 60, 960 by 540. No pass line in the record: INFORMATION, or NOT RUN if the GPU timer gives zeros |
| 6 | `s5_instance_uniform_cap` | the count of instances holding their own value >= 200 |
| 7 | `criterion_25`, `criterion_25_fixture_1`, `criterion_25_fixture_2` | sun alone (s 1, 0.5, 0): B >= keep(A) within 1. Torch at s 0, frames A, S, B, T: T >= keep(S) and B - T >= keep(A - S) within 2, clipped pixels counted; whole-pixel shortfall <= Decision 7's worked figure for each channel's `shadow_keep` + 1 (6.54, 6.34, 6.10). Fixture (1), the patch without its 1 - s, must fail the sun line at s 1 and 0.5; fixture (2), the patch twice in the torch's call, must fail the torch's pass |

## Findings on a real card (2026-12-13, the owner's Windows machine, NVIDIA GeForce RTX 4070 SUPER)

The owner ran the Windows export of version 2026-12-13.3 once; the file as sent is
`results/2026-12-13-windows-nvidia.txt`. It is the record's condition B, met.

1. **16 PASS, 0 FAIL, 4 INFORMATION, 0 NOT RUN, in 48 s**, the same verdicts as on llvmpipe.
   Compatibility used NVIDIA's own OpenGL 3.3 driver; ANGLE was not in use.
2. **The figures match llvmpipe's or are nearer the line**: yardstick max 0 (llvmpipe 1);
   Criterion 25's whole pixel most short 6.40 6.23 5.75 (llvmpipe 6.21 5.83 5.75), within 6.54
   6.34 6.10; the instance-uniform cap 255.
3. **Costs are tiny on this card and only the GPU timer counts.** Eight lights +0.016 ms GPU,
   patch +0.019, skirt +0.007, both +0.028, the sun's shadow indoors +0.039, on a scene of
   0.08 to 0.13 ms. The whole frame sat at 5.71 ms throughout, one refresh of the 175 Hz screen,
   although the file says vsync off: the driver held it to the screen (inferred). A later kit
   that times frames should say whether the frame waited for the screen.
4. **What it does not tell**: anything about ADR-0013's reference class, which is a laptop chip
   many times slower. That needs the benchmark (ADR-0013 S1).

## Findings, version 3 (2026-12-13.3; llvmpipe, the Linux export run twice here, 156 s and 163 s)

1. **Both runs: 16 PASS, 0 FAIL, 4 INFORMATION, 0 NOT RUN, the same verdicts.** INFORMATION:
   `s6_c_body` (0.523 0.530 0.585 under the 0.24 m body) and the three costs.
2. **Criterion 25 passes as in version 2** (sun alone most short 0.91; under the torch the sun's
   pass 0.91, the torch's pass 1.52, 0 clipped; whole pixel 6.21, 5.83, 5.75 within 6.54, 6.34,
   6.10). Fixture (1) fails as meant (21.6 at s 1, 9.6 at s 0.5). Fixture (2), now the patch twice
   in the torch's call, fails as meant (598 values, up to 17.6). The patch left out of the torch's
   call is kept as an information line: it cannot fail the line, and shows as 0 pixels darker
   under the figure against 471 in production (Criterion 16 (b)'s share catches it: 0.402).
3. **Costs swing between runs on llvmpipe** (relative only): 8 lights +3.0 and +3.5 ms GPU; patch
   +9.7 and +1.7, skirt +2.1 and +4.4, both +12.0 and +17.4; the sun's shadow indoors +30.6 and
   +12.1.
4. Every other figure is as in version 2.

## Findings, version 2 (2026-12-13.2, history; llvmpipe, two runs, 179 s and 154 s)

18 PASS, 2 FAIL in both runs. Version 2 brought the haze to the look test's `env_haze`, made
`shadow_keep` a global value, sized the skirt by ADR-0014 Decision 8 from the figure's box, ran
Criterion 19 (d) with production cards at h 0 and 0.5 (60 of 60 within 0.0), and built Criterion 25
as the per-pass line: it passed. The FAILs were `s6_c_body` (expected) and fixture (2) as then
written, the patch left out of the torch's call, which could not fail a lower bound; the record
was reworded to the patch twice.

## Findings, version 1 (2026-12-13, history; llvmpipe, the Linux export run here, 178 s)

The container's llvmpipe, with another agent rendering at the same time: the numbers check that the
kit works; they are not results.

1. **Every measure ran, to the end, unattended; the Linux export wrote its file beside itself.**
   16 PASS, 3 FAIL, 0 NOT RUN. A second run gave the same verdicts.
2. **Matches the spikes**: yardstick mean 0.000, max 1, 32 of 518 400 pixels (M1: the same); s6 (a)
   and (b) 0 pixels; a broad slab keeps 0.300 0.316 0.356; the patch 0.403 0.405 0.410 at 0.15 m,
   1.000 at 0.60 m, 0 of 133 072 where s is 1 (M1: the same); doorway walk 0.7 at most, leak +37.2,
   room C +0.0 (M4: the same); cards: order 0.3, haze 1.0 at 30 m, way B 48 to 101 (M3: the same);
   nine lights, fx3 left out (M2); instance-uniform cap 255 (M5 (5)).
3. **Differs from the spikes, explained**: (a) M3 (d) compared the instance-uniform fade under haze,
   where `fx_probe_instance` has no haze term and `fx_card_add` has one; the kit compares with no
   haze: 60 of 60 within 0.1 (under haze 5 of 60, off by up to 13.4). (b) The S5 slots are not given
   out in creation order: 255 of 512 quads hold their value, but quad 0 is among the defaults, so
   the cap is the count, not the first default.
4. **`s6_c_body` FAILS, as the record expects**: 0.523 0.530 0.585 under the test figure's 0.24 m
   body (thin body, the record's "depends on the figure").
5. **Criterion 25 FAILS under the torch, and will on any card**: at s 0 with the torch on, 317
   channel values are short of the bound, by up to 6.2 in 255. With the sun's shadow off (one pass)
   0 are. Compatibility draws a shadowed sun in a pass of its own and adds passes as display values
   (light spike, finding 2), so `to_light()` of the sum is not the sum of the lights; the record's
   bound assumes light adds as light. In sun (s 1, 0.5) and in shade (s 0) without the torch it
   passes.
6. **Criterion 25's fixture cannot fail**: `mix(1, shadow_keep, cut + v_patch)` draws exactly the
   production picture at s 0 and 1 and never goes past `shadow_keep` at 0.5 (cut <= s and
   v_patch <= 1 - s, the record's own bound). A second fixture (the patch without its 1 - s) fails
   by up to 21.6 in 255, so the test can fail.
7. **Far door**: the torch in A at x 7 adds +1.8 in 255 to C's floor just past B's far door without
   the cut-off and 0 with it; B's floor before that door +0.2. The pool is nearly spent there.
8. **Costs on llvmpipe (relative only)**: 8 lights +2.3 ms GPU; patch +14.9, skirt +6.8, both
   +20.1 ms GPU; the sun's shadow indoors +20.5 ms GPU. The GPU timer under Compatibility gives
   non-zero times (ADR-0013 Verification Required 2, on llvmpipe only).

## Not verified

- Nothing at all on a real graphics card; the Windows and macOS exports were not started (no
  Windows or macOS here). SmartScreen and Gatekeeper warnings are expected (unsigned, not notarised).
- A try under Wine said nothing (2026-12-13): the Windows artifact of the workflow's run on
  version 3 downloads and unpacks as meant (one program of 109,817,136 bytes and a note with
  Windows line ends), but under Wine 9.0 in the agents' container it stops with a page fault before
  it draws anything. The engine's own Windows template with an empty project stops at the same
  address, so the fault is the engine under that Wine, and the kit's code was never reached.
- No room with its own haze colour: the per-room colour (`CUSTOM0.gba`, `HAZE_FROM_INSTANCE`) is
  not built; the haze colour is the place's near-to-far tone everywhere (dark rooms set both
  dark). Every measure that could depend on it runs at h 0.
- The skirt is projected from the test figure's own box; there is no grown shadow copy
  (`shadow_grow` 0.07).
- The patch's ellipse (0.6 by 0.5 m) is the joined spike's, not sized from a figure's feet.
- Escape: the key could not be delivered to the window under Xvfb here (no window manager), so the
  early stop is written but not seen working.
- The macOS fallbacks (App Translocation making the folder read-only, the Desktop permission prompt)
  and the Windows ANGLE fallback on old Intel and AMD chips are reasoned, not run.
- A minimised window may stop drawing on some systems; the watchdog then marks the step NOT RUN
  after 60 s.
