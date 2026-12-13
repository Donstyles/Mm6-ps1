<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Sound voice spike: the full report, copied from the session's scratch folder so it is kept.
     Paths under /tmp/ in it name that scratch folder, which a reboot clears; the probe
     scripts they point at are kept in this folder or under prototypes/adr-probes/. -->

# Sound voice spike: report for ADR-0012

Godot 4.7.2.stable.official.ed1daf0bf, Linux x86_64 container with no GPU and no sound card.
Prototype: `/home/user/Mm6-ps1/prototypes/sound-voice-spike/` (README has the run commands and
the same tables).

## What the game asks (read from the GDD and the architecture)

- Each voice has a lean (formula 4: `pan = sin(angle) × pan_width`, at most ±0.8; formula 2: hero
  slots at ±0.45 and ±0.15), a loudness (formula 6, with `distance_gain` from formula 3), and
  rule 19's duck, which arrives within `duck_attack` 0.05 s and lifts over `duck_release` 0.4 s.
- Room sound (rule 14): **one shared echo**. Each sound whose group takes room sound feeds it at
  its own heard level. **There is no amount set per sound.** So every voice needs a yes/no route to
  the echo, not a send level. An exception: Voices on the interface clock must not feed the echo
  while the level is Stopped, and must still play dry.
- Budget: `max_voices` 32 (range 16 to 64) plus `interface_voices` 6. Rule 24: a limiter holds the
  output at or under `output_ceiling` (−1 dB). `period_rate` is 22,050 Hz for stored recordings.
- Fades to be click-free: `hold_fade` 0.03 s, `steal_fade` 0.05 s, `duck_attack` 0.05 s.
- Architecture § 4.3 lists `AudioStreamPlayer` and `AudioServer` buses for Sound. § 18 marks the
  limiter as NOT SOURCEABLE until checked.

## How it was measured

1. **Headless real time (Dummy driver)**: MEASURED, the mixer runs. An `AudioEffectCapture` on a
   bus returns real left/right sample values: a 0.5 tone reads back as 0.49998 on each channel,
   and `get_bus_peak_volume_*_db` gives −6.02 dB. The Dummy driver mixes in blocks of 4096 frames
   (93 ms at 44.1 kHz), so any measurement shorter than that is lumpy.
2. **Other drivers**: `--audio-driver PulseAudio` and `ALSA` fail with `ERR_CANT_OPEN` and fall
   back to Dummy.
3. **Movie Maker, headless**: `--headless --write-movie` (AVI or PNG) crashes with signal 11 in
   `texture_2d_get`, because the dummy renderer has no viewport texture.
4. **Movie Maker under Xvfb**: `xvfb-run -a godot --rendering-driver opengl3 --write-movie
   x.avi --fixed-fps 60`, with Mesa llvmpipe, **works and is frame-exact**. The mix rate is forced
   to 48 kHz and each game frame mixes exactly 800 frames. The capture effect works in this mode.
   The AVI's 16-bit PCM matches the capture (peak 0.5000 over 61 chunks of 800 frames). This was
   the main method for all values and smoothing figures.
5. **Cost**: measured in real time headless at a 60 fps cap over 10 s, as the process's CPU time
   from `/proc/self/stat` (the mix thread counts in it), with `Time.get_ticks_usec` around the
   per-frame GDScript updates and the `play()` calls. These are container CPU figures and only
   relative.
6. **DC test signal for smoothing**: a constant 0.5 stream makes every output sample equal to
   the gain itself, so ramps and steps can be read sample by sample.

Engine internals seen: changes made from script take effect at the next 512-frame mix block.
`AudioServer.get_output_latency()` reads 0 under Dummy and is no use here. The `Performance`
audio latency monitor was not checked.

## Candidate A: a pool of voice buses with AudioEffectPanner

| pan | peak L | peak R | RMS L | RMS R | power vs centre |
|---|---|---|---|---|---|
| −1.0 | 1.0000 | 0.0000 | 0.7071 | 0.0000 | +3.01 dB |
| −0.5 | 0.7500 | 0.2500 | 0.5308 | 0.1769 | +0.98 dB |
| 0.0 | 0.5000 | 0.5000 | 0.3536 | 0.3536 | 0 dB |
| +0.5 | 0.2500 | 0.7500 | 0.1768 | 0.5304 | +0.97 dB |
| +1.0 | 0.0000 | 1.0000 | 0.0000 | 0.7071 | +3.01 dB |

(440 Hz mono sine, peak 0.5 in, movie mode.) MEASURED: for a mono voice the law is
L = (1 − pan)·x and R = (1 + pan)·x. It is linear and keeps L + R constant. The near side
reaches +6 dB at |pan| = 1, and power rises by 3 dB at the edges (+2.3 dB at the GDD's 0.8).
INFERRED: the game can correct this in the voice's gain if a flatter loudness across the field is
wanted. Since the game sets both values, any law is reachable.

| Change (DC 0.5 in) | Ramp | Largest sample step |
|---|---|---|
| Bus `volume_db` 0 → −20 dB | none, a step at the next block | 0.450 |
| Panner `pan` 0 → +1 | none, a step | 0.500 |
| Player `volume_db` 0 → −20 dB | 505 samples (10.5 ms), linear | 0.00088 |
| Bus volume −1 dB a frame, 20 frames | stair steps | 0.054 |
| Pan +0.05 a frame, 20 frames | stair steps | 0.025 |
| Player volume −1 dB a frame, 20 frames | smooth | 0.00011 |

MEASURED: bus volume and panner pan are **not smoothed**. `AudioStreamPlayer.volume_db` **is
smoothed** over one 512-frame block. So loudness belongs on the player's `volume_db` (or
`volume_linear`), and the panner carries only the lean.

Room send. MEASURED: a bus has one `send`, and `set_bus_send` can change it at run time with
immediate effect. A shared Room bus with `AudioEffectReverb` set to dry 1 keeps the dry signal
and its lean exactly (a voice panned +1 gave L 0.0000 and R 0.5000 at wet 0). A twin player on a
second bus, started in the same frame, is sample-aligned (lag 0 in 5 of 5 trials). A twin started
a frame late with a seek is about 380 samples (8 ms) off. A reverb on every voice bus costs a lot
(table below). Stepping the reverb `wet` jumps at once. Its wet level is not a calibrated dB:
wet 0.25 (−12 dB) nearly doubled the peak of a steady tone. Rule 14's values need ears.

Counts. MEASURED: 16, 32 and 64 voice buses all play, and 131 buses worked. Making 64 buses with
a panner each takes 0.2 ms.

| A variant | voices | CPU % one core | update µs/frame | play() all µs |
|---|---|---|---|---|
| bus + panner | 16 / 32 / 64 | 1.4 / 2.5 / 4.3 | 18 / 26 / 44 | 36 / 62 / 107 |
| bus + panner + reverb per voice | 16 / 32 / 64 | 9.8 / 16.2 / 27.4 | 24 / 28 / 40 | 51 / 141 / 157 |
| twin buses (dry + wet) to 1 reverb | 16 / 32 / 64 | 3.1 / 4.4 / 7.6 | 28 / 37 / 55 | 62 / 108 / 572 |
| (reference: plain players, `volume_db` per frame) | 16 / 32 / 64 | 1.5 / 2.3 / 3.6 | 44 / 68 / 116 | 39 / 74 / 102 |
| (reference: nothing playing) | 0 | 0.8 | 7 | 0 |

MEASURED: `play()` plus a full update for 32 voices costs about 62 + 26 = under 0.1 ms in one
frame. Updating player `volume_db` costs about 2 µs per voice, more than bus volume.

## Candidate B: AudioStreamPlayer2D placed by the game

| x offset (viewport widths) | panning_strength | peak L | peak R |
|---|---|---|---|
| −1.00 | 1.0 | 0.3750 | 0.1250 |
| −0.50 | 1.0 | 0.3125 | 0.1875 |
| 0.00 | 1.0 | 0.2500 | 0.2500 |
| +0.50 | 1.0 | 0.1875 | 0.3125 |
| +1.00 | 1.0 | 0.1250 | 0.3750 |
| −1.00 | 2.0 | 0.5000 | 0.0000 |
| −0.50 | 2.0 | 0.3750 | 0.1250 |
| +0.50 | 2.0 | 0.1250 | 0.3750 |
| +1.00 / +2.00 | 2.0 | 0.0000 | 0.5000 |

MEASURED:
- The law is gL = (1 − p)/2 and gR = (1 + p)/2, with p = clamp(x / viewport width, −1, 1) ×
  `panning_strength` × the project's `2d_panning_strength` (0.5).
- The centre is 6 dB below a plain player.
- Loudness is truly left alone with `attenuation` 0 and `max_distance` 1e9: 0.2500 from 0 to
  1e6 px away.
- Headless it works with an `AudioListener2D` and no camera. With no listener node, the listener
  is the viewport centre.
- A position jump is smoothed (largest step 0.00024) but lands about one frame late and settles
  in about 63 ms.
- Cost is the lowest of the node-per-voice options: 1.9% of a core and 23 µs of updates for 32
  voices.

INFERRED drawbacks:
- The lean depends on the viewport width, which changes with the window, and on a project
  setting. The game would have to divide by the current width every frame.
- It needs a 2D listener in a 3D game's viewport.
- The 2D player updates on its own internal tick, not when the game says.
- The room route is the player's `bus`, so it needs the same Room/Dry buses as A.

Searched and MEASURED: `AudioStreamPlayer` in 4.7.2 has no pan and no per-channel volume.
`mix_target` is STEREO, SURROUND or CENTER only. `volume_linear` exists. No script-visible
per-playback bus-volume call exists.

## Candidate C: the game's own mixer on AudioStreamGenerator

| out rate | voices | resampling | µs per frame | share of 16.6 ms |
|---|---|---|---|---|
| 22050 | 16 | none / linear interp / engine `mix_audio` | 505 / 851 / 299 | 3.0 / 5.1 / 1.8% |
| 22050 | 24 | none / linear interp / engine `mix_audio` | 604 / 1078 / 416 | 3.6 / 6.5 / 2.5% |
| 22050 | 32 | none / linear interp / engine `mix_audio` | 828 / 1442 / 551 | 5.0 / 8.7 / 3.3% |
| 44100 | 16 | none / linear interp / engine `mix_audio` | 849 / 1449 / 558 | 5.1 / 8.7 / 3.3% |
| 44100 | 24 | none / linear interp / engine `mix_audio` | 1245 / 2230 / 823 | 7.5 / 13.4 / 4.9% |
| 44100 | 32 | none / linear interp / engine `mix_audio` | 1585 / 2886 / 1069 | 9.5 / 17.3 / 6.4% |

(Per-voice gain and equal-power pan, both ramped across each block. Main thread.)

| Generator, 24 voices, queue kept at | 10 ms | 17 ms | 25 ms | 34 ms | 50 ms | 100 ms |
|---|---|---|---|---|---|---|
| Underruns, movie mode, 22050 Hz | 449 | 225 | 0 | 0 | 0 | (not run) |
| Underruns, movie mode, 44100 Hz | 658 | 315 | 0 | 0 | 0 | (not run) |
| Underruns, RT Dummy | (not run) | (not run) | many at 20 ms | (not run) | many | 0 |

MEASURED: the cost is 0.4 to 1.1 ms a frame for 24 voices at 22,050 Hz. A queue of 1.5 frames
(25 ms) is the shortest with no underruns when mixing is frame-locked. The Dummy driver's 93 ms
blocks need 100 ms, which is a Dummy artefact.

INFERRED:
- A real driver with frame-time jitter needs about 40 to 60 ms of queue, so sound lags the
  picture by that much.
- Any main-thread hitch longer than the queue is an audible dropout.
- The room echo would need a second generator (wet-fed and dry), with the reverb on its bus.
- Pitch spread (rule 15) needs resampling: GDScript interpolation, or the engine's `mix_audio`,
  which is the cheapest variant measured.
- The GDD's 22,050 Hz `period_rate` (rule 25, tuning knobs) is for stored recordings. It does not
  require the output to run at 22,050 Hz, but mixing at that rate halves C's cost.

## Candidate D: other things in the 4.7.2 API

MEASURED:
- **`AudioStreamPolyphonic`**: `play_stream(stream, offset, volume_db, pitch, type, bus)`
  **ignores `bus`** for the DEFAULT and STREAM types. A stream sent to a bus panned +1 came out
  centred, and a bus name that does not exist still played. The SAMPLE type was silent headless.
  So it gives loudness and pitch per voice, but **no lean per voice**.
- `set_stream_volume` steps with no ramp (largest step 0.450). `stop_stream` fades over 505
  samples.
- Polyphony 64 plays 64 streams, and the 65th returns `INVALID_ID`.
- Cheapest of all: 1.5% of a core and 11 µs of updates for 32 voices.
- **`AudioStreamPlayback.mix_audio(rate_scale, frames)`** is callable from GDScript and fast:
  32 × 735 frames in 106 µs. This is the best resampler for candidate C.
- **An `AudioEffect` written in GDScript**: `_instantiate` and `_process` are called (24 calls on
  the audio thread), but `_process` gets raw `const void*` and `AudioFrame*` pointers that GDScript
  cannot read or write. The output was silent, and the process aborted (SIGABRT) at exit. Not
  usable.
- **Limiter** (architecture § 18): `AudioEffectHardLimiter` exists in 4.7.2. With `ceiling_db` −1
  on Master, four in-phase 0.5 voices (sum 2.0) peaked at 0.8913, which is −1.00 dB. This answers
  the NOT SOURCEABLE note: SOURCEABLE and works. `AudioEffectLimiter` also exists.

## Other questions

| Question | Answer |
|---|---|
| `finished` headless | MEASURED: fires every time. Movie: tones of 0.10 / 0.25 / 0.50 / 1.00 s fired 8 / 17 / 31 / 61 frames after `play()`, where 6 / 15 / 30 / 60 were expected (1 to 2 frames late, block-granular). RT Dummy: 10 / 15 / 31 / 59. The GDD's rule 22 ("nothing waits on a sound") already keeps game rules off it |
| Position accuracy | MEASURED (RT): `get_playback_position() + get_time_since_last_mix()` against wall time has a constant offset (+68 ms, the Dummy driver's latency) and a spread of 4.9 ms. Position alone spreads 93 ms (one Dummy block). In movie mode `time_since_last_mix` is wall time and meaningless. Position alone spreads 12.5 ms |
| Bus removed or shifted | MEASURED: `player.bus` is a name. Removing a bus below the voice's bus shifts indices, and the voice plays on unchanged. Renaming or removing the voice's own bus sends it to Master at once, still playing, with its lean lost in one step. When a bus with that name returns, the voice goes back to it. **Names are stable; indices are not.** Code should hold bus names, or re-read indices after any removal |

## What this means for the game

**Pick: candidate A, in this form.** About 30 voice buses are made at boot (24 to 32 counted
voices plus 6 interface). Each has one `AudioEffectPanner` and one `AudioStreamPlayer` (or
`max_polyphony` 1). Loudness goes on the **player's** `volume_db`/`volume_linear`, which the
engine ramps. The **panner** carries only the lean. Each voice bus `send`s to one of two shared
buses, Room (one `AudioEffectReverb`, dry 1, wet from the room record) or Dry, chosen per voice by
its group and switched with `set_bus_send`. Master carries `AudioEffectHardLimiter` at
`output_ceiling`.

Why:
- **It does everything the GDD asks.** The game sets each voice's lean and loudness from its own
  figures with an exactly known law (MEASURED). Rule 14 needs only a route to one shared echo, not
  a per-voice level (GDD text), and a bus send gives that route (MEASURED). The Voices-while-
  Stopped exception is one `set_bus_send` to Dry (MEASURED to apply at once).
- **It is cheap.** 32 voices cost about 2.5% of a core in the mixer and under 0.1 ms of GDScript a
  frame for `play()` and all updates (MEASURED). Adding the twin-bus or per-voice-reverb
  workarounds is unnecessary, and the per-voice reverb would cost 16% of a core at 32 (MEASURED).
- **Loudness changes are smooth** on the player (MEASURED: a 512-frame ramp, largest step under
  0.001 for a −20 dB jump). So `steal_fade`, `hold_fade` and the duck can be stepped per frame
  without stair steps.
- **It is deterministic and testable headless** by the same capture rig (MEASURED).
- **It answers § 18**: the limiter exists and holds the ceiling (MEASURED).

Against B: B's smoothing of the lean is better (MEASURED). But its lean depends on the window
width and a project setting, and it lands a frame late (MEASURED). It also needs a 2D listener in
a 3D game. B also needs the same Room/Dry buses for the echo (INFERRED). **Keep B as the fallback
if a listening test finds A's lean steps audible.**

Against C: C is workable at 22,050 Hz (MEASURED 0.4 to 1.1 ms a frame for 24 voices). But it puts
the whole mix on the main thread, adds 40 to 60 ms of latency on a real device, and turns every
frame hitch into a dropout (INFERRED).

D's polyphonic stream gives no lean, because its bus argument is ignored (MEASURED).

Risks in A to carry into ADR-0012:
1. **The lean is stepped**, once per 512-frame block (about 11 ms), with no smoothing (MEASURED).
   A party turning at 180°/s moves a 0.8-wide pan by up to about 0.04 a frame, a step of about
   2% of the voice's level on each side (INFERRED). Whether that is heard as zipper noise WAITS FOR
   A REAL MACHINE. If it is heard, carry the lean in B's smoothed players, or split each voice
   into L-only and R-only players (`volume_db` is smoothed) at twice the voice count (INFERRED,
   not built).
2. **The panner's law is linear**, +3 dB at the edges (MEASURED). The game should apply its own
   correction in `volume_db` if formula 4's leans must keep loudness. That is a design call for
   the GDD's owner.
3. **Reverb settings need tuning by ear.** `AudioEffectReverb.wet` is not a calibrated dB
   (MEASURED: wet 0.25 nearly doubled a steady tone's peak), and wet steps are not ramped
   (MEASURED). Rule 14's `wet_db`, `decay_s` and `damping` need mapping to `wet`, `room_size` and
   `damping` by ear. `room_change_time` should step `wet` a little each frame.
4. **Bus indices shift** when any bus is removed (MEASURED). Make the pool once at boot, never
   remove buses in play, and refer to buses by name.

Not measurable here (no sound card, no ears), waiting for a real machine:
- whether the panner's per-block lean steps, the reverb wet steps and the per-frame volume ramps
  are heard as clicks or zipper noise;
- real driver block size and latency (WASAPI, PulseAudio, CoreAudio), and so the queue C would
  need;
- the real-time CPU share on the target PC rather than this container;
- how rule 14's room values should sound.

CPU figures here are relative, from a container. `finished` and position timing under a real
driver will differ from the Dummy driver's 93 ms blocks.
