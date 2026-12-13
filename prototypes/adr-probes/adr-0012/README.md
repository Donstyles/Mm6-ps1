<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0012 probes (sound)

Record: `docs/architecture/adr-0012-sound.md`, "Last Verified" (Q1 to Q13). These go beyond the
sound-voice spike (`prototypes/sound-voice-spike/README.md` and `REPORT.md`). Godot 4.7.2,
official Linux build, agents' cloud container, no sound card.

## Hypothesis

The spike's pick (voice buses with a panner, loudness on the player, Room or Dry send, a hard
limiter) can also hold a sound in place with a fade, follow world speed by pitch, drop a reverb
tail, switch sends without a click, and be tested under `tests/run.sh` on the Dummy driver.

## How to run

Copy this folder somewhere outside the repository first (Godot writes `.godot/` beside the
project). Then, in the copy:

```
timeout 60 godot --headless --path . --import
timeout 90 godot --headless --max-fps 60 --path . -- <test>        # env, hold, idle none|pool, runner, wav
timeout 90 godot --headless --fixed-fps 60 --path . -- runner      # Q8 under run.sh's flags
xvfb-run -a timeout 120 godot --rendering-driver opengl3 --path . \
  --write-movie /some/scratch/out.avi --fixed-fps 60 --quit-after 600 -- <test>   # clicks, mute, lim, sendsw, stpan, tail (1200)
```

Movie mode mixes exactly 800 samples a frame at 48 kHz, so the capture rig (`lib_rig.gd`) reads
exact samples. Headless `--write-movie` crashes; it needs a display (Xvfb).

| Test | Question | Record |
|---|---|---|
| `t/env.gd` | Driver, mix rate and buses under `--headless` | Q1 |
| `t/hold.gd` | `stream_paused` hold and resume; `time_scale`; tree pause; pitch range and cost | Q2, Q4, Q5 |
| `t/clicks.gd` | Ramps of pause, unpause, `stop()`, `play()` | Q3 |
| `t/tail.gd` | Reverb tail kept or dropped by disable, bypass, replace | Q6 |
| `t/mute.gd` | Bus mute and volume steps; StereoEnhance as a mono switch | Q7 |
| `t/runner.gd` | Meters and `playing` under `--fixed-fps 60`; pool build and teardown cost | Q8, Q9 |
| `t/idle.gd` | Bus lookups by name; CPU of an idle pool (`none` against `pool`) | Q9 |
| `t/lim.gd` | HardLimiter on our own output bus | Q10 |
| `t/sendsw.gd` | Send switch Room to Dry on a playing voice | Q11 |
| `t/stpan.gd` | Panner on a stereo stream | Q12 |
| `t/wav.gd` | WAV import options; `ResourceLoader.exists` and `load` of a missing file | Q13 |
| `review/p.gd` | The reviewer's probe: `AudioServer` method list, Dummy driver, bus lookup by a missing name, a tiny pitch, a volume in dB (own `project.godot`; run `timeout 60 godot --headless --path review -s p.gd`; ran from this copy and printed the lines above) | review of the record |

`t/wav.gd` needs a stereo 44.1 kHz WAV at `snd/st.wav` (about 1 s; not kept, a binary) with these
import options set in the editor or its `.import` file: `force/mono=true`, `force/max_rate=true`,
`force/max_rate_hz=22050`, `edit/loop_mode=2`, `edit/loop_begin=1000`, `edit/loop_end=20000`,
`compress/mode=2`.

## Status

Concluded; throwaway. Re-run Q2 to Q8 and Q13 on every engine upgrade.

## Findings

- Q1: `--headless` alone gives the Dummy driver, 44.1 kHz, one bus.
- Q2: `stream_paused` keeps the place exactly; `playing` reads false while paused.
- Q3: pause, unpause and `stop()` ramp 507 samples (10.6 ms); `play()` starts with a step.
- Q4: `Engine.time_scale` does not touch audio; a tree pause pauses PAUSABLE players and sets their
  `stream_paused`.
- Q5: pitch 0.5, 2.0, 0.2 play at those speeds; `pitch_scale = 0` is an engine error, 0.001 works;
  38 players about 5 to 7 µs.
- Q6: disable or bypass keeps a reverb tail; remove and add a new instance drops it.
- Q7: bus mute and volume step with no ramp; StereoEnhance `pan_pullout` 0 sums to mono.
- Q8: under `--fixed-fps 60` meters never move and `playing` never goes false.
- Q9: 38 voice buses plus three build in about 0.25 ms and tear down to `bus_count` 1.
- Q10: limiter at -1 dB on our own bus gives a peak of -1.00 dB.
- Q11: the send switch is click-free.
- Q12: the panner at 0 leaves stereo unchanged.
- Q13: import options apply as given; a missing file: `exists` false, `load` prints an error.

Run again from this copy on 2026-12-13: `env`, `hold` and `runner` matched (pitch cost 5.4 µs this
run; `runner` build 0.28 ms, teardown 0.08 ms, `playing` never false).

## Not kept

`.godot/`, `*.uid`, `snd/st.wav` and its `.import`, and the movie file `out.avi`.
