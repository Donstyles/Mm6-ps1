<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Real-card kit spike

**Status: built and checked on llvmpipe (2026-12-13). Not yet run on a real graphics card.**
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
| `shaders/env_ground_light.gdshaderinc` | The production include as ADR-0002 Decision 7 writes it now: the joined spike's include plus the patch on dynamic lights, the skirt, `mover_feet` 16 by 4, `skirt_on`. Two fixtures for Criterion 25 behind `#define` |
| `shaders/env_baked*.gdshader`, `char_mover`, `fx_card_*`, `fx_probe_instance`, `yardstick`, `screen.gdshaderinc` | The joined spike's shaders, on the production include |
| `shaders/fx_probe_cap.gdshader` | ADR-0013's S5: one instance uniform a quad |
| `textures/` | Paving and dressed stone (the joined spike's), imported with the pack |
| `notes/` | The five-line note that goes out with each export, one a platform |
| `export_presets.example.cfg` | The three export presets, kept under this name because the repository ignores `export_presets.cfg` |

## How to read the text file

`folded-kingdom-measure.txt`, plain text, one `key: value` fact a line. A header (kit version,
Godot version, build, renderer, driver), `[machine]` (OS, processor, cores, memory, adapter name,
vendor, type, API version, driver, whether ANGLE is in use, screen and refresh), `[run]` (stopped
early or not, seconds, counts), then one section a measure: `item:` (which of the record's seven,
B1 to B7), `measured:` lines, `pass_condition:`, `verdict:` PASS, FAIL or NOT RUN with the reason.
A step that throws or stalls is NOT RUN with its reason, never left out. `[summary]` lists every
verdict; the last line is `END OF FILE`. Nothing in it names the person: no user name, no path, no
machine name, no environment variable (paths are scrubbed if any slipped in).

| Record item (B) | Measures in the file | Pass condition |
|---|---|---|
| 1 | `l1_yardstick`, `s6_a`, `s6_b`, `s6_c`, `s6_c_body`, `criterion_16b` | yardstick mean < 0.1, max <= 2; 0 pixels; broad shadow within 0.02 of `shadow_keep`; patch 0.41 +- 0.03 at 0.15 m, 1.000 at 0.60 m, same share under the torch |
| 2 | `criterion_15` | no floor step over 2 in 255 between frames; leak and far-door cut-off written for art-director |
| 3 | `criterion_19a` to `criterion_19d` | within 2 in 255 (order, haze, fade); way B gains >= 8 under the torch and does not glow |
| 4 | `criterion_13_nine`, `criterion_13_eight` | nine lights: one left out; eight: none, each spot >= 8 brighter |
| 5 | `verification_required_1`, `criterion_16a`, `verification_required_12` | costs: GPU, render CPU and whole-frame ms with the thing on and off, medians over up to 600 frames (12 s cap) after 60, 960 by 540. No pass line in the record |
| 6 | `s5_instance_uniform_cap` | cap >= 200 |
| 7 | `criterion_25`, `criterion_25_fixtures` | every pixel keeps >= `shadow_keep` through `to_light()`, within 1; the record's fixture must fail |

## Findings (llvmpipe, the Linux export run here, 178 s)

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
- Escape: the key could not be delivered to the window under Xvfb here (no window manager), so the
  early stop is written but not seen working.
- The macOS fallbacks (App Translocation making the folder read-only, the Desktop permission prompt)
  and the Windows ANGLE fallback on old Intel and AMD chips are reasoned, not run.
- A minimised window may stop drawing on some systems; the watchdog then marks the step NOT RUN
  after 60 s.
