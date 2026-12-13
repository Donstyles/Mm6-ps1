<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Sound voice spike

## Hypothesis

The sound GDD (`design/gdd/sound-playback-and-mix.md`, rules 13, 14, 18, 19, 24, formulas 2 to 6)
has the game work out, for every voice, a loudness, a left/right lean and whether it feeds the one
shared room echo. The architecture says no `AudioStreamPlayer3D`. Plain `AudioStreamPlayer` has no
pan. Question for ADR-0012: which Godot 4.7.2 mechanism gives about 24 voices each their own lean,
loudness and room send, smoothly and cheaply?

Candidates: A, a pool of voice buses with `AudioEffectPanner`; B, `AudioStreamPlayer2D` placed by
the game; C, the game's own mixer in GDScript on `AudioStreamGenerator`; D, anything else in the
4.7.2 API (`AudioStreamPolyphonic`, a GDScript `AudioEffect`, `mix_audio`).

## How to run

Run these from this folder. After a fresh checkout, run the import step once so the
`class_name` scripts are registered:

```
timeout 120 godot --headless --path . --import
```

Real-time, using the headless Dummy driver. The mixer runs, but in blocks of 4096 frames:

```
timeout 120 godot --headless --max-fps 60 --path . -- <test> [args]
```

Frame-exact, using Movie Maker under Xvfb with software GL. Each game frame mixes exactly
mix_rate/60 frames. Headless movie mode crashes because the dummy renderer has no viewport
texture:

```
timeout 120 xvfb-run -a godot --rendering-driver opengl3 --path . \
  --write-movie /some/scratch/out.avi --fixed-fps 60 --quit-after 1500 -- <test> [args]
```

| Test | What it does |
|---|---|
| `probe` | Checks that the mixer runs: it plays a 440 Hz tone and reads it back through an `AudioEffectCapture` on Master |
| `cand_a` | Candidate A: lean table, smoothing of bus volume, panner pan and player volume, and sync of twin players |
| `cand_b` | Candidate B: `AudioStreamPlayer2D` lean table, whether loudness is left alone, and smoothing of a position jump |
| `cand_c bench` | Candidate C: the cost of the GDScript mixing loop |
| `cand_c run <rate> <target_ms> <voices> [s]` | Candidate C: a live generator, counting underruns |
| `cand_d` | Candidate D: polyphonic streams with a bus per stream, `set_stream_volume`, the polyphony limit, `mix_audio` and the limiter class |
| `d2` / `d2 gdeffect` | The polyphonic bus argument for each playback type, and a GDScript `AudioEffect` |
| `room` | A shared Room bus with a reverb set to dry 1, `set_bus_send` at run time, a wet step, and `AudioEffectHardLimiter` |
| `misc` | When `finished` fires, how exact the playback position is, and what happens when a bus is removed or renamed |
| `cost <cfg> <voices> [s]` | CPU use of the process and cost of updates per frame. The cfg is one of `none plain a1 a2 atwin b2d poly` |

All tones are made in code (`tones.gd`, `rig.gd`). There are no audio files.

## Status

Concluded 2026-12-12. Nothing was heard: there is no sound card. Clicks and smoothness need a
listening test on a real machine.

## Findings

Values are linear sample amplitudes, where 1.0 is full scale. "Movie" means frame-exact Movie
Maker at 48 kHz. "RT" means real time on the headless Dummy driver at 44.1 kHz.

### Measuring method

| Method | Works? | Notes |
|---|---|---|
| `AudioEffectCapture` + `get_buffer`, headless Dummy driver | Yes, real L/R samples | Mixes in blocks of 4096 frames (93 ms), so short windows are lumpy |
| `get_bus_peak_volume_left/right_db`, headless | Yes | −6.02 dB for a 0.5 tone |
| `--audio-driver PulseAudio` / `ALSA` | No | `ERR_CANT_OPEN`, falls back to Dummy |
| `--headless --write-movie x.avi` or `.png` | No | Crashes with signal 11 in `texture_2d_get`, because the dummy renderer has no viewport texture |
| `xvfb-run` + `--rendering-driver opengl3` (llvmpipe) + `--write-movie x.avi` | Yes, frame-exact | Mix rate forced to 48 kHz, 800 frames per game frame. The capture effect still works. The AVI holds 16-bit PCM that matches the capture (peak 0.5000) |

### A: voice bus + AudioEffectPanner (movie, 440 Hz mono sine, peak 0.5 in)

| pan | peak L | peak R | RMS L | RMS R | power vs centre |
|---|---|---|---|---|---|
| −1.0 | 1.0000 | 0.0000 | 0.7071 | 0.0000 | +3.01 dB |
| −0.5 | 0.7500 | 0.2500 | 0.5308 | 0.1769 | +0.98 dB |
| 0.0 | 0.5000 | 0.5000 | 0.3536 | 0.3536 | 0 dB |
| +0.5 | 0.2500 | 0.7500 | 0.1768 | 0.5304 | +0.97 dB |
| +1.0 | 0.0000 | 1.0000 | 0.0000 | 0.7071 | +3.01 dB |

Law for a mono source: L = (1 − pan)·x and R = (1 + pan)·x. Linear and amplitude-constant. The far
side reaches 2× (+6 dB), and power rises by 3 dB at the edges.

| Change (DC input 0.5, movie) | Applied | Ramp | Largest sample-to-sample step |
|---|---|---|---|
| Bus `volume_db` 0 → −20 dB in one call | At the next 512-frame block | none (0 samples) | 0.450 (the whole jump) |
| Panner `pan` 0 → +1 in one call | At the next 512-frame block | none | 0.500 (the whole jump) |
| Player `volume_db` 0 → −20 dB in one call | At the next block | 505 samples (10.5 ms), linear | 0.00088 |
| Bus volume −1 dB every frame for 20 frames | Each frame | none | 0.054 (a 1 dB stair step) |
| Pan +0.05 every frame for 20 frames | Each frame | none | 0.025 |
| Player volume −1 dB every frame for 20 frames | Each frame | ramped | 0.00011 |

| Room send / twin | Result |
|---|---|
| Two players on two buses, `play()` in the same frame, same stream | Lag 0 samples in 5 of 5 trials (sample-aligned) |
| Twin started one frame later with `play(pos + time_since_last_mix)` | Lag −374 to −388 samples (about 8 ms). Not usable |
| One bus has one `send`. `set_bus_send` at run time (V0 → Dry) | Works at once |
| Shared Room bus, `AudioEffectReverb` dry 1 wet 0, voice panned +1 | L 0.0000, R 0.5000: dry and pan unchanged |
| Same with wet −12 dB (0.25) | R peak 0.95 on a steady tone, L stays 0. The wet level is not a calibrated dB |
| Reverb `wet` 0 → 1 in one call | The tail level jumps within one block (no ramp) |
| `AudioEffectHardLimiter` ceiling −1 dB on Master, 4 × 0.5 in phase | peak 0.8913 (= −1 dB). Without the limiter: 2.0 or more |

### B: AudioStreamPlayer2D placed by the game (movie, 440 Hz, peak 0.5, attenuation 0, max_distance 1e9)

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
| +1.00 | 2.0 | 0.0000 | 0.5000 |
| +2.00 | 2.0 | 0.0000 | 0.5000 |

The law is gL = (1 − p)/2 and gR = (1 + p)/2, where p = clamp(x / viewport width, −1, 1) ×
`panning_strength` × `audio/general/2d_panning_strength` (default 0.5). The centre is 6 dB below a
plain player (0.25 against 0.5). Loudness is left alone at attenuation 0: 0.2500 at y offsets of
0, 100, 1e4 and 1e6 px. An `AudioListener2D` is enough, with no camera; without one the listener
is the viewport centre. A position jump from centre to far right applies about one frame late, then
ramps smoothly (largest step 0.00024) and settles in about 3000 samples (63 ms).

### C: game's own mixer in GDScript (main thread, this container's CPU)

| out rate | voices | frames per 1/60 s | resampling | µs per frame | share of 16.6 ms |
|---|---|---|---|---|---|
| 22050 | 16 | 368 | none | 505 | 3.0% |
| 22050 | 16 | 368 | linear interp (pitch) | 851 | 5.1% |
| 22050 | 16 | 368 | engine `mix_audio` + GDScript gain/pan | 299 | 1.8% |
| 22050 | 24 | 368 | none | 604 | 3.6% |
| 22050 | 24 | 368 | linear interp | 1078 | 6.5% |
| 22050 | 24 | 368 | engine `mix_audio` + GDScript gain/pan | 416 | 2.5% |
| 22050 | 32 | 368 | none | 828 | 5.0% |
| 22050 | 32 | 368 | linear interp | 1442 | 8.7% |
| 22050 | 32 | 368 | engine `mix_audio` + GDScript gain/pan | 551 | 3.3% |
| 44100 | 16 | 735 | none | 849 | 5.1% |
| 44100 | 16 | 735 | linear interp | 1449 | 8.7% |
| 44100 | 24 | 735 | none | 1245 | 7.5% |
| 44100 | 24 | 735 | linear interp | 2230 | 13.4% |
| 44100 | 32 | 735 | none | 1585 | 9.5% |
| 44100 | 32 | 735 | linear interp | 2886 | 17.3% |
| 44100 | 32 | 735 | engine `mix_audio` + GDScript gain/pan | 1069 | 6.4% |

| Generator, 24 voices, frames kept queued | Mode | Underruns (`get_skips`) |
|---|---|---|
| 22050 Hz, 10 ms / 17 ms queued | movie, 240 frames | 449 / 225 |
| 22050 Hz, 25 / 34 / 50 ms queued | movie | 0 / 0 / 0 |
| 44100 Hz, 10 ms / 17 ms | movie | 658 / 315 |
| 44100 Hz, 25 / 34 / 50 ms | movie | 0 / 0 / 0 |
| 22050 or 44100 Hz, 20 / 50 ms | RT Dummy (4096-frame blocks) | many |
| 22050 or 44100 Hz, 100 ms | RT Dummy | 0 |

### D: other API

| Item | Result |
|---|---|
| `AudioStreamPolyphonic` `play_stream(..., bus)` | The bus argument is **ignored** for playback types DEFAULT and STREAM: a stream sent to a bus panned +1 came out centred, and an unknown bus name still played. SAMPLE type: silent headless. Moving the whole player to the bus works |
| `set_stream_volume` 0 → −20 dB | Steps, no ramp (largest step 0.450). Per-frame 1 dB steps: 0.054 |
| `stop_stream` | Fades over 505 samples |
| Polyphony 64: 16 / 32 / 64 / 65 streams asked | 16 / 32 / 64 play. The 65th returns `INVALID_ID` |
| `AudioStreamPlayback.mix_audio(rate_scale, frames)` from GDScript | Works: 32 × 735 frames in 106 µs |
| GDScript `AudioEffect` + `AudioEffectInstance._process` | `_process` is called on the audio thread (24 calls), but its buffers are raw pointers GDScript cannot use. Output silent, and the process aborts at exit. Not usable |
| `AudioStreamPlayer` pan or per-channel volume | None. `mix_target` is only STEREO, SURROUND or CENTER. `volume_linear` exists |
| `AudioEffectHardLimiter`, `AudioEffectLimiter` | Both exist. The hard limiter holds −1 dB (see A) |

### Cost (RT Dummy, 60 fps cap, 10 s, process CPU from /proc, 10 ms tick resolution)

| cfg | voices | CPU % of one core | GDScript update per frame µs (mean) | `play()` all, µs |
|---|---|---|---|---|
| none | 0 | 0.8 | 7 | 0 |
| plain player, `volume_db` | 16 / 32 / 64 | 1.5 / 2.3 / 3.6 | 44 / 68 / 116 | 39 / 74 / 102 |
| A1 bus + panner (bus volume + pan) | 16 / 32 / 64 | 1.4 / 2.5 / 4.3 | 18 / 26 / 44 | 36 / 62 / 107 |
| A2 bus + panner + reverb per voice | 16 / 32 / 64 | 9.8 / 16.2 / 27.4 | 24 / 28 / 40 | 51 / 141 / 157 |
| A twin (2 buses per voice, wet to 1 reverb) | 16 / 32 / 64 | 3.1 / 4.4 / 7.6 | 28 / 37 / 55 | 62 / 108 / 572 |
| B 2D players (position + volume) | 16 / 32 / 64 | 1.2 / 1.9 / 2.9 | 19 / 23 / 35 | 19 / 28 / 52 |
| D polyphonic (`set_stream_volume`) | 16 / 32 / 64 | 1.1 / 1.5 / 2.0 | 10 / 11 / 11 | 21 / 36 / 50 |

Making 64 buses with a panner each took 0.2 ms. With a reverb each it took 8.7 ms. 131 buses
worked.

### Other answers

| Question | Result |
|---|---|
| Does `finished` fire headless? | Yes, always. Movie: tones of 0.10 / 0.25 / 0.50 / 1.00 s fired after 8 / 17 / 31 / 61 frames, where 6 / 15 / 30 / 60 were expected (1 to 2 frames late). RT: 10 / 15 / 31 / 59 frames |
| `get_playback_position()` + `get_time_since_last_mix()` against wall time (RT) | Constant offset +68 ms, spread 4.9 ms. Position alone: spread 93 ms (one Dummy block) |
| A bus below the voice's bus is removed (indices shift) | The voice keeps playing on its bus. `player.bus` is a name, so it follows |
| The voice's bus is renamed or removed | Still playing, sent to Master (pan lost at once). A new bus with that name is made: the voice returns to it |

Full report with every figure and the rules for the game: `REPORT.md` in this folder.
