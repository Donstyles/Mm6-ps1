# ADR-0012: Sound

## Status

Accepted

> Accepted on 2026-12-13 by the owner's own word, set by the coordinating agent (the
> template's rule). Asked whether to mark thirteen records accepted (ADR-0004 to ADR-0013,
> ADR-0015, ADR-0017 and ADR-0018, holding back ADR-0014 while a new way of making creatures
> is tried), the owner answered "Yes". The reviews are in this record's Review record.

## Date

2026-12-12

## Last Verified

2026-12-12 (the probes ran past midnight into 2026-12-13), Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf),
agents' cloud container, Linux, no sound card, no person. Two kinds of run: real time headless
(`--headless --max-fps 60`, the Dummy driver, 4096-frame mix blocks), and frame-exact Movie Maker
under Xvfb (`xvfb-run -a godot --rendering-driver opengl3 --write-movie x.avi --fixed-fps 60`,
48 kHz, 800 samples a frame), the sound-voice spike's two methods. The probes are in
`prototypes/adr-probes/adr-0012/` (its README maps each to a question and gives the commands);
`env`, `hold` and `runner` were run again from that copy on 2026-12-13 and matched. The spike's
`prototypes/sound-voice-spike/REPORT.md` and `README.md` are the rest of the measured ground. All
MEASURED:

| Probe | What it showed |
|---|---|
| Q1 env | `--headless` alone gives the Dummy driver, 44.1 kHz, one bus, with or without `--fixed-fps 60`: `run.sh` already runs on it |
| Q2 hold | `stream_paused` true: place 0.5718 s at +0.3 s and at +1.3 s; meter -200 dB; `playing` reads **false** while paused. Unpaused: goes on from 0.5718 |
| Q3 clicks | Movie, constant 0.5 input: `stream_paused` true or false, and `stop()`, each ramp linearly over 507 samples (10.6 ms), largest step 0.00098. `play()` starts with a full step |
| Q4 time | `Engine.time_scale` 0.25: ignored by playback. Tree paused: a `PAUSABLE` player stops and the engine **sets its `stream_paused`**; `ALWAYS` plays on |
| Q5 pitch | `pitch_scale` 0.5, 2.0, 0.2: 0.46, 2.04, 0.20 s per wall second. `pitch_scale = 0` prints an engine `ERROR` and keeps the old value; 0.001 is accepted. 38 players: `pitch_scale` 7.2 µs, `stream_paused` 7.3 µs |
| Q6 tail | Room reverb (dry 1, wet 0.5, room 0.9) after a 0.2 s tone: turned off with `set_bus_effect_enabled` or `set_bus_bypass_effects`, the tail **came back** when turned on (peak 0.975); **removing it and adding a new instance dropped the tail** (0.0) |
| Q7 mute, mono | `set_bus_mute` and bus volume 0: in force at the next sample, no ramp seen. `AudioEffectStereoEnhance` `pan_pullout` 0: a voice panned +1 (L 0, R 1.0) gave L 0.5, R 0.5 |
| Q8 runner | Under `--headless --fixed-fps 60`, a 0.25 s sound: in 300 frames the meter **never moved** and `playing` **never went false**. Real time: `playing` false at frame 17 (15 expected) |
| Q9 pool | 41 buses made in 0.25 ms, removed by name in under 0.2 ms, `bus_count` back to 1. `get_bus_index` 0.04 µs. 47 idle buses: CPU not distinguishable from none (10 ms ticks) |
| Q10 limiter | `AudioEffectHardLimiter` -1 dB on our own output bus, four in-phase 0.5 sines: peak 0.8913 (-1.00 dB) |
| Q11 send | A playing voice switched Room (wet 0) to Dry and back: largest step 0.0288, the clean sine's own (no click) |
| Q13 import | WAV imports as `AudioStreamWAV`, QOA by default. `force/mono`, `force/max_rate` 22050, `edit/loop_mode=2` with points: mono, 22050, forward loop, points kept. `ResourceLoader.exists` false for a missing file; its `load` prints an engine `ERROR` and gives null |

Not measured: anything heard; a real driver's latency, device loss and hot-plug; Windows; a
`play()` click on a reused voice; idle buses on a real driver; reverb settings for rule 14's rooms.

## Decision Makers

The architecture coordinator and this record's author (lead programmer, with audio lenses). The
owner has delegated these decisions and may overrule any.

## Summary

Sound (system 36) is one `Node` reached through one narrow base, `SoundRequests`, and keeps every
GDD rule on our clocks, pushing each frame to a fixed pool of voice buses (or, in tests, a
recording stand-in). The spike's pick is confirmed with the limiter moved off Master.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Audio |
| **Layer** | Core |
| **Knowledge Risk** | MEDIUM (architecture § 1: HIGH for how a lean sounds, which no one has heard). `modules/audio.md`: no audio-breaking change in 4.4 to 4.6; 4.7 removes `AudioEffectSpectrumAnalyzer.tap_back_pos` and sets `area_mask` of the 2D and 3D players to 0 |
| **References Consulted** | `VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/audio.md`; what they do not cover was probed (Last Verified). Names and defaults from 4.7.2's `godot --doctool` |
| **Post-Cutoff APIs Used** | `AudioEffectHardLimiter` (Q10), `volume_linear` (spike), QOA by default (Q13), `@abstract` (ADR-0005's probes). The rest is older and probed here |
| **Avoided** | `AudioStreamPlayer3D`; `AudioStreamPlayer2D` (fallback only); `AudioStreamPolyphonic`, `AudioStreamGenerator` mixing, a GDScript `AudioEffect`, `PLAYBACK_TYPE_SAMPLE` (spike); `AudioEffectLimiter`; a `.tres` layout; `finished`; `Tween` on audio; `pitch_scale = 0` (Q5); disable or bypass to drop a tail (Q6) |
| **Verification Required** | Validation 18 to 26 on a real machine with ears; `has_device()` on a real driver (UNVERIFIED, Decision 4); Q2 to Q8 and Q13 again on every engine upgrade |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0004, ADR-0005, ADR-0006, ADR-0007, ADR-0008, ADR-0009, ADR-0010 (the walls ray only, its Decision 10), ADR-0011 (all Accepted 2026-12-13) |
| **Enables** | ADR-0015 (Sound's option rows and `set_options`); Combat presentation's sound stories; the HUD's and the kit's cues; system 37 Music (Decision 8's music voices); system 42 captions (the announcement, Decision 5); ADR-0013 (Sound's budget row) |
| **Blocks** | Every Sound story |
| **Ordering Note** | ADR-0013 and ADR-0015 depend on this one and none it depends on does, so no cycle. Its asks of ADR-0004 to 0008 are met (Asks). Until ADR-0010 is written, tests use `FakeWorldQuery`; the walls story waits for its mask |

## Context

### Problem Statement

The Sound GDD asks, for up to 44 voices (Decision 2), a loudness (formula 6), a lean (formula 2 or 4), a route
into one shared echo, a hold that keeps the place, a pitch that follows world speed, a limiter,
and readable levels with no sound card. `AudioStreamPlayer` has no pan. The spike picked one of
three ways; this record confirms it and fixes the rest so one programmer can build Sound.

### Current State

No code. Architecture § 4.3 holds the spike's pick as a working assumption.

### Constraints

No sound card in CI; `run.sh` runs `--headless --fixed-fps 60` (Q1, Q8).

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

1. **The lean is stepped** once per mix block (spike). Kept; Validation 18 decides (Risk 1). The
   fallback, `AudioStreamPlayer2D` placed by our figures, fits behind `VoiceOutput` (Decision 4).
2. **The panner's law is linear**: L = (1 - pan) x, R = (1 + pan) x, +2.15 dB of power at 0.8
   (spike). Formula 4 is met as written. The knob `keep_level_across_lean` (default false)
   multiplies gain by `1 / sqrt(1 + pan^2)`; the GDD owner decides (architecture § 19 row 25).
3. **Reverb by ear**: `wet` is not a calibrated dB and is not ramped (spike). Rooms carry by-ear
   overrides (Decision 11).
4. **The pool is fixed at Boot**; buses are named, never held by index.

### Decision 2: the bus layout is made in code at Boot; no `.tres`

`VoiceBusPool` (a `RefCounted`) is built by App at Boot stage 10 (ADR-0005 Decision 9's "the voice
bus pool") with the prefix App gives (`&"snd_"` in the game; each test its own) and the voice count
from Sound's knobs. Stage 10's order (the coordinator's ruling of 2026-12-13, carried by
ADR-0005): the render bridge first; then the voice pool, the voice output, the take loader, App's
`ListenerView` adapter, then `sound` set up and added; only then Figures and Combat presentation,
which is handed `sound.requests()`. The pool makes, in this order:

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
`_init` faults and makes nothing if any bus already carries its prefix (a leak from an earlier
test; the engine would silently rename a duplicate `x_out 2`, TD probe). `teardown()` removes
exactly its own names.

**Two departures from architecture § 4.3** (and its Boot line), for its owner: the limiter and
mono switch on `<p>out`, as Master is shared by the whole process and cannot be owned by a test's
prefix (equivalence MEASURED, Q10); and 44 voices, not 38, as the GDD's States say a fading sound
keeps a voice but is not counted, so without a fade spare rule 18 breaks `max_voices` or cuts fades
(a design reason; the extra buses measured idle on Dummy only, Validation 26).

Why not a `.tres`: `set_bus_layout` replaces every bus, Master included, so it cannot carry a
test's prefix and its counts would not follow the knobs. The project has no
`default_bus_layout.tres` (Validation 11).

**What the owner changes by hand**: every number, in `assets/data/sound/` (Decision 13), in force
at the next start.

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

`has_device()` in the engine output reads `AudioServer.get_driver_name() != "Dummy"`: the engine
has no "device present" call (TD probe: Dummy reports a `"Default"` device). Whether a real driver
that loses its device falls back to Dummy, and comes back, is UNVERIFIED (Validation 23).

Why: the GDD's criteria name a stand-in (AC-29, AC-35); under `run.sh` meters never move (Q8).
Sound is `PROCESS_MODE_ALWAYS`: a tree pause
pauses pausable players and overwrites `stream_paused` (Q4).

### Decision 5: one way to ask

Every system asks through `SoundRequests`, handed in `setup`. As ADR-0004 Decision 2 reads:
"`SoundRequests.play`, `stop` and `place` are called only from `Kit.step_interface` in `f2_input`
and from presentation steps in `f6_present` before Sound's step; never from a signal handler or a
play system. A request made after Sound's step, or in F7, starts at the next frame's Sound step."

| Caller | Phase |
|---|---|
| `Kit.step_interface` (cues, ADR-0011 Decision 6) | `f2_input` |
| `Kit.present`, HUD, Combat presentation, Music (37, when written) | `f6_present`, before Sound's step |
| Never: a signal handler, or a play system | |

- `play(sound_name, request) -> SoundHandle`: answered at once (Playing, Sleeping or Refused with
  a reason); started by Sound's step in this frame's F6, after HUD and Combat presentation
  (ADR-0004 Decision 2), so a hit's sound starts in the hit's frame (rule 27, AC-29).
- `stop(handle)`: fade over `steal_fade`, then Ended.
- `place(handle, position)`: a moving source's position; a source that goes away stops calling.

`SoundRequest` is reused by its asker (`reset()`): `position`, `slot` 1 to 4, `source_key`
(`&"hero_<slot>"`, `&"creature_<number>"`, the asker's own, or `&""`), `pitch`, `from`, `performer`.

**Pending starts.** A request answered PLAYING joins this frame's pending-start list, in call
order; Sound's step starts the list in that order. Rule 18's comparison at each call counts pending
starts with the live voices. A pending start's loudness is its formula 6 at the call, taken as
**unblocked** (its ray is cast only in the step); a live voice's is from Sound's last step. A
pending start displaced before it starts never takes a voice: a single goes straight to ENDED, a
loop to SLEEPING. It is never announced as heard if displaced in its own frame (`heard` false).
Displacement is final in call order: a live voice displaced by a pending start stays displaced even
if that start is itself displaced later in the frame, because `play()` answers at once and an
answer given is never undone. Accepted cost: in a rare pile-up one voice may stand free for a frame.

Outcomes at the call, in the GDD's order, each a reason on the handle: unknown name (rule 1, logged
once per name, `warn`); a bad slot or a Placed request with no position (`fault`); its clock not
running (rule 7, `fault`: an asker asked a world-clock sound for a stopped world, a late record); `from` at or past the take's end
(`warn` once per name); `pitch` or `from` on a definition that does not take it (dropped, `warn`
once per name); `pitch` outside 0.5 to 2.0 (held to the nearest end, `warn`); beyond `far` (single
refused, loop sleeps); a group or Master at step 0 (single refused, loop sleeps); inside `min_gap`
(dropped, not reported); rule 17's higher line; rule 18's comparison. A second loop of one name for
one `source_key` returns the first's handle (Edge Cases).

**The announcement (rule 21)** is `SoundRequests.sound_requested(announced: SoundAnnouncement)`,
one typed record (Key Interfaces) per request of importance Tell or above that passes rules 1, 7,
11 and 16. Sound emits them as **one burst in its own step**, in request order (ADR-0006's
catalogue). Listeners only record. So a caption or HUD cue is recorded in frame N and drawn in
N+1 (`Kit.present` and the HUD run before Sound); rule 21's "same frame" is met by the
announcement. The record gives **no "ended" event**: system 42 chooses a display time, or asks for
one later. This is all Sound hands out for players who cannot hear.

### Decision 6: clocks, holds and resumes

Each voice has a clock: its definition's, else its group's (rule 6). Per frame, Sound reads
`ClockView`:

| Clock | Held while |
|---|---|
| world | `world_running()` is false: Stopped, Staged, and the resume delay, which is part of the hold |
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
(States). The place moves on during the fade (AC-09 allows it). A resume during the fade rises
from where the gain stood.

**One writer per control.** `stream_paused = held OR standing_still` (Decision 7): unpaused only
when neither applies. The Room bus gain = Stopped hold gain x focus gain (Decisions 9, 11).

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

The engine refuses `pitch_scale` 0 with an error but takes 0.001 (Q5), hence the pause at speed 0.

### Decision 8: a voice's end, the pool and the budget

**`finished` is never connected.** Sound reckons each voice's place on our clock: each frame, a
voice that is neither held nor standing still advances by `interface_step() x pitch_scale`. A single
sound is Ended when its reckoned place reaches its take's length; the voice is then free for rule
18 at once. A loop's place wraps from its loop end to its loop begin. Why: under `run.sh`
`finished` never comes (Q8), in real time it is 1 to 2 frames late (spike), and ADR-0006 lets only
App connect. The reckoned place is **approximate** (the 1.0 s frame cap of `interface_step` lets the
engine run ahead after a stall): it is used only for the budget and for a wake's place, never to
sync anything to the sound. A single freed late is harmless.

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
is weakest) covers live voices and pending starts (Decision 5).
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
- **lean**: Slot, formula 2; Placed, formula 4 from above; Flat and Party 0. `party_size` is
  handed at `setup` and fixed for the run: four heroes, and the Heroes and party GDD has no way to
  change it in play. In Mono every lean is 0 and StereoEnhance sums stereo takes (Q7).
- **send**: Room when the group takes room sound and the room is not Open air, else Dry;
  interface-clock Voices go Dry while Stopped. A switch is click-free (Q11).
- **pitch**: Decision 7.

**Rule 9's "no world" modes**: `Sound._on_top_changed(top: TopState)` records
`top.base_mode_id` (ADR-0004's `TopState`; equal to `mode_id` when the top is a base mode; always
set from frame 1's F0, so Sound's first step, in frame 1's F6, never sees `&""`; if it ever does,
it treats an empty base mode as a no-world mode). The cut applies while `level_in_force()` is `STOPPED` and the
recorded base mode is not in `no_world_modes`. Sound keeps no copy of the mode stack and is not
handed `ModeRequests`.

**Focus** (rule 23): on `focus_lost` with `mute_in_background` on, the focus gain and the Room bus
fall to 0 over `focus_fade`; `focus_regained` reverses it. Places go on. With no device
(`has_device()` false, as on Dummy) every request is still answered and announced (rule 22).

### Decision 10: walls, one call to `WorldQuery`

Rule 12 is one call of architecture § 13.3's `WorldQuery.ray(from, to, mask, out: RayHit) -> bool`,
from the listener to the source, with the mask ADR-0010 names for "solid, fixed parts of the world"
(cells and parts, a closed door included; creatures are not in it). A hit is blocked; a hit of kind
`NOT_LOADED` is blocked too (§ 13.3: "NOT_LOADED is a wall").

- **Starts**: every Placed start gets its ray in the step that starts it, as rule 12 says; starts
  do not count against the budget. Worst case: `max_voices` (32) Placed starts in one frame, 32
  rays. A ray costs about 1 to 2.4 µs (`prototypes/world-query-spike/README.md` Q8: 1.45 µs;
  `prototypes/creature-cost-spike/REPORT.md`: 20 rays at most 0.034 ms a frame), so 32 cost under
  0.08 ms, container figures.
- **Rechecks**: at most `wall_rays_max` (8, § 17) a frame, in the order they fell due, each Placed
  sound at most once per `recheck_time` (AC-35); none for sleeping loops. A late recheck keeps its
  last answer. Staleness bound: `recheck_time` plus ceil(due / `wall_rays_max`) frames. A full
  share needs about 2.1 rechecks a frame. A change takes `blocked_fade`.
- **The ask of ADR-0010**: name the mask; confirm one ray costs under 5 µs on the reference machine
  (so 8 cost under 0.04 ms); confirm a ray that starts or ends inside a body does not report a hit
  at its own start. Sound's tests use `FakeWorldQuery` with scripted hits.

### Decision 11: room sound, one Room bus

The room in force is the room sound of the room the listener is in, from `ListenerView` (Decision
14). `&""` or an id not in the room table (logged once) mean Open air. The open-air room may carry
its own id; its row then says how much echo, usually `wet_db` unset (none).

- **Mapping** to the reverb, until the audio owner sets overrides by ear (§ 19 row 24): `wet =
  10 ^ (wet_db / 20)`, `room_size = clamp(decay_s / decay_full_s, 0, 1)`, `damping = damping`, `dry`
  1, other settings at the engine's defaults; a room row's `reverb_wet`, `reverb_room_size` or
  `reverb_predelay_ms`, when set, replaces the worked value. `wet` is not a calibrated dB (spike).
- **A change of room**: the three values move in a straight line over `room_change_time`, once a
  frame; to or from Open air, `wet_db` moves to or from -60 dB, the others at once (rule 14). At
  Open air every voice goes to Dry.
- **Stopped**: interface-clock Voices go to Dry; the Stopped hold gain of the Room bus (times the
  focus gain, Decision 6) steps to 0 over `hold_fade`;
  then the reverb is **removed and a new instance added**, dropping the tail (Q6; turning it off
  keeps it). After Stopped the gain returns over `hold_fade`. The steps are unsmoothed (Q7);
  Validation 19 listens.

### Decision 12: the limiter and the output bus

`AudioEffectHardLimiter` on `<p>out` with `ceiling_db = output_ceiling` (-1 dB; range -3 to -0.1),
`pre_gain_db` 0, `release = limiter_release` (data, starting at the engine's 0.1 s). It holds the
ceiling exactly (Q10; spike). Before it, `AudioEffectStereoEnhance` with `pan_pullout` 0 is enabled
only in Mono (Q7). These are the only effects on the mix; Master has none.

### Decision 13: data, files and the asset pipeline

In ADR-0007's forms, under `assets/data/sound/`, read by `SoundSchema`:

| File | Kind | Holds | Bad value |
|---|---|---|---|
| `sound_knobs.json` | knobs, required | every Design knob of the GDD's Tuning Knobs with its safe range; `volume_steps` (held to 10: the GDD says it is not a knob, and code holds no tuning number); `takes_seed`; `wall_rays_max` (8; 1 to 32); `fade_spare_voices` (4; 0 to 16); `music_voices` (2; 1 to 4, provisional); `limiter_release` (0.1 s; 0.01 to 1); `decay_full_s` (4.0; 1 to 10); `keep_level_across_lean` (false); `no_world_modes` (`boot`, `loading`, `title`) | `CLAMP` (ADR-0007 knobs); `critical_reserve` by the cross-file check of Decision 8 |
| `sound_profiles.json` | table, required | `id`, `near` 0.5 to 20, `far` up to 400; a row check `far >= near + 1` | `REFUSE_ROW` (rule 11) |
| `sound_rooms.json` | table, required | `id`, `wet_db` -30 to -6 `nullable()` (unset is "off"), `decay_s` 0.2 to 4.0, `damping` 0 to 1, and the three by-ear overrides, each `nullable()` | `REFUSE_ROW` (rule 14) |
| `sound_options.json` | `extra_rows_file(&"sound_options", 1, true, &"settings_options")` (ADR-0015 Decision 2) | the seven Player options, each row its default's one home: `sound.master_volume`, `sound.music_volume`, `sound.effects_volume`, `sound.voices_volume`, `sound.interface_volume` (whole, 0 to `volume_steps`); `sound.output_mode` (`stereo`, `mono`); `sound.mute_in_background` (flag) | Settings' `RowSpec`; a `check_across`: each volume row's `hi` equals `volume_steps` |
| `sound_defs.json` | table, required | Sound's own definitions (the options screen's samples) | `REFUSE_ROW` (rule 2) |
| `feedback_sounds.json` and other owners' files | `extra_rows_file(..., into_table = sound_defs)` | each system's own list: Combat presentation rule 46's 142 rows first (TR-feedback-015) | `REFUSE_ROW` |

A definition row has `SoundDef`'s fields (Key Interfaces): enums as words; `takes` 1 to 8 paths
under `res://assets/audio/`; `level_db` -24 to 6; spreads 0 to 2 semitones and 0 to 3 dB;
`profile` a `ref`, required when Placed; `max_instances` and `min_gap` `optional_from_knob`;
`visible_equivalent` required at Tell and above (rule 21); `caption_key` an optional `text_key`.
Load-time `REPORT`s: a Tell or above under `duck_gain_floor` (formula 5); a Tell-or-above loop
outside Music and Ambience (rule 20).

**The sound's name is dotted** (`hero.fall`): the key field, `id`, is ADR-0007's `dotted_key` kind,
checked at load by that record's dotted-name rule, and a `ref` target.

**A missing sound file**: in `_ready`, a take that `ResourceLoader.exists` denies, or that loads as
no `AudioStream`, is dropped with one `warn` naming file and definition; a definition left with no
take is not added, so a request for it is rule 1's unknown name. Boot never stops for sound (rule
22). Shipped data is caught by Validation 12. Checking `exists` first prints no engine error (Q13).

**The asset pipeline** is GDD rule 25, with the importer's options as guards (Q13): WAV as
`AudioStreamWAV`, QOA unless changed by ear; `force/mono` on Party, Slot and Placed takes;
`force/max_rate` at `period_rate`; loop points in the file or `edit/loop_mode` 2.

### Decision 14: the listener, places and sources that go away

`ListenerView` (Sound's narrow base, built by App as an adapter) gives each frame the listener's
transform and the room sound id of the room it is in. App's adapter reads
`PartyViewSource.shown_pose` (ADR-0017 Decision 2: the eyes, the borrower's pose, or the way
back), never the drawn pose, so the listener hears from where the picture is and does not swing
with a view kick; a staged entrance borrows the one view, so there is no second camera. It reads
ADR-0008's read view
`RoomSounds.room_sound_at(point: Vector3) -> StringName`, given out by
`LoadedPlace.room_sound_view()` (Key Interfaces): one room lookup (0.14 to 0.74 µs) and one array
read a frame. It returns `&""` only for a point in no room box, a room with no sound, or no place
played. Tests use a settable fake.

Rule 26: on `area_left` (ADR-0008 Decision 8: emitted by World structure in F0, in
`LeavePlaceTask` slice 2, for played places only), Sound records; its next
step ends every world and stage voice at once (`stop()`, Q3), forgets sleeping ones, and clears the
per-name `min_gap` and `max_instances` tables and the one-loop-per-`source_key` table (`BearerId`
numbers are unique only within a visit, ADR-0006). Ending at once, where rule 26 fades a loop over
`unload_fade` on an area unload, is inaudible: every place change is behind Loading (ADR-0008
Decision 2), which has already held the world, so those voices are silent. A source removed in play
is stopped by the presentation step or kit step that asked for it (`stop(handle, true)`,
`unload_fade`). Nothing is saved.

### Decision 15: what App wires to Sound

Sound holds no `Deferrer` and connects nothing. App's `wire_sound` (18th in ADR-0006's wiring
order) connects four signals; each handler only records into Sound's own state:

| Signal | Handler records |
|---|---|
| `ModeRequests.top_changed(top)` (ADR-0004) | `top.base_mode_id` (Decision 9) |
| `InputActions.focus_lost()` / `focus_regained()` | the focus flag (Decision 9); in ADR-0006's list of Input's ten signals (`f2_input`, `InputSystem.read_input`, ADR-0009) |
| `WorldStructure.area_left(place_name)` | "leave the place" (Decision 14) |

ADR-0006's catalogue has these four rows, and none for `level_changed` or `mode_changed` (Sound
reads `ClockView`). No engine signal is connected (Decision 8).

`teardown()`, in order: disconnect its incoming connections (ADR-0006's form); clear queues and
handles; the output halts every voice and frees its players; then the pool removes its buses (a
player whose bus is gone falls back to Master, TD probe).

### Decision 16: tests on the Dummy driver; readable levels

- **Unit**: Sound with `RecordingVoiceOutput` (for Sound's own tests only, ADR-0005),
  `FixedChance`, `FakeWorldQuery`, a fake `ListenerView`, `ClockView` from a `ClockWriter`; no tree.
- **Whole-game tests** run `EngineVoiceOutput` headless on the Dummy driver (ADR-0005).
- **Integration**: `EngineVoiceOutput` under `scene_root` with a test prefix on Dummy (Q1),
  asserting engine **state** read back (pan, send, `volume_linear`, `pitch_scale`, `stream_paused`,
  reverb, limiter, `bus_count`). **No test asserts on a peak meter, `playing` or the playback
  position**: under `run.sh` they do not move (Q8).
- **Heard levels**: the capture rig in movie mode under Xvfb, by hand (architecture § 11.3).
- Every sound integration test's `after_test` removes every bus with its prefix, so one failed test
  cannot leak into the next (and the pool's `_init` faults on a leak, Decision 2).
- `levels(out: Array[VoiceLevel])` replaces § 13.4's `levels() -> Dictionary`: typed, refilled in
  place (an `out` parameter, § 17's guidance), one row per voice.

### Architecture Diagram

```
 askers                                  Sound (Node, f6_present step, ALWAYS)
 kit step (f2_input) ---------+          +--------------------------------------------+
 Kit.present, HUD, Combat     +--------->| SoundRequestQueue: outcome at once,        |
   presentation (F6, before)  | play/    |   pending starts -> started in Sound's step|
 Music (37, F6, later) -------+ stop/    | ClockView (hold, speed, level)             |
                                place    | ListenerView (transform, room id)          |
 App wiring (Boot): top_changed,         | WorldQuery.ray (starts + <= 8 rechecks)    |
   focus_lost/regained, area_left ------>| ChanceSource "sound.takes"; formulas 1-6   |
 listeners (record) <- sound_requested --| one burst in its step                      |
                                         +--------------------|-----------------------+
                                                VoiceOutput   v
                     EngineVoiceOutput (game)            RecordingVoiceOutput (tests)
  <p>v00..vNN [Panner] --send--> <p>room [Reverb dry 1] --+
  AudioStreamPlayer x N          <p>dry  ----------------+--> <p>out [StereoEnhance(mono)]
  (volume_linear, pitch_scale, stream_paused)                 [HardLimiter] --> Master
```

### Key Interfaces

```gdscript
# src/audio/sound_kinds.gd: the enums that travel in sound_requested (ADR-0006 Decision 2)
class_name SoundKinds extends RefCounted
enum Group { AMBIENCE, EFFECTS, VOICES, INTERFACE, MUSIC }
enum Placement { FLAT, PARTY, SLOT, PLACED }
enum Clock { WORLD, STAGE, INTERFACE }
enum Importance { DETAIL = 1, ACTION = 2, TELL = 3, SIGNATURE = 4, CRITICAL = 5 }

# src/audio/sound_requests.gd
## The one way to ask for a sound (callers: Decision 5). Faked by RecordingSoundRequests.
@abstract class_name SoundRequests extends RefCounted
## Rule 21, one burst in Sound's f6_present step, in request order. Listeners only record.
signal sound_requested(announced: SoundAnnouncement)
## Answered at once; a PLAYING answer joins the pending starts. Never null.
@abstract func play(sound_name: StringName, request: SoundRequest) -> SoundHandle
## Fades over steal_fade (unload_fade when source_gone), then Ended. A pending start: Ended now.
@abstract func stop(handle: SoundHandle, source_gone: bool = false) -> void
## Moves a Placed sound's source for this frame on. Ignored for other placements.
@abstract func place(handle: SoundHandle, position: Vector3) -> void
## True only during Sound's burst. Tests and debug asserts only (ADR-0006).
@abstract func is_announcing() -> bool

# src/audio/sound_request_queue.gd
## The game's SoundRequests. Made and owned by Sound in setup(); Sound.requests() hands it out.
## Holds only lists (handles, pending starts, announcements); every play() is decided by
## Sound._answer(). Sound's step reads and clears the lists and calls emit_burst(), the only
## place sound_requested is emitted.
class_name SoundRequestQueue extends SoundRequests
func _init(sound: Sound) -> void
func emit_burst() -> void
# In Sound (internal, called only by its queue):
#   func _answer(sound_name: StringName, request: SoundRequest) -> SoundHandle

# src/audio/sound_request.gd
## A request's placement needs and optional values (rule 1a). Reused by its asker.
class_name SoundRequest extends RefCounted
var position: Vector3                 # Placed
var has_position: bool = false
var slot: int = 0                     # Slot: 1 to 4
var source_key: StringName = &""      # rules 16, 17; one loop per source
var pitch: float = 1.0                # 0.5 to 2.0, only where the definition takes it
var from: float = 0.0                 # seconds into the take, only where taken
var performer: bool = false           # a staged performer (rule 6); system 39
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
class_name SoundAnnouncement extends RefCounted
var sound_name: StringName
var caption_key: StringName           # &"" when none
var importance: SoundKinds.Importance # TELL and above
var group: SoundKinds.Group
var placement: SoundKinds.Placement
var source_key: StringName
var angle_deg: float                  # Placed, else 0
var slot: int                         # Slot, else 0
var ear_gain: float                   # formula 5's, linear
var heard: bool                       # false at step 0, Master 0, no device, background, displaced

# Sealed records (ADR-0007 Decision 7). A nullable() float adds <key>_set: bool.
class_name SoundDef extends RefCounted       # src/audio/sound_def.gd
var id: StringName; var group: SoundKinds.Group; var placement: SoundKinds.Placement
var clock: SoundKinds.Clock; var has_clock: bool; var importance: SoundKinds.Importance
var follows_world_speed: bool; var loop: bool; var through_walls: bool
var takes_pitch: bool; var takes_from: bool; var takes: Array[String]   # typed, read-only (ADR-0007 D7)
var level_db: float; var pitch_spread: float; var level_spread: float
var profile: StringName; var max_instances: int; var min_gap: float
var visible_equivalent: String; var caption_key: StringName
class_name SoundProfile extends RefCounted   # id: StringName, near: float, far: float
class_name RoomSound extends RefCounted      # id: StringName, wet_db: float (nullable),
    # decay_s: float, damping: float, reverb_wet, reverb_room_size, reverb_predelay_ms: float
    # (each nullable)
class_name SoundKnobs extends RefCounted     # every knob of Decision 13: floats in seconds or dB,
    # ints for counts and steps, keep_level_across_lean: bool, no_world_modes: Array[StringName]

# src/audio/sound_options.gd: the seven options of GDD rules 4 and 23 (ADR-0015 Decision 10).
class_name SoundOptions extends RefCounted
enum OutputMode { STEREO, MONO }
## Built by App's OptionsHandout from the sound.<name> rows (set or default); tests build by hand.
static func from_options(view: OptionsView) -> SoundOptions
var master_volume: int                # steps 0 to volume_steps
var music_volume: int
var effects_volume: int               # Effects and Ambience
var voices_volume: int
var interface_volume: int
var output_mode: SoundOptions.OutputMode
var mute_in_background: bool

# src/audio/listener_view.gd
## Where sounds are heard from (rule 10); App builds the adapter (Decision 14).
@abstract class_name ListenerView extends RefCounted
@abstract func listener_transform() -> Transform3D
## The room sound id of the room the listener is in; &"" when none.
@abstract func room_sound_id() -> StringName

# src/audio/take_loader.gd
## ResTakeLoader checks ResourceLoader.exists first; ToneTakeLoader (tests) makes tones.
@abstract class_name TakeLoader extends RefCounted
@abstract func load_take(path: String) -> AudioStream   # null when missing (Decision 13)

# src/audio/voice_output.gd
## The device: what Sound pushes each frame. Voice ids are 0..voice_count()-1.
@abstract class_name VoiceOutput extends RefCounted
@abstract func voice_count() -> int
## Engine: AudioServer.get_driver_name() != "Dummy" (Decision 4).
@abstract func has_device() -> bool
@abstract func attach(parent: Node) -> void
@abstract func start(voice: int, stream: AudioStream, from: float, pitch: float, gain: float,
    lean: float, to_room: bool) -> void
@abstract func halt(voice: int) -> void                         # stop(): 10.6 ms ramp (Q3)
@abstract func set_gain(voice: int, gain: float) -> void        # volume_linear
@abstract func set_lean(voice: int, lean: float) -> void        # the panner's pan
@abstract func set_to_room(voice: int, to_room: bool) -> void   # send Room or Dry
@abstract func set_pitch(voice: int, pitch: float) -> void      # pitch > 0
@abstract func set_paused(voice: int, paused: bool) -> void     # stream_paused
@abstract func set_room(wet: float, room_size: float, damping: float, predelay_ms: float) -> void
@abstract func set_room_gain(gain: float) -> void
@abstract func drop_room_tail() -> void                         # replace the reverb (Q6)
@abstract func set_mono(on: bool) -> void
@abstract func teardown() -> void                               # halts, frees players

# src/audio/voice_bus_pool.gd
## Every bus Sound uses, named prefix + out, room, dry, v00.. (Decision 2). Faults if any bus
## already carries the prefix.
class_name VoiceBusPool extends RefCounted
func _init(prefix: StringName, voices: int, ceiling_db: float, limiter_release: float,
    logger: Log) -> void
func voice_bus(voice: int) -> StringName
func room_bus() -> StringName
func dry_bus() -> StringName
func out_bus() -> StringName
func teardown() -> void               # removes exactly its own buses; safe twice

class_name EngineVoiceOutput extends VoiceOutput   # src/audio/engine_voice_output.gd
func _init(pool: VoiceBusPool, logger: Log) -> void

# tests/support/fakes/
class_name RecordingVoiceOutput extends VoiceOutput
func _init(voices: int, device: bool = true) -> void
func take_calls(out: Array[VoiceCall]) -> void     # since the last take, in order
class_name VoiceCall extends RefCounted
enum Kind { START, HALT, GAIN, LEAN, TO_ROOM, PITCH, PAUSED, ROOM, ROOM_GAIN, DROP_TAIL, MONO }
var frame: int; var kind: VoiceCall.Kind; var voice: int   # -1 for room and mono calls
var stream: AudioStream            # START only
var values: PackedFloat32Array     # the call's numbers in parameter order; bools as 0 or 1
class_name RecordingSoundRequests extends SoundRequests   # records calls; refuse_name(n);
    # announce(a) emits sound_requested for listener tests

# src/audio/voice_level.gd: one row of levels(), refilled in place.
class_name VoiceLevel extends RefCounted
var voice: int; var sound_name: StringName; var state: SoundHandle.State
var gain: float; var lean: float; var to_room: bool; var pitch: float
var place_s: float; var blocked: bool; var paused: bool

# src/audio/sound_formulas.gd: pure (formulas 1 to 6), static
class_name SoundFormulas extends RefCounted
static func slider_gain(step: int, volume_steps: int, slider_range_db: float) -> float
static func slot_pan(slot: int, party_size: int, party_pan_width: float) -> float
static func distance_gain(d: float, near: float, far: float, falloff_power: float) -> float
static func pan(angle_deg: float, pan_width: float) -> float
## Seen from above; positive is to the right; 0 at or straight above the listener.
static func angle_deg(listener: Transform3D, source: Vector3) -> float

# src/audio/sound.gd
## System 36. Built by App at stage 10: setup, then add_child under App (AudioRoot).
class_name Sound extends Node
## Stores references only (ADR-0005). party_size is fixed for the run (Decision 9).
func setup(clocks: ClockView, defs: Array[SoundDef], profiles: Array[SoundProfile],
    rooms: Array[RoomSound], knobs: SoundKnobs, party_size: int, output: VoiceOutput,
    takes: TakeLoader, listener: ListenerView, query: WorldQuery, chance: ChanceSource,
    logger: Log) -> void
func requests() -> SoundRequests    # the SoundRequestQueue
## Called only by App's OptionsHandout (ADR-0015 Decision 8): once at the end of Boot stage 10,
## then on each change. Only stores, for the next Sound step (the same frame's F6); no signal and
## no engine call.
func set_options(options: SoundOptions) -> void
func present(clocks: ClockView) -> void            # step, f6_present, after Combat presentation
func levels(out: Array[VoiceLevel]) -> void       # tests and the tuning harness
func teardown() -> void                           # Decision 15's order; emits nothing
func _on_top_changed(top: TopState) -> void
func _on_focus_lost() -> void
func _on_focus_regained() -> void
func _on_area_left(place_name: StringName) -> void
```

Each `class_name` is its own file. No name shadows `Object`, `RefCounted` or `Node` (`from` and
`state()` compile, TD probe). Every type in the signal is a global class or its enum.

### Implementation Guidelines

1. Only `EngineVoiceOutput` and `VoiceBusPool` in `src/` **may** name `AudioServer`,
   `AudioStreamPlayer` or an `AudioEffect` (CI grep).
2. No code in `src/` **may** connect `finished` or any `AudioStreamPlayer` signal, write
   `pitch_scale = 0`, use `set_bus_effect_enabled` or `set_bus_bypass_effects` on the Room bus,
   call `AudioServer.set_bus_layout`, remove a bus it did not make, or hold a bus index across calls
   (CI grep for the first four).
3. The project **must not** contain `default_bus_layout.tres`, and `audio/buses/default_bus_layout`
   **must** stay unset (Validation 11).
4. Sound's `process_mode` **must** be `PROCESS_MODE_ALWAYS`.
5. Every `AudioStreamPlayer` in `src/` **must** take its bus name from `VoiceBusPool`; a debug
   assert checks `player.bus` reads back as set (a missing name falls back to Master, past the
   limiter, with no error: TD probe).
6. Every loudness change **must** go through the player's `volume_linear`; bus volume is used only
   for the Room bus's hold and focus steps.
7. Sound **must** write to the output only on change, and **must** spend at most `wall_rays_max`
   rays a frame on rechecks.
8. Sound's handlers **must** only record (ADR-0006 Decision 5); `sound_requested` is emitted only
   by `SoundRequestQueue.emit_burst()` from Sound's step.

## Alternatives Considered

The spike's report gives the pros and cons of 1 and 2.

1. **`AudioStreamPlayer2D` per voice**: rejected (window-dependent lean, a frame late); kept as
   Risk 1's fallback.
2. **Our own mixer on `AudioStreamGenerator`**: rejected (latency, dropouts on a hitch).
3. **A `.tres` bus layout**: rejected by Decision 2.
4. **Group buses**: rejected by Decision 3.
5. **Hold by the tree's pause, or `stream_paused` alone**: rejected by Decision 6 (Q3, Q4).
6. **Hear `finished` through App's wiring**: rejected by Decision 8 (Q8).

## Consequences

### Positive

- One way to ask; one double for askers and one for the device.
- Holds keep the place exactly (Q2) without a click (Q3); audio cannot drift from our clocks (Q4).
- Tests are isolated by prefix and leave `bus_count` as found (Q9).

### Negative

- Sound writes every voice's gain and lean each frame (Performance).
- The lean steps per mix block until judged (caution 1); the Room bus's steps are unsmoothed (Q7).
- The editor's Audio panel shows nothing of ours.

### Neutral

- Departures for their owners: architecture § 4.3 (Decision 2's two) and § 13.4 (typed
  `levels(out)`, `setup`); TR-sound-002's baseline text "groups as buses" (Decision 3). Music has
  two voices until system 37 states its need.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| 1. The stepped lean is heard as zipper noise (caution 1) | Validation 18 | `AudioStreamPlayer2D` behind `VoiceOutput` (Alternative 1) |
| 2. Rule 14's rooms do not map onto `AudioEffectReverb` | Validation 20, the owner's ear | Per-row overrides (Decision 11); `AudioEffectDelay` plus a filter as a "period" echo, measured first |
| 3. The Room bus's hold or focus steps click | Validation 19 | Cut the bus a frame after the room-fed voices |
| 4. `play()` on a reused voice clicks | Validation 19 | `halt()` one frame before reuse |
| 5. The hard limiter pumps audibly at 32 loud voices | Validation 21 | Raise `limiter_release`; lower level defaults; the GDD's ceiling stays |
| 6. A real driver's latency passes rule 27's 50 ms target | Validation 24 (AC-29a) | Shorter driver buffer (`audio/driver/output_latency`), measured on the reference machine (ADR-0013) |
| 7. Device loss or arrival breaks rule 23 | Validation 23 | A restart message, by GDD amendment |
| 8. ADR-0010 gives no mask or cheap ray | ADR-0010's review | `through_walls` on more definitions |

## GDD Requirements Addressed

| Requirement | GDD rule | How this record satisfies it |
|---|---|---|
| TR-sound-001 | sound-playback-and-mix.md rules 1, 1a, 2 | Decisions 5, 13: `play` by name; definitions as data |
| TR-sound-002 | rules 3, 4, formula 1 | Decision 3: groups as per-voice gains |
| TR-sound-003 | rules 5, 18 | Decisions 5, 8: shares, pending starts, fade spare |
| TR-sound-004 | rules 6, 7 | Decision 6: fade then `stream_paused`, place kept (Q2) |
| TR-sound-005 | rule 8 | Decision 7: pitch x world speed; pause at 0 |
| TR-sound-006 | rule 9 | Decision 9: from `TopState.base_mode_id` |
| TR-sound-007 | rules 10, 11, 13, formulas 2 to 4 | Decisions 9, 14: formulas, panner, `ListenerView` |
| TR-sound-008 | rule 12 | Decision 10: a ray at every start; **partly**: the mask is ADR-0010's |
| TR-sound-009 | rule 14 | Decision 11: one Room bus; tail dropped (Q6) |
| TR-sound-010 | rule 15 | Decision 8: `sound.takes` stream |
| TR-sound-011 | rules 16, 17 | Decisions 5, 8: `min_gap`, one line per `source_key` |
| TR-sound-012 | rule 19, formula 5 | Decision 9: one `duck_db` a frame |
| TR-sound-013 | rules 20 to 22 | Decisions 5, 8, 13: load reports, announcement, no wait on an end |
| TR-sound-014 | rule 23 | Decisions 4, 9, 12: Mono, focus fade, `has_device()` |
| TR-sound-015 | rule 24 | Decision 12: hard limiter (Q10) |
| TR-sound-016 | rule 25 | Decision 13 and Validation 12 |
| TR-sound-017 | rule 26 | Decision 14: `area_left`, tables cleared |
| TR-sound-019 | Open Questions (levels, no device) | Decisions 4, 16: `levels()`, recording device, Dummy tests |
| TR-feedback-007 | combat-presentation-and-feedback.md rule 11, formula 1 | Decisions 5, 7: `from`, `stop`, start in the frame, pitch x speed |
| TR-feedback-011 | rules 30, 31, 39, 41, formulas 5, 7 | Decisions 5, 8, 9: placement, `pitch`, rule 17 per `source_key` |
| TR-feedback-015 | rule 46 | Decision 13: `feedback_sounds.json` as extra rows |

## Performance Implications

| Item | Figure | Source |
|---|---|---|
| Mixer, 32 voices bus + panner | 2.5% of one core (64: 4.3%) | MEASURED, spike, container CPU |
| `play()` and all updates, 32 voices | under 0.1 ms a frame | MEASURED, spike |
| `pitch_scale` or `stream_paused` on 38 players | 7.2 / 7.3 µs | MEASURED, Q5 |
| Wall rays: 8 rechecks; worst 32 starts | about 12 µs; under 0.08 ms | MEASURED per ray (Decision 10's spikes), multiplied |
| Bus lookups by name, about 100 a frame | about 4 µs | MEASURED per call (Q9), multiplied |
| Idle pool, 47 buses | not distinguishable from none on Dummy | MEASURED, Q9 (10 ms resolution); real driver Validation 26 |
| Sound's own GDScript (formulas, budget, room) for 44 voices | 0.1 to 0.2 ms | GUESSED; AC-35a measures it on the reference machine |
| Loading takes at Boot (142 definitions, small WAVs) | not measured | the first story measures it |

Total guessed under the 0.5 ms proposal. Memory: every take is held from Boot; the GDD's open
question on how many recordings may be held is ADR-0013's. Its Decision 12 answers: the held takes
stay within 64 MB of the 2,048 MB ceiling. Its Decision 13's 50 ms runs from a press to
the asking frame (the game's share); rule 27's 50 ms, from the asking frame to the sound leaving
the machine, driver included, is this record's (Validation 24). Press to sound is the two
together and is not measured end to end.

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
4. Holds: gain falls over `hold_fade`, then one `set_paused(true)`; resume reverses, from mid-fade
   too; a fading voice finishes (AC-07, 08, 30). Hold and standstill together: unpaused only when
   both end. Room bus gain = hold x focus.
5. `follows_world_speed`: pitch = request x spread x speed; at speed 0 one pause, place still;
   stage and interface voices untouched (AC-11). A loop's place wraps at its loop points.
6. A single sound Ends when its reckoned place reaches its length, at pitch 0.5, 1 and 2.
7. Rule 9 driven by `TopState`s: the cut on Stopped levels whose `base_mode_id` is outside
   `no_world_modes`, none inside; an empty `base_mode_id` counts as a no-world mode.
8. Same frame: 12 requests with 3 voices free rank against pending starts with unblocked loudness;
   a pending single displaced in its frame is ENDED, a loop SLEEPING, and neither takes a voice or
   a `start` call; `stop` on a pending start ends it with no call. A live voice displaced by a
   pending start that is itself displaced later in the frame stays displaced (Decision 5).
9. Walls: every Placed start gets a ray in its step, 32 at once included; rechecks at most
   `wall_rays_max` a frame, each sound at most once per `recheck_time`, none for sleeping loops;
   a backlog stays inside the staleness bound (AC-16's logic, AC-35).
10. `area_left`: world and stage voices end, interface ones play on; a second loop for an old
    `source_key` after the visit gets a new handle; `min_gap` and `max_instances` are reset.

Integration tests (runner, `tests/integration/sound/`, the Dummy driver):

11. The pool: names with the test's prefix, sends and effects as Decision 2; `bus_count` unchanged
    after `teardown()`; `_init` faults when a bus with the prefix exists; no
    `default_bus_layout.tres`; every player's `bus` reads back as set.
12. Shipped data: every take exists and loads; Party, Slot and Placed takes mono; Ambience, Effects
    and Voices takes at most `period_rate`; every name passes ADR-0007's dotted-name rule.
13. After a step, pan, send, `volume_linear`, `pitch_scale` and `stream_paused` match `levels()`;
    room values in a straight line; on Stopped a new reverb instance and interface Voices on Dry
    (AC-17); Mono gives pans 0 and StereoEnhance on.
14. AC-24: the combat room's run ends the same with the engine output and with a recording output
    that reports no device. AC-29: a hit's sound is started in the hit's frame.

Heard levels (capture rig, movie mode under Xvfb, by hand): 15. AC-26, 32 voices at +6 dB never
pass `output_ceiling`; 16. a hold's fade has no step above 0.002 at a constant 0.5; 17. a Stopped
room's tail is gone within `hold_fade` and does not return.

Real machine, a person listening, results in `production/qa/`. The owner's machine runs Windows,
and ADR-0013's reference class is a Windows 10/11 laptop: each item runs there. macOS and Linux are
not targeted yet and stay unmeasured.

18. **Lean steps.** A placed loop (a tone, then noise) 5 m to the side; turn at full speed for 30 s,
    headphones then speakers. Any zipper noise: Risk 1's fallback.
19. **Clicks.** Pause menu open and shut ten times over a loop and a wind-up; a displaced sound;
    one short sound 20 times quickly.
20. **Rooms.** Each test sound in Stone hall, Wood, Cave, Small room, Open air; set overrides in
    `sound_rooms.json` until each sounds right.
21. **Limiter.** The AC-26 scene: pumping or distortion?
22. **Slowed moments.** A tell in each of the three: the crest lands on the release.
23. **Devices.** Start with none, then plug one in during play (rule 23: returns without a
    restart; Godot may stay on Dummy); unplug in play; change the system default. Log
    `get_driver_name()` and `has_device()` at each step (AC-25).
24. **Latency (AC-29a), this record's method.** At 60 fps, a harness in `tools/sound/` asks for a
    click and flashes the screen white in one frame, 50 times; a camera at 240 frames a second or
    more by the speaker; count frames from flash to waveform. Cross-check with
    `get_output_latency()` plus `get_time_to_next_mix()` logged at each request, and with the
    benchmark's `audio_output_latency_ms` (ADR-0013 Decision 13).
25. **Mute in background and Mono**, by ear.
26. **Idle pool.** CPU of 47 idle buses against none, on the real driver, with a profiler finer
    than 10 ms.
27. **Takes' memory.** The takes held from Boot total at most 64 MB, summed by the first story
    that loads them (ADR-0013 Decision 12). Not yet measured.

## Related

- Architecture § 4.3, § 6.5, § 6.9, § 11.3, § 13.2 to 13.5, § 17, § 19 rows 9, 24, 25.
- ADR-0001 (`RoomInfo.sound`), ADR-0002 (`room_at`), and the records in Depends On.
- GDDs: `sound-playback-and-mix.md`; `combat-presentation-and-feedback.md` rules 11, 12, 30, 31,
  39, 41, 46; `game-flow.md` rules 6, 7, 9; `accessibility-requirements.md`.
- `prototypes/sound-voice-spike/README.md` and `REPORT.md`; `prototypes/adr-probes/adr-0012/`.

### Asks of other documents

| Of | Ask | Status |
|---|---|---|
| ADR-0004 | `TopState.base_mode_id`; the callers sentence of Decision 2 | Met (`8667468`, `0d426b9`) |
| ADR-0005 | Stage 10 builds `VoiceBusPool`, `EngineVoiceOutput`, `ResTakeLoader`, App's `ListenerView` adapter, then `Sound.setup` and `add_child`; stage 11 wires `top_changed`; the three narrow bases. The output is handed only to Sound (no `Services` field; App adds it to `built` for teardown) | Met (`a1bc5bc`) |
| ADR-0006 | Sound records `top_changed`, `focus_lost`, `focus_regained`, `area_left`; Sound dropped from `level_changed` and `mode_changed`; `sound_requested(announced: SoundAnnouncement)` in `f6_present` | Met (`eef1ab1`, `90c1933`) |
| ADR-0007 | Key kind `dotted_key` (Decision 13) | Met (`49016f1`) |
| ADR-0008 | `RoomSounds.room_sound_at(point)` via `LoadedPlace.room_sound_view()`; `area_left` (Decision 8) | Met (`cbf9694`) |
| ADR-0009 | None: `focus_lost`, `focus_regained` are in ADR-0006's Input list | |
| ADR-0010 | The mask for sound walls; one ray under 5 µs on the reference machine; no hit at a ray's own start | **Met** (ADR-0010 Decisions 1, 2 and 10: `MASK_WORLD`, the start rule, 1.5 to 1.7 µs a ray in its container). Had it been refused: `through_walls` on more definitions (Risk 8) |
| ADR-0011 | None: the kit's `f2_input` cues are its Decision 6 | |
| ADR-0015 | App's `OptionsHandout` calls `Sound.set_options(SoundOptions.from_options(view))` at the end of stage 10 and on each change; the seven `sound.<name>` rows | Written (Proposed): Decisions 2, 8, 10. Its asks of this record are taken (Decision 13, Key Interfaces) |
| ADR-0017 | Decision 14's listener reads `PartyViewSource.shown_pose` | Written (Proposed); taken: the adapter is App's, so no edge |
| Architecture | § 4: the kit's `f2_input` step as a caller. § 4.3 and its Boot line: Decision 2's two departures. § 13.4: `setup`, `levels(out)`, `place`. § 13.5: the new types. § 19 row 9: closed (MEASURED) | Coordinator |
| Requirements baseline | TR-sound-002: "groups as per-voice gains", not "as buses" | Coordinator |
| Sound GDD | Tuning Knobs: `music_voices` as Sound's placeholder until system 37 states its need. § 19 row 25: `keep_level_across_lean`. AC-29a: Validation 24's method | GDD owner |

## Review record

Written 2026-12-12; not yet reviewed.

Technical director, 2026-12-13: CONCERNS (B1 to B6, A1 to A13). Revised the same day; all
nineteen addressed. Confirming look, 2026-12-13: APPROVE; advisories N1 to N6 and the size cuts
folded in the same day.

2026-12-13: budget taken from ADR-0013: held takes within 64 MB (Decision 12); its 50 ms the game's share, end-to-end latency this record's (Decision 13) (Performance Implications; Validation 24, 27).

2026-12-13: amended after the architecture review (stage B2 finding 11: the two 50 ms measures told apart; ADR-0015 is being written).

2026-12-13, second pass: took ADR-0015's asks (`from_options`, the seven option rows with their
defaults, the volume `check_across`, `set_options` only stores), ADR-0017's (listener on the shown
pose) and Boot stage 10's order.

2026-12-13, after acceptance: `SoundDef`'s code sample corrected to ADR-0007 Decision 7 (found writing the control manifest): `name` is `id` (no field shadows an `Object` member) and `takes` is a typed read-only `Array[String]` (no packed arrays in a sealed record). No decision changes; ruled by the technical director.

2026-12-13, after acceptance: until stage 9 builds `world_query` and Movement's keeper exists (Milestone 2), App hands `Sound.setup` a `WorldQuery` stand-in that reports no hit and a `ListenerView` stand-in at the origin with room `&""` (rooms rest on ADR-0001), from `src/app/stand_ins/` (ADR-0005's review record, ruling 2). `Sound` is unchanged and never sees null; ruled by the technical director.

2026-12-13, after acceptance: `SoundRequestQueue` holds Sound's three deciders as Callables, `_init(answer, stop_one, place_one)`, not the Key Interfaces' `_init(sound: Sound)`. A `Sound`-typed field made the two scripts refer to each other, a reference cycle that leaked 31 script objects at teardown. Every `play()` is still decided by `Sound._answer()`; no decision changes. Built in `src/audio/sound_request_queue.gd` (sound story 005, notes and Lead rulings); recorded by the technical director.

2026-12-13, after acceptance (lead notes from sound stories 026 and 031): (1) Rule 26's clear of the one-loop-per-`source_key` table drops the entries of the voices it ends; an interface loop plays on, so its entry stays (else a second copy of it could start). (2) The `performer` clock is decided each frame, not once: a world-clock definition's voice with `performer` true is on the stage clock while `level_in_force()` is not `RUNNING`, and on the world clock while it is. This meets Sound AC-08 (a performer sound asked while Running plays on when a Staged mode is entered) and gives the same result as the paragraph above in its Edge Case (an entrance ends, the level is Running, the voice plays on under the world clock). `performer` has no effect on interface-clock or stage-clock definitions.
