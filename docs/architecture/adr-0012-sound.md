# ADR-0012: Sound

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-12

## Last Verified

2026-12-12 (the probes ran past midnight into 2026-12-13), Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf),
agents' cloud container, Linux, no sound card, no person. Two kinds of run: real time headless
(`--headless --max-fps 60`, the Dummy driver, 4096-frame mix blocks), and frame-exact Movie Maker
under Xvfb (`xvfb-run -a godot --rendering-driver opengl3 --write-movie x.avi --fixed-fps 60`,
48 kHz, 800 samples a frame), the sound-voice spike's two methods. Probes are outside the
repository in `/tmp/claude-0/s/486740622801/scratchpad/arch/probe-0012/` (a scratch folder a
reboot can clear; figures copied here). The spike's own report
(`/tmp/claude-0/s/486740622801/scratchpad/arch/sound-voice-report.md`, and
`prototypes/sound-voice-spike/README.md`) is the rest of the measured ground. All MEASURED:

| Probe | What it showed |
|---|---|
| Q1 env | `--headless` alone gives the Dummy driver, 44.1 kHz, one bus, with or without `--fixed-fps 60`: `run.sh` already runs on it |
| Q2 hold | `stream_paused` true: place 0.5718 s at +0.3 s and at +1.3 s; meter -200 dB; `playing` reads **false** while paused. Unpaused: goes on from 0.5718 |
| Q3 clicks | Movie, constant 0.5 input: `stream_paused` true or false, and `stop()`, each ramp linearly over 507 samples (10.6 ms), largest step 0.00098. `play()` starts with a full step. A `volume_db` drop then a pause: one ramp, no second step |
| Q4 time | `Engine.time_scale` 0.25: playback 1.02 s per wall second (ignored). Tree paused, player under a `PAUSABLE` node: 0.012 s in 1 s, and the engine **set `stream_paused` itself**; under `ALWAYS`: 1.02 s |
| Q5 pitch | `pitch_scale` 0.5, 2.0, 0.2: 0.46, 2.04, 0.20 s per wall second. `pitch_scale = 0` prints an engine `ERROR` and keeps the old value; 0.001 is accepted. 38 players: `pitch_scale` 7.2 µs, `stream_paused` 7.3 µs |
| Q6 tail | Room reverb (dry 1, wet 0.5, room 0.9) after a 0.2 s tone: turned off with `set_bus_effect_enabled` or `set_bus_bypass_effects`, the tail **came back** when turned on (peak 0.975); **removing it and adding a new instance dropped the tail** (0.0) |
| Q7 mute, mono | `set_bus_mute` and bus volume 0: in force at the next sample, no ramp seen. `AudioEffectStereoEnhance` `pan_pullout` 0: a voice panned +1 (L 0, R 1.0) gave L 0.5, R 0.5 |
| Q8 runner | Under `--headless --fixed-fps 60`, a 0.25 s sound: in 300 frames the peak meter **never moved** and `playing` **never went false** (frames outrun the wall-time mixer). Real time: meter at frame 5, `playing` false at 17 (15 expected) |
| Q9 pool | 38 voice buses with panners, Dry, Room with reverb, a limiter: made in 0.25 ms, removed by name in under 0.2 ms, `bus_count` back to 1. `get_bus_index` 0.04 µs. 47 idle buses: CPU not distinguishable from none (10 ms tick resolution, 8 s) |
| Q10 limiter | `AudioEffectHardLimiter` -1 dB on our own output bus, four in-phase 0.5 sines: peak 0.8913 (-1.00 dB) |
| Q11 send | A playing voice switched Room (wet 0) to Dry and back: largest step 0.0288, the clean sine's own (no click) |
| Q12 stereo | The panner at 0 leaves a stereo stream unchanged |
| Q13 import | WAV imports as `AudioStreamWAV`, QOA by default. `force/mono`, `force/max_rate` 22050, `edit/loop_mode=2` with points: mono, 22050, forward loop, points kept. `ResourceLoader.exists` false for a missing file; its `load` prints an engine `ERROR` and gives null |

Not measured: anything heard (no sound card, no ears); a real driver's block size, latency,
device loss and hot-plug; Windows and macOS; whether `play()` on a voice whose last sound is
still in its final engine block clicks; the cost of idle buses on a real driver; the panner on a
stereo stream beyond Q12; reverb settings that sound like rule 14's rooms.

## Decision Makers

The architecture coordinator and this record's author (lead programmer, with audio lenses). The
owner has delegated these decisions and may overrule any.

## Summary

Sound (system 36) is one `Node` reached through one narrow base, `SoundRequests` (`play`, `stop`,
`place`), by name. It keeps every GDD rule in GDScript on our clocks and pushes the result each
frame, in its `f6_present` step, to a `VoiceOutput`: in the game a fixed pool of voice buses made
at Boot (a panner and a player each; loudness on the player; a send to one Room bus or to Dry; a
limiter and mono switch on our own output bus); in tests a recording stand-in. The spike's pick is
confirmed, the limiter moved off Master, its four cautions carried. Holds fade, then
`stream_paused`; `follows_world_speed` is pitch times world speed; a voice's end is reckoned on our
clock, `finished` never connected. Groups are not buses. Tests read Sound's own levels.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Audio |
| **Layer** | Core |
| **Knowledge Risk** | MEDIUM (architecture § 1: HIGH for how a lean sounds, which no one has heard). `modules/audio.md`: no audio-breaking change in 4.4 to 4.6; 4.7 removes `AudioEffectSpectrumAnalyzer.tap_back_pos` and sets `area_mask` of the 2D and 3D players to 0 |
| **References Consulted** | `VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/audio.md`; what they do not cover was probed (Last Verified). Names and defaults from 4.7.2's `godot --doctool` |
| **Post-Cutoff APIs Used** | `AudioEffectHardLimiter` (Q10; the spike); `AudioStreamPlayer.volume_linear` (spike); QOA as the WAV importer's default compression (Q13); `@abstract` (4.5, by ADR-0005's probes). Everything else (`AudioServer` buses, sends and effects, `AudioEffectPanner`, `AudioEffectReverb`, `AudioEffectStereoEnhance`, `stream_paused`, `pitch_scale`) is older and probed here |
| **Avoided** | `AudioStreamPlayer3D` and Doppler (ADR-0004 Decision 7); `AudioStreamPlayer2D` (the fallback only, Risk 1); `AudioStreamPolyphonic` (ignores its bus, spike); `AudioStreamGenerator` mixing (spike); a GDScript `AudioEffect` (spike: aborts); `AudioEffectLimiter` (the older limiter); a `.tres` bus layout and `default_bus_layout` (Decision 2); `finished` (Decision 8); `Tween` on audio; `pitch_scale = 0` (Q5); `set_bus_effect_enabled` or bypass to drop a tail (Q6); `PLAYBACK_TYPE_SAMPLE` (silent headless, spike) |
| **Verification Required** | Validation 17 to 24 on a real machine with ears; Q2 to Q8 and Q13 again on every engine upgrade |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0004 (Proposed), ADR-0010 (not written: the walls ray only, Decision 10) |
| **Enables** | Combat presentation's sound stories (system 31, rules 11, 12, 30, 31, 39, 41, 46); the HUD's and the kit's cues; system 37 Music (Decision 8's music voices); system 42 captions (the announcement, Decision 5); ADR-0013 (Sound's budget row) |
| **Blocks** | Every Sound story; any story that asks for a sound beyond `RecordingSoundRequests` |
| **Ordering Note** | Frame, clocks and F6 order from ADR-0004. Uses ADR-0005, 0006 and 0007's forms as written. Until ADR-0010 exists, tests use `FakeWorldQuery`; the walls story waits for its mask |

## Context

### Problem Statement

The Sound GDD asks, for up to 38 voices, a loudness (formula 6), a lean (formula 2 or 4), a route
into one shared echo, a hold that keeps the place, a pitch that follows world speed, a limiter,
and readable levels with no sound card. `AudioStreamPlayer` has no pan. The spike picked one of
three ways; this record confirms it and fixes the rest so one programmer can build Sound.

### Current State

No code. The spike (`prototypes/sound-voice-spike/`) is throwaway. Architecture § 4.3 holds the
pick as a working assumption; § 6.9 and § 13.2 already say `finished` is never connected and lean
and send are set once a frame in F6.

### Constraints

- One `_process`; Sound is a step in `f6_present`, after HUD and Combat presentation, before the
  render bridge (ADR-0004 Decision 2). `Engine.time_scale` stays 1; the tree is never paused
  (ADR-0004 Decisions 6 and 7).
- Presentation only reads; Sound holds no `Deferrer`; handlers record; only App connects
  (ADR-0006 Decisions 3 and 5).
- No autoloads; `setup` before `add_child`; `teardown()`; chance from an injected presentation
  stream (ADR-0005 Decisions 2, 7, 10).
- Data in JSON by ADR-0007's forms; gameplay values never in code.
- No sound card in CI; `run.sh` runs `--headless --fixed-fps 60` (Q1, Q8).

### Requirements

TR-sound-001 to 017 and 019, TR-feedback-007, 011 and 015 (the table near the end). Sound's
budget is 0.5 ms a frame (architecture § 17, advisory until ADR-0013).

## Decision

### Decision 1: the spike's pick, confirmed, with the limiter moved off Master

Confirmed: a pool of voice buses, each with one `AudioEffectPanner` and one `AudioStreamPlayer`
(`max_polyphony` 1); **loudness** on the player's `volume_linear`, ramped by the engine over one
512-frame block (spike); the **lean** on the panner; each voice bus **sends** to Room or Dry; a
**hard limiter** on the mix. Why: every rule the spike checked, at under 0.1 ms of GDScript and 2.5%
of a core for 32 voices, testable headless.

Changed: the limiter and the mono switch sit on **our own output bus**, `<prefix>out`; Master keeps
no effects. Why: every bus Sound makes carries the prefix, so a test makes and removes its whole
layout by name (architecture § 4.3's prefix rule). The limiter holds the same there (Q10).

The spike's four cautions, carried:

1. **The lean is stepped** once per mix block (spike). Kept; Validation 17 decides (Risk 1). The
   fallback, `AudioStreamPlayer2D` placed by our figures, fits behind `VoiceOutput` (Decision 4).
2. **The panner's law is linear**: L = (1 - pan) x, R = (1 + pan) x, +2.15 dB of power at 0.8
   (spike). Formula 4 is met as written. The knob `keep_level_across_lean` (default false)
   multiplies gain by `1 / sqrt(1 + pan^2)`; the GDD owner decides (architecture § 19 row 25).
3. **Reverb by ear**: `wet` is not a calibrated dB and is not ramped (spike). Rooms carry by-ear
   overrides (Decision 11).
4. **The pool is fixed at Boot**; buses are named, never held by index (indices shift).

### Decision 2: the bus layout is made in code at Boot; no `.tres`

`VoiceBusPool` (a `RefCounted`) is built by App at Boot stage 10 (ADR-0005 Decision 9's "the voice
bus pool") with the prefix App gives (`&"snd_"` in the game; each test its own) and the voice count
from Sound's knobs. It makes, in this order:

```
<p>out   send Master   effects: [0] AudioEffectStereoEnhance (pan_pullout 0, off in Stereo),
                                [1] AudioEffectHardLimiter (ceiling_db = output_ceiling,
                                    release = limiter_release, pre_gain_db 0)
<p>room  send <p>out   effects: [0] AudioEffectReverb (dry 1; wet, room_size, damping from the room)
<p>dry   send <p>out   no effects
<p>v00 .. <p>vNN  send <p>dry (switched per voice)   effects: [0] AudioEffectPanner (pan 0)
```

N = `max_voices` + `fade_spare_voices` + `interface_voices` + `music_voices` (32 + 4 + 6 + 2 = 44,
47 buses; at every knob's top 95; the spike ran 131). Building takes about 0.25 ms (Q9). Every call
looks a bus up by name (0.04 µs, Q9); a missing name is one fault and the call does nothing.
`teardown()` removes exactly its own names.

Why not a `.tres`: `set_bus_layout` replaces every bus, Master included, so it cannot carry a
test's prefix and its counts would not follow the knobs. The project has no
`default_bus_layout.tres` (Validation 9).

**What the owner changes by hand**: every number, in `assets/data/sound/` (Decision 13), in force
at the next start. The editor's bus panel shows nothing of ours; a later tuning harness in
`tools/sound/` may reload the files while running.

### Decision 3: groups are not buses

The player's five volumes are worked into each voice's own gain (formula 6's two `slider_gain`
terms), never a group bus. Why: a bus has one send, so a group bus before the Room/Dry choice needs
five echoes against rule 14's one; after it, a group could not be lowered without every group's
echo. Bus volume also steps (Q7) where the player's ramps. Sound sets each voice's gain anyway.

### Decision 4: Sound decides; `VoiceOutput` is the device

Sound (`src/audio/sound.gd`, a `Node`, the architecture's AudioRoot) holds every rule: names,
clocks, holds, the budget, formulas 1 to 6, walls, the room, the announcement. It touches no engine
audio API. It pushes, in its step, what each voice should be to a `VoiceOutput` (`@abstract`,
`RefCounted`):

- **`EngineVoiceOutput`** (the game): the `VoiceBusPool` and one `AudioStreamPlayer` per voice bus,
  added under Sound by `attach(parent)` from Sound's `_ready`. It writes only on change.
- **`RecordingVoiceOutput`** (`tests/support/fakes/`): the GDD's "stand-in device"; records every
  call per frame. A unit test runs Sound with no tree, buses or driver.

Why: the GDD's criteria name a stand-in (AC-29, AC-35), and under `run.sh` meters and `playing`
never move (Q8). The same seam takes the 2D fallback. Sound is `PROCESS_MODE_ALWAYS`: a tree pause
pauses pausable players and overwrites `stream_paused` (Q4).

### Decision 5: one way to ask

Every system asks through `SoundRequests`, handed in `setup`:

- `play(sound_name, request) -> SoundHandle`: answered at once (Playing, Sleeping or Refused with
  a reason); started by Sound's step in this frame's F6, after HUD and Combat presentation
  (ADR-0004 Decision 2), so a hit's sound starts in the hit's frame (rule 27, AC-29).
- `stop(handle)`: fade over `steal_fade`, then Ended.
- `place(handle, position)`: a moving source's position; a source that goes away stops calling.

`SoundRequest` is reused by its asker (`reset()`): `position`, `slot` 1 to 4, `source_key`
(`&"hero_<slot>"`, `&"creature_<number>"`, the asker's own, or `&""`), `pitch`, `from`, `performer`.

Outcomes at the call, in the GDD's order, each a reason on the handle: unknown name (rule 1, logged
once per name, `warn`); a bad slot or a Placed request with no position (`fault`); its clock not
running (rule 7, `fault`: a world system acted while stopped); `from` at or past the take's end
(`warn` once per name); `pitch` or `from` on a definition that does not take it (dropped, `warn`
once per name); `pitch` outside 0.5 to 2.0 (held to the nearest end, `warn`); beyond `far` (single
refused, loop sleeps); a group or Master at step 0 (single refused, loop sleeps); inside `min_gap`
(dropped, not reported); rule 17's higher line; rule 18's comparison. A second loop of one name for
one `source_key` returns the first's handle (Edge Cases).

**The announcement (rule 21)** is `SoundRequests.sound_requested(announced: SoundAnnouncement)`.
Each request of importance Tell or above that passes rules 1, 7, 11 and 16 adds one record: name,
caption key, importance, group, `source_key`, placement, angle from the view (Placed), slot (Slot),
`ear_gain` (formula 5's), and `heard` (false at step 0, Master 0, with no device or in the
background). Sound emits them as **one burst in its own step**, in request order, so every
announcement of a frame comes in that frame's F6 (ADR-0006's catalogue). Listeners only record
(the HUD, 42's captions). This is all Sound hands out for players who cannot hear; the display is
the interface's.

### Decision 6: clocks, holds and resumes

Each voice has a clock: its definition's, else its group's (rule 6). Per frame, Sound reads
`ClockView`:

| Clock | Held while |
|---|---|
| world | `world_running()` is false (Stopped, Staged, or the resume delay) |
| stage | `level_in_force()` is `STOPPED` |
| interface | never |

A request with `performer` true uses the stage clock until the first frame `level_in_force()` is
`RUNNING`, then the world clock (rule 6 and its Edge Case "an entrance ends while a performer's sound
plays"; provisional until system 39 is designed).

**Hold**: when a voice's clock stops, its hold gain falls to 0 in a straight line over `hold_fade`,
counted on the interface clock, on the player's volume (smoothed); when it reaches 0, Sound sets
`stream_paused` true (a further 10.6 ms engine ramp at near silence, Q3). The place is kept exactly
from that call (Q2). **Resume**: `stream_paused` false (10.6 ms engine ramp, Q3), and the hold gain
rises over `hold_fade`. A menu opened and closed in two frames dips and returns; nothing restarts.
A voice Fading out keeps fading on the interface clock and ends; it is never held half faded
(States). The place moves on during the fade (AC-09 allows it).

**Rule 7**: a request whose clock is held at the call is refused; a stop asked in frame N applies
at F0 of N+1, so a request in N starts. `Engine.time_scale` does not touch playback (Q4). This
settles architecture § 19 row 9: MEASURED.

### Decision 7: `follows_world_speed` by pitch; standstill by pause

For a voice on the world clock whose definition states `follows_world_speed` yes, while not held:
`pitch_scale = request pitch x take pitch spread x world_speed()` when `world_speed() > 0`; at
`world_speed() == 0`, `stream_paused` true with no designed fade (the engine's 10.6 ms ramp is the
least the engine gives, Q3) and the reckoned place stands still; when speed returns, unpaused.
Every other voice: `pitch_scale = request pitch x take pitch spread`. Interface and stage voices
ignore the field (rule 8, Edge Cases).

Products run from about 0.0004 to 2.25; the engine takes any value above 0 and refuses 0 with an
error (Q5), hence the pause at speed 0. Cost 7.2 µs for 38 players (Q5), written on change only.

### Decision 8: a voice's end, the pool and the budget

**`finished` is never connected.** Sound reckons each voice's place on our clock: each frame, a
voice that is neither held nor standing still advances by `interface_step() x pitch_scale`. A single
sound is Ended when its reckoned place reaches its take's length; the voice is then free for rule
18 at once. Why: under `run.sh` `finished` never comes (Q8), in real time it is 1 to 2 frames late
(spike), and ADR-0006 lets only App connect: 38 connections outside the catalogue. Our own
arithmetic needs none.

**Pool shares** (rule 18), sized from the knobs, made once:

| Share | Voices | Used by |
|---|---|---|
| counted | `max_voices` (32), of which `critical_reserve` (4) only for Critical | Ambience, Effects, Voices |
| fade spare | `fade_spare_voices` (4) | voices Fading out after rule 16, 17 or 18 displaced them (States: a fading sound uses a voice but is no longer counted) |
| interface | `interface_voices` (6), no reserve | Interface |
| music | `music_voices` (2) | Music (provisional; system 37 states its need, GDD rule 3) |

A displaced voice moves to the fade spare; if none is free, the oldest fading voice is halted at
once (`stop()`, the engine's 10.6 ms ramp, Q3). A free voice is chosen least recently ended first,
so a bus is reused as late as possible. Rule 18's comparison (importance, then the quietest by
formula 6 without the sliders, then the oldest; Critical never refused; among Critical the oldest
is weakest) uses each voice's loudness from Sound's last step and the new sound's at the call.
`critical_reserve` at or above `max_voices` is held to `max_voices - 1` and reported (ADR-0007
`CLAMP`, a cross-file check).

**Sleeping loops** use no voice. Every `recheck_time` on the interface clock each is tried for
distance (no wall ray, AC-35) and a free voice; it wakes over `wake_fade` from a random place drawn
from `sound.takes`.

**Takes and spread** (rule 15): never the last take again; pitch and level spread uniform; all
from the `sound.takes` presentation stream (ADR-0005 Decision 7), fixed by `FixedChance`.

### Decision 9: the mix each frame

For each live voice, Sound works out:

- **gain** = formula 6 (`level_db`, `take_db`, `duck_db`, `blocked_db`, `held_music_db`,
  `distance_gain`, both `slider_gain`s) x fade gain x hold gain x focus gain x lean correction,
  written to `volume_linear`. `duck_db` (formula 5) is worked out once a frame and moves at a steady
  rate on the interface clock (`duck_attack`, `duck_release`); `held_music_db` the same (rule 9).
- **lean**: Slot, formula 2 (`party_size` handed by App); Placed, formula 4 from above; Flat and
  Party 0. In Mono every lean is 0 and StereoEnhance sums stereo takes (Q7).
- **send**: Room when the group takes room sound and the room is not Open air, else Dry;
  interface-clock Voices go Dry while Stopped. A switch is click-free (Q11).
- **pitch**: Decision 7.

**Rule 9's "no world" modes** need the base mode, which `TopState` does not carry. Sound keeps a
mirror of the stack's mode ids from `mode_changed` (`ENTERED` pushes, `LEFT` pops, `REPLACED`
swaps the top, `BASE_REPLACED` resets to the entered mode; `PHASE_CHANGED` changes nothing); the
cut applies while `level_in_force()` is `STOPPED` and the bottom of the mirror is not in
`no_world_modes`. A `base_mode_id` on `TopState` would replace the mirror (an optional ask of
ADR-0004).

**Focus** (rule 23): on `focus_lost` with `mute_in_background` on, the focus gain and the Room bus
fall to 0 over `focus_fade`; `focus_regained` reverses it. Places go on. With no device
(`has_device()` false, as on Dummy) every request is still answered and announced (rule 22).

### Decision 10: walls, one call to `WorldQuery`

Rule 12 is one call of architecture § 13.3's `WorldQuery.ray(from, to, mask, out: RayHit) -> bool`,
from the listener to the source, with the mask ADR-0010 names for "solid, fixed parts of the world"
(cells and parts, a closed door included; creatures are not in it). A hit is blocked; a hit of kind
`NOT_LOADED` is blocked too (§ 13.3: "NOT_LOADED is a wall").

- **Budget**: at most `wall_rays_max` (8, § 17) a frame, about 12 µs. Starts first, in request
  order; then rechecks as they fall due, each Placed sound at most once per `recheck_time` (AC-35);
  none for sleeping loops.
- **Late**: a start that finds the budget spent plays unblocked and is first next frame; a late
  recheck keeps its last answer. A change takes `blocked_fade`. A full share needs about 2.1
  rechecks a frame.
- **The ask of ADR-0010**: name the mask; confirm one ray costs under 5 µs on the reference machine
  (so 8 cost under 0.04 ms); confirm a ray that starts or ends inside a body does not report a hit
  at its own start. Sound's tests use `FakeWorldQuery` with scripted hits.

### Decision 11: room sound, one Room bus

The room in force is the room sound of the room the listener is in, from `ListenerView` (Decision
14). `&""`, `open_air`, or an id not in the room table (logged once) mean Open air.

- **Mapping** to the reverb, until the audio owner sets overrides by ear (§ 19 row 24): `wet =
  10 ^ (wet_db / 20)`, `room_size = clamp(decay_s / decay_full_s, 0, 1)`, `damping = damping`, `dry`
  1, other settings at the engine's defaults; a room row's `reverb_wet`, `reverb_room_size` or
  `reverb_predelay_ms`, when set, replaces the worked value. `wet` is not a calibrated dB (spike).
- **A change of room**: the three values move in a straight line over `room_change_time`, once a
  frame; to or from Open air, `wet_db` moves to or from -60 dB, the others at once (rule 14). At
  Open air every voice goes to Dry.
- **Stopped**: interface-clock Voices go to Dry; the Room bus gain steps to 0 over `hold_fade`;
  then the reverb is **removed and a new instance added**, dropping the tail (Q6; turning it off
  keeps it). After Stopped the gain returns over `hold_fade`. The steps are unsmoothed (Q7);
  Validation 18 listens.

### Decision 12: the limiter and the output bus

`AudioEffectHardLimiter` on `<p>out` with `ceiling_db = output_ceiling` (-1 dB; range -3 to -0.1),
`pre_gain_db` 0, `release = limiter_release` (data, starting at the engine's 0.1 s). It holds the
ceiling exactly (Q10; spike). Before it, `AudioEffectStereoEnhance` with `pan_pullout` 0 is enabled
only in Mono (Q7). These are the only effects on the mix; Master has none.

### Decision 13: data, files and the asset pipeline

In ADR-0007's forms, under `assets/data/sound/`, read by `SoundSchema`:

| File | Kind | Holds | Bad value |
|---|---|---|---|
| `sound_knobs.json` | knobs, required | every Design knob of the GDD's Tuning Knobs with its safe range; the five volume defaults; `volume_steps` (held to 10: the GDD says it is not a knob, and code holds no tuning number); `takes_seed`; `wall_rays_max` (8; 1 to 32); `fade_spare_voices` (4; 0 to 16); `music_voices` (2; 1 to 4, provisional); `limiter_release` (0.1 s; 0.01 to 1); `decay_full_s` (4.0; 1 to 10); `keep_level_across_lean` (false); `no_world_modes` (`boot`, `loading`, `title`) | `CLAMP` (ADR-0007 knobs); `critical_reserve` by the cross-file check of Decision 8 |
| `sound_profiles.json` | table, required | `id`, `near` 0.5 to 20, `far` up to 400; a row check `far >= near + 1` | `REFUSE_ROW` (rule 11) |
| `sound_rooms.json` | table, required | `id`, `wet_db` -30 to -6 `nullable()` (unset is "off"), `decay_s` 0.2 to 4.0, `damping` 0 to 1, and the three by-ear overrides, each `nullable()` | `REFUSE_ROW` (rule 14) |
| `sound_defs.json` | table, required | Sound's own definitions (the options screen's samples) | `REFUSE_ROW` (rule 2) |
| `feedback_sounds.json` and other owners' files | `extra_rows_file(..., into_table = sound_defs)` | each system's own list: Combat presentation rule 46's 142 rows first (TR-feedback-015) | `REFUSE_ROW` |

A definition row: the sound's name; `group`, `placement`, `clock` (optional) as words;
`importance` 1 to 5; `follows_world_speed`, `loop`, `through_walls`, `takes_pitch`, `takes_from`
flags (optional, false); `takes`, a list of 1 to 8 paths under `res://assets/audio/`; `level_db`
-24 to 6; `pitch_spread` 0 to 2 (semitones) and `level_spread` 0 to 3 (dB), optional 0; `profile`, a
`ref` to `sound_profiles`, required when Placed (row check); `max_instances` 1 to 8 and `min_gap` 0
to 2 s, `optional_from_knob` of the two defaults; `visible_equivalent`, a string required at
importance 3 and above (row check, rule 21); `caption_key`, an optional `text_key`. Load-time reports
(`REPORT`): a Tell or above under `duck_gain_floor` at its feet (formula 5); a loop of importance
Tell or above outside Music and Ambience (rule 20). Rows become sealed `SoundDef` records.

**The sound's name is dotted** (`hero.fall`), which ADR-0007's identifier rule refuses. An ask of
ADR-0007: a dotted key kind with no text check, usable as a key and `ref` target (Risk 10).

**A missing sound file**: in `_ready`, a take that `ResourceLoader.exists` denies, or that loads as
no `AudioStream`, is dropped with one `warn` naming file and definition; a definition left with no
take is not added, so a request for it is rule 1's unknown name. Boot never stops for sound (rule
22). Shipped data is caught by Validation 10. Checking `exists` first prints no engine error (Q13).

**The asset pipeline rules** (rule 25; the importer's options, Q13):

1. WAV, imported as `AudioStreamWAV`, QOA (the default) unless the audio owner changes it by ear.
2. Party, Slot and Placed sounds are **one channel**, with `force/mono` on as a guard.
3. Ambience, Effects and Voices at **at most `period_rate`** (22,050), `force/max_rate` as a guard.
4. **Loops** carry points in the file (`edit/loop_mode` 0) or in `edit/loop_mode` 2 with begin and
   end in samples (Q13); a single sound has no loop.
5. Music's format is system 37's; a Flat sound may be stereo.

### Decision 14: the listener, places and sources that go away

`ListenerView` (Sound's narrow base, built by App as an adapter) gives each frame the listener's
transform and the room sound id of the room it is in. App's adapter reads Movement's view (system
2), the staged camera when system 39 exists, and World structure's rooms (ADR-0001's `RoomInfo.sound`
on the rooms' boxes; system 3). Tests use a settable fake.

Rule 26: on `area_left`, Sound records; its next step ends every world and stage voice (`stop()`,
Q3) and forgets sleeping ones. Every place change is behind Loading (ADR-0008), so this covers
unloading. A source removed in play is stopped by its owner (`stop(handle, true)`, `unload_fade`).
Nothing is saved; after a load, owners ask again.

Ground kinds (ADR-0001 by face range, ADR-0010's list) never reach Sound: Combat presentation picks
a footfall's name by the kind it hears in `footfall(ground_kind)`.

### Decision 15: what App wires to Sound

Sound holds no `Deferrer` and connects nothing. App's `wire_sound` (16th in ADR-0006's wiring
order) connects four signals; each handler only records into Sound's own state:

| Signal | Handler records |
|---|---|
| `ModeRequests.mode_changed(change)` | the change, for the mode mirror (Decision 9) |
| `InputActions.focus_lost()` / `focus_regained()` | the focus flag (Decision 9) |
| `WorldStructure.area_left(place_name)` | "end world and stage voices" (Decision 14) |

`level_changed` is not needed (Sound reads `ClockView`); an ask of ADR-0006 to drop Sound from that
row and to add the three rows above. No `AudioStreamPlayer.finished` and no other engine signal is
connected (Decision 8). `teardown()` disconnects its incoming connections (ADR-0006's form), halts
every voice, clears its queues and handles, and calls the output's and the pool's `teardown()`.

### Decision 16: tests on the Dummy driver; readable levels

- **Unit**: Sound with `RecordingVoiceOutput`, `FixedChance`, `FakeWorldQuery`, a fake
  `ListenerView`, `ClockView` from a `ClockWriter`; no tree.
- **Integration**: `EngineVoiceOutput` under `scene_root` with a test prefix on Dummy (Q1),
  asserting engine **state** read back (pan, send, `volume_linear`, `pitch_scale`, `stream_paused`,
  reverb, limiter, `bus_count`). **No test asserts on a peak meter, `playing` or the playback
  position**: under `run.sh` they do not move (Q8).
- **Heard levels**: the capture rig in movie mode under Xvfb, by hand (architecture § 11.3).
- `levels(out: Array[VoiceLevel])` replaces § 13.4's `levels() -> Dictionary`: typed, refilled in
  place (an `out` parameter, § 17's guidance), one row per voice.

### Architecture Diagram

```
 askers (F2..F6)                         Sound (Node, f6_present step, ALWAYS)
 Combat presentation --+                 +--------------------------------------------+
 HUD, kit (present) ---+--SoundRequests->| requests (outcome at once) -> start in F6  |
 Music (37, later) ----+   play/stop/    | clocks: ClockView (hold, speed, level)      |
                           place         | ListenerView (transform, room id)           |
 App wiring (Boot) --- mode_changed ---->| WorldQuery.ray (<= wall_rays_max a frame)   |
     focus_lost/regained, area_left ---->| ChanceSource "sound.takes"                  |
                                         | formulas 1-6, budget, fades, room, mirror   |
 listeners (record) <- sound_requested --| one burst in its step                       |
                                         +--------------------|-----------------------+
                                                VoiceOutput   v
                     EngineVoiceOutput (game)            RecordingVoiceOutput (tests)
  <p>v00..vNN [Panner] --send--> <p>room [Reverb dry 1] --+
  AudioStreamPlayer x N          <p>dry  ----------------+--> <p>out [StereoEnhance(mono)]
  (volume_linear, pitch_scale,                                [HardLimiter] --> Master
   stream_paused)
```

### Key Interfaces

```gdscript
# src/audio/sound_requests.gd
## The one way to ask for a sound. Faked by RecordingSoundRequests.
@abstract class_name SoundRequests extends RefCounted
## Rule 21, one burst in Sound's f6_present step, in request order. Listeners only record.
signal sound_requested(announced: SoundAnnouncement)
## Answered at once; the voice starts in this frame's Sound step. Never null.
@abstract func play(sound_name: StringName, request: SoundRequest) -> SoundHandle
## Fades over steal_fade (or unload_fade when source_gone), then Ended. Unknown or ended: nothing.
@abstract func stop(handle: SoundHandle, source_gone: bool = false) -> void
## Moves a Placed sound's source for this frame on. Ignored for other placements.
@abstract func place(handle: SoundHandle, position: Vector3) -> void
## True only during Sound's burst. Tests and debug asserts only (ADR-0006).
@abstract func is_announcing() -> bool

# src/audio/sound_request.gd
## A request's placement needs and optional values (rule 1a). Reused by its asker.
class_name SoundRequest extends RefCounted
var position: Vector3                 # Placed
var has_position: bool = false
var slot: int = 0                     # Slot: 1 to 4
var source_key: StringName = &""      # who makes it: rules 16 note, 17, a loop's one per source
var pitch: float = 1.0                # 0.5 to 2.0, only where the definition takes it
var from: float = 0.0                 # seconds into the take, only where the definition takes it
var performer: bool = false           # a staged performer (rule 6); system 39
## Back to the defaults above.
func reset() -> void

# src/audio/sound_handle.gd
## One asked-for sound. Written only by Sound; read by its asker.
class_name SoundHandle extends RefCounted
enum State { REFUSED, PLAYING, HELD, SLEEPING, FADING, ENDED }
func state() -> SoundHandle.State
## &"" unless REFUSED: unknown_name, bad_request, clock_stopped, past_end, beyond_far,
## volume_zero, min_gap, line_taken, no_voice.
func refusal() -> StringName

# src/audio/sound_announcement.gd: one per rule-21 sound; never changed after the emit.
# Fields: sound_name, caption_key (&"" none), importance (3 to 5), group, source_key, placement
# (flat, party, slot, placed), angle_deg (Placed, else 0), slot (Slot, else 0), ear_gain, heard.
class_name SoundAnnouncement extends RefCounted

# Sealed records (ADR-0007 Decision 7), fields as Decision 13: SoundDef, SoundProfile, RoomSound,
# SoundKnobs. SoundOptions: steps (PackedInt32Array: Master, Music, Effects, Voices, Interface),
# mono, mute_in_background (rules 4 and 23).

# src/audio/listener_view.gd
## Where sounds are heard from (rule 10); App builds the adapter (Decision 14).
@abstract class_name ListenerView extends RefCounted
@abstract func listener_transform() -> Transform3D
## The room sound id of the room the listener is in; &"" when none.
@abstract func room_sound_id() -> StringName

# src/audio/take_loader.gd
## Loads one take. ResTakeLoader checks ResourceLoader.exists first; ToneTakeLoader (tests) makes
## tones in code. Null when missing (Decision 13).
@abstract class_name TakeLoader extends RefCounted
@abstract func load_take(path: String) -> AudioStream

# src/audio/voice_output.gd
## The device: what Sound pushes each frame. Voice ids are 0..voice_count()-1.
@abstract class_name VoiceOutput extends RefCounted
@abstract func voice_count() -> int
@abstract func has_device() -> bool
## Players become children of parent (EngineVoiceOutput); the recording output does nothing.
@abstract func attach(parent: Node) -> void
@abstract func start(voice: int, stream: AudioStream, from: float, pitch: float, gain: float,
    lean: float, to_room: bool) -> void
## stop(): the engine's own 10.6 ms ramp (Q3).
@abstract func halt(voice: int) -> void
@abstract func set_gain(voice: int, gain: float) -> void       # volume_linear
@abstract func set_lean(voice: int, lean: float) -> void       # the panner's pan
@abstract func set_to_room(voice: int, to_room: bool) -> void  # set_bus_send Room or Dry
@abstract func set_pitch(voice: int, pitch: float) -> void     # pitch > 0
@abstract func set_paused(voice: int, paused: bool) -> void    # stream_paused
@abstract func set_room(wet: float, room_size: float, damping: float, predelay_ms: float) -> void
@abstract func set_room_gain(gain: float) -> void
## Remove the reverb and add a new instance: drops the tail (Q6).
@abstract func drop_room_tail() -> void
@abstract func set_mono(on: bool) -> void
@abstract func teardown() -> void

# src/audio/voice_bus_pool.gd
## Every bus Sound uses, made now, named prefix + out, room, dry, v00.. (Decision 2).
class_name VoiceBusPool extends RefCounted
func _init(prefix: StringName, voices: int, ceiling_db: float, limiter_release: float,
    logger: Log) -> void
func voice_bus(voice: int) -> StringName
func room_bus() -> StringName
func dry_bus() -> StringName
func out_bus() -> StringName
## Removes exactly its own buses, looked up by name. Safe to call twice.
func teardown() -> void

# src/audio/engine_voice_output.gd
class_name EngineVoiceOutput extends VoiceOutput
func _init(pool: VoiceBusPool, logger: Log) -> void

# tests/support/fakes/recording_voice_output.gd: the stand-in device
class_name RecordingVoiceOutput extends VoiceOutput
func _init(voices: int, device: bool = true) -> void
## Calls since the last take, in order, as VoiceCall rows (frame, call, voice, values).
func take_calls(out: Array[VoiceCall]) -> void

# tests/support/fakes/recording_sound_requests.gd: records every call; play answers PLAYING
# unless refuse_name was called; announce(a) emits sound_requested for listener tests.
class_name RecordingSoundRequests extends SoundRequests

# src/audio/voice_level.gd: one row of levels(), refilled in place. Fields: voice, sound_name,
# state (SoundHandle.State), gain (linear, as pushed), lean, to_room, pitch, place_s, blocked.
class_name VoiceLevel extends RefCounted

# src/audio/sound_formulas.gd: pure (formulas 1 to 6), static, unit tested alone
class_name SoundFormulas extends RefCounted
static func slider_gain(step: int, volume_steps: int, slider_range_db: float) -> float
static func slot_pan(slot: int, party_size: int, party_pan_width: float) -> float
static func distance_gain(d: float, near: float, far: float, falloff_power: float) -> float
static func pan(angle_deg: float, pan_width: float) -> float
## Seen from above; positive is to the right; 0 for a source at or straight above the listener.
static func angle_deg(listener: Transform3D, source: Vector3) -> float

# src/audio/sound.gd
## System 36. Built by App at stage 10: setup, then add_child under App (AudioRoot).
class_name Sound extends Node
## Stores references only (ADR-0005). party_size is Heroes and party's.
func setup(clocks: ClockView, defs: Array[SoundDef], profiles: Array[SoundProfile],
    rooms: Array[RoomSound], knobs: SoundKnobs, party_size: int, output: VoiceOutput,
    takes: TakeLoader, listener: ListenerView, query: WorldQuery, chance: ChanceSource,
    logger: Log) -> void
func requests() -> SoundRequests
## A command from Settings or the options screen's step (ADR-0015); a slider change is heard at
## the next Sound step.
func set_options(options: SoundOptions) -> void
func present(clocks: ClockView) -> void            # step, f6_present, after Combat presentation
func levels(out: Array[VoiceLevel]) -> void       # tests and the tuning harness
## Disconnects, halts every voice, clears, tears down output and pool. Emits nothing.
func teardown() -> void
func _on_mode_changed(change: ModeChange) -> void
func _on_focus_lost() -> void
func _on_focus_regained() -> void
func _on_area_left(place_name: StringName) -> void
```

`VoiceCall` is the recording's sealed row (`frame`, `call`, `voice`, `values`), a global class.
Names checked by eye against `Object`, `RefCounted`, `Node` and `Resource` in the 4.7.2 class
reference: `play`, `stop`, `place`, `start`, `halt`, `attach`, `levels`, `present`, `reset`,
`state`, `refusal`, `from`, `slot` and the rest shadow none (`Node` has no `play` or `stop`; `free`,
`set_name`, `get_name` are avoided). Every type in the signal is a global `class_name` (ADR-0006
Decision 2).

### Implementation Guidelines

1. Sound **must** reach the engine's audio only through `VoiceOutput`; `EngineVoiceOutput` and
   `VoiceBusPool` are the only files in `src/` that may name `AudioServer`, `AudioStreamPlayer` or an
   `AudioEffect` (CI grep).
2. No code in `src/` **may** connect `finished` or any `AudioStreamPlayer` signal, write
   `pitch_scale = 0`, use `set_bus_effect_enabled` or `set_bus_bypass_effects` on the Room bus,
   call `AudioServer.set_bus_layout`, remove a bus it did not make, or hold a bus index across calls
   (CI grep for the first four).
3. The project **must not** contain `default_bus_layout.tres`, and `audio/buses/default_bus_layout`
   **must** stay unset (Validation 9).
4. Sound's `process_mode` **must** be `PROCESS_MODE_ALWAYS`.
5. A hold **must** fade the player over `hold_fade` and then set `stream_paused`; a resume
   unpauses and then fades in. A standstill at world speed 0 sets `stream_paused` with no fade of
   ours.
6. A voice's end **must** be reckoned from its take's length and its pitch on our clock; nothing
   waits on the engine.
7. Every loudness change **must** go through the player's `volume_linear`; bus volume is used only
   for the Room bus's hold and focus steps.
8. Sound **must** write to the output only on change, and **must** spend at most `wall_rays_max`
   rays a frame.
9. Sound's handlers **must** only record (ADR-0006 Decision 5); its burst of `sound_requested` comes
   from its own step.
10. Every value in Decision 13 **must** come from `assets/data/sound/`; no number of the GDD's
    Tuning Knobs in code.
11. Every take **must** be checked with `ResourceLoader.exists` before `load`.
12. Tests **must not** assert on bus peak meters, `playing` or the playback position (Q8).

## Alternatives Considered

### Alternative 1: `AudioStreamPlayer2D` per voice, placed by the game

- **Pros**: a smoothed lean (spike). **Cons**: the lean depends on window width, lands a frame late,
  needs a 2D listener; centre 6 dB down (spike). **Rejection Reason**: more parts for one gain; kept
  as Risk 1's fallback.

### Alternative 2: our own mixer on `AudioStreamGenerator`

- **Cons**: 0.4 to 1.1 ms a frame for 24 voices; 40 to 60 ms of queue; a hitch is a dropout
  (spike). **Rejection Reason**: latency for nothing the buses cannot do.

### Alternative 3: a `.tres` bus layout the owner opens in the editor

- **Cons**: replaces every bus; no prefix; fixed count. **Rejection Reason**: Decision 2.

### Alternative 4: group buses with the player's volumes on them

- **Cons**: one send per bus means one echo per group, against rule 14; bus volume steps (spike).
  **Rejection Reason**: Decision 3.

### Alternative 5: hold by the tree's pause, or by `stream_paused` alone

- **Cons**: three clocks are not one pause; the engine's ramp is a fixed 10.6 ms (Q3); a tree pause
  overwrites `stream_paused` (Q4). **Rejection Reason**: Decision 6.

### Alternative 6: hear `finished` through App's wiring

- **Cons**: late in real time, never under `run.sh` (Q8); up to 95 connections outside the
  catalogue. **Rejection Reason**: Decision 8.

## Consequences

### Positive

- One way to ask; one double for askers and one for the device.
- Every rule is plain GDScript on our clocks, testable with no tree or driver.
- Holds keep the place exactly (Q2) without a click (Q3); audio cannot drift from our clocks (Q4).
- Tests are isolated by prefix and leave `bus_count` as found (Q9).

### Negative

- Sound writes every voice's gain and lean each frame (Performance).
- The lean steps per mix block until judged (caution 1); the Room bus's steps are unsmoothed (Q7).
- A mode-stack mirror lives in Sound; the editor's Audio panel shows nothing.

### Neutral

- Departures from architecture § 4.3 and § 13.4 (limiter on `<p>out`, groups not buses, typed
  `levels(out)`), for its owner. Music has two voices until system 37 says otherwise.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| 1. The stepped lean is heard as zipper noise (caution 1) | Validation 17 | `AudioStreamPlayer2D` behind `VoiceOutput` (Alternative 1) |
| 2. Rule 14's rooms do not map onto `AudioEffectReverb` | Validation 19, the owner's ear | Per-row overrides (Decision 11); `AudioEffectDelay` plus a filter as a "period" echo, measured first |
| 3. The Room bus's hold or focus steps click | Validation 18 | Cut the bus a frame after the room-fed voices |
| 4. `play()` on a reused voice clicks | Validation 18 | `halt()` one frame before reuse |
| 5. The hard limiter pumps audibly at 32 loud voices | Validation 20 | Raise `limiter_release`; lower level defaults; the GDD's ceiling stays |
| 6. A real driver's latency passes rule 27's 50 ms target | Validation 23 (AC-29a) | Shorter driver buffer (`audio/driver/output_latency`), measured on the reference machine (ADR-0013) |
| 7. Device loss or arrival breaks rule 23 | Validation 22 | A restart message, by GDD amendment |
| 8. ADR-0010 gives no mask or cheap ray | ADR-0010's review | `through_walls` on more definitions |
| 9. The mode mirror drifts from Game flow's stack | Validation 7 | ADR-0004's `base_mode_id` |
| 10. ADR-0007 gives no dotted key kind | ADR-0007's answer | `__` for `.` in files, mapped back at load |

## GDD Requirements Addressed

| Requirement | GDD rule | How this record satisfies it |
|---|---|---|
| TR-sound-001 | sound-playback-and-mix.md rules 1, 1a, 2 | Decision 5 (`play` by name, outcomes, `pitch` and `from` only where taken) and Decision 13 (definitions as data, refused rows) |
| TR-sound-002 | rules 3, 4, formula 1 | Decision 3: groups as gains on each voice, not buses; Decision 9's `slider_gain` per group and Master |
| TR-sound-003 | rules 5, 18 | Decision 8: shares, reserve, comparison, Critical never refused, displaced to the fade spare |
| TR-sound-004 | rules 6, 7 | Decision 6: per-voice clock, fade then `stream_paused`, place kept (Q2), rule 7 refusals |
| TR-sound-005 | rule 8 | Decision 7: `pitch_scale` x world speed for `follows_world_speed` only; pause at speed 0 |
| TR-sound-006 | rule 9 | Decision 9: `held_music_db` on Stopped levels outside `no_world_modes`, via the mode mirror |
| TR-sound-007 | rules 10, 11, 13, formulas 2 to 4 | Decisions 9 and 14: our formulas, lean on the panner, `ListenerView` |
| TR-sound-008 | rule 12 | Decision 10: one `WorldQuery.ray` call, at most 8 a frame; **partly**: the mask is ADR-0010's ask |
| TR-sound-009 | rule 14 | Decision 11: one Room bus, straight-line change, tail dropped on Stopped (Q6) |
| TR-sound-010 | rule 15 | Decision 8: `sound.takes` presentation stream; `FixedChance` in tests |
| TR-sound-011 | rules 16, 17 | Decisions 5 and 8: `min_gap` on the sound's clock, oldest replaced, one Voices line per `source_key` |
| TR-sound-012 | rule 19, formula 5 | Decision 9: one `duck_db` a frame, steady rate on the interface clock |
| TR-sound-013 | rules 20 to 22 | Decision 13's load reports (rules 20, 21), Decision 5's announcement, Decision 8 (no wait on an end) |
| TR-sound-014 | rule 23 | Decisions 9 and 12: Mono by pans 0 and StereoEnhance (Q7); focus fade; output states |
| TR-sound-015 | rule 24 | Decision 12: `AudioEffectHardLimiter` at `output_ceiling` on the whole mix (Q10) |
| TR-sound-016 | rule 25 | Decision 13's pipeline rules and the shipped-data test (Validation 10) |
| TR-sound-017 | rule 26 | Decision 14: `area_left` ends world and stage voices; owners stop their loops |
| TR-sound-019 | Open Questions (levels readable, no device) | Decisions 4 and 16: `levels()`, the recording device, Dummy-driver tests, engine state read back |
| TR-feedback-007 | combat-presentation-and-feedback.md rule 11, formula 1 | Decisions 5 and 7: `from`, `stop` within `steal_fade`, start in the frame, pitch x world speed for the four wind-up names; formula 1 itself is Combat presentation's |
| TR-feedback-011 | rules 30, 31, 39, 41, formulas 5, 7 | Decisions 5, 8, 9: Placed and Slot placement, `pitch` for rank, rule 17 per `source_key`; which sound and how many cry is 31's |
| TR-feedback-015 | rule 46 | Decision 13: `feedback_sounds.json` as extra rows into `sound_defs`, checked by Sound's row spec |

## Performance Implications

| Item | Figure | Source |
|---|---|---|
| Mixer, 32 voices bus + panner | 2.5% of one core (64: 4.3%) | MEASURED, spike, container CPU |
| `play()` and all updates, 32 voices | under 0.1 ms a frame | MEASURED, spike |
| `pitch_scale` or `stream_paused` on 38 players | 7.2 / 7.3 µs | MEASURED, Q5 |
| 8 wall rays | about 12 µs | MEASURED per ray (§ 17), multiplied |
| Bus lookups by name, about 100 a frame | about 4 µs | MEASURED per call (Q9), multiplied |
| Idle pool, 47 buses | not distinguishable from none | MEASURED, Q9 (10 ms resolution) |
| Sound's own GDScript (formulas, budget, room) for 44 voices | 0.1 to 0.2 ms | GUESSED; AC-35a measures it on the reference machine |
| Building the pool | about 0.25 ms once | MEASURED, Q9 |
| Loading takes at Boot (142 definitions, small WAVs) | not measured | the first story measures it |

Total guessed under the 0.5 ms proposal. Memory: every take is held from Boot; the GDD's open
question on how many recordings may be held is ADR-0013's.

## Migration Plan

None: no code exists. The first story builds `SoundFormulas` with its unit tests, `VoiceBusPool`,
`EngineVoiceOutput`, `RecordingVoiceOutput`, and Sound's rules 1, 1a, 2, 5 to 7 and 16 to 18 with
the stand-in, then an integration test of the pool's names and teardown. Rollback: the `VoiceOutput`
seam takes Alternative 1 without touching the rules.

## Validation Criteria

Unit tests (runner, `tests/unit/sound/`, `RecordingVoiceOutput`):

1. Formulas 1 to 6 at the GDD's examples and boundaries (AC-13 to 15, 21, 21a, 31, 32).
2. `play`'s outcomes in Decision 5's order, with log counts (AC-01, 02, 10, 18a, 19, 20).
3. Rule 18: shares, reserve, comparison, Critical over the oldest Critical, the fade spare and its
   overflow halt (AC-05, 06, 06a); live voices never above the output's count (AC-35).
4. Holds: gain falls over `hold_fade`, then one `set_paused(true)`; resume reverses; a two-frame
   menu dips and returns; a fading voice finishes (AC-07, 08, 30).
5. `follows_world_speed`: pitch = request x spread x speed; at speed 0 one pause, place still;
   stage and interface voices untouched (AC-11).
6. A single sound Ends when its reckoned place reaches its length, at pitch 0.5, 1 and 2.
7. Rule 9 through the mirror for every `ModeChange` kind, a Notice over Loading included.
8. Walls: at most `wall_rays_max` a frame, starts first, each Placed sound at most once per
   `recheck_time`, none for sleeping loops (AC-16's logic, AC-35).

Integration tests (runner, `tests/integration/sound/`, the Dummy driver):

9. The pool: names with the test's prefix, sends and effects as Decision 2; `bus_count` unchanged
   after `teardown()`; no `default_bus_layout.tres` in the project.
10. Shipped data: every take exists and loads; Party, Slot and Placed takes mono; Ambience, Effects
    and Voices takes at most `period_rate`.
11. After a step, the panner's `pan`, `get_bus_send`, `volume_linear`, `pitch_scale` and
    `stream_paused` match `levels()` for every voice; after `hold_fade`, `stream_paused` is true.
12. Room: straight-line values over `room_change_time`; Open air all Dry; on Stopped a new reverb
    instance and interface-clock Voices on Dry (AC-17). Mono: pans 0 and StereoEnhance on next frame.
13. AC-24: the combat room's automated run ends the same with the engine output and with a
    recording output that reports no device. AC-29: a hit's sound is started in the hit's frame.

Heard levels (capture rig, movie mode under Xvfb, by hand): 14. AC-26, 32 voices at +6 dB never
pass `output_ceiling`; 15. a hold's fade has no step above 0.002 at a constant 0.5; 16. a Stopped
room's tail is gone within `hold_fade` and does not return.

Real machine, a person listening (results written in `production/qa/`):

17. **Lean steps.** A placed loop (a tone, then noise) 5 m to the side; turn at full speed left and
    right for 30 s, on headphones then speakers. Any zipper noise: Risk 1's fallback.
18. **Clicks.** Pause menu open and shut ten times over a loop and a wind-up; a displaced sound; one
    short sound 20 times quickly.
19. **Rooms.** Each test sound in Stone hall, Wood, Cave, Small room, Open air; set overrides in
    `sound_rooms.json` until each sounds right.
20. **Limiter.** The AC-26 scene: pumping or distortion?
21. **Slowed moments.** A tell in each of the three: the crest lands on the release; nothing else
    bends.
22. **Devices.** Start with none; plug one in; unplug in play; change the system default (AC-25).
23. **Latency (AC-29a), this record's method.** On the reference machine at 60 fps, a harness in
    `tools/sound/` asks for a click and flashes the screen white in one frame, 50 times; a camera at
    240 frames a second or more by the speaker; count frames from flash to waveform. Cross-check
    with `get_output_latency()` plus `get_time_to_next_mix()` logged at each request (0 on Dummy).
24. **Mute in background and Mono**, by ear.

## Related

- Architecture § 4.3, § 6.5, § 6.9, § 11.3, § 13.2, § 13.4, § 17, § 18, § 19 rows 9, 20, 24, 25.
- ADR-0004 (clocks, F6 order, focus in F2), ADR-0005 (injection, streams, teardown, stage 10),
  ADR-0006 (wiring, handlers, `sound_requested`), ADR-0007 (data forms), ADR-0001 (`RoomInfo.sound`,
  ground kinds), ADR-0008 (`area_left`, places behind Loading), ADR-0009 (`focus_lost`,
  `focus_regained`), ADR-0010 (the walls ray, not written).
- GDDs: `sound-playback-and-mix.md`; `combat-presentation-and-feedback.md` rules 11, 12, 30, 31,
  39, 41, 46, formulas 1, 5, 7; `game-flow.md` rules 6, 7, 9, 17; `accessibility-requirements.md`.
- `prototypes/sound-voice-spike/README.md`.

### Asks of other documents

| Of | Ask |
|---|---|
| ADR-0010 | The collision mask for sound walls; one ray under 5 µs on the reference machine; no hit at a ray's own start (Decision 10) |
| ADR-0006 | Catalogue: add Sound R to `InputActions.focus_lost`, `focus_regained` and `WorldStructure.area_left`; drop Sound from `level_changed`; `sound_requested(announced: SoundAnnouncement)` as its signature |
| ADR-0007 | A field kind for dotted names (rule 32's key form, no text check), usable as a key and a `ref` target |
| ADR-0004 (optional) | `base_mode_id` on `TopState`, to retire Sound's mode mirror |
| ADR-0005 | Stage 10 builds `VoiceBusPool`, `EngineVoiceOutput`, `ResTakeLoader`, the `ListenerView` adapter, then `Sound.setup` and `add_child`; `Services` gains `voice_output` |
| ADR-0008 / system 3 | The room sound id of the room at a point, for App's `ListenerView` adapter |
| ADR-0015 | Settings calls `Sound.set_options` with the seven options at start and on each change |
| Architecture | § 4.3: limiter on `<prefix>out`, not Master; groups not buses. § 13.4: Sound's `setup` as here, `levels(out)`, `place` on `SoundRequests`. § 13.5: add `SoundAnnouncement`, `VoiceOutput`, `ListenerView`, `TakeLoader`. § 19 row 9: closed by Decision 6 (MEASURED) |
| Sound GDD | Rule 3 / Tuning Knobs: `music_voices` until system 37 states its need. § 19 row 25: is `keep_level_across_lean` wanted. AC-29a: the method of Validation 23. Rule 23: device hot-plug behaviour is not measured |
| Combat presentation GDD | Footfalls named by ground kind (`footfall(ground_kind)`), from ADR-0010's list |
| System 37 (later) | Music's structure, cue changes and voice need; a later record decides them |

## Review record

Written 2026-12-12; not yet reviewed.
